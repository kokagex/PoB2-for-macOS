#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PREFIX="$ROOT/build/universal"
OUT="$PREFIX/own"
RUNTIME="$ROOT/runtime"
ARCHS=(arm64 x86_64)
ARCH_FLAGS=()
for a in "${ARCHS[@]}"; do ARCH_FLAGS+=(-arch "$a"); done

export MACOSX_DEPLOYMENT_TARGET=13.0

[[ -x "$PREFIX/bin/luajit" ]] || bash "$ROOT/scripts/universal/deps.sh"

rm -rf "$OUT"
mkdir -p "$OUT"

PKG_CONFIG_LIBDIR="$PREFIX/lib/pkgconfig" PKG_CONFIG_PATH="" \
  cmake -S "$ROOT/pob2macos/simplegraphic" -B "$OUT/simplegraphic" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_OSX_ARCHITECTURES="$(IFS=';'; echo "${ARCHS[*]}")" \
    -DCMAKE_OSX_DEPLOYMENT_TARGET="$MACOSX_DEPLOYMENT_TARGET" \
    -DCMAKE_PREFIX_PATH="$PREFIX" >/dev/null
make -C "$OUT/simplegraphic" -j"$(sysctl -n hw.ncpu)" >/dev/null

build_glfw_dylib() {
  local name=$1 src=$2; shift 2
  clang "${ARCH_FLAGS[@]}" -dynamiclib -O2 \
    -install_name "@rpath/$name" -Wl,-rpath,@loader_path \
    -I"$PREFIX/include" -L"$PREFIX/lib" -lglfw "$@" \
    -o "$OUT/$name" "$src"
}
build_glfw_dylib CharInput.dylib "$ROOT/pob2macos/char_input/char_input.m" -framework Cocoa -lobjc
build_glfw_dylib libpob_poolfix.dylib "$ROOT/package/poolfix/pob_poolfix.c" -lobjc

cp "$OUT/simplegraphic/libSimpleGraphic.1.0.0.dylib" "$RUNTIME/SimpleGraphic.dylib"
install_name_tool -id @rpath/SimpleGraphic.dylib "$RUNTIME/SimpleGraphic.dylib"
cp "$OUT/CharInput.dylib" "$OUT/libpob_poolfix.dylib" "$RUNTIME/"
for lib in libglfw.3.dylib libfreetype.6.dylib libzstd.1.dylib; do
  cp -L "$PREFIX/lib/$lib" "$RUNTIME/$lib"
done
mkdir -p "$RUNTIME/lua"
cp "$PREFIX/lib/lua/5.1/lcurl.so" "$PREFIX/lib/lua/5.1/lua-utf8.so" "$RUNTIME/lua/"
cp "$PREFIX/bin/luajit" "$ROOT/package/MacOS/luajit"

MACHO=(
  "$ROOT/package/MacOS/luajit"
  "$RUNTIME/SimpleGraphic.dylib" "$RUNTIME/CharInput.dylib" "$RUNTIME/libpob_poolfix.dylib"
  "$RUNTIME/libglfw.3.dylib" "$RUNTIME/libfreetype.6.dylib" "$RUNTIME/libzstd.1.dylib"
  "$RUNTIME/lua/lcurl.so" "$RUNTIME/lua/lua-utf8.so"
)
fail=0
for f in "${MACHO[@]}"; do
  codesign --force --sign - "$f" 2>/dev/null
  archs=$(lipo -archs "$f")
  outside=$(otool -L "$f" | tail -n +2 | grep -cE '/usr/local|/opt/homebrew|/Users/' || true)
  minos=$(vtool -show-build "$f" | awk '/minos/{print $2}' | sort -u | tr '\n' ' ')
  printf '%-30s %-14s minos %s outside=%s\n' "${f#"$ROOT"/}" "$archs" "$minos" "$outside"
  [[ $archs == "${ARCHS[1]} ${ARCHS[0]}" && $outside == 0 ]] || fail=1
  codesign --verify "$f" || fail=1
done
exit $fail
