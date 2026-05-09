import 'dart:convert';
import 'dart:io';

class StorageService {
  File get _file => File('.kvantorium_eval_data.json');

  Future<Map<String, dynamic>?> load() async {
    try {
      if (!await _file.exists()) return null;
      final content = await _file.readAsString();
      final decoded = jsonDecode(content);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> save(Map<String, dynamic> data) async {
    try {
      await _file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(data),
        flush: true,
      );
    } catch (_) {
      // Storage is best-effort on mobile sandboxes without path_provider.
    }
  }
}
