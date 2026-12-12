import '../../core/api/api_exception.dart';
import 'med_task.dart';
import 'task_repository.dart';

/// Five doses for [today], kept in memory. Same tasks every run.
class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository({
    DateTime? today,
    this.fail,
    this.delay = Duration.zero,
    bool empty = false,
  }) {
    if (!empty) _tasks.addAll(_seed(today ?? DateTime.now()));
  }

  /// When set, every call throws it. Not final: tests turn it on and off.
  ApiException? fail;
  final Duration delay;

  final List<MedTask> _tasks = [];
  int _nextId = 100;

  static List<MedTask> _seed(DateTime today) {
    MedTask task(
      String id,
      int hour,
      String patient,
      String room,
      (String, String) drug,
      String dose, {
      TaskStatus status = TaskStatus.planned,
      String? note,
    }) {
      final due = DateTime(today.year, today.month, today.day, hour);
      return MedTask(
        id: id,
        patientName: patient,
        room: room,
        drugId: drug.$1,
        drugName: drug.$2,
        dose: dose,
        dueAt: due,
        status: status,
        givenAt: status == TaskStatus.given
            ? due.add(const Duration(minutes: 5))
            : null,
        note: note,
      );
    }

    const tylenol = ('fake-tylenol', 'Tylenol');
    const heparin = ('fake-heparin', 'Heparin');
    return [
      task(
        '1',
        8,
        'Aigerim S.',
        '101',
        tylenol,
        '500 mg',
        status: TaskStatus.given,
      ),
      task(
        '2',
        9,
        'Daniyar K.',
        '102',
        heparin,
        '5 000 IU',
        status: TaskStatus.skipped,
        note: 'Low platelets, doctor informed',
      ),
      task('3', 12, 'Aigerim S.', '101', tylenol, '500 mg'),
      task('4', 14, 'Marat T.', '104', ('fake-zyrtec', 'Zyrtec'), '10 mg'),
      task(
        '5',
        20,
        'Saule B.',
        '105',
        heparin,
        '5 000 IU',
        note: 'Check platelets first',
      ),
    ];
  }

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail case final e?) throw e;
  }

  int _indexOf(String id) {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i < 0) throw const NotFoundException();
    return i;
  }

  @override
  Future<List<MedTask>> getAll() async {
    await _wait();
    return List.of(_tasks);
  }

  @override
  Future<MedTask> getById(String id) async {
    await _wait();
    return _tasks[_indexOf(id)];
  }

  @override
  Future<MedTask> create(MedTask draft) async {
    await _wait();
    final created = draft.withId('${_nextId++}');
    _tasks.add(created);
    return created;
  }

  @override
  Future<MedTask> update(MedTask task) async {
    await _wait();
    return _tasks[_indexOf(task.id)] = task;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    _tasks.removeAt(_indexOf(id));
  }
}
