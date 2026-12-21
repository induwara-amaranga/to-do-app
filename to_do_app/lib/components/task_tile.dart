import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:lottie/lottie.dart';
import 'package:to_do_app/components/create_task_sheet.dart';
import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/models/types.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/utils/date_time_utils.dart';

import 'package:to_do_app/themes/app_colors.dart';

/// What a repeating task's card shows: the rule in words, the next date,
/// missed occurrences and the last few occurrences as dots.
class RepeatInfo {
  final String summary;
  final DateTime? nextLocal;
  final int missed;
  final int streak;
  final List<OccurrenceStatus> recent;

  const RepeatInfo({
    required this.summary,
    required this.nextLocal,
    required this.missed,
    required this.streak,
    required this.recent,
  });

  /// Just the rule, for a row standing for one occurrence of [t].
  static RepeatInfo summaryOf(Task t) => RepeatInfo(
    summary: RepeatSeries.describe(t),
    nextLocal: null,
    missed: 0,
    streak: 0,
    recent: const [],
  );

  /// Null for one-off tasks.
  static RepeatInfo? of(Task t) {
    if (!RepeatSeries.isRepeating(t)) return null;
    final due = RepeatSeries.dueUtc(t);
    return RepeatInfo(
      summary: RepeatSeries.describe(t),
      nextLocal: t.completed || due == null ? null : RepeatSeries.toWall(due),
      missed: RepeatSeries.missedCount(t),
      streak: RepeatSeries.streak(t),
      recent: RepeatSeries.recent(t),
    );
  }
}

class TaskTile extends StatefulWidget {
  final int index;
  final VoidCallback disableCompleted;
  final Function(int, Map<String, dynamic>)? onEdit;
  final bool isStarred;
  final String taskName;
  final bool taskCompleted;
  final Function(int, bool?)? onChanged;
  final Function(int)? deleteFunction;
  final String taskNote;
  final DateTime? dueTime;
  final DateTime? dueDate;
  final String taskCategory;
  final String taskPriority;
  final String repeatType;
  final RepeatInfo? repeatInfo;

  /// The date the edit sheet and Star start from, when the row shows another
  /// date than the task's own (a row for one occurrence of a series).
  final DateTime? editDueDate;
  final DateTime? editDueTime;
  final String? rrule;
  final String source;
  final int remainderAmount;
  final String remainderType;
  final List<String> repeatTypes;
  final List<String> priorityTypes;
  final List<String> remainderTypes;
  final List<String> categoryTypes;
  final List<Map<String, dynamic>>? initialSubtasks;
  final bool playCompletionTone;
  final bool playCompletionAnimation;
  final AppSettings settings;

  /// Menu actions; each item is shown only when its callback is set.
  final VoidCallback? onSplitIntoSteps;
  final VoidCallback? onSaveAsTemplate;

  const TaskTile({
    super.key,
    required this.source,
    required this.disableCompleted,
    required this.initialSubtasks,
    required this.index,
    required this.isStarred,
    required this.onEdit,
    required this.taskName,
    required this.taskCompleted,
    required this.onChanged,
    required this.deleteFunction,
    required this.repeatTypes,
    required this.priorityTypes,
    required this.remainderTypes,
    required this.categoryTypes,
    this.taskNote = "",
    this.dueTime,
    this.dueDate,
    this.taskCategory = "None",
    this.taskPriority = "Low",
    this.repeatType = "daily",
    this.repeatInfo,
    this.editDueDate,
    this.editDueTime,
    this.rrule,
    this.remainderAmount = 0,
    this.remainderType = "minutes",
    this.playCompletionTone = true,
    this.playCompletionAnimation = true,
    this.settings = const AppSettings(),
    this.onSplitIntoSteps,
    this.onSaveAsTemplate,
  });

