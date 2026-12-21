import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:to_do_app/components/ringtone_picker.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/pages/one_way_calendars_page.dart';
import 'package:to_do_app/pages/recently_deleted_page.dart';
import 'package:to_do_app/services/app_lock.dart';
import 'package:to_do_app/services/task_export.dart';
import 'package:to_do_app/pages/sync_status_page.dart';
import 'package:to_do_app/themes/app_colors.dart';
import 'package:to_do_app/providers/auth_provider.dart';
import 'package:to_do_app/providers/data_provider.dart';
import 'package:to_do_app/services/time_zone_service.dart';
import 'package:to_do_app/services/past_task_cleanup.dart';
import 'package:to_do_app/themes/theme_provider.dart';
import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/services/notification_service.dart';
import 'package:to_do_app/components/app_toggle.dart';
import 'package:to_do_app/l10n/app_language.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/providers/language_provider.dart';
import 'package:to_do_app/services/widget_service.dart';
//import 'package:flutter/services.dart';

// ════════════════════════════════════════════════════════════════
//  Settings — Flutter port of settings_page.html mockup.
//  Main screen + pushed sub-screens (Notifications, Theme, Widget,
//  Date & Time, Account, About) with colored icon tiles, grouped
//  cards, value badges, toggles and bottom-sheet option pickers.
// ════════════════════════════════════════════════════════════════

// ─────────────────────────────────────────────────────────────────
//  Shared building blocks
// ─────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 12),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: context.appColors.muted,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}

/// A rounded card holding a column of rows separated by hairline dividers.
class _Card extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets? padding;
  const _Card({required this.children, this.padding});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appColors.outline),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: List.generate(children.length, (i) {
            return Column(
              children: [
                children[i],
                if (i < children.length - 1)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: context.appColors.outline,
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _ColorIcon extends StatelessWidget {
  final IconData icon;
  // Kept so existing call sites compile; every row now shares the accent tile.
  final String color;
  const _ColorIcon(this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: context.appColors.accentSoft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: context.appColors.accent, size: 24),
    );
  }
}

class _ValueBadge extends StatelessWidget {
  final String text;
  const _ValueBadge(this.text);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: cs.onSurface.withAlpha(15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          color: cs.onSurface.withAlpha(160),
          fontFeatures: const [],
        ),
      ),
    );
  }
}

/// One settings row: colored icon, title, optional subtitle and a
/// trailing widget (chevron + badge, toggle, dot, check…).
class _Row extends StatelessWidget {
  final IconData icon;
  final String color;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool chevron;
  final VoidCallback? onTap;
  final Color? titleColor;

