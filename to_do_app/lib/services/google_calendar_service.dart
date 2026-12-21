import 'dart:async';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as gcal;

//import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/calendar_event.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/google_sign.dart';
import 'package:to_do_app/services/sync_problem.dart';
import 'package:uuid/uuid.dart';
import 'package:to_do_app/utils/date_time_utils.dart';
import 'package:to_do_app/l10n/l10n.dart';

final _uuid = Uuid();

class GoogleCalendarService {
  //static const _scopes = [gcal.CalendarApi.calendarScope];
  // A getter, not a `static final`: a final would capture whatever the auth
  // service held the first time this class was touched (null if that was
  // before sign-in), so signing in elsewhere would never reach it.
  static gcal.CalendarApi? get _calendarApi => GoogleAuthService.calendarApi;
  //static AuthClient? _client;
  static Map<String, String>? headers;
  static GoogleSignInAccount? _account;
  static final storage = FlutterSecureStorage();

  static const webClientId =
      '879200055223-f40a49a8tvse1ca2sngrudqh8r5f3ccg.apps.googleusercontent.com';
  static const androidClientId =
      '746097430886-gebikk0ihr8l3mbqm76kmituj20obgor.apps.googleusercontent.com';

  // /// Signs in with Google → authenticates Supabase → returns Calendar API client
  // static Future<gcal.CalendarApi?> initializeSignIn() async {

  //   final GoogleSignIn signIn = GoogleSignIn.instance;

  //   // Initialize Google Sign-In
  //   unawaited(
  //     signIn.initialize(clientId: iosClientId, serverClientId: webClientId),
  //   );

  //   // 🔐 Perform the sign-in
  //   final googleAccount = await signIn.authenticate(
  //     scopeHint: ['https://www.googleapis.com/auth/calendar'],
  //   );

  //   if (googleAccount == null) {
  //     return null;
  //   }

  //   // Request authorization for Calendar scope
  //   final googleAuthorization = await googleAccount.authorizationClient
  //       .authorizationForScopes(['https://www.googleapis.com/auth/calendar']);
  //   if (googleAuthorization == null) return null;

  //   final googleAuth = await googleAccount.authentication;

  //   final idToken = googleAuth.idToken;
  //   final accessToken = googleAuthorization.accessToken;

  //   if (idToken == null || accessToken == null) {
  //     return null;
  //   }

  //   // 🔗 Sign in to Supabase
  //   final response = await Supabase.instance.client.auth.signInWithIdToken(
  //     provider: OAuthProvider.google,
  //     idToken: idToken,
  //     accessToken: accessToken,
  //   );

  //   // 📆 Initialize Google Calendar API
  //   final calendarApi = await _getCalendarApi(accessToken);

  //   return calendarApi;
  // }

  // /// Helper: build an authenticated Google Calendar API client
  // static Future<gcal.CalendarApi> _getCalendarApi(String accessToken) async {
  //   final authClient = authenticatedClient(
  //     http.Client(),
  //     AccessCredentials(
  //       AccessToken(
  //         'Bearer',
  //         accessToken,
  //         DateTime.now().toUtc().add(const Duration(hours: 1)),
  //       ),
  //       null,
  //       [gcal.CalendarApi.calendarScope],
  //     ),
  //   );
  //   return gcal.CalendarApi(authClient);
  // }

  // static Future<bool> restoreLastSession() async {

  //   String? auth = await storage.read(key: 'google_cal_headers');

  //   if (auth == null) {
  //     return false;
  //   }
  //   Map<String, dynamic> header = jsonDecode(auth);

  //   //final headers = {'Authorization': auth, 'X-Goog-AuthUser': '0'};

  //   try {
  //     _calendarApi = await getCalendarApi(header.cast<String, String>());

  //     //_driveApi = drive.DriveApi(client);

  //     // test token
  //     //await _driveApi!.files.list(pageSize: 1);

  //     return true;
  //   } catch (e) {
  //     return false;
  //   }
  // }

