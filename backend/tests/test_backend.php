<?php

declare(strict_types=1);

require_once __DIR__ . '/../src/SecurityGuard.php';
require_once __DIR__ . '/../src/ExtractorService.php';

$config = require __DIR__ . '/../config.php';
$guard = new SecurityGuard($config, sys_get_temp_dir() . '/viddrop_rl_test_' . getmypid());

// 1. Test SSRF validation
$publicUrl = $guard->validatePublicUrl('https://www.tiktok.com/@tiktok/video/7106594312292453675');
assert(str_starts_with($publicUrl, 'https://'), 'Public URL should normalize');

// 2. Test HMAC signature verification
$ts = (string) time();
$nonce = 'testnonce1234';
$method = 'POST';
$path = '/api/extract';
$body = json_encode(['url' => $publicUrl]);
$payload = "$ts.$nonce.$method.$path.$body";
$sig = hash_hmac('sha256', $payload, $config['app_secret']);

$_SERVER['HTTP_X_VIDDROP_TIMESTAMP'] = $ts;
$_SERVER['HTTP_X_VIDDROP_NONCE'] = $nonce;
$_SERVER['HTTP_X_VIDDROP_SIGNATURE'] = $sig;
$guard->verifyRequestSignature($method, $path, (string) $body);
echo "[PASS] SecurityGuard HMAC-SHA256 & SSRF checks\n";

// 3. Test live TikTok & X extraction through PHP ExtractorService
$extractor = new ExtractorService();
$tt = $extractor->extract('https://www.tiktok.com/@tiktok/video/7106594312292453675');
assert(!empty($tt['formats']), 'TikTok formats should not be empty');
echo "[PASS] PHP ExtractorService TikTok: {$tt['title']} (" . count($tt['formats']) . " formats)\n";

$tw = $extractor->extract('https://x.com/SpaceX/status/1732824684683784516');
assert(!empty($tw['formats']), 'Twitter formats should not be empty');
echo "[PASS] PHP ExtractorService X/Twitter: {$tw['title']} (" . count($tw['formats']) . " formats)\n";

