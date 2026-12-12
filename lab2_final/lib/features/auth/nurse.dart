import '../../core/api/json.dart';

class Nurse {
  const Nurse({required this.username, required this.firstName, this.lastName});

  final String username;
  final String firstName;
  final String? lastName;

  String get fullName => [firstName, ?lastName].join(' ');

  factory Nurse.fromJson(Map<String, dynamic> json) => Nurse(
    username: json.str('username'),
    firstName: json.str('firstName'),
    lastName: json.strOrNull('lastName'),
  );
}
