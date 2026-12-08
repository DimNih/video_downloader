<?php

declare(strict_types=1);

$config = require __DIR__ . '/config.php';
require_once __DIR__ . '/src/SecurityGuard.php';
require_once __DIR__ . '/src/ExtractorService.php';

$method = strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');
$requestPath = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/';
$scriptDir = rtrim(str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'] ?? '')), '/');
if ($scriptDir !== '' && $scriptDir !== '/' && str_starts_with($requestPath, $scriptDir)) {
    $requestPath = substr($requestPath, strlen($scriptDir)) ?: '/';
}
if (str_starts_with($requestPath, '/index.php')) {
    $requestPath = substr($requestPath, 10) ?: '/';
}
if (!str_starts_with($requestPath, '/')) {
    $requestPath = '/' . $requestPath;
}

// Serve Flutter Web UI if index.html is present at root
if ($method === 'GET' && ($requestPath === '/' || $requestPath === '') && is_file(__DIR__ . '/index.html')) {
    header('Content-Type: text/html; charset=utf-8');
    readfile(__DIR__ . '/index.html');
    exit;
}

header('Content-Type: application/json; charset=utf-8');
header('X-Content-Type-Options: nosniff');
header('X-Frame-Options: DENY');

if ($method === 'OPTIONS') {
    header('Access-Control-Allow-Origin: *');
    header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type, X-VidDrop-Timestamp, X-VidDrop-Nonce, X-VidDrop-Signature');
    http_response_code(204);
    exit;
}

header('Access-Control-Allow-Origin: *');

if ($method === 'GET' && ($requestPath === '/' || $requestPath === '/health')) {
    echo json_encode([
        'ok' => true,
        'service' => $config['app_name'],
        'version' => $config['version'],
        'php' => PHP_VERSION,
        'timestamp' => time(),
    ]);
    exit;
}

$guard = new SecurityGuard($config, __DIR__ . '/storage/ratelimit');
$clientIp = $_SERVER['HTTP_CF_CONNECTING_IP']
    ?? $_SERVER['HTTP_X_FORWARDED_FOR']
    ?? $_SERVER['REMOTE_ADDR']
    ?? '127.0.0.1';
$guard->enforceRateLimit((string) $clientIp);

// Signed streaming download proxy for Web clients (bypasses CDN CORS)
if ($method === 'GET' && $requestPath === '/api/download') {
    $rawUrl = (string) ($_GET['url'] ?? '');
    $ts = (string) ($_GET['ts'] ?? '');
    $sig = (string) ($_GET['sig'] ?? '');
    $rawName = (string) ($_GET['name'] ?? 'viddrop_video.mp4');

    $guard->verifyDownloadQuery($rawUrl, $ts, $sig);
    $safeUrl = $guard->validatePublicUrl($rawUrl);
    $safeName = preg_replace('/[^a-zA-Z0-9._-]/', '_', basename($rawName)) ?: 'viddrop_video.mp4';

    header_remove('Content-Type');
    header('Content-Type: application/octet-stream');
    header('Content-Disposition: attachment; filename="' . $safeName . '"');
    header('Cache-Control: no-store');

    $ch = curl_init($safeUrl);
    curl_setopt_array($ch, [
        CURLOPT_FOLLOWLOCATION => true,
        CURLOPT_MAXREDIRS => 5,
        CURLOPT_TIMEOUT => 300,
        CURLOPT_SSL_VERIFYPEER => true,
        CURLOPT_USERAGENT => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/128.0.0.0 Safari/537.36',
        CURLOPT_WRITEFUNCTION => static function ($ch, string $chunk): int {
            echo $chunk;
            if (ob_get_level() > 0) {
                @ob_flush();
            }
            flush();
            return strlen($chunk);
        },
    ]);
    curl_exec($ch);
    curl_close($ch);
    exit;
}

$rawBody = (string) file_get_contents('php://input');
$guard->verifyRequestSignature($method, $requestPath, $rawBody);

if ($method === 'POST' && $requestPath === '/api/extract') {
    $body = json_decode($rawBody, true);
    $rawUrl = is_array($body) ? (string) ($body['url'] ?? '') : '';
    $validatedUrl = $guard->validatePublicUrl($rawUrl);

    try {
        $service = new ExtractorService();
        $data = $service->extract($validatedUrl);
        echo json_encode([
            'ok' => true,
            'data' => $data,
        ]);
    } catch (Throwable $e) {
        http_response_code(422);
        echo json_encode([
            'ok' => false,
            'error' => $e->getMessage(),
            'code' => 'extraction_failed',
        ]);
    }
    exit;
}

http_response_code(404);
echo json_encode([
    'ok' => false,
    'error' => 'Endpoint not found.',
    'code' => 'not_found',
]);
