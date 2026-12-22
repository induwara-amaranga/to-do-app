// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Sinhala Sinhalese (`si`).
class AppLocalizationsSi extends AppLocalizations {
  AppLocalizationsSi([String locale = 'si']) : super(locale);

  @override
  String get appTitle => 'කළ යුතු දේ';

  @override
  String get addTask => 'කාර්යයක් එක් කරන්න';

  @override
  String get newTask => 'නව කාර්යය';

  @override
  String get today => 'අද';

  @override
  String get todaysPlan => 'අද සැලැස්ම';

  @override
  String get settings => 'සැකසුම්';

  @override
  String get recentlyDeleted => 'මෑතදී මකා දැමූ';

  @override
  String get importIcs => 'ආයාත කරන්න (.ics)';

  @override
  String get rateApp => 'යෙදුම ශ්‍රේණිගත කරන්න';

  @override
  String get shareApp => 'මිතුරන් සමඟ බෙදාගන්න';

  @override
  String get contactSupport => 'සහාය කණ්ඩායම අමතන්න';

  @override
  String get signIn => 'පුරනය වන්න';

  @override
  String get tapToSignIn => 'පුරනය වීමට තට්ටු කරන්න';

  @override
  String get navCalendar => 'දින දර්ශනය';

  @override
  String get navTasks => 'කාර්යයන්';

  @override
  String get navStatistics => 'සංඛ්‍යාලේඛන';

  @override
  String get viewOptions => 'දර්ශන විකල්ප';

  @override
  String get taskDeleted => 'කාර්යය මකා දමන ලදී';

  @override
  String get undo => 'අහෝසි කරන්න';

  @override
  String taskMarkedDone(String name) {
    return '\"$name\" අවසන් ලෙස සලකුණු කළා';
  }

  @override
  String get hide => 'සඟවන්න';

  @override
  String get noTasks => 'කාර්යයන් නැත';

  @override
  String get newTaskFromTemplate => 'සැකිල්ලකින් නව කාර්යයක්';

  @override
  String addedFromTemplate(String name) {
    return 'සැකිල්ලෙන් \"$name\" එක් කළා';
  }

  @override
  String get calendarSynced => 'දින දර්ශනය සාර්ථකව සමමුහුර්ත කළා';

  @override
  String get saveAsTemplate => 'සැකිල්ලක් ලෙස සුරකින්න';

  @override
  String get templateName => 'සැකිල්ලේ නම';

  @override
  String get cancel => 'අවලංගු කරන්න';

  @override
  String get save => 'සුරකින්න';

  @override
  String moveTask(String name) {
    return '\"$name\" ගෙන යන්න';
  }

  @override
  String get pickDate => 'දිනයක් තෝරන්න…';

  @override
  String get nothingPlanned =>
      'කිසිවක් සැලසුම් කර නැත. ඔබේ දවස භුක්ති විඳින්න!';

  @override
  String get allToToday => 'සියල්ල අදට';

  @override
  String get doToday => 'අද කරන්න';

  @override
  String get move => 'ගෙන යන්න';

  @override
  String get sortBy => 'අනුපිළිවෙළ';

  @override
  String get groupBy => 'කාණ්ඩ කරන්න';

  @override
  String get filterTasks => 'කාර්යයන් පෙරන්න';

  @override
  String get manageCategories => 'ප්‍රවර්ග කළමනාකරණය';

  @override
  String get savedTimetables => 'සුරකින ලද කාලසටහන්';

  @override
  String get syncWithCalendar => 'දින දර්ශනය සමඟ සමමුහුර්ත කරන්න';

  @override
  String get sectionGeneral => 'සාමාන්‍ය';

  @override
  String get sectionPreferences => 'මනාපයන්';

  @override
  String get sectionDataPrivacy => 'දත්ත සහ පෞද්ගලිකත්වය';

  @override
  String get sectionAbout => 'පිළිබඳව';

  @override
  String get notificationsReminders => 'දැනුම්දීම් සහ සිහිකැඳවීම්';

  @override
  String get notificationsRemindersSub => 'ඇඟවීම්, නාද රටා, සිහිකැඳවීම්';

  @override
  String get theme => 'තේමාව';

  @override
  String get themeSub => 'පෙනුම සහ වර්ණ';

  @override
  String get syncCalendar => 'දින දර්ශනය සමමුහුර්ත කිරීම';

  @override
  String get syncCalendarSub => 'ඔබේ දින දර්ශන සම්බන්ධ කරන්න';

  @override
  String get oneWayCalendars => 'ඒක-දිශා දින දර්ශන';

  @override
  String get oneWayCalendarsSub =>
      'කාර්යයන් දින දර්ශනයකට හෝ එයින් පිටපත් කරන්න';

  @override
  String get syncStatus => 'සමමුහුර්ත තත්ත්වය';

  @override
  String get syncStatusSub => 'අවසන් සමමුහුර්තය, ගැටලු, ගැටුම්';

  @override
  String get widget => 'විජට්';

  @override
  String get widgetSub => 'මුල් තිර විජට් සැකසුම්';

  @override
  String get dateTime => 'දිනය සහ වේලාව';

  @override
  String get dateTimeSub => 'ආකෘතිය, කාල කලාපය, පළමු දිනය';

  @override
  String get completionTone => 'කාර්යය අවසන් කිරීමේ නාදය';

  @override
  String get completionToneSub => 'කාර්යයක් අවසන් වූ විට ශබ්දයක් වාදනය කරන්න';

  @override
  String get completionAnimation => 'කාර්යය අවසන් කිරීමේ සජීවිකරණය';

  @override
  String get completionAnimationSub => 'සැමරුම් සජීවිකරණය පෙන්වන්න';

  @override
  String get defaultCategory => 'පෙරනිමි ප්‍රවර්ගය';

  @override
  String get defaultCategorySub => 'නව කාර්යයන් සඳහා';

  @override
  String get removePastTasks => 'පැරණි කාර්යයන් ඉවත් කරන්න';

  @override
  String get removePastTasksSub => 'පැරණි කාර්යයන් ස්වයංක්‍රීයව මකා දැමේ';

  @override
  String get language => 'භාෂාව';

  @override
  String get exportTasks => 'කාර්යයන් අපනයනය';

  @override
  String get exportTasksSub => 'පැතුරුම්පත් සඳහා CSV, දින දර්ශන සඳහා ICS';

  @override
  String get appLock => 'යෙදුම් අගුල';

  @override
  String get appLockSub => 'විවෘත කිරීමට ඇඟිලි සලකුණ, මුහුණ හෝ තිර අගුල';

  @override
  String get about => 'පිළිබඳව';

  @override
  String get widgetAppearance => 'විජට් පෙනුම';

  @override
  String get widgetStyle => 'විජට් විලාසය';

  @override
  String get widgetContent => 'විජට් අන්තර්ගතය';

  @override
  String get showCompletedTasks => 'අවසන් කළ කාර්යයන් පෙන්වන්න';

  @override
  String get priorityTasksOnly => 'ප්‍රමුඛතා කාර්යයන් පමණක් පෙන්වන්න';

  @override
  String get priorityTasksOnlySub => 'අඩු ප්‍රමුඛතා කාර්යයන් සඟවයි';

  @override
  String get numberOfTasks => 'කාර්යයන් ගණන';

  @override
  String get tasksToShow => 'පෙන්විය යුතු කාර්යයන්';

  @override
  String get addToHomeScreen => 'මුල් තිරයට එක් කරන්න';

  @override
  String get todayWidget => 'අද විජට්';

  @override
  String get todayWidgetSub => 'අද කාර්යයන්, සලකුණු කොටු සමඟ';

  @override
  String get quickAddWidget => 'AI එක් කිරීමේ විජට්';

  @override
  String get quickAddWidgetSub =>
      'පෙළ පිටපත් කර තට්ටු කරන්න: AI එය කාර්යයක් බවට පත් කරයි';

  @override
  String get widgetPinUnsupported =>
      'ඔබේ දියත්කරණයට යෙදුමෙන් විජට් එක් කළ නොහැක. මුල් තිරය දිගු වේලාවක් ඔබා විජට් තෝරන්න.';

  @override
  String get widgetResizeHint =>
      'විජට් ප්‍රමාණය වෙනස් කිරීමට, මුල් තිරයේ එය දිගු වේලාවක් ඔබන්න. කෙටි විට පේළි අඩුවෙන් ද පටු විට වේලාවන් නොමැතිව ද පෙන්වයි.';

  @override
  String get styleCompact => 'සංක්ෂිප්ත';

  @override
  String get styleExpanded => 'විස්තීර්ණ';

  @override
  String get styleMinimal => 'අවම';

  @override
  String widgetLeft(String count) {
    return 'ඉතිරි $count';
  }

  @override
  String widgetHiddenLow(String count) {
    return 'අඩු ප්‍රමුඛතා $count ක් සඟවා ඇත';
  }

  @override
  String get widgetNothingDue => 'අද කිසිවක් නැත';

  @override
  String get widgetAllDone => 'සියල්ල අවසන්!';

  @override
  String get widgetOverdue => 'ප්‍රමාදයි';

  @override
  String get a11yMarkDone => 'අවසන් ලෙස සලකුණු කරන්න';

  @override
  String get a11yMarkNotDone => 'අවසන් නොවූ ලෙස සලකුණු කරන්න';

  @override
  String a11yTaskDone(String name) {
    return '$name, අවසන්';
  }

  @override
  String a11yTaskOpen(String name) {
    return '$name, අවසන් නැත';
  }

  @override
  String get a11yMoreOptions => 'තවත් විකල්ප';

  @override
  String get a11yStarred => 'තරු ලකුණු කළ';

  @override
  String get a11yOpenMenu => 'මෙනුව විවෘත කරන්න';

  @override
  String get a11yRepeats => 'පුනරාවර්තනය වේ';

  @override
  String get priorityHigh => 'ඉහළ';

  @override
  String get priorityMedium => 'මධ්‍යම';

  @override
  String get priorityLow => 'අඩු';

  @override
  String get tabAll => 'සියල්ල';

  @override
  String get star => 'තරුව යොදන්න';

  @override
  String get unstar => 'තරුව ඉවත් කරන්න';

  @override
  String get edit => 'සංස්කරණය';

  @override
  String get splitIntoSteps => 'පියවරවලට බෙදන්න';

