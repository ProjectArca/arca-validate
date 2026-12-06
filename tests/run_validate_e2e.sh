#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT_ROOT="$(cd "$ROOT_DIR/../.." && pwd)"
ARCA_CLI="${ARCA_CLI:-$PROJECT_ROOT/arca/target/debug/arca-cli}"
APP_DIR="$ROOT_DIR/tests/e2e_app"
BUILD_TMP="/tmp/arca_validate_e2e_build"

rm -rf "$BUILD_TMP"

echo "=== 1. Verifying 0 extern fn in user app & checking types ==="
ext_count=$(grep -c "extern fn" "$APP_DIR/src/main.arca" || true)
test "$ext_count" = "0"
"$ARCA_CLI" check "$APP_DIR/src/main.arca"

echo "=== 2. Building & running arca-validate E2E app ==="
(cd "$PROJECT_ROOT/arca" && ARCA_BUILD_DIR="$BUILD_TMP" "$ARCA_CLI" build "$APP_DIR/src/main.arca")
"$BUILD_TMP/output"

rm -rf "$BUILD_TMP"
echo "PASS: All libs/arca-validate tests verified (0 extern fn)!"
