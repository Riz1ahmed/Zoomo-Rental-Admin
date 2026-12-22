/// Preserves nanosecond timestamp identity without a database dependency.
class RecordInstant implements Comparable<RecordInstant> {
  final int seconds;
  final int nanoseconds;
  const RecordInstant(this.seconds, this.nanoseconds);
  factory RecordInstant.fromDate(DateTime date) {
    final micros = date.microsecondsSinceEpoch;
    final seconds = (micros / Duration.microsecondsPerSecond).floor();
    return RecordInstant(
        seconds, (micros - seconds * Duration.microsecondsPerSecond) * 1000);
  }
  DateTime toDate() => DateTime.fromMicrosecondsSinceEpoch(
      seconds * Duration.microsecondsPerSecond + nanoseconds ~/ 1000);
  @override
  int compareTo(RecordInstant other) {
    final result = seconds.compareTo(other.seconds);
    return result == 0 ? nanoseconds.compareTo(other.nanoseconds) : result;
  }

  @override
  bool operator ==(Object other) =>
      other is RecordInstant &&
      seconds == other.seconds &&
      nanoseconds == other.nanoseconds;
  @override
  int get hashCode => Object.hash(seconds, nanoseconds);
}
