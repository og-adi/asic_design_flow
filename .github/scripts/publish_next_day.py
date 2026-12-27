#!/usr/bin/env python3
"""Publish the next pre-staged dayN/ folder from .github/curriculum/ to master.

Called daily by .github/workflows/daily-asic.yml. Keeps the root README.md
index table, roadmap checklist, and previous day's Next -> nav link in sync.
"""

from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
CURRICULUM_DIR = REPO_ROOT / ".github" / "curriculum"
ROOT_README = REPO_ROOT / "README.md"


def run(cmd: list[str], *, check: bool = True) -> subprocess.CompletedProcess[str]:
    return subprocess.run(cmd, cwd=REPO_ROOT, text=True, capture_output=True, check=check)


def committed_today_ist() -> bool:
    today = run(["env", "TZ=Asia/Kolkata", "date", "+%F"]).stdout.strip()
    env = os.environ.copy()
    env["TZ"] = "Asia/Kolkata"
    res = subprocess.run(
        ["git", "log", "-n", "10", "--format=%ad %s", "--date=format-local:%F"],
        cwd=REPO_ROOT,
        env=env,
        text=True,
        capture_output=True,
        check=True,
    )
    for line in res.stdout.splitlines():
        if line.startswith(f"{today} Day "):
            print(f"Skipping: already published a Day commit today ({today} IST): {line}")
            return True
    return False


def highest_published_day() -> int:
    days = []
    for p in REPO_ROOT.iterdir():
        if p.is_dir():
            m = re.fullmatch(r"day(\d+)", p.name)
            if m:
                days.append(int(m.group(1)))
    return max(days) if days else 0


def update_prev_day_nav(prev_day: int, next_day: int) -> Path | None:
    prev_readme = REPO_ROOT / f"day{prev_day}" / "README.md"
    if not prev_readme.exists():
        return None
    text = prev_readme.read_text(encoding="utf-8")
    lines = text.splitlines(keepends=True)
    if not lines:
        return None
    link = f"[Next: Day {next_day} →](../day{next_day}/README.md)"
    if link in lines[0] or f"../day{next_day}/README.md" in lines[0]:
        return None
    if lines[0].strip().startswith("[") and "Main README" in lines[0]:
        lines[0] = lines[0].rstrip("\r\n") + f" · {link}\n"
        prev_readme.write_text("".join(lines), encoding="utf-8")
        return prev_readme
    return None


def update_root_readme(day: int, meta: dict) -> None:
    text = ROOT_README.read_text(encoding="utf-8")
    key_files = ", ".join(f"`{f}`" for f in meta["key_files"])
    new_row = f"| [Day {day}](day{day}/README.md) | {meta['stage']} | {meta['summary']} | {key_files} | Done |"

    if f"(day{day}/README.md)" not in text:
        lines = text.splitlines()
        insert_idx = None
        for idx, line in enumerate(lines):
            if line.startswith("| [Day ") and line.endswith("| Done |"):
                insert_idx = idx + 1
        if insert_idx is not None:
            lines.insert(insert_idx, new_row)
            text = "\n".join(lines) + "\n"
        else:
            raise RuntimeError("Could not locate Day-by-Day Study Index table in README.md")

    # Mark matching roadmap checkbox [x] if present
    pattern = re.compile(rf"^- \[ \] (\*\*Day {day} —)", re.MULTILINE)
    text = pattern.sub(r"- [x] \1", text, count=1)

    ROOT_README.write_text(text, encoding="utf-8")


def main() -> int:
    if committed_today_ist():
        return 0

    if not CURRICULUM_DIR.exists():
        print("No .github/curriculum directory found; nothing to publish.")
        return 0

    current_max = highest_published_day()
    next_day = current_max + 1
    src = CURRICULUM_DIR / f"day{next_day}"
    dst = REPO_ROOT / f"day{next_day}"

    if not src.exists():
        print(f"Queue empty for day{next_day} (nothing found at {src}). Add more lessons to .github/curriculum/.")
        return 0
    if dst.exists():
        print(f"Destination {dst} already exists; refusing to overwrite.")
        return 1

    meta_path = src / "meta.json"
    if not meta_path.exists():
        print(f"Missing {meta_path}; cannot determine commit metadata.")
        return 1
    meta = json.loads(meta_path.read_text(encoding="utf-8"))

    # Copy all lesson files except meta.json into day<N>/
    dst.mkdir(parents=True)
    for item in sorted(src.iterdir()):
        if item.name == "meta.json":
            continue
        target = dst / item.name
        if item.is_dir():
            shutil.copytree(item, target)
        else:
            shutil.copy2(item, target)

    # Remove the published queue directory from .github/curriculum/
    shutil.rmtree(src)

    updated_prev = update_prev_day_nav(current_max, next_day)
    update_root_readme(next_day, meta)

    paths_to_stage = [f"day{next_day}", f".github/curriculum/day{next_day}", "README.md"]
    if updated_prev is not None:
        paths_to_stage.append(str(updated_prev.relative_to(REPO_ROOT)))

    run(["git", "add", "-A", "--", *paths_to_stage])
    commit_msg = f"Day {next_day}: {meta['commit_title']}"
    run(["git", "commit", "-m", commit_msg])
    run(["git", "push", "origin", "master"])
    sha = run(["git", "rev-parse", "--short", "HEAD"]).stdout.strip()
    print(f"Published {commit_msg} ({sha})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
