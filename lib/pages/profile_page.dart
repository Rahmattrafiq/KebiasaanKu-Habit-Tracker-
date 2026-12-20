
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/account_state.dart';
import '../state/habit_state.dart';
import '../utils/app_colors.dart';
import '../widgets/soft_card.dart';
import 'settings_page.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const Color brown = Color(0xFF61351F);
  static const Color cream = Color(0xFFF6EFE3);

  Future<void> _confirmLogout(BuildContext context) async {
    final account = context.read<AccountState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Anda perlu masuk lagi untuk melanjutkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await account.logout();
    }
  }

  void _openEditProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const EditProfilePage(),
      ),
    );
  }

  void _showAchievements(BuildContext context) {
    final state = context.read<HabitState>();
    final scheme = Theme.of(context).colorScheme;

    int bestStreak = 0;

    for (final habit in state.habits) {
      final streak = state.streakOf(habit.id);

      if (streak > bestStreak) {
        bestStreak = streak;
      }
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: scheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.emoji_events_rounded,
                size: 64,
                color: const Color(0xFFE9AD42),
              ),
              const SizedBox(height: 12),
              Text(
                'Pencapaian Kamu',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Setiap langkah kecil adalah kemajuan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              _AchievementTile(
                icon: Icons.check_circle_outline_rounded,
                title: 'Kebiasaan aktif',
                value: '${state.habits.length}',
              ),
              const SizedBox(height: 10),
              _AchievementTile(
                icon: Icons.local_fire_department_rounded,
                title: 'Streak aktif tertinggi',
                value: '$bestStreak hari',
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AccountState>().currentUser;

    final totalHabits = context.select<HabitState, int>(
      (state) => state.habits.length,
    );

    if (user == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;

    final background = scheme.surface;
    final primaryText = scheme.onSurface;
    final secondaryText = scheme.onSurfaceVariant;

    final photoPath = user.photoPath;

    final bool hasPhoto = photoPath != null &&
        photoPath.isNotEmpty &&
        File(photoPath).existsSync();

    return Scaffold(
      backgroundColor: background,
      body: Stack(
        children: [
          // Ornamen latar belakang menyesuaikan tema.
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _ProfileBackgroundPainter(
                  color: dark
                      ? scheme.surfaceContainerHighest.withValues(
                          alpha: 0.30,
                        )
                      : const Color(0xFFEBDCC8),
                ),
              ),
            ),
          ),

          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                18, 12, 18, 30,
              ),
              children: [
                // Judul halaman.
                Text(
                  'Profil',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                    height: 1.2,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Kelola akun dan pengaturan aplikasi',
                  style: TextStyle(
                    fontSize: 13,
                    color: secondaryText,
                  ),
                ),

                const SizedBox(height: 18),

                // Kartu profil.
                Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    key: const Key('profile_edit'),
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => _openEditProfile(context),
                    child: Ink(
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryDeep,
                            AppColors.primary,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: brown.withValues(
                              alpha: dark ? 0.05 : 0.12,
                            ),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Foto profil.
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.20,
                            ),
                            backgroundImage: hasPhoto
                                ? FileImage(File(photoPath))
                                : null,
                            child: hasPhoto
                                ? null
                                : Text(
                                    user.initial,
                                    style: const TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),

                          const SizedBox(width: 16),

                          // Nama dan email.
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  user.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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

                          const SizedBox(width: 8),

                          const Icon(
                            Icons.edit_outlined,
                            size: 23,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Banner motivasi.
                const _MotivationBanner(),

                const SizedBox(height: 16),

                // Menu profil.
                SoftCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _ProfileMenu(
                        icon: Icons.settings_outlined,
                        title: 'Pengaturan',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const SettingsPage(),
                          ),
                        ),
                      ),

                      const _MenuDivider(),

                      _ProfileMenu(
                        icon: Icons.emoji_events_outlined,
                        title: 'Pencapaian',
                        onTap: () => _showAchievements(context),
                      ),

                      const _MenuDivider(),

                      _ProfileMenu(
                        icon: Icons.info_outline_rounded,
                        title: 'Tentang aplikasi',
                        onTap: () => showAboutDialog(
                          context: context,
                          applicationName: 'KebiasaanKu',
                          applicationVersion: '1.0.0',
                          applicationLegalese:
                              'Proyek Akhir Pemrograman Mobile',
                          applicationIcon: const Icon(
                            Icons.local_fire_department_rounded,
                            color: Color(0xFFE9AD42),
                            size: 40,
                          ),
                        ),
                      ),

                      const _MenuDivider(),

                      ListTile(
                        key: const Key('profile_logout'),
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 18,
                        ),
                        leading: Icon(
                          Icons.logout_rounded,
                          color: scheme.error,
                          size: 25,
                        ),
                        title: Text(
                          'Keluar',
                          style: TextStyle(
                            fontSize: 15,
                            color: scheme.error,
                          ),
                        ),
                        onTap: () => _confirmLogout(context),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Informasi akun.
                Text(
                  'Informasi Akun',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: dark
                        ? primaryText
                        : brown,
                  ),
                ),

                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: dark
                        ? scheme.surfaceContainerHighest
                        : const Color(0xFFFFFCF7),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: dark
                        ? null
                        : [
                            BoxShadow(
                              color: brown.withValues(alpha: 0.04),
                              blurRadius: 15,
                              offset: const Offset(0, 6),
                            ),
                          ],
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: _AccountInfo(
                          icon: Icons.calendar_today_outlined,
                          label: 'Bergabung sejak',
                          value: 'Belum tersedia',
                        ),
                      ),

                      Container(
                        width: 1,
                        height: 38,
                        color: scheme.outlineVariant,
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: _AccountInfo(
                          icon: Icons.star_border_rounded,
                          label: 'Total Kebiasaan',
                          value: '$totalHabits',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Footer aplikasi.
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: scheme.outlineVariant,
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Habit Tracker',
                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryText,
                            ),
                          ),
                          Text(
                            'Versi 1.0.0',
                            style: TextStyle(
                              fontSize: 11,
                              color: secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: Divider(
                        color: scheme.outlineVariant,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Menu profil.
class _ProfileMenu extends StatelessWidget {
  const _ProfileMenu({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
      ),
      leading: Icon(
        icon,
        color: scheme.primary,
        size: 25,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          color: scheme.onSurface,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        size: 23,
        color: scheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}

// Garis pemisah menu.
class _MenuDivider extends StatelessWidget {
  const _MenuDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 14,
      endIndent: 14,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

// Banner motivasi.
class _MotivationBanner extends StatelessWidget {
  const _MotivationBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: dark
            ? scheme.surfaceContainerHighest
            : const Color(0xFFF3E5D2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: dark
              ? scheme.outlineVariant
              : const Color(0xFFEADBC8),
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _BannerBackgroundPainter(
                color: dark
                    ? scheme.surface.withValues(alpha: 0.30)
                    : const Color(0xFFEAD2B7),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 83,
                  height: 70,
                  child: CustomPaint(
                    painter: _PlantPainter(),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Setiap langkah kecil berarti.',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: dark
                              ? scheme.onSurface
                              : const Color(0xFF54311F),
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        'Bangun kebiasaan baik hari ini '
                        'untuk menjadi versi terbaik '
                        'dirimu esok hari.',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.5,
                          color: dark
                              ? scheme.onSurfaceVariant
                              : Colors.brown.shade700,
                        ),
                      ),
                    ],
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

// Informasi akun.
class _AccountInfo extends StatelessWidget {
  const _AccountInfo({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(
          icon,
          size: 25,
          color: scheme.primary,
        ),

        const SizedBox(width: 9),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: scheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Kartu pencapaian.
class _AchievementTile extends StatelessWidget {
  const _AchievementTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFFE9AD42),
            size: 28,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: scheme.onSurface,
              ),
            ),
          ),

          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: scheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

// Ilustrasi tanaman.
class _PlantPainter extends CustomPainter {
  const _PlantPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    canvas.scale(
      size.width / 100,
      size.height / 90,
    );

    final paint = Paint()
      ..style = PaintingStyle.fill;

    // Tanah.
    paint.color = const Color(0xFF96704D);

    final soil = Path()
      ..moveTo(20, 78)
      ..quadraticBezierTo(22, 66, 36, 67)
      ..quadraticBezierTo(50, 48, 63, 67)
      ..quadraticBezierTo(78, 65, 82, 78)
      ..quadraticBezierTo(51, 86, 20, 78)
      ..close();

    canvas.drawPath(soil, paint);

    // Batang tanaman.
    paint
      ..color = const Color(0xFF527347)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final stem = Path()
      ..moveTo(51, 67)
      ..quadraticBezierTo(49, 43, 39, 30)
      ..moveTo(51, 54)
      ..quadraticBezierTo(61, 35, 70, 27);

    canvas.drawPath(stem, paint);

    // Daun kiri.
    paint
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF71935D);

    final leftLeaf = Path()
      ..moveTo(49, 44)
      ..quadraticBezierTo(15, 44, 17, 15)
      ..quadraticBezierTo(50, 12, 49, 44)
      ..close();

    canvas.drawPath(leftLeaf, paint);

    // Daun kanan.
    paint.color = const Color(0xFF5D854E);

    final rightLeaf = Path()
      ..moveTo(53, 46)
      ..quadraticBezierTo(54, 14, 85, 19)
      ..quadraticBezierTo(87, 46, 53, 46)
      ..close();

    canvas.drawPath(rightLeaf, paint);

    // Bintang kecil.
    paint.color = const Color(0xFFE9B557);

    _drawSparkle(canvas, paint, 89, 7, 7);
    _drawSparkle(canvas, paint, 8, 51, 5);

    canvas.restore();
  }

  void _drawSparkle(
    Canvas canvas,
    Paint paint,
    double x,
    double y,
    double r,
  ) {
    final sparkle = Path()
      ..moveTo(x, y - r)
      ..quadraticBezierTo(x + 1, y - 1, x + r, y)
      ..quadraticBezierTo(x + 1, y + 1, x, y + r)
      ..quadraticBezierTo(x - 1, y + 1, x - r, y)
      ..quadraticBezierTo(x - 1, y - 1, x, y - r)
      ..close();

    canvas.drawPath(sparkle, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// Ornamen banner.
class _BannerBackgroundPainter extends CustomPainter {
  const _BannerBackgroundPainter({
    required this.color,
  });

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;

    final w = size.width;
    final h = size.height;

    final left = Path()
      ..moveTo(0, h * 0.80)
      ..cubicTo(
        w * 0.13, h * 0.50,
        w * 0.23, h * 0.68,
        w * 0.30, h,
      )
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(left, paint);

    final right = Path()
      ..moveTo(w * 0.90, 0)
      ..quadraticBezierTo(
        w * 0.91, h * 0.18,
        w * 0.97, h * 0.23,
      )
      ..quadraticBezierTo(
        w, h * 0.25,
        w, h * 0.45,
      )
      ..lineTo(w, 0)
      ..close();

    canvas.drawPath(right, paint);

    final bottom = Path()
      ..moveTo(w * 0.72, h)
      ..quadraticBezierTo(
        w * 0.80, h * 0.76,
        w * 0.88, h * 0.86,
      )
      ..quadraticBezierTo(
        w * 0.94, h * 0.90,
        w, h * 0.60,
      )
      ..lineTo(w, h)
      ..close();

    canvas.drawPath(bottom, paint);
  }

  @override
  bool shouldRepaint(covariant _BannerBackgroundPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

// Gelombang latar belakang halaman.
class _ProfileBackgroundPainter extends CustomPainter {
  const _ProfileBackgroundPainter({
    required this.color,
  });

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;

    final w = size.width;
    final h = size.height;

    // Gelombang kanan atas.
    final top = Path()
      ..moveTo(w * 0.91, 0)
      ..cubicTo(
        w * 0.82, h * 0.02,
        w * 0.96, h * 0.08,
        w * 0.73, h * 0.10,
      )
      ..quadraticBezierTo(
        w * 0.62, h * 0.13,
        w * 0.76, h * 0.16,
      )
      ..quadraticBezierTo(
        w * 0.91, h * 0.15,
        w, h * 0.09,
      )
      ..lineTo(w, 0)
      ..close();

    canvas.drawPath(top, paint);

    // Gelombang bagian bawah.
    final bottom = Path()
      ..moveTo(0, h * 0.88)
      ..cubicTo(
        w * 0.19, h * 0.87,
        w * 0.23, h * 0.97,
        w * 0.48, h * 0.96,
      )
      ..cubicTo(
        w * 0.78, h * 0.98,
        w * 0.82, h * 0.85,
        w, h * 0.84,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    canvas.drawPath(bottom, paint);
  }

  @override
  bool shouldRepaint(covariant _ProfileBackgroundPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
