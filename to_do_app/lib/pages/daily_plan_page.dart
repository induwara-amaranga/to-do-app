import 'dart:async';

import 'package:flutter/material.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:intl/intl.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/daily_plan_service.dart';
import 'package:to_do_app/services/notification_service.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/themes/app_colors.dart';
import 'package:to_do_app/utils/date_time_utils.dart';
import 'package:to_do_app/utils/task_days.dart';

/// The morning plan: today's tasks, what is overdue and a few suggestions,
/// each one tap from "do today" or "move". Opened by the morning plan
/// notification and from the drawer.
class DailyPlanPage extends StatefulWidget {
  final ToDoDataBase db;

  /// Ticks a task off the way the task list does (repeating tasks roll
  /// forward). Null hides the checkboxes.
  final Future<void> Function(Task task)? onComplete;

  const DailyPlanPage({super.key, required this.db, this.onComplete});

  @override
  State<DailyPlanPage> createState() => _DailyPlanPageState();
}

class _DailyPlanPageState extends State<DailyPlanPage> {
  ToDoDataBase get db => widget.db;

  /// After a task moved: its reminders follow and calendars catch up. Not
  /// awaited, so the screen updates at once.
  void _afterMove(Task task) {
    setState(() {});
    SyncEngine.requestSoon();
    unawaited(NotificationService.scheduleTaskReminders(task, db));
  }

  Future<void> _doToday(Task task) async {
    if (await DailyPlanService.doToday(db, task)) {
      _afterMove(task);
      if (!mounted) return;
      _snack(context.l10n.taskEditPlanOnToday(task.name));
    }
  }

  Future<void> _moveAllOverdue(List<Task> tasks) async {
    for (final t in tasks) {
      await DailyPlanService.doToday(db, t);
      _afterMove(t);
    }
    if (!mounted) return;
    _snack(context.l10n.taskEditPlanMovedToToday(tasks.length));
  }

