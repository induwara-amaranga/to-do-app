import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:to_do_app/data/database.dart';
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
    _snack(restored == 1 ? 'Task restored.' : '$restored tasks restored.');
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
                child: const Text('Cancel'),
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
    if (!await _confirm(
      'Delete forever?',
      '"${e.task.name}" will be removed for good. This cannot be undone.',
      'Delete',
    )) {
      return;
    }
    await db.removeFromBin([e.task.id]);
    if (mounted) setState(() {});
  }

  Future<void> _emptyBin(int count) async {
    if (!await _confirm(
      'Empty Recently deleted?',
      '$count task${count == 1 ? '' : 's'} will be removed for good. '
          'This cannot be undone.',
      'Empty',
    )) {
      return;
    }
    await db.emptyBin();
    if (mounted) setState(() {});
  }

  static String _ago(DateTime at) {
    final d = DateTime.now().toUtc().difference(at);
    if (d.inMinutes < 1) return 'just now';
    if (d.inHours < 1) return '${d.inMinutes} min ago';
    if (d.inDays < 1) return '${d.inHours} h ago';
    if (d.inDays == 1) return 'yesterday';
    return '${d.inDays} days ago';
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
    if (due == null) return 'No date';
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
          'Recently deleted',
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
                  (_) => const [
                    PopupMenuItem(value: 'restore', child: Text('Restore all')),
                    PopupMenuItem(value: 'empty', child: Text('Empty')),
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
                        'Nothing here',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tasks you delete, here or in a synced calendar, '
                        'stay here for ${ToDoDataBase.binDays} days.',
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
                        'Tasks are removed for good after '
                        '${ToDoDataBase.binDays} days.',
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
                                '${e.fromLabel} ${_ago(e.deletedAt)} · '
                                '$left day${left == 1 ? '' : 's'} left',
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
                          child: const Text('Restore'),
                        ),
                        IconButton(
                          key: ValueKey('forever_${e.task.id}'),
                          tooltip: 'Delete forever',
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