  // static Future<Map<String, dynamic>?> initializeSignIn() async {

  //   // 1️⃣ Initialize GoogleSignIn
  //   await GoogleSignIn.instance.initialize(
  //     clientId: androidClientId,
  //     serverClientId: webClientId,
  //   );

  //   GoogleSignInAccount? account;

  //   // 2️⃣ Attempt SILENT sign-in first
  //   account = await GoogleSignIn.instance.attemptLightweightAuthentication();

  //   if (account != null) {
  //   } else {
  //     // 3️⃣ Fallback to UI sign-in
  //     account = await GoogleSignIn.instance.authenticate(
  //       scopeHint: ['https://www.googleapis.com/auth/calendar'],
  //     );
  //   }

  //   // 4️⃣ Now request OAuth headers (tokens)
  //   var headers = await account.authorizationClient.authorizationHeaders(
  //     ['https://www.googleapis.com/auth/calendar'],
  //     promptIfNecessary: false, // silent permission request
  //   );

  //   // 5️⃣ If tokens are null, ask for permission with popup
  //   if (headers == null) {
  //     headers = await account.authorizationClient.authorizationHeaders([
  //       'https://www.googleapis.com/auth/calendar',
  //     ], promptIfNecessary: true);
  //   }

  //   // 6️⃣ If STILL no headers → fail
  //   if (headers == null) {
  //     return null;
  //   }
  //   await storage.write(key: 'google_cal_headers', value: jsonEncode(headers));

  //   // 7️⃣ Build Calendar API
  //   final gcal.CalendarApi calendarApi = await getCalendarApi(headers);

  //   _calendarApi = calendarApi;
  //   _account = account;

  //   return {"api": calendarApi, "userName": account.displayName};
  // }

  // // /// Use this for signed-in user authentication (via Google Sign-In)
  // // static Future<void> fromAccessCredentials(
  // //   AccessCredentials credentials,
  // // ) async {
  // //   final client = authenticatedClient(http.Client(), credentials);
  // //   await initialize(client);
  // // }

  // /// Get user's Google calendars

  // static Future<gcal.CalendarApi> getCalendarApi(
  //   Map<String, String> headers,
  // ) async {
  //   final authClient = authenticatedClient(
  //     http.Client(),
  //     AccessCredentials(
  //       AccessToken(
  //         'Bearer',
  //         headers['Authorization']!.replaceFirst('Bearer ', ''),
  //         DateTime.now().toUtc().add(const Duration(hours: 1)),
  //       ),
  //       null,
  //       [gcal.CalendarApi.calendarScope],
  //     ),
  //   );

  //   return gcal.CalendarApi(authClient);
  // }

  /// Get events for a given calendar
  static Future<List<gcal.Event>> getEvents(String calendarId) async {
    _requireInit();
    final now = DateTime.now();
    final out = <gcal.Event>[];
    String? page;
    // Every page: a window with daily series expanded easily passes the
    // default page size of 250, which silently dropped the latest events.
    do {
      final result = await _calendarApi!.events.list(
        calendarId,
        timeMin: now.subtract(const Duration(days: 60)).toUtc(),
        timeMax: now.add(const Duration(days: 60)).toUtc(),
        singleEvents: true,
        orderBy: 'startTime',
        maxResults: 2500,
        pageToken: page,
      );
      out.addAll(result.items ?? const []);
      page = result.nextPageToken;
    } while (page != null);
    return out;
  }

