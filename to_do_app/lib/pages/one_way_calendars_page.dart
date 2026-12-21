import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:to_do_app/components/brand_logo.dart';
import 'package:to_do_app/components/sync_problem_dialog.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/providers/auth_provider.dart';
import 'package:to_do_app/services/app_startup.dart';
import 'package:to_do_app/services/google_sign.dart';
import 'package:to_do_app/services/local_calendar_service.dart';
import 'package:to_do_app/services/outlook_calendar_service.dart';
import 'package:to_do_app/services/outlook_sign.dart';
import 'package:to_do_app/services/sync_problem.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/sync/sync_models.dart';
import 'package:to_do_app/themes/app_colors.dart';

/// One calendar a provider offers, as the picker shows it.
class _CalendarChoice {
  final String id;
  final String name;
  final bool writable;
  const _CalendarChoice(this.id, this.name, {required this.writable});
}

/// One-way calendars: separate from two-way Calendar Sync. Each entry copies
/// tasks in one direction only, to or from any calendar except the
/// provider's ToDoList calendar.
class OneWayCalendarsPage extends StatefulWidget {
  final ToDoDataBase db;
  const OneWayCalendarsPage({super.key, required this.db});

  @override
  State<OneWayCalendarsPage> createState() => _OneWayCalendarsPageState();
}

class _OneWayCalendarsPageState extends State<OneWayCalendarsPage> {
  ToDoDataBase get db => widget.db;
  String? _busyProvider;

  static const _providers = ['local', 'google', 'outlook'];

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

  static SyncService? _service(String p) => switch (p) {
    'google' => SyncService.googleCalendar,
    'outlook' => SyncService.outlookCalendar,
    _ => null,
  };

  // ─── Listing a provider's calendars ──────────────────────────────────

  Future<List<_CalendarChoice>?> _listCalendars(String provider) async {
    switch (provider) {
      case 'local':
        if (!await LocalCalendarService.requestCalendarPermission()) {
          _snack(AppStrings.current.syncDeviceCalendarPermissionNeeded);
          return null;
        }
        final cals = await LocalCalendarService.getCalendars();
        return [
          for (final c in cals)
            if (c.id != null)
              _CalendarChoice(c.id!, c.name ?? AppStrings.current.syncCalendarFallbackName, writable: c.isReadOnly != true),
        ];
      case 'google':
        await AppStartup.ready;
        if (!mounted) return null;
        final user = await GoogleAuthService.ensureSignedIn(auth: context.read<AuthProvider>());
        if (user == null || !await GoogleAuthService.ensureApisReady()) {
          throw GoogleAuthService.lastError ?? const NotSignedInException();
        }
        final list = await GoogleAuthService.calendarApi!.calendarList.list();
        return [
          for (final c in list.items ?? const [])
            if (c.id != null)
              _CalendarChoice(
                c.id!,
                c.summaryOverride ?? c.summary ?? c.id!,
                writable: c.accessRole == 'owner' || c.accessRole == 'writer',
              ),
        ];
      case 'outlook':
        if (OutlookAuthService.accessToken == null) {
          final silent = await OutlookAuthService.initialize();
          if (!silent && await OutlookAuthService.signIn() == null) {
            throw OutlookAuthService.lastError ?? const NotSignedInException();
          }
          if (mounted) context.read<AuthProvider>().setOutlookSignedIn(true);
        }
        final cals = await OutlookCalendarService.getAllCalendars();
        return [
          for (final c in cals)
            if (c['id'] is String)
              _CalendarChoice(
                c['id'] as String,
                (c['name'] as String?) ?? AppStrings.current.syncCalendarFallbackName,
                writable: c['canEdit'] != false,
              ),
        ];
    }
    return null;
  }

  // ─── Adding one ───────────────────────────────────────────────────────

  Future<void> _add(String provider) async {
    setState(() => _busyProvider = provider);
    List<_CalendarChoice>? calendars;
    try {
      calendars = await _listCalendars(provider);
    } catch (e) {
      final service = _service(provider);
      if (mounted && service != null) {
        await showSyncProblem(
          context,
          SyncProblem.classify(e, service),
          onRetry: () => _add(provider),
        );
      } else {
        _snack(AppStrings.current.syncCouldNotOpen(_providerLabel(AppStrings.current, provider)));
      }
    } finally {
      if (mounted) setState(() => _busyProvider = null);
    }
    if (calendars == null || !mounted) return;

    // The ToDoList calendar belongs to two-way sync.
    final twoWay = db.syncToCalendars[provider]?.toString();
    final choices = calendars.where((c) => c.id != twoWay).toList();
    if (choices.isEmpty) {
      _snack(context.l10n.syncNoOtherCalendars(_providerLabel(context.l10n, provider)));
      return;
    }

    final picked = await showModalBottomSheet<OneWayCalendar>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddSheet(
        provider: provider,
        providerLabel: _providerLabel(context.l10n, provider),
        calendars: choices,
        existing: db.oneWayCalendars,
      ),
    );
    if (picked == null || !mounted) return;

