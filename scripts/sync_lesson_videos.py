#!/usr/bin/env python3
"""
Download all 132 curriculum YouTube lesson videos at crisp 720p (standard/high
quality so on-screen text is clearly readable), optimize with faststart H.264,
upload to per-book GitHub Releases (media-videos-b1 .. media-videos-b6), and
regenerate both:
  - web_platform/src/data/generated/lesson_videos.json
  - lib/data/lesson_video_manifest.dart
"""

import argparse
import concurrent.futures
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
CURRICULUM_JSON = REPO_ROOT / "web_platform/src/data/generated/curriculum.json"
META_CACHE_JSON = REPO_ROOT / "scripts/lesson_videos_meta.json"
WEB_MANIFEST_JSON = REPO_ROOT / "web_platform/src/data/generated/lesson_videos.json"
DART_MANIFEST_FILE = REPO_ROOT / "lib/data/lesson_video_manifest.dart"
GH_REPO = os.environ.get("GH_REPO", "Muqimovdavronbek/headway-mastery-ai")


def run(cmd, check=True, capture=True, timeout=None):
    return subprocess.run(
        cmd,
        check=check,
        text=True,
        stdout=subprocess.PIPE if capture else None,
        stderr=subprocess.PIPE if capture else None,
        timeout=timeout,
    )


def format_size(num_bytes: int) -> str:
    if num_bytes >= 1024 * 1024:
        return f"{num_bytes / (1024 * 1024):.1f} MB"
    if num_bytes >= 1024:
        return f"{num_bytes / 1024:.0f} KB"
    return f"{num_bytes} B"


def load_book_videos():
    cur = json.loads(CURRICULUM_JSON.read_text(encoding="utf-8"))
    seen = {}
    for topic in cur:
        book = int(topic["book"])
        for vid in topic.get("videoIds", []):
            if vid not in seen:
                seen[vid] = {
                    "youtubeId": vid,
                    "book": book,
                    "topicId": topic["id"],
                    "titleUz": topic["titleUz"],
                }
    return list(seen.values())


def load_meta_cache():
    if META_CACHE_JSON.exists():
        try:
            return json.loads(META_CACHE_JSON.read_text(encoding="utf-8"))
        except Exception:
            return {}
    return {}


def save_meta_cache(meta: dict):
    META_CACHE_JSON.parent.mkdir(parents=True, exist_ok=True)
    META_CACHE_JSON.write_text(
        json.dumps(meta, ensure_ascii=False, indent=2, sort_keys=True) + "\n",
        encoding="utf-8",
    )


def ensure_release(book: int) -> set:
    tag = f"media-videos-b{book}"
    res = run(
        ["gh", "release", "view", tag, "-R", GH_REPO, "--json", "assets"],
        check=False,
    )
    if res.returncode != 0:
        title = f"Headway Mastery AI — Book {book} Lesson Videos (720p HD MP4)"
        notes = (
            f"Direct 720p HD faststart MP4 mirror of Book {book} curriculum "
            f"lesson videos for instant built-in playback and 1-tap offline "
            f"download inside Headway Mastery AI App & Web."
        )
        run(
            [
                "gh",
                "release",
                "create",
                tag,
                "-R",
                GH_REPO,
                "--title",
                title,
                "--notes",
                notes,
                "--prerelease",
            ]
        )
        return set()
    data = json.loads(res.stdout)
    return {a["name"] for a in data.get("assets", [])}


def probe_video(path: Path) -> dict:
    res = run(
        [
            "ffprobe",
            "-v",
            "error",
            "-select_streams",
            "v:0",
            "-show_entries",
            "stream=width,height,codec_name:format=duration,size,bit_rate",
            "-of",
            "json",
            str(path),
        ]
    )
    d = json.loads(res.stdout)
    stream = (d.get("streams") or [{}])[0]
    fmt = d.get("format") or {}
    return {
        "width": int(stream.get("width") or 1280),
        "height": int(stream.get("height") or 720),
        "codec": stream.get("codec_name") or "h264",
        "durationSec": int(float(fmt.get("duration") or 0)),
        "sizeBytes": int(fmt.get("size") or path.stat().st_size),
        "bitRate": int(fmt.get("bit_rate") or 0),
    }


