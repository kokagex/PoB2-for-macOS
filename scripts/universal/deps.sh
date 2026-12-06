#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PREFIX="$ROOT/build/universal"
SRC="$PREFIX/src"
WORK="$PREFIX/work"
JOBS="$(sysctl -n hw.ncpu)"
ARCHS=(arm64 x86_64)
CMAKE_ARCHS="arm64;x86_64"
HOST_ARCH="$(uname -m)"

export MACOSX_DEPLOYMENT_TARGET=13.0
export SOURCE_DATE_EPOCH=1774896198

LUAJIT_COMMIT=18b087cd2cd4ddc4a79782bf155383a689d5093d
LUAJIT_TS=1774896198
LUAJIT_INC="$PREFIX/include/luajit-2.1"

SOURCES=(
  "luajit|LuaJIT-$LUAJIT_COMMIT.tar.gz|https://github.com/LuaJIT/LuaJIT/archive/$LUAJIT_COMMIT.tar.gz|88a592afa9907d6b0c6e1e7ac9b39982622e3ca086f0646d4ea89b0e4e81f093"
  "glfw|glfw-3.4.zip|https://github.com/glfw/glfw/releases/download/3.4/glfw-3.4.zip|b5ec004b2712fd08e8861dc271428f048775200a2df719ccf575143ba749a3e9"
  "freetype|freetype-2.15.0.tar.xz|https://download.savannah.gnu.org/releases/freetype/freetype-2.15.0.tar.xz|93cd47eb719c325107f2d3cf087d06299e944c3b48a40b55537302304dea1dd5"
  "zstd|zstd-1.5.7.tar.gz|https://github.com/facebook/zstd/releases/download/v1.5.7/zstd-1.5.7.tar.gz|eb33e51f49a15e023950cd7825ca74a4a2b43db8354825ac24fc1b7ee09e6fa3"
  "lcurl|Lua-cURLv3-0.3.13.tar.gz|https://github.com/Lua-cURL/Lua-cURLv3/archive/v0.3.13.tar.gz|aba40511a7cac4422c0238d1db42b2124ea5a727b0745f7f434f3dc119cbb2db"
  "luautf8|luautf8-0.2.1.tar.gz|https://github.com/starwing/luautf8/archive/refs/tags/0.2.1.tar.gz|ea52075cd960aed8c37512ab31cdc166aa77a6458504d29f33ae40b93d2d8594"
)

source_field() {
  local row
  for row in "${SOURCES[@]}"; do
    if [[ ${row%%|*} == "$1" ]]; then
      echo "$row" | cut -d'|' -f"$2"
      return
    fi
  done
  echo "unknown source: $1" >&2
  exit 1
}

sha_of() { shasum -a 256 "$1" | cut -d' ' -f1; }

fetch() {
  local f="$SRC/$(source_field "$1" 2)" sha; sha=$(source_field "$1" 4)
  if [[ -f $f && $(sha_of "$f") == "$sha" ]]; then return; fi
  rm -f "$f"
  curl -fsSL -o "$f" "$(source_field "$1" 3)"
  [[ $(sha_of "$f") == "$sha" ]] || { echo "sha256 mismatch: $f" >&2; exit 1; }
}

