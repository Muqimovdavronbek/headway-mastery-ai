/// YouTube playlist or video resource for the Book Audio & Workbook Hub.
class ResourcePlaylist {
  const ResourcePlaylist({
    required this.id,
    required this.titleUz,
    required this.categoryUz,
    required this.book,
    required this.youtubeId,
    required this.isSingleVideo,
    required this.descriptionUz,
  });

  final String id;
  final String titleUz;
  final String categoryUz;
  final int book; // 0 for general bonus playlists, 1..6 for books
  final String youtubeId;
  final bool isSingleVideo;
  final String descriptionUz;

  String get url => isSingleVideo
      ? 'https://www.youtube.com/watch?v=$youtubeId'
      : 'https://www.youtube.com/playlist?list=$youtubeId';
}
