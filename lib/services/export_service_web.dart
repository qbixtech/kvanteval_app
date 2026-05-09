// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;

class ExportResult {
  const ExportResult(this.message);

  final String message;
}

class ExportService {
  Future<ExportResult> saveText({
    required String filename,
    required String mimeType,
    required String content,
  }) async {
    final bytes = utf8.encode(content);
    final blob = html.Blob([bytes], mimeType);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..download = filename
      ..style.display = 'none';

    html.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
    html.Url.revokeObjectUrl(url);

    return ExportResult('Файл загружен: $filename');
  }

  Future<ExportResult> savePdfReport({
    required String filename,
    required Map<String, Object?> report,
  }) async {
    return ExportResult(
      'PDF-экспорт поддерживается только на Android в этой сборке: $filename',
    );
  }

  Future<String?> pickJsonText() async {
    final input = html.FileUploadInputElement()
      ..accept = '.json,application/json'
      ..multiple = false;
    final completer = Completer<String?>();

    input.onChange.first.then((_) {
      final file = input.files?.isNotEmpty == true ? input.files!.first : null;
      if (file == null) {
        completer.complete(null);
        return;
      }

      final reader = html.FileReader();
      reader.onLoad.first.then((_) {
        final result = reader.result;
        completer.complete(result is String ? result : null);
      });
      reader.onError.first.then((_) => completer.complete(null));
      reader.readAsText(file);
    });

    input.click();
    return completer.future;
  }
}
