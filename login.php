<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");
// ini_set('display_errors', 0); error_reporting(E_ALL); 
require "db.php";

$data = json_decode(file_get_contents("php://input"), true);

$role = $data['role'] ?? null; // creator | sponsor
$phone = $data['phone'] ?? null;
$password = $data['password'] ?? null;

if (!$role || !$phone || !$password) {
    http_response_code(400);
    echo json_encode([
        "status" => false,
        "message" => "Missing required fields"
    ]);
    exit;
}

try {

    if ($role === "creator") {

        $stmt = $pdo->prepare("SELECT * FROM creator_users WHERE phone = ? LIMIT 1");
        $stmt->execute([$phone]);
        $user = $stmt->fetch();

    } elseif ($role === "sponsor") {

        $stmt = $pdo->prepare("SELECT * FROM sponsor_users WHERE phone = ? LIMIT 1");
        $stmt->execute([$phone]);
        $user = $stmt->fetch();

    } else {
        echo json_encode([
            "status" => false,
            "message" => "Invalid role"
        ]);
        exit;
    }

    if (!$user || !password_verify($password, $user['password'])) {
        echo json_encode([
            "status" => false,
            "message" => "Invalid phone or password"
        ]);
        exit;
    }

    if (!$user['is_active']) {
        echo json_encode([
            "status" => false,
            "message" => "Account is disabled"
        ]);
        exit;
    }

    echo json_encode([
        "status" => true,
        "message" => "Login successful",
        "user" => [
            "id" => $user['id'],
            "username" => $user['username'],
            "phone" => $user['phone'],
            "role" => $role,
            "is_verified" => $user['is_verified']
        ]
    ]);

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        "status" => false,
        "message" => "Login failed"
    ]);
}
