import rawTopics from './generated/curriculum.json';
import type { TopicModel } from '../types';

export const TOTAL_DAYS = 25;
export const TOTAL_TOPICS = 74;

export const TOPICS: TopicModel[] = rawTopics as TopicModel[];

export interface BookMeta {
  book: number;
  titleUz: string;
  level: string;
  cefr: string;
  daysRange: string;
  color: string;
  bgSoft: string;
  borderSoft: string;
  textClass: string;
  badgeClass: string;
  gradientClass: string;
}

export const BOOKS_META: BookMeta[] = [
  {
    book: 1,
    titleUz: '1-kitob • Beginner (A1)',
    level: 'Beginner',
    cefr: 'A1',
    daysRange: '1–5-kun',
    color: '#10B981',
    bgSoft: 'bg-emerald-500/15',
    borderSoft: 'border-emerald-500/35',
    textClass: 'text-emerald-400',
    badgeClass: 'bg-emerald-500/15 text-emerald-400 border-emerald-500/30',
    gradientClass: 'from-emerald-500 to-teal-500',
  },
  {
    book: 2,
    titleUz: '2-kitob • Elementary (A2)',
    level: 'Elementary',
    cefr: 'A2',
    daysRange: '5–9-kun',
    color: '#0EA5E9',
    bgSoft: 'bg-sky-500/15',
    borderSoft: 'border-sky-500/35',
    textClass: 'text-sky-400',
    badgeClass: 'bg-sky-500/15 text-sky-400 border-sky-500/30',
    gradientClass: 'from-sky-500 to-blue-500',
  },
  {
    book: 3,
    titleUz: '3-kitob • Pre-Intermediate (B1)',
    level: 'Pre-Intermediate',
    cefr: 'B1',
    daysRange: '10–13-kun',
    color: '#6366F1',
    bgSoft: 'bg-indigo-500/15',
    borderSoft: 'border-indigo-500/35',
    textClass: 'text-indigo-400',
    badgeClass: 'bg-indigo-500/15 text-indigo-400 border-indigo-500/30',
    gradientClass: 'from-indigo-500 to-blue-600',
  },
  {
    book: 4,
    titleUz: '4-kitob • Intermediate (B1+)',
    level: 'Intermediate',
    cefr: 'B1+',
    daysRange: '14–17-kun',
    color: '#8B5CF6',
    bgSoft: 'bg-violet-500/15',
    borderSoft: 'border-violet-500/35',
    textClass: 'text-violet-400',
    badgeClass: 'bg-violet-500/15 text-violet-400 border-violet-500/30',
    gradientClass: 'from-violet-500 to-purple-600',
  },
  {
    book: 5,
    titleUz: '5-kitob • Upper-Intermediate (B2)',
    level: 'Upper-Intermediate',
    cefr: 'B2',
    daysRange: '18–21-kun',
    color: '#F59E0B',
    bgSoft: 'bg-amber-500/15',
    borderSoft: 'border-amber-500/35',
    textClass: 'text-amber-400',
    badgeClass: 'bg-amber-500/15 text-amber-400 border-amber-500/30',
    gradientClass: 'from-amber-500 to-orange-500',
  },
  {
    book: 6,
    titleUz: '6-kitob • Advanced (C1)',
    level: 'Advanced',
    cefr: 'C1',
    daysRange: '22–25-kun',
    color: '#F43F5E',
    bgSoft: 'bg-rose-500/15',
    borderSoft: 'border-rose-500/35',
    textClass: 'text-rose-400',
    badgeClass: 'bg-rose-500/15 text-rose-400 border-rose-500/30',
    gradientClass: 'from-rose-500 to-pink-600',
  },
];

export function getBookMeta(book: number): BookMeta {
  return BOOKS_META.find((b) => b.book === book) ?? BOOKS_META[0];
}

export function getTopicById(id: number): TopicModel {
  return TOPICS.find((t) => t.id === id) ?? TOPICS[0];
}

export function getTopicsByDay(day: number): TopicModel[] {
  return TOPICS.filter((t) => t.day === day);
}

export function getTopicsByBook(book: number): TopicModel[] {
  return TOPICS.filter((t) => t.book === book);
}

export function formatUnitTag(topic: TopicModel): string {
  return `${topic.book}-kitob, U${topic.unit}`;
}
