import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../data/lesson_video_manifest.dart';
import '../services/local_media_server.dart';
import '../services/offline_video_service.dart';
import '../theme/app_theme.dart';

/// Smart lesson video player:
/// 1. If a direct 720p MP4 exists in [LessonVideoManifest], plays directly inside
///    the app without ever launching YouTube (zero ads, 0.75x-1.5x speed).
/// 2. If the learner saved the video offline via [OfflineVideoService], plays
///    100% OFFLINE from [LocalMediaServer] with full HTTP Range seeking.
/// 3. Falls back cleanly to embedded [YoutubePlayer] if not yet mirrored or if
///    the learner manually switches to YouTube mode.
class InlineLessonVideoPlayer extends StatefulWidget {
  const InlineLessonVideoPlayer({
    required this.youtubeId,
    required this.titleUz,
    super.key,
  });

  final String youtubeId;
  final String titleUz;

  @override
  State<InlineLessonVideoPlayer> createState() =>
      _InlineLessonVideoPlayerState();
}

class _InlineLessonVideoPlayerState extends State<InlineLessonVideoPlayer> {
  YoutubePlayerController? _ytController;
  WebViewController? _webController;
  StreamSubscription<Map<String, double>>? _dlSub;

  bool _forceYoutube = false;
  bool _isOfflineReady = false;
  double? _downloadProgress;
  double _playbackRate = 1.0;
  String? _activeSourceUrl;
  String? _errorMsg;

  LessonVideoEntry? get _entry => LessonVideoManifest.lookup(widget.youtubeId);

  @override
  void initState() {
    super.initState();
    _dlSub = OfflineVideoService.instance.progressStream.listen((map) {
      if (!mounted) return;
      final next = map[widget.youtubeId];
      if (next != _downloadProgress) {
        setState(() => _downloadProgress = next);
      }
    });
    _initPlayer();
  }