  /// Add or update a Google Calendar event from a google task
  static Future<void> addOrUpdateEvent(String calendarId, Task task) async {
    _requireInit();

    try {
      final dueDate = DateTimeUtilsHelper.parseDate(task.dueDate);
      final dueTime = DateTimeUtilsHelper.parseTime(task.dueTime!);
      if (dueDate == null) return;

      final startUnflagged = DateTimeUtilsHelper.combineDateAndTime(
        dueDate,
        dueTime ?? DateTime(0),
      );
      final start = DateTimeUtilsHelper.utcDateTimeFromUTCvalues(
        startUnflagged,
      );
      // 30 minutes, but never past the end of the task's own day.
      final end = DateTimeUtilsHelper.eventEnd(start);

      // If this task has already been linked to a Google event, patch it by id
      // directly. Listing the whole ±60-day window just to find the matching
      // id costs a full Calendar API round trip per task save, and the id we'd
      // be searching for is already sitting in remoteEventIds[1].
      final String knownEventId = (task.remoteEventIds[1] as String?) ?? '';
      if (knownEventId.isNotEmpty) {
        final event = gcal.Event(
          summary: task.name,
          description: task.note ?? '',
          start: gcal.EventDateTime(dateTime: start, timeZone: 'UTC'),
          end: gcal.EventDateTime(dateTime: end, timeZone: 'UTC'),
          id: knownEventId,
          recurrence: _buildRecurrenceRule(task.repeatType),
        );
        try {
          await _calendarApi!.events.patch(
            event,
            calendarId,
            knownEventId,
            sendUpdates: "all", // "none", "externalOnly", "all"
          );
          return;
        } catch (e) {
          // The event was deleted or moved calendars on the remote side —
          // drop the stale link and fall through to inserting a fresh one.
          task.remoteEventIds[1] = "";
        }
      }

      final event = gcal.Event(
        summary: task.name,
        description: task.note ?? '',
        start: gcal.EventDateTime(dateTime: start, timeZone: 'UTC'),
        end: gcal.EventDateTime(dateTime: end, timeZone: 'UTC'),
        recurrence: _buildRecurrenceRule(task.repeatType),
      );

      final created = await _calendarApi!.events.insert(event, calendarId);
      task.remoteEventIds[1] = created.id;
    } catch (_) {}
  }

  /// Delete a Google Calendar event
  static Future<void> deleteEvent(String calendarId, String eventId) async {
    _requireInit();
    try {
      await _calendarApi!.events.delete(calendarId, eventId);
    } catch (_) {}
  }

  /// Import events from Google Calendar into google DB
  static Future<void> importEventsToDB(
    String calendarId,
    ToDoDataBase db,
  ) async {
    _requireInit();
    final events = await getEvents(calendarId);

    for (final e in events) {
      if (e.start?.dateTime == null) continue;

      final start = e.start!.dateTime ?? e.start!.date?.toUtc();
      final dueDate = start!.toIso8601String().split('T')[0];
      final dueTime = start.toIso8601String().split('T')[1].split('.')[0];

      final existingIndex = db.toDoList.indexWhere(
        (t) => t.remoteEventIds[1] == e.id && t.localCalendarId == calendarId,
      );
      if (existingIndex != -1) {
        final t = db.toDoList[existingIndex];
        t.name = e.summary ?? AppStrings.current.syncUntitledEvent;
        t.note = e.description ?? '';
        t.dueDate = dueDate;
        t.dueTime = dueTime;
        t.category = 'None';
        t.priority = 'Low';
        t.repeatType = 'none';
        t.reminderAmount = 10;
        t.reminderType = 'none';
        t.isStarred = false;
        t.subtasks = [];
        continue;
      }

      db.toDoList.add(
        Task(
          name: e.summary ?? AppStrings.current.syncUntitledEvent,
          completed: false,
          note: e.description ?? '',
          dueDate: dueDate,
          dueTime: dueTime,
          category: 'None',
          priority: 'Low',
          repeatType: 'none',
          reminderAmount: 10,
          reminderType: 'none',
          isStarred: false,
          createdAt: DateTime.now().toUtc().toString(),
          id: _uuid.v4(),
          subtasks: [],
          localCalendarId: calendarId,
          localEventId: e.id ?? '',
          remoteEventIds: ["", e.id, ""],
          source: _account?.displayName ?? 'google',
          completedAt: "none",
          notificationIds: [],
        ),
      );
    }

    await db.saveToDoList();
  }

