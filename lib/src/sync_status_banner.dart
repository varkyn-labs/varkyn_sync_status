import 'dart:async';

import 'package:flutter/material.dart';

/// The four sync states a [SyncStatusBanner] can show.
enum SyncState {
  /// No connection; changes are kept locally.
  offline,

  /// Changes are being uploaded.
  syncing,

  /// Everything is uploaded.
  synced,

  /// The last sync failed.
  error,
}

/// A banner that tells the user whether their local changes have reached the server.
///
/// You pass in the [state], the [pendingCount] and the [lastSyncedAt] time; the widget does not
/// track them. Colors come from the app's [Theme] (light and dark). Every text can be replaced
/// (for translations); the defaults are English.
///
/// Screen readers announce only a change of [state] or [pendingCount]. The "Synced 10 s ago" text
/// refreshes every 30 seconds but is not announced.
class SyncStatusBanner extends StatefulWidget {
  /// Creates a banner for [state].
  const SyncStatusBanner({
    super.key,
    required this.state,
    this.pendingCount = 0,
    this.lastSyncedAt,
    this.onTap,
    this.offlineText,
    this.syncingText,
    this.syncedText,
    this.errorText,
    this.clock = DateTime.now,
  });

  /// The state to show.
  final SyncState state;

  /// How many changes wait to be uploaded. Shown while offline or syncing.
  final int pendingCount;

  /// When the last sync finished. Shown while synced.
  final DateTime? lastSyncedAt;

  /// Called when the user taps the banner (for example to retry). Without it the banner is not
  /// tappable. With it the tap target is at least 48 px high.
  final VoidCallback? onTap;

  /// Replaces "Offline · N changes waiting".
  final String Function(int pendingCount)? offlineText;

  /// Replaces "Syncing · N changes left".
  final String Function(int pendingCount)? syncingText;

  /// Replaces "Synced 10 s ago". Gets the time since [lastSyncedAt] (null if unknown).
  final String Function(Duration? ago)? syncedText;

  /// Replaces "Sync failed".
  final String? errorText;

  /// The current time. Tests can pass a fake one.
  final DateTime Function() clock;

  @override
  State<SyncStatusBanner> createState() => _SyncStatusBannerState();
}

class _SyncStatusBannerState extends State<SyncStatusBanner> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Re-render the "ago" text. This does not change the semantics label.
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && widget.state == SyncState.synced) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static String _plural(int n) => n == 1 ? '1 change' : '$n changes';

  static String _ago(Duration d) {
    if (d.inSeconds < 60) return '${d.inSeconds < 0 ? 0 : d.inSeconds} s';
    if (d.inMinutes < 60) return '${d.inMinutes} min';
    if (d.inHours < 24) return '${d.inHours} h';
    return '${d.inDays} d';
  }

  /// The text for screen readers: state and pending count only, never the time.
  String get _semanticsLabel {
    final n = widget.pendingCount;
    switch (widget.state) {
      case SyncState.offline:
        return widget.offlineText?.call(n) ?? 'Offline. ${_plural(n)} waiting';
      case SyncState.syncing:
        return widget.syncingText?.call(n) ?? 'Syncing. ${_plural(n)} left';
      case SyncState.synced:
        return 'Synced';
      case SyncState.error:
        return widget.errorText ?? 'Sync failed';
    }
  }

  String get _visibleText {
    final n = widget.pendingCount;
    switch (widget.state) {
      case SyncState.offline:
        return widget.offlineText?.call(n) ?? 'Offline · ${_plural(n)} waiting';
      case SyncState.syncing:
        return widget.syncingText?.call(n) ?? 'Syncing · ${_plural(n)} left';
      case SyncState.synced:
        final at = widget.lastSyncedAt;
        final ago = at == null ? null : widget.clock().difference(at);
        return widget.syncedText?.call(ago) ??
            (ago == null ? 'Synced' : 'Synced ${_ago(ago)} ago');
      case SyncState.error:
        return widget.errorText ?? 'Sync failed';
    }
  }

  IconData get _icon => switch (widget.state) {
    SyncState.offline => Icons.cloud_off,
    SyncState.syncing => Icons.sync,
    SyncState.synced => Icons.cloud_done,
    SyncState.error => Icons.error_outline,
  };

  (Color, Color) _colors(ColorScheme s) => switch (widget.state) {
    SyncState.offline => (s.surfaceContainerHighest, s.onSurface),
    SyncState.syncing => (s.secondaryContainer, s.onSecondaryContainer),
    SyncState.synced => (s.primaryContainer, s.onPrimaryContainer),
    SyncState.error => (s.errorContainer, s.onErrorContainer),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (background, foreground) = _colors(theme.colorScheme);
    final onTap = widget.onTap;

    Widget content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          ExcludeSemantics(child: Icon(_icon, size: 20, color: foreground)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _visibleText,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap != null) {
      content = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Align(alignment: Alignment.centerLeft, child: content),
      );
    }

    return Semantics(
      container: true,
      liveRegion: true,
      label: _semanticsLabel,
      button: onTap != null,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: theme.dividerColor),
          ),
          child: onTap == null
              ? content
              : InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: onTap,
                  child: content,
                ),
        ),
      ),
    );
  }
}
