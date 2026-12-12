import '../../core/api/api_exception.dart';
import 'drug.dart';
import 'drug_repository.dart';

class FakeDrugRepository implements DrugRepository {
  FakeDrugRepository({
    this.fail,
    this.delay = Duration.zero,
    this.pageSize = drugPageSize,
  });

  final ApiException? fail;
  final Duration delay;
  final int pageSize;

  static final drugs = [
    Drug.fromJson({
      'id': 'fake-tylenol',
      'openfda': {
        'brand_name': ['Tylenol'],
        'generic_name': ['ACETAMINOPHEN'],
        'manufacturer_name': ['Kenvue'],
      },
      'purpose': ['Pain reliever, fever reducer'],
      'warnings': ['Liver warning: do not exceed 4 000 mg in 24 hours.'],
      'dosage_and_administration': ['Adults: 2 tablets every 6 hours.'],
    }),
    Drug.fromJson({
      'id': 'fake-advil',
      'openfda': {
        'brand_name': ['Advil'],
        'generic_name': ['IBUPROFEN'],
        'manufacturer_name': ['Haleon'],
      },
      'purpose': ['Pain reliever, fever reducer'],
      'warnings': ['Stomach bleeding warning. Not with other NSAIDs.'],
      'dosage_and_administration': ['Adults: 1 tablet every 4–6 hours.'],
    }),
    Drug.fromJson({
      'id': 'fake-aspirin',
      'openfda': {
        'brand_name': ['Bayer Aspirin'],
        'generic_name': ['ASPIRIN'],
        'manufacturer_name': ['Bayer'],
      },
      'purpose': ['Pain reliever'],
      'warnings': ['Reye\'s syndrome: not for children with flu symptoms.'],
      'dosage_and_administration': ['Adults: 1–2 tablets every 4 hours.'],
    }),
    Drug.fromJson({
      'id': 'fake-benadryl',
      'openfda': {
        'brand_name': ['Benadryl'],
        'generic_name': ['DIPHENHYDRAMINE'],
        'manufacturer_name': ['Kenvue'],
      },
      'purpose': ['Antihistamine'],
      'warnings': ['May cause marked drowsiness.'],
      'dosage_and_administration': ['Adults: 1–2 tablets every 4–6 hours.'],
    }),
    Drug.fromJson({
      'id': 'fake-zyrtec',
      'openfda': {
        'brand_name': ['Zyrtec'],
        'generic_name': ['CETIRIZINE'],
        'manufacturer_name': ['Kenvue'],
      },
      'purpose': ['Antihistamine'],
      'warnings': ['Ask a doctor if you have liver or kidney disease.'],
      'dosage_and_administration': ['Adults: 1 tablet once a day.'],
    }),
    Drug.fromJson({
      'id': 'fake-heparin',
      'openfda': {
        'brand_name': ['Heparin'],
        'generic_name': ['HEPARIN SODIUM'],
      },
      'warnings': ['Bleeding risk. Monitor platelet count.'],
    }),
  ];

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail case final e?) throw e;
  }

  @override
  Future<DrugPage> search(String query, {int skip = 0}) async {
    await _wait();
    final q = query.trim().toLowerCase();
    final matches = drugs
        .where(
          (d) =>
              d.brandName.toLowerCase().contains(q) ||
              d.genericName.toLowerCase().contains(q),
        )
        .toList();
    return (
      items: matches.skip(skip).take(pageSize).toList(),
      total: matches.length,
      fromCache: false,
    );
  }

  @override
  Future<Drug> getById(String id) async {
    await _wait();
    return drugs.firstWhere(
      (d) => d.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }
}
