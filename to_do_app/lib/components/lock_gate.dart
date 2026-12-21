import 'package:flutter/material.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/services/app_lock.dart';
import 'package:to_do_app/themes/app_colors.dart';

/// Covers the whole app with a lock screen while [enabled] says App lock is
/// on and the user hasn't unlocked yet. Locks at launch, and again when the
/// app comes back after more than [AppLock.relockAfter] in the background.
/// Placed in `MaterialApp.builder`, so it covers every route.
class LockGate extends StatefulWidget {
  /// Read each time (not cached), so turning App lock off unlocks at once.
  final bool Function() enabled;
  final Widget child;

  /// Injectable for tests.
  final DateTime Function() clock;

  const LockGate({
    super.key,
    required this.enabled,
    required this.child,
    this.clock = DateTime.now,
  });

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> with WidgetsBindingObserver {
  late bool _locked = widget.enabled();
  bool _prompting = false;
  DateTime? _hiddenAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_locked) WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The unlock prompt itself sends the app to the background briefly.
    if (_prompting) return;
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _hiddenAt ??= widget.clock();
    } else if (state == AppLifecycleState.resumed) {
      final away = _hiddenAt == null ? null : widget.clock().difference(_hiddenAt!);
      _hiddenAt = null;
      if (!widget.enabled()) return;
      if (away != null && away >= AppLock.relockAfter) {
        setState(() => _locked = true);
      }
      if (_locked) _unlock();
    }
  }

  Future<void> _unlock() async {
    if (_prompting || !mounted) return;
    if (!widget.enabled()) {
      setState(() => _locked = false);
      return;
    }
    _prompting = true;
    try {
      final ok = await AppLock.authenticate();
      if (mounted && ok) setState(() => _locked = false);
    } finally {
      _prompting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locked = _locked && widget.enabled();
    return Stack(
      children: [
        // Kept mounted, so state survives locking; hidden from screen readers
        // and taps while locked.
        ExcludeSemantics(
          excluding: locked,
          child: AbsorbPointer(absorbing: locked, child: widget.child),
        ),
        if (locked) Positioned.fill(child: _LockScreen(onUnlock: _unlock)),
      ],
    );
  }
}

class _LockScreen extends StatelessWidget {
  final VoidCallback onUnlock;
  const _LockScreen({required this.onUnlock});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final l = context.l10n;
    return Material(
      key: const ValueKey('lock_screen'),
      color: cs.surface,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline, size: 64, color: colors.accent),
                const SizedBox(height: 16),
                Text(
                  l.settingsLockedTitle,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l.settingsLockedBody,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.muted),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const ValueKey('unlock_button'),
                  onPressed: onUnlock,
                  icon: const Icon(Icons.fingerprint),
                  label: Text(l.settingsUnlock),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
