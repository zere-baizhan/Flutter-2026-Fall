import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'drug.dart';
import 'drug_repository.dart';

class DrugsModel extends ChangeNotifier {
  DrugsModel(
    this._repo, {
    this.debounce = const Duration(milliseconds: 400),
    this.onUnauthorized,
  });

  final DrugRepository _repo;
  final Duration debounce;

  /// Called on a 401, so the app can go back to login.
  final VoidCallback? onUnauthorized;

  String _query = '';
  List<Drug> _items = const [];
  int _total = 0;
  bool _loading = false;
  bool _loadingMore = false;
  bool _fromCache = false;
  ApiException? _error;
  ApiException? _moreError;

  Timer? _timer;
  int _generation = 0;
  bool _disposed = false;

  String get query => _query;
  List<Drug> get items => _items;
  int get total => _total;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  bool get fromCache => _fromCache;
  ApiException? get error => _error;

  /// The next page failed; the pages already loaded stay on the screen.
  ApiException? get moreError => _moreError;
  //nothing typed
  bool get isIdle => _query.isEmpty;
  bool get hasMore => _items.length < _total;
  //called on every key
  void onQueryChanged(String text) {
    _timer?.cancel();
    _timer = Timer(debounce, () => search(text));
  }

  //start a new search from the 1st page rn
  Future<void> search(String text) async {
    _timer?.cancel();
    final query = text.trim();
    final gen = ++_generation;
    _query = query;
    _error = null;
    _moreError = null;
    _loadingMore = false;

    if (query.isEmpty) {
      _items = const [];
      _total = 0;
      _loading = false;
      _notify();
      return;
    }
    _loading = true;
    _notify();
    try {
      final page = await _repo.search(query);
      if (gen != _generation) return; //new search started
      _items = page.items;
      _total = page.total;
      _fromCache = page.fromCache;
    } on ApiException catch (e) {
      if (gen != _generation) return;
      _items = const [];
      _total = 0;
      _error = e;
      _checkSession(e);
    }
    _loading = false;
    _notify();
  }

  //next page
  Future<void> loadMore() async {
    if (_loading || _loadingMore || !hasMore) return;
    final gen = _generation;
    _loadingMore = true;
    _moreError = null;
    _notify();
    try {
      final page = await _repo.search(_query, skip: _items.length);
      if (gen != _generation) return;
      _items = [..._items, ...page.items];
      _total = page.total;
    } on ApiException catch (e) {
      if (gen != _generation) return;
      _moreError = e;
      _checkSession(e);
    }
    _loadingMore = false;
    _notify();
  }

  Future<void> retry() => search(_query);

  void _checkSession(ApiException e) {
    if (e is UnauthorizedException && !_disposed) onUnauthorized?.call();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
