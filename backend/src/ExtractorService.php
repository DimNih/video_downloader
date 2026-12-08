<?php

declare(strict_types=1);

final class ExtractorService
{
    private const USER_AGENT = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36';

    public function extract(string $url): array
    {
        $host = strtolower((string) parse_url($url, PHP_URL_HOST));

        if ($this->matches($host, ['tiktok.com', 'vt.tiktok.com', 'vm.tiktok.com'])) {
            return $this->extractTikTok($url);
        }
        if ($this->matches($host, ['twitter.com', 'x.com', 'mobile.twitter.com'])) {
            return $this->extractTwitter($url);
        }
        if ($this->matches($host, ['dailymotion.com', 'dai.ly'])) {
            return $this->extractDailymotion($url);
        }
        if ($this->matches($host, ['instagram.com', 'instagr.am'])) {
            return $this->extractInstagram($url);
        }
        if ($this->matches($host, ['facebook.com', 'fb.watch', 'fb.com', 'm.facebook.com'])) {
            return $this->extractFacebook($url);
        }
        if ($this->matches($host, ['youtube.com', 'youtu.be', 'm.youtube.com', 'music.youtube.com'])) {
            return $this->extractYouTube($url);
        }

        return $this->extractDirect($url);
    }

    private function extractTikTok(string $url): array
    {
        $resp = $this->httpGet('https://www.tikwm.com/api/?url=' . rawurlencode($url) . '&hd=1');
        $json = json_decode($resp, true);
        if (!is_array($json) || ($json['code'] ?? -1) !== 0 || empty($json['data'])) {
            throw new RuntimeException($json['msg'] ?? 'Failed to fetch TikTok metadata.');
        }

        $d = $json['data'];
        $formats = [];
        if (!empty($d['hdplay'])) {
            $formats[] = [
                'label' => 'HD No Watermark (MP4)',
                'quality' => '1080p',
                'ext' => 'mp4',
                'url' => $this->resolveTikWmUrl((string) $d['hdplay']),
                'filesize' => isset($d['hd_size']) ? (int) $d['hd_size'] : null,
                'isAudioOnly' => false,
                'hasAudio' => true,
            ];
        }
        if (!empty($d['play'])) {
            $formats[] = [
                'label' => 'No Watermark (MP4)',
                'quality' => '720p',
                'ext' => 'mp4',
                'url' => $this->resolveTikWmUrl((string) $d['play']),
                'filesize' => isset($d['size']) ? (int) $d['size'] : null,
                'isAudioOnly' => false,
                'hasAudio' => true,
            ];
        }
        if (!empty($d['wmplay'])) {
            $formats[] = [
                'label' => 'Watermark (MP4)',
                'quality' => '540p',
                'ext' => 'mp4',
                'url' => $this->resolveTikWmUrl((string) $d['wmplay']),
                'filesize' => isset($d['wm_size']) ? (int) $d['wm_size'] : null,
                'isAudioOnly' => false,
                'hasAudio' => true,
            ];
        }
        if (!empty($d['music'])) {
            $formats[] = [
                'label' => 'Audio Only (MP3)',
                'quality' => 'Audio',
                'ext' => 'mp3',
                'url' => $this->resolveTikWmUrl((string) $d['music']),
                'filesize' => null,
                'isAudioOnly' => true,
                'hasAudio' => true,
            ];
        }

        if ($formats === []) {
            throw new RuntimeException('No formats available for this TikTok video.');
        }

        return [
            'id' => (string) ($d['id'] ?? time()),
            'title' => trim((string) ($d['title'] ?? '')) ?: 'TikTok Video',
            'author' => $d['author']['nickname'] ?? ($d['author']['unique_id'] ?? null),
            'thumbnailUrl' => !empty($d['cover']) ? $this->resolveTikWmUrl((string) $d['cover']) : null,
            'duration' => $this->formatDuration((int) ($d['duration'] ?? 0)),
            'platform' => 'TikTok',
            'sourceUrl' => $url,
            'extractorUsed' => 'Backend:TikWM',
            'formats' => $formats,
        ];
    }

