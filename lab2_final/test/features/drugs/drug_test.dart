import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_final/features/drugs/drug.dart';
import 'package:lab2_final/features/drugs/fake_drug_repository.dart';

void main() {
  group('Drug.fromJson', () {
    test('reads names from the nested openfda lists', () {
      final d = Drug.fromJson({
        'id': 'x1',
        'openfda': {
          'brand_name': ['Advil'],
          'generic_name': ['IBUPROFEN'],
        },
        'warnings': ['Stomach bleeding warning'],
      });

      expect(d.brandName, 'Advil');
      expect(d.genericName, 'IBUPROFEN');
      expect(d.warnings, 'Stomach bleeding warning');
      expect(d.purpose, isNull);
      expect(d.manufacturer, isNull);
    });

    test('toJson → fromJson gives the same drug (the cache relies on it)', () {
      final original = FakeDrugRepository.drugs.first;
      final copy = Drug.fromJson(original.toJson());

      expect(copy.id, original.id);
      expect(copy.brandName, original.brandName);
      expect(copy.genericName, original.genericName);
      expect(copy.warnings, original.warnings);
      expect(copy.dosage, original.dosage);
    });

    test('missing brand_name is a FormatException', () {
      expect(
        () => Drug.fromJson({'id': 'x', 'openfda': <String, dynamic>{}}),
        throwsFormatException,
      );
    });
  });

  group('FakeDrugRepository', () {
    test('pages through matches with skip', () async {
      final repo = FakeDrugRepository(pageSize: 2);

      final first = await repo.search('');
      final second = await repo.search('', skip: 2);

      expect(first.items, hasLength(2));
      expect(first.total, FakeDrugRepository.drugs.length);
      expect(second.items.first.id, isNot(first.items.first.id));
    });

    test('no match is an empty page, not an error', () async {
      final page = await FakeDrugRepository().search('zzzqqq');

      expect(page.items, isEmpty);
      expect(page.total, 0);
    });
  });
}
