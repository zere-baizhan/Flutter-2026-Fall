import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_final/core/api/api_exception.dart';
import 'package:lab2_final/features/drugs/drug_repository.dart';
import 'package:lab2_final/features/drugs/drugs_model.dart';
import 'package:lab2_final/features/drugs/fake_drug_repository.dart';

/// The fake, plus a counter of how many times search was called.
class _CountingRepo extends FakeDrugRepository {
  _CountingRepo() : super(pageSize: 2);

  int calls = 0;

  @override
  Future<DrugPage> search(String query, {int skip = 0}) {
    calls++;
    return super.search(query, skip: skip);
  }
}

/// Answers "slow" later than anything else.
class _SlowRepo extends FakeDrugRepository {
  @override
  Future<DrugPage> search(String query, {int skip = 0}) async {
    if (query == 'tyl') {
      await Future<void>.delayed(const Duration(milliseconds: 30));
    }
    return super.search(query, skip: skip);
  }
}

void main() {
  // every fake drug has an "n" in its brand or generic name → 6 matches
  const allSix = 'n';

  test('search loads the first page and knows there is more', () async {
    final model = DrugsModel(FakeDrugRepository(pageSize: 2));

    await model.search(allSix);

    expect(model.items, hasLength(2));
    expect(model.total, 6);
    expect(model.hasMore, isTrue);
    expect(model.loading, isFalse);
    expect(model.error, isNull);
  });

  test('loadMore appends pages and stops at the total', () async {
    final repo = _CountingRepo();
    final model = DrugsModel(repo);

    await model.search(allSix);
    await model.loadMore();
    await model.loadMore();
    await model.loadMore(); // nothing left: must not call the repository

    expect(model.items, hasLength(6));
    expect(model.hasMore, isFalse);
    expect(repo.calls, 3);
  });

  test('a server error is kept as ServerException with its status', () async {
    final model = DrugsModel(
      FakeDrugRepository(fail: const ServerException(503)),
    );

    await model.search('ty');

    expect(
      model.error,
      isA<ServerException>().having((e) => e.status, 'status', 503),
    );
    expect(model.items, isEmpty);
    expect(model.loading, isFalse);
  });

  test('typing fast sends one request for the last text', () async {
    final repo = _CountingRepo();
    final model = DrugsModel(repo, debounce: const Duration(milliseconds: 20));

    model.onQueryChanged('t');
    model.onQueryChanged('ty');
    model.onQueryChanged('tyl');
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(repo.calls, 1);
    expect(model.query, 'tyl');
    expect(model.items.single.brandName, 'Tylenol');
  });

  test('a late answer does not replace a newer one', () async {
    final model = DrugsModel(_SlowRepo());

    final first = model.search('tyl');
    await model.search('zyr');
    await first;

    expect(model.items.single.brandName, 'Zyrtec');
    expect(model.loading, isFalse);
  });

  test('a 401 reports that the session is over', () async {
    var expired = false;
    final model = DrugsModel(
      FakeDrugRepository(fail: const UnauthorizedException()),
      onUnauthorized: () => expired = true,
    );

    await model.search('ty');

    expect(expired, isTrue);
  });
}