    private function extractTwitter(string $url): array
    {
        if (!preg_match('#/([^/]+)/status/(\d+)#', (string) parse_url($url, PHP_URL_PATH), $m)) {
            throw new RuntimeException('Invalid X/Twitter status URL.');
        }

        $resp = $this->httpGet("https://api.fxtwitter.com/{$m[1]}/status/{$m[2]}");
        $json = json_decode($resp, true);
        if (!is_array($json) || ($json['code'] ?? 0) !== 200 || empty($json['tweet'])) {
            throw new RuntimeException($json['message'] ?? 'Tweet not found or private.');
        }

        $tweet = $json['tweet'];
        $videos = $tweet['media']['videos'] ?? [];
        if (empty($videos)) {
            throw new RuntimeException('No video found in this tweet.');
        }

        $v = $videos[0];
        $formats = [];
        foreach (($v['formats'] ?? []) as $f) {
            $fUrl = (string) ($f['url'] ?? '');
            $ext = (string) ($f['container'] ?? 'mp4');
            if ($fUrl === '' || $ext === 'm3u8') {
                continue;
            }
            $bitrate = (int) ($f['bitrate'] ?? 0);
            $q = $bitrate >= 2000000 ? '1080p' : ($bitrate >= 800000 ? '720p' : ($bitrate >= 400000 ? '480p' : '360p'));
            $formats[] = [
                'label' => "$q (" . strtoupper($ext) . ')',
                'quality' => $q,
                'ext' => $ext,
                'url' => $fUrl,
                'filesize' => null,
                'isAudioOnly' => false,
                'hasAudio' => true,
            ];
        }

        if ($formats === [] && !empty($v['url'])) {
            $formats[] = [
                'label' => 'Best Quality (MP4)',
                'quality' => 'HD',
                'ext' => 'mp4',
                'url' => (string) $v['url'],
                'filesize' => null,
                'isAudioOnly' => false,
                'hasAudio' => true,
            ];
        }

        $formats = array_reverse($formats);
        $text = trim((string) ($tweet['text'] ?? ''));
        $title = $text !== '' ? strtok($text, "\n") : 'X Video';

        return [
            'id' => (string) ($tweet['id'] ?? $m[2]),
            'title' => $title,
            'author' => $tweet['author']['name'] ?? ($tweet['author']['screen_name'] ?? null),
            'thumbnailUrl' => $v['thumbnail_url'] ?? null,
            'duration' => $this->formatDuration((int) round((float) ($v['duration'] ?? 0))),
            'platform' => 'X (Twitter)',
            'sourceUrl' => $url,
            'extractorUsed' => 'Backend:FxTwitter',
            'formats' => $formats,
        ];
    }

    private function extractDailymotion(string $url): array
    {
        $path = trim((string) parse_url($url, PHP_URL_PATH), '/');
        $segments = $path === '' ? [] : explode('/', $path);
        $host = strtolower((string) parse_url($url, PHP_URL_HOST));

        $id = null;
        if (str_contains($host, 'dai.ly') && !empty($segments[0])) {
            $id = $segments[0];
        } elseif (($idx = array_search('video', $segments, true)) !== false && !empty($segments[$idx + 1])) {
            $id = explode('_', $segments[$idx + 1])[0];
        }

        if ($id === null || $id === '') {
            throw new RuntimeException('Invalid Dailymotion URL.');
        }

        $resp = $this->httpGet("https://www.dailymotion.com/player/metadata/video/$id");
        $data = json_decode($resp, true);
        if (!is_array($data) || !empty($data['error'])) {
            throw new RuntimeException($data['error']['message'] ?? 'Dailymotion video not found.');
        }

        $formats = [];
        foreach (($data['qualities'] ?? []) as $q => $list) {
            if (!is_array($list)) {
                continue;
            }
            foreach ($list as $item) {
                $sUrl = (string) ($item['url'] ?? '');
                if ($sUrl === '') {
                    continue;
                }
                $ext = str_contains((string) ($item['type'] ?? ''), 'mp4') ? 'mp4' : 'm3u8';
                $labelQ = $q === 'auto' ? 'Auto' : "{$q}p";
                $formats[] = [
                    'label' => "$labelQ (" . strtoupper($ext) . ')',
                    'quality' => $labelQ,
                    'ext' => $ext,
                    'url' => $sUrl,
                    'filesize' => null,
                    'isAudioOnly' => false,
                    'hasAudio' => true,
                ];
            }
        }

        if ($formats === []) {
            throw new RuntimeException('No streams available for this Dailymotion video.');
        }

        return [
            'id' => (string) ($data['id'] ?? $id),
            'title' => trim((string) ($data['title'] ?? '')) ?: 'Dailymotion Video',
            'author' => $data['owner']['screenname'] ?? null,
            'thumbnailUrl' => $data['posters']['720'] ?? ($data['posters']['480'] ?? null),
            'duration' => $this->formatDuration((int) ($data['duration'] ?? 0)),
            'platform' => 'Dailymotion',
            'sourceUrl' => $url,
            'extractorUsed' => 'Backend:Dailymotion',
            'formats' => $formats,
        ];
    }

