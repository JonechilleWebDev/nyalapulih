<?php

function findPlantLocationByNormalizedName(PDO $db, string $name, bool $lock = false): ?array
{
    $sql = "
        SELECT id_p_location, name
        FROM plant_locations
        WHERE normalized_name = LOWER(TRIM(:name))
        LIMIT 1
    ";

    if ($lock && $db->getAttribute(PDO::ATTR_DRIVER_NAME) === "mysql") {
        $sql .= " FOR UPDATE";
    }

    $query = $db->prepare($sql);
    $query->execute(["name" => $name]);
    $location = $query->fetch(PDO::FETCH_ASSOC);

    return $location ?: null;
}

function resolveTreeGroupLocation(PDO $db, array $data, $lat, $lng): array
{
    $legacyLocationId = $data["id_p_location"] ?? null;

    if ($legacyLocationId !== null && $legacyLocationId !== "") {
        $idLocation = filter_var($legacyLocationId, FILTER_VALIDATE_INT);

        if ($idLocation === false || $idLocation < 1) {
            throw new InvalidArgumentException("ID lokasi penanaman tidak valid");
        }

        $query = $db->prepare(
            "SELECT id_p_location, name
             FROM plant_locations
             WHERE id_p_location = :id
             LIMIT 1"
        );
        $query->execute(["id" => $idLocation]);
        $location = $query->fetch(PDO::FETCH_ASSOC);

        if (!$location) {
            throw new InvalidArgumentException("Lokasi penanaman tidak ditemukan");
        }

        return [
            "id_p_location" => (int) $location["id_p_location"],
            "location_name" => $location["name"]
        ];
    }

    $name = $data["location_name"] ?? null;
    if (!is_string($name)) {
        throw new InvalidArgumentException("Nama lokasi wajib diisi");
    }

    $name = trim($name);
    if ($name === "") {
        throw new InvalidArgumentException("Nama lokasi wajib diisi");
    }

    if (preg_match_all("/./us", $name, $matches) === false) {
        throw new InvalidArgumentException("Nama lokasi harus menggunakan teks UTF-8 yang valid");
    }

    if (count($matches[0]) > 150) {
        throw new InvalidArgumentException("Nama lokasi maksimal 150 karakter");
    }

    $location = findPlantLocationByNormalizedName($db, $name);
    if ($location) {
        return [
            "id_p_location" => (int) $location["id_p_location"],
            "location_name" => $location["name"]
        ];
    }

    try {
        $insert = $db->prepare(
            "INSERT INTO plant_locations
                (name, region, description, center_lat, center_lng)
             VALUES
                (:name, NULL, NULL, :lat, :lng)"
        );
        $insert->execute([
            "name" => $name,
            "lat" => $lat,
            "lng" => $lng
        ]);

        return [
            "id_p_location" => (int) $db->lastInsertId(),
            "location_name" => $name
        ];
    } catch (PDOException $e) {
        // A concurrent request may have inserted the same normalized name.
        $location = findPlantLocationByNormalizedName($db, $name, true);
        if (!$location) {
            throw $e;
        }

        return [
            "id_p_location" => (int) $location["id_p_location"],
            "location_name" => $location["name"]
        ];
    }
}

function createTreeGroupRecord(
    PDO $db,
    int $userId,
    array $data,
    $lat,
    $lng,
    string $plantedAt
): array {
    $groupName = isset($data["group_name"]) && is_string($data["group_name"])
        ? trim($data["group_name"])
        : "";
    $species = isset($data["species"]) && is_string($data["species"])
        ? trim($data["species"])
        : "";

    if ($groupName === "" || $species === "") {
        throw new InvalidArgumentException("Nama kelompok dan jenis bibit wajib diisi");
    }

    $location = resolveTreeGroupLocation($db, $data, $lat, $lng);

    $insert = $db->prepare(
        "INSERT INTO tree_groups
            (
                id_p_location,
                created_by,
                group_name,
                species,
                total_planted,
                alive_count,
                center_lat,
                center_lng,
                planted_at
            )
         VALUES
            (:location, :created_by, :group_name, :species, 0, 0, :lat, :lng, :planted_at)"
    );
    $insert->execute([
        "location" => $location["id_p_location"],
        "created_by" => $userId,
        "group_name" => $groupName,
        "species" => $species,
        "lat" => $lat,
        "lng" => $lng,
        "planted_at" => $plantedAt
    ]);

    return [
        "id_t_groups" => (int) $db->lastInsertId(),
        "id_p_location" => $location["id_p_location"],
        "location_name" => $location["location_name"],
        "created_by" => $userId,
        "group_name" => $groupName,
        "species" => $species,
        "total_planted" => 0,
        "alive_count" => 0,
        "center_lat" => $lat,
        "center_lng" => $lng,
        "planted_at" => $plantedAt
    ];
}

function createSyncedTreeGroup(
    PDO $db,
    int $userId,
    array $data,
    $lat,
    $lng,
    string $plantedAt,
    array &$tempGroupMap,
    $tempGroupId
): int {
    $group = createTreeGroupRecord($db, $userId, $data, $lat, $lng, $plantedAt);
    $tempGroupId = (string) ($tempGroupId ?? "");

    if ($tempGroupId !== "") {
        $tempGroupMap[$tempGroupId] = $group["id_t_groups"];
    }

    return $group["id_t_groups"];
}
