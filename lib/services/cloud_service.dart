/// Заготовка облачного контура (этап 2: сервер, авторизация, файлы).
///
/// Приложение остаётся local-first: все данные хранятся на устройстве,
/// облако — необязательная альтернатива. Контракт ниже фиксирует границу
/// между UI и будущим API, чтобы подключение сервера не потребовало
/// переписывать экраны.
class CloudConfig {
  const CloudConfig({
    this.baseUrl = const String.fromEnvironment(
      'KVANTEVAL_API_URL',
      defaultValue: '',
    ),
  });

  /// Базовый URL API, например `https://api.example.ru`.
  /// Задаётся при сборке: `--dart-define=KVANTEVAL_API_URL=...`.
  final String baseUrl;

  bool get isConfigured => baseUrl.isNotEmpty;
}

enum CloudAvailability { notConfigured, configured }

class CloudStatus {
  const CloudStatus(this.availability, this.title, this.message);

  final CloudAvailability availability;
  final String title;
  final String message;
}

/// Контракт будущего облачного бэкенда (реализация — после появления API).
abstract interface class CloudBackend {
  Future<CloudStatus> status();

  Future<void> signIn({required String email, required String password});

  Future<void> signOut();

  /// Загрузить JSON-бэкап на сервер, вернуть идентификатор/ссылку.
  Future<String> uploadBackup(String jsonPayload);

  /// Скачать последний бэкап с сервера (null — если его нет).
  Future<String?> downloadBackup();
}

/// Реализация по умолчанию: облако выключено, приложение работает локально.
class DisabledCloudBackend implements CloudBackend {
  const DisabledCloudBackend([this.config = const CloudConfig()]);

  final CloudConfig config;

  @override
  Future<CloudStatus> status() async {
    if (config.isConfigured) {
      return const CloudStatus(
        CloudAvailability.configured,
        'Облачный профиль',
        'Адрес сервера указан, но подключение и вход появятся в следующем этапе.',
      );
    }
    return const CloudStatus(
      CloudAvailability.notConfigured,
      'Облачный профиль',
      'Локальный режим: данные хранятся только на устройстве. '
          'Синхронизация, вход и файлы на сервере — в следующих версиях.',
    );
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    throw UnsupportedError('Сервер ещё не подключён');
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<String> uploadBackup(String jsonPayload) async {
    throw UnsupportedError('Сервер ещё не подключён');
  }

  @override
  Future<String?> downloadBackup() async => null;
}
