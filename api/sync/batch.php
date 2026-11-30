<?php

require_once __DIR__ . "/../cors.php";
require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../middleware/auth_middleware.php";
require_once __DIR__ . "/../../middleware/tree_group_counter.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    http_response_code(405);
    echo json_encode(["success" => false, "message" => "Method tidak diizinkan"]);
    exit;
}

$rawBody = json_decode(file_get_contents("php://input"), true);

if (!is_array($rawBody) || !isset($rawBody["items"]) || !is_array($rawBody["items"])) {
    http_response_code(400);
    echo json_encode(["success" => false, "message" => "Format JSON tidak valid"]);
    exit;
}

$items = $rawBody["items"];

if (count($items) === 0) {
    http_response_code(200);
    echo json_encode([
        "success" => true,
        "message" => "Tidak ada data antrean untuk disinkronkan",
        "data" => ["synced_count" => 0]
    ]);
    exit;
}

function saveOfflinePhoto(?string $base64Data): string
{
    if (!$base64Data || trim($base64Data) === "") {
        return "uploads/logs/default_offline.jpg";
    }

    $ext = "jpg";
    if (preg_match('/^data:image\/(png|jpeg|jpg|webp);base64,/', $base64Data, $matches)) {
        $ext = $matches[1] === "jpeg" ? "jpg" : $matches[1];
        $base64Data = substr($base64Data, strpos($base64Data, ",") + 1);
    }

    $binary = base64_decode($base64Data, true);
    if ($binary === false) {
        return "uploads/logs/default_offline.jpg";
    }

    $uploadDir = __DIR__ . "/../../uploads/logs/";
    if (!is_dir($uploadDir)) {
        mkdir($uploadDir, 0755, true);
    }

    $fileName = "log_" . date("Ymd_His") . "_" . bin2hex(random_bytes(4)) . "." . $ext;
    file_put_contents($uploadDir . $fileName, $binary);

    return "uploads/logs/" . $fileName;
}

/**
 * Validasi koordinat latitude [-90, 90] dan longitude [-180, 180]
 */
function validateSyncCoordinates($lat, $lng, string $context): array
{
    if (
        !is_numeric($lat) ||
        !is_numeric($lng) ||
        !is_finite((float) $lat) ||
        !is_finite((float) $lng) ||
        (float) $lat < -90 ||
        (float) $lat > 90 ||
        (float) $lng < -180 ||
        (float) $lng > 180
    ) {
        throw new InvalidArgumentException("Koordinat pada antrean $context tidak valid");
    }

    return [(float) $lat, (float) $lng];
}

/**
 * Validasi format tanggal Y-m-d H:i:s
 */
function validateSyncDateTime($value, string $fieldName): string
{
    if (!is_string($value)) {
        throw new InvalidArgumentException("Format $fieldName harus Y-m-d H:i:s");
    }

    $date = DateTime::createFromFormat("!Y-m-d H:i:s", $value);
    if (!$date || $date->format("Y-m-d H:i:s") !== $value) {
        throw new InvalidArgumentException("Format $fieldName harus Y-m-d H:i:s");
    }

    return $value;
}