  Future<void> _move(Task task) async {
    final today = TaskDays.today();
    final choice = await showModalBottomSheet<DateTime>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(context.l10n.moveTask(task.name),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            for (final (label, days) in [
              (context.l10n.tomorrow, 1),
              (context.l10n.inTwoDays, 2),
              (context.l10n.nextWeek, 7),
            ])
              ListTile(
                leading: const Icon(Icons.event_outlined),
                title: Text(label),
                trailing: Text(_shortDate(today.add(Duration(days: days)))),
                onTap: () => Navigator.pop(ctx, today.add(Duration(days: days))),
              ),
            ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: Text(context.l10n.pickDate),
              onTap: () async {
                final picked = await showDatePicker(
                  context: ctx,
                  initialDate: today.add(const Duration(days: 1)),
                  firstDate: today,
                  lastDate: today.add(const Duration(days: 365 * 3)),
                );
                if (ctx.mounted) Navigator.pop(ctx, picked);
              },
            ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (await DailyPlanService.moveTo(db, task, choice)) {
      _afterMove(task);
      if (!mounted) return;
      _snack(context.l10n.taskEditPlanMovedTo(task.name, _shortDate(choice)));
    }
  }

  Future<void> _complete(Task task) async {
    await widget.onComplete?.call(task);
    if (mounted) setState(() {});
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));
  }

  /// "Wed, 7 Jan" in the app language.
  static String _shortDate(DateTime d) =>
      localizedDate(d, 'EEE, d MMM', DateFormat.MMMEd);

  String _when(Task t) {
    final l = context.l10n;
    final due = RepeatSeries.dueUtc(t);
    final day = TaskDays.dueDay(t);
    if (day == null) return l.taskEditPlanNoDate;
    final hasTime = t.dueTime != null && t.dueTime!.isNotEmpty && due != null;
    final today = TaskDays.today();
    final dayText = day == today
        ? l.today
        : day == today.add(const Duration(days: 1))
            ? l.tomorrow
            : DateTimeUtilsHelper.displayDateFriendly(day, db.settings);
    if (!hasTime) return dayText;
    return '$dayText · ${DateTimeUtilsHelper.displayTime(RepeatSeries.toWall(due), db.settings)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final cs = Theme.of(context).colorScheme;
    final plan = DailyPlanService.build(db.toDoList);
    final hour = DateTime.now().hour;
    final l = context.l10n;
    final greeting = hour < 12
        ? l.taskEditGoodMorning
        : hour < 18
            ? l.taskEditGoodAfternoon
            : l.taskEditGoodEvening;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(
          l.todaysPlan,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: colors.accent,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(
            greeting,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontWeight: FontWeight.w800,
              fontSize: 24,
              color: cs.onSurface,
            ),
          ),
          Text(
            localizedDate(TaskDays.today(), 'EEEE, d MMMM', DateFormat.MMMMEEEEd),
            style: TextStyle(color: colors.muted),
          ),
          const SizedBox(height: 20),
          if (plan.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(Icons.wb_sunny_outlined, size: 56, color: colors.muted),
                  const SizedBox(height: 12),
                  Text(context.l10n.nothingPlanned,
                      style: TextStyle(color: colors.muted)),
                ],
              ),
            ),
          if (plan.today.isNotEmpty) ...[
            _SectionTitle(context.l10n.today, plan.today.length),
            for (final t in plan.today)
              _PlanTile(
                key: ValueKey('today_${t.id}'),
                task: t,
                when: _when(t),
                onComplete: widget.onComplete == null ? null : () => _complete(t),
                onMove: RepeatSeries.isRepeating(t) ? null : () => _move(t),
              ),
            const SizedBox(height: 16),
          ],
          if (plan.overdue.isNotEmpty) ...[
            _SectionTitle(
              context.l10n.widgetOverdue,
              plan.overdue.length,
              action: TextButton(
                key: const ValueKey('plan_move_all_overdue'),
                onPressed: () => _moveAllOverdue(plan.overdue),
                child: Text(context.l10n.allToToday),
              ),
            ),
            for (final t in plan.overdue)
              _PlanTile(
                key: ValueKey('overdue_${t.id}'),
                task: t,
                when: _when(t),
                warn: true,
                onDoToday: () => _doToday(t),
                onMove: () => _move(t),
              ),
            const SizedBox(height: 16),
          ],
          if (plan.suggested.isNotEmpty) ...[
            _SectionTitle(l.taskEditPlanSuggested, plan.suggested.length),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l.taskEditPlanSuggestedHint,
                style: TextStyle(color: colors.muted, fontSize: 13),
              ),
            ),
            for (final t in plan.suggested)
              _PlanTile(
                key: ValueKey('suggested_${t.id}'),
                task: t,
                when: _when(t),
                onDoToday: () => _doToday(t),
                onMove: () => _move(t),
              ),
          ],
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final int count;
  final Widget? action;
  const _SectionTitle(this.title, this.count, {this.action});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Text(
          title,
          style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 17),
        ),
        const SizedBox(width: 8),
        Text('$count', style: TextStyle(color: context.appColors.accent, fontWeight: FontWeight.w700)),
        const Spacer(),
        if (action != null) action!,
      ],
    ),
  );
}

class _PlanTile extends StatelessWidget {
  final Task task;
  final String when;
  final bool warn;
  final VoidCallback? onComplete;
  final VoidCallback? onDoToday;
  final VoidCallback? onMove;

  const _PlanTile({
    super.key,
    required this.task,
    required this.when,
    this.warn = false,
    this.onComplete,
    this.onDoToday,
    this.onMove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(4, 6, 6, 6),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (onComplete != null)
            Checkbox(value: task.completed, onChanged: (_) => onComplete!())
          else
            const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                  when,
                  style: TextStyle(
                    fontSize: 12,
                    color: warn ? const Color(0xFFE5484D) : colors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (task.isStarred) Icon(Icons.star, size: 18, color: colors.accent),
          if (onDoToday != null)
            TextButton(onPressed: onDoToday, child: Text(context.l10n.doToday)),
          if (onMove != null)
            IconButton(
              tooltip: context.l10n.move,
              icon: const Icon(Icons.event_repeat_outlined),
              onPressed: onMove,
            ),
        ],
      ),
    );
  }
}
