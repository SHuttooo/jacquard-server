#!/bin/sh
# Moves the Jacquard core to the version pinned in CORE_VERSION, then rebuilds and restarts. Your data is kept.
#   git pull && ./update.sh      (new release of this edition)
set -eu
ICI=$(cd "$(dirname "$0")" && pwd)
cd "$ICI"
# shellcheck disable=SC1091
. ./CORE_VERSION
CORE="${JACQUARD_CORE_DIR:-$ICI/jacquard}"
[ -d "$CORE/.git" ] || { echo "No core in $CORE: run ./install.sh first." >&2; exit 1; }
git -C "$CORE" fetch --quiet --tags origin
if [ -n "$(git -C "$CORE" status --porcelain --untracked-files=no)" ]; then
  echo "The core has local changes ($CORE): commit or stash them first (git -C \"$CORE\" stash)." >&2; exit 1
fi
git -C "$CORE" -c advice.detachedHead=false checkout --quiet "$CORE_REF"
echo "  ✓ core at $(git -C "$CORE" rev-parse --short HEAD)"
exec "$ICI/install.sh"
