#!/usr/bin/env python3
"""Write website/_version.yml with the course version for the page footer.

Run by Quarto before every render (project pre-render). From `git describe`:
  a clean checkout of a release tag      Version 0.3.0
  commits after the last release tag     Version 0.3.0 + 2 commits · 41df18a
  uncommitted changes                    ... · 41df18a, with uncommitted changes
  no release tag reachable               Commit 41df18a
The file is not in git, so writing it does not itself make the tree dirty.
"""
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def git(*args):
    result = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True)
    return result.stdout.strip() if result.returncode == 0 else ""


def version_text():
    commit = git("rev-parse", "--short", "HEAD")
    if not commit:
        return "Version unknown"
    dirty = bool(git("status", "--porcelain", "--untracked-files=no"))
    described = git("describe", "--tags", "--match", "course-v*", "--long")
    m = re.fullmatch(r"course-v(.+)-(\d+)-g[0-9a-f]+", described)
    if not m:
        text = f"Commit {commit}"
    elif m.group(2) == "0" and not dirty:
        return f"Version {m.group(1)}"
    elif m.group(2) == "0":
        text = f"Version {m.group(1)} · {commit}"
    else:
        n = int(m.group(2))
        text = f"Version {m.group(1)} + {n} commit{'s' if n > 1 else ''} · {commit}"
    return text + (", with uncommitted changes" if dirty else "")


if __name__ == "__main__":
    text = version_text()
    (ROOT / "website" / "_version.yml").write_text(f'course-version: "{text}"\n')
    print(text)
