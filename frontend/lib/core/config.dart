import 'package:flutter/foundation.dart';

/// Pengaturan sambungan ke backend.
///
/// Ubah saat menjalankan, tanpa mengedit kode:
///   flutter run --dart-define=API_URL=http://192.168.1.10:3000/api
///   flutter run --dart-define=USE_MOCK=true        (demo offline, tanpa server)
class AppConfig {
  /// Dikirim ke server tile OpenStreetMap sebagai identitas aplikasi (kebijakan OSM).
  /// Samakan dengan applicationId Android Anda (android/app/build.gradle*), bila berbeda.
  static const packageId = 'com.example.aksesku';

  static const _url = String.fromEnvironment('API_URL');
  static const useMock = bool.fromEnvironment('USE_MOCK');

  /// Web/desktop/iOS simulator: localhost. Emulator Android: 10.0.2.2 (alias ke komputer Anda).
  static String get apiUrl {
    if (_url.isNotEmpty) return _url.endsWith('/') ? _url.substring(0, _url.length - 1) : _url;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }
}
