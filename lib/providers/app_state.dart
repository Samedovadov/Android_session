import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/job.dart';
import '../models/job_application.dart';

class AppState extends ChangeNotifier {
  AppState(this._preferences) {
    _isDark = _preferences.getBool('dark') ?? false;
    _name = _preferences.getString('name') ?? 'Фрилансер';
    _restoreFavorites();
    _restoreApplications();
  }

  final SharedPreferences _preferences;
  final Map<String, Job> _favorites = {};
  final Map<String, JobApplication> _applications = {};
  late bool _isDark;
  late String _name;
  bool _disposed = false;
  Future<void> _lastSave = Future<void>.value();

  bool get dark => _isDark;
  String get name => _name;
  List<Job> get favorites => List.unmodifiable(_favorites.values);
  List<JobApplication> get applications =>
      List.unmodifiable(_applications.values);
  bool isFavorite(String id) => _favorites.containsKey(id);
  JobApplication? applicationFor(String id) => _applications[id];

  void _restoreFavorites() {
    try {
      final data =
          jsonDecode(_preferences.getString('favorites') ?? '[]') as List;
      for (final item in data) {
        final job = Job.fromJson(item as Map<String, dynamic>);
        _favorites[job.id] = job;
      }
    } catch (_) {
      _favorites.clear();
    }
  }

  void _restoreApplications() {
    try {
      final data =
          jsonDecode(_preferences.getString('applications') ?? '[]') as List;
      for (final item in data) {
        final application = JobApplication.fromJson(
          item as Map<String, dynamic>,
        );
        _applications[application.job.id] = application;
      }
    } catch (_) {
      _applications.clear();
    }
  }

  Future<void> _saveInOrder(Future<void> Function() action) {
    final currentSave = _lastSave.then((_) => action());
    _lastSave = currentSave.catchError((Object _) {});
    return currentSave;
  }

  Future<void> toggleFavorite(Job job) => _saveInOrder(() async {
    final next = Map<String, Job>.of(_favorites);
    if (next.containsKey(job.id)) {
      next.remove(job.id);
    } else {
      next[job.id] = job;
    }
    final saved = await _preferences.setString(
      'favorites',
      jsonEncode(next.values.map((job) => job.toJson()).toList()),
    );
    if (!saved) throw StateError('Не удалось сохранить избранное');
    _favorites
      ..clear()
      ..addAll(next);
    if (!_disposed) notifyListeners();
  });

  Future<void> clearFavorites() => _saveInOrder(() async {
    if (!await _preferences.setString('favorites', '[]')) {
      throw StateError('Не удалось очистить избранное');
    }
    _favorites.clear();
    if (!_disposed) notifyListeners();
  });

  Future<void> setDark(bool value) => _saveInOrder(() async {
    if (!await _preferences.setBool('dark', value)) {
      throw StateError('Не удалось сохранить тему');
    }
    _isDark = value;
    if (!_disposed) notifyListeners();
  });

  Future<void> setName(String value) => _saveInOrder(() async {
    final name = value.trim();
    if (name.isEmpty || name.length > 40) {
      throw ArgumentError('Имя должно содержать от 1 до 40 символов');
    }
    if (!await _preferences.setString('name', name)) {
      throw StateError('Не удалось сохранить имя');
    }
    _name = name;
    if (!_disposed) notifyListeners();
  });

  Future<void> _saveApplications(Map<String, JobApplication> next) async {
    final saved = await _preferences.setString(
      'applications',
      jsonEncode(
        next.values.map((application) => application.toJson()).toList(),
      ),
    );
    if (!saved) throw StateError('Не удалось сохранить отклики');
    _applications
      ..clear()
      ..addAll(next);
    if (!_disposed) notifyListeners();
  }

  Future<void> prepareApplication(
    Job job,
    String message, {
    double? price,
    int days = 7,
  }) => _saveInOrder(() async {
    final text = message.trim();
    if (text.length < 10 || text.length > 1000) {
      throw ArgumentError('Сообщение должно содержать от 10 до 1000 символов');
    }
    final offerPrice = price ?? job.budget;
    if (!offerPrice.isFinite || offerPrice <= 0 || days < 1 || days > 365) {
      throw ArgumentError('Проверьте цену и срок');
    }
    final next = Map<String, JobApplication>.of(_applications);
    next[job.id] = JobApplication(
      job: job,
      message: text,
      price: offerPrice,
      days: days,
    );
    await _saveApplications(next);
  });

  Future<void> withdrawApplication(String id) => _saveInOrder(() async {
    final application = _applications[id];
    if (application == null) return;
    final next = Map<String, JobApplication>.of(_applications);
    next[id] = JobApplication(
      job: application.job,
      message: application.message,
      price: application.price,
      days: application.days,
      withdrawn: true,
    );
    await _saveApplications(next);
  });

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
