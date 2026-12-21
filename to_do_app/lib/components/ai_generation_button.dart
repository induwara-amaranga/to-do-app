import 'package:to_do_app/l10n/l10n.dart';
import 'package:flutter/material.dart';

import 'package:to_do_app/services/ai_task_service.dart';
import 'package:to_do_app/themes/app_colors.dart';

class AiGenerationButton extends StatefulWidget {
  final BuildContext context;
  final TextEditingController goal;
  final String timeframe;
  final void Function(Map<String, dynamic>)? onResult;

  const AiGenerationButton({
    super.key,
    required this.timeframe,
    required this.goal,
    this.onResult,
    required this.context,
  });

  @override
  State<AiGenerationButton> createState() => _AiGenerationButtonState();
}

class _AiGenerationButtonState extends State<AiGenerationButton> {
  bool isLoading = false;

  Future<void> callApi(BuildContext context) async {
    try {
      final response = await AiTaskService.generateTasks(
        goal: widget.goal.text,
        timeframe: widget.timeframe,
      );
      if (widget.onResult != null) {
        widget.onResult!(response);
      }
      if (!mounted || !context.mounted) return;
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ ${context.l10n.aiButtonGenerated}')),
      );
    } catch (e) {
      if (!mounted || !context.mounted) return;
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '⚠️ ${e is AiNotSetUpException
                ? context.l10n.taskEditAiNotSetUp
                : e is AiDisabledException
                ? context.l10n.taskEditAiTurnedOff
                : e is AiAppCheckException
                ? context.l10n.aiAppCheckFailed
                : e is AiTimeoutException
                ? context.l10n.aiTimedOut
                : context.l10n.aiButtonNetworkError}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:
          isLoading
              ? null
              : () {
                isLoading = true;
                callApi(context);
                setState(() {});
              },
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
                    key: ValueKey('ai_loading'),
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: context.appColors.accent,
                    ),
                  )
                  : Icon(
                    Icons.auto_awesome,
                    key: ValueKey('ai_icon'),
                    size: 26,
                    color: context.appColors.accent,
                  ),
        ),
      ),
    );
  }
}
