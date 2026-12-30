import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';
import '../models/evaluation.dart';
import '../models/kvantum.dart';
import '../services/report_builder.dart';
import '../services/storage_service_stub.dart'
    if (dart.library.html) '../services/storage_service_web.dart'
    if (dart.library.io) '../services/storage_service_io.dart';

/// Состояние приложения: проекты, эксперт, квантум, настройки.
///
/// Особенности:
/// * сохранение с дебаунсом 350 мс (не пишем на каждое нажатие клавиши);
/// * агрегаты (средний балл, рейтинг) кэшируются по ревизии списка;
/// * настройки вынесены в отдельный [ValueNotifier], чтобы смена темы
///   не перестраивала всё дерево проектов.
class AppState extends ChangeNotifier {
  AppState({StorageService? storage}) : _storage = storage ?? StorageService();

  final StorageService _storage;

  List<ProjectEvaluation> _projects = const [];
  String _expertName = '';
  Kvantum _kvantum = Kvantum.universal;
  final ValueNotifier<AppSettings> settingsNotifier = ValueNotifier(
    const AppSettings(),
  );
  bool _loading = true;

  Timer? _saveTimer;
  bool _dirty = false;

  int _projectsRevision = 0;
  int _cacheRevision = -1;
  double _averageScore = 0;
  int _evaluatedCount = 0;
  List<ProjectEvaluation> _ranked = const [];

  bool get loading => _loading;
  List<ProjectEvaluation> get projects => _projects;
  String get expertName => _expertName;
  Kvantum get kvantum => _kvantum;
  AppSettings get settings => settingsNotifier.value;

  int get evaluatedCount {
    _ensureCache();
    return _evaluatedCount;
  }

  double get averageScore {
    _ensureCache();
    return _averageScore;
  }

  List<ProjectEvaluation> get rankedProjects {
    _ensureCache();
    return _ranked;
  }

  Future<void> load() async {
    try {
      final data = await _storage.load();
      if (data != null) {
        _expertName = (data['expertName'] as String?)?.trim() ?? '';
        _kvantum = Kvantum.fromId(
          (data['expertKvantum'] ?? data['kvantum']) as String?,
        );
        final rawProjects = data['projects'];
        if (rawProjects is List) {
          _projects = rawProjects
              .whereType<Map>()
              .map(
                (item) =>
                    ProjectEvaluation.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList(growable: false);
        }
        final rawSettings = data['settings'];
        settingsNotifier.value = AppSettings.fromJson(
          rawSettings is Map ? Map<String, dynamic>.from(rawSettings) : null,
        );
      }
    } catch (_) {
      // Повреждённый файл — стартуем с пустого состояния.
    }
    _loading = false;
    _projectsRevision++;
    notifyListeners();
  }

  void setExpertName(String value) {
    final trimmed = value.trim();
    if (trimmed == _expertName) return;
    _expertName = trimmed;
    _scheduleSave();
    notifyListeners();
  }

  void setKvantum(Kvantum value) {
    if (_kvantum == value) return;
    _kvantum = value;
    _scheduleSave();
    notifyListeners();
  }

  void updateSettings(AppSettings next) {
    settingsNotifier.value = next;
    _scheduleSave();
    notifyListeners();
  }

  void upsertProject(ProjectEvaluation project) {
    final next = [..._projects];
    final index = next.indexWhere((item) => item.id == project.id);
    if (index >= 0) {
      next[index] = project;
    } else {
      next.insert(0, project);
    }
    _projects = next;
    _projectsRevision++;
    _scheduleSave();
    notifyListeners();
  }

  void deleteProject(String id) {
    final next = _projects.where((item) => item.id != id).toList();
    if (next.length == _projects.length) return;
    _projects = next;
    _projectsRevision++;
    _scheduleSave();
    notifyListeners();
  }

  /// Замена всех проектов (импорт JSON). Возвращает число загруженных проектов.
  Future<int> replaceProjects(
    List<ProjectEvaluation> imported, {
    String? expertName,
  }) async {
    _projects = imported;
    if (expertName != null && expertName.trim().isNotEmpty) {
      _expertName = expertName.trim();
    }
    _projectsRevision++;
    notifyListeners();
    await flush();
    return imported.length;
  }

  Future<void> clearAll() async {
    _projects = const [];
    _expertName = '';
    _kvantum = Kvantum.universal;
    _projectsRevision++;
    notifyListeners();
    await flush();
  }

  void _scheduleSave() {
    _dirty = true;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 350), _persistNow);
  }

  Future<void> flush() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    await _persistNow();
  }

  Future<void> _persistNow() async {
    if (!_dirty) return;
    _dirty = false;
    try {
      await _storage.save(toJson());
    } catch (_) {
      // Хранилище недоступно — продолжаем работать в памяти.
    }
  }

  Map<String, dynamic> toJson() => {
    'version': '4.0-flutter',
    'expertName': _expertName,
    'expertKvantum': _kvantum.id,
    'settings': settingsNotifier.value.toJson(),
    'lastUpdated': DateTime.now().toIso8601String(),
    'projects': _projects.map((project) => project.toJson()).toList(),
  };

  String exportCsv() => buildCsv(rankedProjects, expertName: _expertName);

  String exportBackupJson() => buildBackupJson(
    _projects,
    expertName: _expertName,
    expertKvantum: _kvantum,
  );

  Map<String, Object?> exportReportPayload() => buildReportPayload(
    _projects,
    expertName: _expertName,
    evaluatedCount: evaluatedCount,
    averageScore: averageScore,
    expertKvantum: _kvantum,
  );

  void _ensureCache() {
    if (_cacheRevision == _projectsRevision) return;
    _cacheRevision = _projectsRevision;
    var evaluated = 0;
    var sum = 0.0;
    for (final project in _projects) {
      if (project.isEvaluated) {
        evaluated++;
        sum += project.totalScore;
      }
    }
    _evaluatedCount = evaluated;
    _averageScore = evaluated == 0 ? 0 : sum / evaluated;
    _ranked = [..._projects]
      ..sort((a, b) => b.totalScore.compareTo(a.totalScore));
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    if (_dirty) {
      _persistNow();
    }
    settingsNotifier.dispose();
    super.dispose();
  }
}
