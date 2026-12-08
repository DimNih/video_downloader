# Extractor & Download Specification

VidDrop Studio routes every submitted URL through `ExtractorOrchestrator` (`lib/features/downloader/data/extractors/extractor_orchestrator.dart`), which normalizes the URL, identifies the platform, and tries ordered extractors until a valid `VideoInfo` with at least one `VideoFormat` is returned.

## 1. URL Normalization & Platform Detection

Handled by `UrlValidator` (`lib/core/utils/url_validator.dart`):
- Prepends `https://` when the user omits the protocol (e.g. `youtu.be/abc`).
- Rejects empty strings, malformed hosts, and non-HTTP/HTTPS schemes with `InvalidUrlException`.
- Matches hostnames against `AppPlatforms.supported` (including subdomains like `vt.tiktok.com`, `m.youtube.com`, `mobile.twitter.com`).

## 2. Extractor Engines

### `YouTubeExtractor` (`youtube_explode_dart`)
- **Platforms:** `youtube.com`, `youtu.be`, `m.youtube.com`, `music.youtube.com`
- **Behavior:** Fetches video metadata and stream manifest natively in Dart without external scrapers.
- **Format Ordering:**
  1. Muxed video+audio streams (`MP4`), sorted highest resolution first.
  2. High-resolution video-only `MP4` streams (`1080p+`) marked `hasAudio: false`.
  3. Highest-bitrate audio-only stream marked `isAudioOnly: true`.

### `TikTokExtractor` (`TikWM API`)
- **Endpoint:** `https://www.tikwm.com/api/?url=<url>&hd=1`
- **Formats Returned:**
  - `HD No Watermark (MP4)` (`hdplay`, `hd_size`)
  - `No Watermark (MP4)` (`play`, `size`)
  - `Watermark (MP4)` (`wmplay`, `wm_size`)
  - `Audio Only (MP3)` (`music`, `isAudioOnly: true`)

### `TwitterExtractor` (`FxTwitter API`)
- **Endpoint:** `https://api.fxtwitter.com/<user>/status/<id>`
- **Behavior:** Parses `tweet.media.videos[0].formats`, skips `m3u8` playlists when direct `mp4` variants exist, maps bitrates to quality labels (`1080p`, `720p`, `480p`, `360p`), and reverses the list so the highest quality appears first.

### `DailymotionExtractor` (Player Metadata API)
- **Endpoint:** `https://www.dailymotion.com/player/metadata/video/<id>`
- **Behavior:** Supports both `/video/<id>` and `dai.ly/<id>` URLs, extracting `qualities` (`1080p`–`Auto`) and `posters` thumbnails.

### `InstagramExtractor` & `FacebookExtractor`
- **Instagram:** Normalizes `/reel/`, `/p/`, `/tv/` URLs to `/embed/captioned/` and extracts `og:video`, `og:video:secure_url`, or JSON `video_url`.
- **Facebook:** Parses `playable_url_quality_hd`, `browser_native_hd_url`, `playable_url`, and `og:video` from public watch pages.
- **Desktop Priority:** On Linux, macOS, and Windows, `ExtractorOrchestrator` places `YtDlpExtractor` **first** for Instagram, Facebook, and `other` URLs for higher reliability.

### `DirectUrlExtractor`
- **Extensions:** `.mp4`, `.webm`, `.mov`, `.mkv`, `.mp3`, `.m4a`
- **Behavior:** Wraps direct media links into a single `VideoInfo` without extra API round-trips.

### `YtDlpExtractor` (Desktop IO Only)
- **Availability:** Linux, macOS, Windows (`dart:io`); stubbed out on Web.
- **Binary Discovery:** Checks `~/.local/bin/yt-dlp`, `/usr/local/bin/yt-dlp`, `/usr/bin/yt-dlp`, and `yt-dlp` on `PATH`.
- **Command:** `yt-dlp --dump-single-json --no-playlist --no-warnings --no-check-certificates <url>`
- **Stream Selection:** Filters HTTP/HTTPS media streams, skips `mhtml` storyboards, and sorts muxed video+audio streams ahead of video-only and audio-only streams.

## 3. Download Service (`DownloadService`)

- **Native / Desktop (`download_service_io.dart`):**
  - Resolves `getDownloadsDirectory()` (falling back to `getApplicationDocumentsDirectory()`) and creates a `VidDrop/` subfolder.
  - Sanitizes the title via `Formatters.sanitizeFileName` (max 80 chars, strips illegal filesystem characters) and names files `<Title>_<Quality>.<ext>`.
  - Streams via `Dio.download` with real-time `(received, total)` progress callbacks and `CancelToken` support, verifying non-zero file size on completion.
- **Web (`download_service_stub.dart`) / External Mode:**
  - Opens the resolved direct download URL in the system browser/download manager via `url_launcher`.

