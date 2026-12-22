import 'package:to_do_app/components/repeat_rule_sheet.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:to_do_app/components/ai_generation_button.dart';
import 'package:to_do_app/components/app_toggle.dart';
import 'package:to_do_app/components/create_subtask_dialog.dart';
import 'package:to_do_app/components/edit_subtask_dialog.dart';
import 'package:to_do_app/components/form_controls.dart';
import 'package:intl/intl.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/services/clipboard_task.dart';
import 'package:to_do_app/services/quick_add_parser.dart';
import 'package:to_do_app/components/template_picker.dart';
import 'package:to_do_app/models/task_template.dart';
import 'package:to_do_app/themes/app_colors.dart';
import 'package:to_do_app/utils/date_time_utils.dart';

class CreateTaskSheet extends StatefulWidget {
  final String buttonText;
  final bool isStarred;
  final String taskName;
  final String taskNote;
  final ValueChanged<Map<String, dynamic>>? onSave;
  final List<String> repeatTypes;
  final List<String> priorityTypes;
  final List<String> remainderTypes;
  final List<String> categoryTypes;
  final List<Map<String, dynamic>>? initialSubtasks;

  // only hold initial values here (immutable config)
  final DateTime? initialDueDate;
  final DateTime? initialDueTime;
  final String initialCategory;
  final String initialPriority;
  final String initialRepeatType;

  /// The task's full repeat rule, when it has one the simple choices can't
  /// express ("every 2 weeks on Mon and Thu").
  final String? initialRrule;
  final int initialRemainderAmount;
  final String initialRemainderType;
  final String firstDayOfWeek;

  /// Saved templates for "From template" (new tasks only); null hides it.
  final List<TaskTemplate> Function()? loadTemplates;
  final void Function(String id)? onDeleteTemplate;

  const CreateTaskSheet({
    super.key,
    required this.isStarred,
    this.buttonText = "Create Task",
    this.initialDueDate,
    this.initialDueTime,
    this.initialCategory = "None",
    this.initialPriority = "Low",
    this.initialRepeatType = "none",
    this.initialRrule,
    this.initialRemainderAmount = 0,
    this.initialRemainderType = "minutes",
    this.firstDayOfWeek = "System Default",
    this.loadTemplates,
    this.onDeleteTemplate,
    required this.taskName,
    required this.taskNote,
    required this.initialSubtasks,
    required this.onSave,
    required this.repeatTypes,
    required this.priorityTypes,
    required this.remainderTypes,
    required this.categoryTypes,
  });

  @override
  State<CreateTaskSheet> createState() => _CreateTaskSheetState();
}

