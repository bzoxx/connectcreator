<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");
require "db.php";

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'POST') {
    // Apply to a campaign
    $data = json_decode(file_get_contents("php://input"), true);
    
    if (empty($data['creator_id']) || empty($data['campaign_id'])) {
         echo json_encode(["status" => false, "message" => "Missing required fields"]);
         exit;
    }

    try {
        // Check if already applied
        $checkStmt = $pdo->prepare("SELECT id FROM applications WHERE creator_id = ? AND campaign_id = ?");
        $checkStmt->execute([$data['creator_id'], $data['campaign_id']]);
        if ($checkStmt->rowCount() > 0) {
            echo json_encode(["status" => false, "message" => "Already applied"]);
            exit;
        }

        $stmt = $pdo->prepare("
            INSERT INTO applications 
            (creator_id, campaign_id, application_letter, status)
            VALUES (?, ?, ?, 'pending')
        ");
        
        $stmt->execute([
            $data['creator_id'],
            $data['campaign_id'],
            $data['application_letter'] ?? ''
        ]);
        
        echo json_encode(["status" => true, "message" => "Application submitted successfully"]);
    } catch (PDOException $e) {
        echo json_encode(["status" => false, "message" => "Database error: " . $e->getMessage()]);
    }

} elseif ($method === 'GET') {
    $userId = $_GET['user_id'] ?? null;
    $role = $_GET['role'] ?? null; // 'creator' or 'sponsor'
    
    if (!$userId || !$role) {
        echo json_encode(["status" => false, "message" => "User ID and Role required"]);
        exit;
    }

    try {
        if ($role === 'creator') {
            // Get applications made by this creator
            $stmt = $pdo->prepare("
                SELECT 
                    a.*, 
                    c.app_name, 
                    c.budget as campaign_budget,
                    s.company_name,
                    s.company_logo
                FROM applications a
                JOIN campaigns c ON a.campaign_id = c.id
                JOIN sponsor_users s ON c.sponsor_id = s.id
                WHERE a.creator_id = ?
                ORDER BY a.created_at DESC
            ");
            $stmt->execute([$userId]);
        } else {
            // Get applications received by this sponsor (via their campaigns)
            $stmt = $pdo->prepare("
                SELECT 
                    a.*, 
                    c.app_name, 
                    u.full_name as creator_name,
                    u.username as creator_username,
                    u.profile_image as creator_image,
                    u.tiktok_username
                FROM applications a
                JOIN campaigns c ON a.campaign_id = c.id
                JOIN creator_users u ON a.creator_id = u.id
                WHERE c.sponsor_id = ?
                ORDER BY a.created_at DESC
            ");
            $stmt->execute([$userId]);
        }
        
        $applications = $stmt->fetchAll(PDO::FETCH_ASSOC);
        echo json_encode(["status" => true, "data" => $applications]);

    } catch (PDOException $e) {
        echo json_encode(["status" => false, "message" => "Database error: " . $e->getMessage()]);
    }
}
