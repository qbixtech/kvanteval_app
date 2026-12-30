// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:convert';
import 'dart:html' as html;

class StorageService {
  static const _key = 'kvantorium_eval_data_flutter';

  Future<Map<String, dynamic>?> load() async {
    try {
      final raw = html.window.localStorage[_key];
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> save(Map<String, dynamic> data) async {
    try {
      html.window.localStorage[_key] = jsonEncode(data);
    } catch (_) {
      // Переполнение квоты или приватный режим — не роняем приложение.
    }
  }
}
