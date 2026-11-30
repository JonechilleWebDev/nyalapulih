<?php
require_once __DIR__ . "/../cors.php";
require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../middleware/auth_middleware.php";
require_once __DIR__ . "/../../middleware/tree_group_helpers.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Method not allowed"
    ]);
    exit;
}

$data = json_decode(file_get_contents("php://input"), true);

if (!is_array($data)) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Format JSON tidak valid"
    ]);
    exit;
}

$groupName = isset($data["group_name"]) && is_string($data["group_name"])
    ? trim($data["group_name"])
    : "";
$species = isset($data["species"]) && is_string($data["species"])
    ? trim($data["species"])
    : "";
$lat = $data["center_lat"] ?? null;
$lng = $data["center_lng"] ?? null;
$plantedAt = $data["planted_at"] ?? "";

if (
    $groupName === "" ||
    $species === "" ||
    !is_numeric($lat) ||
    !is_numeric($lng) ||
    !is_string($plantedAt)
) {
    http_response_code(422);
    echo json_encode([
        "success" => false,
        "message" => "Data kelompok tidak lengkap atau tidak valid"
    ]);
    exit;
}

// Validasi koordinat
if (
    !is_finite((float) $lat) ||
    !is_finite((float) $lng) ||
    (float) $lat < -90 || (float) $lat > 90 ||
    (float) $lng < -180 || (float) $lng > 180
) {
    http_response_code(422);
    echo json_encode([
        "success" => false,
        "message" => "Koordinat tidak valid"
    ]);
    exit;
}

// Validasi format tanggal
$date = DateTime::createFromFormat(
    '!Y-m-d H:i:s',
    $plantedAt
);

if (
    !$date ||
    $date->format("Y-m-d H:i:s") !== $plantedAt
) {
    http_response_code(422);
    echo json_encode([
        "success" => false,
        "message" => "Format planted_at harus YYYY-MM-DD HH:MM:SS"
    ]);
    exit;
}

try {
    $database = new Database();
    $db = $database->connect();

    // Ambil identitas pengguna dari token
    $user = authenticateUser($db);

    $db->beginTransaction();
    $group = createTreeGroupRecord(
        $db,
        (int) $user["id_user"],
        $data,
        $lat,
        $lng,
        $plantedAt
    );
    $db->commit();

    http_response_code(201);
    echo json_encode([
        "success" => true,
        "message" => "Kelompok pohon berhasil dibuat",
        "data" => $group
    ]);

} catch (InvalidArgumentException $e) {
    if (isset($db) && $db->inTransaction()) {
        $db->rollBack();
    }

    http_response_code(422);
    echo json_encode([
        "success" => false,
        "message" => $e->getMessage()
    ]);
} catch (PDOException $e) {
    if (isset($db) && $db->inTransaction()) {
        $db->rollBack();
    }
    error_log("Tree Groups Create Error: " . $e->getMessage());

    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Terjadi kesalahan server"
    ]);
}
