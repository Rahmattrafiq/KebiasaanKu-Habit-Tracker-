import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/quote.dart';

/// Error dari lapisan API dengan pesan yang siap ditampilkan ke pengguna.
class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class QuoteService {
  QuoteService({
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  static const String _randomQuoteUrl = 'https://dummyjson.com/quotes/random';
  static const String _postUrl = 'https://jsonplaceholder.typicode.com/posts';

  /// GET kutipan acak.
  Future<Quote> fetchRandomQuote() async {
    final response = await _send(
      () => _client.get(Uri.parse(_randomQuoteUrl)),
    );
    if (response.statusCode != 200) {
      throw ApiException('Server membalas kode ${response.statusCode}.');
    }
    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return Quote.fromJson(json);
    } on Object catch (_) {
      throw ApiException('Format data dari server tidak dikenali.');
    }
  }

  /// POST kutipan favorit. Mengembalikan id yang dibuat server.
  Future<int> sendFavorite(Quote quote) async {
    final response = await _send(
      () => _client.post(
        Uri.parse(_postUrl),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({...quote.toJson(), 'userId': 1}),
      ),
    );
    if (response.statusCode != 201) {
      throw ApiException('Server membalas kode ${response.statusCode}.');
    }
    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return (json['id'] as num).toInt();
    } on Object catch (_) {
      throw ApiException('Format data dari server tidak dikenali.');
    }
  }

  /// Menjalankan request dengan timeout dan menerjemahkan error jaringan.
  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(timeout);
    } on TimeoutException {
      throw ApiException('Koneksi terlalu lama (timeout). Coba lagi.');
    } on SocketException {
      throw ApiException('Tidak ada koneksi internet.');
    } on http.ClientException {
      throw ApiException('Gagal terhubung ke server.');
    }
  }
}