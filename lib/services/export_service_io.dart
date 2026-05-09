import 'dart:io';

import 'package:flutter/services.dart';

class ExportResult {
  const ExportResult(this.message);

  final String message;
}

class ExportService {
  static const _channel = MethodChannel('kvantorium_eval/export');

  Future<ExportResult> saveText({
    required String filename,
    required String mimeType,
    required String content,
  }) async {
    if (Platform.isAndroid) {
      return _saveTextToAndroidDownloads(
        filename: filename,
        mimeType: mimeType,
        content: content,
      );
    }

    return _saveTextToDesktopDownloads(filename: filename, content: content);
  }

  Future<ExportResult> savePdfReport({
    required String filename,
    required Map<String, Object?> report,
  }) async {
    if (Platform.isAndroid) {
      try {
        await _channel.invokeMethod<String>('savePdfReport', {
          'filename': filename,
          'report': report,
        });
        return ExportResult('PDF сохранён в Загрузки: $filename');
      } on PlatformException catch (error) {
        return ExportResult(
          'Не удалось сохранить PDF $filename: ${error.message}',
        );
      }
    }

    return ExportResult(
      'PDF-экспорт поддерживается только на Android в этой сборке: $filename',
    );
  }

  Future<String?> pickJsonText() async {
    if (!Platform.isAndroid) return null;

    try {
      return _channel.invokeMethod<String>('pickJsonText');
    } on PlatformException {
      return null;
    }
  }

  Future<ExportResult> _saveTextToAndroidDownloads({
    required String filename,
    required String mimeType,
    required String content,
  }) async {
    try {
      await _channel.invokeMethod<String>('saveText', {
        'filename': filename,
        'mimeType': mimeType,
        'content': content,
      });
      return ExportResult('Файл сохранён в Загрузки: $filename');
    } on PlatformException catch (error) {
      return ExportResult('Не удалось сохранить $filename: ${error.message}');
    }
  }

  Future<ExportResult> _saveTextToDesktopDownloads({
    required String filename,
    required String content,
  }) async {
    final downloads = _downloadsDirectory();
    final candidates = [?downloads, Directory.current, Directory.systemTemp];

    Object? lastError;
    for (final directory in candidates) {
      try {
        if (!directory.existsSync()) {
          directory.createSync(recursive: true);
        }
        final file = _uniqueFile(directory, filename);
        await file.writeAsString(content, flush: true);
        return ExportResult('Файл сохранён: ${file.path}');
      } catch (error) {
        lastError = error;
      }
    }

    return ExportResult('Не удалось сохранить $filename: $lastError');
  }

  Directory? _downloadsDirectory() {
    final home =
        Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'];
    if (home == null || home.isEmpty) return null;
    return Directory('$home${Platform.pathSeparator}Downloads');
  }

  File _uniqueFile(Directory directory, String filename) {
    final dotIndex = filename.lastIndexOf('.');
    final base = dotIndex == -1 ? filename : filename.substring(0, dotIndex);
    final extension = dotIndex == -1 ? '' : filename.substring(dotIndex);
    var file = File('${directory.path}${Platform.pathSeparator}$filename');
    var counter = 1;

    while (file.existsSync()) {
      file = File(
        '${directory.path}${Platform.pathSeparator}$base ($counter)$extension',
      );
      counter++;
    }

    return file;
  }
}
