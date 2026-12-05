import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/sync/merge.dart';

Fields f({
  String title = 'Gym',
  String notes = '',
  String start = '2026-12-07T01:00',
  String rrule = '',
  String exdates = '',
  bool completed = false,
}) => {
  'title': title,
  'notes': notes,
  'start': start,
  'rrule': rrule,
  'exdates': exdates,
  'completed': completed,
};

void main() {
  final t0 = DateTime.utc(2026, 12, 1);
  final t1 = DateTime.utc(2026, 12, 2);

  test('no change on either side', () {
    final r = mergeFields(base: f(), local: f(), remote: f());
    expect(r.merged, f());
    expect(r.conflicts, isEmpty);
  });

  test('only remote changed → fast-forward to remote', () {
    final r = mergeFields(base: f(), local: f(), remote: f(title: 'Gym!'));
    expect(r.merged['title'], 'Gym!');
  });

  test('only local changed → keep local', () {
    final r = mergeFields(base: f(), local: f(start: '2026-12-07T02:00'), remote: f());
    expect(r.merged['start'], '2026-12-07T02:00');
  });

  test('different fields changed on each side merge cleanly', () {
    final r = mergeFields(
      base: f(),
      local: f(start: '2026-12-07T02:00'),
      remote: f(title: 'Gym (legs)'),
    );
    expect(r.merged['title'], 'Gym (legs)');
    expect(r.merged['start'], '2026-12-07T02:00');
    expect(r.conflicts, isEmpty);
  });

  test('same field changed both ways: newer side wins', () {
    final newerRemote = mergeFields(
      base: f(), local: f(title: 'A'), remote: f(title: 'B'), localAt: t0, remoteAt: t1);
    expect(newerRemote.merged['title'], 'B');
    expect(newerRemote.conflicts, ['title']);
    final newerLocal = mergeFields(
      base: f(), local: f(title: 'A'), remote: f(title: 'B'), localAt: t1, remoteAt: t0);
    expect(newerLocal.merged['title'], 'A');
  });

  test('conflicting notes keep both texts', () {
    final r = mergeFields(base: f(), local: f(notes: 'mine'), remote: f(notes: 'theirs'));
    expect(r.merged['notes'], 'mine\n---\ntheirs');
  });

  test('conflicting exdates are unioned; done wins', () {
    final r = mergeFields(
      base: f(rrule: 'FREQ=DAILY'),
      local: f(rrule: 'FREQ=DAILY', exdates: '20261208', completed: true),
      remote: f(rrule: 'FREQ=DAILY', exdates: '20261209', completed: false),
    );
    expect(r.merged['exdates'], '20261208,20261209');
    expect(r.merged['completed'], isTrue);
  });

  test('a field the remote cannot report counts as unchanged there', () {
    final remote = f()..remove('exdates');
    final r = mergeFields(
      base: f(rrule: 'FREQ=DAILY'),
      local: f(rrule: 'FREQ=DAILY', exdates: '20261208'),
      remote: remote..['rrule'] = 'FREQ=DAILY',
    );
    expect(r.merged['exdates'], '20261208');
    expect(remoteNeedsUpdate(r.merged, remote, f(rrule: 'FREQ=DAILY')), isTrue);
  });

  test('no base yet: the app wins, nothing reported as conflict', () {
    final r = mergeFields(base: null, local: f(title: 'App'), remote: f(title: 'Cal'));
    expect(r.merged['title'], 'App');
    expect(r.conflicts, isEmpty);
  });

  test('remoteNeedsUpdate is false when the remote already matches', () {
    expect(remoteNeedsUpdate(f(), f(), f()), isFalse);
    expect(remoteNeedsUpdate(f(title: 'x'), f(), f()), isTrue);
  });
}
