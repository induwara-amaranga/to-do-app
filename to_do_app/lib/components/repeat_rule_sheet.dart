import 'package:flutter/material.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/themes/app_colors.dart';

/// "Custom repeat" editor. Offers only what Google, Outlook and the Android
/// calendar can all store, and previews the next dates. Pops the rule text
/// (e.g. "FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,TH") or null when cancelled.
class RepeatRuleSheet extends StatefulWidget {
  /// First occurrence (local wall time): the defaults follow from it.
  final DateTime start;
  final String? initialRule;

  const RepeatRuleSheet({super.key, required this.start, this.initialRule});

  static Future<String?> show(
    BuildContext context, {
    required DateTime start,
    String? initialRule,
  }) => showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => RepeatRuleSheet(start: start, initialRule: initialRule),
  );

  @override
  State<RepeatRuleSheet> createState() => _RepeatRuleSheetState();
}

enum _End { never, onDate, after }

class _RepeatRuleSheetState extends State<RepeatRuleSheet> {
  Freq _freq = Freq.weekly;
  int _interval = 1;
  Set<int> _days = {};
  bool _monthByWeekday = false;
  _End _end = _End.never;
  DateTime? _until;
  int _count = 10;

  @override
  void initState() {
    super.initState();
    _days = {widget.start.weekday};
    final r = RRule.tryParse(widget.initialRule);
    if (r != null) {
      _freq = r.freq;
      _interval = r.interval;
      if (r.freq == Freq.weekly && r.byDay.isNotEmpty) {
        _days = r.byDay.map((b) => b.weekday).toSet();
      }
      _monthByWeekday = r.freq == Freq.monthly && r.byDay.isNotEmpty;
      if (r.count != null) {
        _end = _End.after;
        _count = r.count!;
      } else if (r.until != null) {
        _end = _End.onDate;
        _until = r.until;
      }
    }
  }

  /// The start's weekday as the nth (or last) of its month.
  ByDay get _startNth {
    final s = widget.start;
    final ord = (s.day - 1) ~/ 7 + 1;
    return ByDay(s.weekday, ord > 4 ? -1 : ord); // a 5th weekday is the last
  }

  RRule get _rule => RRule(
    _freq,
    interval: _interval,
    byDay: switch (_freq) {
      Freq.weekly => [for (final d in _days) ByDay(d)],
      Freq.monthly when _monthByWeekday => [_startNth],
      _ => const [],
    },
    count: _end == _End.after ? _count : null,
    until: _end == _End.onDate ? _until : null,
  ).normalizedFor(widget.start);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final unit = switch (_freq) {
      Freq.daily => _interval == 1 ? 'day' : 'days',
      Freq.weekly => _interval == 1 ? 'week' : 'weeks',
      Freq.monthly => _interval == 1 ? 'month' : 'months',
      Freq.yearly => _interval == 1 ? 'year' : 'years',
    };
    final preview = _rule.occurrences(widget.start).take(5).toList();
    final nth = _startNth;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Custom repeat', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Every'),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: _interval > 1 ? () => setState(() => _interval--) : null,
                ),
                Text('$_interval', style: const TextStyle(fontSize: 18)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: _interval < 99 ? () => setState(() => _interval++) : null,
                ),
                const SizedBox(width: 8),
                DropdownButton<Freq>(
                  value: _freq,
                  underline: const SizedBox(),
                  items: [
                    for (final f in Freq.values)
                      DropdownMenuItem(
                        value: f,
                        child: Text(switch (f) {
                          Freq.daily => 'day',
                          Freq.weekly => 'week',
                          Freq.monthly => 'month',
                          Freq.yearly => 'year',
                        }),
                      ),
                  ],
                  onChanged: (f) => setState(() => _freq = f!),
                ),
                Text(_interval == 1 ? '' : ' ($unit)'),
              ],
            ),
            if (_freq == Freq.weekly) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: [
                  for (var d = 1; d <= 7; d++)
                    FilterChip(
                      label: Text(weekdayShort[d - 1].substring(0, 2)),
                      selected: _days.contains(d),
                      onSelected:
                          (on) => setState(() {
                            if (on) {
                              _days.add(d);
                            } else if (_days.length > 1) {
                              _days.remove(d);
                            }
                          }),
                    ),
                ],
              ),
            ],
            if (_freq == Freq.monthly) ...[
              RadioListTile<bool>(
                contentPadding: EdgeInsets.zero,
                value: false,
                groupValue: _monthByWeekday,
                title: Text('On day ${widget.start.day}'),
                onChanged: (v) => setState(() => _monthByWeekday = v!),
              ),
              RadioListTile<bool>(
                contentPadding: EdgeInsets.zero,
                value: true,
                groupValue: _monthByWeekday,
                title: Text(
                  'On the ${nth.ordinal == -1 ? 'last' : ordinalWord(nth.ordinal!)} '
                  '${weekdayShort[nth.weekday - 1]}',
                ),
                onChanged: (v) => setState(() => _monthByWeekday = v!),
              ),
            ],
            const Divider(height: 24),
            const Text('Ends'),
            RadioListTile<_End>(
              contentPadding: EdgeInsets.zero,
              value: _End.never,
              groupValue: _end,
              title: const Text('Never'),
              onChanged: (v) => setState(() => _end = v!),
            ),
            RadioListTile<_End>(
              contentPadding: EdgeInsets.zero,
              value: _End.onDate,
              groupValue: _end,
              title: Text(
                _until == null
                    ? 'On a date'
                    : 'On ${_until!.day} ${monthShort[_until!.month - 1]} ${_until!.year}',
              ),
              onChanged: (v) async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _until ?? widget.start.add(const Duration(days: 30)),
                  firstDate: widget.start,
                  lastDate: DateTime(widget.start.year + 20),
                );
                if (picked != null) {
                  setState(() {
                    _until = picked;
                    _end = _End.onDate;
                  });
                }
              },
            ),
            RadioListTile<_End>(
              contentPadding: EdgeInsets.zero,
              value: _End.after,
              groupValue: _end,
              title: Row(
                children: [
                  const Text('After '),
                  IconButton(
                    icon: const Icon(Icons.remove, size: 18),
                    onPressed:
                        _count > 1
                            ? () => setState(() {
                              _count--;
                              _end = _End.after;
                            })
                            : null,
                  ),
                  Text('$_count'),
                  IconButton(
                    icon: const Icon(Icons.add, size: 18),
                    onPressed:
                        () => setState(() {
                          _count++;
                          _end = _End.after;
                        }),
                  ),
                  const Text(' times'),
                ],
              ),
              onChanged: (v) => setState(() => _end = v!),
            ),
            const Divider(height: 24),
            Text(
              _rule.describe(widget.start),
              style: TextStyle(color: colors.accent, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              'Next: ${preview.map((d) => '${weekdayShort[d.weekday - 1]} ${d.day} ${monthShort[d.month - 1]}').join(' · ')}',
              style: TextStyle(color: colors.muted, fontSize: 12.5),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => Navigator.pop(context, _rule.toString()),
                  child: const Text('Done'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
