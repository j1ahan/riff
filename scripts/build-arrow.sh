#!/usr/bin/env bash
# Build Apache Arrow 24.0.0 from source (LingoDB requires Arrow 24.x; Homebrew ships 26).
# Installs into $ARROW_DIR (default lingo-db/build/arrow-install). ~10 min on an M1 Max.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ARROW_DIR="${ARROW_DIR:-$ROOT/lingo-db/build/arrow-install}"
LLVM_PREFIX="${LLVM_PREFIX:-/opt/homebrew/opt/llvm@20}"
WORK="${ARROW_BUILD_DIR:-$ROOT/lingo-db/build/arrow-build}"
unset CMAKE_TOOLCHAIN_FILE VCPKG_ROOT
mkdir -p "$WORK" && cd "$WORK"
[[ -d apache-arrow-24.0.0 ]] || { curl -sL -o a.tar.gz https://archive.apache.org/dist/arrow/arrow-24.0.0/apache-arrow-24.0.0.tar.gz && tar -xf a.tar.gz && rm a.tar.gz; }
cmake -G Ninja -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$ARROW_DIR" -DCMAKE_INSTALL_LIBDIR=lib \
  -DARROW_DEPENDENCY_SOURCE=BUNDLED -DARROW_BUILD_STATIC=ON -DARROW_BUILD_SHARED=ON -DARROW_CSV=ON -DARROW_COMPUTE=ON \
  -DARROW_JSON=OFF -DARROW_PARQUET=OFF -DARROW_USE_CCACHE=OFF -DCMAKE_PREFIX_PATH=/opt/homebrew \
  -DCMAKE_C_COMPILER="$LLVM_PREFIX/bin/clang" -DCMAKE_CXX_COMPILER="$LLVM_PREFIX/bin/clang++" \
  -DCMAKE_OSX_SYSROOT="$(xcrun --sdk macosx --show-sdk-path)" apache-arrow-24.0.0/cpp
cmake --build build --target install -j"$(sysctl -n hw.logicalcpu 2>/dev/null || nproc)"
echo "Arrow 24.0.0 installed to $ARROW_DIR"
