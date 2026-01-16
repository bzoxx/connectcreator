<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");
require "db.php";

$data = json_decode(file_get_contents("php://input"), true);

$role = $data['role'] ?? null; // creator | sponsor
$phone = $data['phone'] ?? null;
$password = $data['password'] ?? null;
$username = $data['username'] ?? null;

if (!$role || !$phone || !$password || !$username) {
    http_response_code(400);
    echo json_encode([
        "status" => false,
        "message" => "Missing required fields"
    ]);
    exit;
}

$hashedPassword = password_hash($password, PASSWORD_BCRYPT);
$otp = rand(100000, 999999);
$otpExpiry = date("Y-m-d H:i:s", strtotime("+5 minutes"));

try {

    if ($role === "creator") {

        // Check if phone or username exists
        $check = $pdo->prepare("SELECT id FROM creator_users WHERE phone = ? OR username = ?");
        $check->execute([$phone, $username]);

        if ($check->fetch()) {
            echo json_encode([
                "status" => false,
                "message" => "Phone or username already exists"
            ]);
            exit;
        }

        $stmt = $pdo->prepare("
            INSERT INTO creator_users 
            (phone, password, username, full_name, tiktok_username, followers_estimate, is_verified)
            VALUES (?, ?, ?, ?, ?, ?, 1)
        ");

        $stmt->execute([
            $phone,
            $hashedPassword,
            $username,
            $data['full_name'] ?? null,
            $data['tiktok_username'] ?? null,
            $data['followers_estimate'] ?? 0
        ]);

    } elseif ($role === "sponsor") {

        $check = $pdo->prepare("SELECT id FROM sponsor_users WHERE phone = ? OR username = ?");
        $check->execute([$phone, $username]);

        if ($check->fetch()) {
            echo json_encode([
                "status" => false,
                "message" => "Phone or username already exists"
            ]);
            exit;
        }

        if (empty($data['company_name'])) {
            echo json_encode([
                "status" => false,
                "message" => "Company name is required"
            ]);
            exit;
        }

        $stmt = $pdo->prepare("
            INSERT INTO sponsor_users
            (phone, password, username, company_name, tiktok_username, is_verified)
            VALUES (?, ?, ?, ?, ?, 1)
        ");

        $stmt->execute([
            $phone,
            $hashedPassword,
            $username,
            $data['company_name'],
            $data['tiktok_username'] ?? null
        ]);

    } else {
        echo json_encode([
            "status" => false,
            "message" => "Invalid role"
        ]);
        exit;
    }

    echo json_encode([
        "status" => true,
        "message" => "Signup successful. OTP sent.",
        "otp_debug" => $otp // REMOVE IN PRODUCTION
    ]);

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        "status" => false,
        "message" => "Signup failed"
    ]);
}
