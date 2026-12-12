import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_final/core/api/api_exception.dart';
import 'package:lab2_final/features/drugs/fake_drug_repository.dart';
import 'package:lab2_final/features/rounds/fake_task_repository.dart';
import 'package:lab2_final/features/rounds/med_task.dart';
import 'package:lab2_final/features/rounds/rounds_model.dart';
import 'package:lab2_final/features/rounds/task_detail_model.dart';

void main() {
  final today = DateTime(2026, 12, 11);
  late FakeTaskRepository repo;
  late RoundsModel model;

  setUp(() async {
    repo = FakeTaskRepository(today: today);
    model = RoundsModel(repo, now: () => DateTime(2026, 12, 11, 13));
    await model.load();
  });

  test('the list is sorted by time and filtered by status', () async {
    await model.create(
      MedTask(
        id: '',
        patientName: 'Early Bird',
        room: '1',
        drugId: 'fake-advil',
        drugName: 'Advil',
        dose: '200 mg',
        dueAt: DateTime(2026, 12, 11, 6),
      ),
    );
    expect(model.visible.first.patientName, 'Early Bird');

    model.setFilter(TaskStatus.skipped);
    expect(model.visible.single.patientName, 'Daniyar K.');
    expect(model.plannedCount, 4); // counts all, not the filtered ones
  });

  test('giving a dose records the time, here and on the server', () async {
    final task = model.visible.firstWhere((t) => t.id == '3');

    expect(await model.setStatus(task, TaskStatus.given), isNull);

    expect(model.plannedCount, 2);
    expect((await repo.getById('3')).givenAt, DateTime(2026, 12, 11, 13));
    expect(model.isBusy('3'), isFalse);
  });

  test('a failed action leaves the dose as it was', () async {
    final task = model.visible.firstWhere((t) => t.id == '3');
    repo.fail = const ServerException(500);

    final error = await model.setStatus(task, TaskStatus.given);

    expect(error, isA<ServerException>());
    expect(model.plannedCount, 3);
    expect(model.isBusy('3'), isFalse);
  });

  test('a dose deleted by somebody else leaves the list', () async {
    await repo.delete('3');

    expect(await model.delete('3'), isA<NotFoundException>());
    expect(model.visible.any((t) => t.id == '3'), isFalse);
  });

  test('offline shows no old doses; a retry brings them back', () async {
    repo.fail = const NoConnectionException();
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    expect(model.isEmpty, isTrue);

    repo.fail = null;
    await model.load();
    expect(model.error, isNull);
    expect(model.visible, hasLength(5));
  });

  group('join', () {
    test('a dose is shown with the warnings of its drug', () async {
      final detail = TaskDetailModel(repo, FakeDrugRepository(), '3');

      await detail.load();

      expect(detail.entry?.task.drugName, 'Tylenol');
      expect(detail.entry?.drug?.warnings, contains('Liver'));
    });

    test('without openFDA the dose is still there', () async {
      final detail = TaskDetailModel(
        repo,
        FakeDrugRepository(fail: const ServerException(503)),
        '3',
      );

      await detail.load();

      expect(detail.error, isNull);
      expect(detail.entry?.task.id, '3');
      expect(detail.entry?.drugError, isA<ServerException>());
    });
  });
}
