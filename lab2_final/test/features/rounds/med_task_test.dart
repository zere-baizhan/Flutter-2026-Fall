import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_final/features/rounds/med_task.dart';
import 'package:lab2_final/features/rounds/task_validators.dart';

void main() {
  final task = MedTask(
    id: '7',
    patientName: 'Aigerim S.',
    room: '101',
    drugId: 'd1',
    drugName: 'Tylenol',
    dose: '500 mg',
    dueAt: DateTime(2026, 12, 11, 9),
  );

  test('toJson → fromJson keeps the dose, nulls included', () {
    final copy = MedTask.fromJson({...task.toJson(), 'id': '7'});

    expect(copy.patientName, 'Aigerim S.');
    expect(copy.dueAt, task.dueAt);
    expect(copy.status, TaskStatus.planned);
    expect(copy.note, isNull);
    expect(copy.givenAt, isNull);
  });

  test('a bad field is named in the error', () {
    Matcher names(String field) => throwsA(
      isA<FormatException>().having((e) => e.message, 'text', contains(field)),
    );
    final json = {...task.toJson(), 'id': '7'};

    expect(() => MedTask.fromJson({...json, 'room': 101}), names('room'));
    expect(() => MedTask.fromJson({...json, 'status': 'x'}), names('status'));
    expect(() => MedTask.fromJson({...json, 'dueAt': '?'}), names('dueAt'));
  });

  test('the given time exists only while the dose is given', () {
    final now = DateTime(2026, 12, 11, 9, 5);
    final given = task.withStatus(TaskStatus.given, now);

    expect(given.givenAt, now);
    expect(given.withStatus(TaskStatus.planned, now).givenAt, isNull);
  });

  test('only a planned dose can be overdue', () {
    final later = DateTime(2026, 12, 11, 10);

    expect(task.isOverdue(later), isTrue);
    expect(task.isOverdue(DateTime(2026, 12, 11, 8)), isFalse);
    expect(task.withStatus(TaskStatus.given, later).isOverdue(later), isFalse);
  });

  test('a dose is an amount above zero and a unit', () {
    for (final ok in ['500 mg', '5 000 IU', '0.5 ml', '2,5 мг', '1 tablet']) {
      expect(validateDose(ok), isNull, reason: ok);
    }
    for (final bad in ['', '500', 'mg', '0 mg', '-5 mg']) {
      expect(validateDose(bad), isNotNull, reason: bad);
    }
  });
}
