#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --debug
APK="build/app/outputs/flutter-apk/app-debug.apk"
ls -lh "$APK"
echo
echo "Download it: Explorer panel -> build/app/outputs/flutter-apk -> right-click app-debug.apk -> Download"
