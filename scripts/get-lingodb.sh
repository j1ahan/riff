#!/usr/bin/env bash
# LingoDB at the commit this work is built against, into ./lingo-db (the place scripts/build-linux-conda.sh reads).
# The checkout is needed on every path, also where LingoDB is not built: the query texts and the schemas of JOB, TPC-H
# and TPC-DS are LingoDB's (lingo-db/resources/sql/). Nothing of LingoDB is in this repository except the patches in
# scripts/patches/, which the build applies to its own copy of the checkout.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMMIT=fab813e87b9461ca041cf2943d6b03e1f4d1d386
if [ -f "$ROOT/lingo-db/CMakeLists.txt" ]; then
  echo "lingo-db is present: $(git -C "$ROOT/lingo-db" rev-parse --short HEAD 2> /dev/null || echo 'not a git checkout')"
  exit 0
fi
mkdir -p "$ROOT/lingo-db"
git -C "$ROOT/lingo-db" init -q
git -C "$ROOT/lingo-db" remote add origin https://github.com/lingo-db/lingo-db.git
git -C "$ROOT/lingo-db" fetch -q --depth 1 origin "$COMMIT"      # that one commit, no history, no submodules (the build needs none)
git -C "$ROOT/lingo-db" checkout -q FETCH_HEAD
echo "lingo-db at $(git -C "$ROOT/lingo-db" rev-parse --short HEAD)"
