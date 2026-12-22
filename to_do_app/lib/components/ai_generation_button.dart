import 'dart:async';

import 'package:to_do_app/l10n/l10n.dart';
import 'package:flutter/material.dart';

import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/services/ai_task_service.dart';
import 'package:to_do_app/services/clipboard_task.dart';
import 'package:to_do_app/themes/app_colors.dart';

/// The AI button of the new-task sheet. It reads [goal] the same way the
/// "AI add" widget reads copied text ([ClipboardTask]: same model, prompt
/// and clean-up), so the result is a task the app can save as is. When AI
/// can't be used the local quick-add parser reads the text instead.
class AiGenerationButton extends StatefulWidget {
  final TextEditingController goal;

  /// Defaults for what the AI leaves out (category, reminder, due day).
  final AppSettings Function() settings;
  final List<String> categories;
  final void Function(ClipboardTaskResult result)? onResult;

  /// Replaces the AI call in tests.
  final Future<Map<String, dynamic>> Function({
    required String goal,
    required String timeframe,
  })?
  generate;

  const AiGenerationButton({
    super.key,
    required this.goal,
    required this.settings,
    required this.categories,
    this.onResult,
    this.generate,
  });

  @override
  State<AiGenerationButton> createState() => _AiGenerationButtonState();
}

class _AiGenerationButtonState extends State<AiGenerationButton> {
  bool isLoading = false;

  Future<void> _run() async {
    final text = widget.goal.text.trim();
    if (text.isEmpty) return;
    setState(() => isLoading = true);
    final result = await ClipboardTask.build(
      text,
      settings: widget.settings(),
      categories: widget.categories,
      generate: widget.generate,
    );
    if (!mounted) return;
    setState(() => isLoading = false);
    widget.onResult?.call(result);
    final l = context.l10n;
    final e = result.aiError;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.usedAi
              ? '✅ ${l.aiButtonGenerated}'
              : '⚠️ ${e is AiNotSetUpException
                  ? l.taskEditAiNotSetUp
                  : e is AiDisabledException
                  ? l.taskEditAiTurnedOff
                  : e is AiAppCheckException
                  ? l.aiAppCheckFailed
                  : e is AiTimeoutException || e is TimeoutException
                  ? l.aiTimedOut
                  : l.aiButtonNetworkError}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : _run,
      child: Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.appColors.accentSoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child:
              isLoading
                  ? SizedBox(
                    key: const ValueKey('ai_loading'),
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: context.appColors.accent,
                    ),
                  )
                  : Icon(
                    Icons.auto_awesome,
                    key: const ValueKey('ai_icon'),
                    size: 26,
                    color: context.appColors.accent,
                  ),
        ),
      ),
    );
  }
}
