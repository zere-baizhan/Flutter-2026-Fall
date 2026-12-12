import '../../core/api/json.dart';

enum TaskStatus { planned, given, skipped }

/// One dose for one patient.
class MedTask {
  const MedTask({
    required this.id,
    required this.patientName,
    required this.room,
    required this.drugId,
    required this.drugName,
    required this.dose,
    required this.dueAt,
    this.status = TaskStatus.planned,
    this.givenAt,
    this.note,
    this.photoPath,
  });

  /// Empty until the server has given one.
  final String id;
  final String patientName;
  final String room;

  /// [drugName] is a copy, so the list reads without asking openFDA.
  final String drugId;
  final String drugName;
  final String dose;
  final DateTime dueAt;
  final TaskStatus status;
  final DateTime? givenAt;
  final String? note;

  /// A file name: the photo itself stays on this phone.
  final String? photoPath;

  bool isOverdue(DateTime now) =>
      status == TaskStatus.planned && dueAt.isBefore(now);

  factory MedTask.fromJson(Map<String, dynamic> json) => MedTask(
    id: json.str('id'),
    patientName: json.str('patientName'),
    room: json.str('room'),
    drugId: json.str('drugId'),
    drugName: json.str('drugName'),
    dose: json.str('dose'),
    dueAt: json.date('dueAt'),
    status:
        TaskStatus.values.asNameMap()[json.str('status')] ??
        (throw FormatException('status: unknown "${json['status']}"')),
    givenAt: json.dateOrNull('givenAt'),
    note: json.strOrNull('note'),
    photoPath: json.strOrNull('photoPath'),
  );

  /// No id: it is in the URL. Nulls are sent, otherwise the server would
  /// keep the old value.
  Map<String, dynamic> toJson() => {
    'patientName': patientName,
    'room': room,
    'drugId': drugId,
    'drugName': drugName,
    'dose': dose,
    'dueAt': dueAt.toUtc().toIso8601String(),
    'status': status.name,
    'givenAt': givenAt?.toUtc().toIso8601String(),
    'note': note,
    'photoPath': photoPath,
  };

  /// [givenAt] always follows the status: a skipped dose has no given time.
  MedTask withStatus(TaskStatus status, DateTime now) => _copy(
    status: status,
    givenAt: status == TaskStatus.given ? now : null,
    photoPath: photoPath,
  );

  MedTask withPhoto(String name) =>
      _copy(status: status, givenAt: givenAt, photoPath: name);

  MedTask withId(String id) =>
      _copy(id: id, status: status, givenAt: givenAt, photoPath: photoPath);

  MedTask _copy({
    String? id,
    required TaskStatus status,
    required DateTime? givenAt,
    required String? photoPath,
  }) => MedTask(
    id: id ?? this.id,
    patientName: patientName,
    room: room,
    drugId: drugId,
    drugName: drugName,
    dose: dose,
    dueAt: dueAt,
    status: status,
    givenAt: givenAt,
    note: note,
    photoPath: photoPath,
  );
}
