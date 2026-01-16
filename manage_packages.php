<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");
require "db.php";

$method = $_SERVER['REQUEST_METHOD'];
$data = json_decode(file_get_contents("php://input"), true);

if ($method === 'POST') {
    $action = $data['action'] ?? 'create';

    if ($action === 'create') {
        // Validate
        if (empty($data['creator_id']) || empty($data['package_name']) || empty($data['price'])) {
             echo json_encode(["status" => false, "message" => "Missing required fields"]);
             exit;
        }

        try {
            // Fix binding order - re-do properly
             $stmt = $pdo->prepare("
                INSERT INTO packages 
                (creator_id, package_name, price, offer_description, video_amount, duration_days, revisions, extra_mentions, video_duration)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            ");
             
             $stmt->execute([
                $data['creator_id'],
                $data['package_name'],
                $data['price'],
                $data['offer_description'] ?? '',
                $data['video_amount'] ?? 1,
                $data['duration_days'] ?? 7,
                $data['revisions'] ?? 0,
                $data['extra_mentions'] ?? 0,
                $data['video_duration'] ?? '60 sec'
            ]);

            echo json_encode(["status" => true, "message" => "Package created successfully"]);
        } catch (PDOException $e) {
            echo json_encode(["status" => false, "message" => "Database error: " . $e->getMessage()]);
        }
    } elseif ($action === 'update') {
         if (empty($data['id'])) {
             echo json_encode(["status" => false, "message" => "Package ID required"]);
             exit;
        }

        try {
            $sql = "UPDATE packages SET 
                    package_name = ?, price = ?, offer_description = ?, 
                    video_amount = ?, duration_days = ?, 
                    revisions = ?, extra_mentions = ?, video_duration = ?
                    WHERE id = ?";
            
            $stmt = $pdo->prepare($sql);
            $stmt->execute([
                $data['package_name'],
                $data['price'],
                $data['offer_description'] ?? '',
                $data['video_amount'] ?? 1,
                $data['duration_days'] ?? 7,
                $data['revisions'] ?? 0,
                $data['extra_mentions'] ?? 0,
                $data['video_duration'] ?? '60 sec',
                $data['id']
            ]);

            echo json_encode(["status" => true, "message" => "Package updated successfully"]);
        } catch (PDOException $e) {
            echo json_encode(["status" => false, "message" => "Database error: " . $e->getMessage()]);
        }

    } elseif ($action === 'delete') {
         if (empty($data['id'])) {
             echo json_encode(["status" => false, "message" => "Package ID required"]);
             exit;
        }
        
        try {
            $stmt = $pdo->prepare("DELETE FROM packages WHERE id = ?");
            $stmt->execute([$data['id']]);
            echo json_encode(["status" => true, "message" => "Package deleted successfully"]);
        } catch (PDOException $e) {
             echo json_encode(["status" => false, "message" => "Database error: " . $e->getMessage()]);
        }
    }

} elseif ($method === 'GET') {
    $creatorId = $_GET['creator_id'] ?? null;
    
    if (!$creatorId) {
        echo json_encode(["status" => false, "message" => "Creator ID required"]);
        exit;
    }

    try {
        $stmt = $pdo->prepare("SELECT * FROM packages WHERE creator_id = ? ORDER BY created_at DESC");
        $stmt->execute([$creatorId]);
        $packages = $stmt->fetchAll(PDO::FETCH_ASSOC);
        
        echo json_encode(["status" => true, "data" => $packages]);
    } catch (PDOException $e) {
        echo json_encode(["status" => false, "message" => "Database error"]);
    }
}
