#!/usr/bin/env bash
# Moves the app from the deprecated package:flutter/material.dart to the
# standalone package:material_ui, using Flutter's own migration tool
# (docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui).
# Needs Flutter 3.50.2+ so gen-l10n picks material_ui automatically.
set -euo pipefail
cd "$(dirname "$0")/.."

flutter pub add material_ui
dart fix --apply --code=migrate_design_widgets
dart fix --apply
flutter pub get            # regenerates lib/l10n with material_ui delegates
dart format lib test
flutter analyze --no-fatal-infos
flutter test
echo
echo "Migration done. Check: flutter build apk --debug, then commit."
