import 'drug.dart';

const drugPageSize=20;

typedef DrugPage=({List<Drug> items, int total, bool fromCache});

abstract interface class DrugRepository {
  Future<DrugPage> search(String query,{int skip=0});
  Future<Drug> getById(String id);
}