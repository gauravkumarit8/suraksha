#!/usr/bin/env bash
# Run ONCE, after setup_codespace.sh. Generates the Android project with the
# real Flutter 3.50.3 template, applies Suraksha's code and settings on top,
# then analyzes and tests it.
set -euo pipefail
cd "$(dirname "$0")/.."

[ -d overlay ] || { echo "overlay/ not found - project is already bootstrapped."; exit 1; }
command -v flutter >/dev/null || { echo "flutter not on PATH. Open a new terminal (or: source ~/.bashrc)."; exit 1; }

echo "==> Flutter version"
flutter --version

echo "==> Generating Android project (applicationId com.surakshaapp.suraksha)"
flutter create --org com.surakshaapp --project-name suraksha --platforms android --no-pub .

echo "==> Applying Suraksha code"
rm -f test/widget_test.dart
cp -R overlay/. .

echo "==> Patching Android manifest + minSdk 29"
python3 scripts/patch_android.py

echo "==> Make sure signing files are never committed"
for pat in "*.jks" "*.keystore" "key.properties"; do
  grep -qxF "$pat" .gitignore 2>/dev/null || echo "$pat" >> .gitignore
done

echo "==> CI workflow"
mkdir -p .github/workflows
cp scripts/templates/android.yml .github/workflows/android.yml

echo "==> flutter pub get (also generates localizations)"
flutter pub get

echo "==> Format"
dart format lib test

echo "==> Analyze (read the output; fix anything marked error)"
flutter analyze || true

echo "==> Unit tests"
flutter test

rm -rf overlay
echo
echo "Bootstrapped. 'overlay/' removed - develop in lib/ from now on."
echo "Next:  bash scripts/build_apk.sh   then download the APK (see START_HERE.md)"
