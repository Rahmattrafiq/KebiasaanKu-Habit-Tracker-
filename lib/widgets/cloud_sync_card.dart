import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/cloud_service.dart';
import '../state/account_state.dart';
import '../state/habit_state.dart';
import 'soft_card.dart';

/// Menampilkan jumlah kebiasaan di cloud secara realtime (StreamBuilder)
/// dan jumlah perubahan lokal yang menunggu sinkronisasi.
class CloudSyncCard extends StatefulWidget {
  const CloudSyncCard({super.key});

  @override
  State<CloudSyncCard> createState() => _CloudSyncCardState();
}

class _CloudSyncCardState extends State<CloudSyncCard> {
  Stream<int>? _countStream;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    final uid = context.read<AccountState>().currentUser?.uid;
    if (uid != null) {
      _countStream = context.read<CloudService>().watchHabitCount(uid);
    }
  }

  Future<void> _syncNow() async {
    final habits = context.read<HabitState>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _syncing = true);
    final ok = await habits.syncNow();
    if (!mounted) return;
    setState(() => _syncing = false);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Sinkronisasi selesai.'
              : 'Belum bisa tersinkron. Periksa koneksi internet.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pending = context.select<HabitState, int>((s) => s.pendingCount);

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.cloud_sync_outlined),
              const SizedBox(width: 8),
              Text(
                'Sinkronisasi cloud',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          StreamBuilder<int>(
            stream: _countStream,
            builder: (context, snapshot) {
              final String text;
              if (_countStream == null) {
                text = 'Belum masuk akun.';
              } else if (snapshot.hasError) {
                text = 'Tidak dapat membaca cloud.';
              } else if (!snapshot.hasData) {
                text = 'Menghubungkan ke cloud...';
              } else {
                text = 'Di cloud: ${snapshot.data} kebiasaan';
              }
              return Text(text);
            },
          ),
          const SizedBox(height: 4),
          Text(
            pending == 0
                ? 'Semua perubahan sudah tersinkron.'
                : '$pending perubahan menunggu sinkronisasi.',
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _syncing ? null : _syncNow,
            icon: const Icon(Icons.sync_rounded),
            label: Text(_syncing ? 'Menyinkronkan...' : 'Sinkronkan sekarang'),
          ),
        ],
      ),
    );
  }
}