  @override
  String get addTaskButton => 'කාර්යය එක් කරන්න';

  @override
  String get saveChanges => 'වෙනස්කම් සුරකින්න';

  @override
  String get tomorrow => 'හෙට';

  @override
  String get inTwoDays => 'දින 2කින්';

  @override
  String get nextWeek => 'ලබන සතිය';

  @override
  String get stickyNotes => 'ඇලෙන සටහන්';

  @override
  String get newStickyNote => 'නව ඇලෙන සටහනක්';

  @override
  String get stickyNotesButton =>
      'ඇලෙන සටහන් (නව සටහනකට තට්ටු කරන්න, සියලු සටහන් සඳහා ඔබාගෙන සිටින්න)';

  @override
  String get noStickyNotes => 'තවම ඇලෙන සටහන් නැත';

  @override
  String get noStickyNotesHint =>
      'යමක් ලියා තබන්න. සටහන් අතර යාමට වමට සහ දකුණට ස්වයිප් කරන්න.';

  @override
  String get newNote => 'නව සටහන';

  @override
  String get noteHint => 'යමක් ලියන්න…';

  @override
  String get pinToTasks => 'කාර්ය ලැයිස්තුවට අමුණන්න';

  @override
  String get unpinFromTasks => 'කාර්ය ලැයිස්තුවෙන් ඉවත් කරන්න';

  @override
  String get notePinned => 'කාර්ය ලැයිස්තුවට අමුණන ලදී';

  @override
  String get noteUnpinned => 'කාර්ය ලැයිස්තුවෙන් ඉවත් කරන ලදී';

  @override
  String get deleteNote => 'සටහන මකන්න';

  @override
  String get noteDeleted => 'සටහන මකා දමන ලදී';

  @override
  String noteCounter(int index, int count) {
    return '$count න් $index';
  }

  @override
  String get pinnedNotes => 'අමුණා ඇති සටහන්';

  @override
  String openNote(String title) {
    return 'සටහන විවෘත කරන්න: $title';
  }

  @override
  String get aiAddLabel => 'AI එක් කිරීම';

  @override
  String aiAddWorking(String text) {
    return '“$text” එක් කරමින්…';
  }

  @override
  String aiAddDone(String name) {
    return '“$name” එක් කළා';
  }

  @override
  String aiAddDoneWithoutAi(String name) {
    return '“$name” එක් කළා (AI නොමැති නිසා AI නොමැතිව කියවන ලදී)';
  }

  @override
  String get aiAddNothingCopied =>
      'කිසිවක් පිටපත් කර නැත. යම් පෙළක් පිටපත් කර, AI එක් කිරීම තට්ටු කරන්න.';

  @override
  String get screensStatsTitle => 'ඵලදායිතාව';

  @override
  String get screensStatsNoInsight =>
      'ඔබේ ඵලදායිතා අදහස් දැකීමට කාර්යයන් එක් කර සම්පූර්ණ කරමින් සිටින්න.';

