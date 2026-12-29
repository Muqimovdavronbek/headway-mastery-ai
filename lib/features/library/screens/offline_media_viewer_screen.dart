import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/services/local_media_server.dart';
import '../../../core/theme/app_theme.dart';

/// Native 100% offline PDF reader backed by Android's built-in `PdfRenderer`
/// with pinch-to-zoom, page navigation, and page jump slider.
class OfflinePdfViewerScreen extends StatefulWidget {
  const OfflinePdfViewerScreen({
    required this.title,
    required this.assetPath,
    super.key,
  });

  final String title;
  final String assetPath;

  @override
  State<OfflinePdfViewerScreen> createState() => _OfflinePdfViewerScreenState();
}

class _OfflinePdfViewerScreenState extends State<OfflinePdfViewerScreen> {
  static const _channel = MethodChannel('headway_mastery_ai/pdf');

  String? _localPath;
  int _pageCount = 0;
  int _currentPage = 0;
  Uint8List? _pageBytes;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initPdf();
  }

  Future<void> _initPdf() async {
    try {
      final file = await LocalMediaServer.instance.materializeAsset(
        widget.assetPath,
      );
      _localPath = file.path;
      final count = await _channel.invokeMethod<int>(
        'getPageCount',
        {'path': file.path},
      );
      _pageCount = count ?? 0;
      if (_pageCount > 0) {
        await _loadPage(0);
      } else {
        setState(() {
          _loading = false;
          _error = 'PDF sahifalari topilmadi.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'PDF ochishda xatolik: $e';
        });
      }
    }
  }

  Future<void> _loadPage(int index) async {
    if (_localPath == null || _pageCount <= 0) return;
    final target = index.clamp(0, _pageCount - 1);
    setState(() {
      _loading = true;
      _currentPage = target;
    });
    try {
      final bytes = await _channel.invokeMethod<Uint8List>(
        'renderPage',
        {'path': _localPath, 'pageIndex': target, 'width': 1240},
      );
      if (mounted) {
        setState(() {
          _pageBytes = bytes;
          _loading = false;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Sahifani yuklashda xatolik: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            if (_pageCount > 0)
              Text(
                '${_currentPage + 1} / $_pageCount-bet • Oflayn PDF',
                style: const TextStyle(fontSize: 11.5),
              ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(_error!, textAlign: TextAlign.center),
                    ),
                  )
                : Stack(
                    children: [
                      if (_pageBytes != null)
                        InteractiveViewer(
                          minScale: 1.0,
                          maxScale: 4.5,
                          child: Center(
                            child: Image.memory(
                              _pageBytes!,
                              fit: BoxFit.contain,
                              gaplessPlayback: true,
                            ),
                          ),
                        ),
                      if (_loading)
                        const Center(child: CircularProgressIndicator()),
                    ],
                  ),
          ),
          if (_pageCount > 1)
            Container(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context)
                        .colorScheme
                        .outline
                        .withValues(alpha: 0.2),
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    IconButton.filledTonal(
                      onPressed: _currentPage > 0
                          ? () => _loadPage(_currentPage - 1)
                          : null,
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: Slider(
                        value: _currentPage.toDouble(),
                        min: 0,
                        max: (_pageCount - 1).toDouble(),
                        divisions: _pageCount - 1,
                        label: '${_currentPage + 1}-bet',
                        activeColor: AppTheme.emerald,
                        onChanged: (v) => _loadPage(v.round()),
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: _currentPage < _pageCount - 1
                          ? () => _loadPage(_currentPage + 1)
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Native 100% offline Video/Audio player inside Flutter using WebView +
/// LocalMediaServer (with full HTML5 `<video>` / `<audio>` seeking and speed controls).
class OfflineMediaPlayerScreen extends StatefulWidget {
  const OfflineMediaPlayerScreen({
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.isVideo,
    super.key,
  });

  final String title;
  final String subtitle;
  final String assetPath;
  final bool isVideo;

  @override
  State<OfflineMediaPlayerScreen> createState() =>
      _OfflineMediaPlayerScreenState();
}

class _OfflineMediaPlayerScreenState extends State<OfflineMediaPlayerScreen> {
  WebViewController? _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMedia();
  }

  Future<void> _loadMedia() async {
    try {
      final url = await LocalMediaServer.instance.assetHttpUrl(
        widget.assetPath,
      );
      final safeTitle = widget.title
          .replaceAll('&', '&amp;')
          .replaceAll('<', '&lt;')
          .replaceAll('>', '&gt;');
      final safeSub = widget.subtitle
          .replaceAll('&', '&amp;')
          .replaceAll('<', '&lt;')
          .replaceAll('>', '&gt;');

      final mediaTag = widget.isVideo
          ? '<video id="m" controls playsinline autoplay style="width:100%;max-height:68vh;border-radius:16px;background:#000;" src="$url"></video>'
          : '''
            <div style="width:92px;height:92px;border-radius:28px;background:rgba(16,185,129,0.18);display:flex;align-items:center;justify-content:center;font-size:44px;margin:16px auto;">🎧</div>
            <audio id="m" controls autoplay style="width:100%;margin-top:14px;" src="$url"></audio>
          ''';

      final html = '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    body { margin:0; padding:20px; background:#0F172A; color:#F8FAFC; font-family:-apple-system,Roboto,sans-serif; display:flex; flex-direction:column; justify-content:center; min-height:92vh; box-sizing:border-box; }
    .card { background:#1E293B; border:1px solid #334155; border-radius:22px; padding:18px; }
    h2 { margin:0 0 6px 0; font-size:17px; }
    p { margin:0 0 14px 0; color:#94A3B8; font-size:13px; }
    .speeds { display:flex; gap:8px; margin-top:14px; justify-content:center; flex-wrap:wrap; }
    button { background:#334155; color:#F8FAFC; border:none; border-radius:10px; padding:8px 14px; font-weight:700; font-size:13px; }
    button.active { background:#10B981; color:#020617; }
  </style>
</head>
<body>
  <div class="card">
    <h2>$safeTitle</h2>
    <p>$safeSub • 100% Oflayn</p>
    $mediaTag
    <div class="speeds">
      <button onclick="setRate(0.75, this)">0.75x</button>
      <button class="active" onclick="setRate(1.0, this)">1.0x</button>
      <button onclick="setRate(1.25, this)">1.25x</button>
      <button onclick="setRate(1.5, this)">1.5x</button>
    </div>
  </div>
  <script>
    function setRate(r, btn) {
      var m = document.getElementById('m');
      if (m) m.playbackRate = r;
      document.querySelectorAll('.speeds button').forEach(b => b.classList.remove('active'));
      btn.classList.add('active');
    }
  </script>
</body>
</html>
''';
      final ctrl = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(const Color(0xFF0F172A))
        ..loadHtmlString(html);
      if (mounted) {
        setState(() => _controller = ctrl);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Media ochishda xatolik: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        title: Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            )
          : _controller == null
              ? const Center(child: CircularProgressIndicator())
              : WebViewWidget(controller: _controller!),
    );
  }
}
