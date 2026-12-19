import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/theme_state.dart';
import '../widgets/cloud_sync_card.dart';
import '../widgets/soft_card.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SoftCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Consumer<ThemeState>(
                  builder: (context, theme, child) => SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: const Text('Mode Gelap'),
                    subtitle: const Text('Tersimpan di perangkat'),
                    value: theme.isDark,
                    onChanged: (value) =>
                        context.read<ThemeState>().setDark(value),
                  ),
                ),
                const Divider(height: 1),
                const ListTile(
                  enabled: false,
                  leading: Icon(Icons.notifications_outlined),
                  title: Text('Pengingat harian'),
                  subtitle: Text('Segera hadir'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const CloudSyncCard(),
        ],
      ),
    );
  }
}