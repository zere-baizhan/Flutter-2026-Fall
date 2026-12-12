import '../../core/api/api_exception.dart';
import '../drugs/drug.dart';
import 'med_task.dart';

/// The join: a task from our backend with its drug from openFDA.
class RoundEntry {
  const RoundEntry({required this.task, this.drug, this.drugError});

  final MedTask task;

  /// null while loading, or when [drugError] says why it is missing.
  final Drug? drug;
  final ApiException? drugError;
}
