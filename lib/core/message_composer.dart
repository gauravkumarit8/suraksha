import 'models.dart';

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _two(int v) => v.toString().padLeft(2, '0');

String formatClock(DateTime t) {
  final l = t.toLocal();
  return '${_two(l.hour)}:${_two(l.minute)}';
}

String formatDateTime(DateTime t) {
  final l = t.toLocal();
  return '${formatClock(l)}, ${l.day} ${_months[l.month - 1]} ${l.year}';
}

String _who(String? userName) {
  final n = userName?.trim() ?? '';
  return n.isEmpty ? 'A Suraksha user' : n;
}

/// Builds the SOS SMS. ASCII only, so it stays in the cheaper GSM-7 encoding.
/// Every time-sensitive value carries the time it was observed.
String composeSosMessage({
  required String? userName,
  required DateTime now,
  LocationSnapshot? location,
  int? batteryPercent,
  DateTime? batteryObservedAt,
}) {
  final who = _who(userName);
  final lines = <String>['SOS - $who needs help.'];

  if (location == null) {
    lines.add('Location: not available.');
  } else {
    final acc = location.accuracyMeters == null
        ? ''
        : 'accuracy about ${location.accuracyMeters!.round()} m, ';
    final kind = location.isLastKnown ? 'LAST KNOWN, may be old, ' : '';
    lines.add(
      'Location: ${location.mapsLink} '
      '($acc${kind}as of ${formatDateTime(location.capturedAt)})',
    );
  }

  if (batteryPercent != null) {
    final at = batteryObservedAt == null
        ? ''
        : ' (as of ${formatClock(batteryObservedAt)})';
    lines.add('Battery: $batteryPercent%$at');
  }

  lines.add('Sent: ${formatDateTime(now)}');
  lines.add('Please call them now. If you cannot reach them, call 112.');
  return lines.join('\n');
}

String composeSafeMessage({required String? userName, required DateTime now}) {
  final who = _who(userName);
  return 'UPDATE - $who is safe now. Please ignore the earlier SOS message. '
      'Sent: ${formatDateTime(now)}';
}
