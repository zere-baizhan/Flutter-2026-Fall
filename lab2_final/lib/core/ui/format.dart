String _two(int n) => n.toString().padLeft(2, '0');

/// 09:05
String formatTime(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

/// 11.12 09:05
String formatDateTime(DateTime t) =>
    '${_two(t.day)}.${_two(t.month)} ${formatTime(t)}';
