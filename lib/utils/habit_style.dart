
import 'package:flutter/material.dart';
import 'app_colors.dart';

class HabitStyle {
  final IconData icon;
  final Color color;

  const HabitStyle(this.icon, this.color);

  static HabitStyle of(String name) {
    final n = name.toLowerCase();

    bool has(List<String> keys) =>
        keys.any((k) => n.contains(k));

    // Belajar
    if (has([
      'belajar', 'baca', 'kuliah',
      'tugas', 'coding', 'ngoding'
    ])) {
      return const HabitStyle(
        Icons.menu_book_rounded,
        Color(0xFFE6A928),
      );
    }

    // Olahraga
    if (has([
      'olahraga', 'lari', 'gym',
      'jalan', 'senam', 'push'
    ])) {
      return const HabitStyle(
        Icons.fitness_center_rounded,
        Color(0xFFB65A35),
      );
    }

    // Tidur
    if (has(['tidur', 'bangun'])) {
      return const HabitStyle(
        Icons.bedtime_rounded,
        Color(0xFF8A6046),
      );
    }

    // Minum air
    if (has(['minum', 'air'])) {
      return const HabitStyle(
        Icons.water_drop_rounded,
        Color(0xFF4A9ACB),
      );
    }

    // Makan
    if (has(['makan', 'sayur', 'buah', 'diet'])) {
      return const HabitStyle(
        Icons.restaurant_rounded,
        Color(0xFFD99024),
      );
    }

    // Meditasi dan ibadah
    if (has([
      'meditasi', 'doa', 'ibadah',
      'syukur', 'jurnal', 'tulis'
    ])) {
      return const HabitStyle(
        Icons.self_improvement_rounded,
        Color(0xFF71845A),
      );
    }

    // Default
    return const HabitStyle(
      Icons.task_alt_rounded,
      AppColors.primary,
    );
  }
}
