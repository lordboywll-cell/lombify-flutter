import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'auth_http.dart';

/// Error dari API yang pesannya aman ditampilkan ke pengguna.
class ApiException implements Exception {
  const ApiException(this.message, [this.statusCode]);

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Server membalas 401: token tidak ada, salah, atau sudah dihapus.
class UnauthorizedException extends ApiException {
  const UnauthorizedException()
    : super('Unauthorized: sesi login habis, silakan login lagi.', 401);
}

/// Client HTTP bersama. Di test diganti dengan MockClient.
class ApiClient {
  static http.Client client = http.Client();

  static const Duration timeout = Duration(seconds: 15);

  static Uri uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  /// Menjalankan request dan mengubah error jaringan jadi ApiException.
  static Future<http.Response> kirim(Future<http.Response> request) async {
    try {
      return await request.timeout(timeout);
    } on TimeoutException {
      throw const ApiException('Server terlalu lama membalas. Coba lagi.');
    } on http.ClientException {
      throw const ApiException(
        'Tidak bisa terhubung ke server. Pastikan server Laravel menyala.',
      );
    }
  }
}

/// Header untuk endpoint yang butuh login: `Authorization: Bearer <token>`.
Future<Map<String, String>> authHeaders() async {
  final token = await AuthService.instance.readToken();
  return {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };
}

/// Membaca balasan Laravel `{ success, message, data }` dan mengembalikan
/// isi `data`. Kode selain 200/201 dilempar sebagai exception.
dynamic bacaData(http.Response response) {
  Object? body;
  try {
    body = response.body.isEmpty ? null : jsonDecode(response.body);
  } on FormatException {
    body = null;
  }
  final code = response.statusCode;
  if (code == 200 || code == 201) {
    if (body is Map<String, dynamic>) return body['data'];
    throw const ApiException('Format data dari server tidak sesuai.');
  }
  if (code == 401) throw const UnauthorizedException();

  String? pesan;
  if (body is Map<String, dynamic>) {
    // 422: ambil pesan validasi pertama, misalnya "The email has already been taken."
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final pertama = errors.values.first;
      if (pertama is List && pertama.isNotEmpty) pesan = '${pertama.first}';
    }
    final message = body['message'];
    if (pesan == null && message is String) pesan = message;
  }
  throw ApiException(pesan ?? 'Server membalas kode $code.', code);
}

/// Mengubah `data` berupa List JSON jadi List objek model.
List<T> bacaList<T>(
  http.Response response,
  T Function(Map<String, dynamic> json) fromJson,
) {
  final data = bacaData(response);
  if (data is! List) {
    throw const ApiException('Format data dari server tidak sesuai.');
  }
  return data.map((item) => fromJson(item as Map<String, dynamic>)).toList();
}