try {
    $database = new Database();
    $db = $database->connect();

    $user = authenticateUser($db);
    $userId = (int) $user["id_user"];

    $db->beginTransaction();

    $tempGroupMap = [];
    $tempTreeMap = [];
    $affectedGroupIds = [];
    $syncedCount = 0;

    foreach ($items as $item) {
        $type = $item["type"] ?? "";
        $payload = is_array($item["payload"] ?? null) ? $item["payload"] : $item;

        if ($type === "create_tree_group") {
            $idLocation = (int) ($payload["id_p_location"] ?? 0);
            $groupName = trim($payload["group_name"] ?? "");
            $species = trim($payload["species"] ?? "");

            if ($idLocation <= 0 || $groupName === "" || $species === "") {
                throw new InvalidArgumentException("Data kelompok pohon tidak lengkap");
            }

            [$centerLat, $centerLng] = validateSyncCoordinates(
                $payload["center_lat"] ?? null,
                $payload["center_lng"] ?? null,
                "grup tanam"
            );
            $plantedAt = validateSyncDateTime(
                $payload["planted_at"] ?? date("Y-m-d H:i:s"),
                "planted_at"
            );

            $stmtLoc = $db->prepare("SELECT id_p_location FROM plant_locations WHERE id_p_location = :id LIMIT 1");
            $stmtLoc->execute(["id" => $idLocation]);
            if (!$stmtLoc->fetch()) {
                throw new InvalidArgumentException("Lokasi penanaman ID $idLocation tidak ditemukan");
            }

            $stmt = $db->prepare("
                INSERT INTO tree_groups (
                    id_p_location, created_by, group_name, species,
                    total_planted, alive_count, center_lat, center_lng, planted_at
                ) VALUES (
                    :location, :created_by, :group_name, :species,
                    0, 0, :lat, :lng, :planted_at
                )
            ");
            $stmt->execute([
                "location" => $idLocation,
                "created_by" => $userId,
                "group_name" => $groupName,
                "species" => $species,
                "lat" => $centerLat,
                "lng" => $centerLng,
                "planted_at" => $plantedAt
            ]);

            $newGroupId = (int) $db->lastInsertId();
            if (!empty($payload["temp_group_id"])) {
                $tempGroupMap[(string) $payload["temp_group_id"]] = $newGroupId;
            }
            $affectedGroupIds[$newGroupId] = true;
            $syncedCount++;

        } elseif ($type === "create_tree") {
            $tempGroupId = (string) ($payload["temp_group_id"] ?? "");
            $groupId = ($tempGroupId !== "" && isset($tempGroupMap[$tempGroupId]))
                ? $tempGroupMap[$tempGroupId]
                : (int) ($payload["id_t_groups"] ?? 0);

            $treeCode = trim($payload["tree_code"] ?? "");

            if ($groupId <= 0 || $treeCode === "" || strlen($treeCode) > 50) {
                throw new InvalidArgumentException("Data pohon pada antrean tidak valid");
            }

            [$latitude, $longitude] = validateSyncCoordinates(
                $payload["latitude"] ?? null,
                $payload["longitude"] ?? null,
                "pohon"
            );
            $plantedAt = validateSyncDateTime(
                $payload["planted_at"] ?? date("Y-m-d H:i:s"),
                "planted_at"
            );

            $stmtCheck = $db->prepare("SELECT id_tree FROM trees WHERE tree_code = :code LIMIT 1");
            $stmtCheck->execute(["code" => $treeCode]);
            $existingTree = $stmtCheck->fetch();

            if ($existingTree) {
                $treeId = (int) $existingTree["id_tree"];
            } else {
                $stmtGroup = $db->prepare("
                    SELECT id_p_location, species FROM tree_groups WHERE id_t_groups = :id LIMIT 1
                ");
                $stmtGroup->execute(["id" => $groupId]);
                $group = $stmtGroup->fetch();

                if (!$group) {
                    throw new InvalidArgumentException("Kelompok pohon tidak ditemukan");
                }

                $stmtInsert = $db->prepare("
                    INSERT INTO trees (
                        tree_code, id_p_location, id_t_groups, planted_by, species,
                        latitude, longitude, planted_at, current_status, verification_status
                    ) VALUES (
                        :tree_code, :location, :group_id, :planted_by, :species,
                        :latitude, :longitude, :planted_at, 'sehat', 'pending'
                    )
                ");
                $stmtInsert->execute([
                    "tree_code" => $treeCode,
                    "location" => (int) $group["id_p_location"],
                    "group_id" => $groupId,
                    "planted_by" => $userId,
                    "species" => $group["species"],
                    "latitude" => $latitude,
                    "longitude" => $longitude,
                    "planted_at" => $plantedAt
                ]);
                $treeId = (int) $db->lastInsertId();
            }

            if (!empty($payload["temp_tree_id"])) {
                $tempTreeMap[(string) $payload["temp_tree_id"]] = $treeId;
            }
            $affectedGroupIds[$groupId] = true;
            $syncedCount++;

        } elseif ($type === "create_tree_log") {
            $tempTreeId = (string) ($payload["temp_tree_id"] ?? "");
            $treeId = ($tempTreeId !== "" && isset($tempTreeMap[$tempTreeId]))
                ? $tempTreeMap[$tempTreeId]
                : (int) ($payload["id_tree"] ?? 0);

            $healthStatus = $payload["health_status"] ?? "sehat";
            if (!in_array($healthStatus, ["sehat", "butuh_perawatan", "mati"], true)) {
                $healthStatus = "sehat";
            }

            $heightCm = isset($payload["height_cm"]) && $payload["height_cm"] !== ""
                ? (int) $payload["height_cm"]
                : null;
            $notes = trim($payload["notes"] ?? "");

            [$capturedLat, $capturedLng] = validateSyncCoordinates(
                $payload["captured_lat"] ?? null,
                $payload["captured_lng"] ?? null,
                "log pemantauan"
            );
            $capturedAt = validateSyncDateTime(
                $payload["captured_at"] ?? date("Y-m-d H:i:s"),
                "captured_at"
            );

            $stmtTree = $db->prepare("SELECT id_t_groups FROM trees WHERE id_tree = :id LIMIT 1");
            $stmtTree->execute(["id" => $treeId]);
            $treeRow = $stmtTree->fetch();

            if (!$treeRow) {
                throw new InvalidArgumentException("Pohon tidak ditemukan untuk log pemantauan");
            }

            $groupId = (int) $treeRow["id_t_groups"];
            $photoPath = !empty($payload["photo_path"])
                ? $payload["photo_path"]
                : saveOfflinePhoto($payload["photo_base64"] ?? null);

            $stmtLog = $db->prepare("
                INSERT INTO tree_logs (
                    id_tree, id_t_groups, updated_by, photo_path, height_cm,
                    health_status, notes, captured_lat, captured_lng, captured_at, verification_status
                ) VALUES (
                    :id_tree, :id_group, :updated_by, :photo_path, :height_cm,
                    :health_status, :notes, :captured_lat, :captured_lng, :captured_at, 'pending'
                )
            ");
            $stmtLog->execute([
                "id_tree" => $treeId,
                "id_group" => $groupId,
                "updated_by" => $userId,
                "photo_path" => $photoPath,
                "height_cm" => $heightCm,
                "health_status" => $healthStatus,
                "notes" => $notes !== "" ? $notes : null,
                "captured_lat" => $capturedLat,
                "captured_lng" => $capturedLng,
                "captured_at" => $capturedAt
            ]);

            $stmtUpdateTree = $db->prepare("
                UPDATE trees SET current_status = :status WHERE id_tree = :id_tree
            ");
            $stmtUpdateTree->execute([
                "status" => $healthStatus,
                "id_tree" => $treeId
            ]);

            $affectedGroupIds[$groupId] = true;
            $syncedCount++;
        }
    }

    foreach (array_keys($affectedGroupIds) as $gid) {
        recalculateTreeGroupCounters($db, (int) $gid);
    }

    $db->commit();

    http_response_code(200);
    echo json_encode([
        "success" => true,
        "message" => "$syncedCount data antrean berhasil disinkronkan",
        "data" => ["synced_count" => $syncedCount]
    ]);
} catch (InvalidArgumentException $e) {
    if (isset($db) && $db->inTransaction()) {
        $db->rollBack();
    }
    http_response_code(422);
    echo json_encode(["success" => false, "message" => $e->getMessage()]);
} catch (PDOException $e) {
    if (isset($db) && $db->inTransaction()) {
        $db->rollBack();
    }
    error_log($e->getMessage());

    if ($e->getCode() === "23000") {
        http_response_code(409);
        echo json_encode([
            "success" => false,
            "message" => "Konflik data atau referensi tidak valid saat sinkronisasi"
        ]);
        exit;
    }

    http_response_code(500);
    echo json_encode(["success" => false, "message" => "Terjadi kesalahan server"]);
}