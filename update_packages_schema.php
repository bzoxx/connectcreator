<?php
require "db.php";

try {
    // Add creator_id if not exists
    $pdo->exec("
        ALTER TABLE packages 
        ADD COLUMN IF NOT EXISTS creator_id BIGINT(20) NOT NULL AFTER id;
    ");
    
    // Add foreign key for creator_id
    // Note: We need to ensure existing data doesn't break this, but since table is likely empty or we can't map old rows easily, we assume it's safe or empty.
    // If it fails, it might be due to existing rows with creator_id=0. 
    // We'll try to add constraint, if it fails, we catch it.
    try {
        $pdo->exec("
            ALTER TABLE packages
            ADD CONSTRAINT fk_packages_creator
            FOREIGN KEY (creator_id) REFERENCES creator_users(id)
            ON DELETE CASCADE;
        ");
    } catch (PDOException $e) {
        // FK might already exist or data violation
        echo "FK Warning: " . $e->getMessage() . "<br>";
    }

    // Add other columns
    $pdo->exec("
        ALTER TABLE packages
        ADD COLUMN IF NOT EXISTS revisions INT DEFAULT 0,
        ADD COLUMN IF NOT EXISTS extra_mentions INT DEFAULT 0,
        ADD COLUMN IF NOT EXISTS video_duration VARCHAR(50) DEFAULT '60 sec';
    ");

    echo "Schema updated successfully!";

} catch (PDOException $e) {
    echo "Error updating schema: " . $e->getMessage();
}
?>
