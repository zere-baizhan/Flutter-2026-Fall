import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json.dart';
import 'drug.dart';
import 'drug_cache.dart';

const drugPageSize = 20;

/// One page of search results.
/// [total] is how many the server has for this query.
/// [fromCache] is true when the page came from the file (offline).
typedef DrugPage = ({List<Drug> items, int total, bool fromCache});

abstract interface class DrugRepository {
  /// Nothing matches → an empty page, not an error.
  Future<DrugPage> search(String query, {int skip = 0});

  Future<Drug> getById(String id);
}

class HttpDrugRepository implements DrugRepository {
  HttpDrugRepository(this._api, this._cache, {required this.host});

  final ApiClient _api;
  final DrugCache _cache;
  final String host;

  static const DrugPage _nothing = (items: [], total: 0, fromCache: false);

  @override
  Future<DrugPage> search(String query, {int skip = 0}) async {
    final expression = _searchExpression(query);
    if (expression == null) return _nothing;
    try {
      final page = await _fetch(expression, skip);
      await _cache.add(page.items);
      return page;
    } on NotFoundException {
      return _nothing; // openFDA says 404 when a search matches nothing
    } on NoConnectionException {
      if (skip > 0) rethrow; // page two belongs to the live list
      final saved = _matching(await _cache.load(), query);
      if (saved.isEmpty) rethrow;
      return (items: saved, total: saved.length, fromCache: true);
    }
  }

  @override
  Future<Drug> getById(String id) async {
    try {
      final page = await _fetch('set_id:"$id"', 0);
      if (page.items.isEmpty) throw const NotFoundException();
      await _cache.add(page.items);
      return page.items.first;
    } on NoConnectionException {
      for (final d in await _cache.load()) {
        if (d.id == id) return d;
      }
      rethrow;
    }
  }

  Future<DrugPage> _fetch(String expression, int skip) async {
    final r = await _api.get(
      Uri.https(host, '/drug/label.json', {
        'search': expression,
        'limit': '$drugPageSize',
        'skip': '$skip',
      }),
    );
    final body = _api.decode(r);
    return parseJson('drug/label', () {
      final map = body as Map<String, dynamic>;
      final meta = map['meta'] as Map<String, dynamic>;
      final counts = meta['results'] as Map<String, dynamic>;
      return (
        items: (map['results'] as List<dynamic>)
            .map((e) => Drug.fromJson(e as Map<String, dynamic>))
            .toList(),
        total: counts['total'] as int,
        fromCache: false,
      );
    });
  }

  static List<String> _words(String query) => query
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
      .split(' ')
      .where((w) => w.isNotEmpty)
      .toList();

  /// Every word must start a word of the brand or the generic name. Labels
  /// without both names are left out: one of them would break the whole page.
  static String? _searchExpression(String query) {
    final words = _words(query);
    if (words.isEmpty) return null;
    return [
      for (final w in words)
        '(openfda.brand_name:$w* OR openfda.generic_name:$w*)',
      '_exists_:openfda.brand_name',
      '_exists_:openfda.generic_name',
    ].join(' AND ');
  }

  static List<Drug> _matching(List<Drug> drugs, String query) {
    final words = _words(query);
    return drugs.where((d) {
      final name = '${d.brandName} ${d.genericName}'.toLowerCase();
      return words.every(name.contains);
    }).toList();
  }
}
