#!/usr/bin/env python3
"""Check that sys/ is the MiSTer framework exactly as pinned.

sys/ is vendored byte for byte from MiSTer-devel/Template_MiSTer at the
commit written in sys/UPSTREAM_REVISION. It
must never be edited. This script compares every file in sys/ with the
blob of that commit, by git object hash (so line endings count), both
ways: a changed, missing or extra file fails.

The template is cloned into build/template (git-ignored) when it is not
there, and the pinned commit is fetched if the clone lacks it. That needs
the network, so run_tests.py does not run this; CI does.

Exit codes: 0 identical, 1 different, 2 could not check (no git, no
network, bad UPSTREAM_REVISION).

Usage:
    python scripts/check_sys.py
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SYS = ROOT / "sys"
RECORD = SYS / "UPSTREAM_REVISION"
CLONE = ROOT / "build" / "template"


def git(*args: str, cwd: Path = ROOT, check: bool = True) -> str:
    r = subprocess.run(["git", *args], cwd=cwd, capture_output=True, text=True)
    if check and r.returncode != 0:
        raise RuntimeError(f"git {' '.join(args)}: {r.stderr.strip()}")
    return r.stdout


def read_record() -> tuple[str, str]:
    repo = commit = ""
    for line in RECORD.read_text(encoding="utf-8").splitlines():
        parts = line.split()
        if len(parts) == 2 and parts[0] == "repository":
            repo = parts[1]
        elif len(parts) == 2 and parts[0] == "commit":
            commit = parts[1]
    if not repo or len(commit) != 40:
        raise RuntimeError(f"{RECORD}: needs 'repository <url>' and 'commit <40 hex>'")
    return repo, commit


def upstream_blobs(repo: str, commit: str) -> dict[str, str]:
    if not (CLONE / ".git").is_dir():
        CLONE.parent.mkdir(parents=True, exist_ok=True)
        git("clone", "--quiet", "--no-checkout", repo, str(CLONE))
    if git("cat-file", "-t", commit, cwd=CLONE, check=False).strip() != "commit":
        git("fetch", "--quiet", "origin", commit, cwd=CLONE)
    blobs = {}
    for line in git("ls-tree", "-r", commit, "sys", cwd=CLONE).splitlines():
        meta, path = line.split("\t", 1)
        mode, kind, sha = meta.split()
        if kind == "blob":
            blobs[path] = sha
    return blobs


def local_blobs() -> dict[str, str]:
    files = sorted(p for p in SYS.rglob("*") if p.is_file() and p != RECORD)
    rel = [p.relative_to(ROOT).as_posix() for p in files]
    if not rel:
        return {}
    r =subprocess.run(["git", "hash-object", "--no-filters", "--stdin-paths"],
                       cwd=ROOT, input="\n".join(rel) + "\n",
                       capture_output=True, text=True)
    if r.returncode != 0:
        raise RuntimeError(f"git hash-object: {r.stderr.strip()}")
    return dict(zip(rel, r.stdout.split()))


def main() -> int:
    try:
        repo, commit = read_record()
        theirs = upstream_blobs(repo, commit)
        ours = local_blobs()
    except (RuntimeError, OSError) as e:
        print(f"CHECK NOT RUN: {e}")
        return 2
    bad = 0
    for path in sorted(set(theirs) | set(ours)):
        if path not in ours:
            print(f"missing  {path}")
            bad += 1
        elif path not in theirs:
            print(f"extra    {path}")
            bad += 1
        elif ours[path] != theirs[path]:
            print(f"changed  {path}")
            bad += 1
    if bad:
        print(f"FAIL sys/: {bad} file(s) differ from {repo} at {commit}")
        return 1
    print(f"PASS sys/: {len(ours)} files identical to {repo} at {commit[:12]}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