  /// Import a list of view-only events into the google DB
  ///
  /// With [replace], the cached Google events are swapped for exactly [events]
  /// (used by the launch sync, after a successful fetch, so events deleted
  /// remotely disappear). A failed fetch never reaches here, so the cache is
  /// kept when offline.
  static Future<void> importViewOnlyEventsToDB(
    List<dynamic>? events,
    ToDoDataBase db, {
    bool replace = false,
    String? calendarId,
  }) async {
    if (replace && events != null) db.googleCalTasks.clear();
    if (events == null || events.isEmpty) {
      if (replace && events != null) await db.saveGoogleCalTasks();
      return;
    }

    for (final event in events) {
      if (event.start == null) continue;

      // Parse start time
      // DateTime? start;
      // if (event.start != null) {
      //   start = event.start!.dateTime ?? event.start!.date?.toLocal();
      // }
      // if (start == null) continue; // skip if we can't get a start time

      final startRaw = event.start!.dateTime ?? event.start!.date;
      final start = startRaw!.toUtc();
      final parts = start.toIso8601String().split('T');
      final dueDate = parts.first;
      final dueTime = parts.length > 1 ? parts[1].split('.')[0] : '00:00:00';

      // Safe access for calendarId and eventId
      // The calendar it was read from (the organizer's address is someone
      // else's for invitations, which broke matching).
      final calId =
          calendarId ?? event.organizer?.email ?? 'unknown_calendar';
      final eventId =
          event.id ?? _uuid.v4(); // fallback to uuid if event.id missing

      final taskDetails = {
        'taskName': event.summary ?? AppStrings.current.syncUntitledEvent,
        'taskNote': event.description ?? '',
        'dueDate': dueDate,
        'dueTime': dueTime,
        'taskCategory': 'None',
        'taskPriority': 'Low',
        'repeatType': 'none',
        'remainderAmount': 10,
        'remainderType': 'none',
        'isStarred': false,
        'createdAt': DateTime.now().toUtc().toString(),
        'subTasks': [],
        'calendarId': calId,
        'eventId': eventId,
      };

      // Check if event already exists in DB
      final existingIndex = db.googleCalTasks.indexWhere(
        (task) =>
            task.calendarId == calId && task.remoteEventId == event.id,
      );

      if (existingIndex != -1) {
        // Update existing task
        final t = db.googleCalTasks[existingIndex];
        t.name = taskDetails['taskName'] as String;
        t.note = taskDetails['taskNote'] as String;
        t.dueDate = dueDate;
        t.dueTime = dueTime;
        t.category = taskDetails['taskCategory'] as String;
        t.priority = taskDetails['taskPriority'] as String;
        t.repeatType = taskDetails['repeatType'] as String;
        t.reminderAmount = taskDetails['remainderAmount'] as int;
        t.reminderType = taskDetails['remainderType'] as String;
        t.isStarred = taskDetails['isStarred'] as bool;
        t.subtasks = [];
        continue;
      }

      // Add new task
      db.googleCalTasks.add(
        CalendarEvent(
          name: taskDetails['taskName'] as String,
          completed: false,
          note: taskDetails['taskNote'] as String,
          dueDate: dueDate,
          dueTime: dueTime,
          category: taskDetails['taskCategory'] as String,
          priority: taskDetails['taskPriority'] as String,
          repeatType: taskDetails['repeatType'] as String,
          reminderAmount: taskDetails['remainderAmount'] as int,
          reminderType: taskDetails['remainderType'] as String,
          isStarred: taskDetails['isStarred'] as bool,
          createdAt: taskDetails['createdAt'] as String,
          id: _uuid.v4(),
          subtasks: [],
          calendarId: taskDetails['calendarId'] as String,
          eventId: taskDetails['eventId'] as String,
          remoteEventId: taskDetails['eventId'] as String,
          source: "google",
          completedAt: "none",
        ),
      );
    }

    await db.saveGoogleCalTasks();
  }

