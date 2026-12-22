import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/components/create_task_sheet.dart';
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:to_do_app/components/app_toggle.dart';
import 'package:to_do_app/components/form_controls.dart';
import 'package:to_do_app/components/sync_page_widgets.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/services/calendar_import.dart';
import 'package:to_do_app/services/import_from_ics.dart';
import 'package:to_do_app/sync/merge.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_models.dart';
import 'package:to_do_app/utils/date_time_utils.dart';
import 'package:to_do_app/themes/app_colors.dart';
import '../data/database.dart';

class ImportICSPage extends StatefulWidget {
  final ToDoDataBase db;

  const ImportICSPage({super.key, required this.db});

  @override
  State<ImportICSPage> createState() => _ImportICSPageState();
}

class _ImportICSPageState extends State<ImportICSPage> {
  List<String> priorityTypes = ["Low", "Medium", "High"];
  List<String> remainderTypes = ["minutes", "hours", "days", "weeks", "none"];
  String _selectedPriority = "Low";

  bool _isStarred = false;

  String _selectedCategory = "None";

  String _selectedRemainderType = "none";

  TextEditingController remainderAmountController = TextEditingController(
    text: "10",
  );
  /// Every event read from the file.
  List<RemoteEvent> _events = [];

  /// What will be imported: events still ahead, each with its first date.
  List<_Preview> _previews = [];
  bool _isLoading = false;
  bool _importFailed = false;

  ToDoDataBase get db => widget.db;

  Future<void> _handlePickAndParse() async {
    setState(() => _isLoading = true);
    List<RemoteEvent>? events;
    try {
      events = await ImportFromIcsService.pickAndRead();
    } catch (_) {
      events = const [];
    }
    if (!mounted) return;
    if (events == null) {
      setState(() => _isLoading = false); // no file picked
      return;
    }
    final previews = <_Preview>[];
    for (final e in events) {
      final f = CalendarImport.forImport(e.fields);
      final start = RepeatSeries.parseIsoMinute(f?['start'] as String?);
      if (f == null || start == null) continue;
      previews.add(_Preview(f, RepeatSeries.toWall(start)));
    }
    setState(() {
      _events = events!;
      _previews = previews;
      _importFailed = previews.isEmpty;
      _isLoading = false;
    });
  }

