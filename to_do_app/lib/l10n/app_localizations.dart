import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_si.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('hi'),
    Locale('ja'),
    Locale('si'),
    Locale('ta'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'To-Do'**
  String get appTitle;

  /// No description provided for @addTask.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get addTask;

  /// No description provided for @newTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get newTask;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @todaysPlan.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan'**
  String get todaysPlan;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @recentlyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Recently deleted'**
  String get recentlyDeleted;

  /// No description provided for @importIcs.
  ///
  /// In en, this message translates to:
  /// **'Import (.ics)'**
  String get importIcs;

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get rateApp;

  /// No description provided for @shareApp.
  ///
  /// In en, this message translates to:
  /// **'Share with friends'**
  String get shareApp;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact the support team'**
  String get contactSupport;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @tapToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Tap to sign in'**
  String get tapToSignIn;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navStatistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get navStatistics;

  /// No description provided for @viewOptions.
  ///
  /// In en, this message translates to:
  /// **'View options'**
  String get viewOptions;

  /// No description provided for @taskDeleted.
  ///
  /// In en, this message translates to:
  /// **'Task deleted'**
  String get taskDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @taskMarkedDone.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" marked done'**
  String taskMarkedDone(String name);

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @noTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks'**
  String get noTasks;

  /// No description provided for @newTaskFromTemplate.
  ///
  /// In en, this message translates to:
  /// **'New task from template'**
  String get newTaskFromTemplate;

  /// No description provided for @addedFromTemplate.
  ///
  /// In en, this message translates to:
  /// **'Added \"{name}\" from template'**
  String addedFromTemplate(String name);

  /// No description provided for @calendarSynced.
  ///
  /// In en, this message translates to:
  /// **'Calendar synced successfully'**
  String get calendarSynced;

  /// No description provided for @saveAsTemplate.
  ///
  /// In en, this message translates to:
  /// **'Save as template'**
  String get saveAsTemplate;

  /// No description provided for @templateName.
  ///
  /// In en, this message translates to:
  /// **'Template name'**
  String get templateName;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @moveTask.
  ///
  /// In en, this message translates to:
  /// **'Move \"{name}\"'**
  String moveTask(String name);

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date…'**
  String get pickDate;

  /// No description provided for @nothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned. Enjoy your day!'**
  String get nothingPlanned;

  /// No description provided for @allToToday.
  ///
  /// In en, this message translates to:
  /// **'All to today'**
  String get allToToday;

  /// No description provided for @doToday.
  ///
  /// In en, this message translates to:
  /// **'Do today'**
  String get doToday;

  /// No description provided for @move.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get move;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'SORT BY'**
  String get sortBy;

  /// No description provided for @groupBy.
  ///
  /// In en, this message translates to:
  /// **'GROUP BY'**
  String get groupBy;

  /// No description provided for @filterTasks.
  ///
  /// In en, this message translates to:
  /// **'Filter tasks'**
  String get filterTasks;

  /// No description provided for @manageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage categories'**
  String get manageCategories;

  /// No description provided for @savedTimetables.
  ///
  /// In en, this message translates to:
  /// **'Saved timetables'**
  String get savedTimetables;

  /// No description provided for @syncWithCalendar.
  ///
  /// In en, this message translates to:
  /// **'Sync with calendar'**
  String get syncWithCalendar;

  /// No description provided for @sectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get sectionGeneral;

  /// No description provided for @sectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get sectionPreferences;

  /// No description provided for @sectionDataPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Data & privacy'**
  String get sectionDataPrivacy;

  /// No description provided for @sectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get sectionAbout;

  /// No description provided for @notificationsReminders.
  ///
  /// In en, this message translates to:
  /// **'Notifications & Reminders'**
  String get notificationsReminders;

  /// No description provided for @notificationsRemindersSub.
  ///
  /// In en, this message translates to:
  /// **'Alerts, ringtones, reminders'**
  String get notificationsRemindersSub;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSub.
  ///
  /// In en, this message translates to:
  /// **'Appearance & colors'**
  String get themeSub;

  /// No description provided for @syncCalendar.
  ///
  /// In en, this message translates to:
  /// **'Sync Calendar'**
  String get syncCalendar;

  /// No description provided for @syncCalendarSub.
  ///
  /// In en, this message translates to:
  /// **'Connect your calendars'**
  String get syncCalendarSub;

  /// No description provided for @oneWayCalendars.
  ///
  /// In en, this message translates to:
  /// **'One-way Calendars'**
  String get oneWayCalendars;

  /// No description provided for @oneWayCalendarsSub.
  ///
  /// In en, this message translates to:
  /// **'Copy tasks to or from a calendar'**
  String get oneWayCalendarsSub;

  /// No description provided for @syncStatus.
  ///
  /// In en, this message translates to:
  /// **'Sync Status'**
  String get syncStatus;

  /// No description provided for @syncStatusSub.
  ///
  /// In en, this message translates to:
  /// **'Last sync, problems, conflicts'**
  String get syncStatusSub;

  /// No description provided for @widget.
  ///
  /// In en, this message translates to:
  /// **'Widget'**
  String get widget;

  /// No description provided for @widgetSub.
  ///
  /// In en, this message translates to:
  /// **'Home screen widget settings'**
  String get widgetSub;

  /// No description provided for @dateTime.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get dateTime;

  /// No description provided for @dateTimeSub.
  ///
  /// In en, this message translates to:
  /// **'Format, timezone, first day'**
  String get dateTimeSub;

  /// No description provided for @completionTone.
  ///
  /// In en, this message translates to:
  /// **'Task Completion Tone'**
  String get completionTone;

  /// No description provided for @completionToneSub.
  ///
  /// In en, this message translates to:
  /// **'Play sound on task done'**
  String get completionToneSub;

  /// No description provided for @completionAnimation.
  ///
  /// In en, this message translates to:
  /// **'Task Completion Animation'**
  String get completionAnimation;

  /// No description provided for @completionAnimationSub.
  ///
  /// In en, this message translates to:
  /// **'Show confetti animation'**
  String get completionAnimationSub;

  /// No description provided for @defaultCategory.
  ///
  /// In en, this message translates to:
  /// **'Default Category'**
  String get defaultCategory;

  /// No description provided for @defaultCategorySub.
  ///
  /// In en, this message translates to:
  /// **'For new tasks'**
  String get defaultCategorySub;

  /// No description provided for @removePastTasks.
  ///
  /// In en, this message translates to:
  /// **'Remove Past Tasks'**
  String get removePastTasks;

  /// No description provided for @removePastTasksSub.
  ///
  /// In en, this message translates to:
  /// **'Older past tasks are deleted automatically'**
  String get removePastTasksSub;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @exportTasks.
  ///
  /// In en, this message translates to:
  /// **'Export Tasks'**
  String get exportTasks;

  /// No description provided for @exportTasksSub.
  ///
  /// In en, this message translates to:
  /// **'CSV for spreadsheets, ICS for calendars'**
  String get exportTasksSub;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App Lock'**
  String get appLock;

  /// No description provided for @appLockSub.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint, face or screen lock to open'**
  String get appLockSub;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @widgetAppearance.
  ///
  /// In en, this message translates to:
  /// **'Widget Appearance'**
  String get widgetAppearance;

  /// No description provided for @widgetStyle.
  ///
  /// In en, this message translates to:
  /// **'Widget Style'**
  String get widgetStyle;

  /// No description provided for @widgetContent.
  ///
  /// In en, this message translates to:
  /// **'Widget Content'**
  String get widgetContent;

  /// No description provided for @showCompletedTasks.
  ///
  /// In en, this message translates to:
  /// **'Show Completed Tasks'**
  String get showCompletedTasks;

  /// No description provided for @priorityTasksOnly.
  ///
  /// In en, this message translates to:
  /// **'Show Priority Tasks Only'**
  String get priorityTasksOnly;

  /// No description provided for @priorityTasksOnlySub.
  ///
  /// In en, this message translates to:
  /// **'Hides low-priority tasks'**
  String get priorityTasksOnlySub;

  /// No description provided for @numberOfTasks.
  ///
  /// In en, this message translates to:
  /// **'Number of Tasks'**
  String get numberOfTasks;

  /// No description provided for @tasksToShow.
  ///
  /// In en, this message translates to:
  /// **'Tasks to Show'**
  String get tasksToShow;

  /// No description provided for @addToHomeScreen.
  ///
  /// In en, this message translates to:
  /// **'Add to home screen'**
  String get addToHomeScreen;

  /// No description provided for @todayWidget.
  ///
  /// In en, this message translates to:
  /// **'Today widget'**
  String get todayWidget;

  /// No description provided for @todayWidgetSub.
  ///
  /// In en, this message translates to:
  /// **'Today\'s tasks with tick boxes'**
  String get todayWidgetSub;

  /// No description provided for @quickAddWidget.
  ///
  /// In en, this message translates to:
  /// **'AI add widget'**
  String get quickAddWidget;

  /// No description provided for @quickAddWidgetSub.
  ///
  /// In en, this message translates to:
  /// **'Copy text, then tap: AI turns it into a task'**
  String get quickAddWidgetSub;

  /// No description provided for @widgetPinUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Your launcher can\'t add widgets from the app. Long-press the home screen and choose Widgets.'**
  String get widgetPinUnsupported;

  /// No description provided for @widgetResizeHint.
  ///
  /// In en, this message translates to:
  /// **'To resize a widget, long-press it on the home screen. It shows fewer rows when short and hides times when narrow.'**
  String get widgetResizeHint;

  /// No description provided for @styleCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get styleCompact;

  /// No description provided for @styleExpanded.
  ///
  /// In en, this message translates to:
  /// **'Expanded'**
  String get styleExpanded;

  /// No description provided for @styleMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get styleMinimal;

  /// No description provided for @widgetLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String widgetLeft(String count);

  /// Today widget, when 'Show Priority Tasks Only' hides open low-priority tasks
  ///
  /// In en, this message translates to:
  /// **'{count} low-priority hidden'**
  String widgetHiddenLow(String count);

  /// No description provided for @widgetNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due today'**
  String get widgetNothingDue;

  /// No description provided for @widgetAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done!'**
  String get widgetAllDone;

  /// No description provided for @widgetOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get widgetOverdue;

  /// No description provided for @a11yMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get a11yMarkDone;

  /// No description provided for @a11yMarkNotDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as not done'**
  String get a11yMarkNotDone;

  /// No description provided for @a11yTaskDone.
  ///
  /// In en, this message translates to:
  /// **'{name}, done'**
  String a11yTaskDone(String name);

  /// No description provided for @a11yTaskOpen.
  ///
  /// In en, this message translates to:
  /// **'{name}, not done'**
  String a11yTaskOpen(String name);

  /// No description provided for @a11yMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get a11yMoreOptions;

  /// No description provided for @a11yStarred.
  ///
  /// In en, this message translates to:
  /// **'Starred'**
  String get a11yStarred;

  /// No description provided for @a11yOpenMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get a11yOpenMenu;

  /// No description provided for @a11yRepeats.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get a11yRepeats;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @tabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tabAll;

  /// No description provided for @star.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get star;

  /// No description provided for @unstar.
  ///
  /// In en, this message translates to:
  /// **'Unstar'**
  String get unstar;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @splitIntoSteps.
  ///
  /// In en, this message translates to:
  /// **'Split into steps'**
  String get splitIntoSteps;

  /// No description provided for @addTaskButton.
  ///
  /// In en, this message translates to:
  /// **'Add Task'**
  String get addTaskButton;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @inTwoDays.
  ///
  /// In en, this message translates to:
  /// **'In 2 days'**
  String get inTwoDays;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @stickyNotes.
  ///
  /// In en, this message translates to:
  /// **'Sticky notes'**
  String get stickyNotes;

  /// No description provided for @newStickyNote.
  ///
  /// In en, this message translates to:
  /// **'New sticky note'**
  String get newStickyNote;

  /// No description provided for @stickyNotesButton.
  ///
  /// In en, this message translates to:
  /// **'Sticky notes (tap for a new note, hold for all notes)'**
  String get stickyNotesButton;

  /// No description provided for @noStickyNotes.
  ///
  /// In en, this message translates to:
  /// **'No sticky notes yet'**
  String get noStickyNotes;

  /// No description provided for @noStickyNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Jot something down. Swipe left and right to move between notes.'**
  String get noStickyNotesHint;

  /// No description provided for @newNote.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get newNote;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Write something…'**
  String get noteHint;

  /// No description provided for @pinToTasks.
  ///
  /// In en, this message translates to:
  /// **'Pin to task list'**
  String get pinToTasks;

  /// No description provided for @unpinFromTasks.
  ///
  /// In en, this message translates to:
  /// **'Unpin from task list'**
  String get unpinFromTasks;

  /// No description provided for @notePinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned to the task list'**
  String get notePinned;

  /// No description provided for @noteUnpinned.
  ///
  /// In en, this message translates to:
  /// **'Removed from the task list'**
  String get noteUnpinned;

  /// No description provided for @deleteNote.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get deleteNote;

  /// No description provided for @noteDeleted.
  ///
  /// In en, this message translates to:
  /// **'Note deleted'**
  String get noteDeleted;

  /// No description provided for @noteCounter.
  ///
  /// In en, this message translates to:
  /// **'{index} of {count}'**
  String noteCounter(int index, int count);

  /// No description provided for @pinnedNotes.
  ///
  /// In en, this message translates to:
  /// **'Pinned notes'**
  String get pinnedNotes;

  /// No description provided for @openNote.
  ///
  /// In en, this message translates to:
  /// **'Open note: {title}'**
  String openNote(String title);

  /// No description provided for @aiAddLabel.
  ///
  /// In en, this message translates to:
  /// **'AI add'**
  String get aiAddLabel;

  /// No description provided for @aiAddWorking.
  ///
  /// In en, this message translates to:
  /// **'Adding “{text}”…'**
  String aiAddWorking(String text);

  /// No description provided for @aiAddDone.
  ///
  /// In en, this message translates to:
  /// **'Added “{name}”'**
  String aiAddDone(String name);

  /// No description provided for @aiAddDoneWithoutAi.
  ///
  /// In en, this message translates to:
  /// **'Added “{name}” (AI unavailable, so it was read without AI)'**
  String aiAddDoneWithoutAi(String name);

  /// No description provided for @aiAddNothingCopied.
  ///
  /// In en, this message translates to:
  /// **'Nothing copied. Copy some text, then tap AI add.'**
  String get aiAddNothingCopied;

  /// Statistics page title
  ///
  /// In en, this message translates to:
  /// **'Productivity'**
  String get screensStatsTitle;

  /// No description provided for @screensStatsNoInsight.
  ///
  /// In en, this message translates to:
  /// **'Keep adding and completing tasks to see your productivity insights.'**
  String get screensStatsNoInsight;

  /// Statistics insight; day is a localized weekday name
  ///
  /// In en, this message translates to:
  /// **'{day} is your most productive day with {count, plural, =1{1 task} other{{count} tasks}} completed. Schedule your high-priority tasks then for best results.'**
  String screensStatsBestDay(String day, int count);

  /// No description provided for @screensStatsStartAdding.
  ///
  /// In en, this message translates to:
  /// **'Start adding tasks to track your progress!'**
  String get screensStatsStartAdding;

  /// No description provided for @screensStatsMotivation80.
  ///
  /// In en, this message translates to:
  /// **'Outstanding! You are on fire. Keep it up!'**
  String get screensStatsMotivation80;

  /// No description provided for @screensStatsMotivation60.
  ///
  /// In en, this message translates to:
  /// **'You are doing great! Keep up the good work.'**
  String get screensStatsMotivation60;

  /// No description provided for @screensStatsMotivation40.
  ///
  /// In en, this message translates to:
  /// **'Good progress! Push a little harder to hit your goals.'**
  String get screensStatsMotivation40;

  /// No description provided for @screensStatsMotivationLow.
  ///
  /// In en, this message translates to:
  /// **'Stay focused! Tackle your high-priority tasks first.'**
  String get screensStatsMotivationLow;

  /// Completion rate when there are no past tasks
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get screensStatsNotAvailable;

  /// Small caps label under the completion percentage
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get screensStatsCompletedBadge;

  /// No description provided for @screensStatsCompletedInPast.
  ///
  /// In en, this message translates to:
  /// **'Completed In Past'**
  String get screensStatsCompletedInPast;

  /// No description provided for @screensStatsMissedInPast.
  ///
  /// In en, this message translates to:
  /// **'Missed In Past'**
  String get screensStatsMissedInPast;

  /// No description provided for @screensStatsPerformanceInsight.
  ///
  /// In en, this message translates to:
  /// **'Performance Insight'**
  String get screensStatsPerformanceInsight;

  /// No description provided for @screensStatsMissedTasks.
  ///
  /// In en, this message translates to:
  /// **'Missed Tasks'**
  String get screensStatsMissedTasks;

  /// No description provided for @screensStatsPendingTasks.
  ///
  /// In en, this message translates to:
  /// **'Pending Tasks'**
  String get screensStatsPendingTasks;

  /// No description provided for @screensStatsPendingByPriority.
  ///
  /// In en, this message translates to:
  /// **'Pending by Priority'**
  String get screensStatsPendingByPriority;

  /// No description provided for @screensStatsWeeklyProgress.
  ///
  /// In en, this message translates to:
  /// **'Weekly Progress'**
  String get screensStatsWeeklyProgress;

  /// No description provided for @screensStatsPendingByCategory.
  ///
  /// In en, this message translates to:
  /// **'Pending by Category'**
  String get screensStatsPendingByCategory;

  /// No description provided for @screensStatsNoPending.
  ///
  /// In en, this message translates to:
  /// **'No pending tasks'**
  String get screensStatsNoPending;

  /// No description provided for @screensStatsPendingTotal.
  ///
  /// In en, this message translates to:
  /// **'Pending Tasks : {count}'**
  String screensStatsPendingTotal(int count);

  /// No description provided for @screensStatsMissedTotal.
  ///
  /// In en, this message translates to:
  /// **'Missed Tasks : {count}'**
  String screensStatsMissedTotal(int count);

  /// No description provided for @screensBinRestored.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Task restored.} other{{count} tasks restored.}}'**
  String screensBinRestored(int count);

  /// No description provided for @screensBinDeleteForeverTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete forever?'**
  String get screensBinDeleteForeverTitle;

  /// No description provided for @screensBinDeleteForeverBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed for good. This cannot be undone.'**
  String screensBinDeleteForeverBody(String name);

  /// No description provided for @screensBinDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get screensBinDelete;

  /// No description provided for @screensBinEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Empty Recently deleted?'**
  String get screensBinEmptyTitle;

  /// No description provided for @screensBinEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task will be removed for good.} other{{count} tasks will be removed for good.}} This cannot be undone.'**
  String screensBinEmptyBody(int count);

  /// No description provided for @screensBinEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get screensBinEmpty;

  /// No description provided for @screensAgoJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get screensAgoJustNow;

  /// No description provided for @screensAgoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String screensAgoMinutes(int count);

  /// No description provided for @screensAgoHours.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String screensAgoHours(int count);

  /// No description provided for @screensAgoYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get screensAgoYesterday;

  /// No description provided for @screensAgoDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String screensAgoDays(int count);

  /// No description provided for @screensNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get screensNoDate;

  /// No description provided for @screensBinRestoreAll.
  ///
  /// In en, this message translates to:
  /// **'Restore all'**
  String get screensBinRestoreAll;

  /// No description provided for @screensBinNothingHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get screensBinNothingHere;

  /// No description provided for @screensBinEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tasks you delete, here or in a synced calendar, stay here for {days} days.'**
  String screensBinEmptyHint(int days);

  /// No description provided for @screensBinRemovedAfter.
  ///
  /// In en, this message translates to:
  /// **'Tasks are removed for good after {days} days.'**
  String screensBinRemovedAfter(int days);

  /// Bin row: where it was deleted (e.g. Deleted in Outlook), how long ago, days left
  ///
  /// In en, this message translates to:
  /// **'{source} {ago} · {days, plural, =1{1 day left} other{{days} days left}}'**
  String screensBinEntryMeta(String source, String ago, int days);

  /// No description provided for @screensBinRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get screensBinRestore;

  /// No description provided for @screensBinDeleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get screensBinDeleteForever;

  /// No description provided for @screensDeletedInGoogle.
  ///
  /// In en, this message translates to:
  /// **'Deleted in Google Calendar'**
  String get screensDeletedInGoogle;

  /// No description provided for @screensDeletedInOutlook.
  ///
  /// In en, this message translates to:
  /// **'Deleted in Outlook'**
  String get screensDeletedInOutlook;

  /// No description provided for @screensDeletedInPhone.
  ///
  /// In en, this message translates to:
  /// **'Deleted in the phone calendar'**
  String get screensDeletedInPhone;

  /// No description provided for @screensDeletedInApp.
  ///
  /// In en, this message translates to:
  /// **'Deleted in the app'**
  String get screensDeletedInApp;

  /// No description provided for @screensIcsTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Tasks from .ics'**
  String get screensIcsTitle;

  /// No description provided for @screensIcsNoTasksFound.
  ///
  /// In en, this message translates to:
  /// **'No tasks found'**
  String get screensIcsNoTasksFound;

  /// No description provided for @screensIcsNoTasksYet.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get screensIcsNoTasksYet;

  /// No description provided for @screensIcsFileHasNoTasks.
  ///
  /// In en, this message translates to:
  /// **'The selected .ics file has no tasks.'**
  String get screensIcsFileHasNoTasks;

  /// No description provided for @screensIcsSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Select an .ics file to import tasks from a calendar export.'**
  String get screensIcsSelectHint;

  /// No description provided for @screensIcsChooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get screensIcsChooseAnother;

  /// No description provided for @screensIcsSelectFile.
  ///
  /// In en, this message translates to:
  /// **'Select .ics file'**
  String get screensIcsSelectFile;

  /// No description provided for @screensIcsTasksFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task found} other{{count} tasks found}}'**
  String screensIcsTasksFound(int count);

  /// No description provided for @screensIcsMarkAs.
  ///
  /// In en, this message translates to:
  /// **'Mark these tasks as'**
  String get screensIcsMarkAs;

  /// No description provided for @screensIcsStarTasks.
  ///
  /// In en, this message translates to:
  /// **'Star these tasks'**
  String get screensIcsStarTasks;

  /// No description provided for @screensIcsCategory.
  ///
  /// In en, this message translates to:
  /// **'Task category'**
  String get screensIcsCategory;

  /// No description provided for @screensIcsRemindBefore.
  ///
  /// In en, this message translates to:
  /// **'Remind before'**
  String get screensIcsRemindBefore;

  /// No description provided for @screensIcsRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get screensIcsRepeat;

  /// No description provided for @screensIcsPriority.
  ///
  /// In en, this message translates to:
  /// **'Task priority'**
  String get screensIcsPriority;

  /// No description provided for @screensIcsImport.
  ///
  /// In en, this message translates to:
  /// **'Import to Tasks'**
  String get screensIcsImport;

  /// No description provided for @screensIcsDue.
  ///
  /// In en, this message translates to:
  /// **'Due: {date}'**
  String screensIcsDue(String date);

  /// Name of an imported event that has no title
  ///
  /// In en, this message translates to:
  /// **'Untitled Event'**
  String get screensIcsUntitledEvent;

  /// No description provided for @screensIcsImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task imported successfully!} other{{count} tasks imported successfully!}}'**
  String screensIcsImported(int count);

  /// Calendar format button
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get screensCalendarMonth;

  /// Calendar format button
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get screensCalendarWeek;

  /// No description provided for @screensFilesSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get screensFilesSortBy;

  /// No description provided for @screensFilesView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get screensFilesView;

  /// No description provided for @screensFilesListView.
  ///
  /// In en, this message translates to:
  /// **'List View'**
  String get screensFilesListView;

  /// No description provided for @screensFilesTilesView.
  ///
  /// In en, this message translates to:
  /// **'Tiles View'**
  String get screensFilesTilesView;

  /// No description provided for @screensFileBytes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 byte} other{{count} bytes}}'**
  String screensFileBytes(int count);

  /// No description provided for @screensFileRenamed.
  ///
  /// In en, this message translates to:
  /// **'File Renamed'**
  String get screensFileRenamed;

  /// No description provided for @screensFileDeleted.
  ///
  /// In en, this message translates to:
  /// **'File deleted'**
  String get screensFileDeleted;

  /// No description provided for @screensFileShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get screensFileShare;

  /// No description provided for @screensFileRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get screensFileRename;

  /// No description provided for @screensFileDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get screensFileDelete;

  /// No description provided for @screensFileRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename File'**
  String get screensFileRenameTitle;

  /// No description provided for @screensFileNewName.
  ///
  /// In en, this message translates to:
  /// **'New file name'**
  String get screensFileNewName;

  /// No description provided for @screensFileShareText.
  ///
  /// In en, this message translates to:
  /// **'Check this file!'**
  String get screensFileShareText;

  /// No description provided for @screensFilesSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Timetable Files'**
  String get screensFilesSelectTitle;

  /// No description provided for @screensFilesSupportedTypes.
  ///
  /// In en, this message translates to:
  /// **'Supported file types : {types}'**
  String screensFilesSupportedTypes(String types);

  /// No description provided for @screensFilesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Files'**
  String get screensFilesAdd;

  /// No description provided for @screensFilesSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file selected} other{{count} files selected}}'**
  String screensFilesSelected(int count);

  /// No description provided for @screensFilesDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get screensFilesDone;

  /// No description provided for @screensBackupDamaged.
  ///
  /// In en, this message translates to:
  /// **'The backup file is damaged.'**
  String get screensBackupDamaged;

  /// No description provided for @screensBackupNotBackup.
  ///
  /// In en, this message translates to:
  /// **'This is not a To-Do backup file.'**
  String get screensBackupNotBackup;

  /// No description provided for @screensBackupTooNew.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of the app. Update the app first.'**
  String get screensBackupTooNew;

  /// No description provided for @screensCleanupNever.
  ///
  /// In en, this message translates to:
  /// **'Never remove'**
  String get screensCleanupNever;

  /// No description provided for @screensCleanupKeepLatest.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Keep latest task} other{Keep latest {count} tasks}}'**
  String screensCleanupKeepLatest(int count);

  /// No description provided for @screensNotifTaskReminder.
  ///
  /// In en, this message translates to:
  /// **'Task Reminder'**
  String get screensNotifTaskReminder;

  /// Reminder notification button
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get screensNotifActionDone;

  /// Reminder notification button; keep short
  ///
  /// In en, this message translates to:
  /// **'Snooze 10 min'**
  String get screensNotifActionSnooze;

  /// No description provided for @screensNotifRationale.
  ///
  /// In en, this message translates to:
  /// **'To remind you on time, the app needs permission to send notifications.'**
  String get screensNotifRationale;

  /// No description provided for @screensNotifRationaleTask.
  ///
  /// In en, this message translates to:
  /// **'To remind you about this task on time, the app needs permission to send notifications.'**
  String get screensNotifRationaleTask;

  /// No description provided for @screensNotifDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission denied. Enable it in Settings.'**
  String get screensNotifDenied;

  /// No description provided for @screensNotifEnableTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications?'**
  String get screensNotifEnableTitle;

  /// No description provided for @screensNotifNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not Now'**
  String get screensNotifNotNow;

  /// No description provided for @screensNotifContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get screensNotifContinue;

  /// Android notification channel name
  ///
  /// In en, this message translates to:
  /// **'High Priority Task Notifications'**
  String get screensNotifChannelHigh;

  /// No description provided for @screensNotifChannelHighDesc.
  ///
  /// In en, this message translates to:
  /// **'Notifications for high priority to-do tasks'**
  String get screensNotifChannelHighDesc;

  /// Android notification channel name
  ///
  /// In en, this message translates to:
  /// **'Medium Priority Task Notifications'**
  String get screensNotifChannelMedium;

  /// No description provided for @screensNotifChannelMediumDesc.
  ///
  /// In en, this message translates to:
  /// **'Notifications for medium priority to-do tasks'**
  String get screensNotifChannelMediumDesc;

  /// Android notification channel name
  ///
  /// In en, this message translates to:
  /// **'Low Priority Task Notifications'**
  String get screensNotifChannelLow;

  /// No description provided for @screensNotifChannelLowDesc.
  ///
  /// In en, this message translates to:
  /// **'Notifications for low priority to-do tasks'**
  String get screensNotifChannelLowDesc;

  /// Android notification channel name
  ///
  /// In en, this message translates to:
  /// **'Task Notifications'**
  String get screensNotifChannelDefault;

  /// No description provided for @screensNotifChannelDefaultDesc.
  ///
  /// In en, this message translates to:
  /// **'Notifications for to-do tasks'**
  String get screensNotifChannelDefaultDesc;

  /// No description provided for @screensNotifMorningTitle.
  ///
  /// In en, this message translates to:
  /// **'Good morning!'**
  String get screensNotifMorningTitle;

  /// No description provided for @screensNotifMorningBody.
  ///
  /// In en, this message translates to:
  /// **'Here is your plan for today. Tap to review your tasks.'**
  String get screensNotifMorningBody;

  /// No description provided for @screensNotifEveningTitle.
  ///
  /// In en, this message translates to:
  /// **'Evening Review'**
  String get screensNotifEveningTitle;

  /// No description provided for @screensNotifEveningBody.
  ///
  /// In en, this message translates to:
  /// **'How did today go? Tap to review what you completed.'**
  String get screensNotifEveningBody;

  /// No description provided for @screensNotifOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Task Overview'**
  String get screensNotifOverviewTitle;

  /// No description provided for @screensNotifOverviewBody.
  ///
  /// In en, this message translates to:
  /// **'Here is a look at your tasks for today.'**
  String get screensNotifOverviewBody;

  /// No description provided for @settingsGuestUser.
  ///
  /// In en, this message translates to:
  /// **'Guest User'**
  String get settingsGuestUser;

  /// No description provided for @settingsGoogleAccount.
  ///
  /// In en, this message translates to:
  /// **'Google Account'**
  String get settingsGoogleAccount;

  /// No description provided for @settingsLocalAccount.
  ///
  /// In en, this message translates to:
  /// **'Local account'**
  String get settingsLocalAccount;

  /// No description provided for @settingsBadgeSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed In'**
  String get settingsBadgeSignedIn;

  /// Badge on the profile card when not signed in
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get settingsBadgeLocal;

  /// No description provided for @settingsManageAccount.
  ///
  /// In en, this message translates to:
  /// **'Manage Account'**
  String get settingsManageAccount;

  /// No description provided for @settingsVersionFooter.
  ///
  /// In en, this message translates to:
  /// **'TaskFlow v{version} · Build {build}'**
  String settingsVersionFooter(String version, String build);

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// Badge: past tasks are never removed
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get settingsPastNever;

  /// Badge: keep the latest N past tasks
  ///
  /// In en, this message translates to:
  /// **'Latest {count}'**
  String settingsPastLatest(int count);

  /// No description provided for @settingsPastOptionNever.
  ///
  /// In en, this message translates to:
  /// **'Never remove'**
  String get settingsPastOptionNever;

  /// No description provided for @settingsPastOptionKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep latest {count} tasks'**
  String settingsPastOptionKeep(int count);

  /// No description provided for @settingsBinKeptDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Deleted tasks are kept for 1 day} other{Deleted tasks are kept for {count} days}}'**
  String settingsBinKeptDays(int count);

  /// No description provided for @settingsAppLockNoScreenLock.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock or fingerprint on this phone first.'**
  String get settingsAppLockNoScreenLock;

  /// No description provided for @settingsAppLockConfirmOn.
  ///
  /// In en, this message translates to:
  /// **'Confirm to turn on App lock'**
  String get settingsAppLockConfirmOn;

  /// No description provided for @settingsAppLockConfirmOff.
  ///
  /// In en, this message translates to:
  /// **'Confirm to turn off App lock'**
  String get settingsAppLockConfirmOff;

  /// Reason shown in the phone's unlock prompt
  ///
  /// In en, this message translates to:
  /// **'Unlock your tasks'**
  String get settingsUnlockPrompt;

  /// No description provided for @settingsLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks are locked'**
  String get settingsLockedTitle;

  /// No description provided for @settingsLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint, face or screen lock to open the app.'**
  String get settingsLockedBody;

  /// No description provided for @settingsUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get settingsUnlock;

  /// No description provided for @settingsExportCsvTitle.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet (CSV)'**
  String get settingsExportCsvTitle;

  /// No description provided for @settingsExportCsvSub.
  ///
  /// In en, this message translates to:
  /// **'Every task, for Excel or Google Sheets'**
  String get settingsExportCsvSub;

  /// No description provided for @settingsExportIcsTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar (ICS)'**
  String get settingsExportIcsTitle;

  /// No description provided for @settingsExportIcsSub.
  ///
  /// In en, this message translates to:
  /// **'Tasks with a date, for any calendar app'**
  String get settingsExportIcsSub;

  /// No description provided for @settingsExportNoTasks.
  ///
  /// In en, this message translates to:
  /// **'There are no tasks to export.'**
  String get settingsExportNoTasks;

  /// No description provided for @settingsExportSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Exported 1 task. {skipped} without a date were left out.} other{Exported {count} tasks. {skipped} without a date were left out.}}'**
  String settingsExportSkipped(int count, int skipped);

  /// No description provided for @settingsExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export: {error}'**
  String settingsExportFailed(String error);

  /// No description provided for @settingsRemovePastTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Remove 1 past task?} other{Remove {count} past tasks?}}'**
  String settingsRemovePastTitle(int count);

  /// Placeholders in order: count (tasks to delete), keep (limit)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Only the latest {keep} past tasks will be kept. The oldest one will be deleted now and this cannot be undone.} other{Only the latest {keep} past tasks will be kept. The {count} oldest will be deleted now and this cannot be undone.}}'**
  String settingsRemovePastBody(int count, int keep);

  /// No description provided for @settingsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get settingsRemove;

  /// No description provided for @settingsRemovedPast.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Removed 1 past task} other{Removed {count} past tasks}}'**
  String settingsRemovedPast(int count);

  /// No description provided for @settingsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get settingsSearch;

  /// No description provided for @settingsNotifPermissionRationale.
  ///
  /// In en, this message translates to:
  /// **'To send your daily summaries, the app needs permission to send notifications.'**
  String get settingsNotifPermissionRationale;

  /// No description provided for @settingsNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotificationsTitle;

  /// No description provided for @settingsReminderDefaults.
  ///
  /// In en, this message translates to:
  /// **'Reminder Defaults'**
  String get settingsReminderDefaults;

  /// No description provided for @settingsReminderDefaultTime.
  ///
  /// In en, this message translates to:
  /// **'Task Reminder Default Time'**
  String get settingsReminderDefaultTime;

  /// No description provided for @settingsReminderDefaultType.
  ///
  /// In en, this message translates to:
  /// **'Default Task Reminder Type'**
  String get settingsReminderDefaultType;

  /// No description provided for @settingsReminderType.
  ///
  /// In en, this message translates to:
  /// **'Reminder Type'**
  String get settingsReminderType;

  /// No description provided for @settingsReminderNone.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get settingsReminderNone;

  /// No description provided for @settingsReminderMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get settingsReminderMinutes;

  /// No description provided for @settingsReminderHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get settingsReminderHours;

  /// No description provided for @settingsReminderDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get settingsReminderDays;

  /// No description provided for @settingsReminderWeeks.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get settingsReminderWeeks;

  /// No description provided for @settingsSounds.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get settingsSounds;

  /// No description provided for @settingsNotifRingtone.
  ///
  /// In en, this message translates to:
  /// **'Default Notification Ringtone'**
  String get settingsNotifRingtone;

  /// No description provided for @settingsAlarmRingtone.
  ///
  /// In en, this message translates to:
  /// **'Default Alarm Ringtone'**
  String get settingsAlarmRingtone;

  /// Name of the default notification sound
  ///
  /// In en, this message translates to:
  /// **'Default Notification'**
  String get settingsDefaultNotificationTone;

  /// Name of the default alarm sound
  ///
  /// In en, this message translates to:
  /// **'Default Alarm'**
  String get settingsDefaultAlarmTone;

  /// No description provided for @settingsBehavior.
  ///
  /// In en, this message translates to:
  /// **'Behavior'**
  String get settingsBehavior;

  /// No description provided for @settingsLockScreenReminder.
  ///
  /// In en, this message translates to:
  /// **'Screen Lock Task Reminder'**
  String get settingsLockScreenReminder;

  /// No description provided for @settingsLockScreenReminderSub.
  ///
  /// In en, this message translates to:
  /// **'Show on lock screen'**
  String get settingsLockScreenReminderSub;

  /// No description provided for @settingsQuickAddNotif.
  ///
  /// In en, this message translates to:
  /// **'Add Tasks from Notification Bar'**
  String get settingsQuickAddNotif;

  /// No description provided for @settingsQuickAddNotifSub.
  ///
  /// In en, this message translates to:
  /// **'Quick-add from pull-down'**
  String get settingsQuickAddNotifSub;

  /// No description provided for @settingsTaskOverview.
  ///
  /// In en, this message translates to:
  /// **'Task Overview'**
  String get settingsTaskOverview;

  /// No description provided for @settingsTaskOverviewSub.
  ///
  /// In en, this message translates to:
  /// **'Daily summary notification'**
  String get settingsTaskOverviewSub;

  /// No description provided for @settingsMorningPlan.
  ///
  /// In en, this message translates to:
  /// **'Morning Plan'**
  String get settingsMorningPlan;

  /// No description provided for @settingsMorningPlanSub.
  ///
  /// In en, this message translates to:
  /// **'Daily morning briefing'**
  String get settingsMorningPlanSub;

  /// No description provided for @settingsEveningReview.
  ///
  /// In en, this message translates to:
  /// **'Evening Review'**
  String get settingsEveningReview;

  /// No description provided for @settingsEveningReviewSub.
  ///
  /// In en, this message translates to:
  /// **'End-of-day recap'**
  String get settingsEveningReviewSub;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsAccentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent Color'**
  String get settingsAccentColor;

  /// No description provided for @settingsAccentColorHint.
  ///
  /// In en, this message translates to:
  /// **'Used for buttons, highlights, toggles and charts.'**
  String get settingsAccentColorHint;

  /// No description provided for @settingsDateTimePrefs.
  ///
  /// In en, this message translates to:
  /// **'Date & Time Preferences'**
  String get settingsDateTimePrefs;

  /// No description provided for @settingsFirstDayOfWeek.
  ///
  /// In en, this message translates to:
  /// **'First Day of Week'**
  String get settingsFirstDayOfWeek;

  /// No description provided for @settingsSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get settingsSystemDefault;

  /// No description provided for @settingsTimeFormat.
  ///
  /// In en, this message translates to:
  /// **'Time Format'**
  String get settingsTimeFormat;

  /// No description provided for @settingsTime12h.
  ///
  /// In en, this message translates to:
  /// **'12 hour'**
  String get settingsTime12h;

  /// No description provided for @settingsTime24h.
  ///
  /// In en, this message translates to:
  /// **'24 hour'**
  String get settingsTime24h;

  /// No description provided for @settingsDateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date Format'**
  String get settingsDateFormat;

  /// No description provided for @settingsDefaultDueDate.
  ///
  /// In en, this message translates to:
  /// **'Default Due Date'**
  String get settingsDefaultDueDate;

  /// No description provided for @settingsNoDefault.
  ///
  /// In en, this message translates to:
  /// **'No default'**
  String get settingsNoDefault;

  /// No description provided for @settingsTimeZone.
  ///
  /// In en, this message translates to:
  /// **'Time Zone'**
  String get settingsTimeZone;

  /// No description provided for @settingsAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccountTitle;

  /// No description provided for @settingsAccountSynced.
  ///
  /// In en, this message translates to:
  /// **'Account synced'**
  String get settingsAccountSynced;

  /// No description provided for @settingsChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get settingsChangePassword;

  /// No description provided for @settingsChangePasswordSoon.
  ///
  /// In en, this message translates to:
  /// **'Change password coming soon'**
  String get settingsChangePasswordSoon;

  /// No description provided for @settingsManageDevices.
  ///
  /// In en, this message translates to:
  /// **'Manage Devices'**
  String get settingsManageDevices;

  /// No description provided for @settingsManageDevicesSoon.
  ///
  /// In en, this message translates to:
  /// **'Manage devices coming soon'**
  String get settingsManageDevicesSoon;

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get settingsSignOut;

  /// No description provided for @settingsResetAppData.
  ///
  /// In en, this message translates to:
  /// **'Reset App Data'**
  String get settingsResetAppData;

  /// No description provided for @settingsResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset App Data?'**
  String get settingsResetTitle;

  /// No description provided for @settingsResetBody.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete all tasks and calendar data. This cannot be undone.'**
  String get settingsResetBody;

  /// No description provided for @settingsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get settingsReset;

  /// No description provided for @settingsAboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} (Build {build})'**
  String settingsAboutVersion(String version, String build);

  /// No description provided for @settingsFaq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get settingsFaq;

  /// No description provided for @settingsOpeningFaq.
  ///
  /// In en, this message translates to:
  /// **'Opening FAQ…'**
  String get settingsOpeningFaq;

  /// No description provided for @settingsFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get settingsFeedback;

  /// No description provided for @settingsOpeningFeedback.
  ///
  /// In en, this message translates to:
  /// **'Opening feedback form…'**
  String get settingsOpeningFeedback;

  /// No description provided for @settingsShareApp.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get settingsShareApp;

  /// No description provided for @settingsShareLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Share link copied!'**
  String get settingsShareLinkCopied;

  /// No description provided for @settingsFollowUs.
  ///
  /// In en, this message translates to:
  /// **'Follow Us'**
  String get settingsFollowUs;

  /// No description provided for @settingsOpeningSocial.
  ///
  /// In en, this message translates to:
  /// **'Opening social page…'**
  String get settingsOpeningSocial;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsOpeningPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Opening Privacy Policy…'**
  String get settingsOpeningPrivacy;

  /// No description provided for @settingsMadeWith.
  ///
  /// In en, this message translates to:
  /// **'Made with ♥ by TaskFlow Team'**
  String get settingsMadeWith;

  /// No description provided for @settingsCopyright.
  ///
  /// In en, this message translates to:
  /// **'© 2025 TaskFlow Inc. All rights reserved.'**
  String get settingsCopyright;

  /// No description provided for @syncProviderGoogleCalendar.
  ///
  /// In en, this message translates to:
  /// **'Google Calendar'**
  String get syncProviderGoogleCalendar;

  /// No description provided for @syncProviderOutlookCalendar.
  ///
  /// In en, this message translates to:
  /// **'Outlook Calendar'**
  String get syncProviderOutlookCalendar;

  /// No description provided for @syncProviderGoogleDrive.
  ///
  /// In en, this message translates to:
  /// **'Google Drive'**
  String get syncProviderGoogleDrive;

  /// No description provided for @syncProviderDeviceCalendar.
  ///
  /// In en, this message translates to:
  /// **'Device calendar'**
  String get syncProviderDeviceCalendar;

  /// No description provided for @syncDeviceCalendarPermissionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Calendar permission is needed to use the device calendar.'**
  String get syncDeviceCalendarPermissionNeeded;

  /// No description provided for @syncCalendarFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get syncCalendarFallbackName;

  /// No description provided for @syncCouldNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open {name}.'**
  String syncCouldNotOpen(String name);

  /// No description provided for @syncNoOtherCalendars.
  ///
  /// In en, this message translates to:
  /// **'No other calendars found in {name}.'**
  String syncNoOtherCalendars(String name);

  /// No description provided for @syncCouldNotReachRetryLater.
  ///
  /// In en, this message translates to:
  /// **'Could not reach {name}. It will be retried on the next sync.'**
  String syncCouldNotReachRetryLater(String name);

  /// No description provided for @syncOneWayUpResult.
  ///
  /// In en, this message translates to:
  /// **'{name}: {created} added, {updated} updated'**
  String syncOneWayUpResult(String name, int created, int updated);

  /// No description provided for @syncOneWayDownResult.
  ///
  /// In en, this message translates to:
  /// **'{name}: {created, plural, =1{1 task} other{{created} tasks}} added, {updated} updated'**
  String syncOneWayDownResult(String name, int created, int updated);

  /// No description provided for @syncOneWayStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop using {name}?'**
  String syncOneWayStopTitle(String name);

  /// No description provided for @syncOneWayStopUpBody.
  ///
  /// In en, this message translates to:
  /// **'Tasks will no longer be copied to this calendar. Events already there are kept.'**
  String get syncOneWayStopUpBody;

  /// No description provided for @syncOneWayStopDownBody.
  ///
  /// In en, this message translates to:
  /// **'Events from this calendar will no longer be copied into the app. Tasks already copied are kept.'**
  String get syncOneWayStopDownBody;

  /// No description provided for @syncStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get syncStop;

  /// No description provided for @syncOneWayIntro.
  ///
  /// In en, this message translates to:
  /// **'Copy tasks in one direction only. This is separate from Calendar Sync and works with any of your calendars except the TodApp calendar.'**
  String get syncOneWayIntro;

  /// No description provided for @syncOneWayUpTitle.
  ///
  /// In en, this message translates to:
  /// **'App → calendar'**
  String get syncOneWayUpTitle;

  /// No description provided for @syncOneWayDownTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar → app'**
  String get syncOneWayDownTitle;

  /// No description provided for @syncOneWayUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every task is copied to the calendar. Changes made in the calendar are overwritten and never come back to the app. Your own events in that calendar are left alone.'**
  String get syncOneWayUpSubtitle;

  /// No description provided for @syncOneWayDownSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every event becomes a task, and changes made in the calendar update it. The app never writes to the calendar. They are not copied to other calendars of the same provider, which already show them.'**
  String get syncOneWayDownSubtitle;

  /// No description provided for @syncAddCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add a calendar'**
  String get syncAddCalendar;

  /// No description provided for @syncNoneYet.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get syncNoneYet;

  /// No description provided for @syncOneWayDownHint.
  ///
  /// In en, this message translates to:
  /// **'Events in the calendar you pick become tasks in the app.'**
  String get syncOneWayDownHint;

  /// No description provided for @syncOneWayUpHint.
  ///
  /// In en, this message translates to:
  /// **'All your tasks are copied into the calendar you pick.'**
  String get syncOneWayUpHint;

  /// No description provided for @syncOneWayNowUp.
  ///
  /// In en, this message translates to:
  /// **'Now: app → calendar (will be replaced)'**
  String get syncOneWayNowUp;

  /// No description provided for @syncOneWayNowDown.
  ///
  /// In en, this message translates to:
  /// **'Now: calendar → app (will be replaced)'**
  String get syncOneWayNowDown;

  /// No description provided for @syncNoWritableCalendars.
  ///
  /// In en, this message translates to:
  /// **'No calendars you can write to.'**
  String get syncNoWritableCalendars;

  /// No description provided for @syncAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get syncAdd;

  /// No description provided for @syncPermissionGoogleCalendar.
  ///
  /// In en, this message translates to:
  /// **'see your calendars and add or change events in them'**
  String get syncPermissionGoogleCalendar;

  /// No description provided for @syncPermissionGoogleDrive.
  ///
  /// In en, this message translates to:
  /// **'save and restore your backup file'**
  String get syncPermissionGoogleDrive;

  /// No description provided for @syncPermissionOutlookCalendar.
  ///
  /// In en, this message translates to:
  /// **'read and change your calendar'**
  String get syncPermissionOutlookCalendar;

  /// No description provided for @syncProblemCancelled.
  ///
  /// In en, this message translates to:
  /// **'{service} sign-in was cancelled.'**
  String syncProblemCancelled(String service);

  /// No description provided for @syncProblemWhatToDo.
  ///
  /// In en, this message translates to:
  /// **'What to do'**
  String get syncProblemWhatToDo;

  /// No description provided for @syncProblemDetails.
  ///
  /// In en, this message translates to:
  /// **'Details: {detail}'**
  String syncProblemDetails(String detail);

  /// No description provided for @syncClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get syncClose;

  /// No description provided for @syncSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get syncSignInAgain;

  /// No description provided for @syncTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get syncTryAgain;

  /// No description provided for @syncSignedInAgain.
  ///
  /// In en, this message translates to:
  /// **'Signed in to {service} again.'**
  String syncSignedInAgain(String service);

  /// No description provided for @syncCouldNotSignIn.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in to {service}. Check your connection and try again.'**
  String syncCouldNotSignIn(String service);

  /// No description provided for @syncProblemAllowButton.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get syncProblemAllowButton;

  /// No description provided for @syncProblemAcceptButton.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get syncProblemAcceptButton;

  /// No description provided for @syncProblemPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission needed for {service}'**
  String syncProblemPermissionTitle(String service);

  /// No description provided for @syncProblemPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'You are signed in, but {account} has not given this app permission to {permission}. This happens when the permission screen was skipped, a box was left unticked, or the app now asks for something new.'**
  String syncProblemPermissionBody(String account, String permission);

  /// No description provided for @syncProblemStepSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Sign in again\" and choose your account.'**
  String get syncProblemStepSignInAgain;

  /// No description provided for @syncProblemStepKeepPermissions.
  ///
  /// In en, this message translates to:
  /// **'On the {account} screen, keep every permission ticked and tap \"{button}\".'**
  String syncProblemStepKeepPermissions(String account, String button);

  /// No description provided for @syncProblemStepTasksStay.
  ///
  /// In en, this message translates to:
  /// **'Your tasks stay on this device while you do this.'**
  String get syncProblemStepTasksStay;

  /// No description provided for @syncProblemExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to {service} again'**
  String syncProblemExpiredTitle(String service);

  /// No description provided for @syncProblemExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'The saved sign-in is no longer accepted. This happens after a long time without use, a password change, or when access was removed in your {account} account.'**
  String syncProblemExpiredBody(String account);

  /// No description provided for @syncProblemStepApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve the permissions on the {account} screen.'**
  String syncProblemStepApprove(String account);

  /// No description provided for @syncProblemStepTasksEventsStay.
  ///
  /// In en, this message translates to:
  /// **'Your tasks and saved events stay on this device.'**
  String get syncProblemStepTasksEventsStay;

  /// No description provided for @syncProblemOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get syncProblemOfflineTitle;

  /// No description provided for @syncProblemOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'The app could not reach {service}. Nothing was lost; saved events are still shown.'**
  String syncProblemOfflineBody(String service);

  /// No description provided for @syncProblemStepCheckConnection.
  ///
  /// In en, this message translates to:
  /// **'Check that Wi-Fi or mobile data is on.'**
  String get syncProblemStepCheckConnection;

  /// No description provided for @syncProblemStepTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Try again\".'**
  String get syncProblemStepTryAgain;

  /// No description provided for @syncProblemOtherTitle.
  ///
  /// In en, this message translates to:
  /// **'{service} did not respond as expected'**
  String syncProblemOtherTitle(String service);

  /// No description provided for @syncProblemOtherBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong that the app could not identify. Your tasks are safe.'**
  String get syncProblemOtherBody;

  /// No description provided for @syncProblemStepSignOutSupport.
  ///
  /// In en, this message translates to:
  /// **'If it keeps happening, sign out of {account} in the app, sign in again, and send the details below to support.'**
  String syncProblemStepSignOutSupport(String account);

  /// No description provided for @syncStatusTwoWaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Two-way sync · TodApp calendar'**
  String get syncStatusTwoWaySubtitle;

  /// No description provided for @syncStatusSyncedSummary.
  ///
  /// In en, this message translates to:
  /// **'Synced. {app, plural, =1{1 change} other{{app} changes}} in the app, {calendars} in calendars.'**
  String syncStatusSyncedSummary(int app, int calendars);

  /// No description provided for @syncStatusSyncedWithProblems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Synced with 1 problem.} other{Synced with {count} problems.}}'**
  String syncStatusSyncedWithProblems(int count);

  /// No description provided for @syncStatusAllowCalendarAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow calendar access for this app in Android Settings.'**
  String get syncStatusAllowCalendarAccess;

  /// No description provided for @syncAgoNever.
  ///
  /// In en, this message translates to:
  /// **'never'**
  String get syncAgoNever;

  /// No description provided for @syncAgoJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get syncAgoJustNow;

  /// No description provided for @syncAgoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String syncAgoMinutes(int count);

  /// No description provided for @syncAgoHours.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String syncAgoHours(int count);

  /// No description provided for @syncAgoDays.
  ///
  /// In en, this message translates to:
  /// **'{count} d ago'**
  String syncAgoDays(int count);

  /// No description provided for @syncStatusErrorSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out. Sign in again'**
  String get syncStatusErrorSignedOut;

  /// No description provided for @syncStatusErrorPermission.
  ///
  /// In en, this message translates to:
  /// **'Permission needed'**
  String get syncStatusErrorPermission;

  /// No description provided for @syncStatusErrorCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled'**
  String get syncStatusErrorCancelled;

  /// No description provided for @syncStatusErrorOther.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get syncStatusErrorOther;

  /// No description provided for @syncStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync status'**
  String get syncStatusTitle;

  /// No description provided for @syncSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncSyncing;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncStatusCalendars.
  ///
  /// In en, this message translates to:
  /// **'Calendars'**
  String get syncStatusCalendars;

  /// No description provided for @syncStatusNoCalendars.
  ///
  /// In en, this message translates to:
  /// **'No calendars are synced. Turn on Calendar Sync or add a one-way calendar in Settings.'**
  String get syncStatusNoCalendars;

  /// No description provided for @syncStatusLastOk.
  ///
  /// In en, this message translates to:
  /// **'Last successful sync: {when}'**
  String syncStatusLastOk(String when);

  /// No description provided for @syncStatusBackgroundSync.
  ///
  /// In en, this message translates to:
  /// **'Background sync'**
  String get syncStatusBackgroundSync;

  /// No description provided for @syncStatusBackgroundTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync while the app is closed'**
  String get syncStatusBackgroundTitle;

  /// No description provided for @syncStatusBackgroundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'About once an hour, when online. Sign-ins that need the app open are retried when you open it.'**
  String get syncStatusBackgroundSubtitle;

  /// No description provided for @syncStatusConflicts.
  ///
  /// In en, this message translates to:
  /// **'Conflicts'**
  String get syncStatusConflicts;

  /// No description provided for @syncClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get syncClear;

  /// No description provided for @syncStatusConflictsHelp.
  ///
  /// In en, this message translates to:
  /// **'When a task was changed in the app and in a calendar at the same time, the newer change was kept. Check these if something looks wrong.'**
  String get syncStatusConflictsHelp;

  /// No description provided for @syncStatusNoConflicts.
  ///
  /// In en, this message translates to:
  /// **'No conflicts.'**
  String get syncStatusNoConflicts;

  /// No description provided for @syncFix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get syncFix;

  /// No description provided for @syncCalendarSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar Sync'**
  String get syncCalendarSyncTitle;

  /// No description provided for @syncSelectMethod.
  ///
  /// In en, this message translates to:
  /// **'Select sync method'**
  String get syncSelectMethod;

  /// No description provided for @syncCalendarSyncIntro.
  ///
  /// In en, this message translates to:
  /// **'Connect your tasks to a calendar so they appear as events. You can enable multiple providers.'**
  String get syncCalendarSyncIntro;

  /// No description provided for @syncNotSyncedYet.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncNotSyncedYet;

  /// No description provided for @syncLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {when}'**
  String syncLastSynced(String when);

  /// No description provided for @syncNoCalendarsSelected.
  ///
  /// In en, this message translates to:
  /// **'No calendars selected'**
  String get syncNoCalendarsSelected;

  /// No description provided for @syncCalendarsSelected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 calendar selected for sync} other{{count} calendars selected for sync}}'**
  String syncCalendarsSelected(int count);

  /// No description provided for @syncImportEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Import events'**
  String get syncImportEventsTitle;

  /// No description provided for @syncImportEventsDescription.
  ///
  /// In en, this message translates to:
  /// **'Copy events from these calendars into your task list as editable tasks.'**
  String get syncImportEventsDescription;

  /// No description provided for @syncImportAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get syncImportAction;

  /// No description provided for @syncViewOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'View-only events'**
  String get syncViewOnlyTitle;

  /// No description provided for @syncViewOnlyDescription.
  ///
  /// In en, this message translates to:
  /// **'Show events from these calendars in your task list without importing them.'**
  String get syncViewOnlyDescription;

  /// No description provided for @syncShowEventsAction.
  ///
  /// In en, this message translates to:
  /// **'Show events'**
  String get syncShowEventsAction;

  /// No description provided for @syncGooglePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Google Calendars'**
  String get syncGooglePageTitle;

  /// No description provided for @syncOutlookPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Outlook Calendars'**
  String get syncOutlookPageTitle;

  /// No description provided for @syncDevicePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Device Calendars'**
  String get syncDevicePageTitle;

  /// No description provided for @syncConnectedAs.
  ///
  /// In en, this message translates to:
  /// **'Connected as {account}'**
  String syncConnectedAs(String account);

  /// No description provided for @syncUnnamedCalendar.
  ///
  /// In en, this message translates to:
  /// **'Unnamed Calendar'**
  String get syncUnnamedCalendar;

  /// No description provided for @syncUnknownAccount.
  ///
  /// In en, this message translates to:
  /// **'Unknown account'**
  String get syncUnknownAccount;

  /// No description provided for @syncOnThisDevice.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get syncOnThisDevice;

  /// No description provided for @syncDeviceCalendarInSentence.
  ///
  /// In en, this message translates to:
  /// **'device calendar'**
  String get syncDeviceCalendarInSentence;

  /// No description provided for @syncNoCalendarsFound.
  ///
  /// In en, this message translates to:
  /// **'No calendars found'**
  String get syncNoCalendarsFound;

  /// No description provided for @syncTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync tasks'**
  String get syncTasksTitle;

  /// No description provided for @syncTasksDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep your task list and {calendar} up to date together.'**
  String syncTasksDescription(String calendar);

  /// No description provided for @syncTasksToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Sync tasks to calendar'**
  String get syncTasksToCalendar;

  /// No description provided for @syncTasksToCalendarHelp.
  ///
  /// In en, this message translates to:
  /// **'A new calendar \"TodApp\" is used for syncing. Only upcoming tasks are synced; past tasks are not.'**
  String get syncTasksToCalendarHelp;

  /// No description provided for @syncCalendarAccessBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar Access Blocked'**
  String get syncCalendarAccessBlockedTitle;

  /// No description provided for @syncCalendarAccessBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Calendar access was denied. Please enable it in Settings to sync your tasks.'**
  String get syncCalendarAccessBlockedBody;

  /// No description provided for @syncNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not Now'**
  String get syncNotNow;

  /// No description provided for @syncOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get syncOpenSettings;

  /// No description provided for @syncCalendarAccessRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar Access Required'**
  String get syncCalendarAccessRequiredTitle;

  /// No description provided for @syncCalendarAccessRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'To sync your tasks with your device calendar, the app needs calendar access.'**
  String get syncCalendarAccessRequiredBody;

  /// No description provided for @syncGrantAccess.
  ///
  /// In en, this message translates to:
  /// **'Grant Access'**
  String get syncGrantAccess;

  /// No description provided for @syncNoCalendarsOnDevice.
  ///
  /// In en, this message translates to:
  /// **'No calendars found on this device.'**
  String get syncNoCalendarsOnDevice;

  /// No description provided for @syncDeviceCalendarAccessFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not access the device calendar. Please try again.'**
  String get syncDeviceCalendarAccessFailed;

  /// No description provided for @syncProviderDeviceCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Device Calendar'**
  String get syncProviderDeviceCalendarTitle;

  /// No description provided for @syncConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get syncConnected;

  /// No description provided for @syncNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get syncNotConnected;

  /// No description provided for @syncDeviceCardDescription.
  ///
  /// In en, this message translates to:
  /// **'Sync tasks with your device\'s built-in calendar app.'**
  String get syncDeviceCardDescription;

  /// No description provided for @syncNoGoogleCalendars.
  ///
  /// In en, this message translates to:
  /// **'No Google calendars found on this account.'**
  String get syncNoGoogleCalendars;

  /// No description provided for @syncGoogleCardDescription.
  ///
  /// In en, this message translates to:
  /// **'Push tasks to Google Calendar as events. Changes sync automatically.'**
  String get syncGoogleCardDescription;

  /// No description provided for @syncOutlookAccount.
  ///
  /// In en, this message translates to:
  /// **'Outlook Account'**
  String get syncOutlookAccount;

  /// No description provided for @syncNoOutlookCalendars.
  ///
  /// In en, this message translates to:
  /// **'No Outlook calendars found on this account.'**
  String get syncNoOutlookCalendars;

  /// No description provided for @syncOutlookCardDescription.
  ///
  /// In en, this message translates to:
  /// **'Sync tasks with your Microsoft Outlook calendar.'**
  String get syncOutlookCardDescription;

  /// No description provided for @syncEnableSync.
  ///
  /// In en, this message translates to:
  /// **'Enable sync'**
  String get syncEnableSync;

  /// No description provided for @syncManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get syncManage;

  /// No description provided for @syncUntitledEvent.
  ///
  /// In en, this message translates to:
  /// **'Untitled Event'**
  String get syncUntitledEvent;

  /// No description provided for @syncBackupNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get syncBackupNever;

  /// No description provided for @syncBackupFinished.
  ///
  /// In en, this message translates to:
  /// **'Backup finished.'**
  String get syncBackupFinished;

  /// No description provided for @syncNoBackupFound.
  ///
  /// In en, this message translates to:
  /// **'No backup found on Google Drive for this account.'**
  String get syncNoBackupFound;

  /// No description provided for @syncRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore backup?'**
  String get syncRestoreTitle;

  /// No description provided for @syncRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'The backup has {backupCount} tasks. It replaces the {currentCount} tasks on this phone. Tasks added since the backup are removed, also from your synced calendars; they stay in Recently deleted for {days} days.'**
  String syncRestoreBody(int backupCount, int currentCount, int days);

  /// No description provided for @syncRestoreBodyDated.
  ///
  /// In en, this message translates to:
  /// **'The backup from {date} has {backupCount} tasks. It replaces the {currentCount} tasks on this phone. Tasks added since the backup are removed, also from your synced calendars; they stay in Recently deleted for {days} days.'**
  String syncRestoreBodyDated(
    String date,
    int backupCount,
    int currentCount,
    int days,
  );

  /// No description provided for @syncRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get syncRestore;

  /// No description provided for @syncRestored.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Restored 1 task.} other{Restored {count} tasks.}}'**
  String syncRestored(int count);

  /// No description provided for @syncRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore the backup: {error}'**
  String syncRestoreFailed(String error);

  /// No description provided for @syncWhichBackup.
  ///
  /// In en, this message translates to:
  /// **'Which backup?'**
  String get syncWhichBackup;

  /// No description provided for @syncLatestBackup.
  ///
  /// In en, this message translates to:
  /// **'Latest backup'**
  String get syncLatestBackup;

  /// No description provided for @syncBackupTaskCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task} other{{count} tasks}}'**
  String syncBackupTaskCount(int count);

  /// No description provided for @syncDailyCopy.
  ///
  /// In en, this message translates to:
  /// **'Daily copy'**
  String get syncDailyCopy;

  /// No description provided for @syncSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get syncSignOut;

  /// No description provided for @syncSignInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign In with Google'**
  String get syncSignInWithGoogle;

  /// No description provided for @syncNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not Signed In!'**
  String get syncNotSignedIn;

  /// No description provided for @syncBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get syncBackup;

  /// No description provided for @syncAutoBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto Back Up With Google Drive'**
  String get syncAutoBackupTitle;

  /// No description provided for @syncAutoBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Backs up your tasks to Google Drive once a day, even when the app is closed. The last {days} days are kept.'**
  String syncAutoBackupSubtitle(int days);

  /// No description provided for @syncLastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get syncLastBackup;

  /// No description provided for @taskEditCreateTaskButton.
  ///
  /// In en, this message translates to:
  /// **'Create Task'**
  String get taskEditCreateTaskButton;

  /// Fills the task fields from what quick add understood
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get taskEditApply;

  /// No description provided for @taskEditTitleNew.
  ///
  /// In en, this message translates to:
  /// **'Create New Task'**
  String get taskEditTitleNew;

  /// No description provided for @taskEditTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Task'**
  String get taskEditTitleEdit;

  /// No description provided for @taskEditFromTemplate.
  ///
  /// In en, this message translates to:
  /// **'From template'**
  String get taskEditFromTemplate;

  /// No description provided for @taskEditNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Task name or prompt text'**
  String get taskEditNameLabel;

  /// No description provided for @taskEditNameHint.
  ///
  /// In en, this message translates to:
  /// **'What needs doing?'**
  String get taskEditNameHint;

  /// No description provided for @taskEditNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Task note'**
  String get taskEditNoteLabel;

  /// No description provided for @taskEditNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add details (optional)'**
  String get taskEditNoteHint;

  /// No description provided for @taskEditSubtasks.
  ///
  /// In en, this message translates to:
  /// **'Subtasks'**
  String get taskEditSubtasks;

  /// No description provided for @taskEditAddSubtask.
  ///
  /// In en, this message translates to:
  /// **'Add subtask'**
  String get taskEditAddSubtask;

  /// Title of the add subtask dialog
  ///
  /// In en, this message translates to:
  /// **'Add Subtask'**
  String get taskEditAddSubtaskTitle;

  /// No description provided for @taskEditEditSubtask.
  ///
  /// In en, this message translates to:
  /// **'Edit Subtask'**
  String get taskEditEditSubtask;

  /// No description provided for @taskEditSubtaskName.
  ///
  /// In en, this message translates to:
  /// **'Subtask Name'**
  String get taskEditSubtaskName;

  /// No description provided for @taskEditSelectDueDate.
  ///
  /// In en, this message translates to:
  /// **'Select Due Date'**
  String get taskEditSelectDueDate;

  /// No description provided for @taskEditSelectDueTime.
  ///
  /// In en, this message translates to:
  /// **'Select Due Time'**
  String get taskEditSelectDueTime;

  /// No description provided for @taskEditDueDateValue.
  ///
  /// In en, this message translates to:
  /// **'Due Date: {date}'**
  String taskEditDueDateValue(String date);

  /// No description provided for @taskEditDueTimeValue.
  ///
  /// In en, this message translates to:
  /// **'Due Time: {time}'**
  String taskEditDueTimeValue(String time);

  /// No description provided for @taskEditAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get taskEditAdd;

  /// No description provided for @taskEditDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get taskEditDueDate;

  /// Calendar format button
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get taskEditCalendarMonth;

  /// Calendar format button
  ///
  /// In en, this message translates to:
  /// **'2 weeks'**
  String get taskEditCalendarTwoWeeks;

  /// Calendar format button
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get taskEditCalendarWeek;

  /// No description provided for @taskEditSetTime.
  ///
  /// In en, this message translates to:
  /// **'Set time'**
  String get taskEditSetTime;

  /// No description provided for @taskEditStarTask.
  ///
  /// In en, this message translates to:
  /// **'Star this task'**
  String get taskEditStarTask;

  /// No description provided for @taskEditRemindBefore.
  ///
  /// In en, this message translates to:
  /// **'Remind before'**
  String get taskEditRemindBefore;

  /// No description provided for @taskEditRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get taskEditRepeat;

  /// No description provided for @taskEditPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get taskEditPriority;

  /// No description provided for @taskEditCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get taskEditCategory;

  /// Built-in category 'None' (stored value stays English)
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get taskEditCategoryNone;

  /// Built-in category
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get taskEditCategoryWork;

  /// Built-in category
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get taskEditCategoryPersonal;

  /// Built-in category
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get taskEditCategoryStudy;

  /// Built-in category
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get taskEditCategoryOthers;

  /// Reminder unit after a number: Remind before [10] [minutes]
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get taskEditReminderMinutes;

  /// No description provided for @taskEditReminderHours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get taskEditReminderHours;

  /// No description provided for @taskEditReminderDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get taskEditReminderDays;

  /// No description provided for @taskEditReminderWeeks.
  ///
  /// In en, this message translates to:
  /// **'weeks'**
  String get taskEditReminderWeeks;

  /// No reminder
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get taskEditReminderNone;

  /// Repeat option
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get taskEditRepeatNone;

  /// Repeat option
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get taskEditRepeatDaily;

  /// Repeat option
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get taskEditRepeatWeekly;

  /// Repeat option
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get taskEditRepeatMonthly;

  /// Repeat option
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get taskEditRepeatYearly;

  /// Repeat option that opens the custom repeat editor
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get taskEditRepeatCustom;

  /// Repeat rule on a task card
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get taskEditRuleDaily;

  /// No description provided for @taskEditRuleEveryNDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every day} other{Every {count} days}}'**
  String taskEditRuleEveryNDays(int count);

  /// No description provided for @taskEditRuleEveryWeekday.
  ///
  /// In en, this message translates to:
  /// **'Every weekday'**
  String get taskEditRuleEveryWeekday;

  /// days: short weekday names, e.g. Mon, Wed
  ///
  /// In en, this message translates to:
  /// **'Weekly on {days}'**
  String taskEditRuleWeeklyOn(String days);

  /// No description provided for @taskEditRuleEveryNWeeksOn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Weekly on {days}} other{Every {count} weeks on {days}}}'**
  String taskEditRuleEveryNWeeksOn(int count, String days);

  /// e.g. Monthly on the last Fri
  ///
  /// In en, this message translates to:
  /// **'Monthly on the {ordinal} {weekday}'**
  String taskEditRuleMonthlyOnNth(String ordinal, String weekday);

  /// No description provided for @taskEditRuleEveryNMonthsOnNth.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Monthly on the {ordinal} {weekday}} other{Every {count} months on the {ordinal} {weekday}}}'**
  String taskEditRuleEveryNMonthsOnNth(
    int count,
    String ordinal,
    String weekday,
  );

  /// No description provided for @taskEditRuleMonthlyOnDay.
  ///
  /// In en, this message translates to:
  /// **'Monthly on day {day}'**
  String taskEditRuleMonthlyOnDay(int day);

  /// No description provided for @taskEditRuleEveryNMonthsOnDay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Monthly on day {day}} other{Every {count} months on day {day}}}'**
  String taskEditRuleEveryNMonthsOnDay(int count, int day);

  /// date: day and month, e.g. 7 Dec
  ///
  /// In en, this message translates to:
  /// **'Yearly on {date}'**
  String taskEditRuleYearlyOn(String date);

  /// No description provided for @taskEditRuleEveryNYearsOn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Yearly on {date}} other{Every {count} years on {date}}}'**
  String taskEditRuleEveryNYearsOn(int count, String date);

  /// A repeat rule that ends after a number of times
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{rule}, 1 time} other{{rule}, {count} times}}'**
  String taskEditRuleTimes(int count, String rule);

  /// No description provided for @taskEditRuleUntil.
  ///
  /// In en, this message translates to:
  /// **'{rule}, until {date}'**
  String taskEditRuleUntil(String rule, String date);

  /// Ordinal in 'Monthly on the 1st Mon'
  ///
  /// In en, this message translates to:
  /// **'1st'**
  String get taskEditOrdinal1;

  /// No description provided for @taskEditOrdinal2.
  ///
  /// In en, this message translates to:
  /// **'2nd'**
  String get taskEditOrdinal2;

  /// No description provided for @taskEditOrdinal3.
  ///
  /// In en, this message translates to:
  /// **'3rd'**
  String get taskEditOrdinal3;

  /// No description provided for @taskEditOrdinal4.
  ///
  /// In en, this message translates to:
  /// **'4th'**
  String get taskEditOrdinal4;

  /// Ordinal in 'Monthly on the last Fri'
  ///
  /// In en, this message translates to:
  /// **'last'**
  String get taskEditOrdinalLast;

  /// No description provided for @taskEditCustomRepeat.
  ///
  /// In en, this message translates to:
  /// **'Custom repeat'**
  String get taskEditCustomRepeat;

  /// No description provided for @taskEditEveryNWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every week} other{Every {count} weeks}}'**
  String taskEditEveryNWeeks(int count);

  /// No description provided for @taskEditEveryNMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every month} other{Every {count} months}}'**
  String taskEditEveryNMonths(int count);

  /// No description provided for @taskEditEveryNYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every year} other{Every {count} years}}'**
  String taskEditEveryNYears(int count);

  /// No description provided for @taskEditFewer.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get taskEditFewer;

  /// No description provided for @taskEditMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get taskEditMore;

  /// No description provided for @taskEditOnDay.
  ///
  /// In en, this message translates to:
  /// **'On day {day}'**
  String taskEditOnDay(int day);

  /// No description provided for @taskEditOnNthWeekday.
  ///
  /// In en, this message translates to:
  /// **'On the {ordinal} {weekday}'**
  String taskEditOnNthWeekday(String ordinal, String weekday);

  /// No description provided for @taskEditEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get taskEditEnds;

  /// No description provided for @taskEditNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get taskEditNever;

  /// No description provided for @taskEditOnADate.
  ///
  /// In en, this message translates to:
  /// **'On a date'**
  String get taskEditOnADate;

  /// No description provided for @taskEditOnDate.
  ///
  /// In en, this message translates to:
  /// **'On {date}'**
  String taskEditOnDate(String date);

  /// Repeat ends after a number of times
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{After 1 time} other{After {count} times}}'**
  String taskEditAfterCount(int count);

  /// No description provided for @taskEditNextDates.
  ///
  /// In en, this message translates to:
  /// **'Next: {dates}'**
  String taskEditNextDates(String dates);

  /// No description provided for @taskEditDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get taskEditDone;

  /// No description provided for @taskEditAiNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'AI is not set up in this build yet.'**
  String get taskEditAiNotSetUp;

  /// No description provided for @taskEditAiTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'AI is turned off for now. Try again later.'**
  String get taskEditAiTurnedOff;

  /// No description provided for @taskEditAiSuggestionsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not get suggestions. Check your connection.'**
  String get taskEditAiSuggestionsFailed;

  /// No description provided for @taskEditTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get taskEditTryAgain;

  /// No description provided for @taskEditThinkingOfSteps.
  ///
  /// In en, this message translates to:
  /// **'Thinking of steps…'**
  String get taskEditThinkingOfSteps;

  /// No description provided for @taskEditNoNewSteps.
  ///
  /// In en, this message translates to:
  /// **'No new steps were suggested.'**
  String get taskEditNoNewSteps;

  /// No description provided for @taskEditStepsSuggestedFor.
  ///
  /// In en, this message translates to:
  /// **'Suggested for “{name}”. Untick the ones you don’t want.'**
  String taskEditStepsSuggestedFor(String name);

  /// No description provided for @taskEditAddSteps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 step} other{Add {count} steps}}'**
  String taskEditAddSteps(int count);

  /// No description provided for @taskEditStepCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 step} other{{count} steps}}'**
  String taskEditStepCount(int count);

  /// No description provided for @taskEditCreateFromTemplate.
  ///
  /// In en, this message translates to:
  /// **'Create from template'**
  String get taskEditCreateFromTemplate;

  /// No description provided for @taskEditNoTemplates.
  ///
  /// In en, this message translates to:
  /// **'No templates yet. Long-press a task and choose “Save as template”.'**
  String get taskEditNoTemplates;

  /// No description provided for @taskEditDeleteTemplate.
  ///
  /// In en, this message translates to:
  /// **'Delete template'**
  String get taskEditDeleteTemplate;

  /// No description provided for @taskEditDeleteRepeatingTask.
  ///
  /// In en, this message translates to:
  /// **'Delete repeating task'**
  String get taskEditDeleteRepeatingTask;

  /// No description provided for @taskEditEditRepeatingTask.
  ///
  /// In en, this message translates to:
  /// **'Edit repeating task'**
  String get taskEditEditRepeatingTask;

  /// Fallback title; action is a verb given by the caller
  ///
  /// In en, this message translates to:
  /// **'{action} repeating task'**
  String taskEditRepeatingTaskTitle(String action);

  /// No description provided for @taskEditThisOccurrence.
  ///
  /// In en, this message translates to:
  /// **'This occurrence'**
  String get taskEditThisOccurrence;

  /// No description provided for @taskEditThisAndFollowing.
  ///
  /// In en, this message translates to:
  /// **'This and following'**
  String get taskEditThisAndFollowing;

  /// No description provided for @taskEditAllOccurrences.
  ///
  /// In en, this message translates to:
  /// **'All occurrences'**
  String get taskEditAllOccurrences;

  /// No description provided for @taskEditDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get taskEditDelete;

  /// No description provided for @taskEditNewCategoryName.
  ///
  /// In en, this message translates to:
  /// **'New category name'**
  String get taskEditNewCategoryName;

  /// No description provided for @taskEditAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get taskEditAddCategory;

  /// No description provided for @taskEditHideCategory.
  ///
  /// In en, this message translates to:
  /// **'Hide category'**
  String get taskEditHideCategory;

  /// No description provided for @taskEditUnhideCategory.
  ///
  /// In en, this message translates to:
  /// **'Unhide category'**
  String get taskEditUnhideCategory;

  /// No description provided for @taskEditEditCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get taskEditEditCategory;

  /// No description provided for @taskEditCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get taskEditCategoryName;

  /// No description provided for @taskEditUnhide.
  ///
  /// In en, this message translates to:
  /// **'Unhide'**
  String get taskEditUnhide;

  /// No description provided for @taskEditClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get taskEditClose;

  /// No description provided for @taskEditFileBytes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 byte} other{{count} bytes}}'**
  String taskEditFileBytes(int count);

  /// No description provided for @taskEditPlanOnToday.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is on today'**
  String taskEditPlanOnToday(String name);

  /// No description provided for @taskEditPlanMovedToToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Moved 1 task to today} other{Moved {count} tasks to today}}'**
  String taskEditPlanMovedToToday(int count);

  /// No description provided for @taskEditPlanMovedTo.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" moved to {date}'**
  String taskEditPlanMovedTo(String name, String date);

  /// No description provided for @taskEditPlanNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get taskEditPlanNoDate;

  /// No description provided for @taskEditGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get taskEditGoodMorning;

  /// No description provided for @taskEditGoodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get taskEditGoodAfternoon;

  /// No description provided for @taskEditGoodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get taskEditGoodEvening;

  /// No description provided for @taskEditPlanSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get taskEditPlanSuggested;

  /// No description provided for @taskEditPlanSuggestedHint.
  ///
  /// In en, this message translates to:
  /// **'Coming up soon or without a date. Pull one into today?'**
  String get taskEditPlanSuggestedHint;

  /// Group header for tasks due after today (shown in capitals)
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get taskListUpcoming;

  /// Group header / filter option for open tasks whose due time has passed
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get taskListMissed;

  /// Group header for completed tasks due before today
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get taskListPast;

  /// Group header / label for tasks without a due date
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get taskListNoDate;

  /// Number of tasks under a group header or in the filtered list
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task} other{{count} tasks}}'**
  String taskListTaskCount(int count);

  /// Empty task list
  ///
  /// In en, this message translates to:
  /// **'No tasks here'**
  String get taskListEmpty;

  /// Hint under the empty task list
  ///
  /// In en, this message translates to:
  /// **'Tap + to add one'**
  String get taskListEmptyHint;

  /// Empty list when showing completed tasks
  ///
  /// In en, this message translates to:
  /// **'No completed tasks'**
  String get taskListNoCompletedTasks;

  /// Button on the Missed group that moves overdue tasks to today
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Move to today} other{Move {count} to today}}'**
  String taskListMoveToToday(int count);

  /// Snackbar after moving overdue tasks to today
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Moved 1 task to today} other{Moved {count} tasks to today}}'**
  String taskListMovedToToday(int count);

  /// Tooltip of the button that switches back to open tasks
  ///
  /// In en, this message translates to:
  /// **'Hide completed'**
  String get taskListHideCompleted;

  /// Tooltip of the button that shows completed tasks
  ///
  /// In en, this message translates to:
  /// **'Show completed'**
  String get taskListShowCompleted;

  /// Warning banner on the task list
  ///
  /// In en, this message translates to:
  /// **'Urgent tasks need attention — tap to review'**
  String get taskListUrgentBanner;

  /// Calendar sync progress bar
  ///
  /// In en, this message translates to:
  /// **'Syncing {percent}%'**
  String taskListSyncing(String percent);

  /// Snackbar after saving a task as a template
  ///
  /// In en, this message translates to:
  /// **'Saved template “{name}”. Long-press + to use it.'**
  String taskListTemplateSaved(String name);

  /// Snackbar after AI split a task into steps
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 step} other{Added {count} steps}}'**
  String taskListStepsAdded(int count);

  /// No description provided for @taskListNoCalendarEventsToday.
  ///
  /// In en, this message translates to:
  /// **'No calendar events today'**
  String get taskListNoCalendarEventsToday;

  /// Title of the urgent tasks dialog
  ///
  /// In en, this message translates to:
  /// **'Pending Priority Tasks'**
  String get taskListPendingPriorityTasks;

  /// No description provided for @taskListHighPriority.
  ///
  /// In en, this message translates to:
  /// **'High Priority'**
  String get taskListHighPriority;

  /// No description provided for @taskListMediumPriority.
  ///
  /// In en, this message translates to:
  /// **'Medium Priority'**
  String get taskListMediumPriority;

  /// Due date and time of a task in the urgent tasks dialog
  ///
  /// In en, this message translates to:
  /// **'Due: {date}'**
  String taskListDue(String date);

  /// No description provided for @taskListSyncOffline.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Showing saved calendar events.'**
  String get taskListSyncOffline;

  /// Snackbar button that explains a sync problem; the sync messages name it
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get taskListFix;

  /// No description provided for @taskListRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get taskListRetry;

  /// Sync problem snackbar; service is Google Calendar, Outlook, etc.
  ///
  /// In en, this message translates to:
  /// **'{service} needs permission. Tap Fix to allow it.'**
  String taskListSyncNeedsPermission(String service);

  /// No description provided for @taskListSyncSignInExpired.
  ///
  /// In en, this message translates to:
  /// **'{service} sign-in expired. Tap Fix to sign in again.'**
  String taskListSyncSignInExpired(String service);

  /// No description provided for @taskListSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'{service} could not sync. Tap Fix for details.'**
  String taskListSyncFailed(String service);

  /// Save-as-template dialog, task without steps
  ///
  /// In en, this message translates to:
  /// **'Keeps the name, note, category, priority, reminder and repeat.'**
  String get taskListTemplateKeeps;

  /// Save-as-template dialog, task with steps
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Keeps the name, note, 1 step, category, priority, reminder and repeat.} other{Keeps the name, note, {count} steps, category, priority, reminder and repeat.}}'**
  String taskListTemplateKeepsSteps(int count);

  /// Relative due day on a task row
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get taskListYesterday;

  /// Snackbar; name is the task name
  ///
  /// In en, this message translates to:
  /// **'{name} was starred'**
  String taskListStarred(String name);

  /// Snackbar; name is the task name
  ///
  /// In en, this message translates to:
  /// **'{name} was unstarred'**
  String taskListUnstarred(String name);

  /// Next occurrence of a repeating task; day is Today, Tomorrow or a date
  ///
  /// In en, this message translates to:
  /// **'Next: {day}'**
  String taskListNext(String day);

  /// Missed occurrences of a repeating task
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 missed} other{{count} missed}}'**
  String taskListMissedCount(int count);

  /// Occurrences of a repeating task done in a row
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} streak}}'**
  String taskListStreak(int count);

  /// No description provided for @taskListSortAToZ.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get taskListSortAToZ;

  /// No description provided for @taskListSortZToA.
  ///
  /// In en, this message translates to:
  /// **'Z to A'**
  String get taskListSortZToA;

  /// No description provided for @taskListSortCreatedAsc.
  ///
  /// In en, this message translates to:
  /// **'Created Date ↑'**
  String get taskListSortCreatedAsc;

  /// No description provided for @taskListSortCreatedDesc.
  ///
  /// In en, this message translates to:
  /// **'Created Date ↓'**
  String get taskListSortCreatedDesc;

  /// No description provided for @taskListSortDueAsc.
  ///
  /// In en, this message translates to:
  /// **'Due Date ↑'**
  String get taskListSortDueAsc;

  /// No description provided for @taskListSortDueDesc.
  ///
  /// In en, this message translates to:
  /// **'Due Date ↓'**
  String get taskListSortDueDesc;

  /// No description provided for @taskListSortStarredFirst.
  ///
  /// In en, this message translates to:
  /// **'Starred First'**
  String get taskListSortStarredFirst;

  /// No description provided for @taskListSortNonStarredFirst.
  ///
  /// In en, this message translates to:
  /// **'Non-Starred First'**
  String get taskListSortNonStarredFirst;

  /// Sort option: the order the user dragged
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get taskListSortManual;

  /// Group option: Today / Upcoming / Missed
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get taskListGroupDefault;

  /// No description provided for @taskListGroupByDay.
  ///
  /// In en, this message translates to:
  /// **'By day'**
  String get taskListGroupByDay;

  /// No description provided for @taskListGroupByMonth.
  ///
  /// In en, this message translates to:
  /// **'By month'**
  String get taskListGroupByMonth;

  /// No description provided for @taskListGroupByYear.
  ///
  /// In en, this message translates to:
  /// **'By year'**
  String get taskListGroupByYear;

  /// Task filter option
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get taskListCompleted;

  /// Task filter option
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get taskListPending;

  /// No description provided for @taskListFilterDate.
  ///
  /// In en, this message translates to:
  /// **'Date:'**
  String get taskListFilterDate;

  /// No description provided for @taskListFilterSelectedDates.
  ///
  /// In en, this message translates to:
  /// **'Selected dates'**
  String get taskListFilterSelectedDates;

  /// No description provided for @taskListFilterBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get taskListFilterBefore;

  /// No description provided for @taskListFilterAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get taskListFilterAfter;

  /// No description provided for @taskListFilterSelectDates.
  ///
  /// In en, this message translates to:
  /// **'Select dates:'**
  String get taskListFilterSelectDates;

  /// Heading over category, priority and status chips in the filter dialog
  ///
  /// In en, this message translates to:
  /// **'Features:'**
  String get taskListFilterFeatures;

  /// No description provided for @taskListFilterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get taskListFilterApply;

  /// No description provided for @taskListFilterBeforeDate.
  ///
  /// In en, this message translates to:
  /// **'Before {date}'**
  String taskListFilterBeforeDate(String date);

  /// No description provided for @taskListFilterAfterDate.
  ///
  /// In en, this message translates to:
  /// **'After {date}'**
  String taskListFilterAfterDate(String date);

  /// Title of the filtered tasks page
  ///
  /// In en, this message translates to:
  /// **'Filtered Tasks'**
  String get taskListFilteredTasks;

  /// No description provided for @taskListNoFiltersApplied.
  ///
  /// In en, this message translates to:
  /// **'No filters applied'**
  String get taskListNoFiltersApplied;

  /// No description provided for @taskListNoTasksFound.
  ///
  /// In en, this message translates to:
  /// **'No tasks found'**
  String get taskListNoTasksFound;

  /// No description provided for @taskListTryAdjustingFilters.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your filters'**
  String get taskListTryAdjustingFilters;

  /// Heading of today's calendar events on the task list
  ///
  /// In en, this message translates to:
  /// **'Calendar Events'**
  String get taskListCalendarEvents;

  /// Heading with the number of events
  ///
  /// In en, this message translates to:
  /// **'Calendar Events ({count})'**
  String taskListCalendarEventsCount(int count);

  /// Hint in the search box
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get taskListSearchHint;

  /// No description provided for @aiButtonGenerated.
  ///
  /// In en, this message translates to:
  /// **'Tasks generated successfully'**
  String get aiButtonGenerated;

  /// No description provided for @aiButtonNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Check your network connection.'**
  String get aiButtonNetworkError;

  /// No description provided for @settingsTimeZoneAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic (phone\'s time zone)'**
  String get settingsTimeZoneAutomatic;

  /// No description provided for @settingsTimeZoneAutoBadge.
  ///
  /// In en, this message translates to:
  /// **'Auto · {zone}'**
  String settingsTimeZoneAutoBadge(String zone);

  /// No description provided for @settingsTimeZoneChanged.
  ///
  /// In en, this message translates to:
  /// **'Times are now shown in {zone}. Reminders were moved to match.'**
  String settingsTimeZoneChanged(String zone);

  /// No description provided for @aiAppCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'AI could not verify this app. Register this device in Firebase App Check, or turn off App Check enforcement for AI Logic.'**
  String get aiAppCheckFailed;

  /// No description provided for @aiQuotaReached.
  ///
  /// In en, this message translates to:
  /// **'AI has reached its usage limit. Try again later.'**
  String get aiQuotaReached;

  /// No description provided for @aiBusy.
  ///
  /// In en, this message translates to:
  /// **'AI is busy right now. Try again in a minute.'**
  String get aiBusy;

  /// No description provided for @aiAddDoneQuota.
  ///
  /// In en, this message translates to:
  /// **'Added “{name}” without AI (AI usage limit reached)'**
  String aiAddDoneQuota(String name);

  /// No description provided for @aiAddDoneBusy.
  ///
  /// In en, this message translates to:
  /// **'Added “{name}” without AI (AI was busy)'**
  String aiAddDoneBusy(String name);

  /// No description provided for @aiTimedOut.
  ///
  /// In en, this message translates to:
  /// **'AI is taking too long to answer. Try again.'**
  String get aiTimedOut;

  /// No description provided for @aiAddInBackground.
  ///
  /// In en, this message translates to:
  /// **'Adding with AI… you\'ll get a notification.'**
  String get aiAddInBackground;

  /// No description provided for @notifChannelMessages.
  ///
  /// In en, this message translates to:
  /// **'App messages'**
  String get notifChannelMessages;

  /// No description provided for @notifChannelMessagesDesc.
  ///
  /// In en, this message translates to:
  /// **'Results of work done in the background, such as AI add'**
  String get notifChannelMessagesDesc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'en',
    'es',
    'hi',
    'ja',
    'si',
    'ta',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'hi':
      return AppLocalizationsHi();
    case 'ja':
      return AppLocalizationsJa();
    case 'si':
      return AppLocalizationsSi();
    case 'ta':
      return AppLocalizationsTa();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
