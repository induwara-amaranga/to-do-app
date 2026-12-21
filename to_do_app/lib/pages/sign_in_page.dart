//import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
//import 'package:path_provider/path_provider.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/providers/auth_provider.dart';
import 'package:intl/intl.dart';
import 'package:to_do_app/data/backup.dart';
import 'package:to_do_app/services/background_sync.dart';
import 'package:to_do_app/services/drive_backup.dart';
import 'package:to_do_app/services/google_drive_service.dart';
import 'package:to_do_app/services/notification_service.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/services/google_sign.dart';
import 'package:to_do_app/services/sync_problem.dart';
import 'package:to_do_app/components/sync_problem_dialog.dart';
import 'package:to_do_app/themes/app_colors.dart';

import 'package:to_do_app/components/app_toggle.dart';

import 'package:to_do_app/components/brand_logo.dart';

class SignInPage extends StatefulWidget {
  final String? filePath;
  final ToDoDataBase db;
  final VoidCallback onSignIn;
  final VoidCallback onImported;
  const SignInPage({
    super.key,
    required this.onSignIn,
    required this.filePath,
    required this.db,
    required this.onImported,
  });

  @override
  State<SignInPage> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<SignInPage> {
  bool isSignedIn = false;
  bool _busy = false;

  String _lastBackupText() {
    final t = widget.db.lastBackupAt;
    if (t == null) return context.l10n.syncBackupNever;
    return DateFormat('d MMM yyyy, HH:mm').format(t.toLocal());
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _backup() async {
    setState(() => _busy = true);
    final ok = await _runDriveJob(() => DriveBackup.backupNow(widget.db));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) _snack(context.l10n.syncBackupFinished);
  }

  Future<void> _setAutoBackup(bool on) async {
    widget.db.autoBackup = on;
    setState(() {});
    // Daily, also while the app is closed (Android).
    await BackgroundSync.configureBackup(widget.db);
    if (on) await _backup(); // a first backup now, then daily
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    BackupData? data;
    var copies = <BackupCopy>[];
    final ok = await _runDriveJob(() async {
      data = await DriveBackup.fetch();
      copies = await DriveBackup.listCopies();
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;

    // Older daily copies: let the user pick one instead of the latest.
    if (copies.isNotEmpty) {
      final picked = await _pickBackup(data, copies);
      if (picked == null || !mounted) return;
      if (picked is BackupCopy) {
        setState(() => _busy = true);
        final ok = await _runDriveJob(
          () async => data = await DriveBackup.fetchCopy(picked),
        );
        if (!mounted) return;
        setState(() => _busy = false);
        if (!ok) return;
      }
    }
    final backup = data;
    if (backup == null) {
      _snack(context.l10n.syncNoBackupFound);
      return;
    }

    final l = context.l10n;
    final body = backup.exportedAt == null
        ? l.syncRestoreBody(
            backup.tasks.length,
            widget.db.toDoList.length,
            ToDoDataBase.binDays,
          )
        : l.syncRestoreBodyDated(
            DateFormat('d MMM yyyy, HH:mm').format(backup.exportedAt!.toLocal()),
            backup.tasks.length,
            widget.db.toDoList.length,
            ToDoDataBase.binDays,
          );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.syncRestoreTitle),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.syncRestore)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final cancel = await BackupCodec.restore(widget.db, backup);
      for (final id in cancel) {
        await NotificationService.cancelNotification(id);
      }
      await _scheduleReminders();
      SyncEngine.requestSoon(delay: Duration.zero);
      widget.onImported();
      _snack(AppStrings.current.syncRestored(widget.db.toDoList.length));
    } catch (e) {
      debugPrint('Restore failed: $e');
      _snack(AppStrings.current.syncRestoreFailed('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The latest backup ([latest], returned as itself) or one of the daily
  /// copies. Null if cancelled.
  Future<Object?> _pickBackup(BackupData? latest, List<BackupCopy> copies) {
    String fmt(DateTime d) => DateFormat('EEE d MMM yyyy').format(d);
    return showModalBottomSheet<Object>(
      context: context,
      showDragHandle: true,
      builder:
          (ctx) => SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text(
                    ctx.l10n.syncWhichBackup,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
                if (latest != null)
                  ListTile(
                    leading: const Icon(Icons.cloud_done_outlined),
                    title: Text(ctx.l10n.syncLatestBackup),
                    subtitle: Text(
                      latest.exportedAt == null
                          ? ctx.l10n.syncBackupTaskCount(latest.tasks.length)
                          : '${DateFormat('d MMM yyyy, HH:mm').format(latest.exportedAt!.toLocal())}'
                              ' · ${ctx.l10n.syncBackupTaskCount(latest.tasks.length)}',
                    ),
                    onTap: () => Navigator.pop(ctx, latest),
                  ),
                for (final c in copies)
                  ListTile(
                    leading: const Icon(Icons.history),
                    title: Text(fmt(c.day)),
                    subtitle: Text(ctx.l10n.syncDailyCopy),
                    onTap: () => Navigator.pop(ctx, c),
                  ),
              ],
            ),
          ),
    );
  }

  /// Reminders of restored tasks are scheduled again on this phone.
  Future<void> _scheduleReminders() async {
    final db = widget.db;
    for (var i = 0; i < db.toDoList.length; i++) {
      final t = db.toDoList[i];
      if (t.completed ||
          t.reminderAmount < 0 ||
          t.reminderType == null ||
          t.reminderType == 'none' ||
          t.dueDate == null ||
          !mounted) {
        continue;
      }
      await NotificationService.scheduleInitialRemainderForTask(
        t.id,
        context,
        {
          'dueDate': t.dueDate,
          'dueTime': t.dueTime,
          'taskName': t.name,
          'taskPriority': t.priority,
          'remainderType': t.reminderType,
          'remainderAmount': t.reminderAmount,
          'repeatType': RepeatSeries.reminderRepeatType(t),
        },
        db,
        i,
      );
    }
  }
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await GoogleAuthService.ensureApisReady();
      } catch (_) {}
    });
  }

  /// Runs a Drive step. Makes sure the Google token is usable first, and turns
  /// any failure into a dialog that says what to do (sign in again, check the
  /// connection...). [job] returns normally on success.
  Future<bool> _runDriveJob(Future<void> Function() job) async {
    try {
      if (!await GoogleAuthService.ensureApisReady()) {
        throw GoogleAuthService.lastError ?? const NotSignedInException();
      }
      await job();
      return true;
    } catch (e) {
      debugPrint('Google Drive step failed: $e');
      if (!mounted) return false;
      await showSyncProblem(
        context,
        SyncProblem.classify(e, SyncService.googleDrive),
        onRetry: () => _runDriveJob(job),
      );
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'signOut') {
                await GoogleAuthService.signOut();
                if (!context.mounted) return;
                context.read<AuthProvider>().signOutGoogle();
                setState(() {
                  isSignedIn = false;
                });
                widget.onSignIn();
              }
            },
            itemBuilder:
                (context) => [
                  PopupMenuItem(
                    value: 'signOut',
                    child: Text(context.l10n.syncSignOut),
                  ),
                  //const PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
          ),
        ],
        title: Text(
          context.l10n.syncSignInWithGoogle,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            SizedBox(height: 20),
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.secondary,
              radius: 50,
              child: ClipOval(
                child: Image.network(
                  auth.photoUrl,
                  fit: BoxFit.cover,
                  width: 60,
                  height: 60,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.person_rounded,
                      size: 48,
                      color: context.appColors.muted,
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: 14),
            Text(
              auth.isGoogleSignedIn && auth.displayName.isNotEmpty
                  ? auth.displayName
                  : context.l10n.syncNotSignedIn,

              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 40),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50.0),
              child: GestureDetector(
                onTap: () async {
                  try {
                    final auth = context.read<AuthProvider>();
                    GoogleSignInAccount? user =
                        await GoogleAuthService.ensureSignedIn(auth: auth);
                    if (user != null) {
                      if (!context.mounted) return;

                      setState(() {
                        isSignedIn = true;
                      });
                      //
                      widget.onSignIn();
                    } else {}
                  } catch (_) {}
                },
                child: Image.asset(
                  scale: 1.5,
                  'assets/images/google/android_light_rd_SI@2x.png',
                  key: const ValueKey('google_image'),

                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(height: 2),
            // ElevatedButton(
            //   onPressed: () async {
            //     String boxName = "mybox";

            //     // 1. Close the box if it's open
            //     if (Hive.isBoxOpen(boxName)) {
            //       await Hive.box(boxName).close();
            //     }

            //     final hiveFile = File(widget.filePath!);

            //     // 2. Create/Get folder on Drive
            //     final folderId = await GoogleDriveService.createFolder();
            //     if (folderId == null) {
            //       return;
            //     }

            //     // 3. Get file ID in that folder
            //     String? fileId = await GoogleDriveService.getFileId(folderId);

            //     // 4. Download file if exists (await is important!)
            //     if (fileId != null) {
            //       await GoogleDriveService.downloadFile(
            //         fileId,
            //         widget.filePath!,
            //       );
            //     }

            //     // 5. Upload local file to Drive (overwrite if necessary)
            //     await GoogleDriveService.uploadFileToFolder(
            //       hiveFile,
            //       folderId,
            //     );

            //     // 6. Reopen Hive box after file is downloaded/overwritten
            //     await Hive.openBox(boxName);

            //     // 7. Load or initialize data
            //     if (_myBox.get("TODOLIST") == null &&
            //         _myBox.get("CATEGORIES") == null) {
            //       widget.db.createInitialData();
            //     } else {
            //       widget.db.loadData();
            //     }
            //   },

            //   child: Text('Sync Manually'),
            // ),
            SizedBox(height: 40),
            ElevatedButton(
              onPressed: _busy ? null : _backup,

              style: ElevatedButton.styleFrom(
                backgroundColor: context.appColors.accent,
                foregroundColor: context.appColors.onAccent,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(context.l10n.syncBackup),
            ),

            SizedBox(height: 14),
            ElevatedButton(
              onPressed: _busy ? null : _restore,

              style: ElevatedButton.styleFrom(
                backgroundColor: context.appColors.accent,
                foregroundColor: context.appColors.onAccent,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(context.l10n.syncRestore),
            ),
            SizedBox(height: 48),
            Row(
              children: [
                const BrandLogo(BrandIcon.googleDrive),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.syncAutoBackupTitle,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        context.l10n.syncAutoBackupSubtitle(GoogleDriveService.keepCopies),
                        style: TextStyle(
                          fontSize: 14,
                          color: context.appColors.muted,
                        ),
                        softWrap: true,
                      ),
                    ],
                  ),
                ),
                AppToggle(
                  value: widget.db.autoBackup,
                  onChanged: _busy ? null : _setAutoBackup,
                ),
              ],
            ),
            SizedBox(height: 30),
            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.syncLastBackup,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    _lastBackupText(),
                    style: TextStyle(
                      fontSize: 14,
                      color: context.appColors.muted,
                    ),
                    softWrap: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
