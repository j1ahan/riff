#!/usr/bin/env bash
# Builds dbq/duckdb/dbq_duck.cpp as a loadable DuckDB extension against the headers of one DuckDB version (no DuckDB
# build: the extension's DuckDB symbols are resolved from the host that loads it, see proto/duck/engine.py).
#   scripts/build-duckdb-ext.sh            ->  .local/build-duck/dbq.duckdb_extension
# Needs: g++ (C++17), cmake (only to run DuckDB's own footer script), the DuckDB source tree of the same version under
# .local/third_party/duckdb-$V/duckdb-$V (headers and scripts/append_metadata.cmake). Zero sudo; everything under .local/.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
V="${DUCKDB_VERSION:-2.0.1}"
SRC="${DUCKDB_SRC:-$ROOT/.local/third_party/duckdb-$V/duckdb-$V}"
OUT="${DBQ_DUCK_BUILD:-$ROOT/.local/build-duck}"
PLATFORM="${DUCKDB_PLATFORM:-linux_amd64}"
CXX="${CXX:-g++}"
mkdir -p "$OUT"
if [ ! -f "$SRC/src/include/duckdb.hpp" ]; then
  mkdir -p "$(dirname "$SRC")"
  echo "fetching the DuckDB v$V source (headers)"
  curl -sL --max-time 600 -o "$(dirname "$SRC")/src.tar.gz" "https://github.com/duckdb/duckdb/archive/refs/tags/v$V.tar.gz"
  tar xzf "$(dirname "$SRC")/src.tar.gz" -C "$(dirname "$SRC")" --wildcards "duckdb-$V/src/include/*" "duckdb-$V/scripts/append_metadata.cmake" "duckdb-$V/scripts/null.txt"
fi
EXT="$OUT/dbq.duckdb_extension"
rm -f "$EXT"
"$CXX" -std=c++17 -fPIC -shared -O2 -DNDEBUG -DDUCKDB_BUILD_LOADABLE_EXTENSION -Wall -Wno-unused-function \
  -I "$SRC/src/include" -o "$EXT" "$ROOT/dbq/duckdb/dbq_duck.cpp"
printf '%s' "$PLATFORM" > "$OUT/platform.txt"
cmake -DEXTENSION="$EXT" -DNULL_FILE="$SRC/scripts/null.txt" -DPLATFORM_FILE="$OUT/platform.txt" -DVERSION_FIELD="v$V" \
  -DEXTENSION_VERSION=0.1 -DABI_TYPE=CPP -P "$SRC/scripts/append_metadata.cmake"
echo "built $EXT ($(stat -c %s "$EXT") bytes) for DuckDB v$V, $PLATFORM, $("$CXX" --version | head -1)"
