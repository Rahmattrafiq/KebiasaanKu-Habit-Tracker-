
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../widgets/animated_circles_background.dart';
import '../widgets/animated_streak_icon.dart';
import '../widgets/tap_fire_burst.dart';

import 'login_page.dart';
import 'register_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryDeep,
              AppColors.primary,
              AppColors.primaryLight,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: AnimatedCirclesBackground(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          // LOGO API DENGAN EFEK FIRE BURST
                          TapFireBurst(
                            child: Container(
                              padding: const EdgeInsets.all(22),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(
                                  alpha: 0.18,
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(
                                    alpha: 0.35,
                                  ),
                                  width: 1.5,
                                ),
                              ),
                              child: const AnimatedStreakIcon(
                                size: 64,
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // NAMA APLIKASI
                          const Text(
                            'KebiasaanKu',
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
                          ),

                          const SizedBox(height: 8),

                          // TAGLINE
                          Text(
                            'Satu centang kecil, perubahan besar.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.white.withValues(
                                alpha: 0.85,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // PANEL BAWAH
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    24,
                    28,
                    24,
                    24 + bottomInset,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(
                        'Mulai kebiasaan baikmu',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        'Lacak kegiatan harian, jaga streak, '
                        'dan lihat kemajuanmu setiap minggu.',
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // TOMBOL MASUK
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('welcome_login'),
                          onPressed: () => _open(
                            context,
                            const LoginPage(),
                          ),
                          child: const Text('Masuk'),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // TOMBOL DAFTAR
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          key: const Key('welcome_register'),
                          onPressed: () => _open(
                            context,
                            const RegisterPage(),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(64, 52),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: const Text('Buat akun baru'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
