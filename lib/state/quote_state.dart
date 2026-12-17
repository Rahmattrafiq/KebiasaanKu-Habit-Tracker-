import 'package:flutter/foundation.dart';
import '../models/quote.dart';

/// KERANGKA: kutipan masih placeholder lokal.
/// TODO(API): ganti dengan QuoteService (GET dummyjson.com/quotes/random),
/// lengkap dengan timeout, error, dan cache kutipan terakhir.
class QuoteState extends ChangeNotifier {
  static const List<Quote> _placeholders = [
    Quote(
      text: 'Kemajuan kecil setiap hari lebih baik daripada lompatan besar sesekali.',
      author: 'Placeholder KebiasaanKu',
    ),
    Quote(
      text: 'Mulai dari yang kecil, lakukan terus, dan biarkan waktu bekerja.',
      author: 'Placeholder KebiasaanKu',
    ),
    Quote(
      text: 'Satu centang hari ini adalah investasi untuk dirimu esok hari.',
      author: 'Placeholder KebiasaanKu',
    ),
  ];

  Quote? _quote;
  bool _isLoading = false;
  String? _error;
  int _index = 0;

  Quote? get quote => _quote;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 400));
    _quote = _placeholders[_index % _placeholders.length];
    _index++;

    _isLoading = false;
    notifyListeners();
  }
}