import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/product.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

/// Mengambil katalog produk dari REST API (JSON).
class ApiService {
  final http.Client _client;
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Product>> fetchProducts() async {
    try {
      final res = await _client.get(Uri.parse(kApiUrl)).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) {
        throw ApiException('Server membalas dengan kode ${res.statusCode}.');
      }
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final list = data['products'] as List<dynamic>;
      return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
    } on TimeoutException {
      throw ApiException('Koneksi terlalu lama. Periksa internetmu.');
    } on http.ClientException {
      throw ApiException('Tidak ada koneksi internet.');
    } on FormatException {
      throw ApiException('Format data dari server tidak sesuai.');
    } on TypeError {
      throw ApiException('Struktur data dari server tidak sesuai.');
    }
  }
}
