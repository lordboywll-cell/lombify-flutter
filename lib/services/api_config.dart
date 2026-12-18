import 'package:flutter/foundation.dart';

/// Alamat REST API Laravel (project tubes PABW, `php artisan serve`).
class ApiConfig {
  /// Bisa diganti waktu run, misalnya untuk HP asli:
  /// flutter run --dart-define=LARAVEL_API_URL=http://192.168.1.5:8000/api
  static const String _dariDefine = String.fromEnvironment('LARAVEL_API_URL');

  static String get baseUrl {
    if (_dariDefine.isNotEmpty) return _dariDefine;
    // Emulator Android melihat laptop lewat 10.0.2.2, bukan 127.0.0.1.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }
}
