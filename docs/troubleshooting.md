# Troubleshooting

| Symptom | Likely Cause | Fix |
| :--- | :--- | :--- |
| `URL tidak boleh kosong` / `Format URL tidak valid` | Input is empty, missing domain, or uses a non-HTTP scheme | Paste a full `https://` link (e.g., `https://www.tiktok.com/...` or `youtu.be/...`) |
| `Video Instagram/Facebook tidak ditemukan` | Post is private, age-gated, or requires login cookies | On Desktop, install `yt-dlp` (`pipx install yt-dlp`) and ensure the post is public |
| `yt-dlp tidak ditemukan di sistem` | `yt-dlp` is not installed or not in `~/.local/bin` / `PATH` | Run `pipx install yt-dlp` (or `pip install --user yt-dlp`) and verify `yt-dlp --version` |
| YouTube extraction fails on a specific video | Age-restricted, live stream, or region-locked video | Retry on Desktop with `yt-dlp` updated (`pipx upgrade yt-dlp`) |
| Web build fails to fetch external APIs | Browser CORS policy blocks direct cross-origin requests from `localhost` | Run on **Linux / Windows / Android** for direct native HTTP without browser CORS restrictions |
| `flutter analyze` shows `package:flutter/material.dart` info lints | Flutter 3.50+ deprecation notice for `material.dart` | Informational only (0 errors, 0 warnings); `flutter test` runs normally |
| Download stops or returns empty file | CDN link expired or requires browser session | Click **Ambil Video** again to refresh the signed CDN URL, or use **Buka di Browser** |

## Collecting Diagnostic Information

```bash
flutter --version
yt-dlp --version
flutter doctor -v
flutter test test/unit/extractors_test.dart
flutter test test/integration/live_extractors_test.dart
```

