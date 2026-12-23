<?php
$inDocker = gethostbyname('db') !== 'db';
$server = getenv('DB_HOST') ?: ($inDocker ? 'db' : '127.0.0.1');
$port = getenv('DB_PORT') ?: ($inDocker ? '3306' : '3308');
$dbname = 'skillnest';
$username = 'root';
$password = 'root';

$dsn = "mysql:host=$server;port=$port;dbname=$dbname;charset=utf8mb4";

try {
    $pdo = new PDO($dsn, $username, $password, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
} catch (PDOException $e) {
    die('Erreur de connexion : ' . $e->getMessage());
}
