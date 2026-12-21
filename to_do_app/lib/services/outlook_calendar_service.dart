//import 'package:msal_flutter/msal_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/calendar_event.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/outlook_sign.dart';
import 'package:to_do_app/services/sync_problem.dart';
import 'package:to_do_app/utils/date_time_utils.dart';
import 'dart:convert';

import 'package:uuid/uuid.dart';
import 'package:to_do_app/l10n/l10n.dart';

final _uuid = Uuid();

class OutlookCalendarService {
  // A getter, not a `static final`: a final would freeze whatever the auth
  // service held when this class was first touched (null before sign-in).
  static String? get _accessToken => OutlookAuthService.accessToken;
  // static Future<bool> initialize() async {
  //   // _pca = await PublicClientApplication.createPublicClientApplication(
  //   //   _clientId,
  //   //   authority:
  //   //       "https://login.microsoftonline.com/common", // use your tenant if needed
  //   // );
  //   try {
  //     //   final result = await _pca.acquireToken(_scopes);
  //     //   _accessToken = result;

  //     // final msalAuth = await SingleAccountPca.create(
  //     //   clientId: _clientId,
  //     //   androidConfig: AndroidConfig(
  //     //     configFilePath: 'assets/msal_config.json',
  //     //     redirectUri: _redirectUri,
  //     //   ),
  //     //   appleConfig: AppleConfig(
  //     //     authority: '<Optional, but must be provided for b2c>',
  //     //     // Change authority type to 'b2c' for business to customer flow.
  //     //     authorityType: AuthorityType.aad,
  //     //     // Change broker if you need. Applicable only for iOS platform.
  //     //     broker: Broker.msAuthenticator,
  //     //   ),
  //     // );
  //     await init();
  //     _accessToken = await signIn();
  //     return true;
  //   } catch (e) {
  //     return false;
  //   }
  //   //return true;
  // }

  /// 🔹 Create or get a calendar named "ToDoList"
  static Future<Map<String, dynamic>?> createOrGetCalendar(
    List<Map<String, dynamic>> calendars,
  ) async {
    if (_accessToken == null) throw const NotSignedInException();

    // 1️⃣ Fetch all calendars
    //final calendars = await getAllCalendars();

    // 2️⃣ Check if "ToDoList" calendar already exists
    final existing = calendars.firstWhere(
      (c) => (c['name'] as String?)?.toLowerCase() == 'todolist',
      orElse: () => {},
    );

    if (existing.isNotEmpty) {
      return existing;
    }

    // 3️⃣ Create a new calendar
    final url = Uri.parse("https://graph.microsoft.com/v1.0/me/calendars");
    final body = jsonEncode({
      "name": "ToDoList",
      "color": "auto", // optional, can choose any color
    });

    final response = await http.post(
      url,
      headers: {
        "Authorization": "Bearer $_accessToken",
        "Content-Type": "application/json",
      },
      body: body,
    );

    if (response.statusCode == 201) {
      final newCalendar = jsonDecode(response.body);
      calendars.add(newCalendar);
      return newCalendar;
    } else {
      throw ServiceHttpException(response.statusCode, response.body);
    }
  }

  /// 🔹 Get all Outlook calendars for the signed-in user
  static Future<List<Map<String, dynamic>>> getAllCalendars() async {
    if (_accessToken == null) throw const NotSignedInException();

    final url = Uri.parse("https://graph.microsoft.com/v1.0/me/calendars");
    final response = await http.get(
      url,
      headers: {"Authorization": "Bearer $_accessToken"},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List calendars = data['value'];

      return calendars.cast<Map<String, dynamic>>();
    } else {
      throw ServiceHttpException(response.statusCode, response.body);
    }
  }

