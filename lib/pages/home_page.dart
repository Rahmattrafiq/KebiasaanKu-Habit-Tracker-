import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/account_state.dart';
import '../state/habit_state.dart';
import '../state/quote_state.dart';
import '../utils/app_colors.dart';
import '../utils/date_helper.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_check_tile.dart';
import '../widgets/progress_ring.dart';
import '../widgets/soft_card.dart';
import '../widgets/week_strip.dart';
import 'habit_detail_page.dart';
import 'settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AccountState>().currentUser;

    final name = user?.name ?? '';
    final photoPath = user?.photoPath;

    final bool hasPhoto = photoPath != null &&
        photoPath.isNotEmpty &&
        File(photoPath).existsSync();

    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            // Header halaman Home
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Foto profil pengguna
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withValues(
                        alpha: 0.25,
                      ),
                      width: 1.5,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primary,
                    backgroundImage: hasPhoto
                        ? FileImage(File(photoPath))
                        : null,
                    child: hasPhoto
                        ? null
                        : Text(
                            user?.initial ?? '?',
                            style: const TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),

                const SizedBox(width: 12),

                // Nama pengguna dan tanggal
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Halo, $name',
                          softWrap: true,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                              ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          formatLongDate(DateTime.now()),
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Tombol pengaturan
                SoftCard(
                  radius: 16,
                  padding: const EdgeInsets.all(12),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const SettingsPage(),
                    ),
                  ),
                  child: const Icon(
                    Icons.settings_rounded,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Consumer<HabitState>(
              builder: (context, state, child) {
                final selected = _selected ?? state.today;

                final isToday =
                    dateKey(selected) == dateKey(state.today);

                final done = state.doneCountOn(selected);
                final total = state.totalCount;
                final habits = state.habits;

                return Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    // Kalender mingguan
                    WeekStrip(
                      today: state.today,
                      selected: selected,
                      doneCountOn: state.doneCountOn,
                      onSelect: (day) {
                        setState(() {
                          _selected = day;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    // Kartu progres kebiasaan
                    _HeroCard(
                      done: done,
                      total: total,
                      label: isToday
                          ? 'Progres hari ini'
                          : formatLongDate(selected),
                    ),

                    const SizedBox(height: 12),

                    // Kutipan motivasi
                    const _QuoteCard(),

                    const SizedBox(height: 24),

                    // Judul daftar kebiasaan
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Kebiasaan',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),

                        Text(
                          '$done/$total selesai',
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Daftar kebiasaan
                    if (habits.isEmpty)
                      const EmptyState(
                        icon: Icons.add_task_rounded,
                        title: 'Belum ada kebiasaan',
                        message:
                            'Buka tab Kebiasaan untuk menambahkan yang pertama.',
                      )
                    else
                      for (final habit in habits)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: 12,
                          ),
                          child: HabitCheckTile(
                            habit: habit,
                            done: state.isDoneOn(
                              habit.id,
                              selected,
                            ),
                            streak: state.streakOf(habit.id),
                            onToggle: () => context
                                .read<HabitState>()
                                .toggleOn(
                                  habit.id,
                                  selected,
                                ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    HabitDetailPage(
                                  habit: habit,
                                ),
                              ),
                            ),
                          ),
                        ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Kartu progres kebiasaan
class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.done,
    required this.total,
    required this.label,
  });

  final int done;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : done / total;

    final String title;
    final String subtitle;

    if (total == 0) {
      title = 'Belum ada kebiasaan';
      subtitle = 'Tambahkan di tab Kebiasaan.';
    } else if (done == total) {
      title = 'Semua selesai!';
      subtitle = 'Kamu menuntaskan semua kebiasaan.';
    } else if (done == 0) {
      title = 'Ayo mulai!';
      subtitle = 'Centang satu kebiasaan untuk memulai.';
    } else {
      title = 'Sedikit lagi!';
      subtitle = 'Tinggal ${total - done} kebiasaan lagi.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primaryDeep,
            AppColors.primary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(
              alpha: 0.30,
            ),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          ProgressRing(
            progress: progress,
            size: 96,
            stroke: 10,
            color: Colors.white,
            trackColor: Colors.white.withValues(
              alpha: 0.25,
            ),
            child: Text(
              '$done/$total',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          const SizedBox(width: 20),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(
                      alpha: 0.75,
                    ),
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(
                      alpha: 0.85,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Kartu kutipan motivasi
class _QuoteCard extends StatelessWidget {
  const _QuoteCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Consumer<QuoteState>(
      builder: (context, state, child) {
        return FutureBuilder<QuoteResult>(
          future: state.future,
          builder: (context, snapshot) {
            final loading =
                snapshot.connectionState != ConnectionState.done;

            final failed = snapshot.hasError;

            final Widget content;

            if (loading) {
              // Kondisi loading
              content = const LinearProgressIndicator();
            } else if (failed) {
              // Kondisi error
              content = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gagal memuat kutipan: ${snapshot.error}',
                    style: TextStyle(
                      color: scheme.error,
                    ),
                  ),

                  TextButton.icon(
                    onPressed: () {
                      context.read<QuoteState>().reload();
                    },
                    icon: const Icon(
                      Icons.refresh_rounded,
                    ),
                    label: const Text('Coba lagi'),
                  ),
                ],
              );
            } else {
              final result = snapshot.data;

              if (result == null || result.quote.text.trim().isEmpty) {
                // Kondisi kutipan kosong
                content = const Text(
                  'Belum ada kutipan untuk hari ini.',
                );
              } else {
                // Kondisi berhasil
                content = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.quote.text,
                      style: const TextStyle(
                        fontStyle: FontStyle.italic,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      result.quote.author,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),

                    if (result.fromCache) ...[
                      const SizedBox(height: 6),

                      Text(
                        'Offline: menampilkan kutipan terakhir',
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                );
              }
            }

            final canSend =
                !loading && !failed && !state.isSending;

            return SoftCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(
                        alpha: 0.14,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.format_quote_rounded,
                      color: AppColors.accent,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: content,
                  ),

                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Kutipan lain',
                        icon: const Icon(
                          Icons.refresh_rounded,
                        ),
                        onPressed: loading
                            ? null
                            : () => context
                                .read<QuoteState>()
                                .reload(),
                      ),

                      IconButton(
                        tooltip: 'Kirim kutipan favorit',
                        icon: const Icon(
                          Icons.favorite_border_rounded,
                        ),
                        onPressed: canSend
                            ? () async {
                                final messenger =
                                    ScaffoldMessenger.of(context);

                                final message = await context
                                    .read<QuoteState>()
                                    .sendFavorite();

                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(message),
                                  ),
                                );
                              }
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
