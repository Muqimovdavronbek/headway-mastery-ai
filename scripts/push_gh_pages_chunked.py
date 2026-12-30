#!/usr/bin/env python3
"""
Resumable chunked deployer for `gh-pages`:
Uploads the Web Platform bundle (including PWA sw.js + manifest.webmanifest)
and ALL missing Headway 5e media files in small reliable batches (~5 MB each)
so slow/throttled HTTPS links never hit HTTP 408 timeouts.
"""

import argparse
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
DIST_DIR = REPO_ROOT / "web_platform/dist"
WORKTREE_DIR = Path("/tmp/hw_gh_pages_chunked")


def run(cmd, cwd=None, check=True):
    return subprocess.run(cmd, cwd=cwd, check=check, text=True, capture_output=True)


def push_with_retry(wt: Path, label: str, max_retries: int = 5):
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
                "http.postBuffer=104857600",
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
        print(f"  [WARN] Push failed: {res.stderr.strip()[:200]}", flush=True)
        time.sleep(5 * attempt)
    raise RuntimeError(f"Failed to push {label} after {max_retries} attempts")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--batch-mb", type=float, default=5.0, help="Target MB per batch commit")
    parser.add_argument("--max-file-mb", type=float, default=25.0, help="Skip single files bigger than this MB unless --include-large")
    parser.add_argument("--include-large", action="store_true")
    args = parser.parse_args()

    batch_bytes = int(args.batch_mb * 1024 * 1024)
    max_file_bytes = int(args.max_file_mb * 1024 * 1024)

    # Sync with remote gh-pages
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
            run(["git", "-C", str(WORKTREE_DIR), "commit", "-m", "deploy(pwa): update web app shell with Service Worker offline cache"])
            push_with_retry(WORKTREE_DIR, "Web PWA Shell")

        # 2. Collect all missing headway_media files
        media_root = DIST_DIR / "headway_media"
        missing = []
        for p in sorted(media_root.rglob("*")):
            if not p.is_file():
                continue
            rel = p.relative_to(DIST_DIR)
            dst = WORKTREE_DIR / rel
            sz = p.stat().st_size
            if dst.exists() and dst.stat().st_size == sz:
                continue
            if not args.include_large and sz > max_file_bytes:
                print(f"[DEFER >{args.max_file_mb}MB] {rel} ({sz/1048576:.1f} MB)", flush=True)
                continue
            missing.append((sz, rel, p))

        # Upload smallest files first (Audio CDs + Reading PDFs + Videos + Workbooks)
        missing.sort(key=lambda x: (x[0], str(x[1])))
        print(f"Missing media files to deploy: {len(missing)} ({sum(x[0] for x in missing)/1048576:.1f} MB)", flush=True)

        # Group into ~batch_mb chunks
        batches = []
        cur_batch = []
        cur_size = 0
        for item in missing:
            sz = item[0]
            if cur_batch and cur_size + sz > batch_bytes:
                batches.append((cur_size, cur_batch))
                cur_batch = []
                cur_size = 0
            cur_batch.append(item)
            cur_size += sz
        if cur_batch:
            batches.append((cur_size, cur_batch))

        total_batches = len(batches)
        for idx, (bsz, items) in enumerate(batches, 1):
            for sz, rel, src in items:
                dst = WORKTREE_DIR / rel
                dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(src, dst)
            run(["git", "-C", str(WORKTREE_DIR), "add", "-A"])
            msg = f"deploy(media {idx}/{total_batches}): add {len(items)} Headway 5e offline files ({bsz/1048576:.1f} MB)"
            run(["git", "-C", str(WORKTREE_DIR), "commit", "-m", msg])
            push_with_retry(WORKTREE_DIR, f"Batch {idx}/{total_batches} ({len(items)} files, {bsz/1048576:.1f} MB)")

        print("ALL SCHEDULED GH-PAGES MEDIA BATCHES DEPLOYED!", flush=True)
    finally:
        run(["git", "-C", str(REPO_ROOT), "worktree", "remove", "--force", str(WORKTREE_DIR)], check=False)


if __name__ == "__main__":
    main()
