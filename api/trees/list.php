<?php

require_once __DIR__ . "/../cors.php";
require_once __DIR__ . "/../../config/database.php";
require_once __DIR__ . "/../../middleware/auth_middleware.php";

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    http_response_code(405);
    echo json_encode(["success" => false, "message" => "Method tidak diizinkan"]);
    exit;
}

try {
    $database = new Database();
    $db = $database->connect();

    authenticateUser($db);

    $conditions = [];
    $params = [];

    $status = $_GET["status"] ?? "";
    if ($status !== "") {
        if (!in_array($status, ["sehat", "butuh_perawatan", "mati"], true)) {
            http_response_code(422);
            echo json_encode(["success" => false, "message" => "Filter status tidak valid"]);
            exit;
        }
        $conditions[] = "t.current_status = :status";
        $params["status"] = $status;
    }

    $idGroup = $_GET["id_t_groups"] ?? "";
    if ($idGroup !== "") {
        if (!ctype_digit((string) $idGroup) || (int) $idGroup <= 0) {
            http_response_code(400);
            echo json_encode(["success" => false, "message" => "Filter id_t_groups tidak valid"]);
            exit;
        }
        $conditions[] = "t.id_t_groups = :id_t_groups";
        $params["id_t_groups"] = (int) $idGroup;
    }

    $idLocation = $_GET["id_p_location"] ?? "";
    if ($idLocation !== "") {
        if (!ctype_digit((string) $idLocation) || (int) $idLocation <= 0) {
            http_response_code(400);
            echo json_encode(["success" => false, "message" => "Filter id_p_location tidak valid"]);
            exit;
        }
        $conditions[] = "t.id_p_location = :id_p_location";
        $params["id_p_location"] = (int) $idLocation;
    }

    $whereClause = count($conditions) > 0
        ? "WHERE " . implode(" AND ", $conditions)
        : "";

    $stmt = $db->prepare("
        SELECT
            t.*,
            pl.name AS location_name,
            tg.group_name,
            u.name AS planter_name
        FROM trees t
        JOIN plant_locations pl
            ON t.id_p_location = pl.id_p_location
        JOIN tree_groups tg
            ON t.id_t_groups = tg.id_t_groups
        JOIN users u
            ON t.planted_by = u.id_user
        $whereClause
        ORDER BY t.planted_at DESC
    ");

    $stmt->execute($params);

    echo json_encode([
        "success" => true,
        "message" => "Data pohon berhasil diambil",
        "data" => $stmt->fetchAll(PDO::FETCH_ASSOC)
    ]);

} catch (PDOException $e) {
    error_log($e->getMessage());
    http_response_code(500);
    echo json_encode(["success" => false, "message" => "Terjadi kesalahan server"]);
}
