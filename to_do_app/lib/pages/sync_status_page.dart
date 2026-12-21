import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:to_do_app/components/brand_logo.dart';
import 'package:to_do_app/components/sync_problem_dialog.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/providers/calendar_sync_provider.dart';
import 'package:to_do_app/services/background_sync.dart';
import 'package:to_do_app/services/local_calendar_service.dart';
import 'package:to_do_app/services/sync_problem.dart';
import 'package:to_do_app/services/sync_setup.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/sync/sync_models.dart';
import 'package:to_do_app/themes/app_colors.dart';

/// One calendar the engine syncs, as this screen lists it.
class _Target {
  final String key; // provider key or one-way link key
  final String provider;
  final String title;
  final String subtitle;
  const _Target(this.key, this.provider, this.title, this.subtitle);
}

/// Sync status: per calendar the last successful sync and the last error
/// (with a button that fixes it), the conflicts recent syncs settled, a
/// Sync now button and the background sync switch.
class SyncStatusPage extends StatefulWidget {
  final ToDoDataBase db;
  const SyncStatusPage({super.key, required this.db});

  @override
  State<SyncStatusPage> createState() => _SyncStatusPageState();
}

class _SyncStatusPageState extends State<SyncStatusPage> {
  ToDoDataBase get db => widget.db;
  bool _syncing = false;

  static String _providerLabel(AppLocalizations l, String p) => switch (p) {
    'google' => l.syncProviderGoogleCalendar,
    'outlook' => l.syncProviderOutlookCalendar,
    _ => l.syncProviderDeviceCalendar,
  };

  static BrandIcon _brand(String p) => switch (p) {
    'google' => BrandIcon.googleCalendar,
    'outlook' => BrandIcon.outlook,
    _ => BrandIcon.deviceCalendar,
  };

  List<_Target> _targets(AppLocalizations l) {
    final out = <_Target>[];
    for (final p in const ['local', 'google', 'outlook']) {
      final cal = db.syncToCalendars[p];
      if (cal == null || cal == 'none' || cal.toString().isEmpty) continue;
      out.add(_Target(p, p, _providerLabel(l, p), l.syncStatusTwoWaySubtitle));
    }
    for (final c in db.oneWayCalendars) {
      out.add(_Target(
        c.linkKey,
        c.remote,
        c.name,
        '${_providerLabel(l, c.remote)} · '
            '${c.direction == OneWayDirection.up ? l.syncOneWayUpTitle : l.syncOneWayDownTitle}',
      ));
    }
    return out;
  }

