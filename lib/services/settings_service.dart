import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SettingsService {
  static Future<bool> loadDarkTheme() async {
    final result = await const FlutterSecureStorage().read(key: "dark_theme");
    return result == "true";
  }

  static Future<bool> loadScreenshotProtection() async {
    final result = await const FlutterSecureStorage().read(key: "screen_protection");
    return result == "true";
  }
}
