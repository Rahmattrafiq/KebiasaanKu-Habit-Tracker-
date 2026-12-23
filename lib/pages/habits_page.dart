import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../state/habit_state.dart';
import '../utils/date_helper.dart';
import '../utils/habit_style.dart';
import '../widgets/empty_state.dart';
import '../widgets/soft_card.dart';
import '../widgets/streak_chip.dart';
import 'habit_detail_page.dart';
import 'habit_form_page.dart';

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('habits_add'),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const HabitFormPage()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: SafeArea(
        child: Consumer<HabitState>(
          builder: (context, state, child) {
            final habits = state.habits;
            final weekStart = startOfWeek(state.today);

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
              children: [
                Text(
                  'Kebiasaan',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${habits.length} kebiasaan aktif',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 20),
                if (habits.isEmpty)
                  const EmptyState(
                    icon: Icons.add_task_rounded,
                    title: 'Belum ada kebiasaan',
                    message: 'Tekan Tambah untuk membuat kebiasaan pertama Anda.',
                  )
                else
                  for (final habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _HabitCard(
                        habit: habit,
                        state: state,
                        weekStart: weekStart,
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.state,
    required this.weekStart,
  });

  final Habit habit;
  final HabitState state;
  final DateTime weekStart;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = HabitStyle.of(habit.name);
    final done = state.weekCountOf(habit.id);

    return SoftCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HabitDetailPage(
           habit: habit
          )
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: style.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(style.icon, color: style.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$done dari ${habit.weeklyTarget} hari minggu ini',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              StreakChip(streak: state.streakOf(habit.id)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: List<Widget>.generate(7, (i) {
              final isDone = state.isDoneOn(habit.id, addDays(weekStart, i));
              return Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: isDone
                            ? style.color
                            : style.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dayShortId[i][0],
                      style: TextStyle(
                        fontSize: 10,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}