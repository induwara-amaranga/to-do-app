import 'package:flutter/material.dart';
import 'package:to_do_app/components/create_task_sheet.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/models/task_template.dart';
import 'package:to_do_app/themes/app_colors.dart';

/// Lists the saved templates; returns the one tapped. Each can be deleted
/// from here ([onDelete]); [load] is called again after a delete.
Future<TaskTemplate?> showTemplatePicker(
  BuildContext context, {
  required List<TaskTemplate> Function() load,
  required void Function(String id) onDelete,
  String? title,
}) {
  return showModalBottomSheet<TaskTemplate>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder:
        (ctx) => _TemplatePicker(
          load: load,
          onDelete: onDelete,
          title: title ?? ctx.l10n.taskEditCreateFromTemplate,
        ),
  );
}

class _TemplatePicker extends StatefulWidget {
  final List<TaskTemplate> Function() load;
  final void Function(String id) onDelete;
  final String title;
  const _TemplatePicker({required this.load, required this.onDelete, required this.title});

  @override
  State<_TemplatePicker> createState() => _TemplatePickerState();
}

class _TemplatePickerState extends State<_TemplatePicker> {
  late List<TaskTemplate> _templates = widget.load();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l = context.l10n;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
              child: Text(
                widget.title,
                style: const TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 18),
              ),
            ),
            if (_templates.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Text(
                  l.taskEditNoTemplates,
                  style: TextStyle(color: colors.muted),
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final t in _templates)
                      ListTile(
                        key: ValueKey('template_${t.id}'),
                        leading: Icon(Icons.bookmark_outline, color: colors.accent),
                        title: Text(t.label),
                        subtitle: Text(
                          [
                            if (t.label != t.taskName) t.taskName,
                            if (t.subtasks.isNotEmpty)
                              l.taskEditStepCount(t.subtasks.length),
                            if (t.category != 'None')
                              taskSheetCategoryLabel(l, t.category),
                          ].join(' · '),
                        ),
                        onTap: () => Navigator.pop(context, t),
                        trailing: IconButton(
                          tooltip: l.taskEditDeleteTemplate,
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () {
                            widget.onDelete(t.id);
                            setState(() => _templates = widget.load());
                          },
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
