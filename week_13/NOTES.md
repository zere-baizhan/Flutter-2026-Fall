# Practice 13 — notes

## Level 2: why the model must not build its own repository

With the old `UsersModel` that created its own `UserRepository`, the first line
of the "NoConnection sets error" test I cannot write is the **arrange** step:
there is no way to hand the model a repository that fails.

## Level 4: why a widget and not a `_buildX()` method

A widget can be `const` (Flutter skips rebuilding it), has its own rebuild scope,
shows up by name in DevTools, and can be found and tested with `pumpWidget`.
A `_buildX()` method can do none of this: it is rebuilt with its parent every time.
