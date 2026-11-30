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
    $user = authenticateUser($db);

    $stmtLoc = $db->query("
        SELECT pl.name
        FROM trees t
        INNER JOIN plant_locations pl ON t.id_p_location = pl.id_p_location
        ORDER BY t.planted_at DESC
        LIMIT 1
    ");
    $activeLocRow = $stmtLoc->fetch();

    if (!$activeLocRow) {
        $stmtFallback = $db->query("
            SELECT name FROM plant_locations ORDER BY id_p_location DESC LIMIT 1
        ");
        $activeLocRow = $stmtFallback->fetch();
    }

    $activeLocation = $activeLocRow["name"] ?? "Belum ada lokasi aktif";

    $stmtTrees = $db->query("
        SELECT
            COUNT(*) AS total_trees,
            COALESCE(SUM(CASE WHEN current_status = 'sehat' THEN 1 ELSE 0 END), 0) AS healthy_count,
            COALESCE(SUM(CASE WHEN current_status = 'butuh_perawatan' THEN 1 ELSE 0 END), 0) AS needs_care_count,
            COALESCE(SUM(CASE WHEN current_status = 'mati' THEN 1 ELSE 0 END), 0) AS dead_count
        FROM trees
        WHERE verification_status != 'rejected'
    ");
    $treeStats = $stmtTrees->fetch();

    $stmtGroups = $db->query("SELECT COUNT(*) AS total_groups FROM tree_groups");
    $groupStats = $stmtGroups->fetch();

    $stmtRecent = $db->query("
        SELECT * FROM (
            SELECT
                CONCAT('log_', tl.id_t_logs) AS id,
                tl.id_tree,
                t.tree_code,
                t.species,
                COALESCE(tg.group_name, 'Tanpa Grup') AS group_name,
                tl.health_status,
                tl.verification_status,
                'synced' AS sync_status,
                tl.captured_at AS recorded_at
            FROM tree_logs tl
            INNER JOIN trees t ON tl.id_tree = t.id_tree
            LEFT JOIN tree_groups tg ON tl.id_t_groups = tg.id_t_groups

            UNION ALL

            SELECT
                CONCAT('tree_', t.id_tree) AS id,
                t.id_tree,
                t.tree_code,
                t.species,
                COALESCE(tg.group_name, 'Tanpa Grup') AS group_name,
                t.current_status AS health_status,
                t.verification_status,
                'synced' AS sync_status,
                t.planted_at AS recorded_at
            FROM trees t
            LEFT JOIN tree_groups tg ON t.id_t_groups = tg.id_t_groups
        ) AS recent_combined
        ORDER BY recorded_at DESC
        LIMIT 5
    ");
    $recentActivities = $stmtRecent->fetchAll();

    http_response_code(200);
    echo json_encode([
        "success" => true,
        "message" => "Ringkasan dashboard berhasil dimuat",
        "data" => [
            "active_location" => $activeLocation,
            "total_trees" => (int) ($treeStats["total_trees"] ?? 0),
            "total_groups" => (int) ($groupStats["total_groups"] ?? 0),
            "healthy_count" => (int) ($treeStats["healthy_count"] ?? 0),
            "needs_care_count" => (int) ($treeStats["needs_care_count"] ?? 0),
            "dead_count" => (int) ($treeStats["dead_count"] ?? 0),
            "recent_activities" => $recentActivities
        ]
    ]);
} catch (PDOException $e) {
    error_log($e->getMessage());
    http_response_code(500);
    echo json_encode(["success" => false, "message" => "Terjadi kesalahan server"]);
}