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
  SyncState.syncing: 'Syncing · 3 changes left',
  SyncState.synced: 'Synced 10 s ago',
  SyncState.error: 'Sync failed',
};

const _labels = {
  SyncState.offline: 'Offline. 3 changes waiting',
  SyncState.syncing: 'Syncing. 3 changes left',
  SyncState.synced: 'Synced',
  SyncState.error: 'Sync failed',
};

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
        expect({
          scheme.surfaceContainerHighest,
          scheme.secondaryContainer,
          scheme.primaryContainer,
          scheme.errorContainer,
        }, contains(material.color));
      });
    }
  }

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
      expect(
        find.bySemanticsLabel(RegExp('error', caseSensitive: false)),
        findsNothing,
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
