// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'ToDo';

  @override
  String get addTask => 'タスクを追加';

  @override
  String get newTask => '新しいタスク';

  @override
  String get today => '今日';

  @override
  String get todaysPlan => '今日の予定';

  @override
  String get settings => '設定';

  @override
  String get recentlyDeleted => '最近削除した項目';

  @override
  String get importIcs => 'インポート (.ics)';

  @override
  String get rateApp => 'アプリを評価';

  @override
  String get shareApp => '友達に共有';

  @override
  String get contactSupport => 'サポートに問い合わせる';

  @override
  String get signIn => 'サインイン';

  @override
  String get tapToSignIn => 'タップしてサインイン';

  @override
  String get navCalendar => 'カレンダー';

  @override
  String get navTasks => 'タスク';

  @override
  String get navStatistics => '統計';

  @override
  String get viewOptions => '表示オプション';

  @override
  String get taskDeleted => 'タスクを削除しました';

  @override
  String get undo => '元に戻す';

  @override
  String taskMarkedDone(String name) {
    return '「$name」を完了にしました';
  }

  @override
  String get hide => '非表示';

  @override
  String get noTasks => 'タスクはありません';

  @override
  String get newTaskFromTemplate => 'テンプレートから新規タスク';

  @override
  String addedFromTemplate(String name) {
    return 'テンプレートから「$name」を追加しました';
  }

  @override
  String get calendarSynced => 'カレンダーを同期しました';

  @override
  String get saveAsTemplate => 'テンプレートとして保存';

  @override
  String get templateName => 'テンプレート名';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String moveTask(String name) {
    return '「$name」を移動';
  }

  @override
  String get pickDate => '日付を選択…';

  @override
  String get nothingPlanned => '予定はありません。よい一日を！';

  @override
  String get allToToday => 'すべて今日へ';

  @override
  String get doToday => '今日やる';

  @override
  String get move => '移動';

  @override
  String get sortBy => '並べ替え';

  @override
  String get groupBy => 'グループ化';

  @override
  String get filterTasks => 'タスクを絞り込む';

  @override
  String get manageCategories => 'カテゴリを管理';

  @override
  String get savedTimetables => '保存した時間割';

  @override
  String get syncWithCalendar => 'カレンダーと同期';

  @override
  String get sectionGeneral => '一般';

  @override
  String get sectionPreferences => '環境設定';

  @override
  String get sectionDataPrivacy => 'データとプライバシー';

  @override
  String get sectionAbout => 'このアプリについて';

  @override
  String get notificationsReminders => '通知とリマインダー';

  @override
  String get notificationsRemindersSub => 'アラート、着信音、リマインダー';

  @override
  String get theme => 'テーマ';

  @override
  String get themeSub => '外観と色';

  @override
  String get syncCalendar => 'カレンダー同期';

  @override
  String get syncCalendarSub => 'カレンダーを接続';

  @override
  String get oneWayCalendars => '一方向カレンダー';

  @override
  String get oneWayCalendarsSub => 'カレンダーへ、またはカレンダーからタスクをコピー';

  @override
  String get syncStatus => '同期の状態';

  @override
  String get syncStatusSub => '最終同期、問題、競合';

  @override
  String get widget => 'ウィジェット';

  @override
  String get widgetSub => 'ホーム画面ウィジェットの設定';

  @override
  String get dateTime => '日付と時刻';

  @override
  String get dateTimeSub => '表示形式、タイムゾーン、週の始まり';

  @override
  String get completionTone => '完了時のサウンド';

  @override
  String get completionToneSub => 'タスク完了時に音を鳴らす';

  @override
  String get completionAnimation => '完了時のアニメーション';

  @override
  String get completionAnimationSub => '紙吹雪を表示する';

  @override
  String get defaultCategory => 'デフォルトのカテゴリ';

  @override
  String get defaultCategorySub => '新しいタスク用';

  @override
  String get removePastTasks => '過去のタスクを削除';

  @override
  String get removePastTasksSub => '古い過去のタスクは自動的に削除されます';

  @override
  String get language => '言語';

  @override
  String get exportTasks => 'タスクをエクスポート';

  @override
  String get exportTasksSub => 'スプレッドシート用は CSV、カレンダー用は ICS';

  @override
  String get appLock => 'アプリのロック';

  @override
  String get appLockSub => '指紋・顔認証・画面ロックで開く';

  @override
  String get about => 'このアプリについて';

  @override
  String get widgetAppearance => 'ウィジェットの外観';

  @override
  String get widgetStyle => 'ウィジェットのスタイル';

  @override
  String get widgetContent => 'ウィジェットの内容';

  @override
  String get showCompletedTasks => '完了したタスクを表示';

  @override
  String get priorityTasksOnly => '優先タスクのみ表示';

  @override
  String get priorityTasksOnlySub => '優先度「低」のタスクを隠します';

  @override
  String get numberOfTasks => 'タスクの数';

  @override
  String get tasksToShow => '表示するタスク';

  @override
  String get addToHomeScreen => 'ホーム画面に追加';

  @override
  String get todayWidget => '今日のウィジェット';

  @override
  String get todayWidgetSub => 'チェックボックス付きの今日のタスク';

  @override
  String get quickAddWidget => 'AI 追加ウィジェット';

  @override
  String get quickAddWidgetSub => 'テキストをコピーしてタップすると、AI がタスクにします';

  @override
  String get widgetPinUnsupported =>
      'お使いのランチャーはアプリからウィジェットを追加できません。ホーム画面を長押しして「ウィジェット」を選んでください。';

  @override
  String get widgetResizeHint =>
      'ウィジェットのサイズを変えるには、ホーム画面で長押ししてください。高さが低いと表示する行が減り、幅が狭いと時刻が隠れます。';

  @override
  String get styleCompact => 'コンパクト';

  @override
  String get styleExpanded => '拡大';

  @override
  String get styleMinimal => 'ミニマル';

  @override
  String widgetLeft(String count) {
    return '残り $count 件';
  }

  @override
  String widgetHiddenLow(String count) {
    return '優先度低 $count 件を非表示';
  }

  @override
  String get widgetNothingDue => '今日の予定はありません';

  @override
  String get widgetAllDone => 'すべて完了！';

  @override
  String get widgetOverdue => '期限切れ';

  @override
  String get a11yMarkDone => '完了にする';

  @override
  String get a11yMarkNotDone => '未完了にする';

  @override
  String a11yTaskDone(String name) {
    return '$name、完了';
  }

  @override
  String a11yTaskOpen(String name) {
    return '$name、未完了';
  }

  @override
  String get a11yMoreOptions => 'その他のオプション';

  @override
  String get a11yStarred => 'スター付き';

  @override
  String get a11yOpenMenu => 'メニューを開く';

  @override
  String get a11yRepeats => '繰り返し';

  @override
  String get priorityHigh => '高';

  @override
  String get priorityMedium => '中';

  @override
  String get priorityLow => '低';

  @override
  String get tabAll => 'すべて';

  @override
  String get star => 'スターを付ける';

  @override
  String get unstar => 'スターを外す';

  @override
  String get edit => '編集';

  @override
  String get splitIntoSteps => 'ステップに分ける';

  @override
  String get addTaskButton => 'タスクを追加';

  @override
  String get saveChanges => '変更を保存';

  @override
  String get tomorrow => '明日';

  @override
  String get inTwoDays => '2 日後';

  @override
  String get nextWeek => '来週';

  @override
  String get stickyNotes => '付箋';

  @override
  String get newStickyNote => '新しい付箋';

  @override
  String get stickyNotesButton => '付箋（タップで新しいメモ、長押しですべてのメモ）';

  @override
  String get noStickyNotes => '付箋はまだありません';

  @override
  String get noStickyNotesHint => '何でも書き留めましょう。左右にスワイプするとメモを切り替えられます。';

  @override
  String get newNote => '新しいメモ';

  @override
  String get noteHint => 'ここに書く…';

  @override
  String get pinToTasks => 'タスク一覧に固定';

  @override
  String get unpinFromTasks => 'タスク一覧から外す';

  @override
  String get notePinned => 'タスク一覧に固定しました';

  @override
  String get noteUnpinned => 'タスク一覧から外しました';

  @override
  String get deleteNote => 'メモを削除';

  @override
  String get noteDeleted => 'メモを削除しました';

  @override
  String noteCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String get pinnedNotes => '固定したメモ';

  @override
  String openNote(String title) {
    return 'メモを開く: $title';
  }

  @override
  String get aiAddLabel => 'AI 追加';

  @override
  String aiAddWorking(String text) {
    return '「$text」を追加中…';
  }

  @override
  String aiAddDone(String name) {
    return '「$name」を追加しました';
  }

  @override
  String aiAddDoneWithoutAi(String name) {
    return '「$name」を追加しました（AI が使えないため、AI なしで読み取りました）';
  }

  @override
  String get aiAddNothingCopied =>
      'コピーされたテキストがありません。テキストをコピーしてから「AI 追加」をタップしてください。';

  @override
  String get screensStatsTitle => '生産性';

  @override
  String get screensStatsNoInsight => 'タスクを追加して完了していくと、生産性の分析が表示されます。';

  @override
  String screensStatsBestDay(String day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のタスク',
    );
    return '最も生産的な曜日は$dayで、$_temp0を完了しました。優先度の高いタスクはその日に予定すると効果的です。';
  }

  @override
  String get screensStatsStartAdding => 'タスクを追加して進捗を記録しましょう！';

  @override
  String get screensStatsMotivation80 => '素晴らしい！絶好調です。この調子で！';

  @override
  String get screensStatsMotivation60 => 'よくできています！この調子で頑張りましょう。';

  @override
  String get screensStatsMotivation40 => '順調です！目標達成まであと少し頑張りましょう。';

  @override
  String get screensStatsMotivationLow => '集中しましょう！まずは優先度の高いタスクから。';

  @override
  String get screensStatsNotAvailable => '—';

  @override
  String get screensStatsCompletedBadge => '完了';

  @override
  String get screensStatsCompletedInPast => '過去に完了';

  @override
  String get screensStatsMissedInPast => '過去に未完了';

  @override
  String get screensStatsPerformanceInsight => 'パフォーマンス分析';

  @override
  String get screensStatsMissedTasks => '未完了のタスク';

  @override
  String get screensStatsPendingTasks => '未完了の予定タスク';

  @override
  String get screensStatsPendingByPriority => '優先度別の予定タスク';

  @override
  String get screensStatsWeeklyProgress => '週間の進捗';

  @override
  String get screensStatsPendingByCategory => 'カテゴリ別の予定タスク';

  @override
  String get screensStatsNoPending => '予定のタスクはありません';

  @override
  String screensStatsPendingTotal(int count) {
    return '予定のタスク：$count';
  }

  @override
  String screensStatsMissedTotal(int count) {
    return '未完了のタスク：$count';
  }

  @override
  String screensBinRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のタスクを復元しました。',
    );
    return '$_temp0';
  }

  @override
  String get screensBinDeleteForeverTitle => '完全に削除しますか？';

  @override
  String screensBinDeleteForeverBody(String name) {
    return '「$name」は完全に削除されます。元に戻すことはできません。';
  }

  @override
  String get screensBinDelete => '削除';

  @override
  String get screensBinEmptyTitle => '「最近削除した項目」を空にしますか？';

  @override
  String screensBinEmptyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のタスクが完全に削除されます。',
    );
    return '$_temp0元に戻すことはできません。';
  }

  @override
  String get screensBinEmpty => '空にする';

  @override
  String get screensAgoJustNow => 'たった今';

  @override
  String screensAgoMinutes(int count) {
    return '$count 分前';
  }

  @override
  String screensAgoHours(int count) {
    return '$count 時間前';
  }

  @override
  String get screensAgoYesterday => '昨日';

  @override
  String screensAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 日前',
    );
    return '$_temp0';
  }

  @override
  String get screensNoDate => '日付なし';

  @override
  String get screensBinRestoreAll => 'すべて復元';

  @override
  String get screensBinNothingHere => '何もありません';

  @override
  String screensBinEmptyHint(int days) {
    return 'ここや同期したカレンダーで削除したタスクは、$days 日間ここに保管されます。';
  }

  @override
  String screensBinRemovedAfter(int days) {
    return 'タスクは $days 日後に完全に削除されます。';
  }

  @override
  String screensBinEntryMeta(String source, String ago, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '残り $days 日',
    );
    return '$source（$ago）· $_temp0';
  }

  @override
  String get screensBinRestore => '復元';

  @override
  String get screensBinDeleteForever => '完全に削除';

  @override
  String get screensDeletedInGoogle => 'Google カレンダーで削除';

  @override
  String get screensDeletedInOutlook => 'Outlook で削除';

  @override
  String get screensDeletedInPhone => 'スマホのカレンダーで削除';

  @override
  String get screensDeletedInApp => 'アプリで削除';

  @override
  String get screensIcsTitle => '.ics からタスクをインポート';

  @override
  String get screensIcsNoTasksFound => 'タスクが見つかりません';

  @override
  String get screensIcsNoTasksYet => 'まだタスクはありません';

  @override
  String get screensIcsFileHasNoTasks => '選択した .ics ファイルにタスクがありません。';

  @override
  String get screensIcsSelectHint =>
      'カレンダーから書き出した .ics ファイルを選ぶと、タスクをインポートできます。';

  @override
  String get screensIcsChooseAnother => '別のファイルを選択';

  @override
  String get screensIcsSelectFile => '.ics ファイルを選択';

  @override
  String screensIcsTasksFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のタスクが見つかりました',
    );
    return '$_temp0';
  }

  @override
  String get screensIcsMarkAs => 'これらのタスクの設定';

  @override
  String get screensIcsStarTasks => 'スターを付ける';

  @override
  String get screensIcsCategory => 'タスクのカテゴリ';

  @override
  String get screensIcsRemindBefore => '事前に通知';

  @override
  String get screensIcsRepeat => '繰り返し';

  @override
  String get screensIcsPriority => 'タスクの優先度';

  @override
  String get screensIcsImport => 'タスクにインポート';

  @override
  String screensIcsDue(String date) {
    return '期限：$date';
  }

  @override
  String get screensIcsUntitledEvent => '無題の予定';

  @override
  String screensIcsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のタスクをインポートしました！',
    );
    return '$_temp0';
  }

  @override
  String get screensCalendarMonth => '月';

  @override
  String get screensCalendarWeek => '週';

  @override
  String get screensFilesSortBy => '並べ替え';

  @override
  String get screensFilesView => '表示';

  @override
  String get screensFilesListView => 'リスト表示';

  @override
  String get screensFilesTilesView => 'タイル表示';

  @override
  String screensFileBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count バイト',
    );
    return '$_temp0';
  }

  @override
  String get screensFileRenamed => 'ファイル名を変更しました';

  @override
  String get screensFileDeleted => 'ファイルを削除しました';

  @override
  String get screensFileShare => '共有';

  @override
  String get screensFileRename => '名前を変更';

  @override
  String get screensFileDelete => '削除';

  @override
  String get screensFileRenameTitle => 'ファイル名を変更';

  @override
  String get screensFileNewName => '新しいファイル名';

  @override
  String get screensFileShareText => 'このファイルを見てください！';

  @override
  String get screensFilesSelectTitle => '時間割ファイルを選択';

  @override
  String screensFilesSupportedTypes(String types) {
    return '対応ファイル形式：$types';
  }

  @override
  String get screensFilesAdd => 'ファイルを追加';

  @override
  String screensFilesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のファイルを選択中',
    );
    return '$_temp0';
  }

  @override
  String get screensFilesDone => '完了';

  @override
  String get screensBackupDamaged => 'バックアップファイルが壊れています。';

  @override
  String get screensBackupNotBackup => 'これは To-Do のバックアップファイルではありません。';

  @override
  String get screensBackupTooNew =>
      'このバックアップは新しいバージョンのアプリで作成されています。先にアプリを更新してください。';

  @override
  String get screensCleanupNever => '削除しない';

  @override
  String screensCleanupKeepLatest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最新の $count 件を残す',
    );
    return '$_temp0';
  }

  @override
  String get screensNotifTaskReminder => 'タスクのリマインダー';

  @override
  String get screensNotifActionDone => '完了';

  @override
  String get screensNotifActionSnooze => '10 分後に再通知';

  @override
  String get screensNotifRationale => '時間どおりにお知らせするには、通知を送信する許可が必要です。';

  @override
  String get screensNotifRationaleTask =>
      'このタスクを時間どおりにお知らせするには、通知を送信する許可が必要です。';

  @override
  String get screensNotifDenied => '通知の許可が拒否されました。設定で有効にしてください。';

  @override
  String get screensNotifEnableTitle => '通知を有効にしますか？';

  @override
  String get screensNotifNotNow => '後で';

  @override
  String get screensNotifContinue => '続ける';

  @override
  String get screensNotifChannelHigh => '優先度「高」のタスク通知';

  @override
  String get screensNotifChannelHighDesc => '優先度「高」のタスクの通知';

  @override
  String get screensNotifChannelMedium => '優先度「中」のタスク通知';

  @override
  String get screensNotifChannelMediumDesc => '優先度「中」のタスクの通知';

  @override
  String get screensNotifChannelLow => '優先度「低」のタスク通知';

  @override
  String get screensNotifChannelLowDesc => '優先度「低」のタスクの通知';

  @override
  String get screensNotifChannelDefault => 'タスクの通知';

  @override
  String get screensNotifChannelDefaultDesc => 'タスクの通知';

  @override
  String get screensNotifMorningTitle => 'おはようございます！';

  @override
  String get screensNotifMorningBody => '今日の予定です。タップしてタスクを確認しましょう。';

  @override
  String get screensNotifEveningTitle => '夜の振り返り';

  @override
  String get screensNotifEveningBody => '今日はどうでしたか？タップして完了したことを振り返りましょう。';

  @override
  String get screensNotifOverviewTitle => '今日のタスク一覧';

  @override
  String get screensNotifOverviewBody => '今日のタスクをまとめて確認できます。';

  @override
  String get settingsGuestUser => 'ゲストユーザー';

  @override
  String get settingsGoogleAccount => 'Google アカウント';

  @override
  String get settingsLocalAccount => 'ローカルアカウント';

  @override
  String get settingsBadgeSignedIn => 'サインイン済み';

  @override
  String get settingsBadgeLocal => 'ローカル';

  @override
  String get settingsManageAccount => 'アカウントを管理';

  @override
  String settingsVersionFooter(String version, String build) {
    return 'TaskFlow v$version · ビルド $build';
  }

  @override
  String get settingsThemeLight => 'ライト';

  @override
  String get settingsThemeDark => 'ダーク';

  @override
  String get settingsPastNever => 'しない';

  @override
  String settingsPastLatest(int count) {
    return '最新 $count 件';
  }

  @override
  String get settingsPastOptionNever => '削除しない';

  @override
  String settingsPastOptionKeep(int count) {
    return '最新の $count 件のタスクを残す';
  }

  @override
  String settingsBinKeptDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '削除したタスクは $count 日間保存されます',
    );
    return '$_temp0';
  }

  @override
  String get settingsAppLockNoScreenLock => '先にこのスマートフォンで画面ロックか指紋を設定してください。';

  @override
  String get settingsAppLockConfirmOn => 'アプリのロックをオンにするには確認してください';

  @override
  String get settingsAppLockConfirmOff => 'アプリのロックをオフにするには確認してください';

  @override
  String get settingsUnlockPrompt => 'タスクのロックを解除';

  @override
  String get settingsLockedTitle => 'タスクはロックされています';

  @override
  String get settingsLockedBody => '指紋・顔認証・画面ロックでアプリを開いてください。';

  @override
  String get settingsUnlock => 'ロック解除';

  @override
  String get settingsExportCsvTitle => 'スプレッドシート (CSV)';

  @override
  String get settingsExportCsvSub => 'すべてのタスク（Excel や Google スプレッドシート用）';

  @override
  String get settingsExportIcsTitle => 'カレンダー (ICS)';

  @override
  String get settingsExportIcsSub => '日付のあるタスク（どのカレンダーアプリでも可）';

  @override
  String get settingsExportNoTasks => 'エクスポートするタスクがありません。';

  @override
  String settingsExportSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のタスクをエクスポートしました。日付のない $skipped 件は含まれていません。',
    );
    return '$_temp0';
  }

  @override
  String settingsExportFailed(String error) {
    return 'エクスポートできませんでした: $error';
  }

  @override
  String settingsRemovePastTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '過去のタスク $count 件を削除しますか？',
    );
    return '$_temp0';
  }

  @override
  String settingsRemovePastBody(int count, int keep) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '最新の過去のタスク $keep 件だけが残ります。古い $count 件は今すぐ削除され、元に戻せません。',
    );
    return '$_temp0';
  }

  @override
  String get settingsRemove => '削除';

  @override
  String settingsRemovedPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '過去のタスクを $count 件削除しました',
    );
    return '$_temp0';
  }

  @override
  String get settingsSearch => '検索';

  @override
  String get settingsNotifPermissionRationale => '毎日のまとめを送るには、通知を送信する許可が必要です。';

  @override
  String get settingsNotificationsTitle => '通知';

  @override
  String get settingsReminderDefaults => 'リマインダーの既定値';

  @override
  String get settingsReminderDefaultTime => 'タスクのリマインダー既定時間';

  @override
  String get settingsReminderDefaultType => 'タスクのリマインダー既定の種類';

  @override
  String get settingsReminderType => 'リマインダーの種類';

  @override
  String get settingsReminderNone => 'リマインダーなし';

  @override
  String get settingsReminderMinutes => '分';

  @override
  String get settingsReminderHours => '時間';

  @override
  String get settingsReminderDays => '日';

  @override
  String get settingsReminderWeeks => '週';

  @override
  String get settingsSounds => 'サウンド';

  @override
  String get settingsNotifRingtone => '既定の通知音';

  @override
  String get settingsAlarmRingtone => '既定のアラーム音';

  @override
  String get settingsDefaultNotificationTone => '既定の通知';

  @override
  String get settingsDefaultAlarmTone => '既定のアラーム';

  @override
  String get settingsBehavior => '動作';

  @override
  String get settingsLockScreenReminder => 'ロック画面のタスクリマインダー';

  @override
  String get settingsLockScreenReminderSub => 'ロック画面に表示';

  @override
  String get settingsQuickAddNotif => '通知バーからタスクを追加';

  @override
  String get settingsQuickAddNotifSub => 'プルダウンからすばやく追加';

  @override
  String get settingsTaskOverview => 'タスクの概要';

  @override
  String get settingsTaskOverviewSub => '毎日のまとめ通知';

  @override
  String get settingsMorningPlan => '朝のプラン';

  @override
  String get settingsMorningPlanSub => '毎朝のブリーフィング';

  @override
  String get settingsEveningReview => '夜の振り返り';

  @override
  String get settingsEveningReviewSub => '1 日の終わりのまとめ';

  @override
  String get settingsAppearance => '外観';

  @override
  String get settingsAccentColor => 'アクセントカラー';

  @override
  String get settingsAccentColorHint => 'ボタン、ハイライト、スイッチ、グラフに使われます。';

  @override
  String get settingsDateTimePrefs => '日付と時刻の設定';

  @override
  String get settingsFirstDayOfWeek => '週の始まり';

  @override
  String get settingsSystemDefault => 'システムの既定';

  @override
  String get settingsTimeFormat => '時刻の形式';

  @override
  String get settingsTime12h => '12 時間制';

  @override
  String get settingsTime24h => '24 時間制';

  @override
  String get settingsDateFormat => '日付の形式';

  @override
  String get settingsDefaultDueDate => '既定の期限';

  @override
  String get settingsNoDefault => '既定なし';

  @override
  String get settingsTimeZone => 'タイムゾーン';

  @override
  String get settingsAccountTitle => 'アカウント';

  @override
  String get settingsAccountSynced => 'アカウントは同期済み';

  @override
  String get settingsChangePassword => 'パスワードを変更';

  @override
  String get settingsChangePasswordSoon => 'パスワード変更は近日対応予定です';

  @override
  String get settingsManageDevices => 'デバイスを管理';

  @override
  String get settingsManageDevicesSoon => 'デバイス管理は近日対応予定です';

  @override
  String get settingsSignOut => 'サインアウト';

  @override
  String get settingsResetAppData => 'アプリのデータをリセット';

  @override
  String get settingsResetTitle => 'アプリのデータをリセットしますか？';

  @override
  String get settingsResetBody => 'すべてのタスクとカレンダーのデータが完全に削除されます。元に戻すことはできません。';

  @override
  String get settingsReset => 'リセット';

  @override
  String settingsAboutVersion(String version, String build) {
    return 'バージョン $version（ビルド $build）';
  }

  @override
  String get settingsFaq => 'よくある質問';

  @override
  String get settingsOpeningFaq => 'よくある質問を開いています…';

  @override
  String get settingsFeedback => 'フィードバック';

  @override
  String get settingsOpeningFeedback => 'フィードバックフォームを開いています…';

  @override
  String get settingsShareApp => 'アプリを共有';

  @override
  String get settingsShareLinkCopied => '共有リンクをコピーしました！';

  @override
  String get settingsFollowUs => 'フォローする';

  @override
  String get settingsOpeningSocial => 'SNS ページを開いています…';

  @override
  String get settingsPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get settingsOpeningPrivacy => 'プライバシーポリシーを開いています…';

  @override
  String get settingsMadeWith => 'TaskFlow チームが ♥ を込めて制作';

  @override
  String get settingsCopyright => '© 2025 TaskFlow Inc. All rights reserved.';

  @override
  String get syncProviderGoogleCalendar => 'Google カレンダー';

  @override
  String get syncProviderOutlookCalendar => 'Outlook カレンダー';

  @override
  String get syncProviderGoogleDrive => 'Google Drive';

  @override
  String get syncProviderDeviceCalendar => '端末のカレンダー';

  @override
  String get syncDeviceCalendarPermissionNeeded =>
      '端末のカレンダーを使うにはカレンダーへのアクセス許可が必要です。';

  @override
  String get syncCalendarFallbackName => 'カレンダー';

  @override
  String syncCouldNotOpen(String name) {
    return '$name を開けませんでした。';
  }

  @override
  String syncNoOtherCalendars(String name) {
    return '$name にほかのカレンダーが見つかりません。';
  }

  @override
  String syncCouldNotReachRetryLater(String name) {
    return '$name に接続できませんでした。次回の同期で再試行します。';
  }

  @override
  String syncOneWayUpResult(String name, int created, int updated) {
    return '$name: $created 件追加、$updated 件更新';
  }

  @override
  String syncOneWayDownResult(String name, int created, int updated) {
    return '$name: タスク $created 件追加、$updated 件更新';
  }

  @override
  String syncOneWayStopTitle(String name) {
    return '$name の使用をやめますか？';
  }

  @override
  String get syncOneWayStopUpBody => 'タスクはこのカレンダーにコピーされなくなります。すでにある予定は残ります。';

  @override
  String get syncOneWayStopDownBody =>
      'このカレンダーの予定はアプリにコピーされなくなります。コピー済みのタスクは残ります。';

  @override
  String get syncStop => '停止';

  @override
  String get syncOneWayIntro =>
      'タスクを一方向にだけコピーします。カレンダー同期とは別の機能で、TodApp カレンダー以外のどのカレンダーでも使えます。';

  @override
  String get syncOneWayUpTitle => 'アプリ → カレンダー';

  @override
  String get syncOneWayDownTitle => 'カレンダー → アプリ';

  @override
  String get syncOneWayUpSubtitle =>
      'すべてのタスクがカレンダーにコピーされます。カレンダー側での変更は上書きされ、アプリには反映されません。そのカレンダーにある自分の予定はそのままです。';

  @override
  String get syncOneWayDownSubtitle =>
      'すべての予定がタスクになり、カレンダー側での変更もタスクに反映されます。アプリがカレンダーに書き込むことはありません。同じサービスのほかのカレンダーには、すでに表示されているためコピーされません。';

  @override
  String get syncAddCalendar => 'カレンダーを追加';

  @override
  String get syncNoneYet => 'まだありません';

  @override
  String get syncOneWayDownHint => '選んだカレンダーの予定がアプリのタスクになります。';

  @override
  String get syncOneWayUpHint => 'すべてのタスクが選んだカレンダーにコピーされます。';

  @override
  String get syncOneWayNowUp => '現在: アプリ → カレンダー（置き換えられます）';

  @override
  String get syncOneWayNowDown => '現在: カレンダー → アプリ（置き換えられます）';

  @override
  String get syncNoWritableCalendars => '書き込めるカレンダーがありません。';

  @override
  String get syncAdd => '追加';

  @override
  String get syncPermissionGoogleCalendar => 'カレンダーの表示と予定の追加・変更';

  @override
  String get syncPermissionGoogleDrive => 'バックアップファイルの保存と復元';

  @override
  String get syncPermissionOutlookCalendar => 'カレンダーの読み取りと変更';

  @override
  String syncProblemCancelled(String service) {
    return '$service へのサインインがキャンセルされました。';
  }

  @override
  String get syncProblemWhatToDo => '対処方法';

  @override
  String syncProblemDetails(String detail) {
    return '詳細: $detail';
  }

  @override
  String get syncClose => '閉じる';

  @override
  String get syncSignInAgain => 'もう一度サインイン';

  @override
  String get syncTryAgain => '再試行';

  @override
  String syncSignedInAgain(String service) {
    return '$service に再度サインインしました。';
  }

  @override
  String syncCouldNotSignIn(String service) {
    return '$service にサインインできませんでした。接続を確認して、もう一度お試しください。';
  }

  @override
  String get syncProblemAllowButton => '許可';

  @override
  String get syncProblemAcceptButton => '承諾';

  @override
  String syncProblemPermissionTitle(String service) {
    return '$service の許可が必要です';
  }

  @override
  String syncProblemPermissionBody(String account, String permission) {
    return 'サインインしていますが、$account がこのアプリに「$permission」を許可していません。許可の画面をスキップした場合、チェックを外したままにした場合、またはアプリが新しい許可を求めている場合に起こります。';
  }

  @override
  String get syncProblemStepSignInAgain => '「もう一度サインイン」をタップして、アカウントを選びます。';

  @override
  String syncProblemStepKeepPermissions(String account, String button) {
    return '$account の画面で、すべての許可にチェックを入れたまま「$button」をタップします。';
  }

  @override
  String get syncProblemStepTasksStay => 'この操作中もタスクはこの端末に残ります。';

  @override
  String syncProblemExpiredTitle(String service) {
    return '$service にもう一度サインインしてください';
  }

  @override
  String syncProblemExpiredBody(String account) {
    return '保存されたサインインは使えなくなりました。長期間使っていない場合、パスワードを変更した場合、または $account アカウントでアクセスが削除された場合に起こります。';
  }

  @override
  String syncProblemStepApprove(String account) {
    return '$account の画面で許可を承認します。';
  }

  @override
  String get syncProblemStepTasksEventsStay => 'タスクと保存済みの予定はこの端末に残ります。';

  @override
  String get syncProblemOfflineTitle => 'インターネットに接続されていません';

  @override
  String syncProblemOfflineBody(String service) {
    return 'アプリが $service に接続できませんでした。データは失われていません。保存済みの予定は引き続き表示されます。';
  }

  @override
  String get syncProblemStepCheckConnection =>
      'Wi-Fi またはモバイルデータがオンになっているか確認します。';

  @override
  String get syncProblemStepTryAgain => '「再試行」をタップします。';

  @override
  String syncProblemOtherTitle(String service) {
    return '$service から想定外の応答がありました';
  }

  @override
  String get syncProblemOtherBody => 'アプリが特定できない問題が発生しました。タスクは無事です。';

  @override
  String syncProblemStepSignOutSupport(String account) {
    return '繰り返し起こる場合は、アプリで $account からサインアウトしてもう一度サインインし、下の詳細をサポートに送ってください。';
  }

  @override
  String get syncStatusTwoWaySubtitle => '双方向同期 · TodApp カレンダー';

  @override
  String syncStatusSyncedSummary(int app, int calendars) {
    return '同期しました。アプリで $app 件、カレンダーで $calendars 件の変更。';
  }

  @override
  String syncStatusSyncedWithProblems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '同期しましたが、$count 件の問題があります。',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusAllowCalendarAccess =>
      'Android の設定で、このアプリにカレンダーへのアクセスを許可してください。';

  @override
  String get syncAgoNever => 'なし';

  @override
  String get syncAgoJustNow => 'たった今';

  @override
  String syncAgoMinutes(int count) {
    return '$count 分前';
  }

  @override
  String syncAgoHours(int count) {
    return '$count 時間前';
  }

  @override
  String syncAgoDays(int count) {
    return '$count 日前';
  }

  @override
  String get syncStatusErrorSignedOut => 'サインアウトしています。もう一度サインインしてください';

  @override
  String get syncStatusErrorPermission => '許可が必要です';

  @override
  String get syncStatusErrorCancelled => 'サインインがキャンセルされました';

  @override
  String get syncStatusErrorOther => '問題が発生しました';

  @override
  String get syncStatusTitle => '同期の状態';

  @override
  String get syncSyncing => '同期中…';

  @override
  String get syncNow => '今すぐ同期';

  @override
  String get syncStatusCalendars => 'カレンダー';

  @override
  String get syncStatusNoCalendars =>
      '同期中のカレンダーはありません。設定でカレンダー同期をオンにするか、一方向カレンダーを追加してください。';

  @override
  String syncStatusLastOk(String when) {
    return '最後に同期に成功: $when';
  }

  @override
  String get syncStatusBackgroundSync => 'バックグラウンド同期';

  @override
  String get syncStatusBackgroundTitle => 'アプリを閉じている間も同期';

  @override
  String get syncStatusBackgroundSubtitle =>
      'オンライン時に約 1 時間ごと。アプリを開く必要があるサインインは、アプリを開いたときに再試行します。';

  @override
  String get syncStatusConflicts => '競合';

  @override
  String get syncClear => 'クリア';

  @override
  String get syncStatusConflictsHelp =>
      'アプリとカレンダーで同時にタスクが変更された場合は、新しい方の変更を残しました。おかしな点があれば確認してください。';

  @override
  String get syncStatusNoConflicts => '競合はありません。';

  @override
  String get syncFix => '修正';

  @override
  String get syncCalendarSyncTitle => 'カレンダー同期';

  @override
  String get syncSelectMethod => '同期方法を選択';

  @override
  String get syncCalendarSyncIntro =>
      'タスクをカレンダーに接続すると、予定として表示されます。複数のサービスを有効にできます。';

  @override
  String get syncNotSyncedYet => 'まだ同期していません';

  @override
  String syncLastSynced(String when) {
    return '最終同期: $when';
  }

  @override
  String get syncNoCalendarsSelected => 'カレンダーが選択されていません';

  @override
  String syncCalendarsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のカレンダーを同期対象に選択しました',
    );
    return '$_temp0';
  }

  @override
  String get syncImportEventsTitle => '予定をインポート';

  @override
  String get syncImportEventsDescription =>
      'これらのカレンダーの予定を、編集できるタスクとしてタスクリストにコピーします。';

  @override
  String get syncImportAction => 'インポート';

  @override
  String get syncViewOnlyTitle => '表示のみの予定';

  @override
  String get syncViewOnlyDescription => 'これらのカレンダーの予定を、インポートせずにタスクリストに表示します。';

  @override
  String get syncShowEventsAction => '予定を表示';

  @override
  String get syncGooglePageTitle => 'Google カレンダーを同期';

  @override
  String get syncOutlookPageTitle => 'Outlook カレンダーを同期';

  @override
  String get syncDevicePageTitle => '端末のカレンダーを同期';

  @override
  String syncConnectedAs(String account) {
    return '$account として接続中';
  }

  @override
  String get syncUnnamedCalendar => '名前のないカレンダー';

  @override
  String get syncUnknownAccount => '不明なアカウント';

  @override
  String get syncOnThisDevice => 'この端末';

  @override
  String get syncDeviceCalendarInSentence => '端末のカレンダー';

  @override
  String get syncNoCalendarsFound => 'カレンダーが見つかりません';

  @override
  String get syncTasksTitle => 'タスクを同期';

  @override
  String syncTasksDescription(String calendar) {
    return 'タスクリストと $calendar を常に同じ内容に保ちます。';
  }

  @override
  String get syncTasksToCalendar => 'タスクをカレンダーに同期';

  @override
  String get syncTasksToCalendarHelp =>
      '同期には新しいカレンダー「TodApp」を使います。同期されるのは今後のタスクだけで、過去のタスクは同期されません。';

  @override
  String get syncCalendarAccessBlockedTitle => 'カレンダーへのアクセスがブロックされています';

  @override
  String get syncCalendarAccessBlockedBody =>
      'カレンダーへのアクセスが拒否されました。タスクを同期するには、設定で有効にしてください。';

  @override
  String get syncNotNow => '後で';

  @override
  String get syncOpenSettings => '設定を開く';

  @override
  String get syncCalendarAccessRequiredTitle => 'カレンダーへのアクセスが必要です';

  @override
  String get syncCalendarAccessRequiredBody =>
      'タスクを端末のカレンダーと同期するには、カレンダーへのアクセスが必要です。';

  @override
  String get syncGrantAccess => 'アクセスを許可';

  @override
  String get syncNoCalendarsOnDevice => 'この端末にカレンダーが見つかりません。';

  @override
  String get syncDeviceCalendarAccessFailed =>
      '端末のカレンダーにアクセスできませんでした。もう一度お試しください。';

  @override
  String get syncProviderDeviceCalendarTitle => '端末のカレンダー';

  @override
  String get syncConnected => '接続済み';

  @override
  String get syncNotConnected => '未接続';

  @override
  String get syncDeviceCardDescription => '端末に内蔵のカレンダーアプリとタスクを同期します。';

  @override
  String get syncNoGoogleCalendars => 'このアカウントに Google カレンダーが見つかりません。';

  @override
  String get syncGoogleCardDescription =>
      'タスクを予定として Google カレンダーに送ります。変更は自動で同期されます。';

  @override
  String get syncOutlookAccount => 'Outlook アカウント';

  @override
  String get syncNoOutlookCalendars => 'このアカウントに Outlook カレンダーが見つかりません。';

  @override
  String get syncOutlookCardDescription => 'Microsoft Outlook カレンダーとタスクを同期します。';

  @override
  String get syncEnableSync => '同期を有効にする';

  @override
  String get syncManage => '管理';

  @override
  String get syncUntitledEvent => '無題の予定';

  @override
  String get syncBackupNever => 'なし';

  @override
  String get syncBackupFinished => 'バックアップが完了しました。';

  @override
  String get syncNoBackupFound => 'このアカウントの Google Drive にバックアップが見つかりません。';

  @override
  String get syncRestoreTitle => 'バックアップを復元しますか？';

  @override
  String syncRestoreBody(int backupCount, int currentCount, int days) {
    return 'バックアップには $backupCount 件のタスクがあります。この端末の $currentCount 件のタスクは置き換えられます。バックアップ後に追加したタスクは同期中のカレンダーからも削除され、$days 日間「最近削除した項目」に残ります。';
  }

  @override
  String syncRestoreBodyDated(
    String date,
    int backupCount,
    int currentCount,
    int days,
  ) {
    return '$date のバックアップには $backupCount 件のタスクがあります。この端末の $currentCount 件のタスクは置き換えられます。バックアップ後に追加したタスクは同期中のカレンダーからも削除され、$days 日間「最近削除した項目」に残ります。';
  }

  @override
  String get syncRestore => '復元';

  @override
  String syncRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のタスクを復元しました。',
    );
    return '$_temp0';
  }

  @override
  String syncRestoreFailed(String error) {
    return 'バックアップを復元できませんでした: $error';
  }

  @override
  String get syncWhichBackup => 'どのバックアップ？';

  @override
  String get syncLatestBackup => '最新のバックアップ';

  @override
  String syncBackupTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のタスク',
    );
    return '$_temp0';
  }

  @override
  String get syncDailyCopy => '毎日のコピー';

  @override
  String get syncSignOut => 'サインアウト';

  @override
  String get syncSignInWithGoogle => 'Google でサインイン';

  @override
  String get syncNotSignedIn => 'サインインしていません';

  @override
  String get syncBackup => 'バックアップ';

  @override
  String get syncAutoBackupTitle => 'Google Drive に自動バックアップ';

  @override
  String syncAutoBackupSubtitle(int days) {
    return 'アプリを閉じていても、1 日 1 回タスクを Google Drive にバックアップします。直近 $days 日分が保存されます。';
  }

  @override
  String get syncLastBackup => '前回のバックアップ';

  @override
  String get taskEditCreateTaskButton => 'タスクを作成';

  @override
  String get taskEditApply => '適用';

  @override
  String get taskEditTitleNew => '新しいタスクを作成';

  @override
  String get taskEditTitleEdit => 'タスクを編集';

  @override
  String get taskEditFromTemplate => 'テンプレートから';

  @override
  String get taskEditNameLabel => 'タスク名またはプロンプト';

  @override
  String get taskEditNameHint => '何をしますか？';

  @override
  String get taskEditNoteLabel => 'タスクのメモ';

  @override
  String get taskEditNoteHint => '詳細を追加（任意）';

  @override
  String get taskEditSubtasks => 'サブタスク';

  @override
  String get taskEditAddSubtask => 'サブタスクを追加';

  @override
  String get taskEditAddSubtaskTitle => 'サブタスクを追加';

  @override
  String get taskEditEditSubtask => 'サブタスクを編集';

  @override
  String get taskEditSubtaskName => 'サブタスク名';

  @override
  String get taskEditSelectDueDate => '期限日を選択';

  @override
  String get taskEditSelectDueTime => '期限時刻を選択';

  @override
  String taskEditDueDateValue(String date) {
    return '期限日: $date';
  }

  @override
  String taskEditDueTimeValue(String time) {
    return '期限時刻: $time';
  }

  @override
  String get taskEditAdd => '追加';

  @override
  String get taskEditDueDate => '期限日';

  @override
  String get taskEditCalendarMonth => '月';

  @override
  String get taskEditCalendarTwoWeeks => '2週間';

  @override
  String get taskEditCalendarWeek => '週';

  @override
  String get taskEditSetTime => '時刻を設定';

  @override
  String get taskEditStarTask => 'このタスクにスターを付ける';

  @override
  String get taskEditRemindBefore => '事前に通知';

  @override
  String get taskEditRepeat => '繰り返し';

  @override
  String get taskEditPriority => '優先度';

  @override
  String get taskEditCategory => 'カテゴリ';

  @override
  String get taskEditCategoryNone => 'なし';

  @override
  String get taskEditCategoryWork => '仕事';

  @override
  String get taskEditCategoryPersonal => '個人';

  @override
  String get taskEditCategoryStudy => '勉強';

  @override
  String get taskEditCategoryOthers => 'その他';

  @override
  String get taskEditReminderMinutes => '分';

  @override
  String get taskEditReminderHours => '時間';

  @override
  String get taskEditReminderDays => '日';

  @override
  String get taskEditReminderWeeks => '週間';

  @override
  String get taskEditReminderNone => 'なし';

  @override
  String get taskEditRepeatNone => 'なし';

  @override
  String get taskEditRepeatDaily => '毎日';

  @override
  String get taskEditRepeatWeekly => '毎週';

  @override
  String get taskEditRepeatMonthly => '毎月';

  @override
  String get taskEditRepeatYearly => '毎年';

  @override
  String get taskEditRepeatCustom => 'カスタム…';

  @override
  String get taskEditRuleDaily => '毎日';

  @override
  String taskEditRuleEveryNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日ごと',
    );
    return '$_temp0';
  }

  @override
  String get taskEditRuleEveryWeekday => '平日毎日';

  @override
  String taskEditRuleWeeklyOn(String days) {
    return '毎週 $days';
  }

  @override
  String taskEditRuleEveryNWeeksOn(int count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週間ごと $days',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleMonthlyOnNth(String ordinal, String weekday) {
    return '毎月$ordinal$weekday曜日';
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
      other: '$countか月ごと $ordinal$weekday曜日',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleMonthlyOnDay(int day) {
    return '毎月$day日';
  }

  @override
  String taskEditRuleEveryNMonthsOnDay(int count, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countか月ごと $day日',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleYearlyOn(String date) {
    return '毎年$date';
  }

  @override
  String taskEditRuleEveryNYearsOn(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count年ごと $date',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleTimes(int count, String rule) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$rule、$count回',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleUntil(String rule, String date) {
    return '$rule、$dateまで';
  }

  @override
  String get taskEditOrdinal1 => '第1';

  @override
  String get taskEditOrdinal2 => '第2';

  @override
  String get taskEditOrdinal3 => '第3';

  @override
  String get taskEditOrdinal4 => '第4';

  @override
  String get taskEditOrdinalLast => '最終';

  @override
  String get taskEditCustomRepeat => 'カスタムの繰り返し';

  @override
  String taskEditEveryNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週間ごと',
    );
    return '$_temp0';
  }

  @override
  String taskEditEveryNMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countか月ごと',
    );
    return '$_temp0';
  }

  @override
  String taskEditEveryNYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count年ごと',
    );
    return '$_temp0';
  }

  @override
  String get taskEditFewer => '減らす';

  @override
  String get taskEditMore => '増やす';

  @override
  String taskEditOnDay(int day) {
    return '$day日';
  }

  @override
  String taskEditOnNthWeekday(String ordinal, String weekday) {
    return '$ordinal$weekday曜日';
  }

  @override
  String get taskEditEnds => '終了';

  @override
  String get taskEditNever => 'なし';

  @override
  String get taskEditOnADate => '日付を指定';

  @override
  String taskEditOnDate(String date) {
    return '$dateに終了';
  }

  @override
  String taskEditAfterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count回で終了',
    );
    return '$_temp0';
  }

  @override
  String taskEditNextDates(String dates) {
    return '次回: $dates';
  }

  @override
  String get taskEditDone => '完了';

  @override
  String get taskEditAiNotSetUp => 'このビルドではまだ AI が設定されていません。';

  @override
  String get taskEditAiTurnedOff => 'AI は現在オフになっています。後でもう一度お試しください。';

  @override
  String get taskEditAiSuggestionsFailed => '候補を取得できませんでした。接続を確認してください。';

  @override
  String get taskEditTryAgain => '再試行';

  @override
  String get taskEditThinkingOfSteps => 'ステップを考えています…';

  @override
  String get taskEditNoNewSteps => '新しいステップは提案されませんでした。';

  @override
  String taskEditStepsSuggestedFor(String name) {
    return '「$name」の候補です。不要なものはチェックを外してください。';
  }

  @override
  String taskEditAddSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のステップを追加',
    );
    return '$_temp0';
  }

  @override
  String taskEditStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countステップ',
    );
    return '$_temp0';
  }

  @override
  String get taskEditCreateFromTemplate => 'テンプレートから作成';

  @override
  String get taskEditNoTemplates =>
      'テンプレートはまだありません。タスクを長押しして、「テンプレートとして保存」を選んでください。';

  @override
  String get taskEditDeleteTemplate => 'テンプレートを削除';

  @override
  String get taskEditDeleteRepeatingTask => '繰り返しタスクを削除';

  @override
  String get taskEditEditRepeatingTask => '繰り返しタスクを編集';

  @override
  String taskEditRepeatingTaskTitle(String action) {
    return '繰り返しタスク: $action';
  }

  @override
  String get taskEditThisOccurrence => 'この予定のみ';

  @override
  String get taskEditThisAndFollowing => 'これ以降すべて';

  @override
  String get taskEditAllOccurrences => 'すべて';

  @override
  String get taskEditDelete => '削除';

  @override
  String get taskEditNewCategoryName => '新しいカテゴリ名';

  @override
  String get taskEditAddCategory => 'カテゴリを追加';

  @override
  String get taskEditHideCategory => 'カテゴリを非表示';

  @override
  String get taskEditUnhideCategory => 'カテゴリを表示';

  @override
  String get taskEditEditCategory => 'カテゴリを編集';

  @override
  String get taskEditCategoryName => 'カテゴリ名';

  @override
  String get taskEditUnhide => '表示';

  @override
  String get taskEditClose => '閉じる';

  @override
  String taskEditFileBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count バイト',
    );
    return '$_temp0';
  }

  @override
  String taskEditPlanOnToday(String name) {
    return '「$name」を今日に移動しました';
  }

  @override
  String taskEditPlanMovedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のタスクを今日に移動しました',
    );
    return '$_temp0';
  }

  @override
  String taskEditPlanMovedTo(String name, String date) {
    return '「$name」を$dateに移動しました';
  }

  @override
  String get taskEditPlanNoDate => '日付なし';

  @override
  String get taskEditGoodMorning => 'おはようございます';

  @override
  String get taskEditGoodAfternoon => 'こんにちは';

  @override
  String get taskEditGoodEvening => 'こんばんは';

  @override
  String get taskEditPlanSuggested => 'おすすめ';

  @override
  String get taskEditPlanSuggestedHint => '近日中または日付なしのタスクです。今日やりますか？';

  @override
  String get taskListUpcoming => '今後';

  @override
  String get taskListMissed => '期限切れ';

  @override
  String get taskListPast => '過去';

  @override
  String get taskListNoDate => '日付なし';

  @override
  String taskListTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のタスク',
    );
    return '$_temp0';
  }

  @override
  String get taskListEmpty => 'ここにタスクはありません';

  @override
  String get taskListEmptyHint => '+ をタップして追加';

  @override
  String get taskListNoCompletedTasks => '完了したタスクはありません';

  @override
  String taskListMoveToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件を今日へ移動',
    );
    return '$_temp0';
  }

  @override
  String taskListMovedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のタスクを今日へ移動しました',
    );
    return '$_temp0';
  }

  @override
  String get taskListHideCompleted => '完了済みを非表示';

  @override
  String get taskListShowCompleted => '完了済みを表示';

  @override
  String get taskListUrgentBanner => '急ぎのタスクがあります — タップして確認';

  @override
  String taskListSyncing(String percent) {
    return '同期中 $percent%';
  }

  @override
  String taskListTemplateSaved(String name) {
    return 'テンプレート「$name」を保存しました。+ を長押しすると使えます。';
  }

  @override
  String taskListStepsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個のステップを追加しました',
    );
    return '$_temp0';
  }

  @override
  String get taskListNoCalendarEventsToday => '今日のカレンダーの予定はありません';

  @override
  String get taskListPendingPriorityTasks => '未完了の優先タスク';

  @override
  String get taskListHighPriority => '優先度: 高';

  @override
  String get taskListMediumPriority => '優先度: 中';

  @override
  String taskListDue(String date) {
    return '期限: $date';
  }

  @override
  String get taskListSyncOffline => 'オフラインです。保存済みのカレンダーの予定を表示しています。';

  @override
  String get taskListFix => '修正';

  @override
  String get taskListRetry => '再試行';

  @override
  String taskListSyncNeedsPermission(String service) {
    return '$service の許可が必要です。「修正」をタップして許可してください。';
  }

  @override
  String taskListSyncSignInExpired(String service) {
    return '$service のサインインの有効期限が切れました。「修正」をタップしてもう一度サインインしてください。';
  }

  @override
  String taskListSyncFailed(String service) {
    return '$service を同期できませんでした。「修正」をタップすると詳細を表示します。';
  }

  @override
  String get taskListTemplateKeeps => '名前、メモ、カテゴリ、優先度、リマインダー、繰り返しを保存します。';

  @override
  String taskListTemplateKeepsSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '名前、メモ、$count 個のステップ、カテゴリ、優先度、リマインダー、繰り返しを保存します。',
    );
    return '$_temp0';
  }

  @override
  String get taskListYesterday => '昨日';

  @override
  String taskListStarred(String name) {
    return '「$name」にスターを付けました';
  }

  @override
  String taskListUnstarred(String name) {
    return '「$name」のスターを外しました';
  }

  @override
  String taskListNext(String day) {
    return '次回: $day';
  }

  @override
  String taskListMissedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 回未完了',
    );
    return '$_temp0';
  }

  @override
  String taskListStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 回連続',
    );
    return '$_temp0';
  }

  @override
  String get taskListSortAToZ => 'A→Z';

  @override
  String get taskListSortZToA => 'Z→A';

  @override
  String get taskListSortCreatedAsc => '作成日 ↑';

  @override
  String get taskListSortCreatedDesc => '作成日 ↓';

  @override
  String get taskListSortDueAsc => '期限 ↑';

  @override
  String get taskListSortDueDesc => '期限 ↓';

  @override
  String get taskListSortStarredFirst => 'スター付きを先に';

  @override
  String get taskListSortNonStarredFirst => 'スターなしを先に';

  @override
  String get taskListSortManual => '手動';

  @override
  String get taskListGroupDefault => 'デフォルト';

  @override
  String get taskListGroupByDay => '日別';

  @override
  String get taskListGroupByMonth => '月別';

  @override
  String get taskListGroupByYear => '年別';

  @override
  String get taskListCompleted => '完了';

  @override
  String get taskListPending => '未完了';

  @override
  String get taskListFilterDate => '日付:';

  @override
  String get taskListFilterSelectedDates => '選択した日付';

  @override
  String get taskListFilterBefore => 'より前';

  @override
  String get taskListFilterAfter => 'より後';

  @override
  String get taskListFilterSelectDates => '日付を選択:';

  @override
  String get taskListFilterFeatures => '条件:';

  @override
  String get taskListFilterApply => '適用';

  @override
  String taskListFilterBeforeDate(String date) {
    return '$dateより前';
  }

  @override
  String taskListFilterAfterDate(String date) {
    return '$dateより後';
  }

  @override
  String get taskListFilteredTasks => '絞り込んだタスク';

  @override
  String get taskListNoFiltersApplied => '絞り込みなし';

  @override
  String get taskListNoTasksFound => 'タスクが見つかりません';

  @override
  String get taskListTryAdjustingFilters => '条件を変えてみてください';

  @override
  String get taskListCalendarEvents => 'カレンダーの予定';

  @override
  String taskListCalendarEventsCount(int count) {
    return 'カレンダーの予定 ($count)';
  }

  @override
  String get taskListSearchHint => '検索...';

  @override
  String get aiButtonGenerated => 'タスクを作成しました';

  @override
  String get aiButtonNetworkError => '問題が発生しました。ネットワーク接続を確認してください。';

  @override
  String get settingsTimeZoneAutomatic => '自動（スマートフォンのタイムゾーン）';

  @override
  String settingsTimeZoneAutoBadge(String zone) {
    return '自動 · $zone';
  }

  @override
  String settingsTimeZoneChanged(String zone) {
    return '時刻を $zone で表示します。リマインダーも合わせて調整しました。';
  }

  @override
  String get aiAppCheckFailed =>
      'AI がこのアプリを確認できませんでした。Firebase App Check にこの端末を登録するか、AI Logic の App Check の適用をオフにしてください。';

  @override
  String get aiQuotaReached => 'AI の利用上限に達しました。しばらくしてからもう一度お試しください。';

  @override
  String get aiBusy => 'AI は現在混み合っています。1 分ほどしてからもう一度お試しください。';

  @override
  String aiAddDoneQuota(String name) {
    return '「$name」を AI なしで追加しました（AI の利用上限に達しました）';
  }

  @override
  String aiAddDoneBusy(String name) {
    return '「$name」を AI なしで追加しました（AI が混み合っていました）';
  }

  @override
  String get aiTimedOut => 'AI の応答に時間がかかっています。もう一度お試しください。';

  @override
  String get aiAddInBackground => 'AI で追加しています… 完了すると通知が届きます。';

  @override
  String get notifChannelMessages => 'アプリからのお知らせ';

  @override
  String get notifChannelMessagesDesc => 'AI 追加など、バックグラウンドで行った処理の結果';
}
