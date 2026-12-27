import rawPlaylists from './generated/playlists.json';
import type { ResourcePlaylist } from '../types';

export const PLAYLISTS: ResourcePlaylist[] = rawPlaylists as ResourcePlaylist[];

export function getPlaylistUrl(item: ResourcePlaylist): string {
  return item.isSingleVideo
    ? `https://www.youtube.com/watch?v=${item.youtubeId}`
    : `https://www.youtube.com/playlist?list=${item.youtubeId}`;
}

export function getPlaylistEmbedUrl(item: ResourcePlaylist): string {
  return item.isSingleVideo
    ? `https://www.youtube.com/embed/${item.youtubeId}?rel=0`
    : `https://www.youtube.com/embed/videoseries?list=${item.youtubeId}&rel=0`;
}
