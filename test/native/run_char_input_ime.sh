#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PREFIX="${PREFIX:-$ROOT/build/universal}"
OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT
clang -dynamiclib -O2 -install_name "@rpath/CharInput.dylib" \
  -I"$PREFIX/include" -L"$PREFIX/lib" -lglfw -framework Cocoa -lobjc \
  -o "$OUT/CharInput.dylib" "$ROOT/pob2macos/char_input/char_input.m"
clang -O0 -fobjc-arc -I"$PREFIX/include" -L"$PREFIX/lib" -lglfw -framework Cocoa \
  "$OUT/CharInput.dylib" -Wl,-rpath,"$OUT" -Wl,-rpath,"$PREFIX/lib" \
  -o "$OUT/test_char_input_ime" "$ROOT/test/native/test_char_input_ime.m"
"$OUT/test_char_input_ime"
