#!/usr/bin/env bash
# R10 and friends. Prints NOTHING when the code is clean;
# every printed line is a file or line that breaks a rule.
# Run from the project root:  bash tool/check_layers.sh

cd "$(dirname "$0")/.." || exit 1

# package:http only in core/api/* and *_repository.dart
grep -rl "package:http" lib/ | tr '\\' '/' \
  | grep -v -E '^lib/core/api/|_repository\.dart$'

# no print() — log() or debugPrint() instead (R38)
grep -rn -E '(^|[^A-Za-z_])print\(' lib/

# no empty catch, no catch-all (R6)
grep -rn -E 'catch \(e\) *\{ *\}' lib/

# no utils.dart (R34)
find lib -name 'utils.dart'

# no Http… class named outside main.dart (R19)
grep -rln -E 'Http(Movies|Bookings|Auth)Repository\(' lib/ | tr '\\' '/' \
  | grep -v -E '^lib/main\.dart$|/http_[a-z_]+_repository\.dart$'

exit 0