  @override
  State<TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends State<TaskTile> {
  late bool _completed; // For animation when marking as completed
  bool _removeTile = false;

  // One shared player for every tile. A per-tile `AudioPlayer()` field holds a
  // native audio resource for the tile's whole lifetime, and tiles are created
  // and thrown away constantly as the list scrolls — with no dispose() to
  // release them. Only one completion tone can be audible at a time anyway.
  static final AudioPlayer _audioPlayer = AudioPlayer();
  bool _showStars = false;

  void _playCheckSound() async {
    await _audioPlayer.play(AssetSource('sounds/success.mp3'));
  }

  void _playStarAnimation() {
    setState(() => _showStars = true);
    Future.delayed(
      Duration(seconds: 1),
      // The lazily-built list may dispose this tile within that second.
      () {
        if (mounted) setState(() => _showStars = false);
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _completed = widget.taskCompleted;
  }

  @override
  void didUpdateWidget(covariant TaskTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Tiles are keyed by task identity now, so the same State can outlive a
    // completion toggle made elsewhere (e.g. undo). Re-sync from the task.
    if (oldWidget.taskCompleted != widget.taskCompleted) {
      _completed = widget.taskCompleted;
      _removeTile = false;
    }
  }

  /// Ticking or unticking: show the new state first, then hand it to the
  /// list after the animation so the tile leaves smoothly.
  Future<void> _onCheck(bool? value) async {
    final done = value == true;
    widget.disableCompleted.call();
    setState(() {
      _completed = done;
      _removeTile = true;
    });
    if (done) {
      if (widget.playCompletionTone) _playCheckSound();
      if (widget.playCompletionAnimation) _playStarAnimation();
    }
    await Future.delayed(const Duration(milliseconds: 1000));
    widget.onChanged?.call(widget.index, value);
    widget.disableCompleted.call();
  }

  Color _priorityColor(AppColors colors) {
    switch (widget.taskPriority.toLowerCase()) {
      case 'high':
        return colors.priorityHigh;
      case 'medium':
        return colors.priorityMedium;
      default:
        return colors.priorityLow;
    }
  }

  /// "9:00 AM", "Tomorrow", "12 Jan · 9:00 AM": the due day is left out when
  /// it is today, since the list is already grouped by day.
  String? _dueLabel(AppLocalizations l) {
    final date = widget.dueDate;
    if (date == null) return null;
    final local = DateTimeUtilsHelper.toLocalUsingTz(
      DateTimeUtilsHelper.combineDateAndTime(date, widget.dueTime),
    );
    final now = DateTime.now();
    final diff =
        DateTime(
          local.year,
          local.month,
          local.day,
        ).difference(DateTime(now.year, now.month, now.day)).inDays;
    final day = switch (diff) {
      0 => null,
      1 => l.tomorrow,
      -1 => l.taskListYesterday,
      _ => DateTimeUtilsHelper.displayDayMonth(local, widget.settings),
    };
    final time =
        widget.dueTime != null
            ? DateTimeUtilsHelper.displayTime(local, widget.settings)
            : null;
    if (day != null && time != null) return '$day · $time';
    return day ?? time;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    final due = _dueLabel(l);
    final hasCategory =
        widget.taskCategory.isNotEmpty && widget.taskCategory != 'None';
    final showPriority = const {
      'high',
      'medium',
    }.contains(widget.taskPriority.toLowerCase());
    final subtasks = widget.initialSubtasks ?? const [];
    final doneSubtasks = subtasks.where((s) => s['completed'] == true).length;
    final metaStyle = TextStyle(fontSize: 12.5, color: colors.muted);

    final meta = <Widget>[
      if (due != null) Text(due, style: metaStyle),
      if (hasCategory) Text(taskSheetCategoryLabel(context.l10n, widget.taskCategory), style: metaStyle),
      if (showPriority)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _priorityColor(colors),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              TaskListLabels.priority(l, widget.taskPriority),
              style: metaStyle,
            ),
          ],
        ),
      if (subtasks.isNotEmpty)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.checklist_rounded, size: 13, color: colors.muted),
            const SizedBox(width: 3),
            Text('$doneSubtasks/${subtasks.length}', style: metaStyle),
          ],
        ),
      if (widget.taskNote.isNotEmpty)
        Icon(Icons.notes_rounded, size: 14, color: colors.muted),
    ];

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 400),
      opacity: _removeTile ? 0.4 : 1,
      child: Slidable(
        endActionPane: ActionPane(
          motion: const StretchMotion(),
          children: [
            SlidableAction(
              onPressed: (context) => widget.deleteFunction?.call(widget.index),
              icon: Icons.delete,
              backgroundColor: Colors.red.shade300,
            ),
          ],
        ),
        child: Material(
          color: scheme.surface,
          child: Semantics(
            onLongPressHint: context.l10n.a11yMoreOptions,
            child: InkWell(
              onTap: () => _handleMenuSelection('Edit'),
              onLongPress: _showActions,
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: colors.outline.withValues(alpha: 0.7),
                    ),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // One node for screen readers: the checkbox role with
                        // the task's name and state.
                        MergeSemantics(
                          child: Semantics(
                            label:
                                _completed
                                    ? context.l10n.a11yTaskDone(widget.taskName)
                                    : context.l10n.a11yTaskOpen(
                                      widget.taskName,
                                    ),
                            hint:
                                _completed
                                    ? context.l10n.a11yMarkNotDone
                                    : context.l10n.a11yMarkDone,
                            child: Checkbox(
                              value: _completed,
                              shape: const CircleBorder(),
                              side: BorderSide(
                                color:
                                    showPriority
                                        ? _priorityColor(colors)
                                        : colors.muted,
                                width: 2,
                              ),
                              activeColor: colors.accent,
                              checkColor: colors.onAccent,
                              onChanged: _onCheck,
                            ),
                          ),
                        ),
                        if (_showStars)
                          Positioned(
                            top: -22,
                            left: -22,
                            child: IgnorePointer(
                              child: Lottie.asset(
                                'assets/lottie/Success1.json',
                                width: 100,
                                height: 80,
                                repeat: false,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.taskName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                height: 1.25,
                                color:
                                    _completed
                                        ? colors.muted
                                        : scheme.onSurface,
                                decoration:
                                    _completed
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                              ),
                            ),
                            if (meta.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Wrap(
                                  spacing: 10,
                                  runSpacing: 2,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: meta,
                                ),
                              ),
                            if (widget.repeatInfo != null)
                              _RepeatStrip(
                                info: widget.repeatInfo!,
                                settings: widget.settings,
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (widget.isStarred)
                      Padding(
                        padding: const EdgeInsets.only(top: 12, left: 8),
                        child: Icon(
                          Icons.star_rounded,
                          size: 20,
                          color: colors.accent,
                          semanticLabel: context.l10n.a11yStarred,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Long-press: the actions that used to sit behind the ⋮ button.
  void _showActions() {
    showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder:
          (sheetContext) => SafeArea(
            // Scrolls on short screens (landscape) instead of overflowing.
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                    child: Text(
                      widget.taskName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(sheetContext).textTheme.titleMedium,
                    ),
                  ),
                  ListTile(
                    leading: Icon(
                      widget.isStarred
                          ? Icons.star_outline_rounded
                          : Icons.star_rounded,
                    ),
                    title: Text(
                      widget.isStarred
                          ? context.l10n.unstar
                          : context.l10n.star,
                    ),
                    onTap: () => Navigator.pop(sheetContext, 'Star'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.edit_outlined),
                    title: Text(context.l10n.edit),
                    onTap: () => Navigator.pop(sheetContext, 'Edit'),
                  ),
                  if (widget.onSplitIntoSteps != null)
                    ListTile(
                      leading: const Icon(Icons.call_split_rounded),
                      title: Text(context.l10n.splitIntoSteps),
                      onTap: () => Navigator.pop(sheetContext, 'Split'),
                    ),
                  if (widget.onSaveAsTemplate != null)
                    ListTile(
                      leading: const Icon(Icons.bookmark_add_outlined),
                      title: Text(context.l10n.saveAsTemplate),
                      onTap: () => Navigator.pop(sheetContext, 'Template'),
                    ),
                  if (widget.deleteFunction != null)
                    ListTile(
                      leading: Icon(
                        Icons.delete_outline,
                        color: Colors.red.shade400,
                      ),
                      title: Text(
                        MaterialLocalizations.of(context).deleteButtonTooltip,
                        style: TextStyle(color: Colors.red.shade400),
                      ),
                      onTap: () => Navigator.pop(sheetContext, 'Delete'),
                    ),
                ],
              ),
            ),
          ),
    ).then((value) {
      if (value == null || !mounted) return;
      if (value == 'Delete') return widget.deleteFunction?.call(widget.index);
      _handleMenuSelection(value);
    });
  }

  void _handleMenuSelection(String value) {
    if (value == 'Split') return widget.onSplitIntoSteps?.call();
    if (value == 'Template') return widget.onSaveAsTemplate?.call();
    if (value == "Star") {
      widget.onEdit?.call(widget.index, {
        'isStarred': (!widget.isStarred).toString(),
        'taskName': widget.taskName,
        'taskNote': widget.taskNote,
        'dueDate': DateTimeUtilsHelper.formatDate(
          widget.editDueDate ?? widget.dueDate,
        ),
        'dueTime': DateTimeUtilsHelper.formatTime(
          widget.editDueDate != null ? widget.editDueTime : widget.dueTime,
        ),
        'taskCategory': widget.taskCategory,
        'taskPriority': widget.taskPriority,
        'repeatType': widget.repeatType,
        'remainderAmount': widget.remainderAmount,
        'remainderType': widget.remainderType,
        'createdAt': DateTime.now().toString(),
        'subTasks': widget.initialSubtasks ?? [],
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            !widget.isStarred
                ? context.l10n.taskListStarred(widget.taskName)
                : context.l10n.taskListUnstarred(widget.taskName),
          ),
        ),
      );
    } else if (value == "Edit") {
      showModalBottomSheet(
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        backgroundColor: Colors.transparent,
        context: context,
        builder:
            (context) => CreateTaskSheet(
              isStarred: widget.isStarred,
              taskName: widget.taskName,
              taskNote: widget.taskNote,
              initialSubtasks: widget.initialSubtasks ?? [],
              buttonText: context.l10n.saveChanges,

              initialCategory: widget.taskCategory,
              initialPriority: widget.taskPriority,
              initialRepeatType: widget.repeatType,
              initialRrule: widget.rrule,
              initialRemainderAmount: widget.remainderAmount,
              initialRemainderType: widget.remainderType,
              initialDueDate: widget.editDueDate ?? widget.dueDate,
              initialDueTime:
                  widget.editDueDate != null
                      ? widget.editDueTime
                      : widget.dueTime,

              onSave: (taskDetails) {
                if (widget.onEdit != null) {
                  widget.onEdit!(widget.index, taskDetails);
                }
              },
              repeatTypes: widget.repeatTypes,
              priorityTypes: widget.priorityTypes,
              remainderTypes: widget.remainderTypes,
              categoryTypes: widget.categoryTypes,
            ),
      );
    }
  }
}

