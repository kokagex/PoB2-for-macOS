# ビルドガイド / Build Guide

## クイックスタート / Quick Start

```bash
# 開発モード (Lua ソースは symlink、編集即反映)
bash scripts/build-app.sh --dev
open dist/PathOfBuilding.app

# リリースビルド (cp + codesign + zip)
VERSION=0.3.0 bash scripts/build-app.sh --release
ls dist/PathOfBuilding-macOS-0.3.0.zip
```

## 必要なもの / Requirements

- macOS (組む Mac は Intel でも Apple Silicon でもよい。配る物は arm64 + x86_64)
- LuaJIT は git に入った `package/MacOS/luajit` を使う (ランチャーが exec する。組み直しは `scripts/universal/deps.sh`)
- Python 3 + `pip install zstandard` (SGPAK アーカイブパッカー)
- `codesign` (macOS 標準、リリースビルド時のみ)
- `pob2macos/` ローカル clone (gitignored、C++ 側プロジェクト) — `tools/pak_builder.py`, `tools/rebuild_archives.sh` が必要

## 初回 setup (clone 直後にやること)

`.gitignore` で配布物に含めない大型バイナリをローカルに復元する:

```bash
# 1. fonts (LiberationSans-{Bold,Regular}.ttf) — 別 zip 配布から or 任意の TTF 配置
mkdir -p runtime/fonts
# (LiberationSans を https://www.fontsquirrel.com/ 等からダウンロードして配置)

# 2. tree-data の PNG / JPG / DDS texture (上流リポからの rsync が最速)
#    pob2macos/dev/pob2-original/ に上流 PathOfBuilding-PoE2 のクローンがあること前提
rsync -a \
  --include='*/' \
  --include='*.png' --include='*.jpg' \
  --include='*.dds' --include='*.dds.zst' \
  --exclude='*' \
  pob2macos/dev/pob2-original/src/TreeData/ tree-data/

# 3. 動作確認
bash scripts/build-app.sh --dev
open dist/PathOfBuilding.app
```

これらは `.gitignore` で `tree-data/**/*.png|*.jpg`, `*.dds.zst`, `runtime/fonts/LiberationSans-*.ttf` が ignore されているため commit されない。各環境で手動配置する設計 (容量対策)。

## ディレクトリ構造 / Layout

```
src/                     上流 PoB と整合する Lua ソース (Modules, Classes, Data, Assets, Locales, Export)
runtime/lua/             Lua ライブラリ (sha1, dkjson, socket, base64, xml)
runtime/fonts/           macOS 専用フォント (LiberationSans 等は別配布)
runtime/*.dylib          SimpleGraphic / CharInput / poolfix と glfw・freetype・zstd (arm64+x86_64、scripts/universal/own.sh で組む)
runtime/lua/*.so         lcurl / lua-utf8 (arm64+x86_64)
tree-data/               PoE2 passive tree (バージョン別 0_1〜0_4 + 共通 PNG)
pob2_launch.lua          ルート起動スクリプト (CWD = Contents/Resources/ を仮定した相対参照)
LaunchServer.lua         OAuth 用ローカルサーバー
manifest.xml             マニフェスト (バージョン、ファイル一覧)
changelog.txt
package/Info.plist       .app bundle テンプレート (top-level)
package/Resources/       Info.plist + *.icns
package/MacOS/PathOfBuilding   起動ランチャー (zsh script、同じフォルダの luajit で pob2_launch.lua を exec)
package/MacOS/luajit     LuaJIT (arm64+x86_64、scripts/universal/deps.sh で組む)
pob2macos/tools/         SGPAK パッカー (rebuild_archives.sh)
scripts/build-app.sh     .app 組み立てスクリプト (本ガイド)
dist/                    ビルド出力 (gitignored)
```

## ビルド成果物の流れ / Build Pipeline

`scripts/build-app.sh` が以下を順に実行する:

1. `dist/PathOfBuilding.app/` のスケルトン作成 (`Contents/MacOS/`, `Contents/Resources/`)
2. `package/Info.plist` と `package/Resources/{Info.plist, *.icns}` をコピー
3. `package/MacOS/PathOfBuilding` (起動ランチャー) を `Contents/MacOS/` にコピー
4. `src/`, `runtime/`, `tree-data/` を `Contents/Resources/` 配下に配置
   - `--dev` mode: `ln -sfn` で symlink (Lua 編集即反映)
   - `--release` mode: `cp -R` でコピー
5. `pob2_launch.lua`, `LaunchServer.lua`, `manifest.xml`, `changelog.txt` を `Contents/Resources/` へコピー
6. `pob2macos/tools/rebuild_archives.sh` を `PATH_OF_BUILDING_RES` を渡して実行 → `Contents/Resources/archives/*.sgpak` を生成
7. `--release` mode のみ: `xattr -cr` → `codesign --deep` → `zip -ryq` で配布用 zip を作成

**注**: dylib と luajit は `runtime/` と `package/MacOS/` に tracked binary として持つ。源を直したら `bash scripts/universal/own.sh` で組み直す (外の部品が無ければ `deps.sh` を先に回す)。

## 開発時 / Development Loop

```bash
# 初回: dev ビルド (symlink で組み立て)
bash scripts/build-app.sh --dev

# Lua 編集後: アプリ再起動だけで反映 (symlink なので rebuild 不要)
open dist/PathOfBuilding.app
```

## テスト / Testing

```bash
# Lua 単体テスト (busted)
busted

# Visual diff (起動 → スクリーンショット → baseline 比較)
POB_APP_DIR="$PWD/dist/PathOfBuilding.app" bash test/visual/run_visual_test.sh
```
