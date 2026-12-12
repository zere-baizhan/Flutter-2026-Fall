// A local stand-in for the MockAPI "tasks" resource. Run from lab2_final:
//   dart run tool/mock_server.dart
//   flutter run --dart-define=TASKS_SCHEME=http --dart-define=TASKS_HOST=10.0.2.2:8080
// (10.0.2.2 is this computer as the Android emulator sees it.)
import 'dart:convert';
import 'dart:io';

final tasks = <String, Map<String, dynamic>>{};
int nextId = 1;

Future<void> main() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8080);
  stdout.writeln('tasks on http://localhost:8080/api/v1/tasks');
  await for (final request in server) {
    try {
      await handle(request);
    } on FormatException {
      await reply(request, 400, {'message': 'bad JSON'});
    }
  }
}

Future<void> handle(HttpRequest request) async {
  final path = request.uri.pathSegments;
  if (path.length < 3 || path.take(3).join('/') != 'api/v1/tasks') {
    return reply(request, 404, {'message': 'Not found'});
  }
  final id = path.length > 3 ? path[3] : null;
  if (id != null && !tasks.containsKey(id)) {
    return reply(request, 404, {'message': 'Not found'});
  }
  switch ((request.method, id)) {
    case ('GET', null):
      return reply(request, 200, tasks.values.toList());
    case ('GET', final id?):
      return reply(request, 200, tasks[id]);
    case ('POST', null):
      final created = {...await body(request), 'id': '${nextId++}'};
      tasks[created['id'] as String] = created;
      return reply(request, 201, created);
    case ('PUT', final id?):
      tasks[id] = {...?tasks[id], ...await body(request), 'id': id};
      return reply(request, 200, tasks[id]);
    case ('DELETE', final id?):
      return reply(request, 200, tasks.remove(id));
    default:
      return reply(request, 405, {'message': 'Method not allowed'});
  }
}

Future<Map<String, dynamic>> body(HttpRequest request) async =>
    jsonDecode(await utf8.decodeStream(request)) as Map<String, dynamic>;

Future<void> reply(HttpRequest request, int status, Object? json) {
  request.response
    ..statusCode = status
    ..headers.contentType = ContentType.json
    ..write(jsonEncode(json));
  return request.response.close();
}
