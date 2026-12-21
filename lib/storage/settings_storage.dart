import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quote.dart';

class SettingsStorage {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  Future<void> setDarkMode(bool value) => _prefs.setBool('dark_mode', value);

  Future<bool> getDarkMode() async {
    return await _prefs.getBool('dark_mode') ?? false;
  }

  Future<void> setLastEmail(String email) =>
      _prefs.setString('last_email', email);

  Future<String?> getLastEmail() => _prefs.getString('last_email');

  Future<void> clearLastEmail() => _prefs.remove('last_email');

  /// Kutipan terakhir yang berhasil dimuat (dipakai saat offline).
  Future<void> setLastQuote(Quote quote) =>
      _prefs.setString('last_quote', jsonEncode(quote.toJson()));

  Future<Quote?> getLastQuote() async {
    final raw = await _prefs.getString('last_quote');
    if (raw == null) return null;
    try {
      return Quote.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object catch (_) {
      return null;
    }
  }

  /// Preferensi pengingat harian (notifikasi FCM).
  Future<void> setReminderEnabled(bool value) =>
      _prefs.setBool('reminder_enabled', value);

  Future<bool> getReminderEnabled() async {
    return await _prefs.getBool('reminder_enabled') ?? false;
  }
}