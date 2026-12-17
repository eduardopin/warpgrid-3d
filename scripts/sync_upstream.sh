#!/usr/bin/env bash
# Sync eduardopin/warpgrid-3d with upstream cglab-public/warpgrid (main).
# Usage:
#   ./scripts/sync_upstream.sh          # check status only
#   ./scripts/sync_upstream.sh --merge  # fetch + merge upstream/main + run host wg3d test
#   ./scripts/sync_upstream.sh --push   # fetch + merge + test + push origin main & upstream-main
set -euo pipefail

MODE="${1:---check}"
UPSTREAM_URL="${WARPGRID_UPSTREAM_URL:-https://github.com/cglab-public/warpgrid.git}"

git remote get-url upstream >/dev/null 2>&1 || git remote add upstream "$UPSTREAM_URL"
git fetch upstream main
UP_SHA=$(git rev-parse upstream/main)
BEHIND=$(git rev-list --count HEAD..upstream/main)
AHEAD=$(git rev-list --count upstream/main..HEAD)
echo "[warpgrid-3d] upstream/main=$UP_SHA | behind=$BEHIND | ahead=$AHEAD"

if [ "$MODE" = "--check" ]; then
  exit 0
fi

if [ "$BEHIND" -eq 0 ]; then
  echo "[warpgrid-3d] Already up to date with upstream/main."
  exit 0
fi

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "[warpgrid-3d] Refusing to merge on a dirty working tree." >&2
  exit 1
fi

git merge --no-edit -m "chore(sync): merge upstream cglab-public/warpgrid (${UP_SHA:0:8})" upstream/main
make -f Makefile.wg3d test-wg3d-host

if [ "$MODE" = "--push" ]; then
  git push origin "$UP_SHA:refs/heads/upstream-main" --force-with-lease || git push origin "$UP_SHA:refs/heads/upstream-main"
  git push origin main
fi