/// The strip under a repeating task's name: one card per series instead of
/// a stack of copies.
class _RepeatStrip extends StatelessWidget {
  final RepeatInfo info;
  final AppSettings settings;
  const _RepeatStrip({required this.info, required this.settings});

  String _nextLabel(AppLocalizations l, DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = day.difference(today).inDays;
    if (diff == 0) return l.today;
    if (diff == 1) return l.tomorrow;
    return DateTimeUtilsHelper.displayDayMonth(d, settings);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    Widget chip(String text, {Color? bg, Color? fg, IconData? icon}) =>
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: bg ?? scheme.surface.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 12, color: fg ?? colors.accent),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  text,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: fg ?? scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          chip(info.summary, icon: Icons.repeat, fg: colors.accent),
          if (info.nextLocal != null)
            chip(l.taskListNext(_nextLabel(l, info.nextLocal!))),
          if (info.missed > 0)
            chip(
              l.taskListMissedCount(info.missed),
              bg: Colors.red.withValues(alpha: 0.15),
              fg: Colors.red.shade400,
            ),
          if (info.recent.isNotEmpty)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final st in info.recent)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(right: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: switch (st) {
                        OccurrenceStatus.done => Colors.green.shade500,
                        OccurrenceStatus.missed => Colors.red.shade300,
                        OccurrenceStatus.pending => Colors.transparent,
                      },
                      border: Border.all(
                        color:
                            st == OccurrenceStatus.pending
                                ? colors.muted
                                : Colors.transparent,
                      ),
                    ),
                  ),
                if (info.streak > 1) ...[
                  const SizedBox(width: 4),
                  Text(
                    l.taskListStreak(info.streak),
                    style: TextStyle(fontSize: 11, color: colors.muted),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
