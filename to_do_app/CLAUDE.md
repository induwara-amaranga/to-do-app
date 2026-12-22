# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project layout

The Flutter project root is **not** the repo root — it's the `to_do_app/` subdirectory:

```
<repo root>/
  to_do_app/          <- pubspec.yaml, lib/, android/, etc. live here
```

Run every command below from inside `to_do_app/`.

## Commands

```bash
flutter pub get                 # install dependencies
flutter analyze                 # must show no warnings (CI fails on them)
flutter test                    # unit/widget suite under test/
flutter devices                 # list available run targets
flutter run -d <device-id>      # run on a device/emulator
flutter build apk --debug       # Android debug build
```

`flutter test` runs the suite under `test/` (models, utils, services, Hive
database, providers, components, and `TaskPage`). Shared fixtures live in
`test/helpers/test_data.dart` (`makeTask`, `TestDb` for a real Hive box in a
temp dir, `initTestTimeZone`). Calendar sync logic is covered under `test/sync/` with
in-memory fake calendars; the real adapters, sign-in and notification
scheduling are not (they need platform channels). Tests tagged `skip:`
document known bugs.

`integration_test/sync_device_test.dart` runs the real adapters and engine
against real calendars on a device; each provider runs only when given a
dedicated test calendar by name, e.g.
`flutter test integration_test/sync_device_test.dart -d <id> --dart-define=GOOGLE_TEST_CALENDAR="ToDo test"`
(also `OUTLOOK_TEST_CALENDAR`, `LOCAL_TEST_CALENDAR`).

CI (`.github/workflows/flutter.yml` at the repo root) runs `flutter analyze
--no-fatal-infos` and `flutter test --exclude-tags performance` on Flutter
3.50.2; bump `flutter-version` there when upgrading locally. Analyzer
warnings fail CI, so keep the tree warning-free.

Crash reporting: `CrashReporting` (`services/crash_reporting.dart`,
Firebase Crashlytics). `installHandlers()` runs first in `main()`; errors
before Firebase is up are queued (max 20) and sent when `FirebaseSetup`
calls `attach()`. Release builds only; no PII. `AppStartup.guard` reports
the errors it swallows.

**Gradle memory gotcha**: `android/gradle.properties` requests
`org.gradle.jvmargs=-Xmx8G`. On a memory-constrained machine this makes the
Gradle daemon OOM-crash with "Gradle build daemon disappeared unexpectedly."
If that happens, lower `-Xmx` (and `MaxMetaspaceSize`/`ReservedCodeCacheSize`
proportionally) rather than assuming the app code is at fault.

