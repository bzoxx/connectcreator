<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");
require "db.php";

$method = $_SERVER['REQUEST_METHOD'];
$data = json_decode(file_get_contents("php://input"), true);
$action = $data['action'] ?? $_GET['action'] ?? '';

if ($method === 'POST') {
    if ($action === 'create_chat') {
        // Init chat between sponsor and creator
        $sponsorId = $data['sponsor_id'];
        $creatorId = $data['creator_id'];

        if (!$sponsorId || !$creatorId) {
             echo json_encode(["status" => false, "message" => "Missing IDs"]);
             exit;
        }

        // Check if exists
        $stmt = $pdo->prepare("SELECT id FROM chats WHERE sponsor_id = ? AND creator_id = ?");
        $stmt->execute([$sponsorId, $creatorId]);
        $existing = $stmt->fetch(PDO::FETCH_ASSOC);

        if ($existing) {
             echo json_encode(["status" => true, "id" => $existing['id'], "msg" => "Chat exists"]);
        } else {
             $stmt = $pdo->prepare("INSERT INTO chats (sponsor_id, creator_id) VALUES (?, ?)");
             if ($stmt->execute([$sponsorId, $creatorId])) {
                 echo json_encode(["status" => true, "id" => $pdo->lastInsertId(), "msg" => "Chat created"]);
             } else {
                 echo json_encode(["status" => false, "message" => "Failed to create"]);
             }
        }
    } elseif ($action === 'send_message') {
        $chatId = $data['chat_id'];
        $senderType = $data['sender_type']; // 'sponsor' or 'creator'
        $senderId = $data['sender_id'];
        $message = $data['message'];

        if (!$chatId || !$message) {
            echo json_encode(["status" => false, "message" => "Missing data"]);
            exit;
        }

        try {
            $stmt = $pdo->prepare("INSERT INTO messages (chat_id, sender_type, sender_id, message) VALUES (?, ?, ?, ?)");
            $stmt->execute([$chatId, $senderType, $senderId, $message]);
            echo json_encode(["status" => true, "message" => "Sent"]);
        } catch (PDOException $e) {
            echo json_encode(["status" => false, "message" => "DB Error: " . $e->getMessage()]);
        }
    }
} elseif ($method === 'GET') {
    if ($action === 'get_messages') {
        $chatId = $_GET['chat_id'];
        $stmt = $pdo->prepare("SELECT * FROM messages WHERE chat_id = ? ORDER BY created_at ASC");
        $stmt->execute([$chatId]);
        echo json_encode(["status" => true, "data" => $stmt->fetchAll(PDO::FETCH_ASSOC)]);

    } elseif ($action === 'get_chats') {
        $userId = $_GET['user_id'];
        $role = $_GET['role']; // 'sponsor' or 'creator'

        if ($role === 'sponsor') {
            // Get chats for sponsor, include creator details
            $sql = "
                SELECT c.id as chat_id, c.creator_id as other_id, 
                       u.full_name as other_name, u.profile_image as other_image,
                       (SELECT message FROM messages WHERE chat_id = c.id ORDER BY created_at DESC LIMIT 1) as last_message,
                       (SELECT created_at FROM messages WHERE chat_id = c.id ORDER BY created_at DESC LIMIT 1) as last_time
                FROM chats c
                JOIN creator_users u ON c.creator_id = u.id
                WHERE c.sponsor_id = ?
                ORDER BY last_time DESC
            ";
        } else {
             // Get chats for creator, include sponsor details
            $sql = "
                SELECT c.id as chat_id, c.sponsor_id as other_id, 
                       u.company_name as other_name, u.company_logo as other_image,
                       (SELECT message FROM messages WHERE chat_id = c.id ORDER BY created_at DESC LIMIT 1) as last_message,
                       (SELECT created_at FROM messages WHERE chat_id = c.id ORDER BY created_at DESC LIMIT 1) as last_time
                FROM chats c
                JOIN sponsor_users u ON c.sponsor_id = u.id
                WHERE c.creator_id = ?
                ORDER BY last_time DESC
            ";
        }
        
        $stmt = $pdo->prepare($sql);
        $stmt->execute([$userId]);
        $chats = $stmt->fetchAll(PDO::FETCH_ASSOC);
        
        // Debug: Log the result
        error_log("get_chats for user $userId ($role): " . json_encode($chats));
        
        echo json_encode(["status" => true, "data" => $chats]);
    }
}
?>
