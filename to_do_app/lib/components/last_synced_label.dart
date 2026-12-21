import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/providers/calendar_sync_provider.dart';
import 'package:to_do_app/themes/app_colors.dart';

/// "Last synced 3 min ago" footer text for the calendar sync tiles.
class LastSyncedLabel extends StatelessWidget {
  const LastSyncedLabel({super.key});

  static String _describe(AppLocalizations l, DateTime? at) {
    if (at == null) return l.syncNotSyncedYet;
    final diff = DateTime.now().difference(at);
    if (diff.inMinutes < 1) return l.syncLastSynced(l.syncAgoJustNow);
    if (diff.inHours < 1) return l.syncLastSynced(l.syncAgoMinutes(diff.inMinutes));
    if (diff.inDays < 1) return l.syncLastSynced(l.syncAgoHours(diff.inHours));
    return l.syncLastSynced(l.syncAgoDays(diff.inDays));
  }

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<CalendarSyncProvider>();
    final l = context.l10n;
    return Text(
      sync.isSyncing ? l.syncSyncing : _describe(l, sync.lastSyncedAt),
      style: TextStyle(fontSize: 12, color: context.appColors.muted),
    );
  }
}
