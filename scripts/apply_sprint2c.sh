#!/usr/bin/env bash
# Sprint 2c: loud SOS siren (off by default) + Settings switch.
# Run after unzipping suraksha-sprint2c.zip into the repo root.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "==> Adding the audio package"
flutter pub add audioplayers

echo "==> Registering assets/siren.wav in pubspec.yaml"
python3 scripts/patch_pubspec_assets.py

echo "==> Localizations, format, analyze, test"
flutter gen-l10n
dart format lib test
flutter analyze --no-fatal-infos
flutter test

echo
echo "Done. Next: git add -A && git commit -m 'Sprint 2c: SOS siren' && git push"
