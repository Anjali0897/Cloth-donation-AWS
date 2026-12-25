<?php
session_start();
function db(): PDO {
    static $p;
    $o=[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION];
    if ($ca=getenv('DB_SSL_CA')) $o[PDO::MYSQL_ATTR_SSL_CA]=$ca;
    return $p ??= new PDO('mysql:host='.getenv('DB_HOST').';dbname='.getenv('DB_NAME').';charset=utf8mb4', (string)getenv('DB_USER'), (string)getenv('DB_PASSWORD'), $o);
}
function e($s){ return htmlspecialchars((string)$s, ENT_QUOTES); }
function token(){ return $_SESSION['t'] ??= bin2hex(random_bytes(16)); }
function check(){ if (!hash_equals(token(), (string)($_POST['t'] ?? ''))) { http_response_code(400); exit('The form expired. Go back and reload.'); } }
function cut($s){ return preg_match('/^.{0,60}/us', trim((string)$s), $m) ? $m[0] : ''; }
function val($k){ return cut($_POST[$k] ?? ''); }
