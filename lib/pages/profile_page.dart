
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_profile.dart';
import '../state/account_state.dart';
import '../utils/app_colors.dart';
import '../widgets/soft_card.dart';
import 'settings_page.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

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
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await account.logout();
    }
  }

  // Membuka halaman Edit Profil
  void _openEditProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const EditProfilePage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select<AccountState, UserProfile?>(
      (s) => s.currentUser,
    );

    if (user == null) {
      return const SizedBox.shrink();
    }

    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Text(
              'Profil',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),

            const SizedBox(height: 20),

            // Kartu profil yang dapat ditekan
            Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(28),
              child: InkWell(
                key: const Key('profile_edit'),
                borderRadius: BorderRadius.circular(28),
                onTap: () => _openEditProfile(context),
                child: Ink(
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
                      CircleAvatar(
                        radius: 34,
                        backgroundColor:
                            Colors.white.withValues(alpha: 0.22),
                        child: Text(
                          user.initial,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      const SizedBox(width: 16),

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
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(
                                  alpha: 0.85,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Icon(
                        Icons.edit_outlined,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            SoftCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.settings_outlined,
                    ),
                    title: const Text('Pengaturan'),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const SettingsPage(),
                      ),
                    ),
                  ),

                  const Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                  ),

                  ListTile(
                    leading: const Icon(
                      Icons.info_outline_rounded,
                    ),
                    title: const Text('Tentang aplikasi'),
                    onTap: () => showAboutDialog(
                      context: context,
                      applicationName: 'KebiasaanKu',
                      applicationVersion: '1.0.0',
                      applicationLegalese:
                          'Proyek Akhir Pemrograman Mobile',
                    ),
                  ),

                  const Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                  ),

                  ListTile(
                    key: const Key('profile_logout'),
                    leading: Icon(
                      Icons.logout_rounded,
                      color: scheme.error,
                    ),
                    title: Text(
                      'Keluar',
                      style: TextStyle(
                        color: scheme.error,
                      ),
                    ),
                    onTap: () => _confirmLogout(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
