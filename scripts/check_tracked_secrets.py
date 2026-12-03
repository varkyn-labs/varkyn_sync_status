#!/usr/bin/env python3
"""CI check: fail if git tracks a file that holds keys or signing secrets.

Fails on any tracked:
  dart_defines*.json   (app settings with real keys; dart_defines.example.json is the template)
  .env, .env.*         (.env.example is the template, checked by check_env_example.py)
  key.properties, *.jks, *.keystore   (Android signing)
Only file names are printed, never contents.

Copied from the Varkyn engine (varkyn-labs/varkyn, scripts/check_tracked_secrets.py), where a
dart_defines.release.json once reached main. This repo's history was extracted without it.

Run:  python3 scripts/check_tracked_secrets.py      (CI: ci.yml)
"""
import fnmatch
import subprocess
import sys
from pathlib import PurePosixPath

TEMPLATES = {"dart_defines.example.json", ".env.example"}


def is_secret(path):
    name = PurePosixPath(path).name
    if name in TEMPLATES:
        return False
    return (fnmatch.fnmatch(name, "dart_defines*.json")
            or name == ".env" or name.startswith(".env.")
            or name == "key.properties"
            or name.endswith((".jks", ".keystore")))


def tracked_secrets(paths):
    return sorted(p for p in paths if is_secret(p))


def main():
    paths = subprocess.run(["git", "ls-files"], capture_output=True, text=True, check=True).stdout.splitlines()
    bad = tracked_secrets(paths)
    if bad:
        print("::error::These files hold keys or signing secrets and must not be tracked:")
        for p in bad:
            print(f"  - {p}")
        print("Untrack each with `git rm --cached <path>` (the local file stays) and make sure .gitignore covers it.")
        return 1
    print("No tracked secret files (dart_defines*.json, .env, key.properties, *.jks). OK.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
