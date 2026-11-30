<?php

function hasManagementAccess(array $user): bool
{
    return in_array($user["role"] ?? "", ["admin", "relawan"], true);
}

function requireManagementAccess(array $user): void
{
    if (!hasManagementAccess($user)) {
        http_response_code(403);
        echo json_encode([
            "success" => false,
            "message" => "Akses ditolak."
        ]);
        exit;
    }
}
