import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_platforms.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/video_model.dart';
import 'base_extractor.dart';

/// Signed client for the hosted PHP backend (`https://dimaserlan.my.id/downloader`).
/// Every request is signed with HMAC-SHA256 + timestamp + nonce anti-replay headers.
class RemoteBackendExtractor implements VideoExtractor {
  final Dio _dio;
  final String baseUrl;
  final String secret;

  RemoteBackendExtractor({
    Dio? dio,
    this.baseUrl = AppConfig.backendBaseUrl,
    this.secret = AppConfig.hmacSecret,
  }) : _dio = dio ??
            DioClient.create(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 25),
            );

  @override
  String get name => 'RemoteBackend';

  @override
  bool canHandle(Uri uri, VideoPlatform platform) {
    if (baseUrl.isEmpty) return false;
    return kIsWeb || platform != VideoPlatform.youtube;
  }

  @override
  Future<VideoInfo> extract(Uri uri) async {
    const path = '/api/extract';
    final endpoint = '${baseUrl.replaceAll(RegExp(r'/+$'), '')}$path';
    final bodyJson = json.encode({'url': uri.toString()});
    final timestamp = (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();
    final nonce = _generateNonce();
    final signature = computeSignature(
      secret: secret,
      timestamp: timestamp,
      nonce: nonce,
      method: 'POST',
      path: path,
      body: bodyJson,
    );

    try {
      final resp = await _dio.post<Map<String, dynamic>>(
        endpoint,
        data: bodyJson,
        options: Options(
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
          headers: {
            'X-VidDrop-Timestamp': timestamp,
            'X-VidDrop-Nonce': nonce,
            'X-VidDrop-Signature': signature,
          },
        ),
      );

      final body = resp.data;
      if (body == null || body['ok'] != true || body['data'] is! Map) {
        throw ExtractionException(
          body?['error']?.toString() ?? 'Backend extraction failed.',
        );
      }

      final d = Map<String, dynamic>.from(body['data'] as Map);
      final rawFormats = d['formats'] as List<dynamic>? ?? [];
      final formats = rawFormats
          .whereType<Map>()
          .map((e) => VideoFormat.fromJson(Map<String, dynamic>.from(e)))
          .where((f) => f.url.isNotEmpty)
          .toList();

      if (formats.isEmpty) {
        throw const ExtractionException('Backend returned no formats.');
      }

      return VideoInfo(
        id: d['id']?.toString() ?? timestamp,
        title: d['title']?.toString() ?? 'Video',
        author: d['author']?.toString(),
        thumbnailUrl: d['thumbnailUrl']?.toString(),
        duration: d['duration']?.toString(),
        platform: d['platform']?.toString(),
        sourceUrl: uri.toString(),
        formats: formats,
        extractorUsed: d['extractorUsed']?.toString() ?? name,
      );
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      throw NetworkException('Backend tidak dapat dijangkau.', e);
    } catch (e) {
      throw ExtractionException('Backend error: $e', cause: e);
    }
  }

  static String computeSignature({
    required String secret,
    required String timestamp,
    required String nonce,
    required String method,
    required String path,
    required String body,
  }) {
    final payload = '$timestamp.$nonce.${method.toUpperCase()}.$path.$body';
    final hmac = Hmac(sha256, utf8.encode(secret));
    return hmac.convert(utf8.encode(payload)).toString();
  }

  static String buildSignedDownloadUrl({
    required String mediaUrl,
    required String fileName,
    String baseUrl = AppConfig.backendBaseUrl,
    String secret = AppConfig.hmacSecret,
  }) {
    final ts = (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();
    final payload = '$ts.GET./api/download.$mediaUrl';
    final sig = Hmac(sha256, utf8.encode(secret))
        .convert(utf8.encode(payload))
        .toString();
    final cleanBase = baseUrl.replaceAll(RegExp(r'/+$'), '');
    return Uri.parse('$cleanBase/api/download').replace(
      queryParameters: {
        'url': mediaUrl,
        'name': fileName,
        'ts': ts,
        'sig': sig,
      },
    ).toString();
  }

  static String _generateNonce() {
    final rand = Random.secure();
    final bytes = List<int>.generate(12, (_) => rand.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}

