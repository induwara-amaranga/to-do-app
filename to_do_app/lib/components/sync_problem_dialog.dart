import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/providers/auth_provider.dart';
import 'package:to_do_app/services/google_sign.dart';
import 'package:to_do_app/services/outlook_sign.dart';
import 'package:to_do_app/services/sync_problem.dart';

enum _Choice { signInAgain, retry }

/// Tells the user what went wrong with a Google / Outlook / Drive step and
/// what to do about it. A closed sign-in screen only gets a short snackbar;
/// everything else gets a dialog with numbered steps and one button that
/// fixes it: "Sign in again" for permission and expired-sign-in problems,
/// "Try again" for the rest.
///
/// [onRetry] re-runs the step that failed. It is called after a successful
/// "Sign in again" or when the user taps "Try again".
Future<void> showSyncProblem(
  BuildContext context,
  SyncProblem problem, {
  Future<void> Function()? onRetry,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final auth = context.read<AuthProvider>();
  final l = context.l10n;
  final serviceName = problem.service.labelIn(l);

  if (problem.kind == SyncProblemKind.cancelled) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(l.syncProblemCancelled(serviceName)),
      ),
    );
    return;
  }

  final copy = _copyFor(l, problem);
  final choice = await showDialog<_Choice>(
    context: context,
    builder:
        (ctx) => AlertDialog(
          title: Text(copy.title),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(copy.explanation),
                const SizedBox(height: 12),
                Text(
                  l.syncProblemWhatToDo,
                  style: Theme.of(ctx).textTheme.labelLarge,
                ),
                const SizedBox(height: 4),
                for (var i = 0; i < copy.steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('${i + 1}. ${copy.steps[i]}'),
                  ),
                if (problem.detail.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    l.syncProblemDetails(problem.detail),
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l.syncClose),
            ),
            FilledButton(
              onPressed:
                  () => Navigator.pop(
                    ctx,
                    problem.needsSignIn ? _Choice.signInAgain : _Choice.retry,
                  ),
              child: Text(problem.needsSignIn ? l.syncSignInAgain : l.syncTryAgain),
            ),
          ],
        ),
  );
  if (choice == null) return;

  if (choice == _Choice.retry) {
    await onRetry?.call();
    return;
  }

  final ok = await _reconnect(problem.service, auth);
  if (ok) {
    messenger.showSnackBar(
      SnackBar(content: Text(l.syncSignedInAgain(serviceName))),
    );
    await onRetry?.call();
  } else {
    messenger.showSnackBar(
      SnackBar(
        content: Text(l.syncCouldNotSignIn(serviceName)),
      ),
    );
  }
}

/// Signs out and in again so the account screen asks for permissions anew and
/// the saved sign-in is replaced.
Future<bool> _reconnect(SyncService service, AuthProvider auth) async {
  try {
    if (service.isGoogle) {
      await GoogleAuthService.signOut();
      auth.signOutGoogle();
      final user = await GoogleAuthService.ensureSignedIn(auth: auth);
      return user != null && await GoogleAuthService.ensureApisReady();
    }
    await OutlookAuthService.init();
    await OutlookAuthService.signOut();
    auth.signOutOutlook();
    final token = await OutlookAuthService.signIn();
    if (token == null) return false;
    auth.setOutlookSignedIn(true);
    return true;
  } catch (_) {
    return false;
  }
}

class _Copy {
  final String title;
  final String explanation;
  final List<String> steps;
  const _Copy(this.title, this.explanation, this.steps);
}

_Copy _copyFor(AppLocalizations l, SyncProblem p) {
  final name = p.service.labelIn(l);
  final account = p.service.isGoogle ? 'Google' : 'Microsoft';
  final allow =
      p.service.isGoogle ? l.syncProblemAllowButton : l.syncProblemAcceptButton;

  switch (p.kind) {
    case SyncProblemKind.missingPermission:
      return _Copy(
        l.syncProblemPermissionTitle(name),
        l.syncProblemPermissionBody(account, p.service.permissionNeededIn(l)),
        [
          l.syncProblemStepSignInAgain,
          l.syncProblemStepKeepPermissions(account, allow),
          l.syncProblemStepTasksStay,
        ],
      );
    case SyncProblemKind.expiredSignIn:
      return _Copy(
        l.syncProblemExpiredTitle(name),
        l.syncProblemExpiredBody(account),
        [
          l.syncProblemStepSignInAgain,
          l.syncProblemStepApprove(account),
          l.syncProblemStepTasksEventsStay,
        ],
      );
    case SyncProblemKind.offline:
      return _Copy(
        l.syncProblemOfflineTitle,
        l.syncProblemOfflineBody(name),
        [l.syncProblemStepCheckConnection, l.syncProblemStepTryAgain],
      );
    case SyncProblemKind.cancelled:
    case SyncProblemKind.other:
      return _Copy(
        l.syncProblemOtherTitle(name),
        l.syncProblemOtherBody,
        [l.syncProblemStepTryAgain, l.syncProblemStepSignOutSupport(account)],
      );
  }
}
