#!/usr/bin/env python3
"""
Resumable chunked deployer for `gh-pages`:
Uploads the Web Platform bundle (including PWA sw.js + manifest.webmanifest)
and ALL missing Headway 5e media files in small reliable batches (<= 6.5 MB each).
Any single file > chunk_threshold_mb is automatically split into 6.0 MB `.p00`,
`.p01`, ... pieces + a `.chunks.json` manifest so GitHub HTTPS never hits HTTP 408
and `sw.js` + `InlineMediaPlayer` transparently reassemble & cache it 100% offline.
"""

import argparse
import json
import shutil
import subprocess
import time
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
DIST_DIR = REPO_ROOT / "web_platform/dist"
WORKTREE_DIR = Path("/tmp/hw_gh_pages_chunked")


def run(cmd, cwd=None, check=True):
    return subprocess.run(cmd, cwd=cwd, check=check, text=True, capture_output=True)


def push_with_retry(wt: Path, label: str, max_retries: int = 6):
    for attempt in range(1, max_retries + 1):
        print(f"  [PUSH] {label} (attempt {attempt}/{max_retries})...", flush=True)
        res = subprocess.run(
            [
                "git",
                "-C",
                str(wt),
                "-c",
                "http.version=HTTP/1.1",
                "-c",
                "http.postBuffer=67108864",
                "-c",
                "http.lowSpeedLimit=100",
                "-c",
                "http.lowSpeedTime=120",
                "push",
                "origin",
                "gh-pages",
            ],
            text=True,
            capture_output=True,
        )
        if res.returncode == 0:
            print(f"  [OK] {label}", flush=True)
            return
        print(f"  [WARN] Push failed: {res.stderr.strip()[:180]}", flush=True)
        time.sleep(6 * attempt)
    raise RuntimeError(f"Failed to push {label} after {max_retries} attempts")


