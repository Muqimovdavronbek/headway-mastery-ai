/// Represents a single extracted Headway 5th Edition file bundled inside the app
/// (PDF Book, Dyslexic Reading PDF, MP4 Video Lesson, or MP3 Audio CD Track).
class HeadwayMediaItem {
  const HeadwayMediaItem({
    required this.id,
    required this.book,
    required this.unit,
    required this.topicId,
    required this.kind,
    required this.titleUz,
    required this.subtitleUz,
    required this.relativePath,
    required this.sizeLabel,
  });

  final String id;
  final int book; // 1 = Beginner, 2 = Elementary
  final int unit; // 0 = full book, 1..14 = Beginner unit, 1..12 = Elementary unit
  final int topicId; // 0 = full book, 1..26 = exact topic
  /// 'book_pdf' | 'reading_pdf' | 'video' | 'sb_audio' | 'wb_audio'
  final String kind;
  final String titleUz;
  final String subtitleUz;
  /// Relative path under `headway_media/...` (used for both Web `./headway_media/...`
  /// and Flutter `assets/headway_media/...`).
  final String relativePath;
  final String sizeLabel;

  String get flutterAssetPath => 'assets/$relativePath';
  bool get isPdf => kind == 'book_pdf' || kind == 'reading_pdf';
  bool get isVideo => kind == 'video';
  bool get isAudio => kind == 'sb_audio' || kind == 'wb_audio';
}