unpack() {
  local n=$1 dir="$WORK/$1" f; f="$SRC/$(source_field "$1" 2)"
  rm -rf "$dir"
  mkdir -p "$dir"
  case "$f" in
    *.zip) unzip -q "$f" -d "$dir" ;;
    *) tar -xf "$f" -C "$dir" ;;
  esac
  echo "$dir"/*/
}

cmake_universal() {
  local srcdir=$1 builddir=$2
  shift 2
  cmake -S "$srcdir" -B "$builddir" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_OSX_ARCHITECTURES="$CMAKE_ARCHS" \
    -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0 \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DCMAKE_INSTALL_NAME_DIR=@rpath \
    -DCMAKE_BUILD_WITH_INSTALL_RPATH=OFF \
    -DCMAKE_MACOSX_RPATH=ON \
    -DBUILD_SHARED_LIBS=ON \
    "$@" >/dev/null
  cmake --build "$builddir" -j "$JOBS" >/dev/null
  cmake --install "$builddir" >/dev/null
}

build_glfw() {
  local s; s=$(unpack glfw)
  cmake_universal "$s" "$WORK/glfw-build" \
    -DGLFW_BUILD_EXAMPLES=OFF -DGLFW_BUILD_TESTS=OFF -DGLFW_BUILD_DOCS=OFF -DGLFW_INSTALL=ON
}

build_freetype() {
  local s; s=$(unpack freetype)
  cmake_universal "$s" "$WORK/freetype-build" \
    -DFT_DISABLE_BROTLI=ON -DFT_DISABLE_PNG=ON -DFT_DISABLE_BZIP2=ON \
    -DFT_DISABLE_HARFBUZZ=ON -DFT_DISABLE_ZLIB=ON
}

build_zstd() {
  local s; s=$(unpack zstd)
  cmake_universal "${s}build/cmake" "$WORK/zstd-build" \
    -DZSTD_BUILD_SHARED=ON -DZSTD_BUILD_STATIC=OFF -DZSTD_BUILD_PROGRAMS=OFF \
    -DZSTD_BUILD_TESTS=OFF -DZSTD_BUILD_CONTRIB=OFF
}

build_luajit_arch() {
  local arch=$1 s=$2 out="$WORK/luajit-$1"
  rm -rf "$out"
  cp -R "$s" "$out"
  echo "$LUAJIT_TS" >"$out/.relver"
  make -C "$out" -j "$JOBS" amalg \
    HOST_CC="clang -arch $HOST_ARCH" \
    TARGET_FLAGS="-arch $arch" \
    TARGET_DYLIBPATH=@rpath/libluajit-5.1.2.dylib >/dev/null
}

lipo_arch_builds() {
  local rel=$1 out=$2 a inputs=()
  for a in "${ARCHS[@]}"; do inputs+=("$WORK/luajit-$a/$rel"); done
  lipo -create "${inputs[@]}" -output "$out"
}

build_luajit() {
  local s a; s=$(unpack luajit)
  for a in "${ARCHS[@]}"; do build_luajit_arch "$a" "$s"; done
  mkdir -p "$PREFIX/bin" "$PREFIX/lib" "$LUAJIT_INC"
  lipo_arch_builds src/luajit "$PREFIX/bin/luajit"
  lipo_arch_builds src/libluajit.so "$PREFIX/lib/libluajit-5.1.2.dylib"
  ln -sf libluajit-5.1.2.dylib "$PREFIX/lib/libluajit-5.1.dylib"
  cp "$WORK/luajit-${ARCHS[0]}"/src/{lua.h,luaconf.h,lualib.h,lauxlib.h,lua.hpp,luajit.h} "$LUAJIT_INC/"
}

build_lua_module() {
  local out=$1; shift
  local arch_flags=() a
  for a in "${ARCHS[@]}"; do arch_flags+=(-arch "$a"); done
  mkdir -p "$PREFIX/lib/lua/5.1"
  clang "${arch_flags[@]}" -mmacosx-version-min=13.0 -O2 -w -fPIC -bundle \
    -undefined dynamic_lookup -I"$LUAJIT_INC" \
    -o "$PREFIX/lib/lua/5.1/$out" "$@"
}

build_lcurl() {
  local s; s=$(unpack lcurl)
  build_lua_module lcurl.so "${s}"src/{l52util,lceasy,lcerror,lchttppost,lcurl,lcutils,lcmulti,lcshare,lcmime,lcurlapi}.c -lcurl
}

build_luautf8() {
  local s; s=$(unpack luautf8)
  build_lua_module lua-utf8.so "${s}lutf8lib.c"
}

sign_all() {
  local f
  for f in "${ARTIFACTS[@]}"; do codesign --force --sign - "$f" 2>/dev/null; done
}

report() {
  local f
  for f in "${ARTIFACTS[@]}"; do
    echo "== ${f#$PREFIX/}"
    echo "archs: $(lipo -archs "$f")"
    otool -L "$f" | tail -n +2
    vtool -arch x86_64 -show-build "$f" | awk '/minos/{print "x86_64 " $0}'
    vtool -arch arm64 -show-build "$f" | awk '/minos/{print "arm64 " $0}'
  done
  echo "== /usr/local or /opt/homebrew references"
  local bad=0
  for f in "${ARTIFACTS[@]}"; do
    bad=$((bad + $(otool -L "$f" | grep -c -E '/usr/local|/opt/homebrew' || true)))
  done
  echo "$bad"
  echo "== lipo -archs mismatches"
  for f in "${ARTIFACTS[@]}"; do
    [[ $(lipo -archs "$f") == "x86_64 arm64" || $(lipo -archs "$f") == "arm64 x86_64" ]] || echo "NOT UNIVERSAL: $f"
  done
}

smoke() {
  arch -x86_64 "$PREFIX/bin/luajit" -e '
    package.cpath = "'"$PREFIX"'/lib/lua/5.1/?.so"
    assert(require("lcurl.safe"))
    assert(require("lua-utf8"))
    print("require ok: lcurl.safe lua-utf8")'
}

START=$SECONDS
mkdir -p "$SRC" "$WORK"
rm -rf "$PREFIX"/{bin,lib,include,share}
for row in "${SOURCES[@]}"; do fetch "${row%%|*}"; done

build_zstd
build_freetype
build_glfw
build_luajit
build_lcurl
build_luautf8

ARTIFACTS=(
  "$PREFIX/bin/luajit"
  "$PREFIX/lib/libluajit-5.1.2.dylib"
  "$PREFIX/lib/libglfw.3.dylib"
  "$PREFIX/lib/libfreetype.6.dylib"
  "$PREFIX/lib/libzstd.1.dylib"
  "$PREFIX/lib/lua/5.1/lcurl.so"
  "$PREFIX/lib/lua/5.1/lua-utf8.so"
)
sign_all
report
smoke
echo "elapsed: $((SECONDS - START))s"