  /// 🔹 Get events from a specific calendar
  static Future<List<Map<String, dynamic>>> getCalendarEvents(
    String calendarId,
  ) async {
    if (_accessToken == null) throw const NotSignedInException();

    final url = Uri.parse(
      "https://graph.microsoft.com/v1.0/me/calendars/$calendarId/events",
    );
    final response = await http.get(
      url,
      headers: {"Authorization": "Bearer $_accessToken"},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data['value']);
    } else {
      return [];
    }
  }

  /// 🔹 Delete an event from a specific calendar
  static Future<bool> deleteEvent(String calendarId, String eventId) async {
    if (_accessToken == null) throw const NotSignedInException();

    final url = Uri.parse(
      "https://graph.microsoft.com/v1.0/me/calendars/$calendarId/events/$eventId",
    );

    final response = await http.delete(
      url,
      headers: {"Authorization": "Bearer $_accessToken"},
    );

    if (response.statusCode == 204) {
      return true;
    } else {
      return false;
    }
  }

  /// 🔹 Add a new event or update an existing one in a calendar
  static Future<void> addOrUpdateEvent(
    String calendarId,
    Task eventData,
  ) async {
    if (_accessToken == null) throw const NotSignedInException();

    final String? eventId = eventData.remoteEventIds[2];

    // If event ID is provided → check if it exists
    bool exists = false;
    if (eventId != null) {
      final checkUrl = Uri.parse(
        "https://graph.microsoft.com/v1.0/me/calendars/$calendarId/events/$eventId",
      );

      final checkResponse = await http.get(
        checkUrl,
        headers: {"Authorization": "Bearer $_accessToken"},
      );

      if (checkResponse.statusCode == 200) {
        final data = jsonDecode(checkResponse.body);
        // Verify that the event actually belongs to your target calendar
        if (data['id'] == eventId /* && data['calendarId'] == calendarId*/ ) {
          exists = true;
        }
      }
    }
    String start = "";
    String end = "";
    try {
      start =
          DateTimeUtilsHelper.combineDateAndTimeFromStrings(
            eventData.dueDate!,
            eventData.dueTime!,
          ).toIso8601String();
      // 30 minutes, but never past the end of the task's own day.
      end =
          DateTimeUtilsHelper.eventEnd(
            DateTimeUtilsHelper.combineDateAndTimeFromStrings(
              eventData.dueDate!,
              eventData.dueTime!,
            ),
          ).toIso8601String();
    } catch (_) {}
    // 1️⃣ Build event JSON body (example mapping)
    final Map<String, dynamic> eventBody = {
      "subject": eventData.name,
      "body": {"contentType": "HTML", "content": "Weekly status update"},
      "start": {"dateTime": start, "timeZone": "UTC"},
      "end": {"dateTime": end, "timeZone": "UTC"},
    };
    final recurrence = _buildRecurrenceRule(eventData.repeatType);
    if (recurrence != null) {
      eventBody["recurrence"] = recurrence;
    }

    if (exists) {
      // 🔄 Update existing event
      final updateUrl = Uri.parse(
        "https://graph.microsoft.com/v1.0/me/calendars/$calendarId/events/$eventId",
      );

      final response = await http.patch(
        updateUrl,
        headers: {
          "Authorization": "Bearer $_accessToken",
          "Content-Type": "application/json",
        },
        body: jsonEncode(eventBody),
      );

      if (response.statusCode == 200) {
        eventData.remoteEventIds[2] = jsonDecode(response.body)['id'];
      } else {}
    } else {
      //Print();
      // ➕ Create new event
      final createUrl = Uri.parse(
        "https://graph.microsoft.com/v1.0/me/calendars/$calendarId/events",
      );

      final response = await http.post(
        createUrl,
        headers: {
          "Authorization": "Bearer $_accessToken",
          "Content-Type": "application/json",
        },
        body: jsonEncode(eventBody),
      );

      if (response.statusCode == 201) {
        eventData.remoteEventIds[2] = jsonDecode(response.body)['id'];
      } else {}
    }
  }

  /// 🔹 Import Outlook calendar events into local ToDo database
  static Future<void> importEventsToDB(
    String calendarId,
    ToDoDataBase db,
  ) async {
    if (_accessToken == null) throw const NotSignedInException();

    // Microsoft Graph endpoint
    final url = Uri.parse(
      "https://graph.microsoft.com/v1.0/me/calendars/$calendarId/events?\$top=500&\$select=id,subject,bodyPreview,start,end,recurrence,type,seriesMasterId",
    );

    final response = await http.get(
      url,
      headers: {
        "Authorization": "Bearer $_accessToken",
        "Prefer": 'outlook.timezone="UTC"',
      },
    );

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw ServiceHttpException(response.statusCode, response.body);
    }
    if (response.statusCode != 200) {
      return;
    }

    final data = jsonDecode(response.body);
    final events = List<Map<String, dynamic>>.from(data['value']);

    // Pre-fetch recurrence for occurrence instances (recurrence is only on the master)
    final Map<String, String> masterRepeatTypeCache = {};
    for (final e in events) {
      final masterId = e['seriesMasterId'] as String?;
      if (masterId != null && !masterRepeatTypeCache.containsKey(masterId)) {
        masterRepeatTypeCache[masterId] = await _fetchMasterRepeatType(
          masterId,
        );
      }
    }

    for (final e in events) {
      if (e['start'] == null) continue;

      final startRaw = e['start']['dateTime'];
      if (startRaw == null) continue;

      // UTC wall time with no suffix: read it as UTC.
      final start = _parseGraphUtc(startRaw as String?);
      if (start == null) continue;
      final dueDate = DateTimeUtilsHelper.formatDate(start);
      final dueTime = DateTimeUtilsHelper.formatTime(start);

      final eventId = e['id'] ?? _uuid.v4();

      // Check if already exists in DB
      final existingIndex = db.toDoList.indexWhere(
        (t) =>
            t.remoteEventIds[2] == eventId && t.localCalendarId == calendarId,
      );

      final repeatType =
          e['recurrence'] != null
              ? _repeatTypeFromRecurrence(
                e['recurrence'] as Map<String, dynamic>?,
              )
              : masterRepeatTypeCache[e['seriesMasterId']] ?? 'none';

      if (existingIndex != -1) {
        // ✏️ Update existing record
        final t = db.toDoList[existingIndex];
        t.name = e['subject'] ?? AppStrings.current.syncUntitledEvent;
        t.note = e['bodyPreview'] ?? '';
        t.dueDate = dueDate;
        t.dueTime = dueTime;
        t.category = 'None';
        t.priority = 'Low';
        t.repeatType = repeatType;
        t.reminderAmount = 10;
        t.reminderType = 'none';
        t.isStarred = false;
        t.subtasks = [];
        continue;
      }

      // ➕ Add new record
      db.toDoList.add(
        Task(
          name: e['subject'] ?? AppStrings.current.syncUntitledEvent,
          completed: false,
          note: e['bodyPreview'] ?? '',
          dueDate: dueDate,
          dueTime: dueTime,
          category: 'None',
          priority: 'Low',
          repeatType: repeatType,
          reminderAmount: 10,
          reminderType: 'none',
          isStarred: false,
          createdAt: DateTime.now().toUtc().toString(),
          id: _uuid.v4(),
          subtasks: [],
          localCalendarId: calendarId,
          localEventId: eventId,
          remoteEventIds: ["", "", eventId],
          source: "outlook",
          completedAt: "none",
          notificationIds: [],
        ),
      );
    }

    await db.saveToDoList();
  }

  /// (Optional) Setter for access token from login
  static void setAccessToken(String token) {
    OutlookAuthService.accessToken = token;
  }

  /// Occurrences of [calendarId] in the ±60-day window, every page, with
  /// times in UTC. calendarView lists each occurrence of a series (/events
  /// only lists the series once), and Graph pages at 10 items by default.
  static Future<List<Map<String, dynamic>>> fetchOccurrences(
    String calendarId,
  ) async {
    if (_accessToken == null) throw const NotSignedInException();
    final now = DateTime.now().toUtc();
    final from = now.subtract(const Duration(days: 60)).toIso8601String();
    final to = now.add(const Duration(days: 60)).toIso8601String();
    var url =
        "https://graph.microsoft.com/v1.0/me/calendars/$calendarId/calendarView"
        "?startDateTime=$from&endDateTime=$to&\$top=100"
        "&\$select=id,subject,bodyPreview,start,end,isCancelled";
    final out = <Map<String, dynamic>>[];
    while (true) {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Authorization": "Bearer $_accessToken",
          "Prefer": 'outlook.timezone="UTC"',
        },
      );
      if (response.statusCode != 200) {
        throw ServiceHttpException(response.statusCode, response.body);
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      out.addAll(List<Map<String, dynamic>>.from(data['value'] as List));
      final next = data['@odata.nextLink'] as String?;
      if (next == null) break;
      url = next;
    }
    return out;
  }

  /// Graph's "2026-12-05T06:30:00.0000000" (UTC, no suffix) → UTC DateTime.
  /// Parsing it without the 'Z' read it as device time, shifting every
  /// Outlook event by the UTC offset.
  static DateTime? _parseGraphUtc(String? raw) {
    if (raw == null) return null;
    final s = raw.length >= 19 ? raw.substring(0, 19) : raw;
    return DateTime.tryParse('${s}Z');
  }

  /// Refreshes the cache of every view-only Outlook calendar (never the
  /// ToDoList calendar, whose events are the app's own tasks). Everything is
  /// fetched before the cache is replaced, so a failure keeps the old one.
  static Future<void> refreshViewOnlyCalendars(ToDoDataBase db) async {
    final syncCal = db.syncToCalendars["outlook"];
    final ids =
        db.viewOnlyCalendars["outlook"]!.where((c) => c != syncCal).toList();
    final fetched = <(String, List<Map<String, dynamic>>)>[];
    for (final id in ids) {
      fetched.add((id, await fetchOccurrences(id)));
    }
    db.outlookCalTasks.clear();
    for (final (calendarId, events) in fetched) {
      _addViewOnly(db, calendarId, events);
    }
    await db.saveOutlookCalTasks();
  }

  /// 🔹 Import view-only Outlook events (no editing) from one calendar.
  static Future<void> importViewOnlyEventsToDB(
    String calendarId,
    ToDoDataBase db, {
    bool replace = false,
  }) async {
    final List<Map<String, dynamic>> events;
    try {
      events = await fetchOccurrences(calendarId);
    } on ServiceHttpException catch (e) {
      // Sign-in problems are the caller's to report; anything else keeps the
      // cached events as they were.
      if (e.status == 401 || e.status == 403) rethrow;
      return;
    }
    if (replace) db.outlookCalTasks.clear();
    _addViewOnly(db, calendarId, events);
    await db.saveOutlookCalTasks();
  }

  static void _addViewOnly(
    ToDoDataBase db,
    String calendarId,
    List<Map<String, dynamic>> events,
  ) {
    for (final e in events) {
      if (e['isCancelled'] == true) continue;
      final start = _parseGraphUtc(e['start']?['dateTime'] as String?);
      if (start == null) continue;
      final dueDate = DateTimeUtilsHelper.formatDate(start);
      final dueTime = DateTimeUtilsHelper.formatTime(start);
      final eventId = (e['id'] as String?) ?? _uuid.v4();

      final existingIndex = db.outlookCalTasks.indexWhere(
        (t) => t.eventId == eventId && t.calendarId == calendarId,
      );
      if (existingIndex != -1) {
        final t = db.outlookCalTasks[existingIndex];
        t.name = e['subject'] ?? AppStrings.current.syncUntitledEvent;
        t.note = e['bodyPreview'] ?? '';
        t.dueDate = dueDate;
        t.dueTime = dueTime;
        continue;
      }

      // Each occurrence is listed on its own date, so it is stored as a
      // one-off: marking it repeating made screens expand it a second time.
      db.outlookCalTasks.add(
        CalendarEvent(
          name: e['subject'] ?? AppStrings.current.syncUntitledEvent,
          completed: false,
          note: e['bodyPreview'] ?? '',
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
          calendarId: calendarId,
          eventId: eventId,
          remoteEventId: eventId,
          source: "outlook",
          completedAt: "none",
        ),
      );
    }
  }



  static Future<String> _fetchMasterRepeatType(String masterId) async {
    try {
      final url = Uri.parse(
        "https://graph.microsoft.com/v1.0/me/events/$masterId?\$select=recurrence",
      );
      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer $_accessToken"},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return _repeatTypeFromRecurrence(
          data['recurrence'] as Map<String, dynamic>?,
        );
      }
    } catch (_) {}
    return 'none';
  }

  static String _repeatTypeFromRecurrence(Map<String, dynamic>? recurrence) {
    if (recurrence == null) return 'none';
    final type = recurrence['pattern']?['type'] as String?;
    switch (type?.toLowerCase()) {
      case 'daily':
        return 'daily';
      case 'weekly':
        return 'weekly';
      case 'absolutemonthly':
      case 'relativemonthly':
        return 'monthly';
      case 'absoluteyearly':
      case 'relativeyearly':
        return 'yearly';
      default:
        return 'none';
    }
  }

  static Map<String, dynamic>? _buildRecurrenceRule(String? repeatType) {
    if (repeatType == null || repeatType == 'none' || repeatType == 'None') {
      return null;
    }

    String? pattern;
    switch (repeatType.toLowerCase()) {
      case 'daily':
        pattern = 'daily';
        break;
      case 'weekly':
        pattern = 'weekly';
        break;
      case 'monthly':
        pattern = 'absoluteMonthly';
        break;
      case 'yearly':
        pattern = 'absoluteYearly';
        break;
      default:
        return null;
    }

    return {
      "pattern": {"type": pattern, "interval": 1},
      "range": {
        "type": "noEnd", // repeats forever
        "startDate": DateTime.now().toIso8601String().split('T')[0],
      },
    };
  }
}
