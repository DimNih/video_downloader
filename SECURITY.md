# Security Policy

## Scope

VidDrop Studio runs entirely on the user's device without a custom backend server or telemetry collection. Network requests are only sent to the target video platform/extractor APIs when the user submits a URL.

## Input & Filesystem Safety

- **URL Validation:** `UrlValidator.normalizeAndValidate` restricts inputs to `http` / `https` URIs with valid hostnames before any network or process call.
- **Process Execution:** `YtDlpExtractor` invokes `yt-dlp` using `Process.run` with an explicit argument list (no shell interpolation), preventing command injection from malformed URLs.
- **Filename Sanitization:** `Formatters.sanitizeFileName` strips path separators and reserved filesystem characters (`\ / : * ? " < > |`) before writing files into `Downloads/VidDrop/`.

## Reporting a Vulnerability

If you discover a security issue (such as a command-injection vector in `YtDlpExtractor`, path traversal in `DownloadService`, or unsafe URL handling), please open a private security advisory on GitHub or email `dimaserlansyah5@gmail.com`.

