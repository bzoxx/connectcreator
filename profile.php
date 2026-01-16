<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");
require "db.php";

$id = $_GET['id'] ?? null;
$role = $_GET['role'] ?? null; // creator | sponsor

if (!$id || !$role) {
    http_response_code(400);
    echo json_encode([
        "status" => false,
        "message" => "Missing required parameters"
    ]);
    exit;
}

try {
    if ($role === "creator") {
        $stmt = $pdo->prepare("SELECT id, username, phone, full_name, tiktok_username, followers_estimate, bio, profile_image, is_verified FROM creator_users WHERE id = ?");
    } elseif ($role === "sponsor") {
        $stmt = $pdo->prepare("SELECT id, username, phone, company_name, company_description, website, tiktok_username, company_logo as profile_image, is_verified FROM sponsor_users WHERE id = ?");
    } else {
        echo json_encode(["status" => false, "message" => "Invalid role"]);
        exit;
    }

    $stmt->execute([$id]);
    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($user) {
        // Add role to response for consistency
        $user['role'] = $role;
        echo json_encode(["status" => true, "data" => $user]);
    } else {
        echo json_encode(["status" => false, "message" => "User not found"]);
    }

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        "status" => false,
        "message" => "Server error: " . $e->getMessage()
    ]);
}