class _CreateTaskSheetState extends State<CreateTaskSheet> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime? _selectedDueDate;
  DateTime? _selectedDueTime;
  late String _selectedCategory;
  late String _selectedPriority;
  late String _selectedRepeatType;
  String? _customRrule;
  static const _custom = 'custom';
  late String _selectedRemainderType;
  late List<Map<String, dynamic>> _addedSubtasks = [];
  bool _isStarred = false;
  late TextEditingController taskNameController;
  late TextEditingController taskNoteController;
  late TextEditingController reminderAmountController;

  @override
  void initState() {
    super.initState();
    _selectedDueDate = widget.initialDueDate;
    _selectedDueTime = widget.initialDueTime;
    _selectedCategory = widget.initialCategory;
    _selectedPriority = widget.initialPriority;
    _selectedRepeatType = widget.initialRepeatType;
    final rule = RRule.tryParse(widget.initialRrule);
    if (rule != null &&
        rule.toString() != RRule.fromRepeatType(rule.repeatType).toString()) {
      _customRrule = rule.toString();
      _selectedRepeatType = _custom;
    }
    _selectedRemainderType = widget.initialRemainderType;
    _addedSubtasks = widget.initialSubtasks ?? [];
    taskNameController = TextEditingController(text: widget.taskName);
    taskNoteController = TextEditingController(text: widget.taskNote);
    reminderAmountController = TextEditingController(
      text: widget.initialRemainderAmount.toString(),
    );
    if (widget.initialDueDate != null) {
      // Editing existing task: stored UTC values → local for display
      _selectedDueTime ??= DateTimeUtilsHelper.toUtcUsingLocal(
        DateTime(1970, 1, 1, 23, 59),
      );
      final combinedTime = DateTimeUtilsHelper.combineDateAndTime(
        _selectedDueDate,
        _selectedDueTime,
      );
      final localTime = DateTimeUtilsHelper.toLocalUsingTz(combinedTime);
      _selectedDueDate = localTime;
      _selectedDueTime = localTime;
    } else {
      // New task: use device local time directly — no UTC conversion needed
      _selectedDueDate = DateTime.now();
      _selectedDueTime = DateTime(1970, 1, 1, 23, 59);
    }
    _isStarred = widget.isStarred;
    // Quick add: typing "Gym every Mon 7pm" offers to fill in the fields.
    if (_isNewTask) taskNameController.addListener(_onNameChanged);
  }

  // ── Templates ─────────────────────────────────────────────────────────────

  Future<void> _pickTemplate() async {
    final load = widget.loadTemplates;
    if (load == null) return;
    final t = await showTemplatePicker(
      context,
      load: load,
      onDelete: widget.onDeleteTemplate ?? (_) {},
    );
    if (t == null || !mounted) return;
    _applyTemplate(t);
  }

  /// Fills everything but the due date from [t].
  void _applyTemplate(TaskTemplate t) {
    setState(() {
      taskNameController.text = t.taskName;
      taskNoteController.text = t.note;
      if (widget.categoryTypes.contains(t.category)) _selectedCategory = t.category;
      if (widget.priorityTypes.contains(t.priority)) _selectedPriority = t.priority;
      if (t.reminderAmount >= 0 && widget.remainderTypes.contains(t.reminderType)) {
        reminderAmountController.text = t.reminderAmount.toString();
        _selectedRemainderType = t.reminderType;
      }
      final rule = RRule.tryParse(t.rrule);
      if (rule != null &&
          rule.toString() != RRule.fromRepeatType(rule.repeatType).toString()) {
        _selectedRepeatType = _custom;
        _customRrule = rule.toString();
      } else if (widget.repeatTypes.contains(t.repeatType)) {
        _selectedRepeatType = t.repeatType;
        _customRrule = null;
      }
      _addedSubtasks = [
        for (final s in t.subtasks)
          {'name': s, 'dueDate': null, 'dueTime': null, 'completed': false},
      ];
      _quickAdd = null;
    });
  }

  // ── Quick add ─────────────────────────────────────────────────────────────

  /// Callers pass "Add Task" (or its translation) for a new task.
  bool get _isNewTask =>
      widget.buttonText == "Add Task" ||
      widget.buttonText == AppStrings.current.addTaskButton;

  /// The button text in the app language; callers may still pass the
  /// English defaults.
  String _buttonLabel(AppLocalizations l) => switch (widget.buttonText) {
    "Add Task" => l.addTaskButton,
    "Create Task" => l.taskEditCreateTaskButton,
    "Save changes" || "Save Changes" => l.saveChanges,
    _ => widget.buttonText,
  };
  QuickAddResult? _quickAdd;

  void _onNameChanged() {
    final r = QuickAddParser.parse(taskNameController.text);
    final next = r.understood && r.title.isNotEmpty ? r : null;
    if (next?.toString() != _quickAdd?.toString()) {
      setState(() => _quickAdd = next);
    }
  }

  /// Fills the name, date, time and repeat from what quick add understood.
  void _applyQuickAdd() {
    final r = _quickAdd;
    if (r == null) return;
    setState(() {
      taskNameController.text = r.title;
      if (r.date != null) _selectedDueDate = r.date;
      if (r.hour != null) {
        _selectedDueTime = DateTime(1970, 1, 1, r.hour!, r.minute ?? 0);
      }
      final rule = r.rule;
      if (rule != null) {
        final simple = RRule.fromRepeatType(rule.repeatType);
        if (simple.toString() == rule.toString() &&
            widget.repeatTypes.contains(rule.repeatType)) {
          _selectedRepeatType = rule.repeatType;
          _customRrule = null;
        } else {
          _selectedRepeatType = _custom;
          _customRrule = rule.toString();
        }
      }
      _quickAdd = null;
    });
  }

  String _describeQuickAdd(QuickAddResult r) {
    final parts = <String>[];
    if (r.date != null) {
      parts.add(localizedDate(r.date!, 'EEE, d MMM', DateFormat.MMMEd));
    }
    if (r.hour != null) {
      parts.add(
        TimeOfDay(hour: r.hour!, minute: r.minute ?? 0).format(context),
      );
    }
    final rule = r.rule;
    if (rule != null) {
      final start = r.date ?? DateTime.now();
      parts.add(
        rule.describe(
          DateTime(start.year, start.month, start.day, r.hour ?? 9, r.minute ?? 0),
          context.l10n,
        ),
      );
    }
    return parts.join(' · ');
  }

  Widget _buildQuickAddChip() {
    final r = _quickAdd;
    if (r == null) return const SizedBox.shrink();
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Material(
        color: colors.accentSoft,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: const ValueKey('quick_add_apply'),
          borderRadius: BorderRadius.circular(12),
          onTap: _applyQuickAdd,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            child: Row(
              children: [
                Icon(Icons.bolt_rounded, size: 20, color: colors.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        _describeQuickAdd(r),
                        style: TextStyle(fontSize: 12, color: colors.accent),
                      ),
                    ],
                  ),
                ),
                TextButton(onPressed: _applyQuickAdd, child: Text(context.l10n.taskEditApply)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    taskNameController.dispose();
    taskNoteController.dispose();
    reminderAmountController.dispose();
    super.dispose();
  }

  // ── AI result → form fields ───────────────────────────────────────────────

  /// What the AI leaves out keeps the form's current values.
  AppSettings _aiDefaults() => AppSettings(
    defaultCategory: _selectedCategory,
    reminderTime: reminderAmountController.text,
    reminderType: _selectedRemainderType,
  );

  /// Fills the form from the AI button's result: the same clean task map
  /// the "AI add" widget saves (stored UTC date and time, known category,
  /// priority and repeat, subtasks as plain names).
  void _applyAiResult(ClipboardTaskResult result) {
    final d = result.details;
    setState(() {
      taskNameController.text = d['taskName'] as String? ?? '';
      final note = d['taskNote'] as String? ?? '';
      if (note.isNotEmpty) taskNoteController.text = note;

      final date = d['dueDate'] as String?;
      final time = d['dueTime'] as String?;
      if (date != null && time != null) {
        final local = DateTimeUtilsHelper.toLocalUsingTz(
          DateTimeUtilsHelper.utcDatetimeFromStrings(date, time),
        );
        _selectedDueDate = DateTime(local.year, local.month, local.day);
        // 23:59 is what "no time" is saved as.
        _selectedDueTime =
            local.hour == 23 && local.minute == 59
                ? null
                : DateTime(1970, 1, 1, local.hour, local.minute);
      }

      _isStarred = d['isStarred'] == 'true' || _isStarred;
      final category = d['taskCategory'] as String?;
      if (category != null && widget.categoryTypes.contains(category)) {
        _selectedCategory = category;
      }
      final priority = d['taskPriority'] as String?;
      if (priority != null && widget.priorityTypes.contains(priority)) {
        _selectedPriority = priority;
      }
      final rule = RRule.tryParse(d['rrule'] as String?);
      final repeat = d['repeatType'] as String? ?? 'none';
      if (rule != null &&
          rule.toString() != RRule.fromRepeatType(rule.repeatType).toString()) {
        _selectedRepeatType = _custom;
        _customRrule = rule.toString();
      } else if (widget.repeatTypes.contains(rule?.repeatType ?? repeat)) {
        _selectedRepeatType = rule?.repeatType ?? repeat;
        _customRrule = null;
      }

      final amount = d['remainderAmount'];
      if (amount is int) reminderAmountController.text = amount.toString();
      final reminderType = d['remainderType'] as String?;
      if (reminderType != null && widget.remainderTypes.contains(reminderType)) {
        _selectedRemainderType = reminderType;
      }

      final subtasks = d['subTasks'];
      if (subtasks is List) {
        for (final s in subtasks.whereType<Map>()) {
          _addedSubtasks.add({
            'name': s['name'].toString(),
            'dueDate': null,
            'dueTime': null,
            'completed': false,
          });
        }
      }
      _quickAdd = null;
    });
  }

  Future<void> _pickTime() async {
    // If no time selected yet, default to now
    final initialTime =
        _selectedDueTime != null
            ? TimeOfDay(
              hour: _selectedDueTime!.hour,
              minute: _selectedDueTime!.minute,
            )
            : TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (picked != null) {
      setState(() {
        final now = DateTime.now();
        _selectedDueTime = DateTime(
          now.year,
          now.month,
          now.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  /// The first occurrence as shown in the sheet (local time).
  DateTime _repeatStart() {
    final d = _selectedDueDate ?? DateTime.now();
    final t = _selectedDueTime ?? DateTime(1970, 1, 1, 9);
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  void _save() {
    final combined = DateTimeUtilsHelper.combineDateAndTime(
      _selectedDueDate,
      _selectedDueTime,
    );
    final utcTime = DateTimeUtilsHelper.toUtcUsingLocal(combined);

    final taskData = {
      'createdAt': DateTime.now().toUtc().toString(),
      'isStarred': _isStarred.toString(),
      'taskName': taskNameController.text,
      'taskNote': taskNoteController.text,
      'dueDate': DateTimeUtilsHelper.formatDate(utcTime),
      'dueTime': DateTimeUtilsHelper.formatTime(utcTime),
      'taskCategory': _selectedCategory,
      'taskPriority': _selectedPriority,
      'repeatType':
          _selectedRepeatType == _custom
              ? (RRule.tryParse(_customRrule)?.repeatType ?? 'none')
              : _selectedRepeatType,
      // The full rule; for the simple choices it follows from repeatType.
      'rrule': _selectedRepeatType == _custom ? _customRrule : null,
      'remainderAmount': int.tryParse(reminderAmountController.text) ?? 0,
      'remainderType': _selectedRemainderType,
      'subTasks': _addedSubtasks,
    };

    widget.onSave?.call(taskData);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pop();
    });
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final l = context.l10n;

    return makeDismissible(
      context: context,
      child: DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        builder:
            (_, controller) => Container(
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      controller: controller,
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                      children: [
                        // --- drag handle ---
                        Center(
                          child: Container(
                            height: 4,
                            width: 40,
                            decoration: BoxDecoration(
                              color: colors.trackOff,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // --- title ---
                        Text(
                          _isNewTask ? l.taskEditTitleNew : l.taskEditTitleEdit,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: cs.onSurface,
                          ),
                        ),
                        // Always offered for a new task: with no templates
                        // the picker explains how to save one.
                        if (_isNewTask && widget.loadTemplates != null)
                          Center(
                            child: TextButton.icon(
                              key: const ValueKey('from_template'),
                              onPressed: _pickTemplate,
                              icon: const Icon(Icons.bookmark_outline, size: 18),
                              label: Text(l.taskEditFromTemplate),
                            ),
                          ),
                        const SizedBox(height: 20),

                        // --- task name + AI ---
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: _LabeledField(
                                controller: taskNameController,
                                label: l.taskEditNameLabel,
                                hint: l.taskEditNameHint,
                                autofocus: true,
                              ),
                            ),
                            const SizedBox(width: 10),
                            AiGenerationButton(
                              goal: taskNameController,
                              categories: widget.categoryTypes,
                              settings: _aiDefaults,
                              onResult: _applyAiResult,
                            ),
                          ],
                        ),
                        _buildQuickAddChip(),
                        const SizedBox(height: 20),

                        // --- task note ---
                        _LabeledField(
                          controller: taskNoteController,
                          label: l.taskEditNoteLabel,
                          hint: l.taskEditNoteHint,
                        ),
                        const SizedBox(height: 20),

                        _buildSubtasks(),
                        const SizedBox(height: 20),

                        _buildDueDate(),
                        const SizedBox(height: 20),

                        _buildOptionsCard(),
                        const SizedBox(height: 20),

                        _buildPriority(),
                        const SizedBox(height: 20),

                        _buildCategory(),
                      ],
                    ),
                  ),
                  // --- save button (pinned) ---
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      8,
                      20,
                      16 + MediaQuery.of(context).padding.bottom,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.appColors.accent,
                          foregroundColor: context.appColors.onAccent,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        child: Text(_buttonLabel(l)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
      ),
    );
  }

  // ── Sections ──────────────────────────────────────────────────────────────

  Widget _buildSubtasks() {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(context.l10n.taskEditSubtasks, count: _addedSubtasks.length),
        const SizedBox(height: 8),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: _addedSubtasks.length,
          onReorder: (oldIndex, newIndex) {
            setState(() {
              if (newIndex > oldIndex) newIndex -= 1;
              final item = _addedSubtasks.removeAt(oldIndex);
              _addedSubtasks.insert(newIndex, item);
            });
          },
          itemBuilder: (context, index) {
            final sub = _addedSubtasks[index];
            final bool done = sub['completed'] == true;
            return GestureDetector(
              key: ValueKey(sub['name'] + index.toString()), // for reorder
              onTap: () => _showEditSubTaskDialog(context, index),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.fromLTRB(10, 10, 6, 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    ReorderableDragStartListener(
                      index: index,
                      child: Icon(
                        Icons.drag_handle,
                        size: 22,
                        color: colors.muted,
                      ),
                    ),
                    const SizedBox(width: 10),
                    _CheckSquare(
                      checked: done,
                      onTap:
                          () => setState(
                            () => _addedSubtasks[index]['completed'] = !done,
                          ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sub['name'],
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context).colorScheme.onSurface,
                              decoration:
                                  done
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            _subtaskWhen(sub),
                            style: TextStyle(fontSize: 12, color: colors.muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                      icon: Icon(Icons.delete, size: 22, color: colors.muted),
                      visualDensity: VisualDensity.compact,
                      onPressed:
                          () => setState(() => _addedSubtasks.removeAt(index)),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        InkWell(
          onTap: () => _showAddSubTaskDialog(context),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, size: 20, color: context.appColors.accent),
                SizedBox(width: 6),
                Text(
                  context.l10n.taskEditAddSubtask,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: context.appColors.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDueDate() {
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(context.l10n.taskEditDueDate),
        const SizedBox(height: 8),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.outline),
          ),
          child: TableCalendar(
            startingDayOfWeek: DateTimeUtilsHelper.startingDayOfWeekFromSetting(
              widget.firstDayOfWeek,
            ),
            focusedDay: _selectedDueDate ?? DateTime.now(),
            firstDay: DateTime.utc(1969, 1, 1),
            lastDay: DateTime.utc(2100, 1, 1),
            rowHeight: 46,
            daysOfWeekHeight: 28,
            selectedDayPredicate: (day) => isSameDay(day, _selectedDueDate),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() => _selectedDueDate = selectedDay);
            },
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            calendarFormat: _calendarFormat,
            // Month and day names follow the app language by themselves
            // (DateFormat without a locale); these are the format button's.
            availableCalendarFormats: {
              CalendarFormat.month: context.l10n.taskEditCalendarMonth,
              CalendarFormat.twoWeeks: context.l10n.taskEditCalendarTwoWeeks,
              CalendarFormat.week: context.l10n.taskEditCalendarWeek,
            },
            headerStyle: HeaderStyle(
              titleCentered: true,
              titleTextStyle: TextStyle(fontSize: 18, color: cs.onSurface),
              headerPadding: const EdgeInsets.symmetric(vertical: 12),
              formatButtonPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 4,
              ),
              formatButtonTextStyle: TextStyle(
                fontSize: 12,
                color: colors.muted,
              ),
              formatButtonDecoration: BoxDecoration(
                border: Border.all(color: colors.muted),
                borderRadius: BorderRadius.circular(12),
              ),
              leftChevronIcon: Icon(
                Icons.chevron_left,
                size: 28,
                color: cs.onSurface,
              ),
              rightChevronIcon: Icon(
                Icons.chevron_right,
                size: 28,
                color: cs.onSurface,
              ),
            ),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: TextStyle(fontSize: 12, color: colors.muted),
              weekendStyle: TextStyle(fontSize: 12, color: colors.muted),
            ),
            calendarStyle: CalendarStyle(
              cellMargin: const EdgeInsets.all(5),
              defaultTextStyle: TextStyle(fontSize: 15, color: cs.onSurface),
              weekendTextStyle: TextStyle(fontSize: 15, color: cs.onSurface),
              outsideTextStyle: TextStyle(
                fontSize: 15,
                color: cs.onSurface.withValues(alpha: 0.5),
              ),
              todayDecoration: BoxDecoration(
                color: cs.tertiary,
                shape: BoxShape.circle,
              ),
              todayTextStyle: const TextStyle(
                fontSize: 15,
                color: Colors.white,
              ),
              selectedDecoration: BoxDecoration(
                color: context.appColors.accent,
                shape: BoxShape.circle,
              ),
              selectedTextStyle: TextStyle(
                fontSize: 15,
                color: context.appColors.onAccent,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionsCard() {
    final colors = context.appColors;
    final l = context.l10n;
    final rows = <Widget>[
      OptionRow(
        icon: Icons.schedule,
        label: l.taskEditSetTime,
        onTap: _pickTime,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _selectedDueTime != null
                  ? TimeOfDay.fromDateTime(_selectedDueTime!).format(context)
                  : '',
              style: TextStyle(fontSize: 15, color: colors.muted),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, size: 20, color: colors.muted),
          ],
        ),
      ),
      OptionRow(
        icon: Icons.star,
        label: l.taskEditStarTask,
        trailing: AppToggle(
          value: _isStarred,
          onChanged: (value) {
            setState(() => _isStarred = value);
          },
        ),
      ),
      OptionRow(
        icon: Icons.notifications,
        label: l.taskEditRemindBefore,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colors.outline),
              ),
              child: TextField(
                // A tap anywhere else (a chip, a button) hides the keyboard.
                onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                controller: reminderAmountController,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            const SizedBox(width: 8),
            _LabeledDropChip(
              value: _selectedRemainderType,
              options: widget.remainderTypes,
              labelOf: (v) => taskSheetReminderTypeLabel(l, v),
              onChanged: (v) => setState(() => _selectedRemainderType = v),
            ),
          ],
        ),
      ),
      OptionRow(
        icon: Icons.repeat,
        label: l.taskEditRepeat,
        trailing: _LabeledDropChip(
          value: _selectedRepeatType,
          labelOf: (v) => repeatTypeLabel(v, l),
          options: [
            ...widget.repeatTypes.where((t) => t != _custom),
            _custom,
          ],
          onChanged: (v) async {
            if (v != _custom) {
              setState(() => _selectedRepeatType = v);
              return;
            }
            final picked = await RepeatRuleSheet.show(
              context,
              start: _repeatStart(),
              initialRule: _customRrule,
            );
            if (picked == null || !mounted) return;
            setState(() {
              _customRrule = picked;
              _selectedRepeatType = _custom;
            });
          },
        ),
      ),
      if (_selectedRepeatType == _custom && _customRrule != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              RRule.tryParse(_customRrule)!.describe(_repeatStart(), l),
              style: TextStyle(color: colors.accent, fontSize: 13),
            ),
          ),
        ),
    ];

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outline),
      ),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i < rows.length - 1)
              Divider(height: 1, thickness: 1, color: colors.outline),
          ],
        ],
      ),
    );
  }

  Widget _buildPriority() {
    final colors = context.appColors;
    Color dot(String p) {
      switch (p) {
        case 'High':
          return colors.priorityHigh;
        case 'Medium':
          return colors.priorityMedium;
        default:
          return colors.priorityLow;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(context.l10n.taskEditPriority),
        const SizedBox(height: 8),
        Row(
          children: [
            for (int i = 0; i < widget.priorityTypes.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: SheetChip(
                  label: taskSheetPriorityLabel(
                    context.l10n,
                    widget.priorityTypes[i],
                  ),
                  selected: _selectedPriority == widget.priorityTypes[i],
                  dotColor: dot(widget.priorityTypes[i]),
                  center: true,
                  onTap:
                      () => setState(
                        () => _selectedPriority = widget.priorityTypes[i],
                      ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildCategory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(context.l10n.taskEditCategory),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in widget.categoryTypes)
              SheetChip(
                label: taskSheetCategoryLabel(context.l10n, option),
                selected: _selectedCategory == option,
                onTap: () => setState(() => _selectedCategory = option),
              ),
          ],
        ),
      ],
    );
  }

  /// "5 Jan 2027  7:30 PM" under a subtask, in the app language.
  String _subtaskWhen(Map<String, dynamic> sub) {
    DateTime? read(Object? v) =>
        v is String ? DateTime.tryParse(v) : v as DateTime?;
    final date = read(sub['dueDate']) ?? DateTime.now();
    final time = read(sub['dueTime']);
    final dayText = localizedDate(date, 'yyyy-MM-dd', DateFormat.yMMMd);
    if (time == null) return dayText;
    return '$dayText  ${TimeOfDay.fromDateTime(time).format(context)}';
  }

  /// Back and taps close the keyboard before they close the sheet:
  /// - back (including Android's predictive back gesture, which can reach
  ///   the app while the keyboard is still up) only hides the keyboard;
  /// - a tap on the sheet outside a field, chip or button hides it;
  /// - a tap above the sheet hides it, and closes the sheet only when the
  ///   keyboard is already down (so typed text isn't lost by accident).
  Widget makeDismissible({
    required Widget child,
    required BuildContext context,
  }) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    void hideKeyboard() => FocusManager.instance.primaryFocus?.unfocus();
    return PopScope(
      canPop: !keyboardOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) hideKeyboard();
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (keyboardOpen) {
            hideKeyboard();
          } else {
            Navigator.of(context).pop();
          }
        },
        child: GestureDetector(onTap: hideKeyboard, child: child),
      ),
    );
  }

  Future<void> _showAddSubTaskDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (context) {
        return AddSubTaskDialog(
          dueDate: _selectedDueDate ?? DateTime.now(),
          dueTime: _selectedDueTime ?? DateTime(1970, 1, 1, 23, 59, 59),
          onAdd: (subtask) {
            setState(() {
              _addedSubtasks.add(subtask);
            });
          },
        );
      },
    );
  }

  Future<void> _showEditSubTaskDialog(BuildContext context, int index) async {
    // Get the subtask being edited
    final subtask = _addedSubtasks[index];

    await showDialog(
      context: context,
      builder: (context) {
        return EditSubTaskDialog(
          subtask: subtask,
          onSave: (newSubtask) {
            setState(() {
              _addedSubtasks[index] = newSubtask;
            });
          },
        );
      },
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════
//  Small building blocks (mirror the Figma "Bottom sheets · Task" frames)
// ═════════════════════════════════════════════════════════════════════════

class _SectionTitle extends StatelessWidget {
  final String text;
  final int? count;
  const _SectionTitle(this.text, {this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        if (count != null) ...[
          const SizedBox(width: 8),
          Text(
            '$count',
            style: TextStyle(fontSize: 13, color: context.appColors.muted),
          ),
        ],
      ],
    );
  }
}

/// Outlined field with a small label above the value (Figma "Field").
class _LabeledField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final bool autofocus;
  const _LabeledField({
    required this.controller,
    required this.label,
    required this.hint,
    this.autofocus = false,
  });

  @override
  State<_LabeledField> createState() => _LabeledFieldState();
}