    private function extractInstagram(string $url): array
    {
        $path = trim((string) parse_url($url, PHP_URL_PATH), '/');
        $segments = explode('/', $path);
        $target = $url;
        if (count($segments) >= 2 && in_array($segments[0], ['reel', 'p', 'tv'], true)) {
            $target = "https://www.instagram.com/{$segments[0]}/{$segments[1]}/embed/captioned/";
        }

        $html = $this->httpGet($target);
        $videoUrl = $this->matchMeta($html, 'og:video') ?? $this->matchMeta($html, 'og:video:secure_url');
        if ($videoUrl === null && preg_match('/"video_url"\s*:\s*"([^"]+)"/', $html, $m)) {
            $videoUrl = str_replace(['\u0026', '\/'], ['&', '/'], $m[1]);
        }

        if ($videoUrl === null || $videoUrl === '') {
            throw new RuntimeException('Instagram video unavailable (private or login required).');
        }

        return [
            'id' => end($segments) ?: (string) time(),
            'title' => html_entity_decode($this->matchMeta($html, 'og:title') ?? 'Instagram Reel', ENT_QUOTES),
            'author' => null,
            'thumbnailUrl' => $this->matchMeta($html, 'og:image'),
            'duration' => null,
            'platform' => 'Instagram',
            'sourceUrl' => $url,
            'extractorUsed' => 'Backend:InstagramMeta',
            'formats' => [[
                'label' => 'HD Video (MP4)',
                'quality' => 'HD',
                'ext' => 'mp4',
                'url' => html_entity_decode($videoUrl, ENT_QUOTES),
                'filesize' => null,
                'isAudioOnly' => false,
                'hasAudio' => true,
            ]],
        ];
    }

    private function extractFacebook(string $url): array
    {
        $html = $this->httpGet($url);
        $formats = [];

        if (preg_match('/"playable_url_quality_hd"\s*:\s*"([^"]+)"/', $html, $m)) {
            $formats[] = [
                'label' => 'HD (MP4)',
                'quality' => '720p',
                'ext' => 'mp4',
                'url' => str_replace(['\/', '\u0026'], ['/', '&'], $m[1]),
                'filesize' => null,
                'isAudioOnly' => false,
                'hasAudio' => true,
            ];
        }
        if (preg_match('/"playable_url"\s*:\s*"([^"]+)"/', $html, $m)) {
            $formats[] = [
                'label' => 'SD (MP4)',
                'quality' => '480p',
                'ext' => 'mp4',
                'url' => str_replace(['\/', '\u0026'], ['/', '&'], $m[1]),
                'filesize' => null,
                'isAudioOnly' => false,
                'hasAudio' => true,
            ];
        }

        if ($formats === []) {
            throw new RuntimeException('Facebook video unavailable (private or login required).');
        }

        return [
            'id' => (string) time(),
            'title' => html_entity_decode($this->matchMeta($html, 'og:title') ?? 'Facebook Video', ENT_QUOTES),
            'author' => null,
            'thumbnailUrl' => $this->matchMeta($html, 'og:image'),
            'duration' => null,
            'platform' => 'Facebook',
            'sourceUrl' => $url,
            'extractorUsed' => 'Backend:FacebookHTML',
            'formats' => $formats,
        ];
    }

