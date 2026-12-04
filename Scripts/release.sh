#!/bin/zsh
# Builds Glamshot signed with Developer ID and the hardened runtime, then notarizes it and wraps it
# in a signed, notarized, stapled DMG in dist/ (via DMKit's release-app.sh).
set -euo pipefail
ROOT="${0:A:h:h}"
cd "$ROOT"

export SIGN_IDENTITY="${SIGN_IDENTITY:-Developer ID Application: Daniel McCullum (6RTKH54L72)}"
APP="$(Scripts/build-app.sh | tail -n 1)"

rm -rf dist
mkdir -p dist
/usr/bin/ditto "$APP" dist/Glamshot.app
"$ROOT/../DMKit/tools/release-app.sh" "$ROOT/dist/Glamshot.app" "$ROOT/dist"