class _LabeledFieldState extends State<_LabeledField> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final focused = _focus.hasFocus;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: focused ? context.appColors.accent : colors.outline,
          width: focused ? 1.5 : 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
          TextField(
            // A tap anywhere else (a chip, a button) hides the keyboard.
            onTapOutside: (_) => _focus.unfocus(),
            controller: widget.controller,
            focusNode: _focus,
            autofocus: widget.autofocus,
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: widget.hint,
              hintStyle: TextStyle(fontSize: 16, color: colors.muted),
              contentPadding: const EdgeInsets.only(top: 2),
            ),
          ),
        ],
      ),
    );
  }
}

/// 20 × 20 rounded checkbox: amber when checked, outlined when not.
class _CheckSquare extends StatelessWidget {
  final bool checked;
  final VoidCallback onTap;
  const _CheckSquare({required this.checked, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: checked ? context.appColors.accent : null,
          borderRadius: BorderRadius.circular(4),
          border:
              checked
                  ? null
                  : Border.all(color: context.appColors.muted, width: 2),
        ),
        child:
            checked
                ? Icon(Icons.check, size: 14, color: context.appColors.onAccent)
                : null,
      ),
    );
  }
}

/// Display label for a stored priority value ("Low", "Medium", "High").
String taskSheetPriorityLabel(AppLocalizations l, String priority) =>
    switch (priority) {
      'High' => l.priorityHigh,
      'Medium' => l.priorityMedium,
      'Low' => l.priorityLow,
      _ => priority,
    };