  const _Row({
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    this.trailing,
    this.chevron = false,
    this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            _ColorIcon(icon, color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: titleColor ?? cs.onSurface,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 13,
                          color: context.appColors.muted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
            if (chevron) ...[
              if (trailing != null) const SizedBox(width: 6),
              Icon(
                Icons.chevron_right,
                size: 22,
                color: context.appColors.muted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// iOS-style toggle wired to a value + onChanged.
class _Toggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const _Toggle(this.value, this.onChanged);

  @override
  Widget build(BuildContext context) {
    return AppToggle(value: value, onChanged: onChanged);
  }
}

/// Bottom-sheet single-choice picker. Returns the chosen value (or null).
Future<String?> _pickOption(
  BuildContext context, {
  required String title,
  required List<String> options,
  required String current,
  bool searchable = false,
  String Function(String value)? labelOf,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder:
        (ctx) => _OptionSheet(
          title: title,
          options: options,
          current: current,
          searchable: searchable,
          labelOf: labelOf,
        ),
  );
}

// Setting values are stored in English; these map them to shown text.

String _themeLabel(AppLocalizations l, bool dark) =>
    dark ? l.settingsThemeDark : l.settingsThemeLight;

String _pastTaskLimitLabel(AppLocalizations l, int keep) =>
    keep == 0 ? l.settingsPastOptionNever : l.settingsPastOptionKeep(keep);

String _reminderTypeLabel(AppLocalizations l, String v) =>
    switch (v.toLowerCase()) {
      'none' || 'no reminder' => l.settingsReminderNone,
      'minutes' => l.settingsReminderMinutes,
      'hours' => l.settingsReminderHours,
      'days' => l.settingsReminderDays,
      'weeks' => l.settingsReminderWeeks,
      _ => v,
    };

String _firstDayLabel(AppLocalizations l, String v) => switch (v) {
  // 1-7 Jan 2023 run Sunday to Saturday.
  'Sunday' => DateFormat.EEEE().format(DateTime(2023, 1, 1)),
  'Monday' => DateFormat.EEEE().format(DateTime(2023, 1, 2)),
  'Saturday' => DateFormat.EEEE().format(DateTime(2023, 1, 7)),
  'System Default' => l.settingsSystemDefault,
  _ => v,
};

String _timeFormatLabel(AppLocalizations l, String v) => switch (v) {
  '12 hour' => l.settingsTime12h,
  '24 hour' => l.settingsTime24h,
  _ => v,
};

String _dueDateLabel(AppLocalizations l, String v) => switch (v) {
  'Today' => l.today,
  'Tomorrow' => l.tomorrow,
  'No default' => l.settingsNoDefault,
  _ => v,
};

/// Built-in default ringtone names; picked tones keep the phone's own name.
String _toneLabel(AppLocalizations l, String v) => switch (v) {
  'Default Notification' => l.settingsDefaultNotificationTone,
  'Default Alarm' => l.settingsDefaultAlarmTone,
  _ => v,
};

const _appVersion = '3.4.1';
const _appBuild = '2025.05';

/// Sheet body for [_pickOption]. A [StatefulWidget] so the search
/// [TextEditingController] is owned and disposed properly.
class _OptionSheet extends StatefulWidget {
  final String title;
  final List<String> options;
  final String current;
  final bool searchable;

  /// Shown text for a stored option value; the value itself is returned.
  final String Function(String value)? labelOf;

  const _OptionSheet({
    required this.title,
    required this.options,
    required this.current,
    required this.searchable,
    this.labelOf,
  });

  String label(String value) => labelOf?.call(value) ?? value;

  @override
  State<_OptionSheet> createState() => _OptionSheetState();
}

class _OptionSheetState extends State<_OptionSheet> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final query = _controller.text.toLowerCase();
    final visible =
        widget.searchable && query.isNotEmpty
            ? widget.options
                .where((o) => widget.label(o).toLowerCase().contains(query))
                .toList()
            : widget.options;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.fromLTRB(0, 12, 0, 12),
            decoration: BoxDecoration(
              color: colors.trackOff,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                widget.title,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ),
          ),
          Divider(height: 1, thickness: 1, color: colors.outline),
          if (widget.searchable)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.outline),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search, size: 22, color: colors.muted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        autofocus: true,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(fontSize: 15),
                        decoration: InputDecoration(
                          hintText: context.l10n.settingsSearch,
                          hintStyle: TextStyle(
                            fontSize: 15,
                            color: colors.muted,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 11,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.only(top: 4, bottom: 16),
              itemCount: visible.length,
              itemBuilder: (ctx, i) {
                final o = visible[i];
                final selected = o == widget.current;
                return InkWell(
                  onTap: () => Navigator.pop(ctx, o),
                  child: Container(
                    color: selected ? colors.accentSoft : null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.label(o),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight:
                                  selected ? FontWeight.w500 : FontWeight.w400,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        if (selected)
                          Icon(
                            Icons.check,
                            size: 22,
                            color: context.appColors.accent,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Common scaffold for pushed sub-screens (back button + title).
class _SubScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SubScaffold({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: Icon(Icons.arrow_back, color: cs.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: context.appColors.accent,
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
        children: children,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  MAIN SETTINGS SCREEN
// ─────────────────────────────────────────────────────────────────

class SettingsPage extends StatefulWidget {
  final ToDoDataBase db;
  const SettingsPage({super.key, required this.db});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  AppSettings get _s => widget.db.settings;

  //dynamic _get(String key, dynamic fallback) => _s.key ?? fallback;
  void _set(AppSettings updated) {
    setState(() => widget.db.settings = updated);
    widget.db.saveSettings();
  }

  void _snackMsg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// App lock can only be turned on (and off) by passing the phone's own
  /// unlock prompt, so nobody holding an unlocked phone can switch it off.
  Future<void> _setAppLock(bool on) async {
    final l = context.l10n;
    if (on && !await AppLock.isSupported()) {
      _snackMsg(l.settingsAppLockNoScreenLock);
      return;
    }
    final ok = await AppLock.authenticate(
      reason: on ? l.settingsAppLockConfirmOn : l.settingsAppLockConfirmOff,
    );
    if (!ok || !mounted) return;
    setState(() => widget.db.appLock = on);
  }

  /// Export: pick CSV or ICS, then the share sheet.
  Future<void> _export() async {
    final l = context.l10n;
    final format = await showModalBottomSheet<ExportFormat>(
      context: context,
      showDragHandle: true,
      builder:
          (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.table_chart_outlined),
                  title: Text(l.settingsExportCsvTitle),
                  subtitle: Text(l.settingsExportCsvSub),
                  onTap: () => Navigator.pop(ctx, ExportFormat.csv),
                ),
                ListTile(
                  leading: const Icon(Icons.event_outlined),
                  title: Text(l.settingsExportIcsTitle),
                  subtitle: Text(l.settingsExportIcsSub),
                  onTap: () => Navigator.pop(ctx, ExportFormat.ics),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
    );
    if (format == null) return;
    if (widget.db.toDoList.isEmpty) {
      _snackMsg(l.settingsExportNoTasks);
      return;
    }
    try {
      final r = await TaskExport.share(format, widget.db.toDoList);
      if (r.skipped > 0) {
        _snackMsg(l.settingsExportSkipped(r.count, r.skipped));
      }
    } catch (e) {
      _snackMsg(l.settingsExportFailed('$e'));
    }
  }

  /// Lets the user choose how many past tasks to keep. Choosing a limit that
  /// would delete tasks right now asks first, saying how many.
  Future<void> _pickPastTaskLimit() async {
    final l = context.l10n;
    final picked = await _pickOption(
      context,
      title: l.removePastTasks,
      options: [for (final k in PastTaskCleanup.options.keys) '$k'],
      current: '${_s.keepLatestPastTasks}',
      labelOf: (v) => _pastTaskLimitLabel(l, int.parse(v)),
    );
    if (picked == null || !mounted) return;
    final keep = int.parse(picked);
    if (keep == _s.keepLatestPastTasks) return;

    final doomed =
        PastTaskCleanup.selectRemovable(widget.db.toDoList, keep).length;
    if (doomed > 0) {
      final ok = await showDialog<bool>(
        context: context,
        builder:
            (ctx) => AlertDialog(
              title: Text(l.settingsRemovePastTitle(doomed)),
              content: Text(l.settingsRemovePastBody(doomed, keep)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(l.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(l.settingsRemove),
                ),
              ],
            ),
      );
      if (ok != true || !mounted) return;
    }

    _set(_s.copyWith(keepLatestPastTasks: keep));
    final removed = await PastTaskCleanup.run(widget.db);
    if (!mounted) return;
    if (removed > 0) {
      context.read<DataProvider>().markTasksChanged();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.settingsRemovedPast(removed)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    final name =
        auth.displayName.isNotEmpty ? auth.displayName : l.settingsGuestUser;
    final email =
        auth.isGoogleSignedIn
            ? (auth.email.isNotEmpty ? auth.email : l.settingsGoogleAccount)
            : l.settingsLocalAccount;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          l.settings,
          style: TextStyle(
            color: context.appColors.accent,
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode : Icons.nightlight_round,
              color: context.appColors.accent,
            ),
            tooltip: l.theme,
            onPressed: () => themeProvider.toggleTheme(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        children: [
          // Profile card
          _ProfileCard(
            name: name,
            email: email,
            signedIn: auth.isGoogleSignedIn,
            onTap:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AccountPage(db: widget.db)),
                ),
          ),
          const SizedBox(height: 20),

          // General
          _SectionLabel(l.sectionGeneral),
          _Card(
            children: [
              _Row(
                icon: Icons.notifications_outlined,
                color: 'orange',
                title: l.notificationsReminders,
                subtitle: l.notificationsRemindersSub,
                chevron: true,
                trailing: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE5484D),
                    shape: BoxShape.circle,
                  ),
                ),
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NotificationsPage(db: widget.db),
                      ),
                    ),
              ),
              _Row(
                icon: Icons.palette_outlined,
                color: 'purple',
                title: l.theme,
                subtitle: l.themeSub,
                chevron: true,
                trailing: _ValueBadge(_themeLabel(l, isDark)),
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ThemePage()),
                    ),
              ),
              _Row(
                icon: Icons.calendar_today_outlined,
                color: 'blue',
                title: l.syncCalendar,
                subtitle: l.syncCalendarSub,
                chevron: true,
                onTap: () => Navigator.pushNamed(context, '/calendarSync'),
              ),
              _Row(
                icon: Icons.swap_vert_rounded,
                color: 'blue',
                title: l.oneWayCalendars,
                subtitle: l.oneWayCalendarsSub,
                chevron: true,
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OneWayCalendarsPage(db: widget.db),
                      ),
                    ),
              ),
              _Row(
                icon: Icons.monitor_heart_outlined,
                color: 'blue',
                title: l.syncStatus,
                subtitle: l.syncStatusSub,
                chevron: true,
                trailing:
                    widget.db.hasSyncProblems
                        ? Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE5484D),
                            shape: BoxShape.circle,
                          ),
                        )
                        : null,
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SyncStatusPage(db: widget.db),
                      ),
                    ).then((_) {
                      if (mounted) setState(() {});
                    }),
              ),
              _Row(
                icon: Icons.dashboard_outlined,
                color: 'teal',
                title: l.widget,
                subtitle: l.widgetSub,
                chevron: true,
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WidgetPage(db: widget.db),
                      ),
                    ),
              ),
              _Row(
                icon: Icons.access_time,
                color: 'green',
                title: l.dateTime,
                subtitle: l.dateTimeSub,
                chevron: true,
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DateTimePage(db: widget.db),
                      ),
                    ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Preferences
          _SectionLabel(l.sectionPreferences),
          _Card(
            children: [
              _Row(
                icon: Icons.music_note_outlined,
                color: 'amber',
                title: l.completionTone,
                subtitle: l.completionToneSub,
                trailing: _Toggle(
                  _s.completionTone,
                  (v) => _set(_s.copyWith(completionTone: v)),
                ),
              ),
              _Row(
                icon: Icons.auto_awesome,
                color: 'pink',
                title: l.completionAnimation,
                subtitle: l.completionAnimationSub,
                trailing: _Toggle(
                  _s.completionAnimation,
                  (v) => _set(_s.copyWith(completionAnimation: v)),
                ),
              ),
              _Row(
                icon: Icons.label_outline,
                color: 'indigo',
                title: l.defaultCategory,
                subtitle: l.defaultCategorySub,
                chevron: true,
                trailing: _ValueBadge(_s.defaultCategory),
                onTap: () async {
                  final v = await _pickOption(
                    context,
                    title: l.defaultCategory,
                    options: widget.db.categories,
                    current: _s.defaultCategory,
                  );
                  if (v != null) _set(_s.copyWith(defaultCategory: v));
                },
              ),
              _Row(
                icon: Icons.auto_delete_outlined,
                color: 'orange',
                title: l.removePastTasks,
                subtitle: l.removePastTasksSub,
                chevron: true,
                trailing: _ValueBadge(
                  _s.keepLatestPastTasks == 0
                      ? l.settingsPastNever
                      : l.settingsPastLatest(_s.keepLatestPastTasks),
                ),
                onTap: _pickPastTaskLimit,
              ),
              _Row(
                icon: Icons.language,
                color: 'teal',
                title: l.language,
                chevron: true,
                trailing: _ValueBadge(
                  AppLanguage.nativeName(
                    context.watch<LanguageProvider?>()?.language ??
                        AppLanguage.normalize(_s.language),
                  ),
                ),
                onTap: () async {
                  final languages = context.read<LanguageProvider?>();
                  final v = await _pickOption(
                    context,
                    title: l.language,
                    options: [for (final n in AppLanguage.all) AppLanguage.nativeName(n)],
                    current: AppLanguage.nativeName(AppLanguage.normalize(_s.language)),
                  );
                  if (v == null) return;
                  final name = AppLanguage.all.firstWhere(
                    (n) => AppLanguage.nativeName(n) == v,
                  );
                  // Through the provider, so the whole app switches language
                  // (it saves the setting).
                  if (languages != null) {
                    languages.set(name);
                    setState(() {});
                  } else {
                    _set(_s.copyWith(language: name));
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Data & privacy
          _SectionLabel(l.sectionDataPrivacy),
          _Card(
            children: [
              _Row(
                icon: Icons.restore_from_trash_outlined,
                color: 'red',
                title: l.recentlyDeleted,
                subtitle: l.settingsBinKeptDays(ToDoDataBase.binDays),
                chevron: true,
                trailing: Builder(
                  builder: (_) {
                    final n = widget.db.deletedTasks.length;
                    return n == 0 ? const SizedBox.shrink() : _ValueBadge('$n');
                  },
                ),
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RecentlyDeletedPage(db: widget.db),
                      ),
                    ).then((_) {
                      if (mounted) setState(() {});
                    }),
              ),
              _Row(
                icon: Icons.ios_share,
                color: 'green',
                title: l.exportTasks,
                subtitle: l.exportTasksSub,
                chevron: true,
                onTap: _export,
              ),
              _Row(
                icon: Icons.lock_outline,
                color: 'indigo',
                title: l.appLock,
                subtitle: l.appLockSub,
                trailing: _Toggle(widget.db.appLock, _setAppLock),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // About
          _SectionLabel(l.sectionAbout),
          _Card(
            children: [
              _Row(
                icon: Icons.info_outline,
                color: 'gray',
                title: l.about,
                chevron: true,
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AboutPage()),
                    ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Manage account button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AccountPage(db: widget.db),
                    ),
                  ),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.appColors.accent,
                foregroundColor: context.appColors.onAccent,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.account_circle_outlined),
              label: Text(
                l.settingsManageAccount,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),

          Text(
            l.settingsVersionFooter(_appVersion, _appBuild),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: cs.onSurface.withAlpha(110)),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final String name;
  final String email;
  final bool signedIn;
  final VoidCallback onTap;
  const _ProfileCard({
    required this.name,
    required this.email,
    required this.signedIn,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.secondary,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.appColors.accent,
                ),
                alignment: Alignment.center,
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'G',
                  style: TextStyle(
                    color: context.appColors.onAccent,
                    fontFamily: 'Manrope',
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email,
                      style: TextStyle(
                        fontSize: 13,
                        color: context.appColors.muted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: context.appColors.accentSoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        signedIn
                            ? context.l10n.settingsBadgeSignedIn
                            : context.l10n.settingsBadgeLocal,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  NOTIFICATIONS
// ─────────────────────────────────────────────────────────────────

class NotificationsPage extends StatefulWidget {
  final ToDoDataBase db;
  const NotificationsPage({super.key, required this.db});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  AppSettings get _s => widget.db.settings;
  //dynamic _get(String k, dynamic f) => _s[k] ?? f;
  void _set(AppSettings updated) {
    setState(() => widget.db.settings = updated);
    widget.db.saveSettings();
    NotificationService.scheduleDailySummaryNotifications(widget.db);
  }

  // Daily summaries are the first notification feature a user may turn on,
  // so permission is requested here instead of at app start.
  Future<void> _setDailySummary(bool enabled, AppSettings updated) async {
    if (enabled &&
        !await NotificationService.ensureNotificationPermission(
          context,
          rationale: context.l10n.settingsNotifPermissionRationale,
        )) {
      return;
    }
    if (!mounted) return;
    _set(updated);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _SubScaffold(
      title: l.settingsNotificationsTitle,
      children: [
        _SectionLabel(l.settingsReminderDefaults),
        _Card(
          children: [
            _Row(
              icon: Icons.schedule,
              color: 'orange',
              title: l.settingsReminderDefaultTime,
              chevron: true,
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                width: 50,

                child: TextField(
                  controller: TextEditingController(
                    text: _s.reminderTime.toString(),
                  ),
                  keyboardType: TextInputType.number,
                  onSubmitted: (v) {
                    final n = int.tryParse(v);
                    if (n != null && n >= 0) {
                      _set(_s.copyWith(reminderTime: n.toString()));
                    }
                  },
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withAlpha(160),
                        width: 1.5,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withAlpha(100),
                        width: 1.5,
                      ),
                    ),
                    // focusedBorder: OutlineInputBorder(
                    //   borderRadius: BorderRadius.circular(8),
                    //   borderSide: BorderSide(
                    //     color: Theme.of(
                    //       context,
                    //     ).colorScheme.onSurface.withAlpha(200),
                    //     width: 2,
                    //   ),
                    // ),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withAlpha(160),
                  ),
                ),
              ),
            ),
            _Row(
              icon: Icons.notifications_active_outlined,
              color: 'amber',
              title: l.settingsReminderDefaultType,
              chevron: true,
              trailing: _ValueBadge(_reminderTypeLabel(l, _s.reminderType)),
              onTap: () async {
                String? v = await _pickOption(
                  context,
                  title: l.settingsReminderType,
                  options: const [
                    'No reminder',
                    'minutes',
                    'hours',
                    'days',
                    'weeks',
                  ],
                  current: _s.reminderType,
                  labelOf: (v) => _reminderTypeLabel(l, v),
                );
                if (v == 'No reminder') v = 'None';
                if (v != null) _set(_s.copyWith(reminderType: v));
              },
            ),
          ],
        ),
        const SizedBox(height: 20),
        _SectionLabel(l.settingsSounds),
        _Card(
          children: [
            _Row(
              icon: Icons.music_note_outlined,
              color: 'green',
              title: l.settingsNotifRingtone,
              chevron: true,
              trailing: _ValueBadge(_toneLabel(l, _s.notifName)),
              onTap: () async {
                final notifMap = await RingtonePicker.pickNotificationTone(
                  currentUri: _s.notifRingtone,
                );
                if (notifMap != null) {
                  setState(
                    () => _set(_s.copyWith(notifRingtone: notifMap['uri'])),
                  );
                  setState(
                    () => _set(_s.copyWith(notifName: notifMap['name'])),
                  );
                } else {}
              },
            ),
            _Row(
              icon: Icons.alarm,
              color: 'red',
              title: l.settingsAlarmRingtone,
              chevron: true,
              trailing: _ValueBadge(_toneLabel(l, _s.alarmName)),
              onTap: () async {
                final alarmMap = await RingtonePicker.pickAlarmTone(
                  currentUri: _s.alarmRingtone,
                );
                if (alarmMap != null) {
                  setState(
                    () => _set(_s.copyWith(alarmRingtone: alarmMap['uri'])),
                  );
                  setState(
                    () => _set(_s.copyWith(alarmName: alarmMap['name'])),
                  );
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 20),
        _SectionLabel(l.settingsBehavior),
        _Card(
          children: [
            _Row(
              icon: Icons.lock_outline,
              color: 'blue',
              title: l.settingsLockScreenReminder,
              subtitle: l.settingsLockScreenReminderSub,
              trailing: _Toggle(
                _s.lockScreenReminder,
                (v) => _set(_s.copyWith(lockScreenReminder: v)),
              ),
            ),
            _Row(
              icon: Icons.view_agenda_outlined,
              color: 'purple',
              title: l.settingsQuickAddNotif,
              subtitle: l.settingsQuickAddNotifSub,
              trailing: _Toggle(
                _s.quickAddNotif,
                (v) => _set(_s.copyWith(quickAddNotif: v)),
              ),
            ),
            _Row(
              icon: Icons.list_alt,
              color: 'teal',
              title: l.settingsTaskOverview,
              subtitle: l.settingsTaskOverviewSub,
              trailing: _Toggle(
                _s.taskOverview,
                (v) => _setDailySummary(v, _s.copyWith(taskOverview: v)),
              ),
            ),
            _Row(
              icon: Icons.wb_sunny_outlined,
              color: 'amber',
              title: l.settingsMorningPlan,
              subtitle: l.settingsMorningPlanSub,
              trailing: _Toggle(
                _s.morningPlan,
                (v) => _setDailySummary(v, _s.copyWith(morningPlan: v)),
              ),
            ),
            _Row(
              icon: Icons.nightlight_outlined,
              color: 'pink',
              title: l.settingsEveningReview,
              subtitle: l.settingsEveningReviewSub,
              trailing: _Toggle(
                _s.eveningReview,
                (v) => _setDailySummary(v, _s.copyWith(eveningReview: v)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  THEME
// ─────────────────────────────────────────────────────────────────

class ThemePage extends StatelessWidget {
  const ThemePage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;
    final cs = Theme.of(context).colorScheme;
    final l = context.l10n;

    Widget option(
      String label,
      IconData icon,
      String color,
      bool selected,
      VoidCallback onTap,
    ) {
      return _Row(
        icon: icon,
        color: color,
        title: label,
        onTap: onTap,
        trailing:
            selected
                ? Icon(Icons.check, size: 18, color: context.appColors.accent)
                : null,
      );
    }

    return _SubScaffold(
      title: l.theme,
      children: [
        _SectionLabel(l.settingsAppearance),
        _Card(
          children: [
            option(l.settingsThemeLight, Icons.light_mode, 'amber', !isDark, () {
              if (isDark) themeProvider.toggleTheme();
            }),
            option(l.settingsThemeDark, Icons.nightlight_outlined, 'indigo', isDark, () {
              if (!isDark) themeProvider.toggleTheme();
            }),
          ],
        ),
        const SizedBox(height: 20),
        _SectionLabel(l.settingsAccentColor),
        _Card(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final c in kAccentChoices)
                  _AccentDot(
                    color: c,
                    selected: c == themeProvider.accent,
                    onTap: () => themeProvider.setAccent(c),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            l.settingsAccentColorHint,
            style: TextStyle(fontSize: 12, color: cs.onSurface.withAlpha(120)),
          ),
        ),
      ],
    );
  }
}

class _AccentDot extends StatelessWidget {
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  const _AccentDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: context.l10n.settingsAccentColor,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? cs.onSurface : Colors.transparent,
              width: 3,
            ),
          ),
          child:
              selected
                  ? Icon(Icons.check, size: 18, color: onAccentFor(color))
                  : null,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  WIDGET
// ─────────────────────────────────────────────────────────────────

class WidgetPage extends StatefulWidget {
  final ToDoDataBase db;
  const WidgetPage({super.key, required this.db});

  @override
  State<WidgetPage> createState() => _WidgetPageState();
}

class _WidgetPageState extends State<WidgetPage> {
  AppSettings get _s => widget.db.settings;
  // Saving settings redraws the widgets (ToDoDataBase.onChanged).
  void _set(AppSettings newSettings) {
    setState(() => widget.db.settings = newSettings);
    widget.db.saveSettings();
  }

  late final Future<bool> _canPin = WidgetService.canPin();

  Future<void> _pin({required bool quickAdd}) async {
    final l = context.l10n;
    if (!await _canPin) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.widgetPinUnsupported)));
      return;
    }
    try {
      await WidgetService.refreshNow(widget.db);
      await WidgetService.requestPin(quickAdd: quickAdd);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.widgetPinUnsupported)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // Stored in English; shown in the app's language.
    final styles = {
      'Compact': l.styleCompact,
      'Expanded': l.styleExpanded,
      'Minimal': l.styleMinimal,
    };
    return _SubScaffold(
      title: l.widget,
      children: [
        _SectionLabel(l.addToHomeScreen),
        _Card(
          children: [
            _Row(
              icon: Icons.view_agenda_outlined,
              color: 'blue',
              title: l.todayWidget,
              subtitle: l.todayWidgetSub,
              trailing: const Icon(Icons.add_to_home_screen),
              onTap: () => _pin(quickAdd: false),
            ),
            _Row(
              icon: Icons.add_circle_outline,
              color: 'orange',
              title: l.quickAddWidget,
              subtitle: l.quickAddWidgetSub,
              trailing: const Icon(Icons.add_to_home_screen),
              onTap: () => _pin(quickAdd: true),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _SectionLabel(l.widgetAppearance),
        _Card(
          children: [
            _Row(
              icon: Icons.dashboard_customize_outlined,
              color: 'teal',
              title: l.widgetStyle,
              chevron: true,
              trailing: _ValueBadge(styles[_s.widgetStyle] ?? _s.widgetStyle),
              onTap: () async {
                final v = await _pickOption(
                  context,
                  title: l.widgetStyle,
                  options: styles.values.toList(),
                  current: styles[_s.widgetStyle] ?? _s.widgetStyle,
                );
                if (v == null) return;
                final key = styles.entries.firstWhere((e) => e.value == v).key;
                _set(_s.copyWith(widgetStyle: key));
              },
            ),
          ],
        ),
        // Size used to be a setting here; the widget is now resized on the
        // home screen and adapts (fewer rows when short, no times when narrow).
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            l.widgetResizeHint,
            style: TextStyle(fontSize: 12.5, color: context.appColors.muted),
          ),
        ),
        const SizedBox(height: 20),
        _SectionLabel(l.widgetContent),
        _Card(
          children: [
            _Row(
              icon: Icons.check_box_outlined,
              color: 'green',
              title: l.showCompletedTasks,
              trailing: _Toggle(
                _s.widgetShowCompleted,
                (v) => _set(_s.copyWith(widgetShowCompleted: v)),
              ),
            ),
            _Row(
              icon: Icons.star_outline,
              color: 'amber',
              title: l.priorityTasksOnly,
              subtitle: l.priorityTasksOnlySub,
              trailing: _Toggle(
                _s.widgetPriorityOnly,
                (v) => _set(_s.copyWith(widgetPriorityOnly: v)),
              ),
            ),
            _Row(
              icon: Icons.format_list_numbered,
              color: 'blue',
              title: l.numberOfTasks,
              chevron: true,
              trailing: _ValueBadge('${_s.widgetTaskCount}'),
              onTap: () async {
                final v = await _pickOption(
                  context,
                  title: l.tasksToShow,
                  options: const ['3', '4', '5', '6', '7', '8'],
                  current: '${_s.widgetTaskCount}',
                );
                if (v != null) _set(_s.copyWith(widgetTaskCount: int.parse(v)));
              },
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  DATE & TIME
// ─────────────────────────────────────────────────────────────────

class DateTimePage extends StatefulWidget {
  final ToDoDataBase db;
  const DateTimePage({super.key, required this.db});

  @override
  State<DateTimePage> createState() => _DateTimePageState();
}

class _DateTimePageState extends State<DateTimePage> {
  AppSettings get _s => widget.db.settings;
  //dynamic _get(String k, dynamic f) => _s[k] ?? f;
  void _set(AppSettings newSettings) {
    setState(() => widget.db.settings = newSettings);
    widget.db.saveSettings();
  }


  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _SubScaffold(
      title: l.dateTime,
      children: [
        _SectionLabel(l.settingsDateTimePrefs),
        _Card(
          children: [
            _Row(
              icon: Icons.calendar_view_week,
              color: 'blue',
              title: l.settingsFirstDayOfWeek,
              chevron: true,
              trailing: _ValueBadge(_firstDayLabel(l, _s.firstDayOfWeek)),
              onTap: () async {
                final v = await _pickOption(
                  context,
                  title: l.settingsFirstDayOfWeek,
                  options: const [
                    'Sunday',
                    'Monday',
                    'Saturday',
                    'System Default',
                  ],
                  current: _s.firstDayOfWeek,
                  labelOf: (v) => _firstDayLabel(l, v),
                );
                if (v != null) _set(_s.copyWith(firstDayOfWeek: v));
              },
            ),
            _Row(
              icon: Icons.access_time,
              color: 'green',
              title: l.settingsTimeFormat,
              chevron: true,
              trailing: _ValueBadge(_timeFormatLabel(l, _s.timeFormat)),
              onTap: () async {
                final v = await _pickOption(
                  context,
                  title: l.settingsTimeFormat,
                  options: const ['12 hour', '24 hour'],
                  current: _s.timeFormat,
                  labelOf: (v) => _timeFormatLabel(l, v),
                );
                if (v != null) _set(_s.copyWith(timeFormat: v));
              },
            ),
            _Row(
              icon: Icons.calendar_month,
              color: 'amber',
              title: l.settingsDateFormat,
              chevron: true,
              trailing: _ValueBadge(_s.dateFormat),
              onTap: () async {
                final v = await _pickOption(
                  context,
                  title: l.settingsDateFormat,
                  options: const ['d/m/y', 'm/d/y', 'y/m/d'],
                  current: _s.dateFormat,
                );
                if (v != null) _set(_s.copyWith(dateFormat: v));
              },
            ),
            _Row(
              icon: Icons.event_available,
              color: 'pink',
              title: l.settingsDefaultDueDate,
              chevron: true,
              trailing: _ValueBadge(_dueDateLabel(l, _s.defaultDueDate)),
              onTap: () async {
                final v = await _pickOption(
                  context,
                  title: l.settingsDefaultDueDate,
                  options: const ['Today', 'Tomorrow', 'No default'],
                  current: _s.defaultDueDate,
                  labelOf: (v) => _dueDateLabel(l, v),
                );
                if (v != null) _set(_s.copyWith(defaultDueDate: v));
              },
            ),
            _Row(
              icon: Icons.public,
              color: 'teal',
              title: l.settingsTimeZone,
              chevron: true,
              trailing: _ValueBadge(
                _s.timeZoneManuallySet
                    ? TimeZoneService.shortLabel(_s.timeZoneLabel)
                    : l.settingsTimeZoneAutoBadge(
                      TimeZoneService.shortLabel(tz.local.name),
                    ),
              ),
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                final data = context.read<DataProvider?>();
                final v = await _pickOption(
                  context,
                  title: l.settingsTimeZone,
                  options: [
                    TimeZoneService.automatic,
                    ...TimeZoneService.zones(),
                  ],
                  current:
                      _s.timeZoneManuallySet
                          ? _s.timeZoneLabel
                          : TimeZoneService.automatic,
                  searchable: true,
                  labelOf:
                      (v) =>
                          v == TimeZoneService.automatic
                              ? l.settingsTimeZoneAutomatic
                              : TimeZoneService.pickerLabel(v),
                );
                if (v == null || !mounted) return;
                final changed = await TimeZoneService.choose(widget.db, v);
                if (!mounted) return;
                setState(() {});
                if (!changed) return;
                // Lists and widgets show the new clock times; reminders that
                // repeat at a clock time are moved to the new zone.
                data?.markTasksChanged();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      l.settingsTimeZoneChanged(
                        TimeZoneService.shortLabel(tz.local.name),
                      ),
                    ),
                  ),
                );
                await TimeZoneService.apply(widget.db);
              },
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  ACCOUNT
// ─────────────────────────────────────────────────────────────────

class AccountPage extends StatelessWidget {
  final ToDoDataBase db;
  const AccountPage({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final auth = context.watch<AuthProvider>();
    final l = context.l10n;
    final name =
        auth.displayName.isNotEmpty ? auth.displayName : l.settingsGuestUser;
    final email =
        auth.isGoogleSignedIn
            ? (auth.email.isNotEmpty ? auth.email : l.settingsGoogleAccount)
            : l.settingsLocalAccount;

    return _SubScaffold(
      title: l.settingsAccountTitle,
      children: [
        const SizedBox(height: 12),
        Center(
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.appColors.accent,
                ),
                alignment: Alignment.center,
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'G',
                  style: TextStyle(
                    color: context.appColors.onAccent,
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                name,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                email,
                style: TextStyle(
                  fontSize: 14,
                  color: cs.onSurface.withAlpha(150),
                ),
              ),
              const SizedBox(height: 8),
              if (auth.isGoogleSignedIn)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      size: 16,
                      color: Color(0xFF30A46C),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l.settingsAccountSynced,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF30A46C),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        _Card(
          children: [
            _Row(
              icon: Icons.key,
              color: 'gray',
              title: l.settingsChangePassword,
              chevron: true,
              onTap: () => _snack(context, l.settingsChangePasswordSoon),
            ),
            _Row(
              icon: Icons.devices,
              color: 'purple',
              title: l.settingsManageDevices,
              chevron: true,
              onTap: () => _snack(context, l.settingsManageDevicesSoon),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _Card(
          children: [
            _Row(
              icon: Icons.logout,
              color: 'red',
              title: l.settingsSignOut,
              titleColor: const Color(0xFFE5484D),
              onTap: () {
                context.read<AuthProvider>().signOutGoogle();
                Navigator.pop(context);
              },
            ),
            _Row(
              icon: Icons.delete_outline,
              color: 'red',
              title: l.settingsResetAppData,
              titleColor: const Color(0xFFE5484D),
              onTap: () => _confirmReset(context, db),
            ),
          ],
        ),
      ],
    );
  }

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _confirmReset(BuildContext context, ToDoDataBase db) {
    final cs = Theme.of(context).colorScheme;
    final l = context.l10n;
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(l.settingsResetTitle),
            content: Text(l.settingsResetBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l.cancel),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await db.clearToDoList();
                  await db.clearAllCalTasks();
                  await db.emptyBin();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/',
                      (_) => false,
                    );
                  }
                },
                child: Text(
                  l.settingsReset,
                  style: TextStyle(
                    color: cs.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  ABOUT
// ─────────────────────────────────────────────────────────────────

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = context.l10n;

    void snack(String msg) => ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg)));

    return _SubScaffold(
      title: l.about,
      children: [
        const SizedBox(height: 12),
        Center(
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: context.appColors.accent,
                ),
                child: Icon(
                  Icons.check_box_outlined,
                  color: context.appColors.onAccent,
                  size: 32,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'TaskFlow',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l.settingsAboutVersion(_appVersion, _appBuild),
                style: TextStyle(
                  fontSize: 13,
                  color: cs.onSurface.withAlpha(150),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _Card(
          children: [
            _Row(
              icon: Icons.help_outline,
              color: 'blue',
              title: l.settingsFaq,
              trailing: Icon(
                Icons.open_in_new,
                size: 16,
                color: cs.onSurface.withAlpha(110),
              ),
              onTap: () => snack(l.settingsOpeningFaq),
            ),
            _Row(
              icon: Icons.chat_bubble_outline,
              color: 'green',
              title: l.settingsFeedback,
              chevron: true,
              onTap: () => snack(l.settingsOpeningFeedback),
            ),
            _Row(
              icon: Icons.share,
              color: 'teal',
              title: l.settingsShareApp,
              chevron: true,
              onTap: () => snack(l.settingsShareLinkCopied),
            ),
            _Row(
              icon: Icons.favorite_border,
              color: 'pink',
              title: l.settingsFollowUs,
              trailing: Icon(
                Icons.open_in_new,
                size: 16,
                color: cs.onSurface.withAlpha(110),
              ),
              onTap: () => snack(l.settingsOpeningSocial),
            ),
            _Row(
              icon: Icons.verified_user_outlined,
              color: 'gray',
              title: l.settingsPrivacyPolicy,
              trailing: Icon(
                Icons.open_in_new,
                size: 16,
                color: cs.onSurface.withAlpha(110),
              ),
              onTap: () => snack(l.settingsOpeningPrivacy),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          '${l.settingsMadeWith}\n${l.settingsCopyright}',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: cs.onSurface.withAlpha(110)),
        ),
      ],
    );
  }
}
