/// Manifest of YouTube lesson videos downloaded at crisp 720p/standard HD,
/// optimized with faststart MP4, and hosted on GitHub Releases CDN for direct
/// built-in playback and 1-tap offline caching inside the app.
class LessonVideoEntry {
  const LessonVideoEntry({
    required this.youtubeId,
    required this.book,
    required this.title,
    required this.durationSec,
    required this.width,
    required this.height,
    required this.sizeBytes,
    required this.sizeLabel,
    required this.mp4Url,
  });

  final String youtubeId;
  final int book;
  final String title;
  final int durationSec;
  final int width;
  final int height;
  final int sizeBytes;
  final String sizeLabel;
  final String mp4Url;

  String get qualityLabel => height >= 720 ? '${height}p HD' : '${height}p';

  String get durationLabel {
    final m = durationSec ~/ 60;
    final s = durationSec % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}

class LessonVideoManifest {
  LessonVideoManifest._();

  // Auto-updated by scripts/sync_lesson_videos.py
  static const Map<String, LessonVideoEntry> byId = {};

  static LessonVideoEntry? lookup(String youtubeId) => byId[youtubeId];

  static List<LessonVideoEntry> forBook(int book) =>
      byId.values.where((v) => v.book == book).toList();
}
