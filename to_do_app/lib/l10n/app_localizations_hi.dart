// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'टू-डू';

  @override
  String get addTask => 'कार्य जोड़ें';

  @override
  String get newTask => 'नया कार्य';

  @override
  String get today => 'आज';

  @override
  String get todaysPlan => 'आज की योजना';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get recentlyDeleted => 'हाल ही में हटाए गए';

  @override
  String get importIcs => 'इम्पोर्ट करें (.ics)';

  @override
  String get rateApp => 'ऐप को रेटिंग दें';

  @override
  String get shareApp => 'दोस्तों के साथ शेयर करें';

  @override
  String get contactSupport => 'सहायता टीम से संपर्क करें';

  @override
  String get signIn => 'साइन इन करें';

  @override
  String get tapToSignIn => 'साइन इन करने के लिए टैप करें';

  @override
  String get navCalendar => 'कैलेंडर';

  @override
  String get navTasks => 'कार्य';

  @override
  String get navStatistics => 'आँकड़े';

  @override
  String get viewOptions => 'देखने के विकल्प';

  @override
  String get taskDeleted => 'कार्य हटाया गया';

  @override
  String get undo => 'पहले जैसा करें';

  @override
  String taskMarkedDone(String name) {
    return '\"$name\" पूरा किया गया';
  }

  @override
  String get hide => 'छिपाएँ';

  @override
  String get noTasks => 'कोई कार्य नहीं';

  @override
  String get newTaskFromTemplate => 'टेम्पलेट से नया कार्य';

  @override
  String addedFromTemplate(String name) {
    return 'टेम्पलेट से \"$name\" जोड़ा गया';
  }

  @override
  String get calendarSynced => 'कैलेंडर सिंक हो गया';

  @override
  String get saveAsTemplate => 'टेम्पलेट के रूप में सेव करें';

  @override
  String get templateName => 'टेम्पलेट का नाम';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get save => 'सेव करें';

  @override
  String moveTask(String name) {
    return '\"$name\" को ले जाएँ';
  }

  @override
  String get pickDate => 'तारीख चुनें…';

  @override
  String get nothingPlanned => 'कुछ भी तय नहीं है। अपने दिन का आनंद लें!';

  @override
  String get allToToday => 'सभी को आज पर';

  @override
  String get doToday => 'आज करें';

  @override
  String get move => 'ले जाएँ';

  @override
  String get sortBy => 'क्रम';

  @override
  String get groupBy => 'समूह';

  @override
  String get filterTasks => 'कार्य फ़िल्टर करें';

  @override
  String get manageCategories => 'श्रेणियाँ प्रबंधित करें';

  @override
  String get savedTimetables => 'सेव की गई समय-सारणियाँ';

  @override
  String get syncWithCalendar => 'कैलेंडर के साथ सिंक करें';

  @override
  String get sectionGeneral => 'सामान्य';

  @override
  String get sectionPreferences => 'प्राथमिकताएँ';

  @override
  String get sectionDataPrivacy => 'डेटा और निजता';

  @override
  String get sectionAbout => 'जानकारी';

  @override
  String get notificationsReminders => 'सूचनाएँ और रिमाइंडर';

  @override
  String get notificationsRemindersSub => 'अलर्ट, रिंगटोन, रिमाइंडर';

  @override
  String get theme => 'थीम';

  @override
  String get themeSub => 'रूप और रंग';

  @override
  String get syncCalendar => 'कैलेंडर सिंक';

  @override
  String get syncCalendarSub => 'अपने कैलेंडर जोड़ें';

  @override
  String get oneWayCalendars => 'एकतरफ़ा कैलेंडर';

  @override
  String get oneWayCalendarsSub =>
      'कार्यों को कैलेंडर में या कैलेंडर से कॉपी करें';

  @override
  String get syncStatus => 'सिंक की स्थिति';

  @override
  String get syncStatusSub => 'पिछला सिंक, समस्याएँ, टकराव';

  @override
  String get widget => 'विजेट';

  @override
  String get widgetSub => 'होम स्क्रीन विजेट की सेटिंग्स';

  @override
  String get dateTime => 'तारीख और समय';

  @override
  String get dateTimeSub => 'फ़ॉर्मैट, समय क्षेत्र, हफ़्ते का पहला दिन';

  @override
  String get completionTone => 'कार्य पूरा होने की ध्वनि';

  @override
  String get completionToneSub => 'कार्य पूरा होने पर ध्वनि बजाएँ';

  @override
  String get completionAnimation => 'कार्य पूरा होने का एनिमेशन';

  @override
  String get completionAnimationSub => 'कॉन्फ़ेटी एनिमेशन दिखाएँ';

  @override
  String get defaultCategory => 'डिफ़ॉल्ट श्रेणी';

  @override
  String get defaultCategorySub => 'नए कार्यों के लिए';

  @override
  String get removePastTasks => 'पुराने कार्य हटाएँ';

  @override
  String get removePastTasksSub => 'बीते हुए पुराने कार्य अपने-आप हट जाते हैं';

  @override
  String get language => 'भाषा';

  @override
  String get exportTasks => 'कार्य एक्सपोर्ट करें';

  @override
  String get exportTasksSub => 'स्प्रेडशीट के लिए CSV, कैलेंडर के लिए ICS';

  @override
  String get appLock => 'ऐप लॉक';

  @override
  String get appLockSub => 'खोलने के लिए फ़िंगरप्रिंट, चेहरा या स्क्रीन लॉक';

  @override
  String get about => 'जानकारी';

  @override
  String get widgetAppearance => 'विजेट का रूप';

  @override
  String get widgetStyle => 'विजेट की शैली';

  @override
  String get widgetContent => 'विजेट की सामग्री';

  @override
  String get showCompletedTasks => 'पूरे हुए कार्य दिखाएँ';

  @override
  String get priorityTasksOnly => 'केवल प्राथमिकता वाले कार्य दिखाएँ';

  @override
  String get priorityTasksOnlySub => 'कम प्राथमिकता वाले कार्य छिपाता है';

  @override
  String get numberOfTasks => 'कार्यों की संख्या';

  @override
  String get tasksToShow => 'दिखाने के लिए कार्य';

  @override
  String get addToHomeScreen => 'होम स्क्रीन पर जोड़ें';

  @override
  String get todayWidget => 'आज का विजेट';

  @override
  String get todayWidgetSub => 'टिक बॉक्स के साथ आज के कार्य';

  @override
  String get quickAddWidget => 'AI से जोड़ें विजेट';

  @override
  String get quickAddWidgetSub =>
      'टेक्स्ट कॉपी करें, फिर टैप करें: AI उसे कार्य बना देगा';

  @override
  String get widgetPinUnsupported =>
      'आपका लॉन्चर ऐप से विजेट नहीं जोड़ सकता। होम स्क्रीन को देर तक दबाएँ और विजेट चुनें।';

  @override
  String get widgetResizeHint =>
      'विजेट का आकार बदलने के लिए उसे होम स्क्रीन पर देर तक दबाएँ। छोटा होने पर यह कम पंक्तियाँ दिखाता है और पतला होने पर समय छिपा देता है।';

  @override
  String get styleCompact => 'सघन';

  @override
  String get styleExpanded => 'विस्तृत';

  @override
  String get styleMinimal => 'न्यूनतम';

  @override
  String widgetLeft(String count) {
    return '$count बाकी';
  }

  @override
  String widgetHiddenLow(String count) {
    return '$count कम प्राथमिकता वाले छिपे';
  }

  @override
  String get widgetNothingDue => 'आज कुछ बाकी नहीं';

  @override
  String get widgetAllDone => 'सब पूरा!';

  @override
  String get widgetOverdue => 'समय निकल गया';

  @override
  String get a11yMarkDone => 'पूरा हुआ चिह्नित करें';

  @override
  String get a11yMarkNotDone => 'अधूरा चिह्नित करें';

  @override
  String a11yTaskDone(String name) {
    return '$name, पूरा';
  }

  @override
  String a11yTaskOpen(String name) {
    return '$name, अधूरा';
  }

  @override
  String get a11yMoreOptions => 'और विकल्प';

  @override
  String get a11yStarred => 'तारांकित';

  @override
  String get a11yOpenMenu => 'मेनू खोलें';

  @override
  String get a11yRepeats => 'दोहराया जाता है';

  @override
  String get priorityHigh => 'उच्च';

  @override
  String get priorityMedium => 'मध्यम';

  @override
  String get priorityLow => 'कम';

  @override
  String get tabAll => 'सभी';

  @override
  String get star => 'तारांकित करें';

  @override
  String get unstar => 'तारा हटाएँ';

  @override
  String get edit => 'संपादित करें';

  @override
  String get splitIntoSteps => 'चरणों में बाँटें';

  @override
  String get addTaskButton => 'कार्य जोड़ें';

  @override
  String get saveChanges => 'बदलाव सेव करें';

  @override
  String get tomorrow => 'कल';

  @override
  String get inTwoDays => '2 दिन में';

  @override
  String get nextWeek => 'अगले हफ़्ते';

  @override
  String get stickyNotes => 'स्टिकी नोट्स';

  @override
  String get newStickyNote => 'नया स्टिकी नोट';

  @override
  String get stickyNotesButton =>
      'स्टिकी नोट्स (नए नोट के लिए टैप करें, सभी नोट्स के लिए दबाकर रखें)';

  @override
  String get noStickyNotes => 'अभी कोई स्टिकी नोट नहीं';

  @override
  String get noStickyNotesHint =>
      'कुछ लिख लीजिए। नोट्स के बीच जाने के लिए बाएँ-दाएँ स्वाइप करें।';

  @override
  String get newNote => 'नया नोट';

  @override
  String get noteHint => 'कुछ लिखें…';

  @override
  String get pinToTasks => 'कार्य सूची में पिन करें';

  @override
  String get unpinFromTasks => 'कार्य सूची से हटाएँ';

  @override
  String get notePinned => 'कार्य सूची में पिन किया गया';

  @override
  String get noteUnpinned => 'कार्य सूची से हटाया गया';

  @override
  String get deleteNote => 'नोट हटाएँ';

  @override
  String get noteDeleted => 'नोट हटाया गया';

  @override
  String noteCounter(int index, int count) {
    return '$count में से $index';
  }

  @override
  String get pinnedNotes => 'पिन किए गए नोट्स';

  @override
  String openNote(String title) {
    return 'नोट खोलें: $title';
  }

  @override
  String get aiAddLabel => 'AI से जोड़ें';

  @override
  String aiAddWorking(String text) {
    return '“$text” जोड़ा जा रहा है…';
  }

  @override
  String aiAddDone(String name) {
    return '“$name” जोड़ा गया';
  }

  @override
  String aiAddDoneWithoutAi(String name) {
    return '“$name” जोड़ा गया (AI उपलब्ध नहीं था, इसलिए बिना AI के पढ़ा गया)';
  }

  @override
  String get aiAddNothingCopied =>
      'कुछ भी कॉपी नहीं किया गया। कुछ टेक्स्ट कॉपी करें, फिर AI से जोड़ें पर टैप करें।';

  @override
  String get screensStatsTitle => 'उत्पादकता';

  @override
  String get screensStatsNoInsight =>
      'अपनी उत्पादकता की जानकारी देखने के लिए कार्य जोड़ते और पूरे करते रहें।';

  @override
  String screensStatsBestDay(String day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कार्य',
      one: '1 कार्य',
    );
    return '$day आपका सबसे उत्पादक दिन है, जिसमें $_temp0 पूरे हुए। बेहतर नतीजों के लिए अपने उच्च प्राथमिकता वाले कार्य उसी दिन रखें।';
  }

  @override
  String get screensStatsStartAdding =>
      'अपनी प्रगति पर नज़र रखने के लिए कार्य जोड़ना शुरू करें!';

  @override
  String get screensStatsMotivation80 =>
      'शानदार! आप कमाल कर रहे हैं। ऐसे ही जारी रखें!';

  @override
  String get screensStatsMotivation60 =>
      'आप बहुत अच्छा कर रहे हैं! ऐसे ही लगे रहें।';

  @override
  String get screensStatsMotivation40 =>
      'अच्छी प्रगति! अपने लक्ष्य पाने के लिए थोड़ा और ज़ोर लगाएँ।';

  @override
  String get screensStatsMotivationLow =>
      'ध्यान बनाए रखें! पहले उच्च प्राथमिकता वाले कार्य निपटाएँ।';

  @override
  String get screensStatsNotAvailable => 'लागू नहीं';

  @override
  String get screensStatsCompletedBadge => 'पूरे';

  @override
  String get screensStatsCompletedInPast => 'पहले पूरे हुए';

  @override
  String get screensStatsMissedInPast => 'पहले छूटे';

  @override
  String get screensStatsPerformanceInsight => 'प्रदर्शन की जानकारी';

  @override
  String get screensStatsMissedTasks => 'छूटे कार्य';

  @override
  String get screensStatsPendingTasks => 'बाकी कार्य';

  @override
  String get screensStatsPendingByPriority => 'प्राथमिकता के अनुसार बाकी';

  @override
  String get screensStatsWeeklyProgress => 'साप्ताहिक प्रगति';

  @override
  String get screensStatsPendingByCategory => 'श्रेणी के अनुसार बाकी';

  @override
  String get screensStatsNoPending => 'कोई बाकी कार्य नहीं';

  @override
  String screensStatsPendingTotal(int count) {
    return 'बाकी कार्य : $count';
  }

  @override
  String screensStatsMissedTotal(int count) {
    return 'छूटे कार्य : $count';
  }

  @override
  String screensBinRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कार्य वापस लाए गए।',
      one: 'कार्य वापस लाया गया।',
    );
    return '$_temp0';
  }

  @override
  String get screensBinDeleteForeverTitle => 'हमेशा के लिए हटाएँ?';

  @override
  String screensBinDeleteForeverBody(String name) {
    return '\"$name\" हमेशा के लिए हट जाएगा। इसे पहले जैसा नहीं किया जा सकता।';
  }

  @override
  String get screensBinDelete => 'हटाएँ';

  @override
  String get screensBinEmptyTitle => 'हाल ही में हटाए गए खाली करें?';

  @override
  String screensBinEmptyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कार्य हमेशा के लिए हट जाएँगे।',
      one: '1 कार्य हमेशा के लिए हट जाएगा।',
    );
    return '$_temp0 इसे पहले जैसा नहीं किया जा सकता।';
  }

  @override
  String get screensBinEmpty => 'खाली करें';

  @override
  String get screensAgoJustNow => 'अभी';

  @override
  String screensAgoMinutes(int count) {
    return '$count मिनट पहले';
  }

  @override
  String screensAgoHours(int count) {
    return '$count घंटे पहले';
  }

  @override
  String get screensAgoYesterday => 'कल';

  @override
  String screensAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन पहले',
      one: '1 दिन पहले',
    );
    return '$_temp0';
  }

  @override
  String get screensNoDate => 'कोई तारीख नहीं';

  @override
  String get screensBinRestoreAll => 'सब वापस लाएँ';

  @override
  String get screensBinNothingHere => 'यहाँ कुछ नहीं है';

  @override
  String screensBinEmptyHint(int days) {
    return 'यहाँ या सिंक किए गए कैलेंडर में हटाए गए कार्य $days दिन तक यहाँ रहते हैं।';
  }

  @override
  String screensBinRemovedAfter(int days) {
    return '$days दिन बाद कार्य हमेशा के लिए हट जाते हैं।';
  }

  @override
  String screensBinEntryMeta(String source, String ago, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन बाकी',
      one: '1 दिन बाकी',
    );
    return '$source $ago · $_temp0';
  }

  @override
  String get screensBinRestore => 'वापस लाएँ';

  @override
  String get screensBinDeleteForever => 'हमेशा के लिए हटाएँ';

  @override
  String get screensDeletedInGoogle => 'Google Calendar में हटाया गया';

  @override
  String get screensDeletedInOutlook => 'Outlook में हटाया गया';

  @override
  String get screensDeletedInPhone => 'फ़ोन कैलेंडर में हटाया गया';

  @override
  String get screensDeletedInApp => 'ऐप में हटाया गया';

  @override
  String get screensIcsTitle => '.ics से कार्य इम्पोर्ट करें';

  @override
  String get screensIcsNoTasksFound => 'कोई कार्य नहीं मिला';

  @override
  String get screensIcsNoTasksYet => 'अभी कोई कार्य नहीं';

  @override
  String get screensIcsFileHasNoTasks =>
      'चुनी गई .ics फ़ाइल में कोई कार्य नहीं है।';

  @override
  String get screensIcsSelectHint =>
      'कैलेंडर एक्सपोर्ट से कार्य इम्पोर्ट करने के लिए .ics फ़ाइल चुनें।';

  @override
  String get screensIcsChooseAnother => 'दूसरी फ़ाइल चुनें';

  @override
  String get screensIcsSelectFile => '.ics फ़ाइल चुनें';

  @override
  String screensIcsTasksFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कार्य मिले',
      one: '1 कार्य मिला',
    );
    return '$_temp0';
  }

  @override
  String get screensIcsMarkAs => 'इन कार्यों को ऐसे चिह्नित करें';

  @override
  String get screensIcsStarTasks => 'इन कार्यों को स्टार करें';

  @override
  String get screensIcsCategory => 'कार्य की श्रेणी';

  @override
  String get screensIcsRemindBefore => 'पहले याद दिलाएँ';

  @override
  String get screensIcsRepeat => 'दोहराएँ';

  @override
  String get screensIcsPriority => 'कार्य की प्राथमिकता';

  @override
  String get screensIcsImport => 'कार्यों में इम्पोर्ट करें';

  @override
  String screensIcsDue(String date) {
    return 'नियत: $date';
  }

  @override
  String get screensIcsUntitledEvent => 'बिना नाम का इवेंट';

  @override
  String screensIcsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कार्य सफलतापूर्वक इम्पोर्ट हुए!',
      one: '1 कार्य सफलतापूर्वक इम्पोर्ट हुआ!',
    );
    return '$_temp0';
  }

  @override
  String get screensCalendarMonth => 'महीना';

  @override
  String get screensCalendarWeek => 'सप्ताह';

  @override
  String get screensFilesSortBy => 'इसके अनुसार क्रमबद्ध करें';

  @override
  String get screensFilesView => 'व्यू';

  @override
  String get screensFilesListView => 'सूची व्यू';

  @override
  String get screensFilesTilesView => 'टाइल व्यू';

  @override
  String screensFileBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बाइट',
    );
    return '$_temp0';
  }

  @override
  String get screensFileRenamed => 'फ़ाइल का नाम बदला गया';

  @override
  String get screensFileDeleted => 'फ़ाइल हटाई गई';

  @override
  String get screensFileShare => 'शेयर करें';

  @override
  String get screensFileRename => 'नाम बदलें';

  @override
  String get screensFileDelete => 'हटाएँ';

  @override
  String get screensFileRenameTitle => 'फ़ाइल का नाम बदलें';

  @override
  String get screensFileNewName => 'फ़ाइल का नया नाम';

  @override
  String get screensFileShareText => 'यह फ़ाइल देखें!';

  @override
  String get screensFilesSelectTitle => 'समय-सारणी फ़ाइलें चुनें';

  @override
  String screensFilesSupportedTypes(String types) {
    return 'समर्थित फ़ाइल प्रकार : $types';
  }

  @override
  String get screensFilesAdd => 'फ़ाइलें जोड़ें';

  @override
  String screensFilesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ाइलें चुनी गईं',
      one: '1 फ़ाइल चुनी गई',
    );
    return '$_temp0';
  }

  @override
  String get screensFilesDone => 'हो गया';

  @override
  String get screensBackupDamaged => 'बैकअप फ़ाइल खराब है।';

  @override
  String get screensBackupNotBackup => 'यह To-Do की बैकअप फ़ाइल नहीं है।';

  @override
  String get screensBackupTooNew =>
      'यह बैकअप ऐप के नए वर्ज़न से बना है। पहले ऐप अपडेट करें।';

  @override
  String get screensCleanupNever => 'कभी न हटाएँ';

  @override
  String screensCleanupKeepLatest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'नवीनतम $count कार्य रखें',
      one: 'नवीनतम कार्य रखें',
    );
    return '$_temp0';
  }

  @override
  String get screensNotifTaskReminder => 'कार्य रिमाइंडर';

  @override
  String get screensNotifActionDone => 'हो गया';

  @override
  String get screensNotifActionSnooze => '10 मिनट बाद';

  @override
  String get screensNotifRationale =>
      'आपको समय पर याद दिलाने के लिए ऐप को सूचनाएँ भेजने की अनुमति चाहिए।';

  @override
  String get screensNotifRationaleTask =>
      'इस कार्य की समय पर याद दिलाने के लिए ऐप को सूचनाएँ भेजने की अनुमति चाहिए।';

  @override
  String get screensNotifDenied =>
      'सूचना की अनुमति नहीं मिली। इसे सेटिंग में चालू करें।';

  @override
  String get screensNotifEnableTitle => 'सूचनाएँ चालू करें?';

  @override
  String get screensNotifNotNow => 'अभी नहीं';

  @override
  String get screensNotifContinue => 'जारी रखें';

  @override
  String get screensNotifChannelHigh => 'उच्च प्राथमिकता कार्य सूचनाएँ';

  @override
  String get screensNotifChannelHighDesc =>
      'उच्च प्राथमिकता वाले कार्यों की सूचनाएँ';

  @override
  String get screensNotifChannelMedium => 'मध्यम प्राथमिकता कार्य सूचनाएँ';

  @override
  String get screensNotifChannelMediumDesc =>
      'मध्यम प्राथमिकता वाले कार्यों की सूचनाएँ';

  @override
  String get screensNotifChannelLow => 'कम प्राथमिकता कार्य सूचनाएँ';

  @override
  String get screensNotifChannelLowDesc =>
      'कम प्राथमिकता वाले कार्यों की सूचनाएँ';

  @override
  String get screensNotifChannelDefault => 'कार्य सूचनाएँ';

  @override
  String get screensNotifChannelDefaultDesc => 'कार्यों की सूचनाएँ';

  @override
  String get screensNotifMorningTitle => 'सुप्रभात!';

  @override
  String get screensNotifMorningBody =>
      'यह रही आपकी आज की योजना। कार्य देखने के लिए टैप करें।';

  @override
  String get screensNotifEveningTitle => 'शाम की समीक्षा';

  @override
  String get screensNotifEveningBody =>
      'आज का दिन कैसा रहा? जो पूरा किया उसे देखने के लिए टैप करें।';

  @override
  String get screensNotifOverviewTitle => 'दैनिक कार्य सारांश';

  @override
  String get screensNotifOverviewBody => 'यह रही आपके आज के कार्यों की झलक।';

  @override
  String get settingsGuestUser => 'अतिथि उपयोगकर्ता';

  @override
  String get settingsGoogleAccount => 'Google खाता';

  @override
  String get settingsLocalAccount => 'स्थानीय खाता';

  @override
  String get settingsBadgeSignedIn => 'साइन इन है';

  @override
  String get settingsBadgeLocal => 'स्थानीय';

  @override
  String get settingsManageAccount => 'खाता प्रबंधित करें';

  @override
  String settingsVersionFooter(String version, String build) {
    return 'TaskFlow v$version · बिल्ड $build';
  }

  @override
  String get settingsThemeLight => 'लाइट';

  @override
  String get settingsThemeDark => 'डार्क';

  @override
  String get settingsPastNever => 'कभी नहीं';

  @override
  String settingsPastLatest(int count) {
    return 'नवीनतम $count';
  }

  @override
  String get settingsPastOptionNever => 'कभी न हटाएँ';

  @override
  String settingsPastOptionKeep(int count) {
    return 'नवीनतम $count कार्य रखें';
  }

  @override
  String settingsBinKeptDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हटाए गए कार्य $count दिन तक रखे जाते हैं',
      one: 'हटाए गए कार्य 1 दिन तक रखे जाते हैं',
    );
    return '$_temp0';
  }

  @override
  String get settingsAppLockNoScreenLock =>
      'पहले इस फ़ोन पर स्क्रीन लॉक या फ़िंगरप्रिंट सेट करें।';

  @override
  String get settingsAppLockConfirmOn => 'ऐप लॉक चालू करने के लिए पुष्टि करें';

  @override
  String get settingsAppLockConfirmOff => 'ऐप लॉक बंद करने के लिए पुष्टि करें';

  @override
  String get settingsUnlockPrompt => 'अपने कार्य अनलॉक करें';

  @override
  String get settingsLockedTitle => 'कार्य लॉक हैं';

  @override
  String get settingsLockedBody =>
      'ऐप खोलने के लिए अपना फ़िंगरप्रिंट, चेहरा या स्क्रीन लॉक इस्तेमाल करें।';

  @override
  String get settingsUnlock => 'अनलॉक करें';

  @override
  String get settingsExportCsvTitle => 'स्प्रेडशीट (CSV)';

  @override
  String get settingsExportCsvSub => 'सभी कार्य, Excel या Google Sheets के लिए';

  @override
  String get settingsExportIcsTitle => 'कैलेंडर (ICS)';

  @override
  String get settingsExportIcsSub =>
      'तारीख वाले कार्य, किसी भी कैलेंडर ऐप के लिए';

  @override
  String get settingsExportNoTasks =>
      'एक्सपोर्ट करने के लिए कोई कार्य नहीं है।';

  @override
  String settingsExportSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count कार्य एक्सपोर्ट किए गए। बिना तारीख वाले $skipped छोड़ दिए गए।',
      one: '1 कार्य एक्सपोर्ट किया गया। बिना तारीख वाले $skipped छोड़ दिए गए।',
    );
    return '$_temp0';
  }

  @override
  String settingsExportFailed(String error) {
    return 'एक्सपोर्ट नहीं हो सका: $error';
  }

  @override
  String settingsRemovePastTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पुराने कार्य हटाएँ?',
      one: '1 पुराना कार्य हटाएँ?',
    );
    return '$_temp0';
  }

  @override
  String settingsRemovePastBody(int count, int keep) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'केवल नवीनतम $keep पुराने कार्य रखे जाएँगे। सबसे पुराने $count कार्य अभी हटा दिए जाएँगे और इसे पूर्ववत नहीं किया जा सकता।',
      one:
          'केवल नवीनतम $keep पुराने कार्य रखे जाएँगे। सबसे पुराना 1 कार्य अभी हटा दिया जाएगा और इसे पूर्ववत नहीं किया जा सकता।',
    );
    return '$_temp0';
  }

  @override
  String get settingsRemove => 'हटाएँ';

  @override
  String settingsRemovedPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पुराने कार्य हटाए गए',
      one: '1 पुराना कार्य हटाया गया',
    );
    return '$_temp0';
  }

  @override
  String get settingsSearch => 'खोजें';

  @override
  String get settingsNotifPermissionRationale =>
      'आपके दैनिक सारांश भेजने के लिए ऐप को सूचनाएँ भेजने की अनुमति चाहिए।';

  @override
  String get settingsNotificationsTitle => 'सूचनाएँ';

  @override
  String get settingsReminderDefaults => 'रिमाइंडर डिफ़ॉल्ट';

  @override
  String get settingsReminderDefaultTime => 'कार्य रिमाइंडर का डिफ़ॉल्ट समय';

  @override
  String get settingsReminderDefaultType => 'डिफ़ॉल्ट कार्य रिमाइंडर प्रकार';

  @override
  String get settingsReminderType => 'रिमाइंडर प्रकार';

  @override
  String get settingsReminderNone => 'कोई रिमाइंडर नहीं';

  @override
  String get settingsReminderMinutes => 'मिनट';

  @override
  String get settingsReminderHours => 'घंटे';

  @override
  String get settingsReminderDays => 'दिन';

  @override
  String get settingsReminderWeeks => 'सप्ताह';

  @override
  String get settingsSounds => 'ध्वनियाँ';

  @override
  String get settingsNotifRingtone => 'डिफ़ॉल्ट सूचना रिंगटोन';

  @override
  String get settingsAlarmRingtone => 'डिफ़ॉल्ट अलार्म रिंगटोन';

  @override
  String get settingsDefaultNotificationTone => 'डिफ़ॉल्ट सूचना';

  @override
  String get settingsDefaultAlarmTone => 'डिफ़ॉल्ट अलार्म';

  @override
  String get settingsBehavior => 'व्यवहार';

  @override
  String get settingsLockScreenReminder => 'लॉक स्क्रीन कार्य रिमाइंडर';

  @override
  String get settingsLockScreenReminderSub => 'लॉक स्क्रीन पर दिखाएँ';

  @override
  String get settingsQuickAddNotif => 'सूचना बार से कार्य जोड़ें';

  @override
  String get settingsQuickAddNotifSub => 'नीचे खींचकर तुरंत जोड़ें';

  @override
  String get settingsTaskOverview => 'कार्य अवलोकन';

  @override
  String get settingsTaskOverviewSub => 'दैनिक सारांश सूचना';

  @override
  String get settingsMorningPlan => 'सुबह की योजना';

  @override
  String get settingsMorningPlanSub => 'रोज़ सुबह का सारांश';

  @override
  String get settingsEveningReview => 'शाम की समीक्षा';

  @override
  String get settingsEveningReviewSub => 'दिन के अंत का सारांश';

  @override
  String get settingsAppearance => 'दिखावट';

  @override
  String get settingsAccentColor => 'एक्सेंट रंग';

  @override
  String get settingsAccentColorHint =>
      'बटन, हाइलाइट, टॉगल और चार्ट के लिए इस्तेमाल होता है।';

  @override
  String get settingsDateTimePrefs => 'तारीख और समय की प्राथमिकताएँ';

  @override
  String get settingsFirstDayOfWeek => 'सप्ताह का पहला दिन';

  @override
  String get settingsSystemDefault => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get settingsTimeFormat => 'समय प्रारूप';

  @override
  String get settingsTime12h => '12 घंटे';

  @override
  String get settingsTime24h => '24 घंटे';

  @override
  String get settingsDateFormat => 'तारीख प्रारूप';

  @override
  String get settingsDefaultDueDate => 'डिफ़ॉल्ट नियत तारीख';

  @override
  String get settingsNoDefault => 'कोई डिफ़ॉल्ट नहीं';

  @override
  String get settingsTimeZone => 'समय क्षेत्र';

  @override
  String get settingsAccountTitle => 'खाता';

  @override
  String get settingsAccountSynced => 'खाता सिंक हो गया';

  @override
  String get settingsChangePassword => 'पासवर्ड बदलें';

  @override
  String get settingsChangePasswordSoon => 'पासवर्ड बदलना जल्द आ रहा है';

  @override
  String get settingsManageDevices => 'डिवाइस प्रबंधित करें';

  @override
  String get settingsManageDevicesSoon => 'डिवाइस प्रबंधन जल्द आ रहा है';

  @override
  String get settingsSignOut => 'साइन आउट करें';

  @override
  String get settingsResetAppData => 'ऐप डेटा रीसेट करें';

  @override
  String get settingsResetTitle => 'ऐप डेटा रीसेट करें?';

  @override
  String get settingsResetBody =>
      'इससे सभी कार्य और कैलेंडर डेटा हमेशा के लिए हट जाएँगे। इसे पूर्ववत नहीं किया जा सकता।';

  @override
  String get settingsReset => 'रीसेट करें';

  @override
  String settingsAboutVersion(String version, String build) {
    return 'संस्करण $version (बिल्ड $build)';
  }

  @override
  String get settingsFaq => 'अक्सर पूछे जाने वाले प्रश्न';

  @override
  String get settingsOpeningFaq => 'अक्सर पूछे जाने वाले प्रश्न खुल रहे हैं…';

  @override
  String get settingsFeedback => 'फ़ीडबैक';

  @override
  String get settingsOpeningFeedback => 'फ़ीडबैक फ़ॉर्म खुल रहा है…';

  @override
  String get settingsShareApp => 'ऐप शेयर करें';

  @override
  String get settingsShareLinkCopied => 'शेयर लिंक कॉपी हो गया!';

  @override
  String get settingsFollowUs => 'हमें फ़ॉलो करें';

  @override
  String get settingsOpeningSocial => 'सोशल पेज खुल रहा है…';

  @override
  String get settingsPrivacyPolicy => 'गोपनीयता नीति';

  @override
  String get settingsOpeningPrivacy => 'गोपनीयता नीति खुल रही है…';

  @override
  String get settingsMadeWith => 'TaskFlow टीम द्वारा ♥ के साथ बनाया गया';

  @override
  String get settingsCopyright => '© 2025 TaskFlow Inc. सर्वाधिकार सुरक्षित।';

  @override
  String get syncProviderGoogleCalendar => 'Google कैलेंडर';

  @override
  String get syncProviderOutlookCalendar => 'Outlook कैलेंडर';

  @override
  String get syncProviderGoogleDrive => 'Google Drive';

  @override
  String get syncProviderDeviceCalendar => 'डिवाइस कैलेंडर';

  @override
  String get syncDeviceCalendarPermissionNeeded =>
      'डिवाइस कैलेंडर इस्तेमाल करने के लिए कैलेंडर की अनुमति चाहिए।';

  @override
  String get syncCalendarFallbackName => 'कैलेंडर';

  @override
  String syncCouldNotOpen(String name) {
    return '$name नहीं खुल सका।';
  }

  @override
  String syncNoOtherCalendars(String name) {
    return '$name में कोई और कैलेंडर नहीं मिला।';
  }

  @override
  String syncCouldNotReachRetryLater(String name) {
    return '$name तक नहीं पहुँच सके। अगले सिंक में फिर कोशिश होगी।';
  }

  @override
  String syncOneWayUpResult(String name, int created, int updated) {
    return '$name: $created जोड़े गए, $updated अपडेट किए गए';
  }

  @override
  String syncOneWayDownResult(String name, int created, int updated) {
    return '$name: $created कार्य जोड़े गए, $updated अपडेट किए गए';
  }

  @override
  String syncOneWayStopTitle(String name) {
    return '$name का इस्तेमाल बंद करें?';
  }

  @override
  String get syncOneWayStopUpBody =>
      'कार्य अब इस कैलेंडर में कॉपी नहीं होंगे। वहाँ पहले से मौजूद इवेंट बने रहेंगे।';

  @override
  String get syncOneWayStopDownBody =>
      'इस कैलेंडर के इवेंट अब ऐप में कॉपी नहीं होंगे। पहले से कॉपी हुए कार्य बने रहेंगे।';

  @override
  String get syncStop => 'बंद करें';

  @override
  String get syncOneWayIntro =>
      'कार्यों को केवल एक दिशा में कॉपी करें। यह कैलेंडर सिंक से अलग है और TodApp कैलेंडर को छोड़कर आपके किसी भी कैलेंडर के साथ काम करता है।';

  @override
  String get syncOneWayUpTitle => 'ऐप → कैलेंडर';

  @override
  String get syncOneWayDownTitle => 'कैलेंडर → ऐप';

  @override
  String get syncOneWayUpSubtitle =>
      'हर कार्य कैलेंडर में कॉपी होता है। कैलेंडर में किए गए बदलाव ओवरराइट हो जाते हैं और ऐप में कभी वापस नहीं आते। उस कैलेंडर के आपके अपने इवेंट नहीं छुए जाते।';

  @override
  String get syncOneWayDownSubtitle =>
      'हर इवेंट एक कार्य बन जाता है, और कैलेंडर में किए गए बदलाव उसे अपडेट करते हैं। ऐप कभी कैलेंडर में नहीं लिखता। इन्हें उसी प्रदाता के दूसरे कैलेंडर में कॉपी नहीं किया जाता, जो इन्हें पहले से दिखाते हैं।';

  @override
  String get syncAddCalendar => 'कैलेंडर जोड़ें';

  @override
  String get syncNoneYet => 'अभी कोई नहीं';

  @override
  String get syncOneWayDownHint =>
      'आप जो कैलेंडर चुनेंगे, उसके इवेंट ऐप में कार्य बन जाएँगे।';

  @override
  String get syncOneWayUpHint =>
      'आपके सभी कार्य आपके चुने कैलेंडर में कॉपी होंगे।';

  @override
  String get syncOneWayNowUp => 'अभी: ऐप → कैलेंडर (बदल दिया जाएगा)';

  @override
  String get syncOneWayNowDown => 'अभी: कैलेंडर → ऐप (बदल दिया जाएगा)';

  @override
  String get syncNoWritableCalendars =>
      'ऐसा कोई कैलेंडर नहीं जिसमें आप लिख सकें।';

  @override
  String get syncAdd => 'जोड़ें';

  @override
  String get syncPermissionGoogleCalendar =>
      'आपके कैलेंडर देखने और उनमें इवेंट जोड़ने या बदलने';

  @override
  String get syncPermissionGoogleDrive =>
      'आपकी बैकअप फ़ाइल सेव और रीस्टोर करने';

  @override
  String get syncPermissionOutlookCalendar => 'आपका कैलेंडर पढ़ने और बदलने';

  @override
  String syncProblemCancelled(String service) {
    return '$service साइन-इन रद्द कर दिया गया।';
  }

  @override
  String get syncProblemWhatToDo => 'क्या करें';

  @override
  String syncProblemDetails(String detail) {
    return 'विवरण: $detail';
  }

  @override
  String get syncClose => 'बंद करें';

  @override
  String get syncSignInAgain => 'फिर से साइन इन करें';

  @override
  String get syncTryAgain => 'फिर से कोशिश करें';

  @override
  String syncSignedInAgain(String service) {
    return '$service में फिर से साइन इन हो गया।';
  }

  @override
  String syncCouldNotSignIn(String service) {
    return '$service में साइन इन नहीं हो सका। अपना कनेक्शन जाँचें और फिर से कोशिश करें।';
  }

  @override
  String get syncProblemAllowButton => 'अनुमति दें';

  @override
  String get syncProblemAcceptButton => 'स्वीकार करें';

  @override
  String syncProblemPermissionTitle(String service) {
    return '$service के लिए अनुमति चाहिए';
  }

  @override
  String syncProblemPermissionBody(String account, String permission) {
    return 'आप साइन इन हैं, लेकिन $account ने इस ऐप को $permission की अनुमति नहीं दी है। ऐसा तब होता है जब अनुमति वाली स्क्रीन छोड़ दी गई हो, कोई बॉक्स बिना टिक के रह गया हो, या ऐप अब कुछ नया माँग रहा हो।';
  }

  @override
  String get syncProblemStepSignInAgain =>
      '\"फिर से साइन इन करें\" पर टैप करें और अपना खाता चुनें।';

  @override
  String syncProblemStepKeepPermissions(String account, String button) {
    return '$account स्क्रीन पर हर अनुमति टिक रहने दें और \"$button\" पर टैप करें।';
  }

  @override
  String get syncProblemStepTasksStay =>
      'ऐसा करते समय आपके कार्य इसी डिवाइस पर रहते हैं।';

  @override
  String syncProblemExpiredTitle(String service) {
    return 'कृपया $service में फिर से साइन इन करें';
  }

  @override
  String syncProblemExpiredBody(String account) {
    return 'सेव किया गया साइन-इन अब स्वीकार नहीं होता। ऐसा लंबे समय तक इस्तेमाल न करने, पासवर्ड बदलने, या आपके $account खाते में एक्सेस हटाए जाने पर होता है।';
  }

  @override
  String syncProblemStepApprove(String account) {
    return '$account स्क्रीन पर अनुमतियाँ स्वीकार करें।';
  }

  @override
  String get syncProblemStepTasksEventsStay =>
      'आपके कार्य और सेव किए गए इवेंट इसी डिवाइस पर रहते हैं।';

  @override
  String get syncProblemOfflineTitle => 'इंटरनेट कनेक्शन नहीं है';

  @override
  String syncProblemOfflineBody(String service) {
    return 'ऐप $service तक नहीं पहुँच सका। कुछ भी खोया नहीं है; सेव किए गए इवेंट अब भी दिखते हैं।';
  }

  @override
  String get syncProblemStepCheckConnection =>
      'जाँचें कि Wi-Fi या मोबाइल डेटा चालू है।';

  @override
  String get syncProblemStepTryAgain => '\"फिर से कोशिश करें\" पर टैप करें।';

  @override
  String syncProblemOtherTitle(String service) {
    return '$service ने उम्मीद के मुताबिक जवाब नहीं दिया';
  }

  @override
  String get syncProblemOtherBody =>
      'कुछ गड़बड़ हुई जिसे ऐप पहचान नहीं सका। आपके कार्य सुरक्षित हैं।';

  @override
  String syncProblemStepSignOutSupport(String account) {
    return 'अगर ऐसा बार-बार हो, तो ऐप में $account से साइन आउट करें, फिर से साइन इन करें, और नीचे दिया विवरण सपोर्ट को भेजें।';
  }

  @override
  String get syncStatusTwoWaySubtitle => 'दोतरफ़ा सिंक · TodApp कैलेंडर';

  @override
  String syncStatusSyncedSummary(int app, int calendars) {
    return 'सिंक हो गया। ऐप में $app बदलाव, कैलेंडर में $calendars।';
  }

  @override
  String syncStatusSyncedWithProblems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सिंक हुआ, $count समस्याओं के साथ।',
      one: 'सिंक हुआ, 1 समस्या के साथ।',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusAllowCalendarAccess =>
      'Android सेटिंग में इस ऐप को कैलेंडर एक्सेस की अनुमति दें।';

  @override
  String get syncAgoNever => 'कभी नहीं';

  @override
  String get syncAgoJustNow => 'अभी-अभी';

  @override
  String syncAgoMinutes(int count) {
    return '$count मिनट पहले';
  }

  @override
  String syncAgoHours(int count) {
    return '$count घंटे पहले';
  }

  @override
  String syncAgoDays(int count) {
    return '$count दिन पहले';
  }

  @override
  String get syncStatusErrorSignedOut => 'साइन आउट हो गया। फिर से साइन इन करें';

  @override
  String get syncStatusErrorPermission => 'अनुमति चाहिए';

  @override
  String get syncStatusErrorCancelled => 'साइन-इन रद्द कर दिया गया';

  @override
  String get syncStatusErrorOther => 'कुछ गड़बड़ हो गई';

  @override
  String get syncStatusTitle => 'सिंक की स्थिति';

  @override
  String get syncSyncing => 'सिंक हो रहा है…';

  @override
  String get syncNow => 'अभी सिंक करें';

  @override
  String get syncStatusCalendars => 'कैलेंडर';

  @override
  String get syncStatusNoCalendars =>
      'कोई कैलेंडर सिंक नहीं है। सेटिंग में कैलेंडर सिंक चालू करें या एकतरफ़ा कैलेंडर जोड़ें।';

  @override
  String syncStatusLastOk(String when) {
    return 'पिछला सफल सिंक: $when';
  }

  @override
  String get syncStatusBackgroundSync => 'बैकग्राउंड सिंक';

  @override
  String get syncStatusBackgroundTitle => 'ऐप बंद होने पर भी सिंक करें';

  @override
  String get syncStatusBackgroundSubtitle =>
      'ऑनलाइन होने पर लगभग हर घंटे। जिन साइन-इन के लिए ऐप खुला होना ज़रूरी है, वे ऐप खोलने पर फिर से आज़माए जाते हैं।';

  @override
  String get syncStatusConflicts => 'टकराव';

  @override
  String get syncClear => 'साफ़ करें';

  @override
  String get syncStatusConflictsHelp =>
      'जब किसी कार्य को ऐप और कैलेंडर में एक साथ बदला गया, तो नया बदलाव रखा गया। अगर कुछ गलत लगे तो इन्हें जाँचें।';

  @override
  String get syncStatusNoConflicts => 'कोई टकराव नहीं।';

  @override
  String get syncFix => 'ठीक करें';

  @override
  String get syncCalendarSyncTitle => 'कैलेंडर सिंक';

  @override
  String get syncSelectMethod => 'सिंक का तरीका चुनें';

  @override
  String get syncCalendarSyncIntro =>
      'अपने कार्यों को कैलेंडर से जोड़ें ताकि वे इवेंट के रूप में दिखें। आप कई प्रदाता चालू कर सकते हैं।';

  @override
  String get syncNotSyncedYet => 'अभी सिंक नहीं हुआ';

  @override
  String syncLastSynced(String when) {
    return 'पिछला सिंक: $when';
  }

  @override
  String get syncNoCalendarsSelected => 'कोई कैलेंडर नहीं चुना गया';

  @override
  String syncCalendarsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सिंक के लिए $count कैलेंडर चुने गए',
      one: 'सिंक के लिए 1 कैलेंडर चुना गया',
    );
    return '$_temp0';
  }

  @override
  String get syncImportEventsTitle => 'इवेंट इंपोर्ट करें';

  @override
  String get syncImportEventsDescription =>
      'इन कैलेंडर के इवेंट को बदले जा सकने वाले कार्यों के रूप में अपनी कार्य सूची में कॉपी करें।';

  @override
  String get syncImportAction => 'इंपोर्ट करें';

  @override
  String get syncViewOnlyTitle => 'सिर्फ़ देखने वाले इवेंट';

  @override
  String get syncViewOnlyDescription =>
      'इन कैलेंडर के इवेंट को इंपोर्ट किए बिना अपनी कार्य सूची में दिखाएँ।';

  @override
  String get syncShowEventsAction => 'इवेंट दिखाएँ';

  @override
  String get syncGooglePageTitle => 'Google कैलेंडर सिंक करें';

  @override
  String get syncOutlookPageTitle => 'Outlook कैलेंडर सिंक करें';

  @override
  String get syncDevicePageTitle => 'डिवाइस कैलेंडर सिंक करें';

  @override
  String syncConnectedAs(String account) {
    return '$account के रूप में जुड़ा है';
  }

  @override
  String get syncUnnamedCalendar => 'बिना नाम का कैलेंडर';

  @override
  String get syncUnknownAccount => 'अज्ञात खाता';

  @override
  String get syncOnThisDevice => 'इस डिवाइस पर';

  @override
  String get syncDeviceCalendarInSentence => 'डिवाइस कैलेंडर';

  @override
  String get syncNoCalendarsFound => 'कोई कैलेंडर नहीं मिला';

  @override
  String get syncTasksTitle => 'कार्य सिंक करें';

  @override
  String syncTasksDescription(String calendar) {
    return 'अपनी कार्य सूची और $calendar को एक साथ अपडेट रखें।';
  }

  @override
  String get syncTasksToCalendar => 'कार्यों को कैलेंडर में सिंक करें';

  @override
  String get syncTasksToCalendarHelp =>
      'सिंक के लिए \"TodApp\" नाम का नया कैलेंडर इस्तेमाल होता है। सिर्फ़ आने वाले कार्य सिंक होते हैं, पिछले नहीं।';

  @override
  String get syncCalendarAccessBlockedTitle => 'कैलेंडर एक्सेस ब्लॉक है';

  @override
  String get syncCalendarAccessBlockedBody =>
      'कैलेंडर एक्सेस अस्वीकार कर दिया गया। अपने कार्य सिंक करने के लिए इसे सेटिंग में चालू करें।';

  @override
  String get syncNotNow => 'अभी नहीं';

  @override
  String get syncOpenSettings => 'सेटिंग खोलें';

  @override
  String get syncCalendarAccessRequiredTitle => 'कैलेंडर एक्सेस ज़रूरी है';

  @override
  String get syncCalendarAccessRequiredBody =>
      'अपने कार्यों को डिवाइस कैलेंडर से सिंक करने के लिए ऐप को कैलेंडर एक्सेस चाहिए।';

  @override
  String get syncGrantAccess => 'एक्सेस दें';

  @override
  String get syncNoCalendarsOnDevice => 'इस डिवाइस पर कोई कैलेंडर नहीं मिला।';

  @override
  String get syncDeviceCalendarAccessFailed =>
      'डिवाइस कैलेंडर तक पहुँच नहीं हो सकी। कृपया फिर से कोशिश करें।';

  @override
  String get syncProviderDeviceCalendarTitle => 'डिवाइस कैलेंडर';

  @override
  String get syncConnected => 'जुड़ा है';

  @override
  String get syncNotConnected => 'नहीं जुड़ा';

  @override
  String get syncDeviceCardDescription =>
      'अपने डिवाइस के बिल्ट-इन कैलेंडर ऐप के साथ कार्य सिंक करें।';

  @override
  String get syncNoGoogleCalendars =>
      'इस खाते में कोई Google कैलेंडर नहीं मिला।';

  @override
  String get syncGoogleCardDescription =>
      'कार्यों को इवेंट के रूप में Google कैलेंडर में भेजें। बदलाव अपने-आप सिंक होते हैं।';

  @override
  String get syncOutlookAccount => 'Outlook खाता';

  @override
  String get syncNoOutlookCalendars =>
      'इस खाते में कोई Outlook कैलेंडर नहीं मिला।';

  @override
  String get syncOutlookCardDescription =>
      'अपने Microsoft Outlook कैलेंडर के साथ कार्य सिंक करें।';

  @override
  String get syncEnableSync => 'सिंक चालू करें';

  @override
  String get syncManage => 'प्रबंधित करें';

  @override
  String get syncUntitledEvent => 'बिना शीर्षक का इवेंट';

  @override
  String get syncBackupNever => 'कभी नहीं';

  @override
  String get syncBackupFinished => 'बैकअप पूरा हुआ।';

  @override
  String get syncNoBackupFound =>
      'इस खाते के लिए Google Drive पर कोई बैकअप नहीं मिला।';

  @override
  String get syncRestoreTitle => 'बैकअप रीस्टोर करें?';

  @override
  String syncRestoreBody(int backupCount, int currentCount, int days) {
    return 'बैकअप में $backupCount कार्य हैं। यह इस फ़ोन के $currentCount कार्यों की जगह लेगा। बैकअप के बाद जोड़े गए कार्य हटा दिए जाएँगे, आपके सिंक किए गए कैलेंडर से भी; वे $days दिन तक हाल ही में हटाए गए में रहेंगे।';
  }

  @override
  String syncRestoreBodyDated(
    String date,
    int backupCount,
    int currentCount,
    int days,
  ) {
    return '$date के बैकअप में $backupCount कार्य हैं। यह इस फ़ोन के $currentCount कार्यों की जगह लेगा। बैकअप के बाद जोड़े गए कार्य हटा दिए जाएँगे, आपके सिंक किए गए कैलेंडर से भी; वे $days दिन तक हाल ही में हटाए गए में रहेंगे।';
  }

  @override
  String get syncRestore => 'रीस्टोर करें';

  @override
  String syncRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कार्य रीस्टोर हुए।',
      one: '1 कार्य रीस्टोर हुआ।',
    );
    return '$_temp0';
  }

  @override
  String syncRestoreFailed(String error) {
    return 'बैकअप रीस्टोर नहीं हो सका: $error';
  }

  @override
  String get syncWhichBackup => 'कौन-सा बैकअप?';

  @override
  String get syncLatestBackup => 'सबसे नया बैकअप';

  @override
  String syncBackupTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कार्य',
      one: '1 कार्य',
    );
    return '$_temp0';
  }

  @override
  String get syncDailyCopy => 'दैनिक कॉपी';

  @override
  String get syncSignOut => 'साइन आउट करें';

  @override
  String get syncSignInWithGoogle => 'Google से साइन इन करें';

  @override
  String get syncNotSignedIn => 'साइन इन नहीं है!';

  @override
  String get syncBackup => 'बैकअप';

  @override
  String get syncAutoBackupTitle => 'Google Drive पर अपने-आप बैकअप';

  @override
  String syncAutoBackupSubtitle(int days) {
    return 'ऐप बंद होने पर भी दिन में एक बार आपके कार्यों का Google Drive पर बैकअप लेता है। पिछले $days दिन के बैकअप रखे जाते हैं।';
  }

  @override
  String get syncLastBackup => 'पिछला बैकअप';

  @override
  String get taskEditCreateTaskButton => 'कार्य बनाएँ';

  @override
  String get taskEditApply => 'लागू करें';

  @override
  String get taskEditTitleNew => 'नया कार्य बनाएँ';

  @override
  String get taskEditTitleEdit => 'कार्य संपादित करें';

  @override
  String get taskEditFromTemplate => 'टेम्पलेट से';

  @override
  String get taskEditNameLabel => 'कार्य का नाम या प्रॉम्प्ट टेक्स्ट';

  @override
  String get taskEditNameHint => 'क्या करना है?';

  @override
  String get taskEditNoteLabel => 'कार्य नोट';

  @override
  String get taskEditNoteHint => 'विवरण जोड़ें (वैकल्पिक)';

  @override
  String get taskEditSubtasks => 'उप-कार्य';

  @override
  String get taskEditAddSubtask => 'उप-कार्य जोड़ें';

  @override
  String get taskEditAddSubtaskTitle => 'उप-कार्य जोड़ें';

  @override
  String get taskEditEditSubtask => 'उप-कार्य संपादित करें';

  @override
  String get taskEditSubtaskName => 'उप-कार्य का नाम';

  @override
  String get taskEditSelectDueDate => 'नियत तिथि चुनें';

  @override
  String get taskEditSelectDueTime => 'नियत समय चुनें';

  @override
  String taskEditDueDateValue(String date) {
    return 'नियत तिथि: $date';
  }

  @override
  String taskEditDueTimeValue(String time) {
    return 'नियत समय: $time';
  }

  @override
  String get taskEditAdd => 'जोड़ें';

  @override
  String get taskEditDueDate => 'नियत तिथि';

  @override
  String get taskEditCalendarMonth => 'महीना';

  @override
  String get taskEditCalendarTwoWeeks => '2 सप्ताह';

  @override
  String get taskEditCalendarWeek => 'सप्ताह';

  @override
  String get taskEditSetTime => 'समय सेट करें';

  @override
  String get taskEditStarTask => 'इस कार्य को स्टार करें';

  @override
  String get taskEditRemindBefore => 'पहले याद दिलाएँ';

  @override
  String get taskEditRepeat => 'दोहराएँ';

  @override
  String get taskEditPriority => 'प्राथमिकता';

  @override
  String get taskEditCategory => 'श्रेणी';

  @override
  String get taskEditCategoryNone => 'कोई नहीं';

  @override
  String get taskEditCategoryWork => 'काम';

  @override
  String get taskEditCategoryPersonal => 'निजी';

  @override
  String get taskEditCategoryStudy => 'पढ़ाई';

  @override
  String get taskEditCategoryOthers => 'अन्य';

  @override
  String get taskEditReminderMinutes => 'मिनट';

  @override
  String get taskEditReminderHours => 'घंटे';

  @override
  String get taskEditReminderDays => 'दिन';

  @override
  String get taskEditReminderWeeks => 'सप्ताह';

  @override
  String get taskEditReminderNone => 'कोई नहीं';

  @override
  String get taskEditRepeatNone => 'कोई नहीं';

  @override
  String get taskEditRepeatDaily => 'रोज़';

  @override
  String get taskEditRepeatWeekly => 'हर सप्ताह';

  @override
  String get taskEditRepeatMonthly => 'हर महीने';

  @override
  String get taskEditRepeatYearly => 'हर साल';

  @override
  String get taskEditRepeatCustom => 'कस्टम…';

  @override
  String get taskEditRuleDaily => 'रोज़';

  @override
  String taskEditRuleEveryNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हर $count दिन',
      one: 'हर दिन',
    );
    return '$_temp0';
  }

  @override
  String get taskEditRuleEveryWeekday => 'हर कार्यदिवस';

  @override
  String taskEditRuleWeeklyOn(String days) {
    return 'हर सप्ताह $days';
  }

  @override
  String taskEditRuleEveryNWeeksOn(int count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हर $count सप्ताह $days',
      one: 'हर सप्ताह $days',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleMonthlyOnNth(String ordinal, String weekday) {
    return 'हर महीने का $ordinal $weekday';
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
      other: 'हर $count महीने का $ordinal $weekday',
      one: 'हर महीने का $ordinal $weekday',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleMonthlyOnDay(int day) {
    return 'हर महीने की $day तारीख';
  }

  @override
  String taskEditRuleEveryNMonthsOnDay(int count, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हर $count महीने की $day तारीख',
      one: 'हर महीने की $day तारीख',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleYearlyOn(String date) {
    return 'हर साल $date';
  }

  @override
  String taskEditRuleEveryNYearsOn(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हर $count साल $date',
      one: 'हर साल $date',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleTimes(int count, String rule) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$rule, $count बार',
      one: '$rule, 1 बार',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleUntil(String rule, String date) {
    return '$rule, $date तक';
  }

  @override
  String get taskEditOrdinal1 => 'पहला';

  @override
  String get taskEditOrdinal2 => 'दूसरा';

  @override
  String get taskEditOrdinal3 => 'तीसरा';

  @override
  String get taskEditOrdinal4 => 'चौथा';

  @override
  String get taskEditOrdinalLast => 'आखिरी';

  @override
  String get taskEditCustomRepeat => 'कस्टम दोहराव';

  @override
  String taskEditEveryNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हर $count सप्ताह',
      one: 'हर सप्ताह',
    );
    return '$_temp0';
  }

  @override
  String taskEditEveryNMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हर $count महीने',
      one: 'हर महीने',
    );
    return '$_temp0';
  }

  @override
  String taskEditEveryNYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हर $count साल',
      one: 'हर साल',
    );
    return '$_temp0';
  }

  @override
  String get taskEditFewer => 'कम करें';

  @override
  String get taskEditMore => 'बढ़ाएँ';

  @override
  String taskEditOnDay(int day) {
    return '$day तारीख को';
  }

  @override
  String taskEditOnNthWeekday(String ordinal, String weekday) {
    return '$ordinal $weekday को';
  }

  @override
  String get taskEditEnds => 'समाप्ति';

  @override
  String get taskEditNever => 'कभी नहीं';

  @override
  String get taskEditOnADate => 'किसी तारीख को';

  @override
  String taskEditOnDate(String date) {
    return '$date को';
  }

  @override
  String taskEditAfterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बार के बाद',
      one: '1 बार के बाद',
    );
    return '$_temp0';
  }

  @override
  String taskEditNextDates(String dates) {
    return 'अगली: $dates';
  }

  @override
  String get taskEditDone => 'हो गया';

  @override
  String get taskEditAiNotSetUp => 'इस बिल्ड में AI अभी सेट नहीं है।';

  @override
  String get taskEditAiTurnedOff => 'AI अभी बंद है। बाद में फिर से कोशिश करें।';

  @override
  String get taskEditAiSuggestionsFailed =>
      'सुझाव नहीं मिल सके। अपना कनेक्शन जाँचें।';

  @override
  String get taskEditTryAgain => 'फिर से कोशिश करें';

  @override
  String get taskEditThinkingOfSteps => 'चरण सोचे जा रहे हैं…';

  @override
  String get taskEditNoNewSteps => 'कोई नया चरण सुझाया नहीं गया।';

  @override
  String taskEditStepsSuggestedFor(String name) {
    return '“$name” के लिए सुझाव। जो नहीं चाहिए, उनका निशान हटाएँ।';
  }

  @override
  String taskEditAddSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चरण जोड़ें',
      one: '1 चरण जोड़ें',
    );
    return '$_temp0';
  }

  @override
  String taskEditStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चरण',
      one: '1 चरण',
    );
    return '$_temp0';
  }

  @override
  String get taskEditCreateFromTemplate => 'टेम्पलेट से बनाएँ';

  @override
  String get taskEditNoTemplates =>
      'अभी कोई टेम्पलेट नहीं है। किसी कार्य को देर तक दबाएँ और “टेम्पलेट के रूप में सेव करें” चुनें।';

  @override
  String get taskEditDeleteTemplate => 'टेम्पलेट हटाएँ';

  @override
  String get taskEditDeleteRepeatingTask => 'दोहराया जाने वाला कार्य हटाएँ';

  @override
  String get taskEditEditRepeatingTask =>
      'दोहराया जाने वाला कार्य संपादित करें';

  @override
  String taskEditRepeatingTaskTitle(String action) {
    return 'दोहराया जाने वाला कार्य: $action';
  }

  @override
  String get taskEditThisOccurrence => 'केवल यह बार';

  @override
  String get taskEditThisAndFollowing => 'यह और आगे के सभी';

  @override
  String get taskEditAllOccurrences => 'सभी बार';

  @override
  String get taskEditDelete => 'हटाएँ';

  @override
  String get taskEditNewCategoryName => 'नई श्रेणी का नाम';

  @override
  String get taskEditAddCategory => 'श्रेणी जोड़ें';

  @override
  String get taskEditHideCategory => 'श्रेणी छिपाएँ';

  @override
  String get taskEditUnhideCategory => 'श्रेणी दिखाएँ';

  @override
  String get taskEditEditCategory => 'श्रेणी संपादित करें';

  @override
  String get taskEditCategoryName => 'श्रेणी का नाम';

  @override
  String get taskEditUnhide => 'दिखाएँ';

  @override
  String get taskEditClose => 'बंद करें';

  @override
  String taskEditFileBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बाइट',
      one: '1 बाइट',
    );
    return '$_temp0';
  }

  @override
  String taskEditPlanOnToday(String name) {
    return '\"$name\" आज के लिए रखा गया';
  }

  @override
  String taskEditPlanMovedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कार्य आज पर ले जाए गए',
      one: '1 कार्य आज पर ले जाया गया',
    );
    return '$_temp0';
  }

  @override
  String taskEditPlanMovedTo(String name, String date) {
    return '\"$name\" $date पर ले जाया गया';
  }

  @override
  String get taskEditPlanNoDate => 'कोई तारीख नहीं';

  @override
  String get taskEditGoodMorning => 'सुप्रभात';

  @override
  String get taskEditGoodAfternoon => 'नमस्कार';

  @override
  String get taskEditGoodEvening => 'शुभ संध्या';

  @override
  String get taskEditPlanSuggested => 'सुझाए गए';

  @override
  String get taskEditPlanSuggestedHint =>
      'जल्द आने वाले या बिना तारीख के कार्य। क्या किसी को आज करें?';

  @override
  String get taskListUpcoming => 'आगामी';

  @override
  String get taskListMissed => 'छूटे हुए';

  @override
  String get taskListPast => 'पिछले';

  @override
  String get taskListNoDate => 'कोई तिथि नहीं';

  @override
  String taskListTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कार्य',
      one: '1 कार्य',
    );
    return '$_temp0';
  }

  @override
  String get taskListEmpty => 'यहाँ कोई कार्य नहीं';

  @override
  String get taskListEmptyHint => 'जोड़ने के लिए + पर टैप करें';

  @override
  String get taskListNoCompletedTasks => 'कोई पूरा किया गया कार्य नहीं';

  @override
  String taskListMoveToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count को आज पर ले जाएँ',
      one: 'आज पर ले जाएँ',
    );
    return '$_temp0';
  }

  @override
  String taskListMovedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कार्य आज पर ले जाए गए',
      one: '1 कार्य आज पर ले जाया गया',
    );
    return '$_temp0';
  }

  @override
  String get taskListHideCompleted => 'पूरे किए गए छिपाएँ';

  @override
  String get taskListShowCompleted => 'पूरे किए गए दिखाएँ';

  @override
  String get taskListUrgentBanner =>
      'ज़रूरी कार्यों पर ध्यान दें — देखने के लिए टैप करें';

  @override
  String taskListSyncing(String percent) {
    return 'सिंक हो रहा है $percent%';
  }

  @override
  String taskListTemplateSaved(String name) {
    return 'टेम्पलेट “$name” सेव हो गया। इस्तेमाल करने के लिए + को देर तक दबाएँ।';
  }

  @override
  String taskListStepsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चरण जोड़े गए',
      one: '1 चरण जोड़ा गया',
    );
    return '$_temp0';
  }

  @override
  String get taskListNoCalendarEventsToday => 'आज कोई कैलेंडर इवेंट नहीं';

  @override
  String get taskListPendingPriorityTasks => 'बाकी प्राथमिकता वाले कार्य';

  @override
  String get taskListHighPriority => 'उच्च प्राथमिकता';

  @override
  String get taskListMediumPriority => 'मध्यम प्राथमिकता';

  @override
  String taskListDue(String date) {
    return 'नियत: $date';
  }

  @override
  String get taskListSyncOffline =>
      'आप ऑफ़लाइन हैं। सेव किए गए कैलेंडर इवेंट दिखाए जा रहे हैं।';

  @override
  String get taskListFix => 'ठीक करें';

  @override
  String get taskListRetry => 'फिर से कोशिश करें';

  @override
  String taskListSyncNeedsPermission(String service) {
    return '$service को अनुमति चाहिए। अनुमति देने के लिए “ठीक करें” पर टैप करें।';
  }

  @override
  String taskListSyncSignInExpired(String service) {
    return '$service साइन-इन की अवधि खत्म हो गई। फिर से साइन इन करने के लिए “ठीक करें” पर टैप करें।';
  }

  @override
  String taskListSyncFailed(String service) {
    return '$service सिंक नहीं हो सका। जानकारी के लिए “ठीक करें” पर टैप करें।';
  }

  @override
  String get taskListTemplateKeeps =>
      'नाम, नोट, श्रेणी, प्राथमिकता, रिमाइंडर और दोहराव रखे जाते हैं।';

  @override
  String taskListTemplateKeepsSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'नाम, नोट, $count चरण, श्रेणी, प्राथमिकता, रिमाइंडर और दोहराव रखे जाते हैं।',
      one:
          'नाम, नोट, 1 चरण, श्रेणी, प्राथमिकता, रिमाइंडर और दोहराव रखे जाते हैं।',
    );
    return '$_temp0';
  }

  @override
  String get taskListYesterday => 'बीता कल';

  @override
  String taskListStarred(String name) {
    return '$name को तारांकित किया गया';
  }

  @override
  String taskListUnstarred(String name) {
    return '$name से तारांकन हटाया गया';
  }

  @override
  String taskListNext(String day) {
    return 'अगला: $day';
  }

  @override
  String taskListMissedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count छूटे',
      one: '1 छूटा',
    );
    return '$_temp0';
  }

  @override
  String taskListStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'लगातार $count',
    );
    return '$_temp0';
  }

  @override
  String get taskListSortAToZ => 'A से Z';

  @override
  String get taskListSortZToA => 'Z से A';

  @override
  String get taskListSortCreatedAsc => 'बनाने की तिथि ↑';

  @override
  String get taskListSortCreatedDesc => 'बनाने की तिथि ↓';

  @override
  String get taskListSortDueAsc => 'नियत तिथि ↑';

  @override
  String get taskListSortDueDesc => 'नियत तिथि ↓';

  @override
  String get taskListSortStarredFirst => 'तारांकित पहले';

  @override
  String get taskListSortNonStarredFirst => 'गैर-तारांकित पहले';

  @override
  String get taskListSortManual => 'मैन्युअल';

  @override
  String get taskListGroupDefault => 'डिफ़ॉल्ट';

  @override
  String get taskListGroupByDay => 'दिन के अनुसार';

  @override
  String get taskListGroupByMonth => 'महीने के अनुसार';

  @override
  String get taskListGroupByYear => 'साल के अनुसार';

  @override
  String get taskListCompleted => 'पूरे हुए';

  @override
  String get taskListPending => 'बाकी';

  @override
  String get taskListFilterDate => 'तिथि:';

  @override
  String get taskListFilterSelectedDates => 'चुनी गई तिथियाँ';

  @override
  String get taskListFilterBefore => 'पहले';

  @override
  String get taskListFilterAfter => 'बाद में';

  @override
  String get taskListFilterSelectDates => 'तिथियाँ चुनें:';

  @override
  String get taskListFilterFeatures => 'विशेषताएँ:';

  @override
  String get taskListFilterApply => 'लागू करें';

  @override
  String taskListFilterBeforeDate(String date) {
    return '$date से पहले';
  }

  @override
  String taskListFilterAfterDate(String date) {
    return '$date के बाद';
  }

  @override
  String get taskListFilteredTasks => 'फ़िल्टर किए गए कार्य';

  @override
  String get taskListNoFiltersApplied => 'कोई फ़िल्टर लागू नहीं';

  @override
  String get taskListNoTasksFound => 'कोई कार्य नहीं मिला';

  @override
  String get taskListTryAdjustingFilters => 'फ़िल्टर बदलकर देखें';

  @override
  String get taskListCalendarEvents => 'कैलेंडर इवेंट';

  @override
  String taskListCalendarEventsCount(int count) {
    return 'कैलेंडर इवेंट ($count)';
  }

  @override
  String get taskListSearchHint => 'खोजें...';

  @override
  String get aiButtonGenerated => 'कार्य सफलतापूर्वक बनाए गए';

  @override
  String get aiButtonNetworkError =>
      'कुछ गलत हो गया। अपना नेटवर्क कनेक्शन जाँचें।';

  @override
  String get settingsTimeZoneAutomatic => 'स्वचालित (फ़ोन का समय क्षेत्र)';

  @override
  String settingsTimeZoneAutoBadge(String zone) {
    return 'स्वतः · $zone';
  }

  @override
  String settingsTimeZoneChanged(String zone) {
    return 'समय अब $zone में दिखाया जा रहा है। रिमाइंडर भी उसी के अनुसार बदल दिए गए।';
  }

  @override
  String get aiAppCheckFailed =>
      'AI इस ऐप को सत्यापित नहीं कर सका। Firebase App Check में इस डिवाइस को पंजीकृत करें, या AI Logic के लिए App Check लागू करना बंद करें।';

  @override
  String get aiQuotaReached =>
      'AI की उपयोग सीमा पूरी हो गई है। बाद में फिर कोशिश करें।';

  @override
  String get aiBusy => 'AI अभी व्यस्त है। एक मिनट में फिर कोशिश करें।';

  @override
  String aiAddDoneQuota(String name) {
    return '“$name” बिना AI के जोड़ा गया (AI की उपयोग सीमा पूरी हो गई)';
  }

  @override
  String aiAddDoneBusy(String name) {
    return '“$name” बिना AI के जोड़ा गया (AI व्यस्त था)';
  }

  @override
  String get aiTimedOut =>
      'AI जवाब देने में बहुत समय ले रहा है। फिर से कोशिश करें।';

  @override
  String get aiAddInBackground => 'AI से जोड़ा जा रहा है… आपको सूचना मिलेगी।';

  @override
  String get notifChannelMessages => 'ऐप संदेश';

  @override
  String get notifChannelMessagesDesc =>
      'पृष्ठभूमि में किए गए काम के परिणाम, जैसे AI से जोड़ना';
}
