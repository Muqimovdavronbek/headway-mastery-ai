import rawReadings from './generated/readings.json';
import rawPortfolio from './generated/portfolio.json';
import rawWordlist from './generated/wordlist.json';
import rawLibrary from './generated/library_resources.json';
import type {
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

export const HEADWAY_DRIVE_ROOT_URL =
  'https://drive.google.com/drive/folders/17X1pDMZXmQmjVMZlsWqLdvf5YJ-QQ7Rv';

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
