<?php

declare(strict_types=1);

final class SecurityGuard
{
    private string $secret;
    private bool $requireSignature;
    private int $rateLimit;
    private string $storageDir;

    public function __construct(array $config, string $storageDir)
    {
        $this->secret = (string) ($config['app_secret'] ?? '');
        $this->requireSignature = (bool) ($config['require_signature'] ?? true);
        $this->rateLimit = (int) ($config['rate_limit_per_minute'] ?? 30);
        $this->storageDir = rtrim($storageDir, '/');
        if (!is_dir($this->storageDir)) {
            @mkdir($this->storageDir, 0750, true);
        }
    }

    public function enforceRateLimit(string $clientIp): void
    {
        $key = hash('sha256', $clientIp);
        $file = $this->storageDir . '/rl_' . $key . '.json';
        $now = time();
        $windowStart = $now - 60;

        $timestamps = [];
        if (is_file($file)) {
            $decoded = json_decode((string) @file_get_contents($file), true);
            if (is_array($decoded)) {
                $timestamps = array_values(array_filter(
                    $decoded,
                    static fn ($ts): bool => is_int($ts) && $ts >= $windowStart
                ));
            }
        }

        if (count($timestamps) >= $this->rateLimit) {
            http_response_code(429);
            header('Retry-After: 60');
            echo json_encode([
                'ok' => false,
                'error' => 'Rate limit exceeded. Try again in 60 seconds.',
                'code' => 'rate_limited',
            ]);
            exit;
        }

        $timestamps[] = $now;
        @file_put_contents($file, json_encode($timestamps), LOCK_EX);
    }

    public function verifyRequestSignature(string $method, string $path, string $rawBody): void
    {
        if (!$this->requireSignature) {
            return;
        }

        $timestamp = $_SERVER['HTTP_X_VIDDROP_TIMESTAMP'] ?? '';
        $nonce = $_SERVER['HTTP_X_VIDDROP_NONCE'] ?? '';
        $signature = $_SERVER['HTTP_X_VIDDROP_SIGNATURE'] ?? '';

        if ($timestamp === '' || $nonce === '' || $signature === '') {
            $this->deny(401, 'Missing authentication headers.', 'missing_signature');
        }

        if (!ctype_digit($timestamp)) {
            $this->deny(401, 'Invalid timestamp.', 'invalid_timestamp');
        }

        $ts = (int) $timestamp;
        if (abs(time() - $ts) > 300) {
            $this->deny(401, 'Request timestamp expired.', 'expired_signature');
        }

        if (strlen($nonce) < 8 || strlen($nonce) > 64) {
            $this->deny(401, 'Invalid nonce.', 'invalid_nonce');
        }

        $payload = $timestamp . '.' . $nonce . '.' . strtoupper($method) . '.' . $path . '.' . $rawBody;
        $expected = hash_hmac('sha256', $payload, $this->secret);

        if (!hash_equals($expected, strtolower($signature))) {
            $this->deny(403, 'Invalid request signature.', 'invalid_signature');
        }
    }

    public function verifyDownloadQuery(string $url, string $timestamp, string $signature): void
    {
        if (!$this->requireSignature) {
            return;
        }
        if ($url === '' || $timestamp === '' || $signature === '' || !ctype_digit($timestamp)) {
            $this->deny(401, 'Missing or invalid download signature.', 'invalid_signature');
        }
        if (abs(time() - (int) $timestamp) > 600) {
            $this->deny(401, 'Download link expired.', 'expired_signature');
        }
        $payload = $timestamp . '.GET./api/download.' . $url;
        $expected = hash_hmac('sha256', $payload, $this->secret);
        if (!hash_equals($expected, strtolower($signature))) {
            $this->deny(403, 'Invalid download signature.', 'invalid_signature');
        }
    }

    /**
     * Validates URL format and blocks SSRF into localhost or private IP ranges.
     */
    public function validatePublicUrl(string $rawUrl): string
    {
        $url = trim($rawUrl);
        if ($url === '' || strlen($url) > 2048) {
            $this->deny(400, 'URL is empty or exceeds maximum length.', 'invalid_url');
        }

        if (!preg_match('#^https?://#i', $url)) {
            $url = 'https://' . $url;
        }

        $parts = parse_url($url);
        if (!is_array($parts) || empty($parts['scheme']) || empty($parts['host'])) {
            $this->deny(400, 'Malformed URL.', 'invalid_url');
        }

        $scheme = strtolower($parts['scheme']);
        if ($scheme !== 'http' && $scheme !== 'https') {
            $this->deny(400, 'Only HTTP/HTTPS URLs are allowed.', 'invalid_scheme');
        }

        $host = strtolower($parts['host']);
        if (in_array($host, ['localhost', '127.0.0.1', '::1', '0.0.0.0'], true) || str_ends_with($host, '.local')) {
            $this->deny(403, 'Private or local hosts are blocked.', 'ssrf_blocked');
        }

        // If host is a literal IP, verify it is public
        if (filter_var($host, FILTER_VALIDATE_IP)) {
            if (!filter_var($host, FILTER_VALIDATE_IP, FILTER_FLAG_NO_PRIV_RANGE | FILTER_FLAG_NO_RES_RANGE)) {
                $this->deny(403, 'Private or reserved IP addresses are blocked.', 'ssrf_blocked');
            }
        } else {
            // Resolve A record and check for private IP
            $ip = @gethostbyname($host);
            if ($ip !== $host && filter_var($ip, FILTER_VALIDATE_IP)) {
                if (!filter_var($ip, FILTER_VALIDATE_IP, FILTER_FLAG_NO_PRIV_RANGE | FILTER_FLAG_NO_RES_RANGE)) {
                    $this->deny(403, 'Target host resolves to a private IP.', 'ssrf_blocked');
                }
            }
        }

        return $url;
    }

    private function deny(int $status, string $message, string $code): never
    {
        http_response_code($status);
        echo json_encode([
            'ok' => false,
            'error' => $message,
            'code' => $code,
        ]);
        exit;
    }
}

