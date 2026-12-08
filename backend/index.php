<?php

declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
header('X-Content-Type-Options: nosniff');
header('X-Frame-Options: DENY');

$config = require __DIR__ . '/config.php';
require_once __DIR__ . '/src/SecurityGuard.php';
require_once __DIR__ . '/src/ExtractorService.php';

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    header('Access-Control-Allow-Origin: *');
    header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type, X-VidDrop-Timestamp, X-VidDrop-Nonce, X-VidDrop-Signature');
    http_response_code(204);
    exit;
}

header('Access-Control-Allow-Origin: *');

$method = strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');
$requestPath = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/';
// Normalize base subdirectory (e.g. /downloader/api/extract -> /api/extract)
$scriptDir = rtrim(str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'] ?? '')), '/');
if ($scriptDir !== '' && $scriptDir !== '/' && str_starts_with($requestPath, $scriptDir)) {
    $requestPath = substr($requestPath, strlen($scriptDir)) ?: '/';
}
if (!str_starts_with($requestPath, '/')) {
    $requestPath = '/' . $requestPath;
}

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

