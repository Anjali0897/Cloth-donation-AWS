<?php require_once __DIR__.'/config.php';
$q=db()->prepare('SELECT * FROM donors WHERE area LIKE ? ORDER BY id DESC LIMIT 50');
$q->execute(['%'.cut($_GET['area'] ?? '').'%']); $rows=$q->fetchAll(PDO::FETCH_ASSOC);