  Future<void> _handleImport() async {
    final summary = await ImportFromIcsService.importEvents(
      db,
      _events,
      priority: _selectedPriority,
      category: _selectedCategory,
      reminderAmount: int.tryParse(remainderAmountController.text) ?? 0,
      reminderType: _selectedRemainderType,
      isStarred: _isStarred,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.screensIcsImported(summary.created))),
    );
    Navigator.pop(context, summary.created > 0);
  }

  @override
  void dispose() {
    remainderAmountController.dispose();
    super.dispose();
  }

  Color _priorityDot(String p) {
    final c = context.appColors;
    switch (p) {
      case 'High':
        return c.priorityHigh;
      case 'Medium':
        return c.priorityMedium;
      default:
        return c.priorityLow;
    }
  }

  /// Shown name of a stored priority value ("High", "Medium", "Low").
  static String _priorityLabel(AppLocalizations l, String p) => switch (p) {
    'High' => l.priorityHigh,
    'Medium' => l.priorityMedium,
    'Low' => l.priorityLow,
    _ => p,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: syncAppBar(context, context.l10n.screensIcsTitle),
      body: _previews.isEmpty ? _buildEmptyState() : _buildParsedState(),
    );
  }

  // ── No file yet / file had no tasks ───────────────────────────────────────

  Widget _buildEmptyState() {
    final colors = context.appColors;
    final failed = _importFailed && !_isLoading;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
        child: CustomPaint(
          foregroundPainter: _DashedBorderPainter(
            color: colors.trackOff,
            radius: 20,
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: colors.accentSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    failed ? Icons.warning : Icons.file_upload,
                    size: 44,
                    color:
                        failed ? colors.priorityHigh : context.appColors.accent,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  failed
                      ? context.l10n.screensIcsNoTasksFound
                      : context.l10n.screensIcsNoTasksYet,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  failed
                      ? context.l10n.screensIcsFileHasNoTasks
                      : context.l10n.screensIcsSelectHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: colors.muted),
                ),
                const SizedBox(height: 20),
                if (_isLoading)
                  SizedBox(
                    height: 48,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: context.appColors.accent,
                      ),
                    ),
                  )
                else
                  _PillButton(
                    icon: Icons.file_upload,
                    label:
                        failed
                            ? context.l10n.screensIcsChooseAnother
                            : context.l10n.screensIcsSelectFile,
                    onTap: _handlePickAndParse,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Tasks parsed ──────────────────────────────────────────────────────────

  Widget _buildParsedState() {
    final colors = context.appColors;
    final cs = Theme.of(context).colorScheme;

    TextStyle bold(double size) => TextStyle(
      fontFamily: 'Manrope',
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: cs.onSurface,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // Summary + pick another file
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.screensIcsTasksFound(_previews.length),
                style: bold(16),
              ),
            ),
            InkWell(
              onTap: _isLoading ? null : _handlePickAndParse,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.outline),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.file_upload,
                      size: 20,
                      color: context.appColors.accent,
                    ),
                    SizedBox(width: 8),
                    Text(
                      context.l10n.screensIcsChooseAnother,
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
        ),
        const SizedBox(height: 20),

        // Parsed tasks
        for (final p in _previews) ...[
          _ParsedTaskCard(preview: p, settings: db.settings),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 12),

        // Options applied to every imported task
        Text(context.l10n.screensIcsMarkAs, style: bold(16)),
        const SizedBox(height: 12),
        OptionsCard(
          rows: [
            OptionRow(
              icon: Icons.star,
              label: context.l10n.screensIcsStarTasks,
              trailing: AppToggle(
                value: _isStarred,
                onChanged: (value) => setState(() => _isStarred = value),
              ),
            ),
            OptionRow(
              icon: Icons.label_outline,
              label: context.l10n.screensIcsCategory,
              trailing: DropChip(
                value: _selectedCategory,
                options: db.categories,
                labelOf: (v) => taskSheetCategoryLabel(context.l10n, v),
                onChanged: (v) => setState(() => _selectedCategory = v),
              ),
            ),
            OptionRow(
              icon: Icons.notifications,
              label: context.l10n.screensIcsRemindBefore,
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
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      controller: remainderAmountController,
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
                  DropChip(
                    value: _selectedRemainderType,
                    options: remainderTypes,
                    labelOf: (v) => taskSheetReminderTypeLabel(context.l10n, v),
                    onChanged:
                        (v) => setState(() => _selectedRemainderType = v),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Priority
        Text(
          context.l10n.screensIcsPriority,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (int i = 0; i < priorityTypes.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: SheetChip(
                  label: _priorityLabel(context.l10n, priorityTypes[i]),
                  selected: _selectedPriority == priorityTypes[i],
                  dotColor: _priorityDot(priorityTypes[i]),
                  center: true,
                  onTap: () {
                    setState(() => _selectedPriority = priorityTypes[i]);
                  },
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),

        _PillButton(
          icon: Icons.check_circle,
          label: context.l10n.screensIcsImport,
          onTap: _handleImport,
        ),
      ],
    );
  }
}

/// Full-width amber pill button with a leading icon.
class _PillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _PillButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.appColors.accent,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: context.appColors.onAccent),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: context.appColors.onAccent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An event from the file as it will be imported.
class _Preview {
  final Fields fields;

  /// First date from today on (the next occurrence of a series).
  final DateTime startWall;

  const _Preview(this.fields, this.startWall);

  String get title => (fields['title'] as String?) ?? '';
  String get note => (fields['notes'] as String?) ?? '';
  RRule? get rule => RRule.tryParse(fields['rrule'] as String?);
}

/// One event to import: title, optional note, first date and repeat rule.
class _ParsedTaskCard extends StatelessWidget {
  final _Preview preview;
  final AppSettings settings;
  const _ParsedTaskCard({required this.preview, required this.settings});

  @override
  Widget build(BuildContext context) {
    final muted = context.appColors.muted;
    final note = preview.note;
    final rule = preview.rule;
    final s = preview.startWall;
    final allDay = s.hour == 0 && s.minute == 0;
    final when =
        allDay
            ? DateTimeUtilsHelper.displayDateFriendly(s, settings)
            : '${DateTimeUtilsHelper.displayDateFriendly(s, settings)} '
                '${DateTimeUtilsHelper.displayTime(s, settings)}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            preview.title.isEmpty
                ? context.l10n.screensIcsUntitledEvent
                : preview.title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              note,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: muted),
            ),
          ],
          const SizedBox(height: 5),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 14, color: muted),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  context.l10n.screensIcsDue(when),
                  style: TextStyle(fontSize: 13, color: muted),
                ),
              ),
            ],
          ),
          if (rule != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.repeat, size: 14, color: muted),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    rule.describe(s, context.l10n),
                    style: TextStyle(fontSize: 13, color: muted),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Dashed rounded-rectangle outline for the file drop zone.
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 2.0;
    const dash = 8.0;
    const gap = 6.0;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final path =
        Path()
          ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth;
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color || old.radius != radius;
}
