import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab2_final/core/api/api_client.dart';
import 'package:lab2_final/core/api/api_exception.dart';
import 'package:lab2_final/features/drugs/drug_cache.dart';
import 'package:lab2_final/features/drugs/drug_repository.dart';
import 'package:lab2_final/features/drugs/fake_drug_repository.dart';

import '../../fakes/fake_secure_store.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('drugs'));
  tearDown(() => dir.deleteSync(recursive: true));

  HttpDrugRepository repo(
    Future<http.Response> Function(http.Request) answer,
  ) => HttpDrugRepository(
    ApiClient(MockClient(answer), FakeSecureStore('t'), tokenHost: 'auth.test'),
    DrugCache(() async => dir),
    host: 'drugs.test',
  );

  http.Response page() => http.Response.bytes(
    utf8.encode(
      jsonEncode({
        'meta': {
          'results': {'skip': 0, 'limit': 20, 'total': 112},
        },
        'results': [FakeDrugRepository.drugs.first.toJson()],
      }),
    ),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  test('search asks the server for the words and the page', () async {
    http.Request? sent;
    final result = await repo((r) async {
      sent = r;
      return page();
    }).search('Extra tyl"', skip: 20);

    final query = sent?.url.queryParameters ?? const {};
    expect(query['skip'], '20');
    expect(query['search'], contains('openfda.brand_name:extra*'));
    expect(query['search'], contains('openfda.brand_name:tyl*'));
    expect(query['search'], isNot(contains('"')));
    expect(result.total, 112);
  });

  test('the token is not sent to openFDA', () async {
    http.Request? sent;
    await repo((r) async {
      sent = r;
      return page();
    }).search('tyl');

    expect(sent?.headers.containsKey('Authorization'), isFalse);
  });

  test('404 on search is an empty page, 404 on one drug is "gone"', () async {
    final r = repo((_) async => http.Response('{}', 404));

    expect((await r.search('zzz')).items, isEmpty);
    expect(r.getById('x'), throwsA(isA<NotFoundException>()));
  });

  test('offline: saved drugs that match, marked as cached', () async {
    await repo((_) async => page()).search('tyl');
    final offline = repo((_) async => throw const SocketException('off'));

    final result = await offline.search('tylenol');

    expect(result.fromCache, isTrue);
    expect(result.items.single.brandName, 'Tylenol');
    expect((await offline.getById('fake-tylenol')).brandName, 'Tylenol');
    expect(offline.search('zyrtec'), throwsA(isA<NoConnectionException>()));
  });

  test('a page without "meta" is a bad response', () {
    final r = repo((_) async => http.Response('{"results": []}', 200));

    expect(r.search('tyl'), throwsA(isA<BadResponseException>()));
  });
}
