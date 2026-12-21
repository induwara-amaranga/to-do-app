import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/models/deleted_task.dart';
import 'package:to_do_app/providers/data_provider.dart';
import 'package:to_do_app/services/app_startup.dart';
import 'package:to_do_app/services/notification_service.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/themes/app_colors.dart';
import 'package:to_do_app/utils/date_time_utils.dart';

/// Recently deleted: tasks deleted in the app or by a synced calendar, kept
/// for [ToDoDataBase.binDays] days. Restore puts a task back (with its
/// reminders, and in the calendars on the next sync); Delete forever and
/// Empty remove them for good.
class RecentlyDeletedPage extends StatefulWidget {
  final ToDoDataBase db;

  /// Called after tasks were restored, so the list behind can refresh.
  final VoidCallback? onRestored;

  const RecentlyDeletedPage({super.key, required this.db, this.onRestored});

  @override
  State<RecentlyDeletedPage> createState() => _RecentlyDeletedPageState();
}

class _RecentlyDeletedPageState extends State<RecentlyDeletedPage> {
  ToDoDataBase get db => widget.db;
  bool _busy = false;

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(behavior: SnackBarBehavior.floating, content: Text(text)),
      );
  }

  void _changed() {
    widget.onRestored?.call();
    try {
      context.read<DataProvider>().markTasksChanged();
    } catch (_) {
      // No provider above this page (tests).
    }
  }

  Future<void> _restore(List<DeletedTask> entries) async {
    if (_busy || entries.isEmpty) return;
    setState(() => _busy = true);
    var restored = 0;
    try {
      for (final e in entries) {
        final task = await db.restoreFromBin(e.task.id);
        if (task == null) continue;
        restored++;
        // Repeating tasks that missed days while deleted move on to their
        // next occurrence, like they do at launch.
        if (RepeatSeries.catchUp(task)) {
          await db.saveTaskAt(db.toDoList.indexOf(task));
        }
        try {
          await AppStartup.ready;
          await NotificationService.scheduleTaskReminders(task, db);
        } catch (err) {
          debugPrint('Could not schedule reminders of ${task.id}: $err');
        }
      }
      SyncEngine.requestSoon();
      _changed();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    _snack(context.l10n.screensBinRestored(restored));
  }

  Future<bool> _confirm(String title, String body, String action) async {
    final cs = Theme.of(context).colorScheme;
    final ok = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(title),
            content: Text(body),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(ctx.l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(
                  action,
                  style: TextStyle(
                    color: cs.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
    );
    return ok == true;
  }

  Future<void> _deleteForever(DeletedTask e) async {
    final l = context.l10n;
    if (!await _confirm(
      l.screensBinDeleteForeverTitle,
      l.screensBinDeleteForeverBody(e.task.name),
      l.screensBinDelete,
    )) {
      return;
    }
    await db.removeFromBin([e.task.id]);
    if (mounted) setState(() {});
  }

  Future<void> _emptyBin(int count) async {
    final l = context.l10n;
    if (!await _confirm(
      l.screensBinEmptyTitle,
      l.screensBinEmptyBody(count),
      l.screensBinEmpty,
    )) {
      return;
    }
    await db.emptyBin();
    if (mounted) setState(() {});
  }

  static String _ago(AppLocalizations l, DateTime at) {
    final d = DateTime.now().toUtc().difference(at);
    if (d.inMinutes < 1) return l.screensAgoJustNow;
    if (d.inHours < 1) return l.screensAgoMinutes(d.inMinutes);
    if (d.inDays < 1) return l.screensAgoHours(d.inHours);
    if (d.inDays == 1) return l.screensAgoYesterday;
    return l.screensAgoDays(d.inDays);
  }

  static int _daysLeft(DateTime at) {
    final left =
        at.add(const Duration(days: ToDoDataBase.binDays)).difference(
          DateTime.now().toUtc(),
        );
    return (left.inHours / 24).ceil().clamp(0, ToDoDataBase.binDays);
  }

  String _dueText(DeletedTask e) {
    final due = RepeatSeries.dueUtc(e.task);
    if (due == null) return context.l10n.screensNoDate;
    final wall = RepeatSeries.toWall(due);
    final s = db.settings;
    final date = DateTimeUtilsHelper.displayDateFriendly(wall, s);
    final hasTime = e.task.dueTime != null && e.task.dueTime!.isNotEmpty;
    return hasTime
        ? '$date, ${DateTimeUtilsHelper.displayTime(wall, s)}'
        : date;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final cs = Theme.of(context).colorScheme;
    final items = db.deletedTasks;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(
          context.l10n.recentlyDeleted,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: colors.accent,
          ),
        ),
        actions: [
          if (items.isNotEmpty)
            PopupMenuButton<String>(
              key: const ValueKey('bin_menu'),
              enabled: !_busy,
              onSelected: (v) {
                if (v == 'restore') _restore(items);
                if (v == 'empty') _emptyBin(items.length);
              },
              itemBuilder:
                  (_) => [
                    PopupMenuItem(
                      value: 'restore',
                      child: Text(context.l10n.screensBinRestoreAll),
                    ),
                    PopupMenuItem(
                      value: 'empty',
                      child: Text(context.l10n.screensBinEmpty),
                    ),
                  ],
            ),
        ],
      ),
      body:
          items.isEmpty
              ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.delete_outline,
                        size: 56,
                        color: colors.muted,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.l10n.screensBinNothingHere,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.l10n.screensBinEmptyHint(ToDoDataBase.binDays),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.muted),
                      ),
                    ],
                  ),
                ),
              )
              : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                itemCount: items.length + 1,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        context.l10n.screensBinRemovedAfter(
                          ToDoDataBase.binDays,
                        ),
                        style: TextStyle(color: colors.muted, fontSize: 13),
                      ),
                    );
                  }
                  final e = items[i - 1];
                  final left = _daysLeft(e.deletedAt);
                  return Container(
                    key: ValueKey('bin_${e.task.id}'),
                    padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                    decoration: BoxDecoration(
                      border: Border.all(color: colors.outline),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.task.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurface,
                                  decoration:
                                      e.task.completed
                                          ? TextDecoration.lineThrough
                                          : null,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _dueText(e),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: colors.muted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.l10n.screensBinEntryMeta(
                                  e.fromLabel,
                                  _ago(context.l10n, e.deletedAt),
                                  left,
                                ),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          key: ValueKey('restore_${e.task.id}'),
                          onPressed: _busy ? null : () => _restore([e]),
                          child: Text(context.l10n.screensBinRestore),
                        ),
                        IconButton(
                          key: ValueKey('forever_${e.task.id}'),
                          tooltip: context.l10n.screensBinDeleteForever,
                          onPressed: _busy ? null : () => _deleteForever(e),
                          icon: Icon(
                            Icons.delete_forever_outlined,
                            color: cs.error,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
    );
  }
}
