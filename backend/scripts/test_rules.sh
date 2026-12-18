#!/usr/bin/env bash
# Runs the Firestore security-rules tests against the local emulator.
# No Firebase account or login needed (project id starts with "demo-").
set -euo pipefail
cd "$(dirname "$0")/.."

# The Firestore emulator needs Java 21+. Your Android build keeps using Java 17:
# we only switch Java for this script.
major=$(java -version 2>&1 | awk -F'[".]' '/version/ {print $2; exit}' || true)
if [ -z "${major:-}" ] || [ "$major" -lt 21 ]; then
  echo "==> Installing JDK 21 for the emulator (Android stays on Java 17)"
  sudo apt-get update -y
  sudo apt-get install -y --no-install-recommends openjdk-21-jre-headless
  export JAVA_HOME="/usr/lib/jvm/java-21-openjdk-$(dpkg --print-architecture)"
  export PATH="$JAVA_HOME/bin:$PATH"
fi
java -version 2>&1 | head -1

echo "==> Installing test dependencies"
(cd rules-tests && npm install --no-audit --no-fund)

echo "==> Running rules tests in the Firestore emulator"
./rules-tests/node_modules/.bin/firebase emulators:exec --only firestore \
  --project demo-suraksha "cd rules-tests && node --test"