def download_and_encode(item: dict, work_dir: Path, cookies_file: str | None) -> tuple[Path, dict]:
    vid = item["youtubeId"]
    url = f"https://www.youtube.com/watch?v={vid}"
    raw_base = work_dir / f"{vid}_raw"
    raw_mp4 = work_dir / f"{vid}_raw.mp4"
    out_mp4 = work_dir / f"{vid}.mp4"

    # Prefer crisp 720p HTTPS DASH (compact & sharp; avoids 5x larger HLS streams);
    # fall back to 480p or best available <= 1080p if 720p doesn't exist.
    fmt_selector = (
        "bestvideo[height<=720][height>=480][ext=mp4][protocol=https]+bestaudio[ext=m4a][protocol=https]/"
        "bestvideo[height<=720][height>=480][protocol=https]+bestaudio[protocol=https]/"
        "bestvideo[height<=720][height>=480]+bestaudio/"
        "bestvideo[height<=1080][protocol=https]+bestaudio[protocol=https]/"
        "best[height<=720]/best"
    )
    yt_cmd = [
        "yt-dlp",
        "--no-warnings",
        "--no-playlist",
        "--js-runtimes",
        "node",
        "-N",
        "4",
        "-f",
        fmt_selector,
        "--merge-output-format",
        "mp4",
        "--write-info-json",
        "-o",
        f"{raw_base}.%(ext)s",
        url,
    ]
    if cookies_file and os.path.isfile(cookies_file):
        yt_cmd[1:1] = ["--cookies", cookies_file]

    run(yt_cmd, check=True, capture=True, timeout=900)

    if not raw_mp4.exists():
        # Find whatever extension yt-dlp produced
        candidates = [p for p in work_dir.glob(f"{vid}_raw.*") if p.suffix in (".mp4", ".mkv", ".webm")]
        if not candidates:
            raise RuntimeError(f"Downloaded file not found for {vid}")
        raw_mp4 = candidates[0]

    yt_title = item["titleUz"]
    info_json = work_dir / f"{vid}_raw.info.json"
    if info_json.exists():
        try:
            info = json.loads(info_json.read_text(encoding="utf-8"))
            yt_title = info.get("title") or yt_title
        except Exception:
            pass

    src_info = probe_video(raw_mp4)
    # Keep 720p crisp text! If already H.264 <= 720p and compact (< 650 kbps), just faststart remux.
    if (
        src_info["codec"] == "h264"
        and src_info["height"] <= 720
        and 0 < src_info["bitRate"] <= 650000
        and raw_mp4.suffix == ".mp4"
    ):
        run(
            [
                "ffmpeg",
                "-y",
                "-i",
                str(raw_mp4),
                "-c",
                "copy",
                "-movflags",
                "+faststart",
                str(out_mp4),
            ],
            timeout=300,
        )
    else:
        # Encode H.264 CRF 26 at up to 1280x720 (text stays crystal clear!) + 64k mono AAC
        run(
            [
                "ffmpeg",
                "-y",
                "-i",
                str(raw_mp4),
                "-vf",
                "scale='min(1280,iw)':-2",
                "-c:v",
                "libx264",
                "-preset",
                "fast",
                "-crf",
                "26",
                "-pix_fmt",
                "yuv420p",
                "-c:a",
                "aac",
                "-b:a",
                "64k",
                "-ac",
                "1",
                "-movflags",
                "+faststart",
                str(out_mp4),
            ],
            timeout=1200,
        )

    out_info = probe_video(out_mp4)
    tag = f"media-videos-b{item['book']}"
    entry = {
        "youtubeId": vid,
        "book": item["book"],
        "title": yt_title,
        "durationSec": out_info["durationSec"],
        "width": out_info["width"],
        "height": out_info["height"],
        "sizeBytes": out_info["sizeBytes"],
        "sizeLabel": format_size(out_info["sizeBytes"]),
        "mp4Url": f"https://github.com/{GH_REPO}/releases/download/{tag}/{vid}.mp4",
    }
    return out_mp4, entry


