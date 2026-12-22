// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '待办';

  @override
  String get addTask => '添加任务';

  @override
  String get newTask => '新任务';

  @override
  String get today => '今天';

  @override
  String get todaysPlan => '今日计划';

  @override
  String get settings => '设置';

  @override
  String get recentlyDeleted => '最近删除';

  @override
  String get importIcs => '导入 (.ics)';

  @override
  String get rateApp => '给应用评分';

  @override
  String get shareApp => '分享给朋友';

  @override
  String get contactSupport => '联系支持团队';

  @override
  String get signIn => '登录';

  @override
  String get tapToSignIn => '点按登录';

  @override
  String get navCalendar => '日历';

  @override
  String get navTasks => '任务';

  @override
  String get navStatistics => '统计';

  @override
  String get viewOptions => '视图选项';

  @override
  String get taskDeleted => '任务已删除';

  @override
  String get undo => '撤销';

  @override
  String taskMarkedDone(String name) {
    return '“$name”已标记为完成';
  }

  @override
  String get hide => '隐藏';

  @override
  String get noTasks => '没有任务';

  @override
  String get newTaskFromTemplate => '从模板新建任务';

  @override
  String addedFromTemplate(String name) {
    return '已从模板添加“$name”';
  }

  @override
  String get calendarSynced => '日历同步成功';

  @override
  String get saveAsTemplate => '保存为模板';

  @override
  String get templateName => '模板名称';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String moveTask(String name) {
    return '移动“$name”';
  }

  @override
  String get pickDate => '选择日期…';

  @override
  String get nothingPlanned => '没有安排。祝你今天愉快！';

  @override
  String get allToToday => '全部移到今天';

  @override
  String get doToday => '今天做';

  @override
  String get move => '移动';

  @override
  String get sortBy => '排序方式';

  @override
  String get groupBy => '分组方式';

  @override
  String get filterTasks => '筛选任务';

  @override
  String get manageCategories => '管理分类';

  @override
  String get savedTimetables => '已保存的时间表';

  @override
  String get syncWithCalendar => '与日历同步';

  @override
  String get sectionGeneral => '通用';

  @override
  String get sectionPreferences => '偏好设置';

  @override
  String get sectionDataPrivacy => '数据与隐私';

  @override
  String get sectionAbout => '关于';

  @override
  String get notificationsReminders => '通知与提醒';

  @override
  String get notificationsRemindersSub => '提醒、铃声、提醒事项';

  @override
  String get theme => '主题';

  @override
  String get themeSub => '外观与颜色';

  @override
  String get syncCalendar => '同步日历';

  @override
  String get syncCalendarSub => '连接你的日历';

  @override
  String get oneWayCalendars => '单向日历';

  @override
  String get oneWayCalendarsSub => '将任务复制到日历或从日历复制';

  @override
  String get syncStatus => '同步状态';

  @override
  String get syncStatusSub => '上次同步、问题、冲突';

  @override
  String get widget => '小组件';

  @override
  String get widgetSub => '主屏幕小组件设置';

  @override
  String get dateTime => '日期与时间';

  @override
  String get dateTimeSub => '格式、时区、每周第一天';

  @override
  String get completionTone => '完成提示音';

  @override
  String get completionToneSub => '完成任务时播放声音';

  @override
  String get completionAnimation => '完成动画';

  @override
  String get completionAnimationSub => '显示彩纸动画';

  @override
  String get defaultCategory => '默认分类';

  @override
  String get defaultCategorySub => '用于新任务';

  @override
  String get removePastTasks => '删除过去的任务';

  @override
  String get removePastTasksSub => '较早的过去任务会自动删除';

  @override
  String get language => '语言';

  @override
  String get exportTasks => '导出任务';

  @override
  String get exportTasksSub => 'CSV 用于表格，ICS 用于日历';

  @override
  String get appLock => '应用锁';

  @override
  String get appLockSub => '使用指纹、面容或屏幕锁打开';

  @override
  String get about => '关于';

  @override
  String get widgetAppearance => '小组件外观';

  @override
  String get widgetStyle => '小组件样式';

  @override
  String get widgetContent => '小组件内容';

  @override
  String get showCompletedTasks => '显示已完成的任务';

  @override
  String get priorityTasksOnly => '仅显示优先任务';

  @override
  String get priorityTasksOnlySub => '隐藏低优先级任务';

  @override
  String get numberOfTasks => '任务数量';

  @override
  String get tasksToShow => '显示的任务';

  @override
  String get addToHomeScreen => '添加到主屏幕';

  @override
  String get todayWidget => '今日小组件';

  @override
  String get todayWidgetSub => '带勾选框的今日任务';

  @override
  String get quickAddWidget => 'AI 添加小组件';

  @override
  String get quickAddWidgetSub => '复制文字后点按：AI 会把它变成任务';

  @override
  String get widgetPinUnsupported => '你的启动器不支持从应用添加小组件。请长按主屏幕并选择“小组件”。';

  @override
  String get widgetResizeHint => '要调整小组件大小，请在主屏幕上长按它。较矮时显示的行数更少，较窄时会隐藏时间。';

  @override
  String get styleCompact => '紧凑';

  @override
  String get styleExpanded => '展开';

  @override
  String get styleMinimal => '极简';

  @override
  String widgetLeft(String count) {
    return '剩余 $count 项';
  }

  @override
  String widgetHiddenLow(String count) {
    return '已隐藏 $count 项低优先级';
  }

  @override
  String get widgetNothingDue => '今天没有待办';

  @override
  String get widgetAllDone => '全部完成！';

  @override
  String get widgetOverdue => '已逾期';

  @override
  String get a11yMarkDone => '标记为完成';

  @override
  String get a11yMarkNotDone => '标记为未完成';

  @override
  String a11yTaskDone(String name) {
    return '$name，已完成';
  }

  @override
  String a11yTaskOpen(String name) {
    return '$name，未完成';
  }

  @override
  String get a11yMoreOptions => '更多选项';

  @override
  String get a11yStarred => '已加星标';

  @override
  String get a11yOpenMenu => '打开菜单';

  @override
  String get a11yRepeats => '重复';

  @override
  String get priorityHigh => '高';

  @override
  String get priorityMedium => '中';

  @override
  String get priorityLow => '低';

  @override
  String get tabAll => '全部';

  @override
  String get star => '加星标';

  @override
  String get unstar => '取消星标';

  @override
  String get edit => '编辑';

  @override
  String get splitIntoSteps => '拆分为步骤';

  @override
  String get addTaskButton => '添加任务';

  @override
  String get saveChanges => '保存更改';

  @override
  String get tomorrow => '明天';

  @override
  String get inTwoDays => '2 天后';

  @override
  String get nextWeek => '下周';

  @override
  String get stickyNotes => '便签';

  @override
  String get newStickyNote => '新便签';

  @override
  String get stickyNotesButton => '便签（点按新建便签，长按查看全部）';

  @override
  String get noStickyNotes => '还没有便签';

  @override
  String get noStickyNotesHint => '随手记点什么。左右滑动可在便签之间切换。';

  @override
  String get newNote => '新便签';

  @override
  String get noteHint => '写点什么…';

  @override
  String get pinToTasks => '固定到任务列表';

  @override
  String get unpinFromTasks => '从任务列表取消固定';

  @override
  String get notePinned => '已固定到任务列表';

  @override
  String get noteUnpinned => '已从任务列表移除';

  @override
  String get deleteNote => '删除便签';

  @override
  String get noteDeleted => '便签已删除';

  @override
  String noteCounter(int index, int count) {
    return '第 $index 张，共 $count 张';
  }

  @override
  String get pinnedNotes => '已固定的便签';

  @override
  String openNote(String title) {
    return '打开便签：$title';
  }

  @override
  String get aiAddLabel => 'AI 添加';

  @override
  String aiAddWorking(String text) {
    return '正在添加“$text”…';
  }

  @override
  String aiAddDone(String name) {
    return '已添加“$name”';
  }

  @override
  String aiAddDoneWithoutAi(String name) {
    return '已添加“$name”（AI 不可用，因此未使用 AI 识别）';
  }

  @override
  String get aiAddNothingCopied => '没有复制任何内容。请先复制文字，再点按“AI 添加”。';

  @override
  String get screensStatsTitle => '效率';

  @override
  String get screensStatsNoInsight => '继续添加并完成任务，即可查看你的效率分析。';

  @override
  String screensStatsBestDay(String day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项任务',
    );
    return '$day是你效率最高的一天，共完成了 $_temp0。把高优先级任务安排在这一天，效果最好。';
  }

  @override
  String get screensStatsStartAdding => '开始添加任务，跟踪你的进度吧！';

  @override
  String get screensStatsMotivation80 => '太棒了！你状态火热，继续保持！';

  @override
  String get screensStatsMotivation60 => '你做得很好！继续加油。';

  @override
  String get screensStatsMotivation40 => '进展不错！再加把劲就能达成目标。';

  @override
  String get screensStatsMotivationLow => '保持专注！先处理高优先级任务。';

  @override
  String get screensStatsNotAvailable => '—';

  @override
  String get screensStatsCompletedBadge => '已完成';

  @override
  String get screensStatsCompletedInPast => '过去已完成';

  @override
  String get screensStatsMissedInPast => '过去已错过';

  @override
  String get screensStatsPerformanceInsight => '表现分析';

  @override
  String get screensStatsMissedTasks => '错过的任务';

  @override
  String get screensStatsPendingTasks => '待办任务';

  @override
  String get screensStatsPendingByPriority => '按优先级的待办';

  @override
  String get screensStatsWeeklyProgress => '每周进度';

  @override
  String get screensStatsPendingByCategory => '按类别的待办';

  @override
  String get screensStatsNoPending => '没有待办任务';

  @override
  String screensStatsPendingTotal(int count) {
    return '待办任务：$count';
  }

  @override
  String screensStatsMissedTotal(int count) {
    return '错过的任务：$count';
  }

  @override
  String screensBinRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已恢复 $count 项任务。',
    );
    return '$_temp0';
  }

  @override
  String get screensBinDeleteForeverTitle => '永久删除？';

  @override
  String screensBinDeleteForeverBody(String name) {
    return '“$name”将被永久删除，且无法撤销。';
  }

  @override
  String get screensBinDelete => '删除';

  @override
  String get screensBinEmptyTitle => '清空“最近删除”？';

  @override
  String screensBinEmptyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项任务将被永久删除。',
    );
    return '$_temp0此操作无法撤销。';
  }

  @override
  String get screensBinEmpty => '清空';

  @override
  String get screensAgoJustNow => '刚刚';

  @override
  String screensAgoMinutes(int count) {
    return '$count 分钟前';
  }

  @override
  String screensAgoHours(int count) {
    return '$count 小时前';
  }

  @override
  String get screensAgoYesterday => '昨天';

  @override
  String screensAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天前',
    );
    return '$_temp0';
  }

  @override
  String get screensNoDate => '无日期';

  @override
  String get screensBinRestoreAll => '全部恢复';

  @override
  String get screensBinNothingHere => '这里什么都没有';

  @override
  String screensBinEmptyHint(int days) {
    return '在这里或已同步的日历中删除的任务，会在这里保留 $days 天。';
  }

  @override
  String screensBinRemovedAfter(int days) {
    return '任务会在 $days 天后被永久删除。';
  }

  @override
  String screensBinEntryMeta(String source, String ago, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '剩余 $days 天',
    );
    return '$source（$ago）· $_temp0';
  }

  @override
  String get screensBinRestore => '恢复';

  @override
  String get screensBinDeleteForever => '永久删除';

  @override
  String get screensDeletedInGoogle => '已在 Google 日历中删除';

  @override
  String get screensDeletedInOutlook => '已在 Outlook 中删除';

  @override
  String get screensDeletedInPhone => '已在手机日历中删除';

  @override
  String get screensDeletedInApp => '已在应用中删除';

  @override
  String get screensIcsTitle => '从 .ics 导入任务';

  @override
  String get screensIcsNoTasksFound => '未找到任务';

  @override
  String get screensIcsNoTasksYet => '还没有任务';

  @override
  String get screensIcsFileHasNoTasks => '所选 .ics 文件中没有任务。';

  @override
  String get screensIcsSelectHint => '选择一个 .ics 文件，从日历导出中导入任务。';

  @override
  String get screensIcsChooseAnother => '选择其他文件';

  @override
  String get screensIcsSelectFile => '选择 .ics 文件';

  @override
  String screensIcsTasksFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '找到 $count 项任务',
    );
    return '$_temp0';
  }

  @override
  String get screensIcsMarkAs => '将这些任务设为';

  @override
  String get screensIcsStarTasks => '为这些任务加星标';

  @override
  String get screensIcsCategory => '任务类别';

  @override
  String get screensIcsRemindBefore => '提前提醒';

  @override
  String get screensIcsRepeat => '重复';

  @override
  String get screensIcsPriority => '任务优先级';

  @override
  String get screensIcsImport => '导入到任务';

  @override
  String screensIcsDue(String date) {
    return '截止：$date';
  }

  @override
  String get screensIcsUntitledEvent => '无标题活动';

  @override
  String screensIcsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已成功导入 $count 项任务！',
    );
    return '$_temp0';
  }

  @override
  String get screensCalendarMonth => '月';

  @override
  String get screensCalendarWeek => '周';

  @override
  String get screensFilesSortBy => '排序方式';

  @override
  String get screensFilesView => '视图';

  @override
  String get screensFilesListView => '列表视图';

  @override
  String get screensFilesTilesView => '平铺视图';

  @override
  String screensFileBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 字节',
    );
    return '$_temp0';
  }

  @override
  String get screensFileRenamed => '文件已重命名';

  @override
  String get screensFileDeleted => '文件已删除';

  @override
  String get screensFileShare => '分享';

  @override
  String get screensFileRename => '重命名';

  @override
  String get screensFileDelete => '删除';

  @override
  String get screensFileRenameTitle => '重命名文件';

  @override
  String get screensFileNewName => '新文件名';

  @override
  String get screensFileShareText => '看看这个文件！';

  @override
  String get screensFilesSelectTitle => '选择时间表文件';

  @override
  String screensFilesSupportedTypes(String types) {
    return '支持的文件类型：$types';
  }

  @override
  String get screensFilesAdd => '添加文件';

  @override
  String screensFilesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选择 $count 个文件',
    );
    return '$_temp0';
  }

  @override
  String get screensFilesDone => '完成';

  @override
  String get screensBackupDamaged => '备份文件已损坏。';

  @override
  String get screensBackupNotBackup => '这不是 To-Do 备份文件。';

  @override
  String get screensBackupTooNew => '此备份由较新版本的应用创建。请先更新应用。';

  @override
  String get screensCleanupNever => '从不删除';

  @override
  String screensCleanupKeepLatest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '保留最近 $count 项任务',
    );
    return '$_temp0';
  }

  @override
  String get screensNotifTaskReminder => '任务提醒';

  @override
  String get screensNotifActionDone => '完成';

  @override
  String get screensNotifActionSnooze => '10 分钟后提醒';

  @override
  String get screensNotifRationale => '为了按时提醒你，应用需要发送通知的权限。';

  @override
  String get screensNotifRationaleTask => '为了按时提醒你这项任务，应用需要发送通知的权限。';

  @override
  String get screensNotifDenied => '通知权限被拒绝。请在设置中开启。';

  @override
  String get screensNotifEnableTitle => '开启通知？';

  @override
  String get screensNotifNotNow => '以后再说';

  @override
  String get screensNotifContinue => '继续';

  @override
  String get screensNotifChannelHigh => '高优先级任务通知';

  @override
  String get screensNotifChannelHighDesc => '高优先级待办任务的通知';

  @override
  String get screensNotifChannelMedium => '中优先级任务通知';

  @override
  String get screensNotifChannelMediumDesc => '中优先级待办任务的通知';

  @override
  String get screensNotifChannelLow => '低优先级任务通知';

  @override
  String get screensNotifChannelLowDesc => '低优先级待办任务的通知';

  @override
  String get screensNotifChannelDefault => '任务通知';

  @override
  String get screensNotifChannelDefaultDesc => '待办任务的通知';

  @override
  String get screensNotifMorningTitle => '早上好！';

  @override
  String get screensNotifMorningBody => '这是你今天的计划。点按查看任务。';

  @override
  String get screensNotifEveningTitle => '晚间回顾';

  @override
  String get screensNotifEveningBody => '今天过得怎么样？点按回顾已完成的事项。';

  @override
  String get screensNotifOverviewTitle => '每日任务概览';

  @override
  String get screensNotifOverviewBody => '来看看你今天的任务。';

  @override
  String get settingsGuestUser => '访客用户';

  @override
  String get settingsGoogleAccount => 'Google 账号';

  @override
  String get settingsLocalAccount => '本地账号';

  @override
  String get settingsBadgeSignedIn => '已登录';

  @override
  String get settingsBadgeLocal => '本地';

  @override
  String get settingsManageAccount => '管理账号';

  @override
  String settingsVersionFooter(String version, String build) {
    return 'TaskFlow v$version · 版本号 $build';
  }

  @override
  String get settingsThemeLight => '浅色';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get settingsPastNever => '从不';

  @override
  String settingsPastLatest(int count) {
    return '最近 $count 个';
  }

  @override
  String get settingsPastOptionNever => '从不删除';

  @override
  String settingsPastOptionKeep(int count) {
    return '保留最近 $count 个任务';
  }

  @override
  String settingsBinKeptDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已删除的任务会保留 $count 天',
    );
    return '$_temp0';
  }

  @override
  String get settingsAppLockNoScreenLock => '请先在此手机上设置屏幕锁或指纹。';

  @override
  String get settingsAppLockConfirmOn => '确认以开启应用锁';

  @override
  String get settingsAppLockConfirmOff => '确认以关闭应用锁';

  @override
  String get settingsUnlockPrompt => '解锁你的任务';

  @override
  String get settingsLockedTitle => '任务已锁定';

  @override
  String get settingsLockedBody => '使用指纹、面容或屏幕锁打开应用。';

  @override
  String get settingsUnlock => '解锁';

  @override
  String get settingsExportCsvTitle => '电子表格 (CSV)';

  @override
  String get settingsExportCsvSub => '所有任务，适用于 Excel 或 Google 表格';

  @override
  String get settingsExportIcsTitle => '日历 (ICS)';

  @override
  String get settingsExportIcsSub => '有日期的任务，适用于任何日历应用';

  @override
  String get settingsExportNoTasks => '没有可导出的任务。';

  @override
  String settingsExportSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已导出 $count 个任务。$skipped 个没有日期的任务未包含在内。',
    );
    return '$_temp0';
  }

  @override
  String settingsExportFailed(String error) {
    return '无法导出：$error';
  }

  @override
  String settingsRemovePastTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '删除 $count 个过去的任务？',
    );
    return '$_temp0';
  }

  @override
  String settingsRemovePastBody(int count, int keep) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '只保留最近的 $keep 个过去的任务。最早的 $count 个将立即删除，且无法撤销。',
    );
    return '$_temp0';
  }

  @override
  String get settingsRemove => '删除';

  @override
  String settingsRemovedPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已删除 $count 个过去的任务',
    );
    return '$_temp0';
  }

  @override
  String get settingsSearch => '搜索';

  @override
  String get settingsNotifPermissionRationale => '要发送每日摘要，应用需要发送通知的权限。';

  @override
  String get settingsNotificationsTitle => '通知';

  @override
  String get settingsReminderDefaults => '提醒默认设置';

  @override
  String get settingsReminderDefaultTime => '任务提醒默认时间';

  @override
  String get settingsReminderDefaultType => '默认任务提醒类型';

  @override
  String get settingsReminderType => '提醒类型';

  @override
  String get settingsReminderNone => '不提醒';

  @override
  String get settingsReminderMinutes => '分钟';

  @override
  String get settingsReminderHours => '小时';

  @override
  String get settingsReminderDays => '天';

  @override
  String get settingsReminderWeeks => '周';

  @override
  String get settingsSounds => '声音';

  @override
  String get settingsNotifRingtone => '默认通知铃声';

  @override
  String get settingsAlarmRingtone => '默认闹钟铃声';

  @override
  String get settingsDefaultNotificationTone => '默认通知';

  @override
  String get settingsDefaultAlarmTone => '默认闹钟';

  @override
  String get settingsBehavior => '行为';

  @override
  String get settingsLockScreenReminder => '锁屏任务提醒';

  @override
  String get settingsLockScreenReminderSub => '在锁屏上显示';

  @override
  String get settingsQuickAddNotif => '从通知栏添加任务';

  @override
  String get settingsQuickAddNotifSub => '从下拉通知栏快速添加';

  @override
  String get settingsTaskOverview => '任务概览';

  @override
  String get settingsTaskOverviewSub => '每日摘要通知';

  @override
  String get settingsMorningPlan => '早间计划';

  @override
  String get settingsMorningPlanSub => '每日早间简报';

  @override
  String get settingsEveningReview => '晚间回顾';

  @override
  String get settingsEveningReviewSub => '一天结束时的回顾';

  @override
  String get settingsAppearance => '外观';

  @override
  String get settingsAccentColor => '强调色';

  @override
  String get settingsAccentColorHint => '用于按钮、高亮、开关和图表。';

  @override
  String get settingsDateTimePrefs => '日期与时间偏好';

  @override
  String get settingsFirstDayOfWeek => '每周第一天';

  @override
  String get settingsSystemDefault => '系统默认';

  @override
  String get settingsTimeFormat => '时间格式';

  @override
  String get settingsTime12h => '12 小时制';

  @override
  String get settingsTime24h => '24 小时制';

  @override
  String get settingsDateFormat => '日期格式';

  @override
  String get settingsDefaultDueDate => '默认截止日期';

  @override
  String get settingsNoDefault => '无默认值';

  @override
  String get settingsTimeZone => '时区';

  @override
  String get settingsAccountTitle => '账号';

  @override
  String get settingsAccountSynced => '账号已同步';

  @override
  String get settingsChangePassword => '更改密码';

  @override
  String get settingsChangePasswordSoon => '更改密码功能即将推出';

  @override
  String get settingsManageDevices => '管理设备';

  @override
  String get settingsManageDevicesSoon => '设备管理功能即将推出';

  @override
  String get settingsSignOut => '退出登录';

  @override
  String get settingsResetAppData => '重置应用数据';

  @override
  String get settingsResetTitle => '要重置应用数据吗？';

  @override
  String get settingsResetBody => '这将永久删除所有任务和日历数据，且无法撤销。';

  @override
  String get settingsReset => '重置';

  @override
  String settingsAboutVersion(String version, String build) {
    return '版本 $version（版本号 $build）';
  }

  @override
  String get settingsFaq => '常见问题';

  @override
  String get settingsOpeningFaq => '正在打开常见问题…';

  @override
  String get settingsFeedback => '反馈';

  @override
  String get settingsOpeningFeedback => '正在打开反馈表单…';

  @override
  String get settingsShareApp => '分享应用';

  @override
  String get settingsShareLinkCopied => '分享链接已复制！';

  @override
  String get settingsFollowUs => '关注我们';

  @override
  String get settingsOpeningSocial => '正在打开社交主页…';

  @override
  String get settingsPrivacyPolicy => '隐私政策';

  @override
  String get settingsOpeningPrivacy => '正在打开隐私政策…';

  @override
  String get settingsMadeWith => '由 TaskFlow 团队用 ♥ 打造';

  @override
  String get settingsCopyright => '© 2025 TaskFlow Inc. 保留所有权利。';

  @override
  String get syncProviderGoogleCalendar => 'Google 日历';

  @override
  String get syncProviderOutlookCalendar => 'Outlook 日历';

  @override
  String get syncProviderGoogleDrive => 'Google Drive';

  @override
  String get syncProviderDeviceCalendar => '设备日历';

  @override
  String get syncDeviceCalendarPermissionNeeded => '需要日历权限才能使用设备日历。';

  @override
  String get syncCalendarFallbackName => '日历';

  @override
  String syncCouldNotOpen(String name) {
    return '无法打开$name。';
  }

  @override
  String syncNoOtherCalendars(String name) {
    return '在$name中未找到其他日历。';
  }

  @override
  String syncCouldNotReachRetryLater(String name) {
    return '无法连接$name。将在下次同步时重试。';
  }

  @override
  String syncOneWayUpResult(String name, int created, int updated) {
    return '$name：已添加 $created 个，已更新 $updated 个';
  }

  @override
  String syncOneWayDownResult(String name, int created, int updated) {
    return '$name：已添加 $created 个任务，已更新 $updated 个';
  }

  @override
  String syncOneWayStopTitle(String name) {
    return '停止使用$name？';
  }

  @override
  String get syncOneWayStopUpBody => '任务将不再复制到此日历。已有的活动会保留。';

  @override
  String get syncOneWayStopDownBody => '此日历中的活动将不再复制到应用。已复制的任务会保留。';

  @override
  String get syncStop => '停止';

  @override
  String get syncOneWayIntro => '仅单向复制任务。此功能独立于日历同步，可用于除 TodApp 日历以外的任何日历。';

  @override
  String get syncOneWayUpTitle => '应用 → 日历';

  @override
  String get syncOneWayDownTitle => '日历 → 应用';

  @override
  String get syncOneWayUpSubtitle =>
      '每个任务都会复制到日历。在日历中所做的更改会被覆盖，不会回到应用。该日历中你自己的活动不受影响。';

  @override
  String get syncOneWayDownSubtitle =>
      '每个活动都会变成任务，日历中的更改会同步更新任务。应用从不写入该日历。这些任务不会复制到同一服务商的其他日历，因为那些日历已显示这些活动。';

  @override
  String get syncAddCalendar => '添加日历';

  @override
  String get syncNoneYet => '暂无';

  @override
  String get syncOneWayDownHint => '所选日历中的活动将成为应用中的任务。';

  @override
  String get syncOneWayUpHint => '你的所有任务都会复制到所选日历。';

  @override
  String get syncOneWayNowUp => '当前：应用 → 日历（将被替换）';

  @override
  String get syncOneWayNowDown => '当前：日历 → 应用（将被替换）';

  @override
  String get syncNoWritableCalendars => '没有可写入的日历。';

  @override
  String get syncAdd => '添加';

  @override
  String get syncPermissionGoogleCalendar => '查看你的日历并在其中添加或更改活动';

  @override
  String get syncPermissionGoogleDrive => '保存和恢复你的备份文件';

  @override
  String get syncPermissionOutlookCalendar => '读取和更改你的日历';

  @override
  String syncProblemCancelled(String service) {
    return '$service 登录已取消。';
  }

  @override
  String get syncProblemWhatToDo => '解决方法';

  @override
  String syncProblemDetails(String detail) {
    return '详细信息：$detail';
  }

  @override
  String get syncClose => '关闭';

  @override
  String get syncSignInAgain => '重新登录';

  @override
  String get syncTryAgain => '重试';

  @override
  String syncSignedInAgain(String service) {
    return '已重新登录 $service。';
  }

  @override
  String syncCouldNotSignIn(String service) {
    return '无法登录 $service。请检查网络连接后重试。';
  }

  @override
  String get syncProblemAllowButton => '允许';

  @override
  String get syncProblemAcceptButton => '接受';

  @override
  String syncProblemPermissionTitle(String service) {
    return '$service 需要权限';
  }

  @override
  String syncProblemPermissionBody(String account, String permission) {
    return '你已登录，但 $account 尚未授予此应用“$permission”的权限。如果跳过了权限页面、某个选项未勾选，或应用现在需要新的权限，就会出现这种情况。';
  }

  @override
  String get syncProblemStepSignInAgain => '点按“重新登录”并选择你的账号。';

  @override
  String syncProblemStepKeepPermissions(String account, String button) {
    return '在 $account 页面上，保持所有权限勾选并点按“$button”。';
  }

  @override
  String get syncProblemStepTasksStay => '在此过程中，你的任务会保留在此设备上。';

  @override
  String syncProblemExpiredTitle(String service) {
    return '请重新登录 $service';
  }

  @override
  String syncProblemExpiredBody(String account) {
    return '保存的登录信息已失效。长时间未使用、更改了密码，或在你的 $account 账号中移除了访问权限时，会出现这种情况。';
  }

  @override
  String syncProblemStepApprove(String account) {
    return '在 $account 页面上批准权限。';
  }

  @override
  String get syncProblemStepTasksEventsStay => '你的任务和已保存的活动会保留在此设备上。';

  @override
  String get syncProblemOfflineTitle => '没有网络连接';

  @override
  String syncProblemOfflineBody(String service) {
    return '应用无法连接 $service。没有丢失任何内容，已保存的活动仍会显示。';
  }

  @override
  String get syncProblemStepCheckConnection => '检查 Wi-Fi 或移动数据是否已开启。';

  @override
  String get syncProblemStepTryAgain => '点按“重试”。';

  @override
  String syncProblemOtherTitle(String service) {
    return '$service 未按预期响应';
  }

  @override
  String get syncProblemOtherBody => '出现了应用无法识别的问题。你的任务是安全的。';

  @override
  String syncProblemStepSignOutSupport(String account) {
    return '如果问题持续出现，请在应用中退出 $account，重新登录，并将下方详细信息发送给支持团队。';
  }

  @override
  String get syncStatusTwoWaySubtitle => '双向同步 · TodApp 日历';

  @override
  String syncStatusSyncedSummary(int app, int calendars) {
    return '已同步。应用中 $app 项更改，日历中 $calendars 项。';
  }

  @override
  String syncStatusSyncedWithProblems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已同步，但有 $count 个问题。',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusAllowCalendarAccess => '请在 Android 设置中允许此应用访问日历。';

  @override
  String get syncAgoNever => '从未';

  @override
  String get syncAgoJustNow => '刚刚';

  @override
  String syncAgoMinutes(int count) {
    return '$count 分钟前';
  }

  @override
  String syncAgoHours(int count) {
    return '$count 小时前';
  }

  @override
  String syncAgoDays(int count) {
    return '$count 天前';
  }

  @override
  String get syncStatusErrorSignedOut => '已退出登录。请重新登录';

  @override
  String get syncStatusErrorPermission => '需要权限';

  @override
  String get syncStatusErrorCancelled => '登录已取消';

  @override
  String get syncStatusErrorOther => '出了点问题';

  @override
  String get syncStatusTitle => '同步状态';

  @override
  String get syncSyncing => '正在同步…';

  @override
  String get syncNow => '立即同步';

  @override
  String get syncStatusCalendars => '日历';

  @override
  String get syncStatusNoCalendars => '没有同步任何日历。请在设置中开启日历同步或添加单向日历。';

  @override
  String syncStatusLastOk(String when) {
    return '上次成功同步：$when';
  }

  @override
  String get syncStatusBackgroundSync => '后台同步';

  @override
  String get syncStatusBackgroundTitle => '应用关闭时也同步';

  @override
  String get syncStatusBackgroundSubtitle =>
      '联网时大约每小时一次。需要打开应用才能完成的登录会在你打开应用时重试。';

  @override
  String get syncStatusConflicts => '冲突';

  @override
  String get syncClear => '清除';

  @override
  String get syncStatusConflictsHelp =>
      '当任务同时在应用和日历中被更改时，保留了较新的更改。如有异常，请查看这些记录。';

  @override
  String get syncStatusNoConflicts => '没有冲突。';

  @override
  String get syncFix => '修复';

  @override
  String get syncCalendarSyncTitle => '日历同步';

  @override
  String get syncSelectMethod => '选择同步方式';

  @override
  String get syncCalendarSyncIntro => '将任务连接到日历，让它们显示为活动。你可以启用多个服务商。';

  @override
  String get syncNotSyncedYet => '尚未同步';

  @override
  String syncLastSynced(String when) {
    return '上次同步：$when';
  }

  @override
  String get syncNoCalendarsSelected => '未选择日历';

  @override
  String syncCalendarsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选择 $count 个日历进行同步',
    );
    return '$_temp0';
  }

  @override
  String get syncImportEventsTitle => '导入活动';

  @override
  String get syncImportEventsDescription => '将这些日历中的活动复制到任务列表，成为可编辑的任务。';

  @override
  String get syncImportAction => '导入';

  @override
  String get syncViewOnlyTitle => '仅查看的活动';

  @override
  String get syncViewOnlyDescription => '在任务列表中显示这些日历中的活动，但不导入。';

  @override
  String get syncShowEventsAction => '显示活动';

  @override
  String get syncGooglePageTitle => '同步 Google 日历';

  @override
  String get syncOutlookPageTitle => '同步 Outlook 日历';

  @override
  String get syncDevicePageTitle => '同步设备日历';

  @override
  String syncConnectedAs(String account) {
    return '已连接为 $account';
  }

  @override
  String get syncUnnamedCalendar => '未命名日历';

  @override
  String get syncUnknownAccount => '未知账号';

  @override
  String get syncOnThisDevice => '在此设备上';

  @override
  String get syncDeviceCalendarInSentence => '设备日历';

  @override
  String get syncNoCalendarsFound => '未找到日历';

  @override
  String get syncTasksTitle => '同步任务';

  @override
  String syncTasksDescription(String calendar) {
    return '让任务列表和$calendar保持同步更新。';
  }

  @override
  String get syncTasksToCalendar => '将任务同步到日历';

  @override
  String get syncTasksToCalendarHelp =>
      '同步时会使用新日历“TodApp”。只同步即将到来的任务，不同步过去的任务。';

  @override
  String get syncCalendarAccessBlockedTitle => '日历访问已被阻止';

  @override
  String get syncCalendarAccessBlockedBody => '日历访问被拒绝。请在设置中开启，以便同步你的任务。';

  @override
  String get syncNotNow => '以后再说';

  @override
  String get syncOpenSettings => '打开设置';

  @override
  String get syncCalendarAccessRequiredTitle => '需要日历访问权限';

  @override
  String get syncCalendarAccessRequiredBody => '要将任务与设备日历同步，应用需要访问日历。';

  @override
  String get syncGrantAccess => '授予权限';

  @override
  String get syncNoCalendarsOnDevice => '此设备上未找到日历。';

  @override
  String get syncDeviceCalendarAccessFailed => '无法访问设备日历。请重试。';

  @override
  String get syncProviderDeviceCalendarTitle => '设备日历';

  @override
  String get syncConnected => '已连接';

  @override
  String get syncNotConnected => '未连接';

  @override
  String get syncDeviceCardDescription => '将任务与设备自带的日历应用同步。';

  @override
  String get syncNoGoogleCalendars => '此账号中未找到 Google 日历。';

  @override
  String get syncGoogleCardDescription => '将任务作为活动推送到 Google 日历。更改会自动同步。';

  @override
  String get syncOutlookAccount => 'Outlook 账号';

  @override
  String get syncNoOutlookCalendars => '此账号中未找到 Outlook 日历。';

  @override
  String get syncOutlookCardDescription => '将任务与你的 Microsoft Outlook 日历同步。';

  @override
  String get syncEnableSync => '启用同步';

  @override
  String get syncManage => '管理';

  @override
  String get syncUntitledEvent => '无标题活动';

  @override
  String get syncBackupNever => '从未';

  @override
  String get syncBackupFinished => '备份完成。';

  @override
  String get syncNoBackupFound => '在此账号的 Google Drive 中未找到备份。';

  @override
  String get syncRestoreTitle => '恢复备份？';

  @override
  String syncRestoreBody(int backupCount, int currentCount, int days) {
    return '备份中有 $backupCount 个任务，将替换此手机上的 $currentCount 个任务。备份之后添加的任务会被删除，也会从已同步的日历中删除；它们会在“最近删除”中保留 $days 天。';
  }

  @override
  String syncRestoreBodyDated(
    String date,
    int backupCount,
    int currentCount,
    int days,
  ) {
    return '$date 的备份中有 $backupCount 个任务，将替换此手机上的 $currentCount 个任务。备份之后添加的任务会被删除，也会从已同步的日历中删除；它们会在“最近删除”中保留 $days 天。';
  }

  @override
  String get syncRestore => '恢复';

  @override
  String syncRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已恢复 $count 个任务。',
    );
    return '$_temp0';
  }

  @override
  String syncRestoreFailed(String error) {
    return '无法恢复备份：$error';
  }

  @override
  String get syncWhichBackup => '选择哪个备份？';

  @override
  String get syncLatestBackup => '最新备份';

  @override
  String syncBackupTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个任务',
    );
    return '$_temp0';
  }

  @override
  String get syncDailyCopy => '每日副本';

  @override
  String get syncSignOut => '退出登录';

  @override
  String get syncSignInWithGoogle => '使用 Google 登录';

  @override
  String get syncNotSignedIn => '未登录！';

  @override
  String get syncBackup => '备份';

  @override
  String get syncAutoBackupTitle => '自动备份到 Google Drive';

  @override
  String syncAutoBackupSubtitle(int days) {
    return '每天将任务备份到 Google Drive 一次，即使应用已关闭。保留最近 $days 天的备份。';
  }

  @override
  String get syncLastBackup => '上次备份';

  @override
  String get taskEditCreateTaskButton => '创建任务';

  @override
  String get taskEditApply => '应用';

  @override
  String get taskEditTitleNew => '新建任务';

  @override
  String get taskEditTitleEdit => '编辑任务';

  @override
  String get taskEditFromTemplate => '从模板';

  @override
  String get taskEditNameLabel => '任务名称或提示文本';

  @override
  String get taskEditNameHint => '要做什么？';

  @override
  String get taskEditNoteLabel => '任务备注';

  @override
  String get taskEditNoteHint => '添加详细信息（可选）';

  @override
  String get taskEditSubtasks => '子任务';

  @override
  String get taskEditAddSubtask => '添加子任务';

  @override
  String get taskEditAddSubtaskTitle => '添加子任务';

  @override
  String get taskEditEditSubtask => '编辑子任务';

  @override
  String get taskEditSubtaskName => '子任务名称';

  @override
  String get taskEditSelectDueDate => '选择截止日期';

  @override
  String get taskEditSelectDueTime => '选择截止时间';

  @override
  String taskEditDueDateValue(String date) {
    return '截止日期：$date';
  }

  @override
  String taskEditDueTimeValue(String time) {
    return '截止时间：$time';
  }

  @override
  String get taskEditAdd => '添加';

  @override
  String get taskEditDueDate => '截止日期';

  @override
  String get taskEditCalendarMonth => '月';

  @override
  String get taskEditCalendarTwoWeeks => '2周';

  @override
  String get taskEditCalendarWeek => '周';

  @override
  String get taskEditSetTime => '设置时间';

  @override
  String get taskEditStarTask => '为此任务加星标';

  @override
  String get taskEditRemindBefore => '提前提醒';

  @override
  String get taskEditRepeat => '重复';

  @override
  String get taskEditPriority => '优先级';

  @override
  String get taskEditCategory => '分类';

  @override
  String get taskEditCategoryNone => '无';

  @override
  String get taskEditCategoryWork => '工作';

  @override
  String get taskEditCategoryPersonal => '个人';

  @override
  String get taskEditCategoryStudy => '学习';

  @override
  String get taskEditCategoryOthers => '其他';

  @override
  String get taskEditReminderMinutes => '分钟';

  @override
  String get taskEditReminderHours => '小时';

  @override
  String get taskEditReminderDays => '天';

  @override
  String get taskEditReminderWeeks => '周';

  @override
  String get taskEditReminderNone => '无';

  @override
  String get taskEditRepeatNone => '不重复';

  @override
  String get taskEditRepeatDaily => '每天';

  @override
  String get taskEditRepeatWeekly => '每周';

  @override
  String get taskEditRepeatMonthly => '每月';

  @override
  String get taskEditRepeatYearly => '每年';

  @override
  String get taskEditRepeatCustom => '自定义…';

  @override
  String get taskEditRuleDaily => '每天';

  @override
  String taskEditRuleEveryNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 天',
    );
    return '$_temp0';
  }

  @override
  String get taskEditRuleEveryWeekday => '每个工作日';

  @override
  String taskEditRuleWeeklyOn(String days) {
    return '每周 $days';
  }

  @override
  String taskEditRuleEveryNWeeksOn(int count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 周 $days',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleMonthlyOnNth(String ordinal, String weekday) {
    return '每月$ordinal$weekday';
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
      other: '每 $count 个月的$ordinal$weekday',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleMonthlyOnDay(int day) {
    return '每月$day日';
  }

  @override
  String taskEditRuleEveryNMonthsOnDay(int count, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 个月的$day日',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleYearlyOn(String date) {
    return '每年$date';
  }

  @override
  String taskEditRuleEveryNYearsOn(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 年的$date',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleTimes(int count, String rule) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$rule，共 $count 次',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleUntil(String rule, String date) {
    return '$rule，直到$date';
  }

  @override
  String get taskEditOrdinal1 => '第1个';

  @override
  String get taskEditOrdinal2 => '第2个';

  @override
  String get taskEditOrdinal3 => '第3个';

  @override
  String get taskEditOrdinal4 => '第4个';

  @override
  String get taskEditOrdinalLast => '最后一个';

  @override
  String get taskEditCustomRepeat => '自定义重复';

  @override
  String taskEditEveryNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 周',
    );
    return '$_temp0';
  }

  @override
  String taskEditEveryNMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 个月',
    );
    return '$_temp0';
  }

  @override
  String taskEditEveryNYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每 $count 年',
    );
    return '$_temp0';
  }

  @override
  String get taskEditFewer => '减少';

  @override
  String get taskEditMore => '增加';

  @override
  String taskEditOnDay(int day) {
    return '$day日';
  }

  @override
  String taskEditOnNthWeekday(String ordinal, String weekday) {
    return '$ordinal$weekday';
  }

  @override
  String get taskEditEnds => '结束';

  @override
  String get taskEditNever => '永不';

  @override
  String get taskEditOnADate => '在某日期';

  @override
  String taskEditOnDate(String date) {
    return '于 $date';
  }

  @override
  String taskEditAfterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次后',
    );
    return '$_temp0';
  }

  @override
  String taskEditNextDates(String dates) {
    return '接下来：$dates';
  }

  @override
  String get taskEditDone => '完成';

  @override
  String get taskEditAiNotSetUp => '此版本尚未设置 AI。';

  @override
  String get taskEditAiTurnedOff => 'AI 暂时已关闭，请稍后再试。';

  @override
  String get taskEditAiSuggestionsFailed => '无法获取建议，请检查网络连接。';

  @override
  String get taskEditTryAgain => '重试';

  @override
  String get taskEditThinkingOfSteps => '正在构思步骤…';

  @override
  String get taskEditNoNewSteps => '没有建议新的步骤。';

  @override
  String taskEditStepsSuggestedFor(String name) {
    return '为“$name”建议的步骤。取消勾选不需要的步骤。';
  }

  @override
  String taskEditAddSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '添加 $count 个步骤',
    );
    return '$_temp0';
  }

  @override
  String taskEditStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个步骤',
    );
    return '$_temp0';
  }

  @override
  String get taskEditCreateFromTemplate => '从模板创建';

  @override
  String get taskEditNoTemplates => '还没有模板。长按任务并选择“保存为模板”。';

  @override
  String get taskEditDeleteTemplate => '删除模板';

  @override
  String get taskEditDeleteRepeatingTask => '删除重复任务';

  @override
  String get taskEditEditRepeatingTask => '编辑重复任务';

  @override
  String taskEditRepeatingTaskTitle(String action) {
    return '重复任务：$action';
  }

  @override
  String get taskEditThisOccurrence => '仅此一次';

  @override
  String get taskEditThisAndFollowing => '此次及之后';

  @override
  String get taskEditAllOccurrences => '全部';

  @override
  String get taskEditDelete => '删除';

  @override
  String get taskEditNewCategoryName => '新分类名称';

  @override
  String get taskEditAddCategory => '添加分类';

  @override
  String get taskEditHideCategory => '隐藏分类';

  @override
  String get taskEditUnhideCategory => '显示分类';

  @override
  String get taskEditEditCategory => '编辑分类';

  @override
  String get taskEditCategoryName => '分类名称';

  @override
  String get taskEditUnhide => '显示';

  @override
  String get taskEditClose => '关闭';

  @override
  String taskEditFileBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 字节',
    );
    return '$_temp0';
  }

  @override
  String taskEditPlanOnToday(String name) {
    return '“$name”已移到今天';
  }

  @override
  String taskEditPlanMovedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 个任务移到今天',
    );
    return '$_temp0';
  }

  @override
  String taskEditPlanMovedTo(String name, String date) {
    return '“$name”已移到$date';
  }

  @override
  String get taskEditPlanNoDate => '无日期';

  @override
  String get taskEditGoodMorning => '早上好';

  @override
  String get taskEditGoodAfternoon => '下午好';

  @override
  String get taskEditGoodEvening => '晚上好';

  @override
  String get taskEditPlanSuggested => '建议';

  @override
  String get taskEditPlanSuggestedHint => '即将到来或没有日期的任务。要挪一个到今天吗？';

  @override
  String get taskListUpcoming => '即将到来';

  @override
  String get taskListMissed => '已错过';

  @override
  String get taskListPast => '过去';

  @override
  String get taskListNoDate => '无日期';

  @override
  String taskListTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个任务',
    );
    return '$_temp0';
  }

  @override
  String get taskListEmpty => '这里没有任务';

  @override
  String get taskListEmptyHint => '点按 + 添加';

  @override
  String get taskListNoCompletedTasks => '没有已完成的任务';

  @override
  String taskListMoveToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '将 $count 个移到今天',
    );
    return '$_temp0';
  }

  @override
  String taskListMovedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已将 $count 个任务移到今天',
    );
    return '$_temp0';
  }

  @override
  String get taskListHideCompleted => '隐藏已完成';

  @override
  String get taskListShowCompleted => '显示已完成';

  @override
  String get taskListUrgentBanner => '有紧急任务需要处理 — 点按查看';

  @override
  String taskListSyncing(String percent) {
    return '正在同步 $percent%';
  }

  @override
  String taskListTemplateSaved(String name) {
    return '已保存模板“$name”。长按 + 即可使用。';
  }

  @override
  String taskListStepsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已添加 $count 个步骤',
    );
    return '$_temp0';
  }

  @override
  String get taskListNoCalendarEventsToday => '今天没有日历活动';

  @override
  String get taskListPendingPriorityTasks => '待处理的优先任务';

  @override
  String get taskListHighPriority => '高优先级';

  @override
  String get taskListMediumPriority => '中优先级';

  @override
  String taskListDue(String date) {
    return '截止：$date';
  }

  @override
  String get taskListSyncOffline => '你已离线。正在显示已保存的日历活动。';

  @override
  String get taskListFix => '修复';

  @override
  String get taskListRetry => '重试';

  @override
  String taskListSyncNeedsPermission(String service) {
    return '$service 需要权限。点按“修复”以授予权限。';
  }

  @override
  String taskListSyncSignInExpired(String service) {
    return '$service 登录已过期。点按“修复”重新登录。';
  }

  @override
  String taskListSyncFailed(String service) {
    return '$service 无法同步。点按“修复”查看详情。';
  }

  @override
  String get taskListTemplateKeeps => '保留名称、备注、类别、优先级、提醒和重复设置。';

  @override
  String taskListTemplateKeepsSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '保留名称、备注、$count 个步骤、类别、优先级、提醒和重复设置。',
    );
    return '$_temp0';
  }

  @override
  String get taskListYesterday => '昨天';

  @override
  String taskListStarred(String name) {
    return '已为“$name”加星标';
  }

  @override
  String taskListUnstarred(String name) {
    return '已取消“$name”的星标';
  }

  @override
  String taskListNext(String day) {
    return '下次：$day';
  }

  @override
  String taskListMissedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '错过 $count 次',
    );
    return '$_temp0';
  }

  @override
  String taskListStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '连续 $count 次',
    );
    return '$_temp0';
  }

  @override
  String get taskListSortAToZ => 'A 到 Z';

  @override
  String get taskListSortZToA => 'Z 到 A';

  @override
  String get taskListSortCreatedAsc => '创建日期 ↑';

  @override
  String get taskListSortCreatedDesc => '创建日期 ↓';

  @override
  String get taskListSortDueAsc => '截止日期 ↑';

  @override
  String get taskListSortDueDesc => '截止日期 ↓';

  @override
  String get taskListSortStarredFirst => '星标优先';

  @override
  String get taskListSortNonStarredFirst => '无星标优先';

  @override
  String get taskListSortManual => '手动';

  @override
  String get taskListGroupDefault => '默认';

  @override
  String get taskListGroupByDay => '按日';

  @override
  String get taskListGroupByMonth => '按月';

  @override
  String get taskListGroupByYear => '按年';

  @override
  String get taskListCompleted => '已完成';

  @override
  String get taskListPending => '待完成';

  @override
  String get taskListFilterDate => '日期：';

  @override
  String get taskListFilterSelectedDates => '所选日期';

  @override
  String get taskListFilterBefore => '之前';

  @override
  String get taskListFilterAfter => '之后';

  @override
  String get taskListFilterSelectDates => '选择日期：';

  @override
  String get taskListFilterFeatures => '条件：';

  @override
  String get taskListFilterApply => '应用';

  @override
  String taskListFilterBeforeDate(String date) {
    return '$date之前';
  }

  @override
  String taskListFilterAfterDate(String date) {
    return '$date之后';
  }

  @override
  String get taskListFilteredTasks => '筛选的任务';

  @override
  String get taskListNoFiltersApplied => '未应用筛选';

  @override
  String get taskListNoTasksFound => '未找到任务';

  @override
  String get taskListTryAdjustingFilters => '试试调整筛选条件';

  @override
  String get taskListCalendarEvents => '日历活动';

  @override
  String taskListCalendarEventsCount(int count) {
    return '日历活动 ($count)';
  }

  @override
  String get taskListSearchHint => '搜索...';

  @override
  String get aiButtonGenerated => '已成功生成任务';

  @override
  String get aiButtonNetworkError => '出了点问题。请检查网络连接。';

  @override
  String get settingsTimeZoneAutomatic => '自动（手机时区）';

  @override
  String settingsTimeZoneAutoBadge(String zone) {
    return '自动 · $zone';
  }

  @override
  String settingsTimeZoneChanged(String zone) {
    return '现在按 $zone 显示时间，提醒已相应调整。';
  }

  @override
  String get aiAppCheckFailed =>
      'AI 无法验证此应用。请在 Firebase App Check 中注册此设备，或关闭 AI Logic 的 App Check 强制执行。';

  @override
  String get aiQuotaReached => 'AI 已达到使用上限，请稍后再试。';

  @override
  String get aiBusy => 'AI 当前繁忙，请一分钟后再试。';

  @override
  String aiAddDoneQuota(String name) {
    return '已在不使用 AI 的情况下添加“$name”（已达到 AI 使用上限）';
  }

  @override
  String aiAddDoneBusy(String name) {
    return '已在不使用 AI 的情况下添加“$name”（AI 繁忙）';
  }

  @override
  String get aiTimedOut => 'AI 响应时间过长，请重试。';

  @override
  String get aiAddInBackground => '正在用 AI 添加… 完成后会收到通知。';

  @override
  String get notifChannelMessages => '应用消息';

  @override
  String get notifChannelMessagesDesc => '后台操作的结果，例如 AI 添加';
}
