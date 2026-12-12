import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'drug.dart';
import 'drug_repository.dart';

class DrugDetailModel extends ChangeNotifier {
  DrugDetailModel(this._repo, this.id, {this.onUnauthorized});

  final DrugRepository _repo;
  final String id;
  final VoidCallback? onUnauthorized;

  Drug? _drug;
  ApiException? _error;
  bool _disposed = false;

  /// Neither drug nor error → still loading.
  Drug? get drug => _drug;
  ApiException? get error => _error;

  Future<void> load() async {
    _error = null;
    _notify();
    try {
      _drug = await _repo.getById(id);
    } on ApiException catch (e) {
      _error = e;
      if (e is UnauthorizedException && !_disposed) onUnauthorized?.call();
    }
    _notify();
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
