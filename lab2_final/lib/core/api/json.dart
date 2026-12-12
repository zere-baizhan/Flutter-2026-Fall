import 'dart:developer';

import 'api_exception.dart';

/// Runs [build]; anything wrong with the JSON becomes a [BadResponseException]
/// and a log line that names the place and the field.
T parseJson<T>(String where, T Function() build) {
  try {
    return build();
  } on TypeError catch (e) {
    log('$where: $e', name: 'json');
    throw BadResponseException('$where: $e');
  } on FormatException catch (e) {
    log('$where: ${e.message}', name: 'json');
    throw BadResponseException('$where: ${e.message}');
  }
}

/// Field readers whose error says which field was wrong.
extension JsonFields on Map<String, dynamic> {
  String str(String key) => switch (this[key]) {
    final String s => s,
    final other => throw FormatException('$key: expected text, got $other'),
  };

  String? strOrNull(String key) => switch (this[key]) {
    final String s when s.isNotEmpty => s,
    _ => null,
  };

  DateTime date(String key) =>
      DateTime.tryParse(str(key))?.toLocal() ??
      (throw FormatException('$key: not a date'));

  DateTime? dateOrNull(String key) => strOrNull(key) == null ? null : date(key);
}
