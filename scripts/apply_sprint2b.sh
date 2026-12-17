#!/usr/bin/env bash
# Sprint 2b: "Are you safe?" Safe Walk notification + "Keep Suraksha working" screen.
# Run after unzipping suraksha-sprint2b.zip into the repo root.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "==> Adding packages (versions chosen by pub for Flutter 3.50.3)"
flutter pub add flutter_local_notifications timezone device_info_plus

echo "==> Android: manifest receivers/permissions + core library desugaring"
python3 scripts/patch_android.py

echo "==> Localizations, format, analyze, test"
flutter gen-l10n
dart format lib test
flutter analyze --no-fatal-infos
flutter test

echo
echo "Done. Next: bash scripts/build_apk.sh   (or push and let GitHub Actions build)"
