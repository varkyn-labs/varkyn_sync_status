#!/usr/bin/env python3
"""Change entries: every change says WHAT changed and WHY, as one small file in changes/,
compiled newest first into CHANGELOG.md (under the current pubspec.yaml version). Same convention as the Varkyn engine
(varkyn-labs/varkyn): one file per change, so pull requests never conflict.

  python scripts/changelog.py --what "..." --why "issue #3: ..." --files a,b --trigger "issue #3" --model claude-code
  python scripts/changelog.py --compile             # rebuild CHANGELOG.md (the bot does it after merge)
  python scripts/changelog.py --check origin/main   # CI: a PR that changes files must add an entry

A good "why" names the reason: an issue, an owner decision, a bug, a customer request.
Never edit or delete an entry file, and never edit CHANGELOG.md by hand.
Standard library only.
"""
import argparse
import datetime as dt
import os
import re
import secrets
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CHANGES = "changes"
CHANGELOG = "CHANGELOG.md"
PKT = dt.timezone(dt.timedelta(hours=5))
HEADER = ("# Changelog\n\n"
          "<!-- Generated from changes/ (one file per change, newest first). Don't edit by hand: add an\n"
          "entry with `python scripts/changelog.py --what ... --why ...`. -->\n")
ENTRY = re.compile(rf"^{CHANGES}/[^/]+\.md$")
DEPENDABOT = "dependabot[bot]"
DEPENDENCY_FILES = re.compile(r"^(pubspec\.(yaml|lock)|\.github/workflows/[^/]+\.ya?ml)$")


def add_entry(what, why, files=(), trigger="", model="", root=None, now=None):
    what, why = " ".join(str(what).split()), " ".join(str(why).split())
    if not what:
        raise ValueError("'what' is required.")
    if len(why) < 10:
        raise ValueError("A real reason is required in 'why' (at least 10 characters).")
    now = now or dt.datetime.now(PKT)
    lines = [f"### {now:%Y-%m-%d %H:%M} PKT", f"- **What changed:** {what}", f"- **Why:** {why}"]
    if files:
        lines.append(f"- **Files:** {', '.join(f'`{f}`' for f in files)}")
    if trigger:
        lines.append(f"- **Triggered by:** {' '.join(str(trigger).split())}")
    if model:
        lines.append(f"- **Model used:** {model}")
    folder = (root or ROOT) / CHANGES
    folder.mkdir(parents=True, exist_ok=True)
    path = folder / f"{now:%Y%m%d-%H%M%S}-{secrets.token_hex(3)}.md"
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return path


VERSION_LINE = re.compile(r"^version:\s*([^\s#]+)", re.M)


def package_version(root=None):
    """The version in pubspec.yaml ("" if none)."""
    pubspec = (root or ROOT) / "pubspec.yaml"
    m = VERSION_LINE.search(pubspec.read_text(encoding="utf-8")) if pubspec.is_file() else None
    return m.group(1) if m else ""


def compiled(root=None):
    """HEADER, the package version (pub.dev reads CHANGELOG.md and expects the current version in
    it), then every entry, newest first."""
    folder = (root or ROOT) / CHANGES
    entries = sorted(folder.glob("*.md"), key=lambda f: f.name, reverse=True) if folder.is_dir() else []
    version = package_version(root)
    head = HEADER + (f"\n## {version}\n\nCurrent version (pubspec.yaml). Every change, newest first:\n" if version else "")
    return head + "".join("\n" + f.read_text(encoding="utf-8").strip() + "\n" for f in entries)


def compile_changelog(root=None):
    target = (root or ROOT) / CHANGELOG
    text = compiled(root)
    if target.exists() and target.read_text(encoding="utf-8") == text:
        return False
    target.write_text(text, encoding="utf-8")
    return True


def evaluate(diff_lines, author="", show=None):
    """(ok, message) for a PR's `git diff --name-status` lines."""
    show = show or (lambda f: subprocess.run(["git", "show", f"HEAD:{f}"], capture_output=True,
                                             text=True, encoding="utf-8").stdout)
    added, edited, other = [], [], []
    for line in diff_lines:
        parts = line.split("\t")
        status, path = parts[0], parts[-1]
        if ENTRY.match(path):
            (added if status.startswith("A") else edited).append(path)
        elif path != CHANGELOG and not path.endswith(".gitkeep"):
            other.append(path)
    if edited:
        return False, "FAIL: change entries must never be edited or deleted:\n" + "\n".join(f"  - {f}" for f in edited)
    if not other:
        return True, "No tracked work files changed. OK."
    if not added:
        if author == DEPENDABOT and all(DEPENDENCY_FILES.match(p) for p in other):
            return True, f"Dependabot dependency update ({len(other)} file(s)); no change entry needed. OK."
        return False, ("FAIL: files changed but no change entry was added. Run scripts/changelog.py. Changed:\n"
                       + "\n".join(f"  - {f}" for f in other[:30]))
    bad = [f for f in added if not (m := re.search(r"^- \*\*Why:\*\*\s*(.*)$", show(f), re.M))
           or len(m.group(1).strip()) < 10]
    if bad:
        return False, "FAIL: these entries have no real 'Why':\n" + "\n".join(f"  - {f}" for f in bad)
    return True, f"OK: {len(added)} change entr{'y' if len(added) == 1 else 'ies'} with reasons."


def main(argv):
    p = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    p.add_argument("--what")
    p.add_argument("--why")
    p.add_argument("--files", default="", help="comma-separated paths")
    p.add_argument("--trigger", default="")
    p.add_argument("--model", default="")
    p.add_argument("--compile", action="store_true")
    p.add_argument("--check", metavar="BASE")
    a = p.parse_args(argv)
    if a.check:
        diff = subprocess.run(["git", "diff", "--name-status", f"{a.check}...HEAD"],
                              capture_output=True, text=True, check=True).stdout.splitlines()
        ok, msg = evaluate(diff, os.environ.get("PR_AUTHOR", ""))
        print(msg)
        return 0 if ok else 1
    if a.compile:
        print(f"{CHANGELOG} " + ("updated" if compile_changelog() else "already up to date"))
        return 0
    if not (a.what and a.why):
        p.error("--what and --why are required (or use --compile / --check)")
    files = [f.strip() for f in a.files.split(",") if f.strip()]
    path = add_entry(a.what, a.why, files, a.trigger, a.model)
    print(f"Logged to {path.relative_to(ROOT).as_posix()}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