  @override
  void didUpdateWidget(covariant InlineLessonVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.youtubeId != widget.youtubeId) {
      _forceYoutube = false;
      _errorMsg = null;
      _downloadProgress =
          OfflineVideoService.instance.progressFor(widget.youtubeId);
      _initPlayer();
    }
  }

  @override
  void dispose() {
    _dlSub?.cancel();
    _ytController?.close();
    super.dispose();
  }

  Future<void> _initPlayer() async {
    final entry = _entry;
    if (entry == null || _forceYoutube) {
      _initYoutube(widget.youtubeId);
      return;
    }

    final localUrl = await LocalMediaServer.instance
        .offlineLessonVideoUrl(widget.youtubeId);
    if (localUrl == null && entry.isChunked) {
      // Chunked video not yet saved locally: show prompt to download offline or watch via YouTube
      if (!mounted) return;
      setState(() {
        _isOfflineReady = false;
        _activeSourceUrl = null;
        _errorMsg = null;
      });
      _initYoutube(widget.youtubeId);
      return;
    }

    final srcUrl = localUrl ?? entry.mp4Url;
    if (!mounted) return;

    setState(() {
      _isOfflineReady = localUrl != null;
      _activeSourceUrl = srcUrl;
      _errorMsg = null;
    });

    if (!kIsWeb) {
      final html = _buildHtml(srcUrl, _playbackRate);
      final ctrl = _webController ??
          (WebViewController()
            ..setJavaScriptMode(JavaScriptMode.unrestricted)
            ..setBackgroundColor(const Color(0xFF000000)));
      await ctrl.loadHtmlString(html);
      if (mounted) {
        setState(() => _webController = ctrl);
      }
    }
  }

  void _initYoutube(String videoId) {
    if (_ytController == null) {
      _ytController = YoutubePlayerController.fromVideoId(
        videoId: videoId,
        autoPlay: false,
        params: const YoutubePlayerParams(
          showControls: true,
          showFullscreenButton: true,
          strictRelatedVideos: true,
        ),
      );
    } else {
      _ytController!.cueVideoById(videoId: videoId);
    }
    if (mounted) setState(() {});
  }

  String _buildHtml(String srcUrl, double rate) {
    final safeSrc = srcUrl.replaceAll('"', '&quot;');
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0">
  <style>
    html, body { margin:0; padding:0; width:100%; height:100%; background:#000; overflow:hidden; display:flex; align-items:center; justify-content:center; }
    video { width:100%; height:100%; object-fit:contain; background:#000; }
  </style>
</head>
<body>
  <video id="v" controls playsinline preload="metadata" src="$safeSrc"></video>
  <script>
    var v = document.getElementById('v');
    v.addEventListener('loadedmetadata', function() { v.playbackRate = $rate; });
  </script>
</body>
</html>
''';
  }

  Future<void> _setRate(double rate) async {
    setState(() => _playbackRate = rate);
    if (_webController != null) {
      await _webController!.runJavaScript(
        'var v = document.getElementById("v"); if (v) v.playbackRate = $rate;',
      );
    }
  }

  Future<void> _downloadOffline() async {
    final entry = _entry;
    if (entry == null) return;
    setState(() => _errorMsg = null);
    try {
      final file = await OfflineVideoService.instance.downloadVideo(entry);
      if (file != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Video oflayn saqlandi! Endi internetsiz ham ishlaydi ⚡'),
          ),
        );
        await _initPlayer();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMsg = 'Yuklashda xatolik: $e');
      }
    }
  }

  Future<void> _deleteOffline() async {
    await OfflineVideoService.instance.deleteVideo(widget.youtubeId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Oflayn video xotiradan o‘chirildi.')),
    );
    await _initPlayer();
  }

  @override
  Widget build(BuildContext context) {
    final entry = _entry;
    final useDirectMp4 = entry != null &&
        !_forceYoutube &&
        !kIsWeb &&
        (_isOfflineReady || !entry.isChunked);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: useDirectMp4
                ? (_webController != null
                    ? WebViewWidget(controller: _webController!)
                    : const ColoredBox(
                        color: Colors.black,
                        child: Center(child: CircularProgressIndicator()),
                      ))
                : (_ytController != null
                    ? YoutubePlayer(controller: _ytController!)
                    : const ColoredBox(
                        color: Colors.black,
                        child: Center(child: CircularProgressIndicator()),
                      )),
          ),
        ),
        if (entry != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: (_isOfflineReady ? AppTheme.emerald : AppTheme.indigo)
                    .withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _isOfflineReady
                          ? Icons.offline_pin_rounded
                          : Icons.hd_rounded,
                      size: 18,
                      color:
                          _isOfflineReady ? AppTheme.emerald : AppTheme.indigo,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _isOfflineReady
                            ? '100% Oflayn • ${entry.qualityLabel} • ${entry.sizeLabel}'
                            : 'Ichki MP4 pleyer • ${entry.qualityLabel} • ${entry.sizeLabel}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 30),
                      ),
                      onPressed: () {
                        setState(() => _forceYoutube = !_forceYoutube);
                        _initPlayer();
                      },
                      child: Text(
                        _forceYoutube ? 'Ichki MP4' : 'YouTube',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                    ),
                  ],
                ),
                if (!kIsWeb) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (useDirectMp4)
                        for (final r in [0.75, 1.0, 1.25, 1.5])
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => _setRate(r),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: _playbackRate == r
                                      ? AppTheme.emerald
                                      : Theme.of(context)
                                          .colorScheme
                                          .surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${r}x',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: _playbackRate == r
                                        ? Colors.black
                                        : Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      const Spacer(),
                      if (_downloadProgress != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${(_downloadProgress! * 100).round()}%',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.emerald,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Bekor qilish',
                              onPressed: () => OfflineVideoService.instance
                                  .cancelDownload(widget.youtubeId),
                              icon: const Icon(Icons.close_rounded, size: 18),
                            ),
                          ],
                        )
                      else if (_isOfflineReady)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Saqlangan ✓',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.emerald,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Xotiradan o‘chirish',
                              onPressed: _deleteOffline,
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                              ),
                            ),
                          ],
                        )
                      else
                        FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            minimumSize: const Size(0, 32),
                          ),
                          onPressed: _downloadOffline,
                          icon: const Icon(Icons.download_rounded, size: 16),
                          label: const Text(
                            'Oflayn saqlash',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (_downloadProgress != null) ...[
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: _downloadProgress,
                        minHeight: 6,
                        color: AppTheme.emerald,
                      ),
                    ),
                  ],
                ],
                if (_errorMsg != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _errorMsg!,
                    style: const TextStyle(fontSize: 11.5, color: Colors.red),
                  ),
                ],
                if (_activeSourceUrl == null && useDirectMp4)
                  const SizedBox.shrink(),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
