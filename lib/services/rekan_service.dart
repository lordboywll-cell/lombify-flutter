import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/rekan.dart';

/// Mengambil daftar calon rekan tim dari REST API pakai package http (GET).
class RekanService {
  RekanService({http.Client? client, this.baseUrl = defaultBaseUrl})
      : _client = client ?? http.Client();

  /// Bisa diganti waktu run: --dart-define=API_BASE_URL=http://...
  static const String defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://dummyjson.com',
  );

  /// Dipakai layar Cari Rekan. Di test diganti dengan MockClient.
  static RekanService instance = RekanService();

  final http.Client _client;
  final String baseUrl;

  Future<List<Rekan>> fetchRekan({int limit = 30}) async {
    final url = Uri.parse(
      '$baseUrl/users?limit=$limit'
      '&select=firstName,lastName,email,image,university,company,address',
    );
    final response =
        await _client.get(url).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Server membalas kode ${response.statusCode}.');
    }
    final body = jsonDecode(response.body);
    if (body is! Map<String, dynamic> || body['users'] is! List<dynamic>) {
      throw const FormatException('Format data dari API tidak sesuai.');
    }
    return (body['users'] as List<dynamic>)
        .map((item) => Rekan.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
