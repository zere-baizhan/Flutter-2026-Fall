import 'dart:convert';
import 'dart:io';

import 'drug.dart';

/// Drugs seen while online, newest first, in one JSON file.
class DrugCache {
  DrugCache(this._directory, {this.now = DateTime.now});

  /// A function, because path_provider answers asynchronously.
  final Future<Directory> Function() _directory;
  final DateTime Function() now;

  static const _limit = 100;

  Future<File> _file() async => File('${(await _directory()).path}/drugs.json');

  Future<List<Drug>> load() async {
    try {
      final file = await _file();
      if (!await file.exists()) return const [];
      final body = jsonDecode(await file.readAsString());
      final map = body as Map<String, dynamic>;
      return (map['items'] as List<dynamic>)
          .map((e) => Drug.fromJson(e as Map<String, dynamic>))
          .toList();
    } on FormatException {
      return const []; // a damaged cache is the same as no cache
    } on TypeError {
      return const [];
    } on FileSystemException {
      return const [];
    }
  }

  /// A cache that cannot be written must not break a search that worked.
  Future<void> add(List<Drug> fresh) async {
    final ids = {for (final d in fresh) d.id};
    final old = (await load()).where((d) => !ids.contains(d.id));
    try {
      final file = await _file();
      await file.writeAsString(
        jsonEncode({
          'savedAt': now().toUtc().toIso8601String(),
          'items': [...fresh, ...old].take(_limit).toList(),
        }),
      );
    } on FileSystemException {
      return;
    }
  }
}
