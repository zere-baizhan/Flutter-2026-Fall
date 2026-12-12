import '../../core/api/api_client.dart';
import '../../core/api/json.dart';
import 'med_task.dart';

abstract interface class TaskRepository {
  Future<List<MedTask>> getAll();
  Future<MedTask> getById(String id);
  Future<MedTask> create(MedTask draft);
  Future<MedTask> update(MedTask task);
  Future<void> delete(String id);
}

class HttpTaskRepository implements TaskRepository {
  HttpTaskRepository(this._api, {required this.host, this.scheme = 'https'});

  final ApiClient _api;
  final String host;
  final String scheme;

  Uri _uri([String? id]) {
    final path = ['', 'api', 'v1', 'tasks', ?id].join('/');
    return scheme == 'http' ? Uri.http(host, path) : Uri.https(host, path);
  }

  @override
  Future<List<MedTask>> getAll() async {
    final body = _api.decode(await _api.get(_uri()));
    return parseJson(
      'tasks',
      () => (body as List<dynamic>)
          .map((e) => MedTask.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Future<MedTask> getById(String id) async =>
      _one('tasks/$id', _api.decode(await _api.get(_uri(id))));

  @override
  Future<MedTask> create(MedTask draft) async =>
      _one('POST tasks', _api.decode(await _api.post(_uri(), draft.toJson())));

  @override
  Future<MedTask> update(MedTask task) async => _one(
    'PUT tasks/${task.id}',
    _api.decode(await _api.put(_uri(task.id), task.toJson())),
  );

  @override
  Future<void> delete(String id) => _api.delete(_uri(id));

  MedTask _one(String where, dynamic body) =>
      parseJson(where, () => MedTask.fromJson(body as Map<String, dynamic>));
}
