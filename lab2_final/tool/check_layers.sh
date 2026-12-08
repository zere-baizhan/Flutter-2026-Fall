#!/bin/sh
# Layer rule: prints nothing when the layers are clean.

# 1. package:http only in core/api and *_repository.dart
grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart

# 2. no Flutter UI in models, repositories or core/api
grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api

exit 0