const List<String> dayShortId = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

const List<String> dayLongId = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const List<String> monthLongId = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime addDays(DateTime d, int days) {
  return DateTime(d.year, d.month, d.day + days);
}

/// Kunci tanggal 'yyyy-MM-dd' untuk disimpan (SQLite, Firestore).
String dateKey(DateTime d) {
  final x = dateOnly(d);
  final mm = x.month.toString().padLeft(2, '0');
  final dd = x.day.toString().padLeft(2, '0');
  return '${x.year.toString().padLeft(4, '0')}-$mm-$dd';
}

/// Senin pada minggu yang memuat [d].
DateTime startOfWeek(DateTime d) {
  final x = dateOnly(d);
  return addDays(x, -(x.weekday - DateTime.monday));
}

String formatLongDate(DateTime d) {
  return '${dayLongId[d.weekday - 1]}, ${d.day} ${monthLongId[d.month - 1]} ${d.year}';
}