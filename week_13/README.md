# week_13 — Practice 13: Where Things Go

The users app from Practices 11–12, reorganised:

- `lib/core/` — `ApiClient`, the sealed `ApiException` hierarchy, `SecureStore`
- `lib/features/<name>/` — users, auth, settings, profile; widgets in `widgets/`
- `UserRepository` is an `abstract interface class` with `HttpUserRepository`
  (real) and `FakeUserRepository` (demo mode and tests)
- `main.dart` is the only composition root
- `test/` mirrors `lib/`; `tool/check_layers.sh` enforces the layer rule

Run the tests (no network, no emulator needed):

```bash
flutter test
```

## Quality checklist

```
$ flutter analyze
Analyzing week_13...
No issues found!

$ dart format .
Formatted 38 files (0 changed).

$ flutter test
+0: loading test/features/users/user_test.dart
+0: test/features/users/users_model_test.dart: UsersModel.load items from the repository
+1: test/features/users/users_model_test.dart: UsersModel.load NoConnection sets error
+2: test/features/users/user_test.dart: User.fromJson parses the real JSON of user 1
+3: test/features/users/user_test.dart: User.fromJson id as a String throws TypeError
+4: test/features/users/user_test.dart: Geo with lat as a number throws TypeError (the planted bug)
+5: test/features/users/user_repository_test.dart: HttpUserRepository status → exception 404 → NotFoundException
+6: test/features/users/user_repository_test.dart: HttpUserRepository status → exception 500 → ServerException
+7: test/features/users/user_repository_test.dart: HttpUserRepository status → exception SocketException → NoConnectionException
+8: test/features/users/user_repository_test.dart: lat as a number → BadResponseException, not a crash
+9: test/features/users/users_screen_test.dart: shows the offline view and Retry
+10: All tests passed!

$ ./tool/check_layers.sh
(nothing printed — layers are clean)
```