  // /// Sync google tasks → Google Calendar
  // static Future<void> syncTasksToGoogle(
  //   ToDoDataBase db,
  //   String calendarId,
  // ) async {
  //   _requireInit();
  //   int count = 0;
  //   for (final task in List.from(db.toDoList)) {
  //     await addOrUpdateEvent(calendarId, task);
  //     count++;
  //   }
  // }

  /// Helper to ensure initialization
  static void _requireInit() {
    if (_calendarApi == null) {
      // Signed out, or the token step failed: the user has to sign in again.
      throw const NotSignedInException();
    }
  }

  /// Create or get a Google Calendar by name
  static Future<gcal.Calendar?> createOrGetCalendar(
    List<gcal.CalendarListEntry> calendarList,
  ) async {
    _requireInit();

    try {
      // 1️⃣ List all existing calendars
      // final calendarList = await _calendarApi!.calendarList.list();

      // 2️⃣ Check if a calendar with the same name already exists
      final existing = calendarList.firstWhere(
        (c) => c.summary?.toLowerCase() == "ToDoList".toLowerCase(),
        orElse: () => gcal.CalendarListEntry(),
      );
      //existing=calendarFromListEntry

      if (existing.id != null) {
        return calendarFromListEntry(existing);
      }

      // 3️⃣ If not found, create a new calendar
      final newCalendar =
          gcal.Calendar()
            ..summary = "ToDoList"
            ..timeZone = 'UTC'; // adjust timezone if needed

      final createdCalendar = await _calendarApi!.calendars.insert(newCalendar);

      // Google adds a calendar to its creator's list automatically. Inserting
      // it again fails with 409 (and needs a wider scope), which made this
      // method return null even though the calendar had been created.

      return gcal.Calendar(
        id: createdCalendar.id,
        summary: createdCalendar.summary,
        timeZone: createdCalendar.timeZone,
      );
    } catch (_) {
      // Let the caller see why (missing permission, offline...) so the UI can
      // explain it; a null here used to be indistinguishable from "cancelled".
      rethrow;
    }
  }

  static gcal.Calendar calendarFromListEntry(gcal.CalendarListEntry entry) {
    return gcal.Calendar()
      ..id = entry.id
      ..summary = entry.summary
      ..description = entry.description
      ..timeZone = entry.timeZone ?? 'UTC';
  }



  /// Refreshes the cache of every view-only Google calendar. The ToDoList
  /// calendar is not among them: its events are the app's own tasks, kept
  /// in step by the sync engine and never shown a second time. All fetches
  /// finish before the cache is replaced, so a failure keeps the old one.
  static Future<void> refreshViewOnlyCalendars(ToDoDataBase db) async {
    final syncCal = db.syncToCalendars["google"];
    final ids = db.viewOnlyCalendars["google"]!.where((c) => c != syncCal).toList();
    final fetched = <(String, List<gcal.Event>)>[];
    for (final id in ids) {
      fetched.add((id, await getEvents(id)));
    }
    db.googleCalTasks.clear();
    for (final (id, events) in fetched) {
      await importViewOnlyEventsToDB(events, db, calendarId: id);
    }
    await db.saveGoogleCalTasks();
  }

  static List<String>? _buildRecurrenceRule(String? repeatType) {
    if (repeatType == null || repeatType == 'none' || repeatType == 'None') {
      return null;
    }

    switch (repeatType.toLowerCase()) {
      case 'daily':
        return ['RRULE:FREQ=DAILY;INTERVAL=1'];
      case 'weekly':
        return ['RRULE:FREQ=WEEKLY;INTERVAL=1'];
      case 'monthly':
        return ['RRULE:FREQ=MONTHLY;INTERVAL=1'];
      case 'yearly':
        return ['RRULE:FREQ=YEARLY;INTERVAL=1'];
      default:
        return null;
    }
  }
}
