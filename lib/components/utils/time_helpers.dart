class ParsedTime {
  const ParsedTime({
    required this.hour,
    required this.minute,
    required this.period,
  });

  final String hour;
  final String minute;
  final String period;
}

ParsedTime parseTime(String timeString) {
  final match = RegExp(
    r'(\d{1,2}):(\d{2})\s*(AM|PM)',
    caseSensitive: false,
  ).firstMatch(timeString);
  if (match != null) {
    return ParsedTime(
      hour: match.group(1)!.padLeft(2, '0'),
      minute: match.group(2)!,
      period: match.group(3)!.toUpperCase(),
    );
  }
  return const ParsedTime(hour: '07', minute: '00', period: 'PM');
}

String formatTime(String hour, String minute, String period) {
  return '$hour:$minute ${period.toUpperCase()}';
}

String formatDuration(int seconds) {
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  return '${hours}h ${minutes}m';
}
