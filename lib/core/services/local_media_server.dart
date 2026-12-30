import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'offline_video_service.dart';

/// Offline local HTTP server serving bundled Flutter assets (`assets/headway_media/...`)
/// and downloaded offline lesson videos over `127.0.0.1` with HTTP Range (206) support
/// so HTML5 `<video>` and `<audio>` work smoothly inside Android WebView, and caching
/// PDFs locally for native PdfRenderer.
class LocalMediaServer {
  LocalMediaServer._();

  static final LocalMediaServer instance = LocalMediaServer._();

  HttpServer? _server;
  Directory? _cacheDir;

  Future<int> ensureStarted() async {
    if (_server != null) return _server!.port;
    _cacheDir ??= await getTemporaryDirectory();
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server!.listen(_handleRequest);
    return _server!.port;
  }

  /// Extracts a bundled asset (e.g. `assets/headway_media/books/foo.pdf`) into
  /// app cache once and returns the local [File].
  Future<File> materializeAsset(String assetPath) async {
    _cacheDir ??= await getTemporaryDirectory();
    final safeRel = assetPath.replaceAll(RegExp(r'[^A-Za-z0-9._/-]'), '_');
    final file = File('${_cacheDir!.path}/hw_media_cache/$safeRel');
    if (await file.exists() && await file.length() > 0) {
      return file;
    }
    await file.parent.create(recursive: true);
    final data = await rootBundle.load(assetPath);
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  /// Returns a localhost HTTP URL for a bundled asset (for `<video>` / `<audio>`).
  Future<String> assetHttpUrl(String assetPath) async {
    if (kIsWeb) {
      // On Flutter web, relative asset path works directly.
      return assetPath;
    }
    final port = await ensureStarted();
    await materializeAsset(assetPath);
    final encoded = Uri.encodeComponent(assetPath);
    return 'http://127.0.0.1:$port/media?asset=$encoded';
  }

  /// Returns a localhost HTTP URL for an offline downloaded YouTube lesson MP4.
  Future<String?> offlineLessonVideoUrl(String youtubeId) async {
    if (kIsWeb) return null;
    final file = await OfflineVideoService.instance.getLocalFile(youtubeId);
    if (file == null) return null;
    final port = await ensureStarted();
    final encoded = Uri.encodeComponent(youtubeId);
    return 'http://127.0.0.1:$port/offline-video?id=$encoded';
  }

  Future<void> _handleRequest(HttpRequest req) async {
    try {
      File? file;
      String contentType = 'application/octet-stream';

      if (req.uri.path == '/media') {
        final assetPath = req.uri.queryParameters['asset'];
        if (assetPath == null || !assetPath.startsWith('assets/headway_media/')) {
          req.response.statusCode = HttpStatus.forbidden;
          await req.response.close();
          return;
        }
        file = await materializeAsset(assetPath);
        final ext = assetPath.toLowerCase();
        contentType = ext.endsWith('.mp4')
            ? 'video/mp4'
            : ext.endsWith('.mp3')
                ? 'audio/mpeg'
                : ext.endsWith('.pdf')
                    ? 'application/pdf'
                    : 'application/octet-stream';
      } else if (req.uri.path == '/offline-video') {
        final id = req.uri.queryParameters['id'];
        if (id == null || id.isEmpty) {
          req.response.statusCode = HttpStatus.badRequest;
          await req.response.close();
          return;
        }
        file = await OfflineVideoService.instance.getLocalFile(id);
        if (file == null) {
          req.response.statusCode = HttpStatus.notFound;
          await req.response.close();
          return;
        }
        contentType = 'video/mp4';
      } else {
        req.response.statusCode = HttpStatus.notFound;
        await req.response.close();
        return;
      }

      final totalLength = await file.length();

      req.response.headers.set(HttpHeaders.contentTypeHeader, contentType);
      req.response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
      req.response.headers.set('Access-Control-Allow-Origin', '*');

      final rangeHeader = req.headers.value(HttpHeaders.rangeHeader);
      if (rangeHeader != null && rangeHeader.startsWith('bytes=')) {
        final parts = rangeHeader.substring(6).split('-');
        final start = int.tryParse(parts[0]) ?? 0;
        final end = (parts.length > 1 && parts[1].isNotEmpty)
            ? (int.tryParse(parts[1]) ?? (totalLength - 1))
            : (totalLength - 1);
        final clampedEnd = end.clamp(start, totalLength - 1);
        final chunkLen = clampedEnd - start + 1;

        req.response.statusCode = HttpStatus.partialContent;
        req.response.headers.set(
          HttpHeaders.contentRangeHeader,
          'bytes $start-$clampedEnd/$totalLength',
        );
        req.response.headers.set(HttpHeaders.contentLengthHeader, chunkLen);
        await req.response.addStream(file.openRead(start, clampedEnd + 1));
      } else {
        req.response.statusCode = HttpStatus.ok;
        req.response.headers.set(HttpHeaders.contentLengthHeader, totalLength);
        await req.response.addStream(file.openRead());
      }
      await req.response.close();
    } catch (_) {
      try {
        req.response.statusCode = HttpStatus.internalServerError;
        await req.response.close();
      } catch (_) {}
    }
  }
}
