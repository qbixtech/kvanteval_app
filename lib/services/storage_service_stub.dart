class StorageService {
  static Map<String, dynamic>? _memory;

  Future<Map<String, dynamic>?> load() async => _memory;

  Future<void> save(Map<String, dynamic> data) async {
    _memory = data;
  }
}
