<?php require __DIR__.'/config.php';
if($_SERVER['REQUEST_METHOD']!=='POST'||empty($_SESSION['admin'])){http_response_code(403);exit('Not allowed');}
check(); db()->prepare('DELETE FROM donors WHERE id=?')->execute([(int)$_POST['id']]); header('Location: /indexadmin.php');
