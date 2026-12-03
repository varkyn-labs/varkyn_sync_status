import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:varkyn_sync_status/varkyn_sync_status.dart';

final _now = DateTime(2026, 1, 1, 12);

Widget _app(Widget child, {Brightness brightness = Brightness.light}) {
  return MaterialApp(
    theme: ThemeData(colorSchemeSeed: Colors.teal, brightness: brightness),
    home: Scaffold(body: child),
  );
}

SyncStatusBanner _banner(
  SyncState state, {
  int pending = 3,
  VoidCallback? onTap,
  DateTime Function()? clock,
}) => SyncStatusBanner(
  state: state,
  pendingCount: pending,
  lastSyncedAt: _now.subtract(const Duration(seconds: 10)),
  onTap: onTap,
  clock: clock ?? () => _now,
);

const _texts = {
  SyncState.offline: 'Offline · 3 changes waiting',
  SyncState.syncing: 'Syncing…',
  SyncState.synced: 'Synced 10 s ago',
  SyncState.error: 'Sync error',
};

const _labels = {
  SyncState.offline: 'Offline. 3 changes waiting',
  SyncState.syncing: 'Syncing…',
  SyncState.synced: 'Synced',
  SyncState.error: 'Sync error',
};

/// The design spec's color pair (background, text and icon) for each state.
(Color, Color) _expectedColors(ColorScheme s, SyncState state) =>
    switch (state) {
      SyncState.offline => (s.surfaceContainerHighest, s.onSurface),
      SyncState.syncing => (s.primaryContainer, s.onPrimaryContainer),
      SyncState.synced => (s.secondaryContainer, s.onSecondaryContainer),
      SyncState.error => (s.errorContainer, s.onErrorContainer),
    };

/// The banner's synced text [ago] after [lastSyncedAt].
Future<void> _pumpSynced(WidgetTester tester, Duration ago) =>
    tester.pumpWidget(
      _app(
        SyncStatusBanner(
          state: SyncState.synced,
          lastSyncedAt: _now.subtract(ago),
          clock: () => _now,
        ),
      ),
    );

