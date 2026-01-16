<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");
require "db.php";

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    
    // Validate
    if (empty($data['sponsor_id']) || empty($data['app_name']) || empty($data['budget'])) {
         echo json_encode(["status" => false, "message" => "Missing required fields"]);
         exit;
    }

    try {
        $stmt = $pdo->prepare("
            INSERT INTO campaigns 
            (sponsor_id, app_name, app_description, budget, deadline, video_amount, status)
            VALUES (?, ?, ?, ?, ?, ?, 'active')
        ");
        
        $stmt->execute([
            $data['sponsor_id'],
            $data['app_name'],
            $data['app_description'] ?? '',
            $data['budget'],
            $data['deadline'] ?? null,
            $data['video_amount'] ?? 1
        ]);
        
        echo json_encode(["status" => true, "message" => "Campaign created successfully"]);
    } catch (PDOException $e) {
        echo json_encode(["status" => false, "message" => "Database error: " . $e->getMessage()]);
    }

} elseif ($method === 'GET') {
    $sponsorId = $_GET['sponsor_id'] ?? null;
    
    if (!$sponsorId) {
        echo json_encode(["status" => false, "message" => "Sponsor ID required"]);
        exit;
    }

    try {
        $stmt = $pdo->prepare("SELECT * FROM campaigns WHERE sponsor_id = ? ORDER BY created_at DESC");
        $stmt->execute([$sponsorId]);
        $campaigns = $stmt->fetchAll(PDO::FETCH_ASSOC);
        
        echo json_encode(["status" => true, "data" => $campaigns]);
    } catch (PDOException $e) {
        echo json_encode(["status" => false, "message" => "Database error"]);
    }
}
