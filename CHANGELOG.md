# Changelog

<!-- Generated from changes/ (one file per change, newest first). Don't edit by hand: add an
entry with `python scripts/changelog.py --what ... --why ...`. -->

## 0.0.1

Current version (pubspec.yaml). Every change, newest first:

### 2026-12-03 16:28 PKT
- **What changed:** README: added a link to the Varkyn site (https://varkyn-labs.github.io) under Related, next to the Lite link
- **Why:** Owner request 2026-12-03 for engine work item varkyn-labs/varkyn#144: its requirements (criterion 5) need the README to link to the Lite repo and the site, and the reviewer's link check only accepts URLs already in the repo, so the Builder's PR adding the site link would have been flagged
- **Files:** `README.md`
- **Triggered by:** owner request 2026-12-03; varkyn-labs/varkyn#144
- **Model used:** claude-code

### 2026-12-03 11:03 PKT
- **What changed:** Added .pubignore: change entries, scripts and workflows stay out of the pub.dev archive; it repeats .gitignore's patterns (pub ignores .gitignore once .pubignore exists), including the secrets block
- **Why:** The first pub publish --dry-run listed changes/ and scripts/ in the archive: repo tooling must not ship to pub.dev users
- **Files:** `.pubignore`
- **Triggered by:** owner request 2026-12-03
- **Model used:** claude-code

### 2026-12-03 11:01 PKT
- **What changed:** Package skeleton for varkyn_sync_status: pubspec (Flutter 3.47.0 floor, MIT, repository link), a version constant with a test, analysis options; CI (tracked secrets; pub get with the lockfile enforced, format, analyze, test, pub publish dry run); changelog tooling (changes/ compiled into CHANGELOG.md under the pubspec version) and the signed-commit compile PR; the reviewer with checks a,b,c,d,f,g,h,l; work-item-merged.yml (merge notices to the engine's stage router); CODEOWNERS, Dependabot, .gitignore with the secrets block
- **Why:** Owner request 2026-12-03: a public repo for the free varkyn_sync_status package, set up like Lite, so the engine work item 'Free sync_status package for pub.dev' can run through the delivery chain (name checked free on pub.dev first)
- **Files:** `pubspec.yaml`, `pubspec.lock`, `lib/varkyn_sync_status.dart`, `test/version_test.dart`, `analysis_options.yaml`, `.gitignore`, `README.md`, `CHANGELOG.md`, `scripts/changelog.py`, `scripts/check_tracked_secrets.py`, `.github/workflows/ci.yml`, `.github/workflows/changelog-check.yml`, `.github/workflows/changelog-compile.yml`, `.github/workflows/agent-reviewer.yml`, `.github/workflows/work-item-merged.yml`, `.github/CODEOWNERS`, `.github/dependabot.yml`
- **Triggered by:** owner request 2026-12-03
- **Model used:** claude-code
