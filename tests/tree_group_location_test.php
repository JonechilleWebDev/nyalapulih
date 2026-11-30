<?php

require_once __DIR__ . "/../middleware/tree_group_helpers.php";

function assertSameValue($expected, $actual, string $message): void
{
    if ($expected !== $actual) {
        throw new RuntimeException(
            $message . ": expected " . var_export($expected, true)
            . ", got " . var_export($actual, true)
        );
    }
}

function assertThrows(callable $callback, string $message): void
{
    try {
        $callback();
    } catch (InvalidArgumentException $e) {
        return;
    }

    throw new RuntimeException($message);
}

$db = new PDO("sqlite::memory:");
$db->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
$db->exec("
    CREATE TABLE plant_locations (
        id_p_location INTEGER PRIMARY KEY AUTOINCREMENT,
        name VARCHAR(150) NOT NULL,
        normalized_name VARCHAR(150) GENERATED ALWAYS AS (lower(trim(name))) STORED UNIQUE,
        region VARCHAR(120) NULL,
        description TEXT NULL,
        center_lat DECIMAL(10, 8) NOT NULL,
        center_lng DECIMAL(11, 8) NOT NULL
    )
");
$db->exec("
    CREATE TABLE tree_groups (
        id_t_groups INTEGER PRIMARY KEY AUTOINCREMENT,
        id_p_location INTEGER NOT NULL,
        created_by INTEGER NOT NULL,
        group_name VARCHAR(150) NOT NULL,
        species VARCHAR(100) NOT NULL,
        total_planted INTEGER NOT NULL DEFAULT 0,
        alive_count INTEGER NOT NULL DEFAULT 0,
        center_lat DECIMAL(10, 8) NOT NULL,
        center_lng DECIMAL(11, 8) NOT NULL,
        planted_at DATETIME NOT NULL,
        CHECK (created_by = 7)
    )
");

$baseData = [
    "group_name" => "Kelompok Utara",
    "species" => "Mangrove",
    "location_name" => "Pantai Baru"
];
$db->beginTransaction();
$firstGroup = createTreeGroupRecord($db, 7, $baseData, -6.2, 106.8, "2026-11-30 10:00:00");
$db->commit();
assertSameValue(1, $firstGroup["id_p_location"], "Manual location should be inserted");
assertSameValue(1, $firstGroup["id_t_groups"], "Group ID should be returned");

$db->beginTransaction();
$sameNameData = $baseData;
$sameNameData["location_name"] = "  PANTAI BARU ";
$secondGroup = createTreeGroupRecord($db, 7, $sameNameData, -6.3, 106.9, "2026-11-30 11:00:00");
$db->commit();
assertSameValue($firstGroup["id_p_location"], $secondGroup["id_p_location"], "Normalized name should reuse the location");
assertSameValue(1, (int) $db->query("SELECT COUNT(*) FROM plant_locations")->fetchColumn(), "Duplicate location should not be inserted");

$db->exec("
    INSERT INTO plant_locations (name, region, description, center_lat, center_lng)
    VALUES ('Lokasi Lama', NULL, NULL, 1, 2)
");
$legacyData = $baseData;
$legacyData["id_p_location"] = 2;
unset($legacyData["location_name"]);
$legacyGroup = createTreeGroupRecord($db, 7, $legacyData, 1, 2, "2026-11-30 12:00:00");
assertSameValue(2, $legacyGroup["id_p_location"], "Legacy location ID should remain supported");

$emptyLocationData = $baseData;
$emptyLocationData["location_name"] = "  ";
assertThrows(
    function () use ($db, $emptyLocationData): void {
        createTreeGroupRecord($db, 7, $emptyLocationData, 0, 0, "2026-11-30 13:00:00");
    },
    "An empty location name should be rejected"
);

$db->beginTransaction();
try {
    createTreeGroupRecord(
        $db,
        8,
        [
            "location_name" => "Lokasi Harus Rollback",
            "group_name" => "Kelompok Gagal",
            "species" => "Mangrove"
        ],
        0,
        0,
        "2026-11-30 13:30:00"
    );
    throw new RuntimeException("A failed group insert should raise a database error");
} catch (PDOException $e) {
    $db->rollBack();
}
assertSameValue(2, (int) $db->query("SELECT COUNT(*) FROM plant_locations")->fetchColumn(), "Failed group creation should roll back its new location");

$tempGroupMap = [];
$db->beginTransaction();
$syncedGroupId = createSyncedTreeGroup(
    $db,
    7,
    [
        "location_name" => "Lokasi Offline",
        "group_name" => "Kelompok Offline",
        "species" => "Mangrove"
    ],
    -6.4,
    107.0,
    "2026-11-30 14:00:00",
    $tempGroupMap,
    "temp-group-1"
);
$db->commit();
assertSameValue($syncedGroupId, $tempGroupMap["temp-group-1"], "Offline temp_group_id should map to the created group");

echo "All tree group location tests passed\n";
