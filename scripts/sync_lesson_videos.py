#!/usr/bin/env python3
"""
Network-dropout-proof, resumable pipeline for all 132 curriculum YouTube videos:
- Waits cleanly whenever Wi-Fi/internet disconnects (never skips videos on offline blips)
- Resumes partial yt-dlp downloads from `.yt_cache/partial/<vid>/` (zero wasted bytes)
- Downloads crisp 720p (480p-720p HD so whiteboard/slide text is razor sharp)
- Encodes faststart H.264 (1280x720, 20fps, CRF 29, AAC 48k mono)
- Uploads in <= 5.8 MB resumable chunks to GitHub Releases `media-videos-b1..b6`
- Regenerates `web_platform/src/data/generated/lesson_videos.json` and
  `lib/data/lesson_video_manifest.dart` after every completed video
"""

import argparse
import json
import os
import shutil
import socket
import subprocess
import sys
import tempfile
import time
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
CURRICULUM_JSON = REPO_ROOT / "web_platform/src/data/generated/curriculum.json"
META_CACHE_JSON = REPO_ROOT / "scripts/lesson_videos_meta.json"
WEB_MANIFEST_JSON = REPO_ROOT / "web_platform/src/data/generated/lesson_videos.json"
DART_MANIFEST_FILE = REPO_ROOT / "lib/data/lesson_video_manifest.dart"
CACHE_READY_DIR = REPO_ROOT / ".yt_cache/ready_mp4"
CACHE_PARTIAL_DIR = REPO_ROOT / ".yt_cache/partial"
GH_REPO = os.environ.get("GH_REPO", "Muqimovdavronbek/headway-mastery-ai")


def wait_for_network(host: str = "github.com", port: int = 443):
    announced = False
    while True:
        try:
            with socket.create_connection((host, port), timeout=6):
                if announced:
                    print(f"  [NET] Connection to {host} restored!", flush=True)
                return
        except OSError:
            if not announced:
                print(f"  [NET] Waiting for internet connection ({host})...", flush=True)
                announced = True
            time.sleep(15)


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


def load_meta_cache(book_suffix: str = ""):
    merged = {}
    for p in sorted((REPO_ROOT / "scripts").glob("lesson_videos_meta*.json")):
        try:
            merged.update(json.loads(p.read_text(encoding="utf-8")))
        except Exception:
            pass
    return merged


def save_meta_cache(meta: dict, book_suffix: str = ""):
    path = (
        REPO_ROOT / f"scripts/lesson_videos_meta_{book_suffix}.json"
        if book_suffix
        else META_CACHE_JSON
    )
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(".tmp")
    tmp.write_text(
        json.dumps(meta, ensure_ascii=False, indent=2, sort_keys=True) + "\n",
        encoding="utf-8",
    )
    tmp.replace(path)


def ensure_release(book: int) -> dict:
    """Returns dict of {asset_name: asset_size} already on media-videos-b<book>."""
    tag = f"media-videos-b{book}"
    for attempt in range(1, 6):
        wait_for_network("api.github.com")
        res = run(
            ["gh", "release", "view", tag, "-R", GH_REPO, "--json", "assets"],
            check=False,
            timeout=60,
        )
        if res.returncode == 0:
            data = json.loads(res.stdout)
            return {a["name"]: int(a.get("size") or 0) for a in data.get("assets", [])}
        if "release not found" in (res.stderr or "").lower():
            title = f"Headway Mastery AI — Book {book} Lesson Videos (720p HD MP4)"
            notes = (
                f"Direct 720p HD faststart MP4 mirror of Book {book} curriculum "
                f"lesson videos for instant built-in playback and 1-tap offline "
                f"download inside Headway Mastery AI App & Web."
            )
            cr = run(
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
                ],
                check=False,
                timeout=60,
            )
            if cr.returncode == 0 or "already exists" in (cr.stderr or "").lower():
                continue
        time.sleep(5 * attempt)
    raise RuntimeError(f"Could not ensure release {tag}")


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
        ],
        timeout=60,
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


