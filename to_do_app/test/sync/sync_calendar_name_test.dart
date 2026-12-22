import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/sync/sync_calendar_name.dart';

void main() {
  String? id(String s) => s;

  test('picks the TodApp calendar, ignoring case', () {
    expect(SyncCalendarName.pick(['Work', 'ToDoList', 'todapp'], id), 'todapp');
  });

  test('never reuses a legacy ToDoList calendar', () {
    expect(SyncCalendarName.pick(['Work', 'ToDoList'], id), isNull);
  });

  test('null when there is no TodApp calendar, so one is created', () {
    expect(SyncCalendarName.pick(['Work', 'Home'], id), isNull);
  });
}
