# varkyn_sync_status

Sync status for offline-first Flutter apps: show users whether their local changes have reached
the server yet. Free and open source (MIT), by Varkyn.

## Use it
```dart
SyncStatusBanner(
  state: SyncState.offline, // offline, syncing, synced or error
  pendingCount: 3,          // "Offline · 3 changes waiting"
  lastSyncedAt: lastSync,   // "Synced 10 s ago" (refreshes every 30 s)
  onTap: retry,             // optional; the tap target is at least 48 px
)
```
You pass the state in; the package has no sync engine and no dependencies besides Flutter.
Colors come from your `Theme` (light and dark). Texts are English by default; pass `offlineText`,
`syncingText`, `syncedText` or `errorText` to change them. Screen readers announce only a change
of state or pending count, not the time refresh. See `example/` for all four states.

On pub.dev: [varkyn_sync_status](https://pub.dev/packages/varkyn_sync_status).

## Requirements
Flutter 3.47.0 or newer (Dart 3.13.0).

## Check it
```
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter pub publish --dry-run
```
CI runs the same on every pull request (the dry run publishes nothing), and fails if a secret file
(`.env`, `dart_defines*.json`, `key.properties`, `*.jks`, `*.keystore`) is tracked.

## Releases
Pushing a tag `v<version>` that matches `version:` in `pubspec.yaml` publishes that version to
pub.dev (`.github/workflows/publish.yml`): it runs the tests first and signs in with GitHub's
OIDC token, so no pub.dev credential is stored. Only the maintainer pushes release tags.

## Related
- [Varkyn Offline-First Starter Lite](https://github.com/varkyn-labs/varkyn-offline-starter-lite):
  a free, offline-only Flutter starter (Drift and Riverpod).
- [Varkyn](https://varkyn-labs.github.io): the site of the team that makes this package.

## Contributing
Pull requests are welcome. Every change adds an entry with a reason:
`python scripts/changelog.py --what "..." --why "..."` (one file in `changes/`, compiled into
`CHANGELOG.md` after merge, under the current version).

## License
MIT, see `LICENSE`.