    private function extractYouTube(string $url): array
    {
        $videoId = $this->extractYouTubeId($url);
        if ($videoId === null) {
            throw new RuntimeException('Invalid YouTube URL.');
        }

        $payload = json_encode([
            'videoId' => $videoId,
            'context' => [
                'client' => [
                    'clientName' => 'ANDROID',
                    'clientVersion' => '20.10.38',
                    'androidSdkVersion' => 34,
                    'hl' => 'en',
                    'gl' => 'US',
                ],
            ],
        ]);

        $ch = curl_init('https://www.youtube.com/youtubei/v1/player?prettyPrint=false');
        curl_setopt_array($ch, [
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_POST => true,
            CURLOPT_POSTFIELDS => $payload,
            CURLOPT_TIMEOUT => 20,
            CURLOPT_SSL_VERIFYPEER => true,
            CURLOPT_HTTPHEADER => [
                'Content-Type: application/json',
                'User-Agent: com.google.android.youtube/20.10.38 (Linux; U; Android 14) gzip',
            ],
        ]);
        $resp = curl_exec($ch);
        curl_close($ch);

        $json = json_decode((string) $resp, true);
        if (!is_array($json) || empty($json['streamingData'])) {
            throw new RuntimeException('YouTube stream unavailable or restricted.');
        }

        $details = $json['videoDetails'] ?? [];
        $streaming = $json['streamingData'];
        $formats = [];

        // Muxed formats (video + audio)
        foreach (($streaming['formats'] ?? []) as $f) {
            $sUrl = (string) ($f['url'] ?? '');
            if ($sUrl === '') {
                continue;
            }
            $q = (string) ($f['qualityLabel'] ?? '360p');
            $mime = (string) ($f['mimeType'] ?? 'video/mp4');
            $ext = str_contains($mime, 'webm') ? 'webm' : 'mp4';
            $formats[] = [
                'label' => "$q " . strtoupper($ext),
                'quality' => $q,
                'ext' => $ext,
                'url' => $sUrl,
                'filesize' => isset($f['contentLength']) ? (int) $f['contentLength'] : null,
                'isAudioOnly' => false,
                'hasAudio' => true,
            ];
        }

        $formats = array_reverse($formats);

        // Adaptive MP4 video formats (1080p/720p/480p/360p)
        $seenQ = array_column($formats, 'quality');
        foreach (($streaming['adaptiveFormats'] ?? []) as $f) {
            $mime = (string) ($f['mimeType'] ?? '');
            $sUrl = (string) ($f['url'] ?? '');
            $q = (string) ($f['qualityLabel'] ?? '');
            if ($sUrl === '' || $q === '' || !str_starts_with($mime, 'video/mp4') || in_array($q, $seenQ, true)) {
                continue;
            }
            $seenQ[] = $q;
            $formats[] = [
                'label' => "$q MP4 (Video)",
                'quality' => $q,
                'ext' => 'mp4',
                'url' => $sUrl,
                'filesize' => isset($f['contentLength']) ? (int) $f['contentLength'] : null,
                'isAudioOnly' => false,
                'hasAudio' => false,
            ];
        }

        // Best audio-only adaptive format
        foreach (($streaming['adaptiveFormats'] ?? []) as $f) {
            $mime = (string) ($f['mimeType'] ?? '');
            $sUrl = (string) ($f['url'] ?? '');
            if ($sUrl === '' || !str_starts_with($mime, 'audio/mp4')) {
                continue;
            }
            $kbps = isset($f['bitrate']) ? (int) round(((int) $f['bitrate']) / 1000) : 128;
            $formats[] = [
                'label' => "Audio Only ({$kbps}kbps M4A)",
                'quality' => "{$kbps}kbps",
                'ext' => 'm4a',
                'url' => $sUrl,
                'filesize' => isset($f['contentLength']) ? (int) $f['contentLength'] : null,
                'isAudioOnly' => true,
                'hasAudio' => true,
            ];
            break;
        }

        if ($formats === []) {
            throw new RuntimeException('No downloadable YouTube streams found.');
        }

        $thumbs = $details['thumbnail']['thumbnails'] ?? [];
        $thumb = !empty($thumbs) ? (string) end($thumbs)['url'] : null;

        return [
            'id' => (string) ($details['videoId'] ?? $videoId),
            'title' => (string) ($details['title'] ?? 'YouTube Video'),
            'author' => isset($details['author']) ? (string) $details['author'] : null,
            'thumbnailUrl' => $thumb,
            'duration' => $this->formatDuration((int) ($details['lengthSeconds'] ?? 0)),
            'platform' => 'YouTube',
            'sourceUrl' => $url,
            'extractorUsed' => 'Backend:YouTubeInnerTube',
            'formats' => $formats,
        ];
    }

