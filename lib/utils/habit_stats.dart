import 'date_helper.dart';

/// Streak berjalan: hari beruntun yang selesai. Jika hari ini belum
/// dicentang, streak tetap dihitung dari kemarin (belum putus).
int currentStreak(Set<String> doneDates, DateTime today) {
  var cursor = dateOnly(today);
  if (!doneDates.contains(dateKey(cursor))) {
    cursor = addDays(cursor, -1);
  }
  var streak = 0;
  while (doneDates.contains(dateKey(cursor))) {
    streak++;
    cursor = addDays(cursor, -1);
  }
  return streak;
}

/// Streak terpanjang sepanjang riwayat.
int longestStreak(Set<String> doneDates) {
  if (doneDates.isEmpty) return 0;
  final days = doneDates.map(DateTime.parse).toList()..sort();
  var best = 1;
  var run = 1;
  for (var i = 1; i < days.length; i++) {
    if (addDays(days[i - 1], 1) == days[i]) {
      run++;
      if (run > best) best = run;
    } else {
      run = 1;
    }
  }
  return best;
}

/// Jumlah hari selesai pada minggu (Senin-Minggu) yang memuat [anyDayInWeek].
int doneInWeek(Set<String> doneDates, DateTime anyDayInWeek) {
  final start = startOfWeek(anyDayInWeek);
  var count = 0;
  for (var i = 0; i < 7; i++) {
    if (doneDates.contains(dateKey(addDays(start, i)))) count++;
  }
  return count;
}

/// Progres 0.0 sampai 1.0 terhadap target mingguan.
double weeklyProgress(int done, int target) {
  if (target <= 0) return 0;
  return (done / target).clamp(0.0, 1.0).toDouble();
}