  Future<void> _syncNow({Set<String>? only}) async {
    if (_syncing) return;
    setState(() => _syncing = true);
    final report = await SyncEngine.syncNow(only: only);
    if (!mounted) return;
    setState(() => _syncing = false);
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(report.ok
          ? l.syncStatusSyncedSummary(
              report.hubCreated + report.hubUpdated + report.hubDeleted,
              report.created + report.updated + report.deleted,
            )
          : l.syncStatusSyncedWithProblems(report.errors.length)),
    ));
  }

  /// The Fix button: sign in again / grant permission / retry, then sync
  /// that calendar again.
  Future<void> _fix(_Target t, SyncStatus s) async {
    final service = SyncSetup.serviceOf(t.key);
    final kind = SyncProblemKind.values.where((k) => k.name == s.errorKind).firstOrNull ??
        SyncProblemKind.other;
    Future<void> retry() => _syncNow(only: {t.key});
    if (service == null) {
      // The device calendar: the only fix besides retrying is permission.
      if (kind == SyncProblemKind.missingPermission &&
          !await LocalCalendarService.requestCalendarPermission()) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.l10n.syncStatusAllowCalendarAccess),
        ));
        return;
      }
      await retry();
      return;
    }
    await showSyncProblem(
      context,
      SyncProblem(kind, service, detail: kind == SyncProblemKind.other ? (s.errorDetail ?? '') : ''),
      onRetry: retry,
    );
  }

  static String _ago(AppLocalizations l, DateTime? at) {
    if (at == null) return l.syncAgoNever;
    final d = DateTime.now().toUtc().difference(at.toUtc());
    if (d.inMinutes < 1) return l.syncAgoJustNow;
    if (d.inHours < 1) return l.syncAgoMinutes(d.inMinutes);
    if (d.inDays < 1) return l.syncAgoHours(d.inHours);
    if (d.inDays < 7) return l.syncAgoDays(d.inDays);
    return DateFormat.yMd().format(at.toLocal());
  }

  static String _errorText(AppLocalizations l, SyncStatus s) => switch (s.errorKind) {
    'offline' => l.syncProblemOfflineTitle,
    'expiredSignIn' => l.syncStatusErrorSignedOut,
    'missingPermission' => l.syncStatusErrorPermission,
    'cancelled' => l.syncStatusErrorCancelled,
    _ => (s.errorDetail?.isNotEmpty ?? false) ? s.errorDetail! : l.syncStatusErrorOther,
  };

  @override
  Widget build(BuildContext context) {
    // Rebuilds when any sync (also one started elsewhere) finishes.
    final running = context.watch<CalendarSyncProvider>().isSyncing || _syncing;
    final colors = context.appColors;
    final cs = Theme.of(context).colorScheme;
    final l = context.l10n;
    final targets = _targets(l);
    final statuses = db.syncStatuses;
    final conflicts = db.syncConflicts;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(
          l.syncStatusTitle,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: colors.accent,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const ValueKey('sync_now'),
              onPressed: running || targets.isEmpty ? null : () => _syncNow(),
              icon: running
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync),
              label: Text(running ? l.syncSyncing : l.syncNow),
            ),
          ),
          const SizedBox(height: 20),
          _Header(l.syncStatusCalendars),
          if (targets.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                l.syncStatusNoCalendars,
                style: TextStyle(color: colors.muted),
              ),
            ),
          for (final t in targets)
            _CalendarCard(
              brand: _brand(t.provider),
              title: t.title,
              subtitle: t.subtitle,
              lastOk: l.syncStatusLastOk(_ago(l, statuses[t.key]?.lastOkAt)),
              error: statuses[t.key]?.hasError == true
                  ? '${_errorText(l, statuses[t.key]!)} · ${_ago(l, statuses[t.key]!.lastErrorAt)}'
                  : null,
              onFix: statuses[t.key]?.hasError == true && !running
                  ? () => _fix(t, statuses[t.key]!)
                  : null,
            ),
          const SizedBox(height: 20),
          _Header(l.syncStatusBackgroundSync),
          SwitchListTile(
            key: const ValueKey('background_sync_toggle'),
            contentPadding: EdgeInsets.zero,
            title: Text(l.syncStatusBackgroundTitle),
            subtitle: Text(
              l.syncStatusBackgroundSubtitle,
              style: TextStyle(color: colors.muted, fontSize: 13),
            ),
            value: db.backgroundSync,
            onChanged: (on) async {
              setState(() => db.backgroundSync = on);
              await BackgroundSync.configure(db);
            },
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _Header(l.syncStatusConflicts)),
              if (conflicts.isNotEmpty)
                TextButton(
                  onPressed: () => setState(db.clearSyncConflicts),
                  child: Text(l.syncClear),
                ),
            ],
          ),
          Text(
            l.syncStatusConflictsHelp,
            style: TextStyle(color: colors.muted, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 8),
          if (conflicts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l.syncStatusNoConflicts, style: TextStyle(color: colors.muted)),
            ),
          for (final c in conflicts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: Icon(Icons.call_split_rounded, color: colors.accent),
              title: Text(c.text),
              subtitle: Text(_ago(l, c.at)),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: TextStyle(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w800,
        fontSize: 16,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );
}

class _CalendarCard extends StatelessWidget {
  final BrandIcon brand;
  final String title;
  final String subtitle;
  final String lastOk;
  final String? error;
  final VoidCallback? onFix;

  const _CalendarCard({
    required this.brand,
    required this.title,
    required this.subtitle,
    required this.lastOk,
    this.error,
    this.onFix,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BrandLogo(brand, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(subtitle, style: TextStyle(color: colors.muted, fontSize: 12)),
                  ],
                ),
              ),
              Icon(
                error == null ? Icons.check_circle_rounded : Icons.error_rounded,
                color: error == null ? const Color(0xFF2E9E5B) : const Color(0xFFE5484D),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(lastOk, style: const TextStyle(fontSize: 13)),
          if (error != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    error!,
                    style: const TextStyle(fontSize: 13, color: Color(0xFFE5484D)),
                  ),
                ),
                if (onFix != null)
                  FilledButton.tonal(onPressed: onFix, child: Text(context.l10n.syncFix)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
