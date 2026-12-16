#!/usr/bin/env bash
# One-time environment setup for GitHub Codespaces (runs automatically from
# .devcontainer/devcontainer.json). Safe to re-run.
set -euo pipefail

FLUTTER_VERSION="3.50.3"          # stable (Dart 3.14.3). Change deliberately.
FLUTTER_DIR="$HOME/flutter"
ANDROID_HOME="$HOME/android-sdk"
CMDLINE_TOOLS_ZIP="commandlinetools-linux-11076708_latest.zip"

echo "==> System packages"
sudo apt-get update -y
sudo apt-get install -y --no-install-recommends unzip xz-utils zip curl git ca-certificates python3

echo "==> Flutter ${FLUTTER_VERSION}"
git config --global --add safe.directory "$FLUTTER_DIR" || true
if [ ! -d "$FLUTTER_DIR" ]; then
  git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi
export PATH="$FLUTTER_DIR/bin:$FLUTTER_DIR/bin/cache/dart-sdk/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
export ANDROID_HOME ANDROID_SDK_ROOT="$ANDROID_HOME"
flutter config --no-analytics >/dev/null 2>&1 || true
flutter --version

echo "==> Android SDK (platform 36)"
mkdir -p "$ANDROID_HOME/cmdline-tools"
if [ ! -d "$ANDROID_HOME/cmdline-tools/latest" ]; then
  curl -fsSL -o /tmp/cmdtools.zip "https://dl.google.com/android/repository/${CMDLINE_TOOLS_ZIP}"
  unzip -q /tmp/cmdtools.zip -d /tmp/cmdtools
  mv /tmp/cmdtools/cmdline-tools "$ANDROID_HOME/cmdline-tools/latest"
  rm -rf /tmp/cmdtools /tmp/cmdtools.zip
fi
yes | sdkmanager --licenses >/dev/null || true
sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.0.0"
flutter config --android-sdk "$ANDROID_HOME" >/dev/null
yes | flutter doctor --android-licenses >/dev/null 2>&1 || true
flutter precache --android

echo "==> Persist environment for new terminals"
if ! grep -q "SURAKSHA_ENV" "$HOME/.bashrc"; then
  cat >> "$HOME/.bashrc" <<RC

# SURAKSHA_ENV
export ANDROID_HOME="$ANDROID_HOME"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$FLUTTER_DIR/bin:$FLUTTER_DIR/bin/cache/dart-sdk/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:\$PATH"
RC
fi

flutter doctor -v || true
echo
echo "Environment ready. Next:  bash scripts/bootstrap_project.sh"