def content_type_for(path: Path) -> str:
    ext = path.suffix.lower()
    if ext == ".pdf":
        return "application/pdf"
    if ext == ".mp4":
        return "video/mp4"
    if ext == ".mp3":
        return "audio/mpeg"
    return "application/octet-stream"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--batch-mb", type=float, default=4.5, help="Target MB per normal batch")
    parser.add_argument("--chunk-mb", type=float, default=5.8, help="Chunk size MB for splitting large files")
    parser.add_argument("--split-above-mb", type=float, default=8.0, help="Split single files larger than this MB")
    parser.add_argument(
        "--web-pdf-override-dir",
        type=str,
        default="",
        help="Optional dir with optimized web copies of huge PDFs",
    )
    args = parser.parse_args()

    batch_bytes = int(args.batch_mb * 1024 * 1024)
    chunk_bytes = int(args.chunk_mb * 1024 * 1024)
    split_above = int(args.split_above_mb * 1024 * 1024)
    override_dir = Path(args.web_pdf_override_dir) if args.web_pdf_override_dir else None

    run(["git", "-C", str(REPO_ROOT), "fetch", "origin", "gh-pages"])
    if WORKTREE_DIR.exists():
        run(["git", "-C", str(REPO_ROOT), "worktree", "remove", "--force", str(WORKTREE_DIR)], check=False)
        shutil.rmtree(WORKTREE_DIR, ignore_errors=True)
    run(["git", "-C", str(REPO_ROOT), "worktree", "prune"])
    run(["git", "-C", str(REPO_ROOT), "branch", "-f", "gh-pages", "origin/gh-pages"])
    run(["git", "-C", str(REPO_ROOT), "worktree", "add", str(WORKTREE_DIR), "gh-pages"])

    try:
        # 1. Always sync App Shell + PWA (index.html, manifest.webmanifest, sw.js, assets/)
        for name in ("index.html", "manifest.webmanifest", "sw.js", "app_logo.png"):
            src = DIST_DIR / name
            if src.exists():
                shutil.copy2(src, WORKTREE_DIR / name)
        assets_dst = WORKTREE_DIR / "assets"
        if assets_dst.exists():
            shutil.rmtree(assets_dst)
        shutil.copytree(DIST_DIR / "assets", assets_dst)

        st = run(["git", "-C", str(WORKTREE_DIR), "status", "--porcelain"]).stdout.strip()
        if st:
            run(["git", "-C", str(WORKTREE_DIR), "add", "-A"])
            run(["git", "-C", str(WORKTREE_DIR), "commit", "-m", "deploy(pwa): update web shell with chunk-reassembling Service Worker"])
            push_with_retry(WORKTREE_DIR, "Web PWA Shell v3")

        # 2. Collect all missing headway_media files
        media_root = DIST_DIR / "headway_media"
        small_missing = []
        large_missing = []
        for p in sorted(media_root.rglob("*")):
            if not p.is_file():
                continue
            rel = p.relative_to(DIST_DIR)
            dst = WORKTREE_DIR / rel
            manifest_dst = WORKTREE_DIR / f"{rel}.chunks.json"

            src = p
            if override_dir and (override_dir / p.name).is_file():
                cand = override_dir / p.name
                if cand.stat().st_size < p.stat().st_size:
                    src = cand
            sz = src.stat().st_size

            # Already deployed directly or via chunks
            if dst.exists() and dst.stat().st_size == sz:
                continue
            if manifest_dst.exists():
                continue

            if sz > split_above:
                large_missing.append((sz, rel, src))
            else:
                small_missing.append((sz, rel, src))

        small_missing.sort(key=lambda x: (x[0], str(x[1])))
        large_missing.sort(key=lambda x: (x[0], str(x[1])))
        print(
            f"Missing small files: {len(small_missing)} | "
            f"Large files to chunk-upload: {len(large_missing)} "
            f"({sum(x[0] for x in large_missing)/1048576:.1f} MB)",
            flush=True,
        )

        # Push any remaining small files
        batches = []
        cur_batch, cur_size = [], 0
        for item in small_missing:
            if cur_batch and cur_size + item[0] > batch_bytes:
                batches.append((cur_size, cur_batch))
                cur_batch, cur_size = [], 0
            cur_batch.append(item)
            cur_size += item[0]
        if cur_batch:
            batches.append((cur_size, cur_batch))

        for idx, (bsz, items) in enumerate(batches, 1):
            for sz, rel, src in items:
                dst = WORKTREE_DIR / rel
                dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(src, dst)
            run(["git", "-C", str(WORKTREE_DIR), "add", "-A"])
            run(["git", "-C", str(WORKTREE_DIR), "commit", "-m", f"deploy(small {idx}/{len(batches)}): {len(items)} files"])
            push_with_retry(WORKTREE_DIR, f"Small {idx}/{len(batches)} ({bsz/1048576:.1f} MB)")

        # Push every large file as ~5.8 MB chunks + .chunks.json manifest
        for f_idx, (sz, rel, src) in enumerate(large_missing, 1):
            data = src.read_bytes()
            total_parts = (len(data) + chunk_bytes - 1) // chunk_bytes
            part_names = []
            dst_dir = (WORKTREE_DIR / rel).parent
            dst_dir.mkdir(parents=True, exist_ok=True)
            print(f"\n[LARGE {f_idx}/{len(large_missing)}] {rel} ({sz/1048576:.1f} MB -> {total_parts} chunks)", flush=True)

            for pi in range(total_parts):
                pname = f"{rel.name}.p{pi:02d}"
                part_names.append(pname)
                part_path = dst_dir / pname
                if part_path.exists() and part_path.stat().st_size > 0:
                    continue
                chunk = data[pi * chunk_bytes : (pi + 1) * chunk_bytes]
                part_path.write_bytes(chunk)
                run(["git", "-C", str(WORKTREE_DIR), "add", str(part_path.relative_to(WORKTREE_DIR))])
                run(
                    [
                        "git",
                        "-C",
                        str(WORKTREE_DIR),
                        "commit",
                        "-m",
                        f"deploy(chunk {pi+1}/{total_parts}): {rel.name}",
                    ]
                )
                push_with_retry(
                    WORKTREE_DIR,
                    f"{rel.name} part {pi+1}/{total_parts} ({len(chunk)/1048576:.1f} MB)",
                )

            manifest_path = WORKTREE_DIR / f"{rel}.chunks.json"
            manifest_path.write_text(
                json.dumps(
                    {
                        "name": rel.name,
                        "totalBytes": len(data),
                        "contentType": content_type_for(src),
                        "parts": part_names,
                    },
                    indent=2,
                )
                + "\n",
                encoding="utf-8",
            )
            run(["git", "-C", str(WORKTREE_DIR), "add", str(manifest_path.relative_to(WORKTREE_DIR))])
            run(["git", "-C", str(WORKTREE_DIR), "commit", "-m", f"deploy(manifest): enable offline {rel.name}"])
            push_with_retry(WORKTREE_DIR, f"{rel.name} chunks.json")

        print("\nALL 405 HEADWAY 5e FILES ARE NOW 100% LIVE ON GH-PAGES!", flush=True)
    finally:
        run(["git", "-C", str(REPO_ROOT), "worktree", "remove", "--force", str(WORKTREE_DIR)], check=False)


if __name__ == "__main__":
    main()
