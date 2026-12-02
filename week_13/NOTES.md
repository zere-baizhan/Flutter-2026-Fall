# Practice 13 — notes

## Level 2: why the model must not build its own repository

With the old `UsersModel` that created its own `UserRepository`, the first line
of the "NoConnection sets error" test I cannot write is the **arrange** step:
there is no way to hand the model a repository that fails.
