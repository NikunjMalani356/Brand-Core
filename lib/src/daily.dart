/// Calendar maths for daily challenges. A day is a number like 20261129, in
/// the phone's own time zone.
abstract final class Days {
  static int key(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

  static DateTime date(int key) => DateTime(key ~/ 10000, key % 10000 ~/ 100, key % 100);

  /// The day before. Built from year/month/day, so clock changes (summer
  /// time) can never skip or repeat a day.
  static int previous(int day) {
    final d = date(day);
    return key(DateTime(d.year, d.month, d.day - 1));
  }

  static int next(int day) {
    final d = date(day);
    return key(DateTime(d.year, d.month, d.day + 1));
  }

  static int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;
}

/// Which daily challenges were solved, and the streak that follows from it.
class DayLog {
  DayLog([Iterable<int> done = const []]) : _done = {...done};

  factory DayLog.fromJson(Object? data) =>
      DayLog(data is List ? data.whereType<num>().map((n) => n.toInt()) : const []);

  final Set<int> _done;

  int get total => _done.length;

  bool isDone(int day) => _done.contains(day);

  /// True if the day was not solved before.
  bool add(int day) => _done.add(day);

  /// Days in a row ending today. Before today's puzzle is solved it still
  /// shows the streak that ended yesterday.
  int streak(int today) {
    var day = isDone(today) ? today : Days.previous(today);
    var count = 0;
    while (isDone(day)) {
      count++;
      day = Days.previous(day);
    }
    return count;
  }

  /// The longest run ever.
  int get best {
    var best = 0;
    for (final day in _done) {
      if (_done.contains(Days.previous(day))) continue;
      var length = 1;
      var next = Days.next(day);
      while (_done.contains(next)) {
        length++;
        next = Days.next(next);
      }
      if (length > best) best = length;
    }
    return best;
  }

  int doneInMonth(int year, int month) {
    final prefix = year * 100 + month;
    return _done.where((d) => d ~/ 100 == prefix).length;
  }

  /// The monthly trophy: every day of the month solved.
  bool trophy(int year, int month) => doneInMonth(year, month) == Days.daysInMonth(year, month);

  List<int> toJson() => _done.toList()..sort();
}
