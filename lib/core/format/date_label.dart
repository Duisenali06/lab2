/// "20.12.2026 19:30" without the intl package.
abstract final class DateLabel {
  static String of(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}.${two(d.month)}.${d.year} '
        '${two(d.hour)}:${two(d.minute)}';
  }
}
