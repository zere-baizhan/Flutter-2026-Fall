import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'med_task.dart';
import 'task_repository.dart';

class RoundsModel extends ChangeNotifier {
  RoundsModel(
    this._repo, {
    this.onUnauthorized,
    this._filter,
    this.now = DateTime.now,
  });

  final TaskRepository _repo;
  final VoidCallback? onUnauthorized;
  final DateTime Function() now;

  List<MedTask> _items = const [];
  TaskStatus? _filter;
  bool _loading = false;
  ApiException? _error;
  final Set<String> _busy = {};
  bool _disposed = false;

  bool get loading => _loading;
  ApiException? get error => _error;

  /// null → all.
  TaskStatus? get filter => _filter;

  /// No task at all, whatever the filter.
  bool get isEmpty => _items.isEmpty;

  int get plannedCount =>
      _items.where((t) => t.status == TaskStatus.planned).length;

  /// What the list shows: filtered, earliest first. A new list every time.
  List<MedTask> get visible =>
      _items.where((t) => _filter == null || t.status == _filter).toList()
        ..sort((a, b) => a.dueAt.compareTo(b.dueAt));

  /// A request about this task is on its way: its buttons are off.
  bool isBusy(String id) => _busy.contains(id);

  void setFilter(TaskStatus? filter) {
    _filter = filter;
    _notify();
  }

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    _notify();
    try {
      _items = await _repo.getAll();
    } on ApiException catch (e) {
      // An old list could get a dose given twice, so nothing is shown.
      _items = const [];
      _error = e;
      _checkSession(e);
    }
    _loading = false;
    _notify();
  }

  /// The actions return the error, or null when all went well.
  Future<ApiException?> create(MedTask draft) => _act('', () async {
    final created = await _repo.create(draft);
    _items = [..._items, created];
  });

  Future<ApiException?> save(MedTask task) => _act(task.id, () async {
    final saved = await _repo.update(task);
    _items = [for (final t in _items) t.id == saved.id ? saved : t];
  });

  Future<ApiException?> setStatus(MedTask task, TaskStatus status) =>
      save(task.withStatus(status, now()));

  Future<ApiException?> delete(String id) => _act(id, () async {
    await _repo.delete(id);
    _remove(id);
  });

  Future<ApiException?> _act(String id, Future<void> Function() request) async {
    _busy.add(id);
    _notify();
    ApiException? failure;
    try {
      await request();
    } on ApiException catch (e) {
      failure = e;
      if (e is NotFoundException) _remove(id); // somebody deleted it already
      _checkSession(e);
    }
    _busy.remove(id);
    _notify();
    return failure;
  }

  void _remove(String id) => _items = _items.where((t) => t.id != id).toList();

  void _checkSession(ApiException e) {
    if (e is UnauthorizedException && !_disposed) onUnauthorized?.call();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
