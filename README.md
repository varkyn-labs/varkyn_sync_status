# varkyn_sync_status

Sync status for offline-first Flutter apps: show users whether their local changes have reached
the server yet. Free and open source (MIT), by Varkyn.

**Status: not published yet.** This repository holds the package skeleton. The package itself is
being built through Varkyn's delivery chain: requirements, design, build, test and review, each
in its own pull request. It will be on [pub.dev](https://pub.dev) once it is released.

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