def download_and_encode(item: dict, cookies_file: str | None) -> tuple[Path, dict]:
    vid = item["youtubeId"]
    url = f"https://www.youtube.com/watch?v={vid}"
    work_dir = CACHE_PARTIAL_DIR / vid
    work_dir.mkdir(parents=True, exist_ok=True)
    raw_base = work_dir / f"{vid}_raw"
    raw_mp4 = work_dir / f"{vid}_raw.mp4"
    out_mp4 = work_dir / f"{vid}.mp4"

    fmt_selector = (
        "bestvideo[height<=720][height>=480][ext=mp4][protocol=https]+bestaudio[ext=m4a][protocol=https]/"
        "bestvideo[height<=720][height>=480][protocol=https]+bestaudio[protocol=https]/"
        "bestvideo[height<=720][height>=480]+bestaudio/"
        "bestvideo[height<=1080][protocol=https]+bestaudio[protocol=https]/"
        "best[height<=720]/best"
    )
    yt_bin = (
        "/home/admin3011/.local/bin/yt-dlp"
        if os.path.isfile("/home/admin3011/.local/bin/yt-dlp")
        else "yt-dlp"
    )
    yt_cmd = [
        yt_bin,
        "--no-warnings",
        "--no-playlist",
        "--continue",
        "--retries",
        "20",
        "--fragment-retries",
        "20",
        "--retry-sleep",
        "5",
        "--socket-timeout",
        "30",
        "--js-runtimes",
        "node",
        "-N",
        "2",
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

    # Retry download cleanly across transient network drops (resuming partial files)
    last_err = ""
    for dl_try in range(1, 5):
        if raw_mp4.exists() and raw_mp4.stat().st_size > 100000:
            break
        wait_for_network("www.youtube.com")
        try:
            res = run(yt_cmd, check=False, capture=True, timeout=2400)
            if res.returncode == 0:
                break
            last_err = (res.stderr or res.stdout or "").strip()[-240:]
            # Permanent YouTube unavailable errors: don't waste retries
            lower = last_err.lower()
            if any(
                k in lower
                for k in (
                    "video unavailable",
                    "private video",
                    "this video has been removed",
                    "account associated with this video has been terminated",
                )
            ):
                raise RuntimeError(f"UNAVAILABLE: {last_err}")
            print(f"    [DL RETRY {dl_try}/4] {vid}: {last_err[:120]}", flush=True)
            time.sleep(10 * dl_try)
        except subprocess.TimeoutExpired:
            print(f"    [DL TIMEOUT {dl_try}/4] {vid}: resuming partial file...", flush=True)
            last_err = "yt-dlp timeout (resuming)"
            time.sleep(5)

    if not raw_mp4.exists():
        candidates = [
            p
            for p in work_dir.glob(f"{vid}_raw.*")
            if p.suffix in (".mp4", ".mkv", ".webm") and not p.name.endswith(".part")
        ]
        if not candidates:
            raise RuntimeError(f"Download failed for {vid}: {last_err}")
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
    if (
        src_info["codec"] == "h264"
        and src_info["height"] <= 720
        and 0 < src_info["bitRate"] <= 480000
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
        run(
            [
                "ffmpeg",
                "-y",
                "-i",
                str(raw_mp4),
                "-vf",
                "scale='min(1280,iw)':-2,fps=20",
                "-c:v",
                "libx264",
                "-preset",
                "fast",
                "-crf",
                "29",
                "-pix_fmt",
                "yuv420p",
                "-c:a",
                "aac",
                "-b:a",
                "48k",
                "-ac",
                "1",
                "-movflags",
                "+faststart",
                str(out_mp4),
            ],
            timeout=2400,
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


def upload_asset_with_retry(tag: str, file_path: Path, max_retries: int = 8):
    for attempt in range(1, max_retries + 1):
        wait_for_network("uploads.github.com")
        try:
            res = run(
                ["gh", "release", "upload", tag, str(file_path), "-R", GH_REPO, "--clobber"],
                check=False,
                timeout=300,
            )
            if res.returncode == 0:
                return
            err = (res.stderr or "").strip()[:140]
        except subprocess.TimeoutExpired:
            err = "upload timeout (300s)"
        print(
            f"    [WARN] Upload {file_path.name} attempt {attempt}/{max_retries} failed: {err}",
            flush=True,
        )
        time.sleep(min(60, 6 * attempt))
    raise RuntimeError(f"Upload failed for {file_path.name} after {max_retries} attempts")


def upload_video_smart(tag: str, mp4_path: Path, existing: dict, chunk_mb: float, split_above_mb: float) -> list[str]:
    size = mp4_path.stat().st_size
    split_above = int(split_above_mb * 1024 * 1024)
    chunk_bytes = int(chunk_mb * 1024 * 1024)

    if size <= split_above:
        if mp4_path.name not in existing or existing[mp4_path.name] != size:
            upload_asset_with_retry(tag, mp4_path)
            existing[mp4_path.name] = size
        return []

    data = mp4_path.read_bytes()
    total_parts = (len(data) + chunk_bytes - 1) // chunk_bytes
    part_names = []
    with tempfile.TemporaryDirectory(prefix="rel_chunks_") as td:
        tdir = Path(td)
        for i in range(total_parts):
            pname = f"{mp4_path.name}.p{i:02d}"
            part_names.append(pname)
            chunk = data[i * chunk_bytes : (i + 1) * chunk_bytes]
            if pname in existing and existing[pname] == len(chunk):
                print(f"    [SKIP CHUNK] {pname} already uploaded", flush=True)
                continue
            pfile = tdir / pname
            pfile.write_bytes(chunk)
            print(f"    [UPLOAD] {pname} ({len(chunk)/1048576:.1f} MB)...", flush=True)
            upload_asset_with_retry(tag, pfile)
            existing[pname] = len(chunk)

        mname = f"{mp4_path.name}.chunks.json"
        mfile = tdir / mname
        mfile.write_text(
            json.dumps(
                {
                    "name": mp4_path.name,
                    "totalBytes": len(data),
                    "parts": part_names,
                },
                indent=2,
            )
            + "\n",
            encoding="utf-8",
        )
        upload_asset_with_retry(tag, mfile)
        existing[mname] = mfile.stat().st_size

    return [f"https://github.com/{GH_REPO}/releases/download/{tag}/{p}" for p in part_names]


def regenerate_manifests(all_items: list[dict], meta_cache: dict):
    live_videos = {}
    for book in range(1, 7):
        tag = f"media-videos-b{book}"
        wait_for_network("api.github.com")
        res = run(
            ["gh", "release", "view", tag, "-R", GH_REPO, "--json", "assets"],
            check=False,
            timeout=60,
        )
        if res.returncode != 0:
            continue
        data = json.loads(res.stdout)
        assets = {a["name"]: int(a.get("size") or 0) for a in data.get("assets", [])}

        for name, sz in assets.items():
            if name.endswith(".mp4"):
                vid = name[:-4]
                live_videos[vid] = {
                    "book": book,
                    "tag": tag,
                    "sizeBytes": sz,
                    "partUrls": [],
                }
            elif name.endswith(".mp4.chunks.json"):
                vid = name[: -len(".mp4.chunks.json")]
                parts = sorted(
                    k for k in assets if k.startswith(f"{vid}.mp4.p") and k[-2:].isdigit()
                )
                if parts:
                    total_sz = sum(assets[p] for p in parts)
                    live_videos[vid] = {
                        "book": book,
                        "tag": tag,
                        "sizeBytes": total_sz,
                        "partUrls": [
                            f"https://github.com/{GH_REPO}/releases/download/{tag}/{p}"
                            for p in parts
                        ],
                    }

    entries = []
    for item in all_items:
        vid = item["youtubeId"]
        if vid not in live_videos:
            continue
        live = live_videos[vid]
        cached = meta_cache.get(vid, {})
        size_bytes = live["sizeBytes"] or cached.get("sizeBytes", 0)
        entries.append(
            {
                "youtubeId": vid,
                "book": item["book"],
                "title": cached.get("title") or item["titleUz"],
                "durationSec": int(cached.get("durationSec") or 0),
                "width": int(cached.get("width") or 1280),
                "height": int(cached.get("height") or 720),
                "sizeBytes": size_bytes,
                "sizeLabel": format_size(size_bytes),
                "mp4Url": f"https://github.com/{GH_REPO}/releases/download/{live['tag']}/{vid}.mp4",
                "partUrls": live["partUrls"],
            }
        )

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
        "    this.partUrls = const [],",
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
        "  /// When non-empty, the MP4 is split into <= 6 MB resumable chunks for fast,",
        "  /// dropout-proof offline download on slow village networks.",
        "  final List<String> partUrls;",
        "",
        "  bool get isChunked => partUrls.isNotEmpty;",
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
        p_esc = json.dumps(e["partUrls"], ensure_ascii=False)
        vid = e["youtubeId"]
        dart_lines.append(
            f'    "{vid}": LessonVideoEntry('
            f'youtubeId: "{vid}", book: {e["book"]}, title: {t_esc}, '
            f'durationSec: {e["durationSec"]}, width: {e["width"]}, height: {e["height"]}, '
            f'sizeBytes: {e["sizeBytes"]}, sizeLabel: {s_esc}, mp4Url: {u_esc}, '
            f'partUrls: {p_esc}),'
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
    print(f"Manifests regenerated with {len(entries)} live videos.", flush=True)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--books", type=str, default="1,2,3,4,5,6", help="Comma-separated books e.g. 1,2,3")
    parser.add_argument("--book", type=str, default="", help="Single book number or 'all'")
    parser.add_argument("--limit", type=int, default=0, help="Max videos to process (0=unlimited)")
    parser.add_argument("--chunk-mb", type=float, default=5.0, help="Chunk size MB for large MP4s")
    parser.add_argument("--split-above-mb", type=float, default=6.5, help="Split MP4s larger than this MB")
    parser.add_argument("--cookies", type=str, default=None, help="Optional cookies.txt path")
    parser.add_argument("--manifest-only", action="store_true", help="Only regenerate manifests")
    parser.add_argument("--skip-manifest", action="store_true", help="Skip regenerating shared manifests")
    args = parser.parse_args()

    all_items = load_book_videos()
    if args.book and args.book != "all":
        books = [int(args.book)]
    else:
        books = [int(b.strip()) for b in args.books.split(",") if b.strip()]

    book_suffix = "b" + "_".join(str(b) for b in books)
    meta_cache = load_meta_cache(book_suffix)

    if args.manifest_only:
        regenerate_manifests(all_items, meta_cache)
        return

    processed = 0
    unavailable = []
    failed = []

    for book in books:
        tag = f"media-videos-b{book}"
        existing = ensure_release(book)
        targets = [x for x in all_items if x["book"] == book]
        targets.sort(
            key=lambda x: 0
            if (CACHE_READY_DIR / f"b{book}" / f"{x['youtubeId']}.mp4").exists()
            else 1
        )
        done_already = sum(
            1
            for x in targets
            if f"{x['youtubeId']}.mp4" in existing
            or f"{x['youtubeId']}.mp4.chunks.json" in existing
        )
        print(
            f"\n=== Book {book} ({tag}): {done_already}/{len(targets)} already uploaded ===",
            flush=True,
        )

        for pass_num in (1, 2):
            pending = [
                x
                for x in targets
                if f"{x['youtubeId']}.mp4" not in existing
                and f"{x['youtubeId']}.mp4.chunks.json" not in existing
                and x["youtubeId"] not in unavailable
            ]
            if not pending:
                break
            if pass_num == 2:
                print(f"--- Book {book} Pass 2 retry ({len(pending)} remaining) ---", flush=True)

            for item in pending:
                vid = item["youtubeId"]
                fname = f"{vid}.mp4"
                if args.limit and processed >= args.limit:
                    break

                book_cache = CACHE_READY_DIR / f"b{book}"
                book_cache.mkdir(parents=True, exist_ok=True)
                cached_mp4 = book_cache / fname

                print(f"[WORK] Book {book} | {vid} | {item['titleUz']}", flush=True)
                try:
                    if cached_mp4.exists() and cached_mp4.stat().st_size > 100000:
                        out_mp4 = cached_mp4
                        info = probe_video(out_mp4)
                        entry = meta_cache.get(vid) or {
                            "youtubeId": vid,
                            "book": book,
                            "title": item["titleUz"],
                            "durationSec": info["durationSec"],
                            "width": info["width"],
                            "height": info["height"],
                            "sizeBytes": info["sizeBytes"],
                            "sizeLabel": format_size(info["sizeBytes"]),
                            "mp4Url": f"https://github.com/{GH_REPO}/releases/download/{tag}/{vid}.mp4",
                        }
                        meta_cache[vid] = entry
                        save_meta_cache(meta_cache, book_suffix)
                        print(f"  -> Reusing cached {out_mp4.name} ({entry['sizeLabel']})", flush=True)
                    else:
                        out_mp4, entry = download_and_encode(item, args.cookies)
                        shutil.copy2(out_mp4, cached_mp4)
                        # Clean up raw partial dir once encoded & cached
                        shutil.rmtree(CACHE_PARTIAL_DIR / vid, ignore_errors=True)
                        out_mp4 = cached_mp4
                        meta_cache[vid] = entry
                        save_meta_cache(meta_cache, book_suffix)
                        print(
                            f"  -> Encoded {entry['width']}x{entry['height']} "
                            f"({entry['sizeLabel']}), uploading to {tag}...",
                            flush=True,
                        )

                    upload_video_smart(tag, out_mp4, existing, args.chunk_mb, args.split_above_mb)
                    processed += 1
                    print(f"  [OK] Uploaded {vid}.mp4 ({processed} done in this worker)", flush=True)
                    if not args.skip_manifest:
                        regenerate_manifests(all_items, meta_cache)
                except Exception as exc:
                    msg = str(exc)
                    print(f"  [FAIL] {vid}: {msg[:200]}", file=sys.stderr, flush=True)
                    if "UNAVAILABLE:" in msg:
                        unavailable.append(vid)
                    elif pass_num == 2:
                        failed.append((vid, msg))

    if not args.skip_manifest:
        regenerate_manifests(all_items, meta_cache)
    if unavailable:
        print(f"\nPermanently unavailable on YouTube ({len(unavailable)}): {unavailable}", flush=True)
    if failed:
        print(f"\nRemaining failures ({len(failed)}):", flush=True)
        for vid, err in failed:
            print(f"  - {vid}: {err[:160]}", flush=True)


if __name__ == "__main__":
    main()
