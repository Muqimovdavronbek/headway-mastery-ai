/// CEFR Can-Do self-assessment item from Headway 5th Edition Language Portfolio.
class PortfolioCanDoItem {
  const PortfolioCanDoItem({
    required this.id,
    required this.book,
    required this.unit,
    required this.topicId,
    required this.cefr,
    required this.skillUz,
    required this.statementEn,
    required this.statementUz,
  });

  final String id;
  final int book;
  final int unit;
  final int topicId;
  final String cefr;
  final String skillUz;
  final String statementEn;
  final String statementUz;
}

/// Entry from the official Headway 5th Edition Beginner Wordlist (950 words).
class OfficialWordlistEntry {
  const OfficialWordlistEntry({
    required this.id,
    required this.word,
    required this.pos,
    required this.phonetic,
    required this.exampleEn,
    required this.unit,
    required this.topicId,
    required this.book,
  });

  final String id;
  final String word;
  final String pos;
  final String phonetic;
  final String exampleEn;
  final int unit;
  final int topicId;
  final int book;
}

/// Official Headway 5th Edition PDF Book, Workbook, Audio CD, or Video Pack
/// hosted in Google Drive Library.
class LibraryResource {
  const LibraryResource({
    required this.id,
    required this.book,
    required this.kind,
    required this.titleUz,
    required this.subtitleUz,
    required this.sizeLabel,
    required this.detailsUz,
    required this.url,
  });

  final String id;
  final int book; // 1 = Beginner, 2 = Elementary
  final String kind; // 'pdf' | 'audio' | 'video' | 'archive'
  final String titleUz;
  final String subtitleUz;
  final String sizeLabel;
  final String detailsUz;
  final String url;
}
