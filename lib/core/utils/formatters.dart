/// Text formatting for prices and dates (no intl package needed).
library;

const List<String> _months = [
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

/// 4.99 → "$4.99".
String formatMoney(double value) => '\$${value.toStringAsFixed(2)}';

/// Like [formatMoney] but a zero price reads "Free".
String formatPrice(double value) => value <= 0 ? 'Free' : formatMoney(value);

/// 75 → "−75%" (a real minus sign, U+2212).
String formatDiscount(int percent) => '\u2212$percent%';

/// 14 Mar 2025.
String formatDate(DateTime date) => '${date.day} ${_months[date.month - 1]} ${date.year}';

/// 14:32.
String formatTime(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

/// "today, 14:32" / "yesterday, 09:05" / "14 Mar 2025, 14:32".
String formatRelativeDateTime(DateTime time, DateTime now) {
  final day = DateTime(time.year, time.month, time.day);
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(day).inDays;
  final prefix = switch (diff) {
    0 => 'today',
    1 => 'yesterday',
    _ => formatDate(time),
  };
  return '$prefix, ${formatTime(time)}';
}

/// 950 → "950 B", 12 700 → "12.4 KB", 13 000 000 → "12.4 MB".
String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
