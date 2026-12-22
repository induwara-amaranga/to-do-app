import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/services/calendar_import.dart';
import 'package:to_do_app/sync/google_remote.dart';
import 'package:flutter/material.dart';
import 'package:to_do_app/components/sync_problem_dialog.dart';
import 'package:to_do_app/services/sync_problem.dart';
import 'package:googleapis/calendar/v3.dart' as gcal;
import 'package:provider/provider.dart';
import 'package:to_do_app/components/sync_page_widgets.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/services/google_calendar_service.dart';
import 'package:to_do_app/providers/calendar_sync_provider.dart';

import 'package:to_do_app/components/brand_logo.dart';

class GoogleCalendarSyncPage extends StatefulWidget {
  final gcal.CalendarApi calendarAPI;
  final List<gcal.CalendarListEntry> calendars;
  final ToDoDataBase db;
  final String accountName;

  const GoogleCalendarSyncPage({
    super.key,
    required this.calendarAPI,
    required this.accountName,
    required this.calendars,
    required this.db,
  });

  @override
  State<GoogleCalendarSyncPage> createState() => _GoogleCalendarSyncPageState();
}

class _GoogleCalendarSyncPageState extends State<GoogleCalendarSyncPage> {
  bool? syncToCalendar = false;
  late Map<String, bool> importCalendars = {};
  late Map<String, bool> syncCalendars = {};
  List<gcal.CalendarListEntry> calendars = [];
  bool isImportLoading = false;
  bool isViewOnlyLoading = false;
  bool isSyncing = false;

  @override
  void initState() {
    super.initState();
    calendars = widget.calendars;
    // Initialize all calendars as unchecked
    importCalendars = {for (var cal in calendars) cal.id!: false};
    syncCalendars = {for (var cal in calendars) cal.id!: false};
    if (widget.db.syncToCalendars["google"] != "none") {
      syncToCalendar = true;
    }
  }

  void _toggleImportCalendar(String calendarId, bool? value) {
    setState(() {
      importCalendars[calendarId] = value ?? true;
    });
  }

  void _toggleSyncCalendar(String calendarId, bool? value) {
    setState(() {
      syncCalendars[calendarId] = value ?? true;
    });
  }

