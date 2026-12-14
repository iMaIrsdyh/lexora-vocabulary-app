import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/word_entry.dart';

class DictionaryService {
  static const String _baseUrl =
      'https://api.dictionaryapi.dev/api/v2/entries/en/';

  final http.Client _client;

  DictionaryService({http.Client? client}) : _client = client ?? http.Client();

  Future<WordEntry> searchWord(String word) async {
    final trimmedWord = word.trim().toLowerCase();

    if (trimmedWord.isEmpty) {
      throw const DictionaryException('Masukkan kata yang ingin dicari.');
    }

    final uri = Uri.parse('$_baseUrl${Uri.encodeComponent(trimmedWord)}');

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        // Decode response menggunakan UTF-8
        final dynamic data = jsonDecode(utf8.decode(response.bodyBytes));

        if (data is List && data.isNotEmpty && data.first is Map) {
          return WordEntry.fromJson(Map<String, dynamic>.from(data.first));
        }

        throw const DictionaryException(
          'Format data dari server tidak sesuai.',
        );
      }

      if (response.statusCode == 404) {
        throw DictionaryException('Kata "$trimmedWord" tidak ditemukan.');
      }

      throw DictionaryException(
        'Server mengalami masalah. Kode: ${response.statusCode}',
      );
    } on TimeoutException {
      throw const DictionaryException(
        'Permintaan terlalu lama. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const DictionaryException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    } on FormatException {
      throw const DictionaryException('Data dari server tidak dapat dibaca.');
    } on DictionaryException {
      rethrow;
    } catch (_) {
      throw const DictionaryException('Terjadi kesalahan saat mencari kata.');
    }
  }

  void dispose() {
    _client.close();
  }
}

class DictionaryException implements Exception {
  final String message;

  const DictionaryException(this.message);

  @override
  String toString() => message;
}