void main() {
  for (final brightness in Brightness.values) {
    for (final state in SyncState.values) {
      testWidgets('${state.name} shows its text in ${brightness.name} theme', (
        tester,
      ) async {
        await tester.pumpWidget(_app(_banner(state), brightness: brightness));
        expect(find.text(_texts[state]!), findsOneWidget);
        final material = tester.widget<Material>(
          find.descendant(
            of: find.byType(SyncStatusBanner),
            matching: find.byType(Material),
          ),
        );
        final scheme = Theme.of(tester.element(find.byType(SyncStatusBanner)))
            .colorScheme;
        final (background, foreground) = _expectedColors(scheme, state);
        expect(material.color, background);
        expect(
          tester.widget<Text>(find.text(_texts[state]!)).style?.color,
          foreground,
        );
      });
    }
  }

  group(
    'design spec (data/design/144-free-sync-status-package-for-pub-dev.md)',
    () {
      testWidgets('offline with 0 pending shows "Offline" alone', (
        tester,
      ) async {
        await tester.pumpWidget(_app(_banner(SyncState.offline, pending: 0)));
        expect(find.text('Offline'), findsOneWidget);
        await tester.pumpWidget(_app(_banner(SyncState.offline, pending: 1)));
        expect(find.text('Offline · 1 change waiting'), findsOneWidget);
      });

      testWidgets('under 10 s shows "just now"', (tester) async {
        await _pumpSynced(tester, const Duration(seconds: 9));
        expect(find.text('Synced just now'), findsOneWidget);
        await _pumpSynced(tester, Duration.zero);
        expect(find.text('Synced just now'), findsOneWidget);
        await _pumpSynced(tester, const Duration(seconds: 10));
        expect(find.text('Synced 10 s ago'), findsOneWidget);
      });

      testWidgets('syncing shows "Syncing…"', (tester) async {
        await tester.pumpWidget(_app(_banner(SyncState.syncing, pending: 5)));
        expect(find.text('Syncing…'), findsOneWidget);
      });

      testWidgets('error adds " · Tap to retry" only when onTap is set', (
        tester,
      ) async {
        await tester.pumpWidget(_app(_banner(SyncState.error)));
        expect(find.text('Sync error'), findsOneWidget);
        expect(find.textContaining('Tap to retry'), findsNothing);
        await tester.pumpWidget(_app(_banner(SyncState.error, onTap: () {})));
        expect(find.text('Sync error · Tap to retry'), findsOneWidget);
      });

      for (final brightness in Brightness.values) {
        testWidgets('syncing is primaryContainer, synced is secondaryContainer '
            '(${brightness.name})', (tester) async {
          for (final (state, pick) in [
            (SyncState.syncing, (ColorScheme s) => s.primaryContainer),
            (SyncState.synced, (ColorScheme s) => s.secondaryContainer),
          ]) {
            await tester.pumpWidget(
              _app(_banner(state), brightness: brightness),
            );
            final scheme = Theme.of(
              tester.element(find.byType(SyncStatusBanner)),
            ).colorScheme;
            final material = tester.widget<Material>(
              find.descendant(
                of: find.byType(SyncStatusBanner),
                matching: find.byType(Material),
              ),
            );
            expect(material.color, pick(scheme), reason: state.name);
          }
        });
      }

      testWidgets('over 24 h shows hours, not days', (tester) async {
        await _pumpSynced(tester, const Duration(hours: 30, minutes: 59));
        expect(find.text('Synced 30 h ago'), findsOneWidget);
        await _pumpSynced(tester, const Duration(hours: 24));
        expect(find.text('Synced 24 h ago'), findsOneWidget);
        await _pumpSynced(tester, const Duration(minutes: 59, seconds: 59));
        expect(find.text('Synced 59 min ago'), findsOneWidget);
      });
    },
  );

  testWidgets('texts can be overridden', (tester) async {
    await tester.pumpWidget(
      _app(const SyncStatusBanner(state: SyncState.error, errorText: 'Fehler')),
    );
    expect(find.text('Fehler'), findsOneWidget);
  });

  group('accessibility', () {
    for (final state in SyncState.values) {
      testWidgets('${state.name} has a screen-reader label', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_app(_banner(state)));
        expect(
          tester.getSemantics(find.byType(SyncStatusBanner)).label,
          _labels[state],
        );
        handle.dispose();
      });
    }

    testWidgets('time refresh does not change the announced label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var now = _now;
      await tester.pumpWidget(
        _app(_banner(SyncState.synced, clock: () => now)),
      );
      final before = tester.getSemantics(find.byType(SyncStatusBanner)).label;
      now = _now.add(const Duration(seconds: 30));
      await tester.pump(const Duration(seconds: 30));
      expect(find.text('Synced 40 s ago'), findsOneWidget);
      expect(tester.getSemantics(find.byType(SyncStatusBanner)).label, before);
      handle.dispose();
    });

    testWidgets('a pending-count change changes the announced label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_banner(SyncState.offline, pending: 3)));
      final before = tester.getSemantics(find.byType(SyncStatusBanner)).label;
      await tester.pumpWidget(_app(_banner(SyncState.offline, pending: 4)));
      final after = tester.getSemantics(find.byType(SyncStatusBanner)).label;
      expect(after, isNot(before));
      handle.dispose();
    });

    testWidgets('icons are excluded from semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(_banner(SyncState.error)));
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      // The banner's one node carries the text label; the icon adds nothing to it.
      expect(
        tester.getSemantics(find.byType(SyncStatusBanner)).label,
        'Sync error',
      );
      var children = 0;
      tester.getSemantics(find.byType(SyncStatusBanner)).visitChildren((_) {
        children++;
        return true;
      });
      expect(children, 0);
      handle.dispose();
    });

    testWidgets('tap target is at least 48 px with onTap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(_banner(SyncState.error, onTap: () => taps++)),
      );
      expect(
        tester.getSize(find.byType(InkWell)).height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(find.byType(InkWell));
      expect(taps, 1);
    });
  });

  test('README links to the Lite repo and the site, with no placeholder', () {
    final readme = File('README.md').readAsStringSync();
    expect(
      readme,
      contains('https://github.com/varkyn-labs/varkyn-offline-starter-lite'),
    );
    expect(readme, contains('https://varkyn-labs.github.io'));
    expect(readme, isNot(contains('[LINK:')));
  });

  test('lib has no hard-coded colors', () {
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is File && f.path.endsWith('.dart')) {
        expect(f.readAsStringSync(), isNot(contains('Color(0x')));
      }
    }
  });
}
