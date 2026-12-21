import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/reminder_state.dart';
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
                Consumer<ReminderState>(
                  builder: (context, reminder, child) => SwitchListTile(
                    secondary: const Icon(Icons.notifications_outlined),
                    title: const Text('Pengingat harian'),
                    subtitle: const Text('Terima notifikasi pengingat'),
                    value: reminder.enabled,
                    onChanged: reminder.busy
                        ? null
                        : (value) async {
                            final messenger = ScaffoldMessenger.of(context);
                            final error = await context
                                .read<ReminderState>()
                                .setEnabled(value);
                            if (error != null) {
                              messenger.showSnackBar(
                                SnackBar(content: Text(error)),
                              );
                            }
                          },
                  ),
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