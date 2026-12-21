<?php
try {
    $pdo = new PDO(
        'mysql:host=db;dbname=skillnest;charset=utf8mb4',
         'root', 
         'root'
         );
    $version = $pdo->query('SELECT VERSION()')->fetchColumn();
    echo "Connexion réussie ! Version de MySQL : " . $version;
} catch (PDOException $e) {
    echo "Erreur : " . $e->getMessage();
}