    private function extractYouTubeId(string $url): ?string
    {
        $parts = parse_url($url);
        if (!is_array($parts)) {
            return null;
        }
        $host = strtolower($parts['host'] ?? '');
        $path = trim($parts['path'] ?? '', '/');

        if (str_contains($host, 'youtu.be') && $path !== '') {
            return explode('/', $path)[0];
        }
        if (!empty($parts['query'])) {
            parse_str($parts['query'], $q);
            if (!empty($q['v'])) {
                return (string) $q['v'];
            }
        }
        $segments = $path === '' ? [] : explode('/', $path);
        if (count($segments) >= 2 && in_array($segments[0], ['shorts', 'embed', 'live'], true)) {
            return $segments[1];
        }
        return null;
    }

    private function extractDirect(string $url): array
    {
        $path = strtolower((string) parse_url($url, PHP_URL_PATH));
        $ext = pathinfo($path, PATHINFO_EXTENSION);
        if (!in_array($ext, ['mp4', 'webm', 'mov', 'mkv', 'mp3', 'm4a'], true)) {
            throw new RuntimeException('Unsupported platform or URL.');
        }

        $isAudio = in_array($ext, ['mp3', 'm4a'], true);
        return [
            'id' => (string) time(),
            'title' => basename($path) ?: 'Direct Media',
            'author' => null,
            'thumbnailUrl' => null,
            'duration' => null,
            'platform' => 'Direct URL',
            'sourceUrl' => $url,
            'extractorUsed' => 'Backend:DirectMedia',
            'formats' => [[
                'label' => ($isAudio ? 'Direct Audio' : 'Direct Video') . ' (' . strtoupper($ext) . ')',
                'quality' => $isAudio ? 'Audio' : 'Original',
                'ext' => $ext,
                'url' => $url,
                'filesize' => null,
                'isAudioOnly' => $isAudio,
                'hasAudio' => true,
            ]],
        ];
    }

    private function httpGet(string $url): string
    {
        $ch = curl_init($url);
        curl_setopt_array($ch, [
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_FOLLOWLOCATION => true,
            CURLOPT_MAXREDIRS => 5,
            CURLOPT_TIMEOUT => 25,
            CURLOPT_CONNECTTIMEOUT => 12,
            CURLOPT_SSL_VERIFYPEER => true,
            CURLOPT_USERAGENT => self::USER_AGENT,
        ]);
        $body = curl_exec($ch);
        $err = curl_error($ch);
        curl_close($ch);

        if ($body === false) {
            throw new RuntimeException('Upstream request failed: ' . $err);
        }
        return (string) $body;
    }

    private function resolveTikWmUrl(string $url): string
    {
        if (str_starts_with($url, 'http://') || str_starts_with($url, 'https://')) {
            return $url;
        }
        return 'https://www.tikwm.com' . (str_starts_with($url, '/') ? $url : '/' . $url);
    }

    private function matchMeta(string $html, string $property): ?string
    {
        $q = preg_quote($property, '/');
        if (preg_match('/<meta[^>]+property=["\']' . $q . '["\'][^>]+content=["\']([^"\']+)["\']/i', $html, $m)) {
            return $m[1];
        }
        return null;
    }

    private function matches(string $host, array $domains): bool
    {
        foreach ($domains as $d) {
            if ($host === $d || str_ends_with($host, '.' . $d)) {
                return true;
            }
        }
        return false;
    }

    private function formatDuration(int $seconds): ?string
    {
        if ($seconds <= 0) {
            return null;
        }
        $h = intdiv($seconds, 3600);
        $m = str_pad((string) intdiv($seconds % 3600, 60), 2, '0', STR_PAD_LEFT);
        $s = str_pad((string) ($seconds % 60), 2, '0', STR_PAD_LEFT);
        return $h > 0 ? "$h:$m:$s" : "$m:$s";
    }
}

