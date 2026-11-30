<?php

require_once __DIR__ . "/../middleware/admin_middleware.php";

foreach (["admin", "relawan"] as $role) {
    if (!hasManagementAccess(["role" => $role])) {
        throw new RuntimeException("Role $role should have management access");
    }

    ob_start();
    requireManagementAccess(["role" => $role]);
    $output = ob_get_clean();

    if ($output !== "") {
        throw new RuntimeException("Role $role was unexpectedly denied");
    }
}

foreach (["", "unknown", null] as $role) {
    if (hasManagementAccess(["role" => $role])) {
        throw new RuntimeException("Unexpected role should not have management access");
    }
}

echo "All management access tests passed\n";