/// Display label for a stored category: the built-in defaults are
/// translated, names the user typed are shown as they are.
String taskSheetCategoryLabel(AppLocalizations l, String category) =>
    switch (category) {
      'None' => l.taskEditCategoryNone,
      'Work' => l.taskEditCategoryWork,
      'Personal' => l.taskEditCategoryPersonal,
      'Study' => l.taskEditCategoryStudy,
      'Others' => l.taskEditCategoryOthers,
      _ => category,
    };

/// Display label for a stored reminder unit ("minutes", "hours", ...).
String taskSheetReminderTypeLabel(AppLocalizations l, String type) =>
    switch (type.toLowerCase()) {
      'minutes' => l.taskEditReminderMinutes,
      'hours' => l.taskEditReminderHours,
      'days' => l.taskEditReminderDays,
      'weeks' => l.taskEditReminderWeeks,
      'none' => l.taskEditReminderNone,
      _ => type,
    };

/// [DropChip] that shows [labelOf] each stored option while reporting the
/// stored value itself.
class _LabeledDropChip extends StatelessWidget {
  final String value;
  final List<String> options;
  final String Function(String) labelOf;
  final ValueChanged<String> onChanged;
  const _LabeledDropChip({
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return PopupMenuButton<String>(
      initialValue: value,
      onSelected: onChanged,
      tooltip: '',
      itemBuilder:
          (_) => [
            for (final o in options)
              PopupMenuItem<String>(value: o, child: Text(labelOf(o))),
          ],
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.outline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              labelOf(value),
              style: TextStyle(
                fontSize: 15,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, size: 20, color: colors.muted),
          ],
        ),
      ),
    );
  }
}
