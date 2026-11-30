#!/usr/bin/env bash
# Linux build of LingoDB + dbq with a conda-forge toolchain (clang/LLVM/MLIR 20.1, Arrow 24, Boost, flex, bison):
#   conda create -p $PREFIX -c conda-forge clangdev=20.1 llvmdev=20.1 mlir=20.1 lld=20.1 libarrow=24 libarrow-compute=24 \
#       libboost-devel cmake ninja flex bison make
#   PREFIX=~/envs/ldb PATCH_SHARED_DEPS=1 ./scripts/build-linux-conda.sh
# PATCH_SHARED_DEPS=1 edits the LingoDB checkout in place (conda ships Boost and Arrow as shared libraries only,
# LingoDB links the static targets and abseil): Boost_USE_STATIC_LIBS OFF, Arrow::arrow_static -> arrow_shared,
# abseil targets dropped. Use it on a throwaway copy of the submodule, not on the tracked one.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LDB="$ROOT/lingo-db"
if [[ -d "$ROOT/.local/envs/ldb" && -z "${PREFIX:-}" ]]; then
  PREFIX="$ROOT/.local/envs/ldb"
else
  PREFIX="${PREFIX:-$HOME/envs/ldb}"
fi
# Default to an isolated copy under .local/lingo-db-src so the tracked lingo-db submodule stays clean at fab813e.
LDB_SRC="${LDB_SRC:-$ROOT/.local/lingo-db-src}"
if [[ "$LDB_SRC" != "$LDB" && ! -f "$LDB_SRC/CMakeLists.txt" ]]; then
  echo "Syncing clean lingo-db checkout -> $LDB_SRC"
  mkdir -p "$LDB_SRC"
  rsync -a --exclude build --exclude .git "$LDB/" "$LDB_SRC/"
  git -C "$LDB_SRC" init -q
  git -C "$LDB_SRC" config user.email "local@dbq-ir"
  git -C "$LDB_SRC" config user.name "local"
  git -C "$LDB_SRC" add -A
  git -C "$LDB_SRC" commit -q -m "upstream fab813e snapshot"
fi
BUILD="${BUILD_DIR:-$LDB/build/lingodb-release}"
JOBS="${JOBS:-10}"
unset CMAKE_TOOLCHAIN_FILE VCPKG_ROOT
export PATH="$PREFIX/bin:/usr/local/cuda/bin:$PATH"
export CCACHE_DIR="${CCACHE_DIR:-$ROOT/.local/cache/ccache}"
mkdir -p "$CCACHE_DIR"
PATCH_SHARED_DEFAULT="0"
if [[ "$LDB_SRC" != "$LDB" ]]; then PATCH_SHARED_DEFAULT="1"; fi
if [[ "${PATCH_SHARED_DEPS:-$PATCH_SHARED_DEFAULT}" == "1" ]]; then
  sed -i "s/set(Boost_USE_STATIC_LIBS ON)/set(Boost_USE_STATIC_LIBS OFF)/" "$LDB_SRC"/src/scheduler/CMakeLists.txt "$LDB_SRC"/src/compiler/frontend/CMakeLists.txt
  { grep -rl "arrow_static\|arrow_compute_static\|absl::" "$LDB_SRC"/src "$LDB_SRC"/tools "$LDB_SRC"/CMakeLists.txt --include=CMakeLists.txt || true; } | xargs -r sed -i \
    "s/Arrow::arrow_static/Arrow::arrow_shared/g; s/ArrowCompute::arrow_compute_static/ArrowCompute::arrow_compute_shared/g; s/ absl::[a-z_]*//g"
fi
# scripts/patches/*.patch: fixes to the LingoDB checkout that upstream does not have yet (lingodb-i128-alignment:
# i128 loads/stores promised 16-byte alignment on x86-64 with LLVM 18+ and faulted on LingoDB's 8-byte tuple layout).
# Applied in place unless PATCH_LINGODB=0; the submodule pointer stays at upstream.
if [[ "${PATCH_LINGODB:-1}" == "1" ]]; then
  for p in "$ROOT"/scripts/patches/*.patch; do
    [[ -f "$p" ]] || continue
    if git -C "$LDB_SRC" apply --check -R "$p" >/dev/null 2>&1; then echo "patch already applied: $(basename "$p")"
    elif git -C "$LDB_SRC" apply "$p"; then echo "patch applied: $(basename "$p")"
    else echo "patch FAILED: $p"; exit 1; fi
  done
fi
CCACHE_ARGS=()
if command -v ccache >/dev/null 2>&1; then
  CCACHE_ARGS=(-DCMAKE_C_COMPILER_LAUNCHER=ccache -DCMAKE_CXX_COMPILER_LAUNCHER=ccache)
fi
if [[ ! -f "$BUILD/CMakeCache.txt" ]]; then
  cmake -G Ninja -S "$LDB_SRC" -B "$BUILD" \
    "${CCACHE_ARGS[@]}" \
    -DCMAKE_BUILD_TYPE=Release -DENABLE_MIMALLOC=OFF -DENABLE_TESTS=OFF \
    -DCMAKE_PROJECT_INCLUDE="$ROOT/dbq/cmake/lingodb-inject.cmake" \
    -DArrow_DIR="$PREFIX/lib/cmake/Arrow" -DArrowCompute_DIR="$PREFIX/lib/cmake/ArrowCompute" \
    -DClang_DIR="$PREFIX/lib/cmake/clang" -DLLVM_DIR="$PREFIX/lib/cmake/llvm" -DMLIR_DIR="$PREFIX/lib/cmake/mlir" \
    -DCMAKE_PREFIX_PATH="$PREFIX" \
    -DCMAKE_C_COMPILER="$PREFIX/bin/clang" -DCMAKE_CXX_COMPILER="$PREFIX/bin/clang++" \
    -DCMAKE_CXX_FLAGS="-include cstdint -include mutex -include memory -include string -include functional -include optional -include vector -include unordered_map -include atomic -include thread -include array -include algorithm -include cstring -include utility" \
    -DCMAKE_EXE_LINKER_FLAGS="-fuse-ld=lld -Wl,-rpath,$PREFIX/lib" -DCMAKE_SHARED_LINKER_FLAGS="-fuse-ld=lld -Wl,-rpath,$PREFIX/lib" \
    -DBISON_EXECUTABLE="$PREFIX/bin/bison" -DFLEX_EXECUTABLE="$PREFIX/bin/flex"
fi
cmake --build "$BUILD" -j"$JOBS" --target sql run-sql run-mlir mlir-db-opt dbq-opt dbq-run
echo "built: $BUILD/{sql,run-sql,run-mlir,mlir-db-opt,dbq-opt,dbq-run}"