def regenerate_manifests(all_items: list[dict], meta_cache: dict):
    # Query actual uploaded assets across media-videos-b1..b6 so manifests ONLY
    # include videos that are 100% live on GitHub Releases!
    live_assets = {}
    for book in range(1, 7):
        tag = f"media-videos-b{book}"
        res = run(
            ["gh", "release", "view", tag, "-R", GH_REPO, "--json", "assets"],
            check=False,
        )
        if res.returncode == 0:
            data = json.loads(res.stdout)
            for a in data.get("assets", []):
                name = a["name"]
                if name.endswith(".mp4"):
                    vid = name[:-4]
                    live_assets[vid] = {
                        "book": book,
                        "tag": tag,
                        "sizeBytes": int(a.get("size") or 0),
                        "url": a.get("url")
                        or f"https://github.com/{GH_REPO}/releases/download/{tag}/{name}",
                    }

    item_by_id = {x["youtubeId"]: x for x in all_items}
    entries = []
    for item in all_items:
        vid = item["youtubeId"]
        if vid not in live_assets:
            continue
        live = live_assets[vid]
        cached = meta_cache.get(vid, {})
        size_bytes = live["sizeBytes"] or cached.get("sizeBytes", 0)
        entry = {
            "youtubeId": vid,
            "book": item["book"],
            "title": cached.get("title") or item["titleUz"],
            "durationSec": int(cached.get("durationSec") or 0),
            "width": int(cached.get("width") or 1280),
            "height": int(cached.get("height") or 720),
            "sizeBytes": size_bytes,
            "sizeLabel": format_size(size_bytes),
            "mp4Url": f"https://github.com/{GH_REPO}/releases/download/{live['tag']}/{vid}.mp4",
        }
        entries.append(entry)

    WEB_MANIFEST_JSON.write_text(
        json.dumps(entries, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    dart_lines = [
        "/// Manifest of YouTube lesson videos downloaded at crisp 720p/standard HD,",
        "/// optimized with faststart MP4, and hosted on GitHub Releases CDN for direct",
        "/// built-in playback and 1-tap offline caching inside the app.",
        "class LessonVideoEntry {",
        "  const LessonVideoEntry({",
        "    required this.youtubeId,",
        "    required this.book,",
        "    required this.title,",
        "    required this.durationSec,",
        "    required this.width,",
        "    required this.height,",
        "    required this.sizeBytes,",
        "    required this.sizeLabel,",
        "    required this.mp4Url,",
        "  });",
        "",
        "  final String youtubeId;",
        "  final int book;",
        "  final String title;",
        "  final int durationSec;",
        "  final int width;",
        "  final int height;",
        "  final int sizeBytes;",
        "  final String sizeLabel;",
        "  final String mp4Url;",
        "",
        "  String get qualityLabel => height >= 720 ? '${height}p HD' : '${height}p';",
        "",
        "  String get durationLabel {",
        "    final m = durationSec ~/ 60;",
        "    final s = durationSec % 60;",
        "    return '$m:${s.toString().padLeft(2, '0')}';",
        "  }",
        "}",
        "",
        "class LessonVideoManifest {",
        "  LessonVideoManifest._();",
        "",
        "  // Auto-generated by scripts/sync_lesson_videos.py",
        "  static const Map<String, LessonVideoEntry> byId = {",
    ]
    for e in entries:
        t_esc = json.dumps(e["title"], ensure_ascii=False)
        u_esc = json.dumps(e["mp4Url"], ensure_ascii=False)
        s_esc = json.dumps(e["sizeLabel"], ensure_ascii=False)
        vid = e["youtubeId"]
        dart_lines.append(
            f'    "{vid}": LessonVideoEntry('
            f'youtubeId: "{vid}", book: {e["book"]}, title: {t_esc}, '
            f'durationSec: {e["durationSec"]}, width: {e["width"]}, height: {e["height"]}, '
            f'sizeBytes: {e["sizeBytes"]}, sizeLabel: {s_esc}, mp4Url: {u_esc}),'
        )
    dart_lines.extend(
        [
            "  };",
            "",
            "  static LessonVideoEntry? lookup(String youtubeId) => byId[youtubeId];",
            "",
            "  static List<LessonVideoEntry> forBook(int book) =>",
            "      byId.values.where((v) => v.book == book).toList();",
            "}",
            "",
        ]
    )
    DART_MANIFEST_FILE.write_text("\n".join(dart_lines), encoding="utf-8")
    print(f"Manifests regenerated with {len(entries)} live videos.")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--book", type=str, default="all", help="Book number 1-6 or 'all'")
    parser.add_argument("--limit", type=int, default=0, help="Max videos to process (0=unlimited)")
    parser.add_argument("--cookies", type=str, default=None, help="Optional cookies.txt path")
    parser.add_argument("--manifest-only", action="store_true", help="Only regenerate manifests")
    args = parser.parse_args()

    all_items = load_book_videos()
    meta_cache = load_meta_cache()

    if args.manifest_only:
        regenerate_manifests(all_items, meta_cache)
        return

    books = [1, 2, 3, 4, 5, 6] if args.book == "all" else [int(args.book)]
    processed = 0
    failed = []

    for book in books:
        tag = f"media-videos-b{book}"
        existing = ensure_release(book)
        targets = [x for x in all_items if x["book"] == book]
        print(f"\n=== Book {book} ({tag}): {len(targets)} videos ({len(existing)} already uploaded) ===")

        for item in targets:
            vid = item["youtubeId"]
            fname = f"{vid}.mp4"
            if fname in existing:
                print(f"[SKIP] {vid} already in {tag}")
                continue
            if args.limit and processed >= args.limit:
                break

            with tempfile.TemporaryDirectory(prefix=f"yt_{vid}_") as td:
                work_dir = Path(td)
                print(f"[WORK] Book {book} | {vid} | {item['titleUz']}")
                try:
                    out_mp4, entry = download_and_encode(item, work_dir, args.cookies)
                    print(
                        f"  -> Encoded {entry['width']}x{entry['height']} "
                        f"({entry['sizeLabel']}), uploading to {tag}..."
                    )
                    run(
                        [
                            "gh",
                            "release",
                            "upload",
                            tag,
                            str(out_mp4),
                            "-R",
                            GH_REPO,
                            "--clobber",
                        ],
                        timeout=600,
                    )
                    meta_cache[vid] = entry
                    save_meta_cache(meta_cache)
                    existing.add(fname)
                    processed += 1
                    print(f"  [OK] Uploaded {vid}.mp4 ({processed} done)")
                except Exception as exc:
                    print(f"  [FAIL] {vid}: {exc}", file=sys.stderr)
                    failed.append((vid, str(exc)))

    regenerate_manifests(all_items, meta_cache)
    if failed:
        print(f"\nCompleted with {len(failed)} failures:")
        for vid, err in failed:
            print(f"  - {vid}: {err[:160]}")


if __name__ == "__main__":
    main()