    await db.setOneWayCalendar(picked);
    setState(() {});
    await _runNow(picked);
  }

  Future<void> _runNow(OneWayCalendar c) async {
    setState(() => _busyProvider = c.remote);
    final report = await SyncEngine.syncNow(only: {c.linkKey});
    if (!mounted) return;
    setState(() => _busyProvider = null);
    final error = report.errors[c.linkKey];
    if (error != null) {
      final service = _service(c.remote);
      if (service != null) {
        await showSyncProblem(context, SyncProblem.classify(error, service),
            onRetry: () => _runNow(c));
      } else {
        _snack(context.l10n.syncCouldNotReachRetryLater(c.name));
      }
      return;
    }
    _snack(c.direction == OneWayDirection.up
        ? context.l10n.syncOneWayUpResult(c.name, report.created, report.updated)
        : context.l10n.syncOneWayDownResult(c.name, report.hubCreated, report.hubUpdated));
  }

  Future<void> _remove(OneWayCalendar c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.syncOneWayStopTitle(c.name)),
        content: Text(c.direction == OneWayDirection.up
            ? ctx.l10n.syncOneWayStopUpBody
            : ctx.l10n.syncOneWayStopDownBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(ctx.l10n.syncStop)),
        ],
      ),
    );
    if (ok != true) return;
    await db.removeOneWayCalendar(c);
    if (mounted) setState(() {});
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));
  }

  // ─── UI ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l = context.l10n;
    final up = db.oneWayCalendars.where((c) => c.direction == OneWayDirection.up).toList();
    final down = db.oneWayCalendars.where((c) => c.direction == OneWayDirection.down).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.oneWayCalendars,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: colors.accent,
          ),
        ),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            l.syncOneWayIntro,
            style: TextStyle(color: colors.muted, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 24),
          _Section(
            icon: Icons.upload_rounded,
            title: l.syncOneWayUpTitle,
            subtitle: l.syncOneWayUpSubtitle,
            entries: up,
            onRemove: _remove,
          ),
          const SizedBox(height: 20),
          _Section(
            icon: Icons.download_rounded,
            title: l.syncOneWayDownTitle,
            subtitle: l.syncOneWayDownSubtitle,
            entries: down,
            onRemove: _remove,
          ),
          const SizedBox(height: 28),
          Text(l.syncAddCalendar, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          for (final p in _providers)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: Theme.of(context).colorScheme.secondary,
                borderRadius: BorderRadius.circular(14),
                child: ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  leading: BrandLogo(_brand(p), size: 36),
                  title: Text(_providerLabel(l, p)),
                  trailing: _busyProvider == p
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : Icon(Icons.add_circle_outline, color: colors.accent),
                  onTap: _busyProvider == null ? () => _add(p) : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<OneWayCalendar> entries;
  final void Function(OneWayCalendar) onRemove;

  const _Section({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.entries,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: colors.accent),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6),
        Text(subtitle, style: TextStyle(color: colors.muted, fontSize: 13, height: 1.4)),
        const SizedBox(height: 8),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(context.l10n.syncNoneYet, style: TextStyle(color: colors.muted, fontStyle: FontStyle.italic)),
          ),
        for (final c in entries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: BrandLogo(_OneWayCalendarsPageState._brand(c.remote), size: 32),
            title: Text(c.name),
            subtitle: Text(_OneWayCalendarsPageState._providerLabel(context.l10n, c.remote)),
            trailing: IconButton(
              tooltip: context.l10n.syncStop,
              icon: const Icon(Icons.close),
              onPressed: () => onRemove(c),
            ),
          ),
      ],
    );
  }
}

/// Picks the calendar and the direction.
class _AddSheet extends StatefulWidget {
  final String provider;
  final String providerLabel;
  final List<_CalendarChoice> calendars;
  final List<OneWayCalendar> existing;

  const _AddSheet({
    required this.provider,
    required this.providerLabel,
    required this.calendars,
    required this.existing,
  });

  @override
  State<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<_AddSheet> {
  OneWayDirection _direction = OneWayDirection.down;
  _CalendarChoice? _calendar;

  OneWayCalendar? _existingFor(_CalendarChoice c) {
    for (final o in widget.existing) {
      if (o.remote == widget.provider && o.calendarId == c.id) return o;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    // Copying tasks into a calendar needs write access to it.
    final usable = widget.calendars
        .where((c) => _direction == OneWayDirection.down || c.writable)
        .toList();
    if (_calendar != null && !usable.contains(_calendar)) _calendar = null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.providerLabel, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            SegmentedButton<OneWayDirection>(
              segments: [
                ButtonSegment(
                  value: OneWayDirection.down,
                  icon: const Icon(Icons.download_rounded),
                  label: Text(context.l10n.syncOneWayDownTitle),
                ),
                ButtonSegment(
                  value: OneWayDirection.up,
                  icon: const Icon(Icons.upload_rounded),
                  label: Text(context.l10n.syncOneWayUpTitle),
                ),
              ],
              selected: {_direction},
              onSelectionChanged: (s) => setState(() => _direction = s.first),
            ),
            const SizedBox(height: 8),
            Text(
              _direction == OneWayDirection.down
                  ? context.l10n.syncOneWayDownHint
                  : context.l10n.syncOneWayUpHint,
              style: TextStyle(color: colors.muted, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final c in usable)
                    RadioListTile<_CalendarChoice>(
                      contentPadding: EdgeInsets.zero,
                      value: c,
                      groupValue: _calendar,
                      title: Text(c.name),
                      subtitle: switch (_existingFor(c)) {
                        null => null,
                        final o => Text(o.direction == OneWayDirection.up
                            ? context.l10n.syncOneWayNowUp
                            : context.l10n.syncOneWayNowDown),
                      },
                      onChanged: (v) => setState(() => _calendar = v),
                    ),
                  if (usable.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(context.l10n.syncNoWritableCalendars,
                          style: TextStyle(color: colors.muted)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _calendar == null
                      ? null
                      : () => Navigator.pop(
                            context,
                            OneWayCalendar(
                              remote: widget.provider,
                              calendarId: _calendar!.id,
                              name: _calendar!.name,
                              direction: _direction,
                            ),
                          ),
                  child: Text(context.l10n.syncAdd),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