Firebase (replaced Supabase): only used for AI, through Firebase AI Logic
(`firebase_ai`, Gemini Developer API). `FirebaseSetup.init`
(`services/firebase_setup.dart`) starts Firebase and App Check in the
background and never throws; `lib/firebase_options.dart` holds the Android options of project
`to-do-app-a294b` (from `android/app/google-services.json`); on platforms it
does not cover, the AI features throw `AiNotSetUpException` (shown as "AI
isn't set up"). `AiTaskService`
(`services/ai_task_service.dart`) returns the old Edge Function shape
`{success, tasks: [...]}`. Model, prompt template and an off switch come
from Remote Config via `AiSettings` (`services/ai_settings.dart`: keys
`ai_enabled`, `ai_model`, `ai_prompt` with `{goal}`/`{timeframe}`/`{now}`);
built-in defaults apply when Remote Config is unavailable, bad values are
ignored, and `--dart-define=AI_MODEL=...` overrides the model.
Default model `gemini-4-hydrogen` (`gemini-3.5-flash` was often
"overloaded"); requests use a low thinking level and a 60 s timeout
(`AiTimeoutException`). App Check: release builds use Play Integrity, debug
builds the debug provider (token in logcat, register it in Firebase ›
App Check). `firebase_ai` aborts a request when the App Check token cannot
be fetched, so `AiTaskService` then retries once through a second Firebase
app without App Check (`ai-without-app-check`); Firebase accepts that only
while App Check is not enforced for AI Logic, otherwise
`AiAppCheckException` is shown. Usage-limit errors (`QuotaExceeded`, 429, RESOURCE_EXHAUSTED) become `AiQuotaException` and pause AI calls for `AiTaskService.quotaPause` (5 min; callers fail fast, AI add uses the parser); overloaded/503 errors become `AiBusyException`. `AiTaskService.messageFor` gives the user-facing text and `ClipboardTaskResult.doneMessage` says why AI add went without AI.

## Architecture

### Data layer: Hive + hand-written adapters

Persistence is local-only via `hive`/`hive_flutter`. Despite `hive_generator`
and `build_runner` being listed in `pubspec.yaml`, **no code generation is
used** — there are no `part '*.g.dart'` files and no `@HiveType`/`@HiveField`
annotations. The `TypeAdapter` subclasses (`TaskAdapter`, `SubTaskAdapter`,
`CalendarEventAdapter`) are written by hand directly inside
`lib/models/task.dart`, `sub_task.dart`, and `calendar_event.dart`. Don't run
`build_runner` expecting it to regenerate anything.

Hive boxes (opened in `ToDoDataBase.openBoxes()`, `lib/data/database.dart`):
`tasks` (`Task`), `localCalTasks`/`googleCalTasks`/`outlookCalTasks`
(`CalendarEvent`), `meta` (settings, categories, sync config), `fileMetaBox`,
`syncLinks`, `deletedTasks` (Recently deleted, plain maps).

Schema migrations are tracked via `kCurrentSchemaVersion` and
`ToDoDataBase.runMigrations()`. There's also a one-time legacy path,
`_migrateLegacyMyBox()`, that imports data from a pre-typed-model Hive box
called `mybox` if one is still present on disk.

### `Task` vs `CalendarEvent` — deliberately separate models

Both live under `lib/models/` and share most fields (name, completed,
dueDate/dueTime, category, priority, repeatType, reminder settings,
subtasks, source, completedAt), but are **not** unified. The key structural
difference: `Task.remoteEventIds` is a 3-element list `[localEventId,
googleEventId, outlookEventId]`, while `CalendarEvent.remoteEventId` is a
single `String`. Conflating the two previously caused data loss across a
schema version bump — see the doc comments in `calendar_event.dart`. In
short: `Task` = user-editable to-do items (one Hive box); `CalendarEvent` =
read-only entries pulled in from calendar sync (one box per provider).

### Central state: `ToDoDataBase` + `DataProvider`, accessed two ways at once

`main.dart` creates a single global `ToDoDataBase db` and loads it at
startup. Widgets reach it through **two parallel paths that point at the
same underlying object**:

1. Passed directly as a constructor arg (`db`) to most pages/components.
2. Wrapped in `DataProvider` (a `ChangeNotifier`) registered in the top-level
   `MultiProvider` in `main.dart`, reachable via `context.watch<DataProvider>()`.

`DataProvider` exposes typed getters (`tasks`, `localEvents`, `googleEvents`,
`outlookEvents`, `categories`) that return the *same list references* as
`db.toDoList` etc. — not copies — plus a few mutation helpers (`addTask`,
`deleteTaskAt`, `reorderTasks`, `persistToDoList`, `persistAll`,
`persistCategories`). In practice, most CRUD in `task_page.dart` and
`calendar_page.dart` still mutates `db.toDoList` directly (via `setState`)
rather than going through `DataProvider`'s helpers — that's the current,
intentional-if-inconsistent pattern; match whichever style the surrounding
code in a given file already uses rather than "fixing" it in isolation.

### Calendar sync (git-style, `lib/sync/`)

The app's task list is the hub (single source of truth); each provider's
"TodApp" calendar (`SyncCalendarName`; an existing legacy "ToDoList" calendar is reused) is a remote. `SyncEngine` (`lib/sync/sync_engine.dart`,
installed in `main.dart`) runs fetch → three-way merge → push per remote:

- `SyncLink` rows (Hive box `syncLinks`, `db.links`) map a task to its event
  in one calendar and hold the **merge base**: the synced fields both sides
  had after the last successful sync. `mergeFields` (`merge.dart`) compares
  base / app / calendar per field; only fields changed on both sides
  conflict. A task whose fields differ from its base *is* a pending change,
  so failures retry on the next run and one calendar never blocks another.
- Adapters implement `CalendarRemote`: `google_remote.dart`,
  `outlook_remote.dart`, `local_remote.dart`. Every event carries the app's
  task id (Google private extended property, Outlook single-value extended
  property, Android `[todo:<id>]` description line), so reinstalls and
  re-enabling sync match events instead of duplicating them.
- Screens never push to calendars directly: call
  `SyncEngine.requestSoon()` (or `CordinateCalendars.*`, which wraps it)
  after changing tasks. Deleted tasks sit in `db.pendingDeleteIds` during
  the Undo window so the engine leaves their events alone.
- `Task.remoteEventIds` is legacy: only the v4 migration reads it.
- The `*CalTasks` boxes now cache **view-only** calendars only
  (`refreshViewOnlyCalendars` in each `*_calendar_service.dart`); the
  TodApp calendar is never cached there, and `db.isForeignEvent` filters
  out any linked event, so a task is never shown twice.

- **One-way calendars** (`db.oneWayCalendars`, `OneWayCalendar` in
  `sync_models.dart`, UI `pages/one_way_calendars_page.dart`, reached from
  Settings) are separate from two-way sync and use any calendar except the
  TodApp one. The same engine runs them: `_mirrorDown` (calendar → app,
  never writes to the calendar) before the two-way rounds, `_mirrorUp` (app →
  calendar, overwrites calendar edits, touches only events carrying the app's
  marker) after. Their links use `remote = "<up|down>:<provider>:<calendarId>"`
  so they never mix with two-way links. Tasks that came down from a provider
  are not pushed to that provider's other calendars (it already shows them).

- **Sync status** (`pages/sync_status_page.dart`, Settings › Sync Status):
  the engine records per calendar key the last success and last error
  (`SyncStatus`, `db.syncStatuses`; error kind from the injected
  `classifyError`) and keeps settled conflicts (`db.syncConflicts`, last 30).
  Recording never throws into a sync.
- **Reminders a sync moves**: `_dropReminders` cancels them and queues the
  task id in `db.remindersToReschedule`; `ReminderRescheduler.run`
  (`services/reminder_rescheduler.dart`) schedules them again after each sync,
  at startup and on resume, without a permission prompt.
- **Background sync** (`services/background_sync.dart`, Android only,
  `workmanager`): an hourly job (`db.backgroundSync`, on by default) runs the
  same engine (`SyncSetup.createEngine(background: true)`: no permission
  prompts, errors not recorded). The app and a background run must never
  have the Hive boxes open together: they find each other via
  `IsolateNameServer` (`todo_app_ui` / `todo_app_background_sync`) with a
  ping that removes registrations of dead isolates. The app stops a running
  background sync (engine `shouldStop`) and waits before `openBoxes()`; a
  background run that finds the app alive asks it to sync instead.

### Repeating tasks

A repeating task is ONE `Task`: `rrule` (RFC 5545 subset, `recurrence.dart`),
`seriesStart` (anchor, UTC), `exDates` (removed occurrences) and `doneDates`
(completed occurrences, app-only). `dueDate`/`dueTime` hold the next pending
occurrence and roll forward on completion (`RepeatSeries` in
`repeat_series.dart`); occurrences are computed, never copied. Rules are
evaluated on local wall time (`tz.local`). `repeatType` is kept as a coarse
label for older screens. Schema v4 folded the old per-occurrence copies
(`source == "repeat"`) into their series.

On the task list (Default grouping only) `OccurrenceList.expand`
(`services/occurrence_list.dart`) spreads a series over the groups: up to
50 missed and 50 upcoming open occurrences (all of today's), or in the
completed view its done occurrences. The series stands for its due
occurrence; other rows are unsaved copies, and `OccurrenceList.of(row)`
gives their series and day (tick/untick/delete act on that day, edit and
star on the series). The calendar page shows every occurrence via
`RepeatSeries.occursOn` instead.

Auth is split from sync: `AuthProvider` (`lib/providers/auth_provider.dart`)
is just a thin bag of sign-in booleans + display name for the UI to watch.
The actual OAuth flows live in `services/google_sign.dart` (Google Sign-In +
Calendar API) and `services/outlook_sign.dart` (MSAL), which call back into
`AuthProvider` to update state. `CalendarSyncProvider` is unrelated to auth —
it only tracks sync-in-progress/percentage for the UI spinner.

### Google Drive backup

`DriveBackup` (`services/drive_backup.dart`) uploads a JSON snapshot
(`BackupCodec` in `data/backup.dart`: tasks + categories only, nothing
device-specific) to `ToDoListData/todo_backup.json`, updated in place.
Restore replaces tasks and categories, keeps sync links (calendars follow on
the next sync; events are matched by task id) and reschedules reminders. It
still reads the very old `mybox.hive` backups. Every backup also writes a
dated copy `todo_backup_YYYY-MM-DD.json` (one per day, newest
`GoogleDriveService.keepCopies` = 7 kept); Restore offers the latest backup
or a dated copy, and tasks a restore removes go to Recently deleted.
Optional daily auto-backup (`db.autoBackup`, `db.lastBackupAt`) runs at
launch and, on Android, from a WorkManager job (`BackgroundSync.runBackup`,
task `todo.autoBackup`, every 6 h, uploads when 20 h have passed). Both
background jobs share `_runWithBoxes`: a run that finds the app alive asks
it to do the work (`'sync'` / `'backup'` commands), and a run that finds
the other job alive skips. Never upload or overwrite live Hive files.

### Importing events (calendar pages, .ics)

"Import events" (Google / Outlook / device calendar pages) and "Import
(.ics)" both go through `CalendarImport` (`services/calendar_import.dart`).
Sources produce `RemoteEvent`s like two-way sync does, via
`ImportableRemote.listForImport` (`sync_models.dart`, implemented by the
three remotes) or `IcsReader` (`services/ics_reader.dart`): one event per
series with its real RRULE and removed dates (Google: EXDATE plus cancelled
occurrences; Outlook: instances of the next year compared with the rule;
Android: occurrences in the window grouped by event id, missing dates
removed, COUNT turned into UNTIL), and moved occurrences as one-off events.
`CalendarImport.forImport` keeps only what is ahead and re-anchors a series
at its next occurrence (COUNT reduced), so nothing shows as missed; tasks are
made with `TaskFields.newTaskFrom`. `db.importedEvents`
(`source|calendarId|eventId` → task id) makes re-imports skip events whose
task still exists. The old per-provider `importEventsToDB` functions are gone.

### Recently deleted, export, app lock

- **Recently deleted** (`models/deleted_task.dart`, `db.addToBin` /
  `deletedTasks` / `restoreFromBin` / `purgeBin`, UI
  `pages/recently_deleted_page.dart`, from the drawer and Settings › Data &
  privacy): every delete path copies the task into the bin first (task page
  and calendar page deletes, `DataProvider.deleteTaskAt`, the sync engine's
  `_deleteTask` with the calendar it came from, backup restore). Entries
  older than `ToDoDataBase.binDays` (30) are purged at launch. Restore puts
  the task back with its id, forgets stale links, and the next sync
  re-links its events by the stored task id or writes new ones. Undo
  removes the bin copy. Remove Past Tasks and Reset app data do not use
  the bin (Reset empties it).
- **Export** (`services/task_export.dart`): pure `toCsv` (local times, BOM,
  formula-safe cells) and ICS (`VEVENT` per dated task, UTC times, same
  30-minute length as synced events, RRULE with UTC `UNTIL`, EXDATE,
  folded lines); `share` writes a temp file and opens the share sheet.
- **App lock** (`db.appLock`, `services/app_lock.dart` over `local_auth`,
  `components/lock_gate.dart` in `MaterialApp.builder`): uses the phone's
  biometrics or screen lock (no app PIN). Locks at launch and after more
  than `AppLock.relockAfter` (1 min) in the background; turning it on or off
  needs a successful unlock. Requires `MainActivity` to extend
  `FlutterFragmentActivity` and the `USE_BIOMETRIC` permission. Hive boxes
  are not encrypted.

### Notifications

`NotificationService` (`lib/services/notification_service.dart`) builds four
fixed Android notification channels (High/Medium/Low/default priority).
Channel IDs are derived from a hash of the currently-picked ringtone URI,
because **Android notification channels are immutable once created** —
changing a channel's sound requires a new channel id, not an update to the
existing one. Full-screen (high-priority, "alarm-like") reminders use the
alarm ringtone setting; everything else uses the notification ringtone
setting. Repeating reminders use `zonedSchedule` with
`matchDateTimeComponents`. Three always-on daily notifications (morning
plan / evening review / task overview) use fixed notification IDs
(`900001`–`900003`) specifically so rescheduling is idempotent — flipping a
setting cancels-and-replaces that one notification instead of piling up
duplicates.

Reminders use exact alarms only when Android allows it
(`NotificationService.scheduleMode`; Android 14+ denies the permission by
default, and an exact schedule then failed silently), otherwise inexact.
After that fix all reminders are scheduled again once (`db.remindersRebuilt`).

Working without opening the app (all Android):
- Reminder **Done** (`showsUserInterface: false`): the background handler
  queues it (`WidgetService.enqueueDone`, key `pending_done`) and calls
  `BackgroundSync.runWidgetQueue`, like a Today-widget tick.
- `BackgroundSync.runWidgetQueue` / `runAiAdd` use `_runWithBoxes`: the
  running app does the work (port command `widget` / `aiadd` + text),
  otherwise a short background run opens Hive (waiting if another run has
  it) and applies it; background runs use the user's language.
- **AI add widget**: tap opens `ClipboardAddActivity` (Kotlin, invisible;
  only a focused app may read the clipboard), which sends
  `todoapp://aiadd?text=` to `widgetTapped`; that queues a WorkManager job
  (`todo.aiAdd`, `BackgroundSync.enqueueAiAdd`) so Android does not freeze
  the process mid-request; `AiAddService.add` reads the text (AI or the
  parser), saves it via `TaskCreator` and posts an "Added ..." notification.
  Widgets cannot use long-press (the launcher owns it).

Reminder notifications carry a JSON `ReminderPayload` (task id, ids of all
its reminders; older `[a, b]` list payloads are still read) and three
buttons: Done (opens the app; `NotificationService.onMarkDone`, set by the
main `TaskPage`, or `pendingDoneTaskId` until it is), Snooze 10 min and
Tomorrow (handled in the background isolate, plugin only, never Hive; the
snoozed reminder uses `ReminderPayload.snoozeIdFor(taskId)`). Use
`NotificationService.cancelTaskReminders(task)` to cancel a task's
reminders (it includes the snooze id), and `scheduleTaskReminders` to
schedule without a screen.

The native side: `android/app/.../MainActivity.kt` exposes a custom
`MethodChannel` (`com.southsft.todapp/ringtone`) wrapping Android's
`RingtoneManager` picker UI, called from `lib/components/ringtone_picker.dart`.

### Quick add and overdue

`QuickAddParser` (`services/quick_add_parser.dart`) is a local English parser
for the task sheet ("Gym every Mon and Wed 7pm" → title, date, time, RRULE);
the sheet shows what it understood and fills the fields only on Apply. The
AI button stays the fallback. `OverdueService` moves open one-off tasks due
before today (user's zone) to today at the same time, with Undo; its button
sits on the task list's "missed" group. Default grouping compares wall-clock
dates in `tz.local`, not the stored UTC dates.

Which day a task is due on (user's zone; a date without a time is taken as
written) and moving it to another day go through `TaskDays`
(`utils/task_days.dart`); grouping, overdue and the daily plan all use it.

### Daily plan, templates, AI steps

- `DailyPlanPage` (`pages/daily_plan_page.dart`, logic in
  `services/daily_plan_service.dart`): today / overdue / up to 5 suggestions
  (one-off tasks due within 7 days or undated; starred and high priority
  first), with "Do today", "All to today" and Move. Opened by the morning
  plan notification (payload `NotificationService.dailyPlanPayload`, routed
  via `onOpenDailyPlan` / `pendingOpenDailyPlan` to the main `TaskPage`) and
  from the drawer.
- Templates (`models/task_template.dart`, meta key `taskTemplates`):
  everything but the due date, subtasks unticked. Saved from a task's ⋮
  menu; used from "From template" in the new-task sheet or by long-pressing
  the + button (adds the task at once, due on the default due day).
- "Split into steps" (task ⋮ menu): `AiBreakdown` asks the existing AI
  endpoint (`AiTaskService`) and reads `tasks[0].subtasks`; the user ticks
  which to keep in `SplitStepsSheet`.

### Sticky notes

`StickyNote` (`models/sticky_note.dart`) is free text kept apart from tasks:
plain maps in the `meta` box (key `stickyNotes`, newest first) through
`db.stickyNotes` / `putStickyNote` / `removeStickyNote` / `restoreStickyNote`;
`db.stickyNotesRevision` (a `ValueNotifier`) bumps on every change. Not in
Drive backups or calendar sync. `StickyNotesPage` shows one note per page on
ruled paper (`components/ruled_paper.dart`: `RuledPaperSpec` keeps text on
the rules via a forced strut), swipe between notes, saves as you type
(400 ms), drops notes left empty. Pinned notes show in `PinnedNotesStrip`
at the top of the task list. Entry points: the note button in
`TaskPageAppBar` (tap = new note, long-press = all notes) and the
`todoapp://note` launcher shortcut (`NewNoteLink`).

### Launcher icon and splash

Generated by `branding/make_icon.py` (run from `to_do_app/`): adaptive icon
(`drawable/ic_launcher_foreground.xml`, monochrome, `mipmap-anydpi-v26`),
legacy PNGs, and `branding/icon_512.png` for Play. The splash reuses the
foreground on `@color/ic_launcher_background`: `drawable/launch_background.xml`
before Android 12, `values-v31` / `values-night-v31` styles after.

### Dark theme

`darkMode`'s Material `primary` is the near-black surface (`#141414`, app
bars use it), so Material controls that colour themselves from `primary`
get accent-based component themes from `withDarkControls`
(`themes/dark_controls.dart`: checkbox, radio, switch, buttons, cursor,
focus line, progress, tab bar, snackbar, date/time pickers). In custom code
use `context.appColors.accent` (not `colorScheme.primary`) for anything drawn
on the surface; in light mode they are the same colour. A chosen accent is
lightened in dark mode by `readableOnDark` (same hue, at least 4.5:1); the
saved accent is unchanged. Use `appColors.muted` for secondary text rather
than low-alpha `onSurface` or fixed greys. `test/themes/dark_contrast_test.dart`
checks the ratios.

### Languages

gen-l10n, ARB files in `lib/l10n/` (`app_en.arb` is the template): English,
Sinhala, Tamil, Spanish, Japanese, Simplified Chinese (`zh`), Hindi.
`AppLanguage` (`l10n/app_language.dart`) lists them; the setting stores the
English name. Every user-visible text goes through the ARB files:
`context.l10n.key` in widgets, `AppStrings.current.key` (`l10n/l10n.dart`)
where there is no context (notifications, `RepeatSeries.describe`, sync
messages). Stored values (priorities, repeat/reminder types, category names,
setting values, group keys) stay English and are mapped only for display
(e.g. `taskSheetCategoryLabel`, `TaskListLabels`, `repeatTypeLabel`).
`AppStrings.use` (called by `LanguageProvider`) also sets
`Intl.defaultLocale`, so `DateFormat` without a locale and the
`DateTimeUtilsHelper.display*` helpers follow the language (non-English
uses the language's own month-name order); the storage/parse helpers are
pinned to `en_US`. Changing the language reschedules the daily
notifications and redraws the widgets (callback from `main.dart`). Exports
(CSV/ICS) stay English. Add a string: key in `app_en.arb`, then all six
other files, then `flutter gen-l10n`.

### Settings

`AppSettings` (`lib/models/settings.dart`) is an immutable value class
(`copyWith`/`toMap`/`fromMap`) persisted in the Hive `meta` box. Its UI is
`lib/pages/settings_page.dart` — one file containing the main screen plus all
pushed sub-screens (Notifications, Theme, Widget, Date & Time, Account,
About).

Date/time **display** formatting goes through `DateTimeUtilsHelper`'s
`display*` helpers (`displayDateNumeric`, `displayDateFriendly`,
`displayMonthYear`, `displayDayMonth`, `displayTime` in
`lib/utils/date_time_utils.dart`), which read `AppSettings.dateFormat` /
`timeFormat`. These are deliberately kept separate from `formatDate` /
`formatTime` in the same file, which are fixed-format
(`yyyy-MM-dd`/`HH:mm`) and used for **on-disk storage** — never repoint the
storage functions at a settings-driven format, or existing stored due
dates/times will misparse.

Time zones: tasks are stored in UTC and shown in `tz.local`
(`package:timezone`, full database via `tz.initializeTimeZones()`).
`AppStartup.applySavedTimeZone` sets it synchronously at launch from
`AppSettings.timeZoneLabel` (an IANA id; old friendly labels like
"UTC+5:30 (Colombo / Mumbai)" still resolve via
`DateTimeUtilsHelper.locationFromTimeZoneLabel`). Unless
`timeZoneManuallySet`, `AppStartup.detectTimeZone` asks the phone
(`flutter_timezone`) after the first frame and again on every resume.
`TimeZoneService` (`services/time_zone_service.dart`) backs the Settings
picker (Automatic + every Region/City zone with its current offset) and
`apply()`, run whenever `tz.local` changes: reschedules all reminders and
the daily summaries (they repeat at a clock time) and redraws widgets.

### Navigation

Hybrid: a handful of top-level destinations are named routes declared in
`main.dart`'s `MaterialApp.routes` (`/`, `/savedTimetables`,
`/manageCategories`, `/calendarSync`, `/statistics`, `/calendar`,
`/settings`, `/filteredTasks`); everything else (edit sheets, sub-settings
screens, account pages) is pushed ad hoc via
`Navigator.push(MaterialPageRoute(...))`.
