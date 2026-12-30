import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../data/lesson_video_manifest.dart';

/// Downloads and manages 720p MP4 lesson videos locally in app storage so
/// learners can watch lessons 100% offline without ever opening YouTube.
class OfflineVideoService {
  OfflineVideoService._();

  static final OfflineVideoService instance = OfflineVideoService._();

  final Map<String, double> _activeProgress = {};
  final Set<String> _cancelled = {};
  final _progressController =
      StreamController<Map<String, double>>.broadcast();

  Stream<Map<String, double>> get progressStream => _progressController.stream;

  double? progressFor(String youtubeId) => _activeProgress[youtubeId];

  bool isDownloading(String youtubeId) => _activeProgress.containsKey(youtubeId);

  Future<Directory> _videosDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/offline_lesson_videos');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _safeId(String youtubeId) =>
      youtubeId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');

  Future<File?> getLocalFile(String youtubeId) async {
    if (kIsWeb) return null;
    final safe = _safeId(youtubeId);
    if (safe.isEmpty) return null;
    final dir = await _videosDir();
    final file = File('${dir.path}/$safe.mp4');
    if (await file.exists() && await file.length() > 10000) {
      return file;
    }
    return null;
  }

  Future<bool> isDownloaded(String youtubeId) async =>
      (await getLocalFile(youtubeId)) != null;

  Future<Set<String>> listDownloadedIds() async {
    if (kIsWeb) return {};
    final dir = await _videosDir();
    final result = <String>{};
    await for (final entity in dir.list()) {
      if (entity is File && entity.path.endsWith('.mp4')) {
        final len = await entity.length();
        if (len > 10000) {
          final name = entity.uri.pathSegments.last;
          result.add(name.substring(0, name.length - 4));
        }
      }
    }
    return result;
  }

  Future<int> totalDownloadedBytes() async {
    if (kIsWeb) return 0;
    final dir = await _videosDir();
    var total = 0;
    await for (final entity in dir.list()) {
      if (entity is File && entity.path.endsWith('.mp4')) {
        total += await entity.length();
      }
    }
    return total;
  }

  void cancelDownload(String youtubeId) {
    _cancelled.add(youtubeId);
  }

  Future<File?> downloadVideo(
    LessonVideoEntry entry, {
    void Function(double progress)? onProgress,
  }) async {
    if (kIsWeb) return null;
    final existing = await getLocalFile(entry.youtubeId);
    if (existing != null) return existing;
    if (_activeProgress.containsKey(entry.youtubeId)) return null;

    final safe = _safeId(entry.youtubeId);
    final dir = await _videosDir();
    final target = File('${dir.path}/$safe.mp4');
    final temp = File('${dir.path}/$safe.mp4.part');

    _cancelled.remove(entry.youtubeId);
    _activeProgress[entry.youtubeId] = 0.0;
    _progressController.add(Map.of(_activeProgress));

    final client = http.Client();
    IOSink? sink;
    try {
      final urls = entry.isChunked ? entry.partUrls : [entry.mp4Url];
      final total = entry.sizeBytes;
      var received = 0;
      final outSink = temp.openWrite();
      sink = outSink;

      for (final url in urls) {
        if (_cancelled.contains(entry.youtubeId)) {
          await outSink.close();
          sink = null;
          if (await temp.exists()) await temp.delete();
          return null;
        }
        final req = http.Request('GET', Uri.parse(url));
        final resp = await client.send(req);
        if (resp.statusCode < 200 || resp.statusCode >= 300) {
          throw HttpException('HTTP ${resp.statusCode}');
        }
        final effectiveTotal = total > 0 ? total : (resp.contentLength ?? 0);

        await for (final chunk in resp.stream) {
          if (_cancelled.contains(entry.youtubeId)) {
            await outSink.close();
            sink = null;
            if (await temp.exists()) await temp.delete();
            return null;
          }
          outSink.add(chunk);
          received += chunk.length;
          final pct = effectiveTotal > 0
              ? (received / effectiveTotal).clamp(0.0, 0.99)
              : 0.5;
          _activeProgress[entry.youtubeId] = pct;
          onProgress?.call(pct);
          _progressController.add(Map.of(_activeProgress));
        }
      }
      await outSink.flush();
      await outSink.close();
      sink = null;

      if (await target.exists()) await target.delete();
      await temp.rename(target.path);
      return target;
    } catch (_) {
      try {
        await sink?.close();
        if (await temp.exists()) await temp.delete();
      } catch (_) {}
      rethrow;
    } finally {
      client.close();
      _activeProgress.remove(entry.youtubeId);
      _cancelled.remove(entry.youtubeId);
      _progressController.add(Map.of(_activeProgress));
    }
  }

  Future<void> deleteVideo(String youtubeId) async {
    if (kIsWeb) return;
    final file = await getLocalFile(youtubeId);
    if (file != null && await file.exists()) {
      await file.delete();
    }
  }
}
