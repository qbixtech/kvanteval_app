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
    return ExportResult('Экспорт недоступен на этой платформе: $filename');
  }

  Future<ExportResult> savePdfReport({
    required String filename,
    required Map<String, Object?> report,
  }) async {
    return ExportResult('PDF-экспорт недоступен на этой платформе: $filename');
  }

  Future<String?> pickJsonText() async {
    return null;
  }
}
