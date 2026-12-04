#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
OUT="${1:-$REPO_ROOT/cryptoslop.tar.gz}"

git -C "$REPO_ROOT" archive --format=tar.gz --prefix=cryptoslop/ -o "$OUT" HEAD
ls -lh "$OUT"
