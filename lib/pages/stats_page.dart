
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/habit_state.dart';
import '../utils/app_colors.dart';
import '../utils/date_helper.dart';
import '../utils/habit_style.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_ring.dart';
import '../widgets/soft_card.dart';
import '../widgets/animated_streak_icon.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Consumer<HabitState>(
          builder: (context, state, child) {
            final counts = state.weekDayDoneCounts();
            final total = state.totalCount;
            final rate = state.weekCompletionRate;
            final todayIndex = state.today.weekday - 1;

            var best = 0;

            for (final habit in state.habits) {
              final s = state.bestStreakOf(habit.id);
              if (s > best) best = s;
            }

            final String message;

            if (rate >= 0.8) {
              message = 'Konsisten sekali! Pertahankan.';
            } else if (rate >= 0.5) {
              message = 'Sudah separuh jalan, terus semangat.';
            } else {
              message = 'Ayo tambah centang minggu ini.';
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                Text(
                  'Statistik',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),

                const SizedBox(height: 2),

                Text(
                  'Ringkasan minggu ini',
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 20),

                if (state.habits.isEmpty)
                  const EmptyState(
                    icon: Icons.bar_chart_rounded,
                    title: 'Belum ada data',
                    message:
                        'Statistik muncul setelah Anda menambahkan kebiasaan.',
                  )
                else ...[
                  // RINGKASAN CAPAIAN
                  SoftCard(
                    child: Row(
                      children: [
                        ProgressRing(
                          progress: rate,
                          size: 110,
                          stroke: 12,
                          color: scheme.primary,
                          trackColor:
                              scheme.primary.withValues(alpha: 0.15),
                          child: Text(
                            '${(rate * 100).round()}%',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),

                        const SizedBox(width: 20),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Capaian minggu ini',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),

                              const SizedBox(height: 6),

                              Text(
                                message,
                                style: TextStyle(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // RINGKASAN STATISTIK
                  Row(
                    children: [
                      Expanded(
                        child: _MiniStat(
                          icon: Icons.check_circle_rounded,
                          color: AppColors.success,
                          value: '${state.doneTodayCount}/$total',
                          label: 'Hari ini',
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: _MiniStat(
                          icon: Icons.local_fire_department_rounded,
                          color: AppColors.accent,
                          value: '$best',
                          label: 'Streak terbaik',
                          animatedFlame: true,
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: _MiniStat(
                          icon: Icons.checklist_rounded,
                          color: scheme.primary,
                          value: '$total',
                          label: 'Kebiasaan',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // GRAFIK PENYELESAIAN HARIAN
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Selesai per hari',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 16),

                        SizedBox(
                          height: 140,
                          child: Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.end,
                            children: [
                              for (var i = 0; i < 7; i++)
                                Expanded(
                                  child: _Bar(
                                    label: dayShortId[i],
                                    count: counts[i],
                                    total: total,
                                    highlight: i == todayIndex,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Per kebiasaan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // DETAIL SETIAP KEBIASAAN
                  for (final habit in state.habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SoftCard(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: HabitStyle.of(habit.name)
                                        .color
                                        .withValues(alpha: 0.14),
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    HabitStyle.of(habit.name).icon,
                                    size: 20,
                                    color:
                                        HabitStyle.of(habit.name).color,
                                  ),
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: Text(
                                    habit.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),

                                Text(
                                  '${state.weekCountOf(habit.id)}/${habit.weeklyTarget}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            LinearProgressIndicator(
                              value: state.weekProgressOf(habit),
                              minHeight: 8,
                              color:
                                  HabitStyle.of(habit.name).color,
                              backgroundColor:
                                  HabitStyle.of(habit.name)
                                      .color
                                      .withValues(alpha: 0.15),
                              borderRadius:
                                  BorderRadius.circular(8),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

// MINI STATISTIK
class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    this.animatedFlame = false,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;
  final bool animatedFlame;

  @override
  Widget build(BuildContext context) {
    final showFlame =
        animatedFlame && (int.tryParse(value) ?? 0) > 0;

    return SoftCard(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 14,
      ),
      child: Column(
        children: [
          if (showFlame)
            const AnimatedStreakIcon(size: 26)
          else
            Icon(icon, color: color),

          const SizedBox(height: 6),

          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),

          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context)
                  .colorScheme
                  .onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// GRAFIK HARIAN
class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.count,
    required this.total,
    required this.highlight,
  });

  final String label;
  final int count;
  final int total;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ratio = total == 0 ? 0.0 : count / total;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '$count',
          style: const TextStyle(fontSize: 11),
        ),

        const SizedBox(height: 4),

        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
          height: 8 + 72 * ratio,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: highlight
                ? scheme.primary
                : scheme.primary.withValues(alpha: 0.30),
            borderRadius: BorderRadius.circular(8),
          ),
        ),

        const SizedBox(height: 6),

        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight:
                highlight ? FontWeight.w700 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