  @override
  String screensStatsBestDay(String day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'කාර්යයන් $countක්',
      one: 'කාර්යයක්',
    );
    return '$day ඔබේ වඩාත්ම ඵලදායී දිනයයි, $_temp0 සම්පූර්ණ කර ඇත. හොඳම ප්‍රතිඵල සඳහා ඉහළ ප්‍රමුඛතා කාර්යයන් එදිනට සැලසුම් කරන්න.';
  }

  @override
  String get screensStatsStartAdding =>
      'ඔබේ ප්‍රගතිය නිරීක්ෂණය කිරීමට කාර්යයන් එක් කිරීම අරඹන්න!';

  @override
  String get screensStatsMotivation80 =>
      'විශිෂ්ටයි! ඔබ ඉතා හොඳින් කරනවා. දිගටම කරගෙන යන්න!';

  @override
  String get screensStatsMotivation60 =>
      'ඔබ ඉතා හොඳින් කරනවා! දිගටම හොඳින් කරගෙන යන්න.';

  @override
  String get screensStatsMotivation40 =>
      'හොඳ ප්‍රගතියක්! ඔබේ ඉලක්ක කරා යාමට තව ටිකක් උත්සාහ කරන්න.';

  @override
  String get screensStatsMotivationLow =>
      'අවධානයෙන් සිටින්න! පළමුව ඉහළ ප්‍රමුඛතා කාර්යයන් කරන්න.';

  @override
  String get screensStatsNotAvailable => 'නැත';

  @override
  String get screensStatsCompletedBadge => 'සම්පූර්ණයි';

  @override
  String get screensStatsCompletedInPast => 'අතීතයේ සම්පූර්ණ කළ';

  @override
  String get screensStatsMissedInPast => 'අතීතයේ මඟ හැරුණු';

  @override
  String get screensStatsPerformanceInsight => 'කාර්ය සාධන අදහස';

  @override
  String get screensStatsMissedTasks => 'මඟ හැරුණු කාර්යයන්';

  @override
  String get screensStatsPendingTasks => 'ඉතිරි කාර්යයන්';

  @override
  String get screensStatsPendingByPriority => 'ප්‍රමුඛතාව අනුව ඉතිරි';

  @override
  String get screensStatsWeeklyProgress => 'සතිපතා ප්‍රගතිය';

  @override
  String get screensStatsPendingByCategory => 'කාණ්ඩය අනුව ඉතිරි';

  @override
  String get screensStatsNoPending => 'ඉතිරි කාර්යයන් නැත';

  @override
  String screensStatsPendingTotal(int count) {
    return 'ඉතිරි කාර්යයන් : $count';
  }

  @override
  String screensStatsMissedTotal(int count) {
    return 'මඟ හැරුණු කාර්යයන් : $count';
  }

  @override
  String screensBinRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'කාර්යයන් $countක් ප්‍රතිසාධනය කළා.',
      one: 'කාර්යය ප්‍රතිසාධනය කළා.',
    );
    return '$_temp0';
  }

  @override
  String get screensBinDeleteForeverTitle => 'සදහටම මකන්නද?';

  @override
  String screensBinDeleteForeverBody(String name) {
    return '\"$name\" සදහටම ඉවත් කෙරේ. මෙය අහෝසි කළ නොහැක.';
  }

  @override
  String get screensBinDelete => 'මකන්න';

  @override
  String get screensBinEmptyTitle => 'මෑතදී මකා දැමූ ඒවා හිස් කරන්නද?';

  @override
  String screensBinEmptyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'කාර්යයන් $countක් සදහටම ඉවත් කෙරේ.',
      one: 'කාර්යයක් සදහටම ඉවත් කෙරේ.',
    );
    return '$_temp0 මෙය අහෝසි කළ නොහැක.';
  }

  @override
  String get screensBinEmpty => 'හිස් කරන්න';

  @override
  String get screensAgoJustNow => 'දැන්ම';

  @override
  String screensAgoMinutes(int count) {
    return 'මිනිත්තු $countකට පෙර';
  }

  @override
  String screensAgoHours(int count) {
    return 'පැය $countකට පෙර';
  }

  @override
  String get screensAgoYesterday => 'ඊයේ';

  @override
  String screensAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'දින $countකට පෙර',
      one: 'දිනකට පෙර',
    );
    return '$_temp0';
  }

  @override
  String get screensNoDate => 'දිනයක් නැත';

  @override
  String get screensBinRestoreAll => 'සියල්ල ප්‍රතිසාධනය කරන්න';

  @override
  String get screensBinNothingHere => 'මෙහි කිසිවක් නැත';

  @override
  String screensBinEmptyHint(int days) {
    return 'මෙහි හෝ සමමුහුර්ත කළ දින දර්ශනයක ඔබ මකන කාර්යයන් දින $daysක් මෙහි තිබේ.';
  }

  @override
  String screensBinRemovedAfter(int days) {
    return 'දින $daysකට පසු කාර්යයන් සදහටම ඉවත් කෙරේ.';
  }

  @override
  String screensBinEntryMeta(String source, String ago, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'දින $daysක් ඉතිරියි',
      one: 'දිනක් ඉතිරියි',
    );
    return '$source $ago · $_temp0';
  }

  @override
  String get screensBinRestore => 'ප්‍රතිසාධනය';

  @override
  String get screensBinDeleteForever => 'සදහටම මකන්න';

  @override
  String get screensDeletedInGoogle => 'Google Calendar තුළ මකා දැමුණි';

  @override
  String get screensDeletedInOutlook => 'Outlook තුළ මකා දැමුණි';

  @override
  String get screensDeletedInPhone => 'දුරකථන දින දර්ශනයේ මකා දැමුණි';

  @override
  String get screensDeletedInApp => 'යෙදුම තුළ මකා දැමුණි';

  @override
  String get screensIcsTitle => '.ics වෙතින් කාර්යයන් ආයාත කරන්න';

  @override
  String get screensIcsNoTasksFound => 'කාර්යයන් හමු නොවීය';

  @override
  String get screensIcsNoTasksYet => 'තවම කාර්යයන් නැත';

  @override
  String get screensIcsFileHasNoTasks => 'තෝරාගත් .ics ගොනුවේ කාර්යයන් නැත.';

  @override
  String get screensIcsSelectHint =>
      'දින දර්ශන අපනයනයකින් කාර්යයන් ආයාත කිරීමට .ics ගොනුවක් තෝරන්න.';

  @override
  String get screensIcsChooseAnother => 'වෙනත් ගොනුවක් තෝරන්න';

  @override
  String get screensIcsSelectFile => '.ics ගොනුව තෝරන්න';

  @override
  String screensIcsTasksFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'කාර්යයන් $countක් හමු විය',
      one: 'කාර්යයක් හමු විය',
    );
    return '$_temp0';
  }

  @override
  String get screensIcsMarkAs => 'මෙම කාර්යයන් ලෙස සලකුණු කරන්න';

  @override
  String get screensIcsStarTasks => 'මෙම කාර්යයන්ට තරු දමන්න';

  @override
  String get screensIcsCategory => 'කාර්ය කාණ්ඩය';

  @override
  String get screensIcsRemindBefore => 'පෙර සිහිකැඳවන්න';

  @override
  String get screensIcsRepeat => 'පුනරාවර්තනය';

  @override
  String get screensIcsPriority => 'කාර්ය ප්‍රමුඛතාව';

  @override
  String get screensIcsImport => 'කාර්යයන්ට ආයාත කරන්න';

  @override
  String screensIcsDue(String date) {
    return 'නියමිත: $date';
  }

  @override
  String get screensIcsUntitledEvent => 'නම් නොකළ සිදුවීම';

  @override
  String screensIcsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'කාර්යයන් $countක් සාර්ථකව ආයාත කළා!',
      one: 'කාර්යයක් සාර්ථකව ආයාත කළා!',
    );
    return '$_temp0';
  }

  @override
  String get screensCalendarMonth => 'මාසය';

  @override
  String get screensCalendarWeek => 'සතිය';

  @override
  String get screensFilesSortBy => 'අනුපිළිවෙළ';

  @override
  String get screensFilesView => 'දසුන';

  @override
  String get screensFilesListView => 'ලැයිස්තු දසුන';

  @override
  String get screensFilesTilesView => 'ටයිල් දසුන';

  @override
  String screensFileBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'බයිට් $count',
    );
    return '$_temp0';
  }

  @override
  String get screensFileRenamed => 'ගොනුව නැවත නම් කළා';

  @override
  String get screensFileDeleted => 'ගොනුව මකා දැමුණි';

  @override
  String get screensFileShare => 'බෙදාගන්න';

  @override
  String get screensFileRename => 'නැවත නම් කරන්න';

  @override
  String get screensFileDelete => 'මකන්න';

  @override
  String get screensFileRenameTitle => 'ගොනුව නැවත නම් කරන්න';

  @override
  String get screensFileNewName => 'නව ගොනු නාමය';

  @override
  String get screensFileShareText => 'මෙම ගොනුව බලන්න!';

  @override
  String get screensFilesSelectTitle => 'කාලසටහන් ගොනු තෝරන්න';

  @override
  String screensFilesSupportedTypes(String types) {
    return 'සහාය දක්වන ගොනු වර්ග : $types';
  }

  @override
  String get screensFilesAdd => 'ගොනු එක් කරන්න';

  @override
  String screensFilesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ගොනු $countක් තෝරා ඇත',
      one: 'ගොනුවක් තෝරා ඇත',
    );
    return '$_temp0';
  }

  @override
  String get screensFilesDone => 'නිමයි';

  @override
  String get screensBackupDamaged => 'උපස්ථ ගොනුව හානි වී ඇත.';

  @override
  String get screensBackupNotBackup => 'මෙය To-Do උපස්ථ ගොනුවක් නොවේ.';

  @override
  String get screensBackupTooNew =>
      'මෙම උපස්ථය යෙදුමේ නවතම අනුවාදයකින් සාදා ඇත. පළමුව යෙදුම යාවත්කාලීන කරන්න.';

  @override
  String get screensCleanupNever => 'කිසිදා ඉවත් නොකරන්න';

  @override
  String screensCleanupKeepLatest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'නවතම කාර්යයන් $count තබා ගන්න',
      one: 'නවතම කාර්යය තබා ගන්න',
    );
    return '$_temp0';
  }

  @override
  String get screensNotifTaskReminder => 'කාර්ය සිහිකැඳවීම';

  @override
  String get screensNotifActionDone => 'නිමයි';

  @override
  String get screensNotifActionSnooze => 'මිනි. 10ක් කල් දමන්න';

  @override
  String get screensNotifRationale =>
      'ඔබට නියමිත වේලාවට මතක් කිරීමට, යෙදුමට දැනුම්දීම් යැවීමට අවසර අවශ්‍යයි.';

  @override
  String get screensNotifRationaleTask =>
      'මෙම කාර්යය ගැන නියමිත වේලාවට මතක් කිරීමට, යෙදුමට දැනුම්දීම් යැවීමට අවසර අවශ්‍යයි.';

  @override
  String get screensNotifDenied =>
      'දැනුම්දීම් අවසරය ප්‍රතික්ෂේප විය. සැකසුම් තුළ එය සක්‍රිය කරන්න.';

  @override
  String get screensNotifEnableTitle => 'දැනුම්දීම් සක්‍රිය කරන්නද?';

  @override
  String get screensNotifNotNow => 'දැන් නොවේ';

  @override
  String get screensNotifContinue => 'ඉදිරියට';

  @override
  String get screensNotifChannelHigh => 'ඉහළ ප්‍රමුඛතා කාර්ය දැනුම්දීම්';

  @override
  String get screensNotifChannelHighDesc =>
      'ඉහළ ප්‍රමුඛතා කාර්යයන් සඳහා දැනුම්දීම්';

  @override
  String get screensNotifChannelMedium => 'මධ්‍යම ප්‍රමුඛතා කාර්ය දැනුම්දීම්';

  @override
  String get screensNotifChannelMediumDesc =>
      'මධ්‍යම ප්‍රමුඛතා කාර්යයන් සඳහා දැනුම්දීම්';

  @override
  String get screensNotifChannelLow => 'අඩු ප්‍රමුඛතා කාර්ය දැනුම්දීම්';

  @override
  String get screensNotifChannelLowDesc =>
      'අඩු ප්‍රමුඛතා කාර්යයන් සඳහා දැනුම්දීම්';

  @override
  String get screensNotifChannelDefault => 'කාර්ය දැනුම්දීම්';

  @override
  String get screensNotifChannelDefaultDesc => 'කාර්යයන් සඳහා දැනුම්දීම්';

  @override
  String get screensNotifMorningTitle => 'සුභ උදෑසනක්!';

  @override
  String get screensNotifMorningBody =>
      'මෙන්න ඔබේ අද සැලැස්ම. ඔබේ කාර්යයන් බැලීමට තට්ටු කරන්න.';

  @override
  String get screensNotifEveningTitle => 'සන්ධ්‍යා සමාලෝචනය';

  @override
  String get screensNotifEveningBody =>
      'අද කොහොමද ගියේ? ඔබ සම්පූර්ණ කළ දේ බැලීමට තට්ටු කරන්න.';

  @override
  String get screensNotifOverviewTitle => 'දෛනික කාර්ය දළ විශ්ලේෂණය';

  @override
  String get screensNotifOverviewBody =>
      'මෙන්න ඔබේ අද කාර්යයන් පිළිබඳ දළ විශ්ලේෂණයක්.';

  @override
  String get settingsGuestUser => 'අමුත්තා';

  @override
  String get settingsGoogleAccount => 'Google ගිණුම';

  @override
  String get settingsLocalAccount => 'දේශීය ගිණුම';

  @override
  String get settingsBadgeSignedIn => 'පුරනය වී ඇත';

  @override
  String get settingsBadgeLocal => 'දේශීය';

  @override
  String get settingsManageAccount => 'ගිණුම කළමනාකරණය';

  @override
  String settingsVersionFooter(String version, String build) {
    return 'TaskFlow v$version · නිකුතුව $build';
  }

  @override
  String get settingsThemeLight => 'ආලෝක';

  @override
  String get settingsThemeDark => 'අඳුරු';

  @override
  String get settingsPastNever => 'කිසිදා නැත';

  @override
  String settingsPastLatest(int count) {
    return 'අලුත්ම $count';
  }

  @override
  String get settingsPastOptionNever => 'කිසිදා ඉවත් නොකරන්න';

  @override
  String settingsPastOptionKeep(int count) {
    return 'අලුත්ම කාර්යයන් $count තබා ගන්න';
  }

  @override
  String settingsBinKeptDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'මකා දැමූ කාර්යයන් දින $countක් තබා ගනී',
      one: 'මකා දැමූ කාර්යයන් දින 1ක් තබා ගනී',
    );
    return '$_temp0';
  }

  @override
  String get settingsAppLockNoScreenLock =>
      'මුලින්ම මෙම දුරකථනයේ තිර අගුලක් හෝ ඇඟිලි සලකුණක් සකසන්න.';

  @override
  String get settingsAppLockConfirmOn =>
      'යෙදුම් අගුල සක්‍රිය කිරීමට තහවුරු කරන්න';

  @override
  String get settingsAppLockConfirmOff =>
      'යෙදුම් අගුල අක්‍රිය කිරීමට තහවුරු කරන්න';

  @override
  String get settingsUnlockPrompt => 'ඔබේ කාර්යයන් අගුළු හරින්න';

  @override
  String get settingsLockedTitle => 'කාර්යයන් අගුළු දමා ඇත';

  @override
  String get settingsLockedBody =>
      'යෙදුම විවෘත කිරීමට ඔබේ ඇඟිලි සලකුණ, මුහුණ හෝ තිර අගුල භාවිත කරන්න.';

  @override
  String get settingsUnlock => 'අගුළු හරින්න';

  @override
  String get settingsExportCsvTitle => 'පැතුරුම්පත (CSV)';

  @override
  String get settingsExportCsvSub =>
      'සියලු කාර්යයන්, Excel හෝ Google Sheets සඳහා';

  @override
  String get settingsExportIcsTitle => 'දින දර්ශනය (ICS)';

  @override
  String get settingsExportIcsSub =>
      'දිනයක් ඇති කාර්යයන්, ඕනෑම දින දර්ශන යෙදුමක් සඳහා';

  @override
  String get settingsExportNoTasks => 'අපනයනය කිරීමට කාර්යයන් නැත.';

  @override
  String settingsExportSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'කාර්යයන් $countක් අපනයනය කළා. දිනයක් නැති $skippedක් ඇතුළත් කළේ නැත.',
      one: 'කාර්ය 1ක් අපනයනය කළා. දිනයක් නැති $skippedක් ඇතුළත් කළේ නැත.',
    );
    return '$_temp0';
  }

  @override
  String settingsExportFailed(String error) {
    return 'අපනයනය කළ නොහැකි විය: $error';
  }

  @override
  String settingsRemovePastTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'පැරණි කාර්යයන් $countක් ඉවත් කරන්නද?',
      one: 'පැරණි කාර්ය 1ක් ඉවත් කරන්නද?',
    );
    return '$_temp0';
  }

  @override
  String settingsRemovePastBody(int count, int keep) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'අලුත්ම පැරණි කාර්යයන් $keep පමණක් තබා ගනී. පැරණිතම $count දැන් මකා දමන අතර මෙය අහෝසි කළ නොහැක.',
      one:
          'අලුත්ම පැරණි කාර්යයන් $keep පමණක් තබා ගනී. පැරණිතම එක දැන් මකා දමන අතර මෙය අහෝසි කළ නොහැක.',
    );
    return '$_temp0';
  }

  @override
  String get settingsRemove => 'ඉවත් කරන්න';

  @override
  String settingsRemovedPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'පැරණි කාර්යයන් $countක් ඉවත් කළා',
      one: 'පැරණි කාර්ය 1ක් ඉවත් කළා',
    );
    return '$_temp0';
  }

  @override
  String get settingsSearch => 'සොයන්න';

  @override
  String get settingsNotifPermissionRationale =>
      'ඔබේ දෛනික සාරාංශ යැවීමට, යෙදුමට දැනුම්දීම් යැවීමට අවසර අවශ්‍යයි.';

  @override
  String get settingsNotificationsTitle => 'දැනුම්දීම්';

  @override
  String get settingsReminderDefaults => 'සිහිකැඳවීම් පෙරනිමි';

  @override
  String get settingsReminderDefaultTime => 'කාර්ය සිහිකැඳවීමේ පෙරනිමි කාලය';

  @override
  String get settingsReminderDefaultType => 'පෙරනිමි කාර්ය සිහිකැඳවීම් වර්ගය';

  @override
  String get settingsReminderType => 'සිහිකැඳවීම් වර්ගය';

  @override
  String get settingsReminderNone => 'සිහිකැඳවීමක් නැත';

  @override
  String get settingsReminderMinutes => 'මිනිත්තු';

  @override
  String get settingsReminderHours => 'පැය';

  @override
  String get settingsReminderDays => 'දින';

  @override
  String get settingsReminderWeeks => 'සති';

  @override
  String get settingsSounds => 'ශබ්ද';

  @override
  String get settingsNotifRingtone => 'පෙරනිමි දැනුම්දීම් නාදය';

  @override
  String get settingsAlarmRingtone => 'පෙරනිමි එලාම් නාදය';

  @override
  String get settingsDefaultNotificationTone => 'පෙරනිමි දැනුම්දීම';

  @override
  String get settingsDefaultAlarmTone => 'පෙරනිමි එලාම්';

  @override
  String get settingsBehavior => 'හැසිරීම';

  @override
  String get settingsLockScreenReminder => 'අගුළු තිරයේ කාර්ය සිහිකැඳවීම';

  @override
  String get settingsLockScreenReminderSub => 'අගුළු තිරයේ පෙන්වන්න';

  @override
  String get settingsQuickAddNotif => 'දැනුම්දීම් තීරුවෙන් කාර්යයන් එක් කරන්න';

  @override
  String get settingsQuickAddNotifSub => 'පහළට ඇදීමෙන් ඉක්මනින් එක් කරන්න';

  @override
  String get settingsTaskOverview => 'කාර්ය දළ විශ්ලේෂණය';

  @override
  String get settingsTaskOverviewSub => 'දෛනික සාරාංශ දැනුම්දීම';

  @override
  String get settingsMorningPlan => 'උදෑසන සැලැස්ම';

  @override
  String get settingsMorningPlanSub => 'දෛනික උදෑසන කෙටි සටහන';

  @override
  String get settingsEveningReview => 'සවස සමාලෝචනය';

  @override
  String get settingsEveningReviewSub => 'දවස අවසානයේ සාරාංශය';

  @override
  String get settingsAppearance => 'පෙනුම';

  @override
  String get settingsAccentColor => 'උච්චාරණ වර්ණය';

  @override
  String get settingsAccentColorHint =>
      'බොත්තම්, ඉස්මතු කිරීම්, ස්විච සහ ප්‍රස්ථාර සඳහා භාවිත වේ.';

  @override
  String get settingsDateTimePrefs => 'දිනය සහ වේලාව මනාප';

  @override
  String get settingsFirstDayOfWeek => 'සතියේ පළමු දිනය';

  @override
  String get settingsSystemDefault => 'පද්ධති පෙරනිමිය';

  @override
  String get settingsTimeFormat => 'වේලා ආකෘතිය';

  @override
  String get settingsTime12h => 'පැය 12';

  @override
  String get settingsTime24h => 'පැය 24';

  @override
  String get settingsDateFormat => 'දින ආකෘතිය';

  @override
  String get settingsDefaultDueDate => 'පෙරනිමි නියමිත දිනය';

  @override
  String get settingsNoDefault => 'පෙරනිමියක් නැත';

  @override
  String get settingsTimeZone => 'වේලා කලාපය';

  @override
  String get settingsAccountTitle => 'ගිණුම';

  @override
  String get settingsAccountSynced => 'ගිණුම සමමුහුර්ත කර ඇත';

  @override
  String get settingsChangePassword => 'මුරපදය වෙනස් කරන්න';

  @override
  String get settingsChangePasswordSoon => 'මුරපදය වෙනස් කිරීම ඉක්මනින් පැමිණේ';

  @override
  String get settingsManageDevices => 'උපාංග කළමනාකරණය';

  @override
  String get settingsManageDevicesSoon => 'උපාංග කළමනාකරණය ඉක්මනින් පැමිණේ';

  @override
  String get settingsSignOut => 'වරන්න';

  @override
  String get settingsResetAppData => 'යෙදුම් දත්ත යළි සකසන්න';

  @override
  String get settingsResetTitle => 'යෙදුම් දත්ත යළි සකසන්නද?';

  @override
  String get settingsResetBody =>
      'මෙය සියලු කාර්යයන් සහ දින දර්ශන දත්ත ස්ථිරවම මකා දමයි. මෙය අහෝසි කළ නොහැක.';

  @override
  String get settingsReset => 'යළි සකසන්න';

  @override
  String settingsAboutVersion(String version, String build) {
    return 'අනුවාදය $version (නිකුතුව $build)';
  }

  @override
  String get settingsFaq => 'නිති අසන පැන';

  @override
  String get settingsOpeningFaq => 'නිති අසන පැන විවෘත කරමින්…';

  @override
  String get settingsFeedback => 'ප්‍රතිපෝෂණ';

  @override
  String get settingsOpeningFeedback => 'ප්‍රතිපෝෂණ පෝරමය විවෘත කරමින්…';

  @override
  String get settingsShareApp => 'යෙදුම බෙදාගන්න';

  @override
  String get settingsShareLinkCopied => 'බෙදාගැනීමේ සබැඳිය පිටපත් කළා!';

  @override
  String get settingsFollowUs => 'අපව අනුගමනය කරන්න';

  @override
  String get settingsOpeningSocial => 'සමාජ මාධ්‍ය පිටුව විවෘත කරමින්…';

  @override
  String get settingsPrivacyPolicy => 'රහස්‍යතා ප්‍රතිපත්තිය';

  @override
  String get settingsOpeningPrivacy => 'රහස්‍යතා ප්‍රතිපත්තිය විවෘත කරමින්…';

  @override
  String get settingsMadeWith => 'TaskFlow කණ්ඩායම විසින් ♥ සමඟ සාදන ලදී';

  @override
  String get settingsCopyright => '© 2025 TaskFlow Inc. සියලු හිමිකම් ඇවිරිණි.';

  @override
  String get syncProviderGoogleCalendar => 'Google දින දර්ශනය';

  @override
  String get syncProviderOutlookCalendar => 'Outlook දින දර්ශනය';

  @override
  String get syncProviderGoogleDrive => 'Google Drive';

  @override
  String get syncProviderDeviceCalendar => 'උපාංග දින දර්ශනය';

  @override
  String get syncDeviceCalendarPermissionNeeded =>
      'උපාංග දින දර්ශනය භාවිතා කිරීමට දින දර්ශන අවසරය අවශ්‍යයි.';

  @override
  String get syncCalendarFallbackName => 'දින දර්ශනය';

  @override
  String syncCouldNotOpen(String name) {
    return '$name විවෘත කළ නොහැකි විය.';
  }

  @override
  String syncNoOtherCalendars(String name) {
    return '$name තුළ වෙනත් දින දර්ශන හමු නොවීය.';
  }

  @override
  String syncCouldNotReachRetryLater(String name) {
    return '$name වෙත සම්බන්ධ විය නොහැකි විය. ඊළඟ සමමුහුර්තයේදී නැවත උත්සාහ කෙරේ.';
  }

  @override
  String syncOneWayUpResult(String name, int created, int updated) {
    return '$name: $createdක් එක් කළා, $updatedක් යාවත්කාලීන කළා';
  }

  @override
  String syncOneWayDownResult(String name, int created, int updated) {
    return '$name: කාර්යයන් $createdක් එක් කළා, $updatedක් යාවත්කාලීන කළා';
  }

  @override
  String syncOneWayStopTitle(String name) {
    return '$name භාවිතය නවත්වන්නද?';
  }

  @override
  String get syncOneWayStopUpBody =>
      'කාර්යයන් තවදුරටත් මෙම දින දර්ශනයට පිටපත් නොකෙරේ. දැනටමත් එහි ඇති සිදුවීම් තබා ගැනේ.';

  @override
  String get syncOneWayStopDownBody =>
      'මෙම දින දර්ශනයේ සිදුවීම් තවදුරටත් යෙදුමට පිටපත් නොකෙරේ. දැනටමත් පිටපත් කළ කාර්යයන් තබා ගැනේ.';

  @override
  String get syncStop => 'නවත්වන්න';

  @override
  String get syncOneWayIntro =>
      'කාර්යයන් එක් දිශාවකට පමණක් පිටපත් කරන්න. මෙය දින දර්ශනය සමමුහුර්ත කිරීමෙන් වෙනම වන අතර TodApp දින දර්ශනය හැර ඔබේ ඕනෑම දින දර්ශනයක් සමඟ ක්‍රියා කරයි.';

  @override
  String get syncOneWayUpTitle => 'යෙදුම → දින දර්ශනය';

  @override
  String get syncOneWayDownTitle => 'දින දර්ශනය → යෙදුම';

  @override
  String get syncOneWayUpSubtitle =>
      'සෑම කාර්යයක්ම දින දර්ශනයට පිටපත් කෙරේ. දින දර්ශනයේ කරන වෙනස්කම් උඩින් ලියැවෙන අතර කිසිදා යෙදුමට නොපැමිණේ. එම දින දර්ශනයේ ඔබේම සිදුවීම් වෙනස් නොකෙරේ.';

  @override
  String get syncOneWayDownSubtitle =>
      'සෑම සිදුවීමක්ම කාර්යයක් බවට පත් වන අතර දින දර්ශනයේ කරන වෙනස්කම් එය යාවත්කාලීන කරයි. යෙදුම කිසිදා දින දර්ශනයට ලියන්නේ නැත. ඒවා දැනටමත් පෙන්වන එම සපයන්නාගේ වෙනත් දින දර්ශනවලට ඒවා පිටපත් නොකෙරේ.';

  @override
  String get syncAddCalendar => 'දින දර්ශනයක් එක් කරන්න';

  @override
  String get syncNoneYet => 'තවම කිසිවක් නැත';

  @override
  String get syncOneWayDownHint =>
      'ඔබ තෝරන දින දර්ශනයේ සිදුවීම් යෙදුමේ කාර්යයන් බවට පත් වේ.';

  @override
  String get syncOneWayUpHint =>
      'ඔබේ සියලු කාර්යයන් ඔබ තෝරන දින දර්ශනයට පිටපත් කෙරේ.';

  @override
  String get syncOneWayNowUp => 'දැන්: යෙදුම → දින දර්ශනය (ප්‍රතිස්ථාපනය වේ)';

  @override
  String get syncOneWayNowDown => 'දැන්: දින දර්ශනය → යෙදුම (ප්‍රතිස්ථාපනය වේ)';

  @override
  String get syncNoWritableCalendars => 'ඔබට ලිවිය හැකි දින දර්ශන නැත.';

  @override
  String get syncAdd => 'එක් කරන්න';

  @override
  String get syncPermissionGoogleCalendar =>
      'ඔබේ දින දර්ශන බැලීමට සහ ඒවායේ සිදුවීම් එක් කිරීමට හෝ වෙනස් කිරීමට';

  @override
  String get syncPermissionGoogleDrive =>
      'ඔබේ උපස්ථ ගොනුව සුරැකීමට සහ ප්‍රතිසාධනය කිරීමට';

  @override
  String get syncPermissionOutlookCalendar =>
      'ඔබේ දින දර්ශනය කියවීමට සහ වෙනස් කිරීමට';

  @override
  String syncProblemCancelled(String service) {
    return '$service පුරනය වීම අවලංගු කළා.';
  }

  @override
  String get syncProblemWhatToDo => 'කළ යුතු දේ';

  @override
  String syncProblemDetails(String detail) {
    return 'විස්තර: $detail';
  }

  @override
  String get syncClose => 'වසන්න';

  @override
  String get syncSignInAgain => 'නැවත පුරනය වන්න';

  @override
  String get syncTryAgain => 'නැවත උත්සාහ කරන්න';

  @override
  String syncSignedInAgain(String service) {
    return '$service වෙත නැවත පුරනය විය.';
  }

  @override
  String syncCouldNotSignIn(String service) {
    return '$service වෙත පුරනය විය නොහැකි විය. ඔබේ සම්බන්ධතාවය පරීක්ෂා කර නැවත උත්සාහ කරන්න.';
  }

  @override
  String get syncProblemAllowButton => 'Allow';

  @override
  String get syncProblemAcceptButton => 'Accept';

  @override
  String syncProblemPermissionTitle(String service) {
    return '$service සඳහා අවසරය අවශ්‍යයි';
  }

  @override
  String syncProblemPermissionBody(String account, String permission) {
    return 'ඔබ පුරනය වී ඇත, නමුත් $account මෙම යෙදුමට $permission අවසර දී නැත. අවසර තිරය මඟ හැරුණු විට, කොටුවක් සලකුණු නොකළ විට, හෝ යෙදුම දැන් අලුත් දෙයක් ඉල්ලන විට මෙය සිදු වේ.';
  }

  @override
  String get syncProblemStepSignInAgain =>
      '\"නැවත පුරනය වන්න\" තට්ටු කර ඔබේ ගිණුම තෝරන්න.';

  @override
  String syncProblemStepKeepPermissions(String account, String button) {
    return '$account තිරයේ සියලු අවසර සලකුණු කර තබා \"$button\" තට්ටු කරන්න.';
  }

  @override
  String get syncProblemStepTasksStay =>
      'ඔබ මෙය කරන අතරතුර ඔබේ කාර්යයන් මෙම උපාංගයේ රැඳේ.';

  @override
  String syncProblemExpiredTitle(String service) {
    return 'කරුණාකර $service වෙත නැවත පුරනය වන්න';
  }

  @override
  String syncProblemExpiredBody(String account) {
    return 'සුරකින ලද පුරනය තවදුරටත් පිළිගනු නොලැබේ. දිගු කාලයක් භාවිතා නොකළ විට, මුරපදය වෙනස් කළ විට, හෝ ඔබේ $account ගිණුමේ ප්‍රවේශය ඉවත් කළ විට මෙය සිදු වේ.';
  }

  @override
  String syncProblemStepApprove(String account) {
    return '$account තිරයේ අවසර අනුමත කරන්න.';
  }

  @override
  String get syncProblemStepTasksEventsStay =>
      'ඔබේ කාර්යයන් සහ සුරකින ලද සිදුවීම් මෙම උපාංගයේ රැඳේ.';

  @override
  String get syncProblemOfflineTitle => 'අන්තර්ජාල සම්බන්ධතාවයක් නැත';

  @override
  String syncProblemOfflineBody(String service) {
    return 'යෙදුමට $service වෙත සම්බන්ධ විය නොහැකි විය. කිසිවක් නැති වුණේ නැත; සුරකින ලද සිදුවීම් තවමත් පෙන්වයි.';
  }

  @override
  String get syncProblemStepCheckConnection =>
      'Wi-Fi හෝ ජංගම දත්ත සක්‍රිය දැයි පරීක්ෂා කරන්න.';

  @override
  String get syncProblemStepTryAgain => '\"නැවත උත්සාහ කරන්න\" තට්ටු කරන්න.';

  @override
  String syncProblemOtherTitle(String service) {
    return '$service අපේක්ෂිත පරිදි ප්‍රතිචාර දැක්වූයේ නැත';
  }

  @override
  String get syncProblemOtherBody =>
      'යෙදුමට හඳුනාගත නොහැකි දෝෂයක් සිදු විය. ඔබේ කාර්යයන් ආරක්ෂිතයි.';

  @override
  String syncProblemStepSignOutSupport(String account) {
    return 'මෙය දිගටම සිදු වුවහොත්, යෙදුමේ $account වෙතින් වරනය වී, නැවත පුරනය වී, පහත විස්තර සහාය කණ්ඩායමට යවන්න.';
  }

  @override
  String get syncStatusTwoWaySubtitle =>
      'ද්වි-දිශා සමමුහුර්තය · TodApp දින දර්ශනය';

  @override
  String syncStatusSyncedSummary(int app, int calendars) {
    return 'සමමුහුර්ත විය. යෙදුමේ වෙනස්කම් $appක්, දින දර්ශනවල $calendarsක්.';
  }

  @override
  String syncStatusSyncedWithProblems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ගැටලු $countක් සමඟ සමමුහුර්ත විය.',
      one: 'ගැටලු 1ක් සමඟ සමමුහුර්ත විය.',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusAllowCalendarAccess =>
      'Android සැකසීම් තුළ මෙම යෙදුමට දින දර්ශන ප්‍රවේශයට ඉඩ දෙන්න.';

  @override
  String get syncAgoNever => 'කිසිදා නැත';

  @override
  String get syncAgoJustNow => 'දැන්ම';

  @override
  String syncAgoMinutes(int count) {
    return 'මිනිත්තු $countකට පෙර';
  }

  @override
  String syncAgoHours(int count) {
    return 'පැය $countකට පෙර';
  }

  @override
  String syncAgoDays(int count) {
    return 'දින $countකට පෙර';
  }

  @override
  String get syncStatusErrorSignedOut => 'වරනය වී ඇත. නැවත පුරනය වන්න';

  @override
  String get syncStatusErrorPermission => 'අවසරය අවශ්‍යයි';

  @override
  String get syncStatusErrorCancelled => 'පුරනය වීම අවලංගු කළා';

  @override
  String get syncStatusErrorOther => 'යමක් වැරදුණා';

  @override
  String get syncStatusTitle => 'සමමුහුර්ත තත්ත්වය';

  @override
  String get syncSyncing => 'සමමුහුර්ත වෙමින්…';

  @override
  String get syncNow => 'දැන් සමමුහුර්ත කරන්න';

  @override
  String get syncStatusCalendars => 'දින දර්ශන';

  @override
  String get syncStatusNoCalendars =>
      'කිසිදු දින දර්ශනයක් සමමුහුර්ත නොවේ. සැකසීම් තුළ දින දර්ශනය සමමුහුර්ත කිරීම සක්‍රිය කරන්න හෝ ඒක-දිශා දින දර්ශනයක් එක් කරන්න.';

  @override
  String syncStatusLastOk(String when) {
    return 'අවසන් සාර්ථක සමමුහුර්තය: $when';
  }

  @override
  String get syncStatusBackgroundSync => 'පසුබිම් සමමුහුර්තය';

  @override
  String get syncStatusBackgroundTitle => 'යෙදුම වසා ඇති විට සමමුහුර්ත කරන්න';

  @override
  String get syncStatusBackgroundSubtitle =>
      'අන්තර්ජාලය ඇති විට පැයකට වරක් පමණ. යෙදුම විවෘතව තිබිය යුතු පුරනය වීම් ඔබ එය විවෘත කළ විට නැවත උත්සාහ කෙරේ.';

  @override
  String get syncStatusConflicts => 'ගැටුම්';

  @override
  String get syncClear => 'හිස් කරන්න';

  @override
  String get syncStatusConflictsHelp =>
      'කාර්යයක් යෙදුමේ සහ දින දර්ශනයක එකවර වෙනස් කළ විට, නවතම වෙනස තබා ගන්නා ලදී. යමක් වැරදි ලෙස පෙනේ නම් මේවා පරීක්ෂා කරන්න.';

  @override
  String get syncStatusNoConflicts => 'ගැටුම් නැත.';

  @override
  String get syncFix => 'නිවැරදි කරන්න';

  @override
  String get syncCalendarSyncTitle => 'දින දර්ශන සමමුහුර්තය';

  @override
  String get syncSelectMethod => 'සමමුහුර්ත ක්‍රමය තෝරන්න';

  @override
  String get syncCalendarSyncIntro =>
      'ඔබේ කාර්යයන් සිදුවීම් ලෙස පෙනෙන පරිදි දින දර්ශනයකට සම්බන්ධ කරන්න. ඔබට සපයන්නන් කිහිපයක් සක්‍රිය කළ හැක.';

  @override
  String get syncNotSyncedYet => 'තවම සමමුහුර්ත කර නැත';

  @override
  String syncLastSynced(String when) {
    return 'අවසන් සමමුහුර්තය: $when';
  }

  @override
  String get syncNoCalendarsSelected => 'කිසිදු දින දර්ශනයක් තෝරා නැත';

  @override
  String syncCalendarsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'සමමුහුර්තය සඳහා දින දර්ශන $countක් තෝරා ඇත',
      one: 'සමමුහුර්තය සඳහා දින දර්ශන 1ක් තෝරා ඇත',
    );
    return '$_temp0';
  }

  @override
  String get syncImportEventsTitle => 'සිදුවීම් ආයාත කරන්න';

  @override
  String get syncImportEventsDescription =>
      'මෙම දින දර්ශනවල සිදුවීම් සංස්කරණය කළ හැකි කාර්යයන් ලෙස ඔබේ කාර්ය ලැයිස්තුවට පිටපත් කරන්න.';

  @override
  String get syncImportAction => 'ආයාත කරන්න';

  @override
  String get syncViewOnlyTitle => 'බැලීමට පමණක් සිදුවීම්';

  @override
  String get syncViewOnlyDescription =>
      'මෙම දින දර්ශනවල සිදුවීම් ආයාත නොකර ඔබේ කාර්ය ලැයිස්තුවේ පෙන්වන්න.';

  @override
  String get syncShowEventsAction => 'සිදුවීම් පෙන්වන්න';

  @override
  String get syncGooglePageTitle => 'Google දින දර්ශන සමමුහුර්ත කරන්න';

  @override
  String get syncOutlookPageTitle => 'Outlook දින දර්ශන සමමුහුර්ත කරන්න';

  @override
  String get syncDevicePageTitle => 'උපාංග දින දර්ශන සමමුහුර්ත කරන්න';

  @override
  String syncConnectedAs(String account) {
    return '$account ලෙස සම්බන්ධ විය';
  }

  @override
  String get syncUnnamedCalendar => 'නම් නොකළ දින දර්ශනය';

  @override
  String get syncUnknownAccount => 'නොදන්නා ගිණුම';

  @override
  String get syncOnThisDevice => 'මෙම උපාංගයේ';

  @override
  String get syncDeviceCalendarInSentence => 'උපාංග දින දර්ශනය';

  @override
  String get syncNoCalendarsFound => 'දින දර්ශන හමු නොවීය';

  @override
  String get syncTasksTitle => 'කාර්යයන් සමමුහුර්ත කරන්න';

  @override
  String syncTasksDescription(String calendar) {
    return 'ඔබේ කාර්ය ලැයිස්තුව සහ $calendar එකට යාවත්කාලීනව තබා ගන්න.';
  }

  @override
  String get syncTasksToCalendar => 'කාර්යයන් දින දර්ශනයට සමමුහුර්ත කරන්න';

  @override
  String get syncTasksToCalendarHelp =>
      'සමමුහුර්තය සඳහා \"TodApp\" නම් නව දින දර්ශනයක් භාවිතා වේ. ඉදිරි කාර්යයන් පමණක් සමමුහුර්ත වේ; පසුගිය කාර්යයන් නොවේ.';

  @override
  String get syncCalendarAccessBlockedTitle => 'දින දර්ශන ප්‍රවේශය අවහිර කර ඇත';

  @override
  String get syncCalendarAccessBlockedBody =>
      'දින දර්ශන ප්‍රවේශය ප්‍රතික්ෂේප විය. ඔබේ කාර්යයන් සමමුහුර්ත කිරීමට කරුණාකර එය සැකසීම් තුළ සක්‍රිය කරන්න.';

  @override
  String get syncNotNow => 'දැන් නොවේ';

  @override
  String get syncOpenSettings => 'සැකසීම් විවෘත කරන්න';

  @override
  String get syncCalendarAccessRequiredTitle => 'දින දර්ශන ප්‍රවේශය අවශ්‍යයි';

  @override
  String get syncCalendarAccessRequiredBody =>
      'ඔබේ කාර්යයන් උපාංග දින දර්ශනය සමඟ සමමුහුර්ත කිරීමට, යෙදුමට දින දර්ශන ප්‍රවේශය අවශ්‍යයි.';

  @override
  String get syncGrantAccess => 'ප්‍රවේශය දෙන්න';

  @override
  String get syncNoCalendarsOnDevice => 'මෙම උපාංගයේ දින දර්ශන හමු නොවීය.';

  @override
  String get syncDeviceCalendarAccessFailed =>
      'උපාංග දින දර්ශනයට ප්‍රවේශ විය නොහැකි විය. කරුණාකර නැවත උත්සාහ කරන්න.';

  @override
  String get syncProviderDeviceCalendarTitle => 'උපාංග දින දර්ශනය';

  @override
  String get syncConnected => 'සම්බන්ධයි';

  @override
  String get syncNotConnected => 'සම්බන්ධ නැත';

  @override
  String get syncDeviceCardDescription =>
      'ඔබේ උපාංගයේ ඇතුළත් දින දර්ශන යෙදුම සමඟ කාර්යයන් සමමුහුර්ත කරන්න.';

  @override
  String get syncNoGoogleCalendars => 'මෙම ගිණුමේ Google දින දර්ශන හමු නොවීය.';

  @override
  String get syncGoogleCardDescription =>
      'කාර්යයන් සිදුවීම් ලෙස Google දින දර්ශනයට යවන්න. වෙනස්කම් ස්වයංක්‍රීයව සමමුහුර්ත වේ.';

  @override
  String get syncOutlookAccount => 'Outlook ගිණුම';

  @override
  String get syncNoOutlookCalendars =>
      'මෙම ගිණුමේ Outlook දින දර්ශන හමු නොවීය.';

  @override
  String get syncOutlookCardDescription =>
      'ඔබේ Microsoft Outlook දින දර්ශනය සමඟ කාර්යයන් සමමුහුර්ත කරන්න.';

  @override
  String get syncEnableSync => 'සමමුහුර්තය සක්‍රිය කරන්න';

  @override
  String get syncManage => 'කළමනාකරණය';

  @override
  String get syncUntitledEvent => 'මාතෘකාවක් නැති සිදුවීම';

  @override
  String get syncBackupNever => 'කිසිදා නැත';

  @override
  String get syncBackupFinished => 'උපස්ථය අවසන්.';

  @override
  String get syncNoBackupFound =>
      'මෙම ගිණුම සඳහා Google Drive හි උපස්ථයක් හමු නොවීය.';

  @override
  String get syncRestoreTitle => 'උපස්ථය ප්‍රතිසාධනය කරන්නද?';

  @override
  String syncRestoreBody(int backupCount, int currentCount, int days) {
    return 'උපස්ථයේ කාර්යයන් $backupCountක් ඇත. එය මෙම දුරකථනයේ ඇති කාර්යයන් $currentCount ප්‍රතිස්ථාපනය කරයි. උපස්ථයෙන් පසු එක් කළ කාර්යයන් ඔබේ සමමුහුර්ත දින දර්ශනවලින්ද ඉවත් කෙරේ; ඒවා දින $daysක් මෑතදී මකා දැමූ තුළ රැඳේ.';
  }

  @override
  String syncRestoreBodyDated(
    String date,
    int backupCount,
    int currentCount,
    int days,
  ) {
    return '$date උපස්ථයේ කාර්යයන් $backupCountක් ඇත. එය මෙම දුරකථනයේ ඇති කාර්යයන් $currentCount ප්‍රතිස්ථාපනය කරයි. උපස්ථයෙන් පසු එක් කළ කාර්යයන් ඔබේ සමමුහුර්ත දින දර්ශනවලින්ද ඉවත් කෙරේ; ඒවා දින $daysක් මෑතදී මකා දැමූ තුළ රැඳේ.';
  }

  @override
  String get syncRestore => 'ප්‍රතිසාධනය කරන්න';

  @override
  String syncRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'කාර්යයන් $countක් ප්‍රතිසාධනය කළා.',
      one: 'කාර්යය 1ක් ප්‍රතිසාධනය කළා.',
    );
    return '$_temp0';
  }

  @override
  String syncRestoreFailed(String error) {
    return 'උපස්ථය ප්‍රතිසාධනය කළ නොහැකි විය: $error';
  }

  @override
  String get syncWhichBackup => 'කුමන උපස්ථයද?';

  @override
  String get syncLatestBackup => 'නවතම උපස්ථය';

  @override
  String syncBackupTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'කාර්යයන් $count',
      one: 'කාර්යය 1',
    );
    return '$_temp0';
  }

  @override
  String get syncDailyCopy => 'දෛනික පිටපත';

  @override
  String get syncSignOut => 'වරනය වන්න';

  @override
  String get syncSignInWithGoogle => 'Google සමඟ පුරනය වන්න';

  @override
  String get syncNotSignedIn => 'පුරනය වී නැත!';

  @override
  String get syncBackup => 'උපස්ථය';

  @override
  String get syncAutoBackupTitle => 'Google Drive සමඟ ස්වයංක්‍රීය උපස්ථය';

  @override
  String syncAutoBackupSubtitle(int days) {
    return 'යෙදුම වසා ඇති විටදී පවා දිනකට වරක් ඔබේ කාර්යයන් Google Drive වෙත උපස්ථ කරයි. අවසන් දින $days තබා ගැනේ.';
  }

  @override
  String get syncLastBackup => 'අවසන් උපස්ථය';

  @override
  String get taskEditCreateTaskButton => 'කාර්යය සාදන්න';

  @override
  String get taskEditApply => 'යොදන්න';

  @override
  String get taskEditTitleNew => 'නව කාර්යයක් සාදන්න';

  @override
  String get taskEditTitleEdit => 'කාර්යය සංස්කරණය';

  @override
  String get taskEditFromTemplate => 'සැකිල්ලකින්';

  @override
  String get taskEditNameLabel => 'කාර්යයේ නම හෝ AI සඳහා විස්තරය';

  @override
  String get taskEditNameHint => 'කළ යුත්තේ කුමක්ද?';

  @override
  String get taskEditNoteLabel => 'කාර්ය සටහන';

  @override
  String get taskEditNoteHint => 'විස්තර එක් කරන්න (විකල්ප)';

  @override
  String get taskEditSubtasks => 'උප කාර්ය';

  @override
  String get taskEditAddSubtask => 'උප කාර්යයක් එක් කරන්න';

  @override
  String get taskEditAddSubtaskTitle => 'උප කාර්යයක් එක් කරන්න';

  @override
  String get taskEditEditSubtask => 'උප කාර්යය සංස්කරණය';

  @override
  String get taskEditSubtaskName => 'උප කාර්යයේ නම';

  @override
  String get taskEditSelectDueDate => 'නියමිත දිනය තෝරන්න';

  @override
  String get taskEditSelectDueTime => 'නියමිත වේලාව තෝරන්න';

  @override
  String taskEditDueDateValue(String date) {
    return 'නියමිත දිනය: $date';
  }

  @override
  String taskEditDueTimeValue(String time) {
    return 'නියමිත වේලාව: $time';
  }

  @override
  String get taskEditAdd => 'එක් කරන්න';

  @override
  String get taskEditDueDate => 'නියමිත දිනය';

  @override
  String get taskEditCalendarMonth => 'මාසය';

  @override
  String get taskEditCalendarTwoWeeks => 'සති 2';

  @override
  String get taskEditCalendarWeek => 'සතිය';

  @override
  String get taskEditSetTime => 'වේලාව සකසන්න';

  @override
  String get taskEditStarTask => 'මෙම කාර්යයට තරුවක් දෙන්න';

  @override
  String get taskEditRemindBefore => 'කලින් මතක් කරන්න';

  @override
  String get taskEditRepeat => 'පුනරාවර්තනය';

  @override
  String get taskEditPriority => 'ප්‍රමුඛතාව';

  @override
  String get taskEditCategory => 'ප්‍රවර්ගය';

  @override
  String get taskEditCategoryNone => 'කිසිවක් නැත';

  @override
  String get taskEditCategoryWork => 'වැඩ';

  @override
  String get taskEditCategoryPersonal => 'පුද්ගලික';

  @override
  String get taskEditCategoryStudy => 'අධ්‍යයනය';

  @override
  String get taskEditCategoryOthers => 'වෙනත්';

  @override
  String get taskEditReminderMinutes => 'මිනිත්තු';

  @override
  String get taskEditReminderHours => 'පැය';

  @override
  String get taskEditReminderDays => 'දින';

  @override
  String get taskEditReminderWeeks => 'සති';

  @override
  String get taskEditReminderNone => 'නැත';

  @override
  String get taskEditRepeatNone => 'නැත';

  @override
  String get taskEditRepeatDaily => 'දිනපතා';

  @override
  String get taskEditRepeatWeekly => 'සතිපතා';

  @override
  String get taskEditRepeatMonthly => 'මාසිකව';

  @override
  String get taskEditRepeatYearly => 'වාර්ෂිකව';

  @override
  String get taskEditRepeatCustom => 'අභිරුචි…';

  @override
  String get taskEditRuleDaily => 'දිනපතා';

  @override
  String taskEditRuleEveryNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'දින $countකට වරක්',
      one: 'සෑම දිනකම',
    );
    return '$_temp0';
  }

  @override
  String get taskEditRuleEveryWeekday => 'සෑම සතියේ දිනකම';

  @override
  String taskEditRuleWeeklyOn(String days) {
    return 'සතිපතා $days';
  }

  @override
  String taskEditRuleEveryNWeeksOn(int count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'සති $countකට වරක් $days',
      one: 'සතිපතා $days',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleMonthlyOnNth(String ordinal, String weekday) {
    return 'මාසිකව $ordinal $weekday';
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
      other: 'මාස $countකට වරක් $ordinal $weekday',
      one: 'මාසිකව $ordinal $weekday',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleMonthlyOnDay(int day) {
    return 'මාසිකව $day වන දින';
  }

  @override
  String taskEditRuleEveryNMonthsOnDay(int count, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'මාස $countකට වරක් $day වන දින',
      one: 'මාසිකව $day වන දින',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleYearlyOn(String date) {
    return 'වාර්ෂිකව $date';
  }

  @override
  String taskEditRuleEveryNYearsOn(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'අවුරුදු $countකට වරක් $date',
      one: 'වාර්ෂිකව $date',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleTimes(int count, String rule) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$rule, වාර $count',
      one: '$rule, එක් වරක්',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleUntil(String rule, String date) {
    return '$rule, $date දක්වා';
  }

  @override
  String get taskEditOrdinal1 => '1 වන';

  @override
  String get taskEditOrdinal2 => '2 වන';

  @override
  String get taskEditOrdinal3 => '3 වන';

  @override
  String get taskEditOrdinal4 => '4 වන';

  @override
  String get taskEditOrdinalLast => 'අවසාන';

  @override
  String get taskEditCustomRepeat => 'අභිරුචි පුනරාවර්තනය';

  @override
  String taskEditEveryNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'සති $countකට වරක්',
      one: 'සෑම සතියකම',
    );
    return '$_temp0';
  }

  @override
  String taskEditEveryNMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'මාස $countකට වරක්',
      one: 'සෑම මාසයකම',
    );
    return '$_temp0';
  }

  @override
  String taskEditEveryNYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'අවුරුදු $countකට වරක්',
      one: 'සෑම වසරකම',
    );
    return '$_temp0';
  }

  @override
  String get taskEditFewer => 'අඩු කරන්න';

  @override
  String get taskEditMore => 'වැඩි කරන්න';

  @override
  String taskEditOnDay(int day) {
    return '$day වන දින';
  }

  @override
  String taskEditOnNthWeekday(String ordinal, String weekday) {
    return '$ordinal $weekday';
  }

  @override
  String get taskEditEnds => 'අවසන් වන්නේ';

  @override
  String get taskEditNever => 'කිසි විටෙක නැත';

  @override
  String get taskEditOnADate => 'දිනයකදී';

  @override
  String taskEditOnDate(String date) {
    return '$date දින';
  }

  @override
  String taskEditAfterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'වාර $countකට පසු',
      one: 'එක් වරකට පසු',
    );
    return '$_temp0';
  }

  @override
  String taskEditNextDates(String dates) {
    return 'ඊළඟ: $dates';
  }

  @override
  String get taskEditDone => 'හරි';

  @override
  String get taskEditAiNotSetUp => 'මෙම සංස්කරණයේ AI තවම සකසා නැත.';

  @override
  String get taskEditAiTurnedOff =>
      'AI දැනට අක්‍රියයි. පසුව නැවත උත්සාහ කරන්න.';

  @override
  String get taskEditAiSuggestionsFailed =>
      'යෝජනා ලබා ගත නොහැකි විය. ඔබගේ සම්බන්ධතාව පරීක්ෂා කරන්න.';

  @override
  String get taskEditTryAgain => 'නැවත උත්සාහ කරන්න';

  @override
  String get taskEditThinkingOfSteps => 'පියවර සිතමින්…';

  @override
  String get taskEditNoNewSteps => 'නව පියවර කිසිවක් යෝජනා නොවීය.';

  @override
  String taskEditStepsSuggestedFor(String name) {
    return '“$name” සඳහා යෝජිතයි. ඔබට අවශ්‍ය නැති ඒවායේ සලකුණ ඉවත් කරන්න.';
  }

  @override
  String taskEditAddSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'පියවර $countක් එක් කරන්න',
      one: 'පියවර 1ක් එක් කරන්න',
    );
    return '$_temp0';
  }

  @override
  String taskEditStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'පියවර $count',
      one: 'පියවර 1',
    );
    return '$_temp0';
  }

  @override
  String get taskEditCreateFromTemplate => 'සැකිල්ලකින් සාදන්න';

  @override
  String get taskEditNoTemplates =>
      'තවම සැකිලි නැත. කාර්යයක් දිගු වේලාවක් ඔබා “සැකිල්ලක් ලෙස සුරකින්න” තෝරන්න.';

  @override
  String get taskEditDeleteTemplate => 'සැකිල්ල මකන්න';

  @override
  String get taskEditDeleteRepeatingTask => 'පුනරාවර්තන කාර්යය මකන්න';

  @override
  String get taskEditEditRepeatingTask => 'පුනරාවර්තන කාර්යය සංස්කරණය';

  @override
  String taskEditRepeatingTaskTitle(String action) {
    return 'පුනරාවර්තන කාර්යය: $action';
  }

  @override
  String get taskEditThisOccurrence => 'මෙම අවස්ථාව පමණක්';

  @override
  String get taskEditThisAndFollowing => 'මෙය සහ ඉදිරි ඒවා';

  @override
  String get taskEditAllOccurrences => 'සියලු අවස්ථා';

  @override
  String get taskEditDelete => 'මකන්න';

  @override
  String get taskEditNewCategoryName => 'නව ප්‍රවර්ගයේ නම';

  @override
  String get taskEditAddCategory => 'ප්‍රවර්ගයක් එක් කරන්න';

  @override
  String get taskEditHideCategory => 'ප්‍රවර්ගය සඟවන්න';

  @override
  String get taskEditUnhideCategory => 'ප්‍රවර්ගය පෙන්වන්න';

  @override
  String get taskEditEditCategory => 'ප්‍රවර්ගය සංස්කරණය';

  @override
  String get taskEditCategoryName => 'ප්‍රවර්ගයේ නම';

  @override
  String get taskEditUnhide => 'පෙන්වන්න';

  @override
  String get taskEditClose => 'වසන්න';

  @override
  String taskEditFileBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'බයිට $count',
      one: 'බයිට 1',
    );
    return '$_temp0';
  }

  @override
  String taskEditPlanOnToday(String name) {
    return '\"$name\" අදට යෙදුවා';
  }

  @override
  String taskEditPlanMovedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'කාර්ය $countක් අදට ගෙන ගියා',
      one: 'කාර්ය 1ක් අදට ගෙන ගියා',
    );
    return '$_temp0';
  }

  @override
  String taskEditPlanMovedTo(String name, String date) {
    return '\"$name\" $date වෙත ගෙන ගියා';
  }

  @override
  String get taskEditPlanNoDate => 'දිනයක් නැත';

  @override
  String get taskEditGoodMorning => 'සුබ උදෑසනක්';

  @override
  String get taskEditGoodAfternoon => 'සුබ දහවලක්';

  @override
  String get taskEditGoodEvening => 'සුබ සන්ධ්‍යාවක්';

  @override
  String get taskEditPlanSuggested => 'යෝජිත';

  @override
  String get taskEditPlanSuggestedHint =>
      'ළඟදීම එන හෝ දිනයක් නැති ඒවා. එකක් අදට ගන්නද?';

  @override
  String get taskListUpcoming => 'ඉදිරියට';

  @override
  String get taskListMissed => 'මඟ හැරුණු';

  @override
  String get taskListPast => 'අතීත';

  @override
  String get taskListNoDate => 'දිනයක් නැත';

  @override
  String taskListTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'කාර්යයන් $count',
      one: 'කාර්යය 1',
    );
    return '$_temp0';
  }

  @override
  String get taskListEmpty => 'මෙහි කාර්යයන් නැත';

  @override
  String get taskListEmptyHint => 'එකක් එක් කිරීමට + තට්ටු කරන්න';

  @override
  String get taskListNoCompletedTasks => 'සම්පූර්ණ කළ කාර්යයන් නැත';

  @override
  String taskListMoveToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countක් අදට ගෙන යන්න',
      one: 'අදට ගෙන යන්න',
    );
    return '$_temp0';
  }

  @override
  String taskListMovedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'කාර්යයන් $countක් අදට ගෙන ගියා',
      one: 'කාර්යය 1ක් අදට ගෙන ගියා',
    );
    return '$_temp0';
  }

  @override
  String get taskListHideCompleted => 'සම්පූර්ණ කළ ඒවා සඟවන්න';

  @override
  String get taskListShowCompleted => 'සම්පූර්ණ කළ ඒවා පෙන්වන්න';

  @override
  String get taskListUrgentBanner =>
      'හදිසි කාර්යයන්ට අවධානය අවශ්‍යයි — බැලීමට තට්ටු කරන්න';

  @override
  String taskListSyncing(String percent) {
    return 'සමමුහුර්ත කරමින් $percent%';
  }

  @override
  String taskListTemplateSaved(String name) {
    return '“$name” සැකිල්ල සුරැකුණා. එය භාවිතා කිරීමට + දිගු ඔබන්න.';
  }

  @override
  String taskListStepsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'පියවර $countක් එක් කළා',
      one: 'පියවර 1ක් එක් කළා',
    );
    return '$_temp0';
  }

  @override
  String get taskListNoCalendarEventsToday => 'අද දින දර්ශන සිදුවීම් නැත';

  @override
  String get taskListPendingPriorityTasks => 'ඉතිරි ප්‍රමුඛතා කාර්යයන්';

  @override
  String get taskListHighPriority => 'ඉහළ ප්‍රමුඛතාව';

  @override
  String get taskListMediumPriority => 'මධ්‍යම ප්‍රමුඛතාව';

  @override
  String taskListDue(String date) {
    return 'නියමිත දිනය: $date';
  }

  @override
  String get taskListSyncOffline =>
      'ඔබ නොබැඳි ය. සුරැකි දින දර්ශන සිදුවීම් පෙන්වයි.';

  @override
  String get taskListFix => 'නිවැරදි කරන්න';

  @override
  String get taskListRetry => 'නැවත උත්සාහ කරන්න';

  @override
  String taskListSyncNeedsPermission(String service) {
    return '$service සඳහා අවසරය අවශ්‍යයි. අවසර දීමට “නිවැරදි කරන්න” තට්ටු කරන්න.';
  }

  @override
  String taskListSyncSignInExpired(String service) {
    return '$service පිවිසුම කල් ඉකුත් විය. නැවත පිවිසීමට “නිවැරදි කරන්න” තට්ටු කරන්න.';
  }

  @override
  String taskListSyncFailed(String service) {
    return '$service සමමුහුර්ත කළ නොහැකි විය. විස්තර සඳහා “නිවැරදි කරන්න” තට්ටු කරන්න.';
  }

  @override
  String get taskListTemplateKeeps =>
      'සැකිල්ල නම, සටහන, ප්‍රවර්ගය, ප්‍රමුඛතාව, සිහිකැඳවීම සහ පුනරාවර්තනය රඳවා ගනී.';

  @override
  String taskListTemplateKeepsSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'සැකිල්ල නම, සටහන, පියවර $count, ප්‍රවර්ගය, ප්‍රමුඛතාව, සිහිකැඳවීම සහ පුනරාවර්තනය රඳවා ගනී.',
      one:
          'සැකිල්ල නම, සටහන, පියවර 1, ප්‍රවර්ගය, ප්‍රමුඛතාව, සිහිකැඳවීම සහ පුනරාවර්තනය රඳවා ගනී.',
    );
    return '$_temp0';
  }

  @override
  String get taskListYesterday => 'ඊයේ';

  @override
  String taskListStarred(String name) {
    return '$name තරු ලකුණු කළා';
  }

  @override
  String taskListUnstarred(String name) {
    return '$name හි තරු ලකුණ ඉවත් කළා';
  }

  @override
  String taskListNext(String day) {
    return 'ඊළඟ: $day';
  }

  @override
  String taskListMissedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countක් මඟ හැරුණා',
      one: '1ක් මඟ හැරුණා',
    );
    return '$_temp0';
  }

  @override
  String taskListStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'අඛණ්ඩව $count',
    );
    return '$_temp0';
  }

  @override
  String get taskListSortAToZ => 'A සිට Z';

  @override
  String get taskListSortZToA => 'Z සිට A';

  @override
  String get taskListSortCreatedAsc => 'සෑදූ දිනය ↑';

  @override
  String get taskListSortCreatedDesc => 'සෑදූ දිනය ↓';

  @override
  String get taskListSortDueAsc => 'නියමිත දිනය ↑';

  @override
  String get taskListSortDueDesc => 'නියමිත දිනය ↓';

  @override
  String get taskListSortStarredFirst => 'තරු ලකුණු කළ ඒවා පළමුව';

  @override
  String get taskListSortNonStarredFirst => 'තරු ලකුණු නොකළ ඒවා පළමුව';

  @override
  String get taskListSortManual => 'අතින්';

  @override
  String get taskListGroupDefault => 'පෙරනිමි';

  @override
  String get taskListGroupByDay => 'දිනය අනුව';

  @override
  String get taskListGroupByMonth => 'මාසය අනුව';

  @override
  String get taskListGroupByYear => 'වර්ෂය අනුව';

  @override
  String get taskListCompleted => 'සම්පූර්ණයි';

  @override
  String get taskListPending => 'ඉතිරි';

  @override
  String get taskListFilterDate => 'දිනය:';

  @override
  String get taskListFilterSelectedDates => 'තෝරාගත් දින';

  @override
  String get taskListFilterBefore => 'පෙර';

  @override
  String get taskListFilterAfter => 'පසු';

  @override
  String get taskListFilterSelectDates => 'දින තෝරන්න:';

  @override
  String get taskListFilterFeatures => 'ලක්ෂණ:';

  @override
  String get taskListFilterApply => 'යොදන්න';

  @override
  String taskListFilterBeforeDate(String date) {
    return '$date ට පෙර';
  }

  @override
  String taskListFilterAfterDate(String date) {
    return '$date න් පසු';
  }

  @override
  String get taskListFilteredTasks => 'පෙරූ කාර්යයන්';

  @override
  String get taskListNoFiltersApplied => 'පෙරහන් යොදා නැත';

  @override
  String get taskListNoTasksFound => 'කාර්යයන් හමු නොවීය';

  @override
  String get taskListTryAdjustingFilters => 'පෙරහන් වෙනස් කර බලන්න';

  @override
  String get taskListCalendarEvents => 'දින දර්ශන සිදුවීම්';

  @override
  String taskListCalendarEventsCount(int count) {
    return 'දින දර්ශන සිදුවීම් ($count)';
  }

  @override
  String get taskListSearchHint => 'සොයන්න...';

  @override
  String get aiButtonGenerated => 'කාර්යයන් සාර්ථකව සාදන ලදී';

  @override
  String get aiButtonNetworkError =>
      'යමක් වැරදුණා. ඔබගේ ජාල සම්බන්ධතාව පරීක්ෂා කරන්න.';

  @override
  String get settingsTimeZoneAutomatic => 'ස්වයංක්‍රීය (දුරකථනයේ වේලා කලාපය)';

  @override
  String settingsTimeZoneAutoBadge(String zone) {
    return 'ස්වයං · $zone';
  }

  @override
  String settingsTimeZoneChanged(String zone) {
    return 'වේලාවන් දැන් $zone හි පෙන්වයි. මතක් කිරීම් ඊට ගැළපෙන සේ වෙනස් කළා.';
  }

  @override
  String get aiAppCheckFailed =>
      'AI හට මෙම යෙදුම තහවුරු කළ නොහැකි විය. Firebase App Check හි මෙම උපාංගය ලියාපදිංචි කරන්න, නැතහොත් AI Logic සඳහා App Check බලාත්මක කිරීම අක්‍රිය කරන්න.';

  @override
  String get aiQuotaReached =>
      'AI භාවිත සීමාවට ළඟා වී ඇත. පසුව නැවත උත්සාහ කරන්න.';

  @override
  String get aiBusy => 'AI දැන් කාර්යබහුලයි. මිනිත්තුවකින් නැවත උත්සාහ කරන්න.';

  @override
  String aiAddDoneQuota(String name) {
    return '“$name” AI නොමැතිව එක් කළා (AI භාවිත සීමාවට ළඟා විය)';
  }

  @override
  String aiAddDoneBusy(String name) {
    return '“$name” AI නොමැතිව එක් කළා (AI කාර්යබහුල විය)';
  }

  @override
  String get aiTimedOut =>
      'AI පිළිතුරු දීමට වැඩි කාලයක් ගනී. නැවත උත්සාහ කරන්න.';

  @override
  String get aiAddInBackground => 'AI සමඟ එක් කරමින්… දැනුම්දීමක් ලැබෙනු ඇත.';

  @override
  String get notifChannelMessages => 'යෙදුම් පණිවිඩ';

  @override
  String get notifChannelMessagesDesc =>
      'පසුබිමේ කළ වැඩවල ප්‍රතිඵල, AI එක් කිරීම වැනි';
}
