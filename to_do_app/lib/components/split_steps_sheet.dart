import 'package:flutter/material.dart';
import 'package:to_do_app/services/ai_task_service.dart';
import 'package:to_do_app/themes/app_colors.dart';

/// Shows the steps the AI suggests for [taskName], all ticked; returns the
/// ones the user kept (null if closed). [load] fetches the suggestions and
/// is called again by "Try again".
Future<List<String>?> showSplitStepsSheet(
  BuildContext context, {
  required String taskName,
  required Future<List<String>> Function() load,
}) {
  return showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => SplitStepsSheet(taskName: taskName, load: load),
  );
}

class SplitStepsSheet extends StatefulWidget {
  final String taskName;
  final Future<List<String>> Function() load;
  const SplitStepsSheet({super.key, required this.taskName, required this.load});

  @override
  State<SplitStepsSheet> createState() => _SplitStepsSheetState();
}

class _SplitStepsSheetState extends State<SplitStepsSheet> {
  List<String>? _steps;
  final Set<int> _kept = {};
  Object? _error;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _steps = null;
      _error = null;
    });
    try {
      final steps = await widget.load();
      if (!mounted) return;
      setState(() {
        _steps = steps;
        _kept
          ..clear()
          ..addAll(List.generate(steps.length, (i) => i));
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final steps = _steps;
    Widget body;
    if (_error != null) {
      body = Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Icon(Icons.cloud_off_outlined, size: 40, color: colors.muted),
            const SizedBox(height: 8),
            Text(
              _error is AiNotSetUpException
                  ? "AI isn't set up in this build yet."
                  : _error is AiDisabledException
                  ? 'AI is turned off for now. Try again later.'
                  : "Couldn't get suggestions. Check your connection.",
            ),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _fetch, child: const Text('Try again')),
          ],
        ),
      );
    } else if (steps == null) {
      body = Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            CircularProgressIndicator(color: colors.accent),
            const SizedBox(height: 12),
            Text('Thinking of steps…', style: TextStyle(color: colors.muted)),
          ],
        ),
      );
    } else if (steps.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            const Text('No new steps were suggested.'),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _fetch, child: const Text('Try again')),
          ],
        ),
      );
    } else {
      body = Flexible(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (var i = 0; i < steps.length; i++)
              CheckboxListTile(
                key: ValueKey('step_$i'),
                value: _kept.contains(i),
                title: Text(steps[i]),
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (on) => setState(() => on == true ? _kept.add(i) : _kept.remove(i)),
              ),
          ],
        ),
      );
    }

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: colors.accent),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Split into steps',
                      style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w800, fontSize: 18),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 2, bottom: 8),
                child: Text(
                  'Suggested for "${widget.taskName}". Untick the ones you don\'t want.',
                  style: TextStyle(color: colors.muted, fontSize: 13),
                ),
              ),
              body,
              if (steps != null && steps.isNotEmpty) ...[
                const SizedBox(height: 8),
                FilledButton(
                  key: const ValueKey('add_steps'),
                  onPressed: _kept.isEmpty
                      ? null
                      : () => Navigator.pop(context, [
                            for (var i = 0; i < steps.length; i++)
                              if (_kept.contains(i)) steps[i],
                          ]),
                  child: Text(_kept.length == 1 ? 'Add 1 step' : 'Add ${_kept.length} steps'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
