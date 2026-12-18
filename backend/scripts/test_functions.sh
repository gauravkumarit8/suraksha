#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../functions"
npm install --no-audit --no-fund
npm test
