# VidDrop Studio — High-Security PHP 8 Backend (cPanel Ready)

Backend API ringan berbasis **PHP 8.x + cURL** yang dirancang khusus agar langsung berjalan lancar di shared hosting **cPanel** (misalnya `https://dimaserlan.my.id/downloader`) tanpa memerlukan Node.js, Python, atau akses root.

## Fitur Keamanan Tingkat Tinggi

- **HMAC-SHA256 Request Signing + Anti-Replay (`SecurityGuard.php`)**:
  - Setiap request API wajib menyertakan `X-VidDrop-Timestamp`, `X-VidDrop-Nonce`, dan `X-VidDrop-Signature` (`HMAC-SHA256(timestamp.nonce.METHOD.path.body, app_secret)`).
  - Timestamp kedaluwarsa otomatis setelah **±300 detik** dan diverifikasi menggunakan `hash_equals()` (timing-safe).
- **SSRF Protection**:
  - Memblokir protokol non-HTTP/HTTPS, `localhost`, `.local`, serta seluruh rentang IP privat/reserved (`127.0.0.0/8`, `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`, `169.254.0.0/16`, `::1`).
- **Rate Limiter Per-IP**:
  - Batas default **30 request/menit per IP** dengan respon `429 Too Many Requests`.
- **Hardened `.htaccess`**:
  - Memblokir akses langsung ke `config.php`, `.env`, `.htaccess`, `src/`, dan `storage/`, serta menyertakan header `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, dan `Referrer-Policy: no-referrer`.

## Cara Deploy ke cPanel (`dimaserlan.my.id/downloader`)

1. Login ke **cPanel** (`haruman.iixcp.rumahweb.net:2083`) → buka **File Manager**.
2. Masuk ke `public_html/` lalu buat folder **`downloader`**.
3. Upload **`viddrop-backend-cpanel.zip`** (dari [Releases](https://github.com/DimNih/video_downloader/releases)) ke dalam `public_html/downloader/` lalu klik **Extract**.
4. Pastikan file `.htaccess`, `index.php`, `config.php`, dan folder `src/` berada langsung di `public_html/downloader/`.
5. Verifikasi deployment dengan membuka `https://dimaserlan.my.id/downloader/health` — harus mengembalikan JSON `{"ok":true,"service":"VidDrop Studio API",...}`.

## Uji Lokal

```bash
php backend/tests/test_backend.php
```

