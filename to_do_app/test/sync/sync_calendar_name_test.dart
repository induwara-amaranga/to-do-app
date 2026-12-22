import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/sync/sync_calendar_name.dart';

void main() {
  String? id(String s) => s;

  test('prefers a TodApp calendar over a legacy ToDoList one', () {
    expect(SyncCalendarName.pick(['Work', 'ToDoList', 'todapp'], id), 'todapp');
  });

  test('reuses a legacy ToDoList calendar when there is no TodApp one', () {
    expect(SyncCalendarName.pick(['Work', 'todolist'], id), 'todolist');
  });

  test('null when neither exists', () {
    expect(SyncCalendarName.pick(['Work', 'Home'], id), isNull);
  });
}
