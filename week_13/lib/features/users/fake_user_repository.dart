import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

/// Two users built in Dart, no network, no disk.
class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;

  static final _users = [
    User.fromJson({
      'id': 1,
      'name': 'Leanne Graham',
      'username': 'Bret',
      'email': 'Sincere@april.biz',
      'phone': '1-770-736-8031',
      'website': 'hildegard.org',
      'address': {
        'street': 'Kulas Light',
        'suite': 'Apt. 556',
        'city': 'Gwenborough',
        'zipcode': '92998-3874',
        'geo': {'lat': '-37.3159', 'lng': '81.1496'},
      },
      'company': {'name': 'Romaguera-Crona', 'catchPhrase': 'Neural-net'},
    }),
    User.fromJson({
      'id': 2,
      'name': 'Ervin Howell',
      'username': 'Antonette',
      'email': 'Shanna@melissa.tv',
      'phone': '010-692-6593',
      'website': 'anastasia.net',
      'address': {
        'street': 'Victor Plains',
        'suite': 'Suite 879',
        'city': 'Wisokyburgh',
        'zipcode': '90566-7771',
        'geo': {'lat': '-43.9509', 'lng': '-34.4618'},
      },
      'company': {'name': 'Deckow-Crist', 'catchPhrase': 'Proactive'},
    }),
  ];

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<UsersResult> getAll() async {
    await _wait();
    return (items: List<User>.of(_users), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _wait();
    return _users.firstWhere(
      (u) => u.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<User> create(User draft) async {
    await _wait();
    return draft;
  }
}
