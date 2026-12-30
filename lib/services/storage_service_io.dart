import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// Локальное хранилище IO-платформ (Android, Windows, Linux, macOS).
///
/// * Android — каталог `filesDir` приложения (через MethodChannel);
/// * Windows — `%APPDATA%\kvanteval`;
/// * Linux/macOS — стандартные пользовательские каталоги.
///
/// Запись атомарная: сначала `.tmp`, затем переименование.
class StorageService {
  static const _channel = MethodChannel('kvantorium_eval/storage');
  File? _cachedFile;

  Future<File> _dataFile() async {
    if (_cachedFile != null) return _cachedFile!;
    Directory dir;
    if (Platform.isAndroid) {
      String? path;
      try {
        path = await _channel.invokeMethod<String>('filesDir');
      } catch (_) {
        path = null;
      }
      dir = (path != null && path.isNotEmpty)
          ? Directory(path)
          : Directory.systemTemp;
    } else if (Platform.isWindows) {
      final base = Platform.environment['APPDATA'] ?? Directory.current.path;
      dir = Directory('$base${Platform.pathSeparator}kvanteval');
    } else if (Platform.isMacOS) {
      final home = Platform.environment['HOME'] ?? Directory.current.path;
      dir = Directory('$home/Library/Application Support/kvanteval');
    } else {
      final home = Platform.environment['HOME'] ?? Directory.current.path;
      dir = Directory('$home/.local/share/kvanteval');
    }
    try {
      if (!dir.existsSync()) dir.createSync(recursive: true);
    } catch (_) {
      // Если каталог недоступен — работаем в памяти.
    }
    _cachedFile = File(
      '${dir.path}${Platform.pathSeparator}kvanteval_data.json',
    );
    return _cachedFile!;
  }

  Future<Map<String, dynamic>?> load() async {
    try {
      final file = await _dataFile();
      if (!file.existsSync()) return null;
      final decoded = jsonDecode(await file.readAsString());
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> save(Map<String, dynamic> data) async {
    try {
      final file = await _dataFile();
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(jsonEncode(data), flush: true);
      if (file.existsSync()) {
        try {
          await file.delete();
        } catch (_) {}
      }
      await tmp.rename(file.path);
    } catch (_) {
      // Хранилище best-effort: приложение продолжает работать в памяти.
    }
  }
}
