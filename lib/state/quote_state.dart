import 'package:flutter/foundation.dart';
import '../models/quote.dart';
import '../services/quote_service.dart';
import '../storage/settings_storage.dart';

/// Hasil pemuatan kutipan. [fromCache] true bila server tidak terjangkau
/// dan yang ditampilkan adalah kutipan terakhir yang tersimpan.
class QuoteResult {
  const QuoteResult(this.quote, {this.fromCache = false});

  final Quote quote;
  final bool fromCache;
}

class QuoteState extends ChangeNotifier {
  QuoteState({required QuoteService service, required SettingsStorage storage})
      : _service = service,
        _storage = storage;

  final QuoteService _service;
  final SettingsStorage _storage;

  Future<QuoteResult>? _future;
  Quote? _current;
  bool _isSending = false;

  /// Future yang dipakai FutureBuilder. Dibuat sekali, lalu diganti oleh [reload].
  Future<QuoteResult> get future => _future ??= _fetch();
  bool get isSending => _isSending;

  void reload() {
    _future = _fetch();
    notifyListeners();
  }

  Future<QuoteResult> _fetch() async {
    try {
      final quote = await _service.fetchRandomQuote();
      _current = quote;
      await _storage.setLastQuote(quote);
      return QuoteResult(quote);
    } on ApiException {
      final cached = await _storage.getLastQuote();
      if (cached != null) {
        _current = cached;
        return QuoteResult(cached, fromCache: true);
      }
      rethrow; // tidak ada cache: biarkan FutureBuilder menampilkan error
    }
  }

  /// Operasi tulis (POST). Mengembalikan pesan untuk ditampilkan di SnackBar.
  Future<String> sendFavorite() async {
    final quote = _current;
    if (quote == null || _isSending) {
      return 'Belum ada kutipan untuk dikirim.';
    }
    _isSending = true;
    notifyListeners();
    try {
      final id = await _service.sendFavorite(quote);
      return 'Kutipan favorit terkirim (id server: $id).';
    } on ApiException catch (e) {
      return 'Gagal mengirim: ${e.message}';
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }
}