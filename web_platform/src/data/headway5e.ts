import rawReadings from './generated/readings.json';
import rawPortfolio from './generated/portfolio.json';
import rawWordlist from './generated/wordlist.json';
import rawLibrary from './generated/library_resources.json';
import rawMediaCatalog from './generated/media_catalog.json';
import rawLessonVideos from './generated/lesson_videos.json';
import type {
  HeadwayMediaItem,
  LessonVideoEntry,
  LibraryResource,
  OfficialWordlistEntry,
  PortfolioCanDoItem,
  ReadingPassage,
} from '../types';

export const READINGS: ReadingPassage[] = rawReadings as ReadingPassage[];
export const PORTFOLIO_ITEMS: PortfolioCanDoItem[] =
  rawPortfolio as PortfolioCanDoItem[];
export const OFFICIAL_WORDLIST: OfficialWordlistEntry[] =
  rawWordlist as OfficialWordlistEntry[];
export const LIBRARY_RESOURCES: LibraryResource[] =
  rawLibrary as LibraryResource[];
export const MEDIA_CATALOG: HeadwayMediaItem[] =
  rawMediaCatalog as HeadwayMediaItem[];
export const LESSON_VIDEOS: LessonVideoEntry[] =
  rawLessonVideos as LessonVideoEntry[];

const LESSON_VIDEO_MAP: Record<string, LessonVideoEntry> = Object.fromEntries(
  LESSON_VIDEOS.map((v) => [v.youtubeId, v]),
);

export function getLessonVideo(
  youtubeId: string | undefined,
): LessonVideoEntry | undefined {
  if (!youtubeId) return undefined;
  return LESSON_VIDEO_MAP[youtubeId];
}

export const BOOK_PDFS: HeadwayMediaItem[] = MEDIA_CATALOG.filter(
  (m) => m.kind === 'book_pdf',
);
export const READING_PDFS: HeadwayMediaItem[] = MEDIA_CATALOG.filter(
  (m) => m.kind === 'reading_pdf',
);
export const UNIT_VIDEOS: HeadwayMediaItem[] = MEDIA_CATALOG.filter(
  (m) => m.kind === 'video',
);
export const AUDIO_TRACKS: HeadwayMediaItem[] = MEDIA_CATALOG.filter(
  (m) => m.kind === 'sb_audio' || m.kind === 'wb_audio',
);

export const HEADWAY_DRIVE_ROOT_URL =
  'https://drive.google.com/drive/folders/17X1pDMZXmQmjVMZlsWqLdvf5YJ-QQ7Rv';

export function getMediaForTopic(topicId: number): HeadwayMediaItem[] {
  return MEDIA_CATALOG.filter((m) => m.topicId === topicId);
}

export function getBookPdfsForBook(book: number): HeadwayMediaItem[] {
  if (book <= 0) return BOOK_PDFS;
  return BOOK_PDFS.filter((m) => m.book === book);
}

export function getReadingsForTopic(topicId: number): ReadingPassage[] {
  return READINGS.filter((r) => r.topicId === topicId);
}

export function getReadingsForBook(book: number): ReadingPassage[] {
  if (book <= 0) return READINGS;
  return READINGS.filter((r) => r.book === book);
}

export function getPortfolioForTopic(topicId: number): PortfolioCanDoItem[] {
  return PORTFOLIO_ITEMS.filter((p) => p.topicId === topicId);
}

export function getPortfolioForBook(book: number): PortfolioCanDoItem[] {
  if (book <= 0) return PORTFOLIO_ITEMS;
  return PORTFOLIO_ITEMS.filter((p) => p.book === book);
}

export function getWordlistForUnit(unit: number): OfficialWordlistEntry[] {
  if (unit <= 0) return OFFICIAL_WORDLIST;
  return OFFICIAL_WORDLIST.filter((w) => w.unit === unit);
}

export function getLibraryResourcesForBook(book: number): LibraryResource[] {
  if (book <= 0) return LIBRARY_RESOURCES;
  return LIBRARY_RESOURCES.filter((r) => r.book === book);
}
