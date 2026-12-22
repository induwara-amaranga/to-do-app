// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'To-Do';

  @override
  String get addTask => 'Add task';

  @override
  String get newTask => 'New task';

  @override
  String get today => 'Today';

  @override
  String get todaysPlan => 'Today\'s plan';

  @override
  String get settings => 'Settings';

  @override
  String get recentlyDeleted => 'Recently deleted';

  @override
  String get importIcs => 'Import (.ics)';

  @override
  String get rateApp => 'Rate the app';

  @override
  String get shareApp => 'Share with friends';

  @override
  String get contactSupport => 'Contact the support team';

  @override
  String get signIn => 'Sign In';

  @override
  String get tapToSignIn => 'Tap to sign in';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navStatistics => 'Statistics';

  @override
  String get viewOptions => 'View options';

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String get undo => 'Undo';

  @override
  String taskMarkedDone(String name) {
    return '\"$name\" marked done';
  }

  @override
  String get hide => 'Hide';

  @override
  String get noTasks => 'No tasks';

  @override
  String get newTaskFromTemplate => 'New task from template';

  @override
  String addedFromTemplate(String name) {
    return 'Added \"$name\" from template';
  }

  @override
  String get calendarSynced => 'Calendar synced successfully';

  @override
  String get saveAsTemplate => 'Save as template';

  @override
  String get templateName => 'Template name';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String moveTask(String name) {
    return 'Move \"$name\"';
  }

  @override
  String get pickDate => 'Pick a date…';

  @override
  String get nothingPlanned => 'Nothing planned. Enjoy your day!';

  @override
  String get allToToday => 'All to today';

  @override
  String get doToday => 'Do today';

  @override
  String get move => 'Move';

  @override
  String get sortBy => 'SORT BY';

  @override
  String get groupBy => 'GROUP BY';

  @override
  String get filterTasks => 'Filter tasks';

  @override
  String get manageCategories => 'Manage categories';

  @override
  String get savedTimetables => 'Saved timetables';

  @override
  String get syncWithCalendar => 'Sync with calendar';

  @override
  String get sectionGeneral => 'General';

  @override
  String get sectionPreferences => 'Preferences';

  @override
  String get sectionDataPrivacy => 'Data & privacy';

  @override
  String get sectionAbout => 'About';

  @override
  String get notificationsReminders => 'Notifications & Reminders';

  @override
  String get notificationsRemindersSub => 'Alerts, ringtones, reminders';

  @override
  String get theme => 'Theme';

  @override
  String get themeSub => 'Appearance & colors';

  @override
  String get syncCalendar => 'Sync Calendar';

  @override
  String get syncCalendarSub => 'Connect your calendars';

  @override
  String get oneWayCalendars => 'One-way Calendars';

  @override
  String get oneWayCalendarsSub => 'Copy tasks to or from a calendar';

  @override
  String get syncStatus => 'Sync Status';

  @override
  String get syncStatusSub => 'Last sync, problems, conflicts';

  @override
  String get widget => 'Widget';

  @override
  String get widgetSub => 'Home screen widget settings';

  @override
  String get dateTime => 'Date & Time';

  @override
  String get dateTimeSub => 'Format, timezone, first day';

  @override
  String get completionTone => 'Task Completion Tone';

  @override
  String get completionToneSub => 'Play sound on task done';

  @override
  String get completionAnimation => 'Task Completion Animation';

  @override
  String get completionAnimationSub => 'Show confetti animation';

  @override
  String get defaultCategory => 'Default Category';

  @override
  String get defaultCategorySub => 'For new tasks';

  @override
  String get removePastTasks => 'Remove Past Tasks';

  @override
  String get removePastTasksSub => 'Older past tasks are deleted automatically';

  @override
  String get language => 'Language';

  @override
  String get exportTasks => 'Export Tasks';

  @override
  String get exportTasksSub => 'CSV for spreadsheets, ICS for calendars';

  @override
  String get appLock => 'App Lock';

  @override
  String get appLockSub => 'Fingerprint, face or screen lock to open';

  @override
  String get about => 'About';

  @override
  String get widgetAppearance => 'Widget Appearance';

  @override
  String get widgetStyle => 'Widget Style';

  @override
  String get widgetContent => 'Widget Content';

  @override
  String get showCompletedTasks => 'Show Completed Tasks';

  @override
  String get priorityTasksOnly => 'Show Priority Tasks Only';

  @override
  String get priorityTasksOnlySub => 'Hides low-priority tasks';

  @override
  String get numberOfTasks => 'Number of Tasks';

  @override
  String get tasksToShow => 'Tasks to Show';

  @override
  String get addToHomeScreen => 'Add to home screen';

  @override
  String get todayWidget => 'Today widget';

  @override
  String get todayWidgetSub => 'Today\'s tasks with tick boxes';

  @override
  String get quickAddWidget => 'AI add widget';

  @override
  String get quickAddWidgetSub =>
      'Copy text, then tap: AI turns it into a task';

  @override
  String get widgetPinUnsupported =>
      'Your launcher can\'t add widgets from the app. Long-press the home screen and choose Widgets.';

  @override
  String get widgetResizeHint =>
      'To resize a widget, long-press it on the home screen. It shows fewer rows when short and hides times when narrow.';

  @override
  String get styleCompact => 'Compact';

  @override
  String get styleExpanded => 'Expanded';

  @override
  String get styleMinimal => 'Minimal';

  @override
  String widgetLeft(String count) {
    return '$count left';
  }

  @override
  String widgetHiddenLow(String count) {
    return '$count low-priority hidden';
  }

  @override
  String get widgetNothingDue => 'Nothing due today';

  @override
  String get widgetAllDone => 'All done!';

  @override
  String get widgetOverdue => 'Overdue';

  @override
  String get a11yMarkDone => 'Mark as done';

  @override
  String get a11yMarkNotDone => 'Mark as not done';

  @override
  String a11yTaskDone(String name) {
    return '$name, done';
  }

  @override
  String a11yTaskOpen(String name) {
    return '$name, not done';
  }

  @override
  String get a11yMoreOptions => 'More options';

  @override
  String get a11yStarred => 'Starred';

  @override
  String get a11yOpenMenu => 'Open menu';

  @override
  String get a11yRepeats => 'Repeats';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityLow => 'Low';

  @override
  String get tabAll => 'All';

  @override
  String get star => 'Star';

  @override
  String get unstar => 'Unstar';

  @override
  String get edit => 'Edit';

  @override
  String get splitIntoSteps => 'Split into steps';

  @override
  String get addTaskButton => 'Add Task';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get inTwoDays => 'In 2 days';

  @override
  String get nextWeek => 'Next week';

  @override
  String get stickyNotes => 'Sticky notes';

  @override
  String get newStickyNote => 'New sticky note';

  @override
  String get stickyNotesButton =>
      'Sticky notes (tap for a new note, hold for all notes)';

  @override
  String get noStickyNotes => 'No sticky notes yet';

  @override
  String get noStickyNotesHint =>
      'Jot something down. Swipe left and right to move between notes.';

  @override
  String get newNote => 'New note';

  @override
  String get noteHint => 'Write something…';

  @override
  String get pinToTasks => 'Pin to task list';

  @override
  String get unpinFromTasks => 'Unpin from task list';

  @override
  String get notePinned => 'Pinned to the task list';

  @override
  String get noteUnpinned => 'Removed from the task list';

  @override
  String get deleteNote => 'Delete note';

  @override
  String get noteDeleted => 'Note deleted';

  @override
  String noteCounter(int index, int count) {
    return '$index of $count';
  }

  @override
  String get pinnedNotes => 'Pinned notes';

  @override
  String openNote(String title) {
    return 'Open note: $title';
  }

  @override
  String get aiAddLabel => 'AI add';

  @override
  String aiAddWorking(String text) {
    return 'Adding “$text”…';
  }

  @override
  String aiAddDone(String name) {
    return 'Added “$name”';
  }

  @override
  String aiAddDoneWithoutAi(String name) {
    return 'Added “$name” (AI unavailable, so it was read without AI)';
  }

  @override
  String get aiAddNothingCopied =>
      'Nothing copied. Copy some text, then tap AI add.';

  @override
  String get screensStatsTitle => 'Productivity';

  @override
  String get screensStatsNoInsight =>
      'Keep adding and completing tasks to see your productivity insights.';

  @override
  String screensStatsBestDay(String day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$day is your most productive day with $_temp0 completed. Schedule your high-priority tasks then for best results.';
  }

  @override
  String get screensStatsStartAdding =>
      'Start adding tasks to track your progress!';

  @override
  String get screensStatsMotivation80 =>
      'Outstanding! You are on fire. Keep it up!';

  @override
  String get screensStatsMotivation60 =>
      'You are doing great! Keep up the good work.';

  @override
  String get screensStatsMotivation40 =>
      'Good progress! Push a little harder to hit your goals.';

  @override
  String get screensStatsMotivationLow =>
      'Stay focused! Tackle your high-priority tasks first.';

  @override
  String get screensStatsNotAvailable => 'N/A';

  @override
  String get screensStatsCompletedBadge => 'COMPLETED';

  @override
  String get screensStatsCompletedInPast => 'Completed In Past';

  @override
  String get screensStatsMissedInPast => 'Missed In Past';

  @override
  String get screensStatsPerformanceInsight => 'Performance Insight';

  @override
  String get screensStatsMissedTasks => 'Missed Tasks';

  @override
  String get screensStatsPendingTasks => 'Pending Tasks';

  @override
  String get screensStatsPendingByPriority => 'Pending by Priority';

  @override
  String get screensStatsWeeklyProgress => 'Weekly Progress';

  @override
  String get screensStatsPendingByCategory => 'Pending by Category';

  @override
  String get screensStatsNoPending => 'No pending tasks';

  @override
  String screensStatsPendingTotal(int count) {
    return 'Pending Tasks : $count';
  }

  @override
  String screensStatsMissedTotal(int count) {
    return 'Missed Tasks : $count';
  }

  @override
  String screensBinRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks restored.',
      one: 'Task restored.',
    );
    return '$_temp0';
  }

  @override
  String get screensBinDeleteForeverTitle => 'Delete forever?';

  @override
  String screensBinDeleteForeverBody(String name) {
    return '\"$name\" will be removed for good. This cannot be undone.';
  }

  @override
  String get screensBinDelete => 'Delete';

  @override
  String get screensBinEmptyTitle => 'Empty Recently deleted?';

  @override
  String screensBinEmptyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks will be removed for good.',
      one: '1 task will be removed for good.',
    );
    return '$_temp0 This cannot be undone.';
  }

  @override
  String get screensBinEmpty => 'Empty';

  @override
  String get screensAgoJustNow => 'just now';

  @override
  String screensAgoMinutes(int count) {
    return '$count min ago';
  }

  @override
  String screensAgoHours(int count) {
    return '$count h ago';
  }

  @override
  String get screensAgoYesterday => 'yesterday';

  @override
  String screensAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get screensNoDate => 'No date';

  @override
  String get screensBinRestoreAll => 'Restore all';

  @override
  String get screensBinNothingHere => 'Nothing here';

  @override
  String screensBinEmptyHint(int days) {
    return 'Tasks you delete, here or in a synced calendar, stay here for $days days.';
  }

  @override
  String screensBinRemovedAfter(int days) {
    return 'Tasks are removed for good after $days days.';
  }

  @override
  String screensBinEntryMeta(String source, String ago, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$source $ago · $_temp0';
  }

  @override
  String get screensBinRestore => 'Restore';

  @override
  String get screensBinDeleteForever => 'Delete forever';

  @override
  String get screensDeletedInGoogle => 'Deleted in Google Calendar';

  @override
  String get screensDeletedInOutlook => 'Deleted in Outlook';

  @override
  String get screensDeletedInPhone => 'Deleted in the phone calendar';

  @override
  String get screensDeletedInApp => 'Deleted in the app';

  @override
  String get screensIcsTitle => 'Import Tasks from .ics';

  @override
  String get screensIcsNoTasksFound => 'No tasks found';

  @override
  String get screensIcsNoTasksYet => 'No tasks yet';

  @override
  String get screensIcsFileHasNoTasks => 'The selected .ics file has no tasks.';

  @override
  String get screensIcsSelectHint =>
      'Select an .ics file to import tasks from a calendar export.';

  @override
  String get screensIcsChooseAnother => 'Choose another file';

  @override
  String get screensIcsSelectFile => 'Select .ics file';

  @override
  String screensIcsTasksFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks found',
      one: '1 task found',
    );
    return '$_temp0';
  }

  @override
  String get screensIcsMarkAs => 'Mark these tasks as';

  @override
  String get screensIcsStarTasks => 'Star these tasks';

  @override
  String get screensIcsCategory => 'Task category';

  @override
  String get screensIcsRemindBefore => 'Remind before';

  @override
  String get screensIcsRepeat => 'Repeat';

  @override
  String get screensIcsPriority => 'Task priority';

  @override
  String get screensIcsImport => 'Import to Tasks';

  @override
  String screensIcsDue(String date) {
    return 'Due: $date';
  }

  @override
  String get screensIcsUntitledEvent => 'Untitled Event';

  @override
  String screensIcsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks imported successfully!',
      one: '1 task imported successfully!',
    );
    return '$_temp0';
  }

  @override
  String get screensCalendarMonth => 'Month';

  @override
  String get screensCalendarWeek => 'Week';

  @override
  String get screensFilesSortBy => 'Sort by';

  @override
  String get screensFilesView => 'View';

  @override
  String get screensFilesListView => 'List View';

  @override
  String get screensFilesTilesView => 'Tiles View';

  @override
  String screensFileBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bytes',
      one: '1 byte',
    );
    return '$_temp0';
  }

  @override
  String get screensFileRenamed => 'File Renamed';

  @override
  String get screensFileDeleted => 'File deleted';

  @override
  String get screensFileShare => 'Share';

  @override
  String get screensFileRename => 'Rename';

  @override
  String get screensFileDelete => 'Delete';

  @override
  String get screensFileRenameTitle => 'Rename File';

  @override
  String get screensFileNewName => 'New file name';

  @override
  String get screensFileShareText => 'Check this file!';

  @override
  String get screensFilesSelectTitle => 'Select Timetable Files';

  @override
  String screensFilesSupportedTypes(String types) {
    return 'Supported file types : $types';
  }

  @override
  String get screensFilesAdd => 'Add Files';

  @override
  String screensFilesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files selected',
      one: '1 file selected',
    );
    return '$_temp0';
  }

  @override
  String get screensFilesDone => 'Done';

  @override
  String get screensBackupDamaged => 'The backup file is damaged.';

  @override
  String get screensBackupNotBackup => 'This is not a To-Do backup file.';

  @override
  String get screensBackupTooNew =>
      'This backup was made by a newer version of the app. Update the app first.';

  @override
  String get screensCleanupNever => 'Never remove';

  @override
  String screensCleanupKeepLatest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Keep latest $count tasks',
      one: 'Keep latest task',
    );
    return '$_temp0';
  }

  @override
  String get screensNotifTaskReminder => 'Task Reminder';

  @override
  String get screensNotifActionDone => 'Done';

  @override
  String get screensNotifActionSnooze => 'Snooze 10 min';

  @override
  String get screensNotifRationale =>
      'To remind you on time, the app needs permission to send notifications.';

  @override
  String get screensNotifRationaleTask =>
      'To remind you about this task on time, the app needs permission to send notifications.';

  @override
  String get screensNotifDenied =>
      'Notification permission denied. Enable it in Settings.';

  @override
  String get screensNotifEnableTitle => 'Enable Notifications?';

  @override
  String get screensNotifNotNow => 'Not Now';

  @override
  String get screensNotifContinue => 'Continue';

  @override
  String get screensNotifChannelHigh => 'High Priority Task Notifications';

  @override
  String get screensNotifChannelHighDesc =>
      'Notifications for high priority to-do tasks';

  @override
  String get screensNotifChannelMedium => 'Medium Priority Task Notifications';

  @override
  String get screensNotifChannelMediumDesc =>
      'Notifications for medium priority to-do tasks';

  @override
  String get screensNotifChannelLow => 'Low Priority Task Notifications';

  @override
  String get screensNotifChannelLowDesc =>
      'Notifications for low priority to-do tasks';

  @override
  String get screensNotifChannelDefault => 'Task Notifications';

  @override
  String get screensNotifChannelDefaultDesc => 'Notifications for to-do tasks';

  @override
  String get screensNotifMorningTitle => 'Good morning!';

  @override
  String get screensNotifMorningBody =>
      'Here is your plan for today. Tap to review your tasks.';

  @override
  String get screensNotifEveningTitle => 'Evening Review';

  @override
  String get screensNotifEveningBody =>
      'How did today go? Tap to review what you completed.';

  @override
  String get screensNotifOverviewTitle => 'Daily Task Overview';

  @override
  String get screensNotifOverviewBody =>
      'Here is a look at your tasks for today.';

  @override
  String get settingsGuestUser => 'Guest User';

  @override
  String get settingsGoogleAccount => 'Google Account';

  @override
  String get settingsLocalAccount => 'Local account';

  @override
  String get settingsBadgeSignedIn => 'Signed In';

  @override
  String get settingsBadgeLocal => 'Local';

  @override
  String get settingsManageAccount => 'Manage Account';

  @override
  String settingsVersionFooter(String version, String build) {
    return 'TaskFlow v$version · Build $build';
  }

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsPastNever => 'Never';

  @override
  String settingsPastLatest(int count) {
    return 'Latest $count';
  }

  @override
  String get settingsPastOptionNever => 'Never remove';

  @override
  String settingsPastOptionKeep(int count) {
    return 'Keep latest $count tasks';
  }

  @override
  String settingsBinKeptDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted tasks are kept for $count days',
      one: 'Deleted tasks are kept for 1 day',
    );
    return '$_temp0';
  }

  @override
  String get settingsAppLockNoScreenLock =>
      'Set up a screen lock or fingerprint on this phone first.';

  @override
  String get settingsAppLockConfirmOn => 'Confirm to turn on App lock';

  @override
  String get settingsAppLockConfirmOff => 'Confirm to turn off App lock';

  @override
  String get settingsUnlockPrompt => 'Unlock your tasks';

  @override
  String get settingsLockedTitle => 'Tasks are locked';

  @override
  String get settingsLockedBody =>
      'Use your fingerprint, face or screen lock to open the app.';

  @override
  String get settingsUnlock => 'Unlock';

  @override
  String get settingsExportCsvTitle => 'Spreadsheet (CSV)';

  @override
  String get settingsExportCsvSub => 'Every task, for Excel or Google Sheets';

  @override
  String get settingsExportIcsTitle => 'Calendar (ICS)';

  @override
  String get settingsExportIcsSub => 'Tasks with a date, for any calendar app';

  @override
  String get settingsExportNoTasks => 'There are no tasks to export.';

  @override
  String settingsExportSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exported $count tasks. $skipped without a date were left out.',
      one: 'Exported 1 task. $skipped without a date were left out.',
    );
    return '$_temp0';
  }

  @override
  String settingsExportFailed(String error) {
    return 'Could not export: $error';
  }

  @override
  String settingsRemovePastTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Remove $count past tasks?',
      one: 'Remove 1 past task?',
    );
    return '$_temp0';
  }

  @override
  String settingsRemovePastBody(int count, int keep) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Only the latest $keep past tasks will be kept. The $count oldest will be deleted now and this cannot be undone.',
      one:
          'Only the latest $keep past tasks will be kept. The oldest one will be deleted now and this cannot be undone.',
    );
    return '$_temp0';
  }

  @override
  String get settingsRemove => 'Remove';

  @override
  String settingsRemovedPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Removed $count past tasks',
      one: 'Removed 1 past task',
    );
    return '$_temp0';
  }

  @override
  String get settingsSearch => 'Search';

  @override
  String get settingsNotifPermissionRationale =>
      'To send your daily summaries, the app needs permission to send notifications.';

  @override
  String get settingsNotificationsTitle => 'Notifications';

  @override
  String get settingsReminderDefaults => 'Reminder Defaults';

  @override
  String get settingsReminderDefaultTime => 'Task Reminder Default Time';

  @override
  String get settingsReminderDefaultType => 'Default Task Reminder Type';

  @override
  String get settingsReminderType => 'Reminder Type';

  @override
  String get settingsReminderNone => 'No reminder';

  @override
  String get settingsReminderMinutes => 'Minutes';

  @override
  String get settingsReminderHours => 'Hours';

  @override
  String get settingsReminderDays => 'Days';

  @override
  String get settingsReminderWeeks => 'Weeks';

  @override
  String get settingsSounds => 'Sounds';

  @override
  String get settingsNotifRingtone => 'Default Notification Ringtone';

  @override
  String get settingsAlarmRingtone => 'Default Alarm Ringtone';

  @override
  String get settingsDefaultNotificationTone => 'Default Notification';

  @override
  String get settingsDefaultAlarmTone => 'Default Alarm';

  @override
  String get settingsBehavior => 'Behavior';

  @override
  String get settingsLockScreenReminder => 'Screen Lock Task Reminder';

  @override
  String get settingsLockScreenReminderSub => 'Show on lock screen';

  @override
  String get settingsQuickAddNotif => 'Add Tasks from Notification Bar';

  @override
  String get settingsQuickAddNotifSub => 'Quick-add from pull-down';

  @override
  String get settingsTaskOverview => 'Task Overview';

  @override
  String get settingsTaskOverviewSub => 'Daily summary notification';

  @override
  String get settingsMorningPlan => 'Morning Plan';

  @override
  String get settingsMorningPlanSub => 'Daily morning briefing';

  @override
  String get settingsEveningReview => 'Evening Review';

  @override
  String get settingsEveningReviewSub => 'End-of-day recap';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAccentColor => 'Accent Color';

  @override
  String get settingsAccentColorHint =>
      'Used for buttons, highlights, toggles and charts.';

  @override
  String get settingsDateTimePrefs => 'Date & Time Preferences';

  @override
  String get settingsFirstDayOfWeek => 'First Day of Week';

  @override
  String get settingsSystemDefault => 'System Default';

  @override
  String get settingsTimeFormat => 'Time Format';

  @override
  String get settingsTime12h => '12 hour';

  @override
  String get settingsTime24h => '24 hour';

  @override
  String get settingsDateFormat => 'Date Format';

  @override
  String get settingsDefaultDueDate => 'Default Due Date';

  @override
  String get settingsNoDefault => 'No default';

  @override
  String get settingsTimeZone => 'Time Zone';

  @override
  String get settingsAccountTitle => 'Account';

  @override
  String get settingsAccountSynced => 'Account synced';

  @override
  String get settingsChangePassword => 'Change Password';

  @override
  String get settingsChangePasswordSoon => 'Change password coming soon';

  @override
  String get settingsManageDevices => 'Manage Devices';

  @override
  String get settingsManageDevicesSoon => 'Manage devices coming soon';

  @override
  String get settingsSignOut => 'Sign Out';

  @override
  String get settingsResetAppData => 'Reset App Data';

  @override
  String get settingsResetTitle => 'Reset App Data?';

  @override
  String get settingsResetBody =>
      'This will permanently delete all tasks and calendar data. This cannot be undone.';

  @override
  String get settingsReset => 'Reset';

  @override
  String settingsAboutVersion(String version, String build) {
    return 'Version $version (Build $build)';
  }

  @override
  String get settingsFaq => 'FAQ';

  @override
  String get settingsOpeningFaq => 'Opening FAQ…';

  @override
  String get settingsFeedback => 'Feedback';

  @override
  String get settingsOpeningFeedback => 'Opening feedback form…';

  @override
  String get settingsShareApp => 'Share App';

  @override
  String get settingsShareLinkCopied => 'Share link copied!';

  @override
  String get settingsFollowUs => 'Follow Us';

  @override
  String get settingsOpeningSocial => 'Opening social page…';

  @override
  String get settingsPrivacyPolicy => 'Privacy Policy';

  @override
  String get settingsOpeningPrivacy => 'Opening Privacy Policy…';

  @override
  String get settingsMadeWith => 'Made with ♥ by TaskFlow Team';

  @override
  String get settingsCopyright => '© 2025 TaskFlow Inc. All rights reserved.';

  @override
  String get syncProviderGoogleCalendar => 'Google Calendar';

  @override
  String get syncProviderOutlookCalendar => 'Outlook Calendar';

  @override
  String get syncProviderGoogleDrive => 'Google Drive';

  @override
  String get syncProviderDeviceCalendar => 'Device calendar';

  @override
  String get syncDeviceCalendarPermissionNeeded =>
      'Calendar permission is needed to use the device calendar.';

  @override
  String get syncCalendarFallbackName => 'Calendar';

  @override
  String syncCouldNotOpen(String name) {
    return 'Could not open $name.';
  }

  @override
  String syncNoOtherCalendars(String name) {
    return 'No other calendars found in $name.';
  }

  @override
  String syncCouldNotReachRetryLater(String name) {
    return 'Could not reach $name. It will be retried on the next sync.';
  }

  @override
  String syncOneWayUpResult(String name, int created, int updated) {
    return '$name: $created added, $updated updated';
  }

  @override
  String syncOneWayDownResult(String name, int created, int updated) {
    String _temp0 = intl.Intl.pluralLogic(
      created,
      locale: localeName,
      other: '$created tasks',
      one: '1 task',
    );
    return '$name: $_temp0 added, $updated updated';
  }

  @override
  String syncOneWayStopTitle(String name) {
    return 'Stop using $name?';
  }

  @override
  String get syncOneWayStopUpBody =>
      'Tasks will no longer be copied to this calendar. Events already there are kept.';

  @override
  String get syncOneWayStopDownBody =>
      'Events from this calendar will no longer be copied into the app. Tasks already copied are kept.';

  @override
  String get syncStop => 'Stop';

  @override
  String get syncOneWayIntro =>
      'Copy tasks in one direction only. This is separate from Calendar Sync and works with any of your calendars except the TodApp calendar.';

  @override
  String get syncOneWayUpTitle => 'App → calendar';

  @override
  String get syncOneWayDownTitle => 'Calendar → app';

  @override
  String get syncOneWayUpSubtitle =>
      'Every task is copied to the calendar. Changes made in the calendar are overwritten and never come back to the app. Your own events in that calendar are left alone.';

  @override
  String get syncOneWayDownSubtitle =>
      'Every event becomes a task, and changes made in the calendar update it. The app never writes to the calendar. They are not copied to other calendars of the same provider, which already show them.';

  @override
  String get syncAddCalendar => 'Add a calendar';

  @override
  String get syncNoneYet => 'None yet';

  @override
  String get syncOneWayDownHint =>
      'Events in the calendar you pick become tasks in the app.';

  @override
  String get syncOneWayUpHint =>
      'All your tasks are copied into the calendar you pick.';

  @override
  String get syncOneWayNowUp => 'Now: app → calendar (will be replaced)';

  @override
  String get syncOneWayNowDown => 'Now: calendar → app (will be replaced)';

  @override
  String get syncNoWritableCalendars => 'No calendars you can write to.';

  @override
  String get syncAdd => 'Add';

  @override
  String get syncPermissionGoogleCalendar =>
      'see your calendars and add or change events in them';

  @override
  String get syncPermissionGoogleDrive => 'save and restore your backup file';

  @override
  String get syncPermissionOutlookCalendar => 'read and change your calendar';

  @override
  String syncProblemCancelled(String service) {
    return '$service sign-in was cancelled.';
  }

  @override
  String get syncProblemWhatToDo => 'What to do';

  @override
  String syncProblemDetails(String detail) {
    return 'Details: $detail';
  }

  @override
  String get syncClose => 'Close';

  @override
  String get syncSignInAgain => 'Sign in again';

  @override
  String get syncTryAgain => 'Try again';

  @override
  String syncSignedInAgain(String service) {
    return 'Signed in to $service again.';
  }

  @override
  String syncCouldNotSignIn(String service) {
    return 'Could not sign in to $service. Check your connection and try again.';
  }

  @override
  String get syncProblemAllowButton => 'Allow';

  @override
  String get syncProblemAcceptButton => 'Accept';

  @override
  String syncProblemPermissionTitle(String service) {
    return 'Permission needed for $service';
  }

  @override
  String syncProblemPermissionBody(String account, String permission) {
    return 'You are signed in, but $account has not given this app permission to $permission. This happens when the permission screen was skipped, a box was left unticked, or the app now asks for something new.';
  }

  @override
  String get syncProblemStepSignInAgain =>
      'Tap \"Sign in again\" and choose your account.';

  @override
  String syncProblemStepKeepPermissions(String account, String button) {
    return 'On the $account screen, keep every permission ticked and tap \"$button\".';
  }

  @override
  String get syncProblemStepTasksStay =>
      'Your tasks stay on this device while you do this.';

  @override
  String syncProblemExpiredTitle(String service) {
    return 'Please sign in to $service again';
  }

  @override
  String syncProblemExpiredBody(String account) {
    return 'The saved sign-in is no longer accepted. This happens after a long time without use, a password change, or when access was removed in your $account account.';
  }

  @override
  String syncProblemStepApprove(String account) {
    return 'Approve the permissions on the $account screen.';
  }

  @override
  String get syncProblemStepTasksEventsStay =>
      'Your tasks and saved events stay on this device.';

  @override
  String get syncProblemOfflineTitle => 'No internet connection';

  @override
  String syncProblemOfflineBody(String service) {
    return 'The app could not reach $service. Nothing was lost; saved events are still shown.';
  }

  @override
  String get syncProblemStepCheckConnection =>
      'Check that Wi-Fi or mobile data is on.';

  @override
  String get syncProblemStepTryAgain => 'Tap \"Try again\".';

  @override
  String syncProblemOtherTitle(String service) {
    return '$service did not respond as expected';
  }

  @override
  String get syncProblemOtherBody =>
      'Something went wrong that the app could not identify. Your tasks are safe.';

  @override
  String syncProblemStepSignOutSupport(String account) {
    return 'If it keeps happening, sign out of $account in the app, sign in again, and send the details below to support.';
  }

  @override
  String get syncStatusTwoWaySubtitle => 'Two-way sync · TodApp calendar';

  @override
  String syncStatusSyncedSummary(int app, int calendars) {
    String _temp0 = intl.Intl.pluralLogic(
      app,
      locale: localeName,
      other: '$app changes',
      one: '1 change',
    );
    return 'Synced. $_temp0 in the app, $calendars in calendars.';
  }

  @override
  String syncStatusSyncedWithProblems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Synced with $count problems.',
      one: 'Synced with 1 problem.',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusAllowCalendarAccess =>
      'Allow calendar access for this app in Android Settings.';

  @override
  String get syncAgoNever => 'never';

  @override
  String get syncAgoJustNow => 'just now';

  @override
  String syncAgoMinutes(int count) {
    return '$count min ago';
  }

  @override
  String syncAgoHours(int count) {
    return '$count h ago';
  }

  @override
  String syncAgoDays(int count) {
    return '$count d ago';
  }

  @override
  String get syncStatusErrorSignedOut => 'Signed out. Sign in again';

  @override
  String get syncStatusErrorPermission => 'Permission needed';

  @override
  String get syncStatusErrorCancelled => 'Sign-in was cancelled';

  @override
  String get syncStatusErrorOther => 'Something went wrong';

  @override
  String get syncStatusTitle => 'Sync status';

  @override
  String get syncSyncing => 'Syncing…';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncStatusCalendars => 'Calendars';

  @override
  String get syncStatusNoCalendars =>
      'No calendars are synced. Turn on Calendar Sync or add a one-way calendar in Settings.';

  @override
  String syncStatusLastOk(String when) {
    return 'Last successful sync: $when';
  }

  @override
  String get syncStatusBackgroundSync => 'Background sync';

  @override
  String get syncStatusBackgroundTitle => 'Sync while the app is closed';

  @override
  String get syncStatusBackgroundSubtitle =>
      'About once an hour, when online. Sign-ins that need the app open are retried when you open it.';

  @override
  String get syncStatusConflicts => 'Conflicts';

  @override
  String get syncClear => 'Clear';

  @override
  String get syncStatusConflictsHelp =>
      'When a task was changed in the app and in a calendar at the same time, the newer change was kept. Check these if something looks wrong.';

  @override
  String get syncStatusNoConflicts => 'No conflicts.';

  @override
  String get syncFix => 'Fix';

  @override
  String get syncCalendarSyncTitle => 'Calendar Sync';

  @override
  String get syncSelectMethod => 'Select sync method';

  @override
  String get syncCalendarSyncIntro =>
      'Connect your tasks to a calendar so they appear as events. You can enable multiple providers.';

  @override
  String get syncNotSyncedYet => 'Not synced yet';

  @override
  String syncLastSynced(String when) {
    return 'Last synced $when';
  }

  @override
  String get syncNoCalendarsSelected => 'No calendars selected';

  @override
  String syncCalendarsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count calendars selected for sync',
      one: '1 calendar selected for sync',
    );
    return '$_temp0';
  }

  @override
  String get syncImportEventsTitle => 'Import events';

  @override
  String get syncImportEventsDescription =>
      'Copy events from these calendars into your task list as editable tasks.';

  @override
  String get syncImportAction => 'Import';

  @override
  String get syncViewOnlyTitle => 'View-only events';

  @override
  String get syncViewOnlyDescription =>
      'Show events from these calendars in your task list without importing them.';

  @override
  String get syncShowEventsAction => 'Show events';

  @override
  String get syncGooglePageTitle => 'Sync Google Calendars';

  @override
  String get syncOutlookPageTitle => 'Sync Outlook Calendars';

  @override
  String get syncDevicePageTitle => 'Sync Device Calendars';

  @override
  String syncConnectedAs(String account) {
    return 'Connected as $account';
  }

  @override
  String get syncUnnamedCalendar => 'Unnamed Calendar';

  @override
  String get syncUnknownAccount => 'Unknown account';

  @override
  String get syncOnThisDevice => 'On this device';

  @override
  String get syncDeviceCalendarInSentence => 'device calendar';

  @override
  String get syncNoCalendarsFound => 'No calendars found';

  @override
  String get syncTasksTitle => 'Sync tasks';

  @override
  String syncTasksDescription(String calendar) {
    return 'Keep your task list and $calendar up to date together.';
  }

  @override
  String get syncTasksToCalendar => 'Sync tasks to calendar';

  @override
  String get syncTasksToCalendarHelp =>
      'A new calendar \"TodApp\" is used for syncing. Only upcoming tasks are synced; past tasks are not.';

  @override
  String get syncCalendarAccessBlockedTitle => 'Calendar Access Blocked';

  @override
  String get syncCalendarAccessBlockedBody =>
      'Calendar access was denied. Please enable it in Settings to sync your tasks.';

  @override
  String get syncNotNow => 'Not Now';

  @override
  String get syncOpenSettings => 'Open Settings';

  @override
  String get syncCalendarAccessRequiredTitle => 'Calendar Access Required';

  @override
  String get syncCalendarAccessRequiredBody =>
      'To sync your tasks with your device calendar, the app needs calendar access.';

  @override
  String get syncGrantAccess => 'Grant Access';

  @override
  String get syncNoCalendarsOnDevice => 'No calendars found on this device.';

  @override
  String get syncDeviceCalendarAccessFailed =>
      'Could not access the device calendar. Please try again.';

  @override
  String get syncProviderDeviceCalendarTitle => 'Device Calendar';

  @override
  String get syncConnected => 'Connected';

  @override
  String get syncNotConnected => 'Not connected';

  @override
  String get syncDeviceCardDescription =>
      'Sync tasks with your device\'s built-in calendar app.';

  @override
  String get syncNoGoogleCalendars =>
      'No Google calendars found on this account.';

  @override
  String get syncGoogleCardDescription =>
      'Push tasks to Google Calendar as events. Changes sync automatically.';

  @override
  String get syncOutlookAccount => 'Outlook Account';

  @override
  String get syncNoOutlookCalendars =>
      'No Outlook calendars found on this account.';

  @override
  String get syncOutlookCardDescription =>
      'Sync tasks with your Microsoft Outlook calendar.';

  @override
  String get syncEnableSync => 'Enable sync';

  @override
  String get syncManage => 'Manage';

  @override
  String get syncUntitledEvent => 'Untitled Event';

  @override
  String get syncBackupNever => 'Never';

  @override
  String get syncBackupFinished => 'Backup finished.';

  @override
  String get syncNoBackupFound =>
      'No backup found on Google Drive for this account.';

  @override
  String get syncRestoreTitle => 'Restore backup?';

  @override
  String syncRestoreBody(int backupCount, int currentCount, int days) {
    return 'The backup has $backupCount tasks. It replaces the $currentCount tasks on this phone. Tasks added since the backup are removed, also from your synced calendars; they stay in Recently deleted for $days days.';
  }

  @override
  String syncRestoreBodyDated(
    String date,
    int backupCount,
    int currentCount,
    int days,
  ) {
    return 'The backup from $date has $backupCount tasks. It replaces the $currentCount tasks on this phone. Tasks added since the backup are removed, also from your synced calendars; they stay in Recently deleted for $days days.';
  }

  @override
  String get syncRestore => 'Restore';

  @override
  String syncRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restored $count tasks.',
      one: 'Restored 1 task.',
    );
    return '$_temp0';
  }

  @override
  String syncRestoreFailed(String error) {
    return 'Could not restore the backup: $error';
  }

  @override
  String get syncWhichBackup => 'Which backup?';

  @override
  String get syncLatestBackup => 'Latest backup';

  @override
  String syncBackupTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get syncDailyCopy => 'Daily copy';

  @override
  String get syncSignOut => 'Sign out';

  @override
  String get syncSignInWithGoogle => 'Sign In with Google';

  @override
  String get syncNotSignedIn => 'Not Signed In!';

  @override
  String get syncBackup => 'Backup';

  @override
  String get syncAutoBackupTitle => 'Auto Back Up With Google Drive';

  @override
  String syncAutoBackupSubtitle(int days) {
    return 'Backs up your tasks to Google Drive once a day, even when the app is closed. The last $days days are kept.';
  }

  @override
  String get syncLastBackup => 'Last backup';

  @override
  String get taskEditCreateTaskButton => 'Create Task';

  @override
  String get taskEditApply => 'Apply';

  @override
  String get taskEditTitleNew => 'Create New Task';

  @override
  String get taskEditTitleEdit => 'Edit Task';

  @override
  String get taskEditFromTemplate => 'From template';

  @override
  String get taskEditNameLabel => 'Task name or prompt text';

  @override
  String get taskEditNameHint => 'What needs doing?';

  @override
  String get taskEditNoteLabel => 'Task note';

  @override
  String get taskEditNoteHint => 'Add details (optional)';

  @override
  String get taskEditSubtasks => 'Subtasks';

  @override
  String get taskEditAddSubtask => 'Add subtask';

  @override
  String get taskEditAddSubtaskTitle => 'Add Subtask';

  @override
  String get taskEditEditSubtask => 'Edit Subtask';

  @override
  String get taskEditSubtaskName => 'Subtask Name';

  @override
  String get taskEditSelectDueDate => 'Select Due Date';

  @override
  String get taskEditSelectDueTime => 'Select Due Time';

  @override
  String taskEditDueDateValue(String date) {
    return 'Due Date: $date';
  }

  @override
  String taskEditDueTimeValue(String time) {
    return 'Due Time: $time';
  }

  @override
  String get taskEditAdd => 'Add';

  @override
  String get taskEditDueDate => 'Due date';

  @override
  String get taskEditCalendarMonth => 'Month';

  @override
  String get taskEditCalendarTwoWeeks => '2 weeks';

  @override
  String get taskEditCalendarWeek => 'Week';

  @override
  String get taskEditSetTime => 'Set time';

  @override
  String get taskEditStarTask => 'Star this task';

  @override
  String get taskEditRemindBefore => 'Remind before';

  @override
  String get taskEditRepeat => 'Repeat';

  @override
  String get taskEditPriority => 'Priority';

  @override
  String get taskEditCategory => 'Category';

  @override
  String get taskEditCategoryNone => 'None';

  @override
  String get taskEditCategoryWork => 'Work';

  @override
  String get taskEditCategoryPersonal => 'Personal';

  @override
  String get taskEditCategoryStudy => 'Study';

  @override
  String get taskEditCategoryOthers => 'Others';

  @override
  String get taskEditReminderMinutes => 'minutes';

  @override
  String get taskEditReminderHours => 'hours';

  @override
  String get taskEditReminderDays => 'days';

  @override
  String get taskEditReminderWeeks => 'weeks';

  @override
  String get taskEditReminderNone => 'none';

  @override
  String get taskEditRepeatNone => 'None';

  @override
  String get taskEditRepeatDaily => 'Daily';

  @override
  String get taskEditRepeatWeekly => 'Weekly';

  @override
  String get taskEditRepeatMonthly => 'Monthly';

  @override
  String get taskEditRepeatYearly => 'Yearly';

  @override
  String get taskEditRepeatCustom => 'Custom…';

  @override
  String get taskEditRuleDaily => 'Daily';

  @override
  String taskEditRuleEveryNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String get taskEditRuleEveryWeekday => 'Every weekday';

  @override
  String taskEditRuleWeeklyOn(String days) {
    return 'Weekly on $days';
  }

  @override
  String taskEditRuleEveryNWeeksOn(int count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count weeks on $days',
      one: 'Weekly on $days',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleMonthlyOnNth(String ordinal, String weekday) {
    return 'Monthly on the $ordinal $weekday';
  }

  @override
  String taskEditRuleEveryNMonthsOnNth(
    int count,
    String ordinal,
    String weekday,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count months on the $ordinal $weekday',
      one: 'Monthly on the $ordinal $weekday',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleMonthlyOnDay(int day) {
    return 'Monthly on day $day';
  }

  @override
  String taskEditRuleEveryNMonthsOnDay(int count, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count months on day $day',
      one: 'Monthly on day $day',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleYearlyOn(String date) {
    return 'Yearly on $date';
  }

  @override
  String taskEditRuleEveryNYearsOn(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count years on $date',
      one: 'Yearly on $date',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleTimes(int count, String rule) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$rule, $count times',
      one: '$rule, 1 time',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleUntil(String rule, String date) {
    return '$rule, until $date';
  }

  @override
  String get taskEditOrdinal1 => '1st';

  @override
  String get taskEditOrdinal2 => '2nd';

  @override
  String get taskEditOrdinal3 => '3rd';

  @override
  String get taskEditOrdinal4 => '4th';

  @override
  String get taskEditOrdinalLast => 'last';

  @override
  String get taskEditCustomRepeat => 'Custom repeat';

  @override
  String taskEditEveryNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count weeks',
      one: 'Every week',
    );
    return '$_temp0';
  }

  @override
  String taskEditEveryNMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count months',
      one: 'Every month',
    );
    return '$_temp0';
  }

  @override
  String taskEditEveryNYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count years',
      one: 'Every year',
    );
    return '$_temp0';
  }

  @override
  String get taskEditFewer => 'Fewer';

  @override
  String get taskEditMore => 'More';

  @override
  String taskEditOnDay(int day) {
    return 'On day $day';
  }

  @override
  String taskEditOnNthWeekday(String ordinal, String weekday) {
    return 'On the $ordinal $weekday';
  }

  @override
  String get taskEditEnds => 'Ends';

  @override
  String get taskEditNever => 'Never';

  @override
  String get taskEditOnADate => 'On a date';

  @override
  String taskEditOnDate(String date) {
    return 'On $date';
  }

  @override
  String taskEditAfterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'After $count times',
      one: 'After 1 time',
    );
    return '$_temp0';
  }

  @override
  String taskEditNextDates(String dates) {
    return 'Next: $dates';
  }

  @override
  String get taskEditDone => 'Done';

  @override
  String get taskEditAiNotSetUp => 'AI is not set up in this build yet.';

  @override
  String get taskEditAiTurnedOff =>
      'AI is turned off for now. Try again later.';

  @override
  String get taskEditAiSuggestionsFailed =>
      'Could not get suggestions. Check your connection.';

  @override
  String get taskEditTryAgain => 'Try again';

  @override
  String get taskEditThinkingOfSteps => 'Thinking of steps…';

  @override
  String get taskEditNoNewSteps => 'No new steps were suggested.';

  @override
  String taskEditStepsSuggestedFor(String name) {
    return 'Suggested for “$name”. Untick the ones you don’t want.';
  }

  @override
  String taskEditAddSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count steps',
      one: 'Add 1 step',
    );
    return '$_temp0';
  }

  @override
  String taskEditStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get taskEditCreateFromTemplate => 'Create from template';

  @override
  String get taskEditNoTemplates =>
      'No templates yet. Long-press a task and choose “Save as template”.';

  @override
  String get taskEditDeleteTemplate => 'Delete template';

  @override
  String get taskEditDeleteRepeatingTask => 'Delete repeating task';

  @override
  String get taskEditEditRepeatingTask => 'Edit repeating task';

  @override
  String taskEditRepeatingTaskTitle(String action) {
    return '$action repeating task';
  }

  @override
  String get taskEditThisOccurrence => 'This occurrence';

  @override
  String get taskEditThisAndFollowing => 'This and following';

  @override
  String get taskEditAllOccurrences => 'All occurrences';

  @override
  String get taskEditDelete => 'Delete';

  @override
  String get taskEditNewCategoryName => 'New category name';

  @override
  String get taskEditAddCategory => 'Add category';

  @override
  String get taskEditHideCategory => 'Hide category';

  @override
  String get taskEditUnhideCategory => 'Unhide category';

  @override
  String get taskEditEditCategory => 'Edit Category';

  @override
  String get taskEditCategoryName => 'Category name';

  @override
  String get taskEditUnhide => 'Unhide';

  @override
  String get taskEditClose => 'Close';

  @override
  String taskEditFileBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bytes',
      one: '1 byte',
    );
    return '$_temp0';
  }

  @override
  String taskEditPlanOnToday(String name) {
    return '\"$name\" is on today';
  }

  @override
  String taskEditPlanMovedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moved $count tasks to today',
      one: 'Moved 1 task to today',
    );
    return '$_temp0';
  }

  @override
  String taskEditPlanMovedTo(String name, String date) {
    return '\"$name\" moved to $date';
  }

  @override
  String get taskEditPlanNoDate => 'No date';

  @override
  String get taskEditGoodMorning => 'Good morning';

  @override
  String get taskEditGoodAfternoon => 'Good afternoon';

  @override
  String get taskEditGoodEvening => 'Good evening';

  @override
  String get taskEditPlanSuggested => 'Suggested';

  @override
  String get taskEditPlanSuggestedHint =>
      'Coming up soon or without a date. Pull one into today?';

  @override
  String get taskListUpcoming => 'Upcoming';

  @override
  String get taskListMissed => 'Missed';

  @override
  String get taskListPast => 'Past';

  @override
  String get taskListNoDate => 'No date';

  @override
  String taskListTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get taskListEmpty => 'No tasks here';

  @override
  String get taskListEmptyHint => 'Tap + to add one';

  @override
  String get taskListNoCompletedTasks => 'No completed tasks';

  @override
  String taskListMoveToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move $count to today',
      one: 'Move to today',
    );
    return '$_temp0';
  }

  @override
  String taskListMovedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moved $count tasks to today',
      one: 'Moved 1 task to today',
    );
    return '$_temp0';
  }

  @override
  String get taskListHideCompleted => 'Hide completed';

  @override
  String get taskListShowCompleted => 'Show completed';

  @override
  String get taskListUrgentBanner =>
      'Urgent tasks need attention — tap to review';

  @override
  String taskListSyncing(String percent) {
    return 'Syncing $percent%';
  }

  @override
  String taskListTemplateSaved(String name) {
    return 'Saved template “$name”. Long-press + to use it.';
  }

  @override
  String taskListStepsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count steps',
      one: 'Added 1 step',
    );
    return '$_temp0';
  }

  @override
  String get taskListNoCalendarEventsToday => 'No calendar events today';

  @override
  String get taskListPendingPriorityTasks => 'Pending Priority Tasks';

  @override
  String get taskListHighPriority => 'High Priority';

  @override
  String get taskListMediumPriority => 'Medium Priority';

  @override
  String taskListDue(String date) {
    return 'Due: $date';
  }

  @override
  String get taskListSyncOffline =>
      'You’re offline. Showing saved calendar events.';

  @override
  String get taskListFix => 'Fix';

  @override
  String get taskListRetry => 'Retry';

  @override
  String taskListSyncNeedsPermission(String service) {
    return '$service needs permission. Tap Fix to allow it.';
  }

  @override
  String taskListSyncSignInExpired(String service) {
    return '$service sign-in expired. Tap Fix to sign in again.';
  }

  @override
  String taskListSyncFailed(String service) {
    return '$service could not sync. Tap Fix for details.';
  }

  @override
  String get taskListTemplateKeeps =>
      'Keeps the name, note, category, priority, reminder and repeat.';

  @override
  String taskListTemplateKeepsSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Keeps the name, note, $count steps, category, priority, reminder and repeat.',
      one:
          'Keeps the name, note, 1 step, category, priority, reminder and repeat.',
    );
    return '$_temp0';
  }

  @override
  String get taskListYesterday => 'Yesterday';

  @override
  String taskListStarred(String name) {
    return '$name was starred';
  }

  @override
  String taskListUnstarred(String name) {
    return '$name was unstarred';
  }

  @override
  String taskListNext(String day) {
    return 'Next: $day';
  }

  @override
  String taskListMissedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missed',
      one: '1 missed',
    );
    return '$_temp0';
  }

  @override
  String taskListStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count streak',
    );
    return '$_temp0';
  }

  @override
  String get taskListSortAToZ => 'A to Z';

  @override
  String get taskListSortZToA => 'Z to A';

  @override
  String get taskListSortCreatedAsc => 'Created Date ↑';

  @override
  String get taskListSortCreatedDesc => 'Created Date ↓';

  @override
  String get taskListSortDueAsc => 'Due Date ↑';

  @override
  String get taskListSortDueDesc => 'Due Date ↓';

  @override
  String get taskListSortStarredFirst => 'Starred First';

  @override
  String get taskListSortNonStarredFirst => 'Non-Starred First';

  @override
  String get taskListSortManual => 'Manual';

  @override
  String get taskListGroupDefault => 'Default';

  @override
  String get taskListGroupByDay => 'By day';

  @override
  String get taskListGroupByMonth => 'By month';

  @override
  String get taskListGroupByYear => 'By year';

  @override
  String get taskListCompleted => 'Completed';

  @override
  String get taskListPending => 'Pending';

  @override
  String get taskListFilterDate => 'Date:';

  @override
  String get taskListFilterSelectedDates => 'Selected dates';

  @override
  String get taskListFilterBefore => 'Before';

  @override
  String get taskListFilterAfter => 'After';

  @override
  String get taskListFilterSelectDates => 'Select dates:';

  @override
  String get taskListFilterFeatures => 'Features:';

  @override
  String get taskListFilterApply => 'Apply';

  @override
  String taskListFilterBeforeDate(String date) {
    return 'Before $date';
  }

  @override
  String taskListFilterAfterDate(String date) {
    return 'After $date';
  }

  @override
  String get taskListFilteredTasks => 'Filtered Tasks';

  @override
  String get taskListNoFiltersApplied => 'No filters applied';

  @override
  String get taskListNoTasksFound => 'No tasks found';

  @override
  String get taskListTryAdjustingFilters => 'Try adjusting your filters';

  @override
  String get taskListCalendarEvents => 'Calendar Events';

  @override
  String taskListCalendarEventsCount(int count) {
    return 'Calendar Events ($count)';
  }

  @override
  String get taskListSearchHint => 'Search...';

  @override
  String get aiButtonGenerated => 'Tasks generated successfully';

  @override
  String get aiButtonNetworkError =>
      'Something went wrong. Check your network connection.';

  @override
  String get settingsTimeZoneAutomatic => 'Automatic (phone\'s time zone)';

  @override
  String settingsTimeZoneAutoBadge(String zone) {
    return 'Auto · $zone';
  }

  @override
  String settingsTimeZoneChanged(String zone) {
    return 'Times are now shown in $zone. Reminders were moved to match.';
  }

  @override
  String get aiAppCheckFailed =>
      'AI could not verify this app. Register this device in Firebase App Check, or turn off App Check enforcement for AI Logic.';

  @override
  String get aiQuotaReached =>
      'AI has reached its usage limit. Try again later.';

  @override
  String get aiBusy => 'AI is busy right now. Try again in a minute.';

  @override
  String aiAddDoneQuota(String name) {
    return 'Added “$name” without AI (AI usage limit reached)';
  }

  @override
  String aiAddDoneBusy(String name) {
    return 'Added “$name” without AI (AI was busy)';
  }

  @override
  String get aiTimedOut => 'AI is taking too long to answer. Try again.';

  @override
  String get aiAddInBackground => 'Adding with AI… you\'ll get a notification.';

  @override
  String get notifChannelMessages => 'App messages';

  @override
  String get notifChannelMessagesDesc =>
      'Results of work done in the background, such as AI add';
}