  Future<List<gcal.CalendarListEntry>> _getSelectedCalendars(
    Map<dynamic, dynamic> selectedCalMap,
  ) async {
    final selected =
        calendars.where((cal) => selectedCalMap[cal.id] == true).toList();

    if (selected.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.syncNoCalendarsSelected)));

      return [];
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.syncCalendarsSelected(selected.length)),
      ),
    );
    return selected;
  }

  Future<void> _report(Object e, {Future<void> Function()? retry}) async {
    debugPrint('Google sync step failed: $e');
    if (!mounted) return;
    await showSyncProblem(
      context,
      SyncProblem.classify(e, SyncService.googleCalendar),
      onRetry: retry,
    );
  }

  Future<void> _refreshCalendars() async {
    try {
      gcal.CalendarList googCalendars =
          await widget.calendarAPI.calendarList.list();

      calendars = googCalendars.items ?? [];
      importCalendars = {for (var cal in calendars) cal.id!: false};
      syncCalendars = {for (var cal in calendars) cal.id!: false};
      if (mounted) setState(() {});
    } catch (e) {
      await _report(e, retry: _refreshCalendars);
    }
  }

  Future<void> _importSelected() async {
    setState(() {
      isImportLoading = true;
    });
    try {
      final selectedImportCalendars = await _getSelectedCalendars(
        importCalendars,
      );
      final summary = await importFromCalendars(
        widget.db,
        GoogleRemote(),
        source: 'google',
        calendarIds: [for (final cal in selectedImportCalendars) cal.id!],
      );
      if (!mounted) return;
      context.read<CalendarSyncProvider>().notify();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.screensIcsImported(summary.created))),
      );
    } catch (e) {
      await _report(e, retry: _importSelected);
    } finally {
      if (mounted) setState(() => isImportLoading = false);
    }
  }

  Future<void> _showViewOnly() async {
    setState(() {
      isViewOnlyLoading = true;
    });
    try {
      final selectedSyncCalendars = await _getSelectedCalendars(syncCalendars);

      for (var cal in selectedSyncCalendars) {
        // The TodApp calendar holds the app's own tasks: showing it as
        // well would list every task twice.
        if (cal.id == widget.db.syncToCalendars["google"]) continue;
        widget.db.viewOnlyCalendars["google"]!.add(cal.id!);

        final events = await GoogleCalendarService.getEvents(cal.id!);
        await GoogleCalendarService.importViewOnlyEventsToDB(
          events,
          widget.db,
          calendarId: cal.id,
        );
      }
      widget.db.saveViewOnlyCalendars();
      if (!mounted) return;
      context.read<CalendarSyncProvider>().notify();
    } catch (e) {
      await _report(e, retry: _showViewOnly);
    } finally {
      if (mounted) setState(() => isViewOnlyLoading = false);
    }
  }

  Future<void> _setSyncEnabled(bool value) async {
    setState(() {
      syncToCalendar = value;
    });
    if (value) {
      setState(() {
        isSyncing = true;
      });
      try {
        final toDoCalendar = await GoogleCalendarService.createOrGetCalendar(
          calendars,
        );
        widget.db.syncToCalendars["google"] = toDoCalendar!.id;
        widget.db.saveSyncToCalendars();
        // Two-way sync: events already in the calendar are matched to tasks
        // (by the task id stored in them), so turning sync on twice never
        // duplicates anything.
        final report = await SyncEngine.syncNow(only: {'google'});
        final error = report.errors['google'];
        if (error != null) throw error;
      } catch (e) {
        // Leave sync switched off so the toggle matches what is really set up.
        widget.db.syncToCalendars["google"] = "none";
        if (mounted) {
          setState(() {
            syncToCalendar = false;
            isSyncing = false;
          });
        }
        await _report(e, retry: () => _setSyncEnabled(true));
        return;
      }
    } else {
      widget.db.syncToCalendars["google"] = "none";
      await widget.db.removeLinksFor('google');
      widget.db.googleCalTasks.removeWhere(
        (e) => !widget.db.viewOnlyCalendars["google"]!.contains(e.calendarId),
      );
      await widget.db.saveGoogleCalTasks();
    }
    // Sync settings plus the tasks (pushing to the calendar records event ids
    // on them). The calendar boxes were already saved by the import itself.
    widget.db.saveSyncToCalendars();
    widget.db.saveViewOnlyCalendars();
    await widget.db.saveToDoList();
    if (!mounted) return;
    context.read<CalendarSyncProvider>().notify();
    setState(() {
      isSyncing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final todoCalendarId = widget.db.syncToCalendars["google"];
    final l = context.l10n;
    return Scaffold(
      appBar: syncAppBar(context, l.syncGooglePageTitle),
      body: SyncPageBody(
        children: [
          ProviderAccountCard(
            name: l.syncProviderGoogleCalendar,
            brandIcon: BrandIcon.googleCalendar,
            subtitle: l.syncConnectedAs(widget.accountName),
          ),
          CalendarSection(
            title: l.syncImportEventsTitle,
            description: l.syncImportEventsDescription,
            actionLabel: l.syncImportAction,
            loading: isImportLoading,
            onRefresh: _refreshCalendars,
            onApply: _importSelected,
            children: [
              for (final cal in calendars)
                if (cal.id != todoCalendarId)
                  CalendarCheckRow(
                    name: cal.summary ?? l.syncUnnamedCalendar,
                    account: widget.accountName,
                    checked: importCalendars[cal.id] ?? false,
                    onChanged: (v) => _toggleImportCalendar(cal.id!, v),
                  ),
            ],
          ),
          CalendarSection(
            title: l.syncViewOnlyTitle,
            description: l.syncViewOnlyDescription,
            actionLabel: l.syncShowEventsAction,
            loading: isViewOnlyLoading,
            onRefresh: _refreshCalendars,
            onApply: _showViewOnly,
            children: [
              for (final cal in calendars)
                CalendarCheckRow(
                  name: cal.summary ?? l.syncUnnamedCalendar,
                  account: widget.accountName,
                  checked: syncCalendars[cal.id] ?? false,
                  onChanged: (v) => _toggleSyncCalendar(cal.id!, v),
                ),
            ],
          ),
          SyncTasksSection(
            calendarName: l.syncProviderGoogleCalendar,
            value: syncToCalendar ?? false,
            syncing: isSyncing,
            onChanged: _setSyncEnabled,
          ),
        ],
      ),
    );
  }
}
