# Practice 13 — notes

## Level 2: why the model must not build its own repository

With the old `UsersModel` that created its own `UserRepository`, the first line
of the "NoConnection sets error" test I cannot write is the **arrange** step:
there is no way to hand the model a repository that fails.

## Level 4: why a widget and not a `_buildX()` method

A widget can be `const` (Flutter skips rebuilding it), has its own rebuild scope,
shows up by name in DevTools, and can be found and tested with `pumpWidget`.
A `_buildX()` method can do none of this: it is rebuilt with its parent every time.

## Level 5: reading the planted `lat` bug

Planted in `FakeUserRepository`: user 2 (Ervin Howell) got `"lat": -43.9509`
(a number) instead of `"lat": "-43.9509"` (a string). `UsersModel.load()` crashed:

```
type 'double' is not a subtype of type 'String' in type cast        ← 1. the message
#0      new Geo.fromJson (package:week_13/features/users/user.dart:8:35)   ← 2. first frame: line 8, column 35
#1      new Address.fromJson (package:week_13/features/users/user.dart:38:14)
#2      new User.fromJson (package:week_13/features/users/user.dart:84:24)
#3      FakeUserRepository._users (package:week_13/features/users/fake_user_repository.dart:29:10)
#4      FakeUserRepository._users (package:week_13/features/users/fake_user_repository.dart)
#5      FakeUserRepository.getAll (package:week_13/features/users/fake_user_repository.dart:55:34)
<asynchronous suspension>                                             ← 3. the path: an await in between
#6      UsersModel.load (package:week_13/features/users/users_model.dart:28:22)
<asynchronous suspension>
```

1. **Message:** a `double` arrived where the code cast to `String`.
2. **First frame (#0):** `user.dart:8:35` — `json['lat'] as String` inside `Geo.fromJson`.
3. **Path:** `Geo.fromJson` ← `Address.fromJson` ← `User.fromJson` ← `FakeUserRepository.getAll`
   ← (await) ← `UsersModel.load`. `UsersModel.load` only catches `ApiException`,
   so a `TypeError` went straight through and crashed.

**Data that went in:** field `address.geo.lat` of user 2, a number instead of a string.

**Why #0 is the right place to throw and the wrong place to fix:** `Geo.fromJson`
is where the broken data is first noticed, but the bug is the server breaking the
contract, so the repository is where it gets translated into
`BadResponseException` — then the screen shows the generic error instead of crashing.
`HttpUserRepository._parse` does exactly that, and
`user_repository_test.dart` (“lat as a number → BadResponseException”) proves it.
