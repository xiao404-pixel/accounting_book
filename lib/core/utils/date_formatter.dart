abstract final class DateFormatter {
  static String short(DateTime date) {
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
  }

  static String full(DateTime date) {
    return '${date.year} 年 ${date.month} 月 ${date.day} 日';
  }
}
