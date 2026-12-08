<?php

declare(strict_types=1);

return [
    'app_name' => 'VidDrop Studio API',
    'version' => '2.0.0',
    'app_secret' => getenv('VIDDROP_APP_SECRET') ?: 'vd_prod_9f8e7d6c5b4a3210fedcba9876543210',
    'require_signature' => (getenv('VIDDROP_REQUIRE_SIGNATURE') ?: 'true') === 'true',
    'rate_limit_per_minute' => (int) (getenv('VIDDROP_RATE_LIMIT') ?: 30),
    'allowed_origins' => ['*'],
];

