<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");
require "db.php";

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    try {
        // Fetch active campaigns joined with sponsor details for the feed
        // Using 'active' status as per schema
        $stmt = $pdo->prepare("
            SELECT 
                c.*, 
                s.company_name, 
                s.company_logo 
            FROM campaigns c
            JOIN sponsor_users s ON c.sponsor_id = s.id
            WHERE c.status = 'active'
            ORDER BY c.created_at DESC
        ");
        $stmt->execute();
        $campaigns = $stmt->fetchAll(PDO::FETCH_ASSOC);
        
        echo json_encode(["status" => true, "data" => $campaigns]);
    } catch (PDOException $e) {
        echo json_encode(["status" => false, "message" => "Database error: " . $e->getMessage()]);
    }
}
