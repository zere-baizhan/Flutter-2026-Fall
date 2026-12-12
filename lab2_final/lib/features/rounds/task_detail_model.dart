import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../drugs/drug_repository.dart';
import 'med_task.dart';
import 'round_entry.dart';
import 'task_repository.dart';

/// Joins one task with its drug. Asks the server for the task instead of
/// taking it from the list: another nurse may have given the dose meanwhile.
class TaskDetailModel extends ChangeNotifier {
  TaskDetailModel(this._tasks, this._drugs, this.id, {this.onUnauthorized});

  final TaskRepository _tasks;
  final DrugRepository _drugs;
  final String id;
  final VoidCallback? onUnauthorized;

  RoundEntry? _entry;
  ApiException? _error;
  bool _disposed = false;

  /// Neither entry nor error → still loading.
  RoundEntry? get entry => _entry;
  ApiException? get error => _error;

  Future<void> load() async {
    _error = null;
    _notify();
    final MedTask task;
    try {
      task = await _tasks.getById(id);
    } on ApiException catch (e) {
      _error = e;
      _checkSession(e);
      _notify();
      return;
    }
    // The dose comes first; a slow openFDA must not hide it.
    final known = _entry?.drug;
    if (known != null && known.id == task.drugId) {
      _show(RoundEntry(task: task, drug: known));
      return;
    }
    _show(RoundEntry(task: task));
    await _loadDrug(task);
  }

  Future<void> retryDrug() async {
    final task = _entry?.task;
    if (task == null) return;
    _show(RoundEntry(task: task));
    await _loadDrug(task);
  }

  Future<void> _loadDrug(MedTask task) async {
    try {
      final drug = await _drugs.getById(task.drugId);
      _show(RoundEntry(task: task, drug: drug));
    } on ApiException catch (e) {
      _show(RoundEntry(task: task, drugError: e));
      _checkSession(e);
    }
  }

  void _show(RoundEntry entry) {
    _entry = entry;
    _notify();
  }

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
