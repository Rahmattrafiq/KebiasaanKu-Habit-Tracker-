import 'package:flutter/foundation.dart';
import '../services/notification_service.dart';
import '../storage/settings_storage.dart';

/// State preferensi pengingat harian (disimpan di shared_preferences).
class ReminderState extends ChangeNotifier {
  ReminderState({
    required this._service,
    required this._storage,
  });

  final NotificationService _service;
  final SettingsStorage _storage;

  bool _enabled = false;
  bool _busy = false;

  bool get enabled => _enabled;
  bool get busy => _busy;

  Future<void> load() async {
    _enabled = await _storage.getReminderEnabled();
    notifyListeners();
  }

  /// Mengembalikan null bila berhasil, atau pesan kesalahan.
  Future<String?> setEnabled(bool value) async {
    if (_busy) return null;
    _busy = true;
    notifyListeners();
    try {
      if (value) {
        final allowed = await _service.requestPermission();
        if (!allowed) {
          return 'Izin notifikasi ditolak. Aktifkan lewat Pengaturan sistem.';
        }
        await _service.subscribeReminder();
      } else {
        await _service.unsubscribeReminder();
      }
      _enabled = value;
      await _storage.setReminderEnabled(value);
      return null;
    } on Object catch (_) {
      return 'Gagal mengubah pengingat. Periksa koneksi internet.';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}