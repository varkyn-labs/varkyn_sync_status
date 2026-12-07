# Changelog

<!-- Generated from changes/ (one file per change, newest first). Don't edit by hand: add an
entry with `python scripts/changelog.py --what ... --why ...`. -->

## 0.0.1

Current version (pubspec.yaml). Every change, newest first:

### 2026-12-07 09:12 PKT
- **What changed:** Reviewer agent (.github/workflows/agent-reviewer.yml) now runs on every pull request to main from this repo, not only agent/ branches, and on reopen; agent/ PRs to other bases are still reviewed; fork PRs still skip (no secrets to check out the engine)
- **Why:** Owner request 2026-12-07 after engine PR varkyn-labs/varkyn#176 found the engine's reviewer skipped every non-agent PR; this repo had the same 'agent/ only' trigger, so PRs #1, #2, #3, #5, #6, #7 were never reviewed
- **Files:** `.github/workflows/agent-reviewer.yml`
- **Triggered by:** owner request 2026-12-07; varkyn-labs/varkyn#176
- **Model used:** claude-code

### 2026-12-04 15:33 PKT
- **What changed:** Added publish.yml: pushing a v<version> tag publishes the package to pub.dev with GitHub OIDC (no secrets), after a tag/pubspec version check, pub get with the lockfile, analyze and tests, on Flutter 3.47.7 like CI; gated by the pub.dev environment. Added scripts/test_publish_workflow.py (run by a new CI job) that checks the trigger, OIDC-only auth, the Flutter pin and the step order. README now links the pub.dev page and explains releases.
- **Why:** Work item varkyn-labs/varkyn#144 was published by hand as 0.0.1 on 2026-12-04; the owner asked for automated pub.dev publishing so later versions need no stored credential and always run the tests first
- **Files:** `.github/workflows/publish.yml`, `scripts/test_publish_workflow.py`, `.github/workflows/ci.yml`, `README.md`
- **Triggered by:** owner request after the 0.0.1 release (varkyn-labs/varkyn#144)
- **Model used:** claude-code

### 2026-12-03 17:32 PKT
- **What changed:** Fixed CI and matched the banner to the design spec (engine data/design/144-free-sync-status-package-for-pub-dev.md): committed example/pubspec.lock, so 'flutter pub get --enforce-lockfile' works in example/; 'Offline' alone when pendingCount is 0; 'Synced just now' under 10 s; 'Syncing…'; 'Sync error', plus ' · Tap to retry' only when onTap is set (screen-reader labels match); syncing uses primaryContainer and synced secondaryContainer; over 24 h shows '{n} h ago' instead of days; the example app shows the default texts; a test for each point, and the color test now checks the exact pair per state
- **Why:** Owner request 2026-12-03 on build PR #4 for engine work item varkyn-labs/varkyn#144: analyze-and-test failed ('Cannot do --enforce-lockfile without an existing pubspec.lock' in ./example), and the texts and colors differed from the design spec while QA checks only numbered criteria
- **Files:** `example/pubspec.lock`, `example/lib/main.dart`, `lib/src/sync_status_banner.dart`, `test/sync_status_banner_test.dart`
- **Triggered by:** varkyn-labs/varkyn#144; owner request 2026-12-03
- **Model used:** claude-code

### 2026-12-03 17:23 PKT
- **What changed:** Added the SyncStatusBanner widget and SyncState enum (offline, syncing, synced, error) with theme colors, overridable texts, screen-reader labels (state and pending count only, no 30 s time refresh), 48 px tap target with onTap; an example app in example/; 20 tests (per state in light and dark, accessibility, README links, no hard-coded colors); README usage section
- **Why:** Work item varkyn-labs/varkyn#144: free sync status package for pub.dev, acceptance criteria 1-5, 8 and 9
- **Files:** `lib/varkyn_sync_status.dart`, `lib/src/sync_status_banner.dart`, `example/pubspec.yaml`, `example/analysis_options.yaml`, `example/lib/main.dart`, `test/sync_status_banner_test.dart`, `README.md`
- **Triggered by:** varkyn-labs/varkyn#144
- **Model used:** claude-code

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
