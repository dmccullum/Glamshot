#!/bin/zsh
# Releases Glamshot: raises the build number and commits it, builds the app signed with Developer ID
# and the hardened runtime, notarizes it into a signed, stapled DMG in dist/ (via DMKit's
# release-app.sh), then tags the commit v<version>. Never pushes.
set -euo pipefail
ROOT="${0:A:h:h}"
cd "$ROOT"
PLIST=Resources/Info.plist

if [[ -n "$(git status --porcelain)" ]]; then
    echo "The working tree has uncommitted changes; commit or stash them first." >&2
    exit 1
fi
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$PLIST")"
if git rev-parse -q --verify "refs/tags/v$VERSION" >/dev/null; then
    echo "Tag v$VERSION already exists. Raise CFBundleShortVersionString in $PLIST first." >&2
    exit 1
fi

BUILD=$(( $(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$PLIST") + 1 ))
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $BUILD" "$PLIST"
git add "$PLIST"
git commit -q -m "Build $BUILD ($VERSION)" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"

export SIGN_IDENTITY="${SIGN_IDENTITY:-Developer ID Application: Daniel McCullum (6RTKH54L72)}"
APP="$(Scripts/build-app.sh | tail -n 1)"

rm -rf dist
mkdir -p dist
/usr/bin/ditto "$APP" dist/Glamshot.app
"$ROOT/../DMKit/tools/release-app.sh" "$ROOT/dist/Glamshot.app" "$ROOT/dist"

git tag -a "v$VERSION" -m "Glamshot $VERSION (build $BUILD)"
print -r -- "Tagged v$VERSION (build $BUILD)."
