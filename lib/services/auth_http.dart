import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import 'api_helper.dart';
import 'token_storage.dart';

/// Login ke API Laravel dan menyimpan token (pola auth_http.dart dosen).
/// Token disimpan dengan key 'access_token' di flutter_secure_storage.
class AuthService with ChangeNotifier {
  AuthService._();

  static final AuthService instance = AuthService._();

  static const String tokenKey = 'access_token';

  /// Di test diganti MemoryTokenStorage.
  TokenStorage storage = SecureTokenStorage();

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  Future<String?> readToken() => storage.read(tokenKey);

  /// Dipanggil splash: kalau token masih ada dan masih berlaku (GET /me),
  /// pengguna langsung masuk tanpa login ulang.
  Future<bool> isUserLoggedIn() async {
    final token = await readToken();
    if (token == null) return false;
    try {
      final response = await ApiClient.kirim(
        ApiClient.client.get(
          ApiClient.uri('/me'),
          headers: await authHeaders(),
        ),
      );
      final data = bacaData(response) as Map<String, dynamic>;
      _currentUser = await _lengkapiMentor(AppUser.fromJson(data));
      _isLoggedIn = true;
      notifyListeners();
      return true;
    } on UnauthorizedException {
      await hapusSesi();
      return false;
    } on ApiException {
      // Server mati: token tetap disimpan, pengguna diarahkan ke login.
      return false;
    }
  }

  /// POST /api/login. Mengembalikan null kalau email/password salah.
  Future<AppUser?> login(String email, String password) async {
    final response = await ApiClient.kirim(
      ApiClient.client.post(
        ApiClient.uri('/login'),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email.trim().toLowerCase(),
          'password': password,
        }),
      ),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final data = body['data'] as Map<String, dynamic>;
      // Laravel mengirim token di data.token, disimpan sebagai access_token.
      await storage.write(tokenKey, data['token'] as String);
      _currentUser = await _lengkapiMentor(
        AppUser.fromJson(data['user'] as Map<String, dynamic>),
      );
      _isLoggedIn = true;
      notifyListeners();
      return _currentUser;
    }
    if (response.statusCode == 401 || response.statusCode == 422) {
      return null;
    }
    bacaData(response); // melempar ApiException sesuai kode server
    return null;
  }

  /// POST /api/logout lalu token dihapus dari penyimpanan.
  Future<void> logout() async {
    try {
      await ApiClient.kirim(
        ApiClient.client.post(
          ApiClient.uri('/logout'),
          headers: await authHeaders(),
        ),
      );
    } on ApiException {
      // Server mati tetap boleh keluar; token lokal tetap dihapus.
    } finally {
      await hapusSesi();
    }
  }

  Future<void> hapusSesi() async {
    await storage.delete(tokenKey);
    _currentUser = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  /// Akun mentor nyambung ke data mentor lewat kolom mentor.user_id.
  Future<AppUser> _lengkapiMentor(AppUser user) async {
    if (!user.isMentor) return user;
    final response = await ApiClient.kirim(
      ApiClient.client.get(
        ApiClient.uri('/mentor'),
        headers: await authHeaders(),
      ),
    );
    final data = bacaData(response);
    if (data is List) {
      for (final item in data) {
        if (item is Map<String, dynamic> && item['user_id'] == user.id) {
          return user.copyWith(mentorId: item['id'] as int);
        }
      }
    }
    return user;
  }
}
