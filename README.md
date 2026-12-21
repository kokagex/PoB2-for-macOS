# Path of Building 2 for macOS（PoB2 日本語版 for Mac）

日本語で使える PoB2 (Path of Building 2) の Mac 版です。紹介ページ: https://kokagex.github.io/PoB2-for-macOS/

[Path of Building Community](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2) が開発している PoE2 ビルドプランナーを macOS でネイティブ動作させる非公式ポートです。

本家の開発者・コントリビューターの皆さんに感謝します。このプロジェクトは本家のコードをベースに、macOS (Metal) 向けに移植したものです。

An unofficial macOS native port of the PoE2 build planner developed by [Path of Building Community](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2). Huge thanks to the original developers and contributors. This project is based on their codebase, ported to run natively on macOS (Metal).

---

## インストール / Installation

Apple Silicon の Mac と Intel の Mac のどちらでも、zip を開くだけで動きます (動くのに要る物は全部 `.app` の中に入っています。Homebrew や LuaRocks は要りません)。
- Intel: 作者の Mac (macOS 26) で確かめています
- Apple Silicon: GitHub の Apple Silicon の機 (macOS 15) で、起動、ツリーの表示、テストまで確かめました。実機ではまだ確かめていません

1. Releases ページから `.zip` をダウンロードして解凍
2. `PathOfBuilding.app` を好きな場所に配置（Applications フォルダ推奨）
3. ターミナルを開き、`PathOfBuilding.app` を置いたフォルダに移動してから以下を実行：

```bash
cd /Applications  # アプリを置いた場所に合わせて変更
xattr -cr PathOfBuilding.app
```

4. `PathOfBuilding.app` をダブルクリックで起動

---

Runs on both Apple Silicon and Intel Macs straight from the zip (everything it needs is inside the `.app`; no Homebrew or LuaRocks required).
- Intel: tested on the author's Mac (macOS 26)
- Apple Silicon: launch, passive tree rendering, and tests checked on a GitHub Apple Silicon runner (macOS 15); not yet tested on real hardware

1. Download the `.zip` from the Releases page and extract it
2. Place `PathOfBuilding.app` wherever you like (Applications folder recommended)
3. Open Terminal, navigate to the folder containing `PathOfBuilding.app`, and run:

```bash
cd /Applications  # Change to wherever you placed the app
xattr -cr PathOfBuilding.app
```

4. Double-click `PathOfBuilding.app` to launch

---

## 注意事項 / Notes

現在 GGG に OAuth 認証の ID 取得を申請中のため、ご自身のキャラクター選択機能は未実装です。poe.ninja など外部サービスで PoB リンクがあれば、そちらからのインポートは可能です。

Character import from your own account is not yet available, as we are currently in the process of obtaining an OAuth client ID from GGG. In the meantime, you can import builds via PoB links from external services such as poe.ninja.

---

## バグ報告 / Bug Reports

動作がおかしい箇所やクラッシュを見つけたら、[Issues](https://github.com/kokagex/PoB2-for-macOS/issues) に報告してもらえると助かります。スクリーンショットや再現手順があるとより対応しやすいです。

If you find any bugs or crashes, please report them on [Issues](https://github.com/kokagex/PoB2-for-macOS/issues). Screenshots and steps to reproduce are very helpful.

---

## 既知の不具合 / Known Issues

- 一部のオイルアイテムのテクスチャが表示されない（DDS圧縮の互換性問題）
- ビルド計算の一部数値が本家と一致しない場合がある
- OAuth認証未実装のため、PoBサイトからの直接インポートは不可（リンク貼り付けは可能）
- 日本語翻訳はまだ一部未対応の箇所があります

---

- Some oil item textures may not display (DDS compression compatibility issue)
- Some build calculation values may differ from the Windows version
- OAuth authentication is not yet implemented; direct import from the PoB site is unavailable (link paste still works)
- Japanese translation is still incomplete in some areas

---

## バージョン履歴 / Version History

### v0.21.7 (2026-12-21)

- サポートジェム: 1.0 で手に入らないサポートを 51 個足して一覧から外した (出血 I〜IV、毒 I〜III、ピン II/III、Alignment I〜III など。合わせて 72 個)。スキルタブの「レガシージェムを表示」に印を付けると戻る

---

- Support gems: 51 more supports that cannot be obtained in 1.0 are hidden from the gem list (Bleed I-IV, Poison I-III, Pin II/III, Alignment I-III and others; 72 in total). Ticking "Show legacy gems" in the Skills tab brings them back

### v0.21.6 (2026-12-21)

- サポートジェム: 日本語の説明の数字が 330% や 1100% のように大きくなったり、Hourglass のクールダウンが 10 秒なのに 8 秒と出たりしていたのを直した
- サポートジェム: 1.0 で手に入らなくなったサポート 21 個 (Ferocity、Ruthless、Daze、Armour Break など) を一覧から外した。スキルタブの「レガシージェムを表示」に印を付けると戻る。ビルドにもう入っているジェムは、欄を開いて閉じても消えない

---

- Support gems: Japanese descriptions no longer show inflated numbers such as 330% or 1100%, and Hourglass now shows its real 10 second cooldown instead of 8 seconds
- Support gems: the 21 supports that cannot be obtained in 1.0 (Ferocity, Ruthless, Daze, Armour Break and others) are hidden from the gem list. Ticking "Show legacy gems" in the Skills tab brings them back. A gem already in a build stays when its slot is opened and closed

### v0.21.5 (2026-12-21)

- 計算: フレンジーチャージを使ったスキルが「ダメージの 15% を追加の雷/冷気/火ダメージとして得る」パッシブ (Viridi's Will、Lunaris' Despair、Solaris' Wrath) を計算に入れた。フレンジーチャージを使うスキル (イヴィセレートなど) にだけ付く

---

- Calc: the passives "Skills that have consumed a Frenzy Charge Gain 15% of Damage as Extra Lightning/Cold/Fire Damage" (Viridi's Will, Lunaris' Despair, Solaris' Wrath) are now counted. They apply only to skills that consume Frenzy Charges, such as Eviscerate

### v0.21.4 (2026-12-21)

- 計算: イヴィセレート (Eviscerate) のダメージを出すようにした。消費するフレンジーチャージ 1 個で 3 回 (品質 20 で 4 回) 切り、回数に応じて速さとダメージが上がる。使っている間に倒した敵でも回数が増える (ノーマル +1、マジック +2、レアとユニーク +3)。倒した数は設定タブの「Eviscerate」の欄に入れる。フレンジーチャージが 0 個のときは使えないので DPS 0 になる
- パッシブツリー: ノードパワーの一覧が空になっていたのを直した
- 取りこみ: 読み込んだキャラのスピリットが 1 になっていたのを直した (クエスト報酬が消えていた)
- スキル: サポートの欄を開いたとき、サポートでないジェムが一覧に出ていたのを直した

---

- Calc: Eviscerate now has damage. Each consumed Frenzy Charge gives 3 Strikes (4 at quality 20), and attack speed and damage rise with the Strike count. Kills during the skill add Strikes (Normal +1, Magic +2, Rare and Unique +3); enter them under "Eviscerate" on the Configuration tab. With 0 Frenzy Charges the skill cannot be used, so DPS is 0
- Tree: the node power list was empty; fixed
- Import: imported characters showed 1 Spirit because quest rewards were lost; fixed
- Skills: the support gem list no longer shows non-support gems

### v0.21.3 (2026-12-16)

- 計算: 埋もれた刃 (Buried Blade) を主スキルに選ぶと、剣を振る速さではなく刃の速さで DPS を出すようにした。刃が出る時の 1 回 (Eruption) は「刃の数 ÷ 効果時間」回/秒、チャージした刃の雷 (Charged Blades) は「刃の数 ÷ 0.8 秒」回/秒。刃の数は設定タブの「# of Buried Blades in your Presence」に入れる (入れないと 1 本)

---

- Calc: Buried Blade now uses its own hit rate instead of the weapon's attack rate. Eruption hits "blades / duration" times per second and Charged Blades zap "blades / 0.8 s" times per second. Enter the blade count in "# of Buried Blades in your Presence" on the Configuration tab (1 if empty)

### v0.21.2 (2026-12-15)

- 取りこみ: Import タブで「Authorize with Path of Exile」を押すと `ImportTab.lua:69: attempt to index field 'api'` のエラーで止まっていた不具合を修正 (v0.9.0 から)
- トレード: 「Login」を押したあと認証が終わらず、そのあと Import タブの認証も「Auth already in progress」で断られていた不具合を修正

---

- Import: fixed the `ImportTab.lua:69: attempt to index field 'api'` error when pressing "Authorize with Path of Exile" in the Import tab (present since v0.9.0)
- Trade: fixed the trade "Login" never finishing, which also made the Import tab sign-in fail with "Auth already in progress"

### v0.21.1 (2026-12-15)

- ツリー: ビルドを開いたまま言語を英語から日本語に変えても、ノードの名前と効果が英語のまま残っていた不具合を修正。比べるタブで読み込んだビルドも同じように直した。日本語から英語に戻したときも、すぐ英語になる

---

- Tree: fixed node names and stats staying in English after switching the language from English to Japanese with a build open. Builds loaded in the Compare tab are fixed the same way. Switching back to English also takes effect right away

### v0.21.0 (2026-12-15)

- 上流 PathOfBuilding-PoE2 dev を Release 0.26.0 (3d6df1a66) まで同期 (Phase 18、31 commits)
- Darkness が Nightguard (ナイトガード) に。選べるノードの説明窓に選択肢が出る。罠の土台、1.0 の Brutality、Knight と Master at Arms の言い回しほか
- 日本語: 選択肢の名前 27、付くスキル 21、ノードの行、罠の土台 14、設定とサイドバーのナイトガードほかを訳した
- ツリー: 日本語版で選べるノードの選択肢に切り替えると、説明窓の題名と行が元のノードの訳のままだった不具合を修正
- 保存した 0.4 / 0.5 のビルドは、上流が 0_5 のツリーを本来の 0.5 の中身に戻したため、取ったノードが元に戻る (v0.20.1 で減った分)

---

- Synced upstream PathOfBuilding-PoE2 dev through Release 0.26.0 (3d6df1a66; Phase 18, 31 commits)
- Darkness is now Nightguard. Variant nodes list their options in the tooltip. Trap bases, 1.0 Brutality, Knight and Master at Arms wording and more
- Japanese: translated 27 option names, 21 granted skills, node lines, 14 trap bases, and the Nightguard labels in Config and the sidebar
- Tree: fixed the tooltip keeping the original node's Japanese title and lines after switching a variant node's option
- Saved 0.4 / 0.5 builds get their allocated nodes back, because upstream restored the 0_5 tree to the real 0.5 data (the loss came in v0.20.1)

### v0.20.2 (2026-12-13)

- 日本語入力 (IME) で入力欄がおかしくならないようにした。変換中の字を欄に下線つきで描き、候補の窓を欄の位置に出す。変換中の Enter / Backspace / Esc は欄の操作にならない
- プルダウンの絞り込みでも日本語を打てるようにした。Backspace で日本語が壊れていたのを直した
- 日本語の貼り付けが ? にならないようにした
- スキル画面: 日本語版でジェム欄を開いて外をクリックか Esc で閉じると、そのジェムが消える不具合を修正

---

- Japanese input (IME) no longer breaks text fields. The composing text is drawn underlined in the field and the candidate window opens at the field. Enter / Backspace / Esc while composing no longer act on the field
- Drop-down filters accept Japanese input. Backspace no longer corrupts Japanese characters there
- Pasting Japanese text no longer turns it into ?
- Skills tab: fixed a gem disappearing when its slot was opened and then closed by clicking outside or pressing Esc in the Japanese UI

### v0.20.1 (2026-12-12)

- 上流 PathOfBuilding-PoE2 dev を c5f803d89 まで同期 (Phase 17、27 commits)
- 1.0 のスキルの宝石が入った (971 → 1,248)。Warband のノード、Sanctified、Prospero's Coin の装備枠、ディケイとガードほか
- 日本語: 1.0 の宝石の名前・説明・説明窓の行、アイテムの mod 742 と土台の名前 103、サイドバーの名前 (ディケイ、ガード、リーチ、ルーンワード) を訳した
- ツリー: 1.0 のツリーで検索窓に文字を入れるとエラーになる不具合を修正 (取り込みで入った物)
- 保存した 0.4 / 0.5 のビルドは、0_5 のツリーも 1.0 に近い中身になったため、取ったノードが大きく減る (上流の変更)

---

- Synced upstream PathOfBuilding-PoE2 dev through c5f803d89 (Phase 17, 27 commits)
- Adds the 1.0 skill gems (971 → 1,248). Warband nodes, Sanctified, the Prospero's Coin slots, Decay and Guard and more
- Japanese: translated the 1.0 gem names, descriptions and tooltip lines, 742 item mods, 103 base names, and the new sidebar labels (decay, guard, leech, runic ward)
- Tree: fixed an error when typing in the search box on the 1.0 tree (came in with this sync)
- Saved 0.4 / 0.5 builds lose most allocated nodes, because upstream made the 0_5 tree nearly the same as 1.0

### v0.20.0 (2026-12-12)

- 上流 PathOfBuilding-PoE2 dev を Release 0.25.0 (9a094f808) まで同期 (Phase 16、69 commits)
- PoE2 1.0 のパッシブツリー (1_0) が入り、新しいビルドは 1.0 のツリーで開く。3 つめの武器セット、トリガーとリーチの計算、同じ名前の土台の見分け、Withered と Critical Weakness の変更
- 日本語: 1.0 で増えたノード名・ノードの効果・土台の名前など 894 行と、計算・設定の画面で増えた文字 (リーチ、レディスタンス、ステルスほか) を訳した
- ツリー: パワーレポート (熱地図) を作るたびに出ていたエラーを修正
- 0.4 のツリーの絵は入れていない (旧シーズンのビルドは新しいシーズンではツリーが違うため)。アプリの zip は約 620MB
- 1.0 のツリーには宝石の絵がまだ無く、ソケットの宝石の絵が出ない (上流も同じ)

---

- Synced upstream PathOfBuilding-PoE2 dev through Release 0.25.0 (9a094f808; Phase 16, 69 commits)
- Adds the PoE2 1.0 passive tree (1_0); new builds open on the 1.0 tree. Third weapon set, trigger and leech calculations, telling same-named bases apart, Withered and Critical Weakness changes
- Japanese: translated 894 new 1.0 lines (node names, node stats, base names and more) and the new Calcs / Config labels (leech, ready stance, stealth and more)
- Tree: fixed an error every time the power report (heat map) was built
- The 0.4 tree art is no longer bundled (older-season builds use a different tree). The app zip is about 620MB
- The 1.0 tree has no jewel art yet, so socketed jewel images are not shown (same upstream)

### v0.19.1 (2026-12-06)

- Apple Silicon (M1〜) と Intel の両方で動く形 (universal) にし、動くのに要る物を全部 `.app` に入れた。Homebrew と LuaRocks の準備は要らなくなった
- Apple Silicon は GitHub の Apple Silicon の機で起動、ツリーの表示、テストまで確かめた (実機は未確認)

---

- Universal build for Apple Silicon (M1 and later) and Intel; everything the app needs is bundled in the `.app`, so Homebrew and LuaRocks are no longer required
- Apple Silicon checked on a GitHub Apple Silicon runner (launch, tree rendering, tests); not yet tested on real hardware

### v0.19.0 (2026-12-06)

- 上流 PathOfBuilding-PoE2 dev を 97b8e1d34 まで同期（Phase 14 の 32 commits + Phase 15 の 6 commits）
- 武器セット別のスキル枠、ツリー表示の高速化、ルーン Mod、ジェム品質の内訳、取引の Gzip リンク、0.5.5 データ
- Baryanic Leylines（Disciple of Varashta）の Time-Lost ジュエル半径の拡大に対応、呪文ヒットへのパッシブのブロック、Pierce 回数ごとの Mod の解析、Mirrored の色を青に
- 日本語: 再計算のたびに「メインスキル」などが英語に戻る不具合を修正、壊れていた訳の辞書を修復
- ツリー: ジュエルの半径の円が描かれなかった不具合を修正、比較ツリーでジュエルのソケットにホバーしたときのエラーを修正

---

- Synced upstream PathOfBuilding-PoE2 dev through 97b8e1d34 (Phase 14: 32 commits, Phase 15: 6 commits)
- Per-weapon-set skill slots, faster tree tab, rune mods, gem quality breakdown, gzip trade links, 0.5.5 data
- Baryanic Leylines (Disciple of Varashta) Time-Lost jewel radius upgrades, passive block against spell hits, per-pierce mod parsing, Mirrored shown in blue
- Japanese: labels such as "Main Skill" no longer revert to English after recalculation; repaired the broken translation dictionary
- Tree: jewel radius rings are drawn again; fixed an error when hovering a jewel socket with a compared tree

### v0.18.0 (2026-09-05)

- 上流 PathOfBuilding-PoE2 dev を Release 0.23.0 / 0.23.1 + 後続まで同期（Phase 13、107 commits、上流 commit 3887ae68a）
- トレード検索の大規模改修（スコア内訳・NOT フィルタ・pseudo stat 重み・Currency Exchange API）、サイドバー数値のマウスオーバー内訳表示（ピン留め可）、BuildPlanner (.build) エクスポート、ツールチップ画像キャッシュ
- macOS 向け修正: ツールチップヘッダー画像の nil クラッシュ、上流の拡張 LuaJIT 構文（continue / += / ?. / ラムダ）を標準 Lua へ変換、パッシブツリー 0_5 データを上流に再同期

---

- Synced upstream PathOfBuilding-PoE2 dev through Release 0.23.0 / 0.23.1 and later (Phase 13, 107 commits, upstream commit 3887ae68a)
- Trader overhaul (score breakdown, NOT filters, pseudo-stat weights, Currency Exchange API), sidebar stat breakdowns on mouseover (pinnable), BuildPlanner (.build) export, tooltip asset caching
- macOS fixes: tooltip header image nil crash, upstream's extended-LuaJIT syntax (continue / += / ?. / lambdas) rewritten to standard Lua, passive tree 0_5 data resynced from upstream

### v0.9.2 〜 v0.17.1 (2026-06-04 〜 2026-07-05)

各版の詳細は同梱の `changelog.txt` を参照 / See the bundled `changelog.txt` for per-version details.

- v0.17.1: 武器ツールチップの typeStr nil クラッシュ修正
- v0.17.0: 上流スキルデータ修正 2 件を同期（#2340 / #2341）
- v0.16.0: 上流でドロップしていた UI PR 4 件を統合 + socket viewer 白飛び修正
- v0.15.0: 上流 dev v0.22.0 同期（スペクター/仲間データ、Trade 比較タブ、Time-Lost 修正）
- v0.14.0: 上流 PoE2 0.5.4 データ同期 + calc/UI リファクタ取込
- v0.13.0: 上流 PoE2 0.5.3（PoB v0.21.1）データ同期 + calc 修正
- v0.11.1: 全域バグ監査 9 件修正 + 再発防止テスト 3 種
- v0.11.0: 上流 PoE2 0.5.1 データ同期 + パッシブツリー日本語化を完全網羅 + クラッシュ 2 件修正
- v0.10.x: 上流 PoB2 0.18.0 同期、Hollow Form / Deflect 上限修正、ツリー表示の CPU 過負荷削減、耐性貫通除外 Config 追加、Options 画面クラッシュ修正
- v0.9.x: Metal autoreleasepool リーク修正、LaunchSubScript クラッシュ修正（オンライン機能復旧）、スキルパネルのログ氾濫・フリーズ修正

---

- v0.17.1: Fix weapon tooltip typeStr nil crash
- v0.17.0: Sync 2 upstream skill-data fixes (#2340 / #2341)
- v0.16.0: Integrate 4 previously-dropped upstream UI PRs + fix socket-viewer white-wash
- v0.15.0: Sync upstream dev v0.22.0 (spectre/companion data, trade compare tab, Time-Lost fixes)
- v0.14.0: Sync upstream PoE2 0.5.4 data + calc/UI refactors
- v0.13.0: Sync upstream PoE2 0.5.3 (PoB v0.21.1) data + calc fixes
- v0.11.1: Full-repo bug audit, 9 fixes + 3 regression guards
- v0.11.0: Sync PoE2 0.5.1 upstream data, complete passive-tree JP localization, fix 2 crashes
- v0.10.x: Sync upstream PoB2 0.18.0, Hollow Form / Deflect cap fixes, lower passive-tree CPU load, add resistance-penetration-exclusion config, fix Options popup crash
- v0.9.x: Fix Metal autoreleasepool leak, fix LaunchSubScript crash (restores online features), fix skill-panel log flooding and freeze

### v0.9.1 (2026-06-03)

- PoE2 0.5（Return of the Ancients）新スキル 93 件の日本語訳を追加
- Trade セッション cookie（POESESSID）を空文字デフォルト化し未設定時の nil クラッシュを防止

---

- Added Japanese translations for 93 new PoE2 0.5 skills
- Default the trade session cookie (POESESSID) to "" to prevent nil crashes before it is set

### v0.9.0 (2026-06-03)

- 上流 PathOfBuilding-PoE2 dev を Release 0.16.0 → 0.17.1 まで同期（Phase 10、23 commits）
- 計算/データ層 229 ファイル（Zarokh's Revolt 無限DPS・Aggravated bleeding・Amazon クリティカル・Trarthan Cannon クラッシュ・Rapid Casting III・0.5 新データ/runes/quest rewards 等）
- 0.17 のツリーアート（`.dds.zst` テクスチャ配列 BC7/BC1）を 2D アトラス PNG へ変換するパイプラインを構築（macOS dylib は stb_image=PNG のみ対応のため、配列レイヤをデコード→アトラス再パック→tree.lua を spriteCoords 化）
- GUI 実機テストで tree 描画クラッシュ 2 件（ddsCoords 裸キー取りこぼし / `.dds.zst` 拡張子ルーティング）を特定・修正
- 既存 GUI バグ修正（gem コスト nil クラッシュ、spell tooltip 白背景）

---

- Synced upstream PathOfBuilding-PoE2 dev from Release 0.16.0 to 0.17.1 (Phase 10, 23 commits)
- Calc/data layer across 229 files (Zarokh's Revolt infinite DPS, Aggravated bleeding, Amazon crit, Trarthan Cannon crash, Rapid Casting III, 0.5 new data/runes/quest rewards, etc.)
- Built a pipeline converting 0.17 tree art (`.dds.zst` BC7/BC1 texture arrays) into 2D atlas PNGs (the macOS dylib's stb_image decodes PNG only, so array layers are decoded, repacked into an atlas, and tree.lua rewritten to spriteCoords)
- Fixed two tree-render crashes found in GUI testing (ddsCoords bare-identifier keys, `.dds.zst` extension routing)
- Fixed pre-existing GUI bugs (gem cost nil crash, spell tooltip white background)

### v0.8.0 (2026-05-30)

- 上流 PathOfBuilding-PoE2 dev を Phase 6〜9 で同期（計算エンジン・データ・0.5パッシブツリー・Compare/Loadout 機能）
- 起動3連クラッシュを解消（PassiveTreeView の GemTooltip/TradeHelpers 取込、checkUnlockConstraints/compareJewelsEqual 復元）
- 0_5 ツリーアート（GGG プレリリース由来 webp）を PNG へ変換しノード/背景の描画を修復
- webp→PNG 変換を build パイプライン化（再 sync 後の再発防止）
- repo-root の Assets/Data/TreeData 互換 symlink を復活（dylib アーカイブ機構無効時の FS フォールバック）

---

- Synced upstream PathOfBuilding-PoE2 dev across Phases 6–9 (calc engine, data, 0.5 passive tree, Compare/Loadout features)
- Fixed startup triple-crash (PassiveTreeView GemTooltip/TradeHelpers imports, restored checkUnlockConstraints/compareJewelsEqual)
- Fixed 0_5 tree art rendering by converting GGG pre-release webp assets to PNG
- Pipelined webp→PNG conversion into the build (prevents regression after re-sync)
- Restored repo-root Assets/Data/TreeData compatibility symlinks (FS fallback when the dylib archive mechanism is disabled)

### v0.7.2 (2026-05-03)

- PathOfBuilding.app の中身をリポジトリ直下に展開し、.app を build artifact 化（scripts/build-app.sh）
- dev mode は Lua ソースを symlink 配置（編集即反映）、release mode は cp + codesign + zip
- i18n 言語ファイルを言語別サブディレクトリ化（src/Locales/ja/*.lua）
- .gitignore の skills/ ルールが src/Data/Skills/ を巻き込む問題を修正、BUILD.md 新設
- PassiveTreeView クラッシュ修正（Assets/Data 互換 symlink を build-app.sh で再生成）

---

- Extracted PathOfBuilding.app contents to repo root; the .app is now a build artifact assembled by scripts/build-app.sh
- Dev mode symlinks Lua sources for instant reload; release mode does cp + codesign + zip
- Reorganized i18n locales into per-language subdirectories (src/Locales/ja/*.lua)
- Fixed .gitignore skills/ rule that swallowed src/Data/Skills/; added BUILD.md
- Fixed PassiveTreeView crash by recreating Assets/Data compatibility symlinks in build-app.sh

### v0.7.1 (2026-02-21)

- 最新PoE2ユニーク装備の翻訳漏れ修正（アイテム名9件追加）
- mod効果テンプレート12件追加（呪いスキルレベル、バラージ、クリティカルウィークネス、非チャネリングスペル等）
- Contents/Info.plistバージョン同期修正

---

- Fixed missing translations for latest PoE2 unique items (9 item names added)
- Added 12 mod stat line templates (curse skill levels, barrage, critical weakness, non-channelling spells, etc.)
- Fixed Contents/Info.plist version sync

### v0.7.0 (2026-02-21)

- パッシブツリー翻訳をi18nシステムに統合（TreeTranslations/ja.lua廃止→i18n補助ファイル一本化）
- 1911件のノード名翻訳 + 1077件の新規stat行テンプレートを追加
- 複数行stat結合ロジック・ノード名末尾空白トリム・翻訳テンプレート品質修正

---

- Integrated passive tree translations into i18n system (removed standalone TreeTranslations/ja.lua)
- Added 1911 node name translations + 1077 new stat line templates
- Multi-line stat combining logic, node name whitespace trimming, template quality fixes

### v0.6.0 (2026-02-21)

- スキルジェムツールチップの日本語翻訳を大幅強化（効果分岐ラベル約360件追加）
- gem_stat_descriptions全テンプレートを網羅チェックし、未翻訳145件を追加（statテンプレートカバレッジ100%達成）
- ツールチップの改行時にカラーコードが消失する問題を修正
- calcFunc未取得時にジェムツールチップ全体が消失する問題を修正
- デバッグログ出力削除によるパフォーマンス改善

---

- Significantly enhanced Japanese translations for skill gem tooltips (added ~360 effect branch labels)
- Exhaustive check of all gem_stat_descriptions templates, added 145 missing entries (100% stat template coverage)
- Fixed color code loss when tooltip text wraps to next line
- Fixed gem tooltip disappearing entirely when calcFunc is unavailable
- Performance improvement by removing debug file I/O from translateModLine

### v0.5.0 (2026-02-20)

- 上流 PathOfBuilding-PoE2 dev ブランチから計算エンジン残り11モジュールを同期
- CalcSections/Calcs/CalcTools/BuildDisplayStats/CalcBreakdown/BuildSiteTools: 上流版に置換
- Data.lua/Common.lua/ModTools.lua/StatDescriber.lua/BuildList.lua: 手動マージ（ローカルパッチ保持）
- CalcSections: Spirit、Deflection、Freeze Buildup、Charm、Mark等のPoE2新stat表示追加
- BuildSiteTools: poe2db.tw対応、pob2:プロトコルハンドラ対応
- getGemStatRequirement引数順変更に伴うSkillsTab/GemSelectControlの呼び出し側修正
- 日本語翻訳: CalcSections 72項目追加、アイテムMod行・ジェムstat・パッシブツリーのtranslateModLine対応
- StatDescriber: undefined floor修正、i18n stat description lookup復元

---

- Synced remaining 11 calc engine modules from upstream PathOfBuilding-PoE2 dev branch
- CalcSections/Calcs/CalcTools/BuildDisplayStats/CalcBreakdown/BuildSiteTools: wholesale replaced with upstream
- Data.lua/Common.lua/ModTools.lua/StatDescriber.lua/BuildList.lua: manual merge preserving local patches
- CalcSections: added PoE2 new stat displays (Spirit, Deflection, Freeze Buildup, Charm, Mark, etc.)
- BuildSiteTools: added poe2db.tw support, pob2: protocol handler support
- Fixed getGemStatRequirement argument order change in SkillsTab/GemSelectControl callers
- Japanese translations: 72 new CalcSections labels, translateModLine support for item mods, gem stats, passive tree
- StatDescriber: fixed undefined floor, restored i18n stat description lookup

### v0.4.0 (2026-02-20)

- 上流 PathOfBuilding-PoE2 dev ブランチから24データファイルを同期
- StatDescriptions 5ファイル: Mod説明文・スキルstat・ジェムstat・モンスターstat更新
- ModCache: Modパース結果キャッシュ更新
- Bases 6ファイル: 剣・斧・メイス・ダガー・フレイル・スタッフの新ベース追加
- Uniques: 新ユニーク・レースユニーク追加
- TimelessJewel: レギオンパッシブ・ノードマッピング更新
- その他: Spectres、Minions、SkillStatMap、Global、Gems、Misc、ModScalability、ModItemExclusive更新
- ModTools.lua: 混合キー型ソートcomparator追加（Blackened Heart等の起動クラッシュ修正）
- Data.lua: metatableガード移設、PoE2武器タイプ・クラス対応

---

- Synced 24 data files from upstream PathOfBuilding-PoE2 dev branch
- StatDescriptions (5 files): updated mod descriptions, skill stats, gem stats, monster stats
- ModCache: updated mod parse result cache
- Bases (6 files): added new sword, axe, mace, dagger, flail, staff bases
- Uniques: added new uniques and race uniques
- TimelessJewel: updated legion passives and node index mapping
- Other: updated Spectres, Minions, SkillStatMap, Global, Gems, Misc, ModScalability, ModItemExclusive
- ModTools.lua: added mixed key type sort comparator (fixes launch crash on Blackened Heart etc.)
- Data.lua: relocated metatable guards, PoE2 weapon type and class support

### v0.3.0 (2026-02-19)

- 上流 PathOfBuilding-PoE2 dev ブランチから計算エンジンを同期（161コミット分のPoE2対応改善）
- CalcOffence: Firestorm/RoA等のDPS計算、ダメージ再帰構造を更新
- CalcDefence: PoE2のヒットチャンス/アーマー計算式、Deflection対応
- CalcPerform: Spirit計算、mergeKeystones対応
- CalcSetup: PoE2 characterConstants、statSets構造対応
- CalcActiveSkill: statSet構造、baseMods対応
- ModParser: PoE2 Conquerors（Vorana等）、Mod解析改善
- ItemTools: formatValue復活、PoE2 influence対応
- CalcTriggers: Unleashable→CanRapidFire リネーム
- CalcMirages: General's Cry改善
- Data.lua: PoE2対応の定数・テーブル追加（DeflectEffect、buildupTypes、ailmentDamageTypes等）
- ソケットグループの日本語表示ラベル修正

---

- Synced calculation engine from upstream PathOfBuilding-PoE2 dev branch (161 commits of PoE2 improvements)
- CalcOffence: Firestorm/RoA DPS calculations, damage recursive structure update
- CalcDefence: PoE2 hit chance/armour formulas, Deflection support
- CalcPerform: Spirit calculation, mergeKeystones support
- CalcSetup: PoE2 characterConstants, statSets structure support
- CalcActiveSkill: statSet structure, baseMods support
- ModParser: PoE2 Conquerors (Vorana etc), mod parsing improvements
- ItemTools: formatValue restoration, PoE2 influence support
- CalcTriggers: Unleashable→CanRapidFire rename
- CalcMirages: General's Cry improvements
- Data.lua: Added PoE2 constants and tables (DeflectEffect, buildupTypes, ailmentDamageTypes, etc.)
- Fixed Japanese display labels for socket groups

### v0.2.2 (2026-02-19)

- SGPAKアーカイブからのアセット読み込みシステムを追加（ディスク上の個別ファイルの代わりにアーカイブを使用）
- アーカイブのシャットダウン時クリーンアップ（ハンドルリーク防止）
- FFI nullポインタチェックの強化
- アーカイブ読み込み失敗時の警告ログ追加（サイレント失敗の防止）
- 未使用のMemory Budget API宣言を削除
- コード署名ディレクトリの.gitignore追加

---

- Added SGPAK archive loading system for bundled assets (loads from archives instead of loose files on disk)
- Archive cleanup on shutdown (prevents handle leaks)
- Improved FFI null pointer checks for robustness
- Added warning logs on archive load failure (prevents silent failures)
- Removed unused Memory Budget API declarations
- Added _CodeSignature directory to .gitignore

### v0.2.1 (2026-02-18)

- OAuth PKCE認証の暗号強度を改善（math.random → /dev/urandom、256bit エントロピー）
- TradeQuery通貨ファイルのパストラバーサル脆弱性を修正
- 外部ビルドリストのascendancy名によるパストラバーサルを修正
- ファイルパス検証の改行文字バイパスを修正
- base64urlパディング処理の修正
- io.open nilガード追加（通貨ファイル書き込み時のクラッシュ防止）

---

- Improved OAuth PKCE cryptographic strength (math.random → /dev/urandom, 256-bit entropy)
- Fixed path traversal vulnerability in TradeQuery currency file paths
- Fixed path traversal via ascendancy names from external build lists
- Fixed newline bypass in file path validation
- Fixed base64url padding strip for double-padded output
- Added io.open nil guard to prevent crash on currency file write failure

### v0.2.0 (2026-02-17)

- 日本語ローカライゼーション対応（UI全タブ、パッシブツリー、アイテム、スキル、Mod）
- パッシブツリーノード名 589件の日本語翻訳
- ユニークアイテム名・フレーバーテキスト 374件の日本語翻訳
- ジェム説明文・Mod統計行 3,298件の日本語翻訳
- SubScriptライフサイクル安全性の向上（コールバッククラッシュ防止）
- 大規模テーブル走査のyield改善（フレームスタッター軽減）
- ImageHandle安全性の向上（ダングリングポインタ修正）
- Bustedユニットテスト基盤（71テスト）+ GitHub Actions CI
- ビジュアルリグレッションテスト基盤

---

- Japanese localization (all UI tabs, passive tree, items, skills, mods)
- 589 passive tree node name translations
- 374 unique item name and flavour text translations
- 3,298 gem description and mod stat line translations
- Improved SubScript lifecycle safety (prevents callback crashes)
- Yield improvement for large table iteration (reduces frame stutter)
- ImageHandle safety improvements (dangling pointer fix)
- Busted unit test infrastructure (71 tests) + GitHub Actions CI
- Visual regression test infrastructure

### v0.1.2 (2026-02-11)

- ConfigOptionsをPoE2上流版に差し替え（Quest Rewards追加、Bandit/Pantheon削除）
- Warningsポップアップの表示順序修正（他のウィジェットの上に表示）
- 旧セーブデータ互換性のためのnil安全性修正
- Replaced ConfigOptions with PoE2 upstream (added Quest Rewards, removed Bandit/Pantheon)
- Fixed Warnings popup z-order (now renders above other widgets)
- Added nil-safety fixes for legacy save data compatibility

### v0.1.1 (2026-02-11)

- ビルドのセーブ/ロード機能を有効化（macOSパス設定修正）
- Save/Load builds now works (fixed macOS path settings)

### v0.1.0 (2026-02-11)

初回リリース / Initial release

- macOS ネイティブ動作（Metal）
- パッシブツリーの表示・ノード割り当て・ステータス反映
- ビルド画面の全7タブ（Tree, Skills, Items, Calcs, Config, Notes, Import/Export）
- PoB リンクからのビルドインポート
- リアルタイムステータス再計算
- ツールチップ表示（アイテム・ノード・スキル）
- PoE2 武器タイプ対応（Spear, Flail, Crossbow, Talisman）

---

- Native macOS support (Metal)
- Passive tree display, node allocation, and stat reflection
- All 7 build tabs (Tree, Skills, Items, Calcs, Config, Notes, Import/Export)
- Build import via PoB links
- Real-time stat recalculation
- Tooltips for items, nodes, and skills
- PoE2 weapon types supported (Spear, Flail, Crossbow, Talisman)

---

## このプロジェクトについて / About This Project

このプロジェクトはコーディング知識が一切ない作者が、Claude Code や Codex などの AI ツールを使い、バイブコーディングのみで移植作業を行いました。

This project was ported entirely through vibe coding by an author with zero coding knowledge, using AI tools such as Claude Code and Codex.

---

## License

This project is based on [Path of Building Community](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2) and follows its licensing terms.

非公式のファンメイド移植で、Grinding Gear Games とは無関係です。Path of Exile は Grinding Gear Games の商標です。

This is an unofficial fan-made port and is not affiliated with Grinding Gear Games. Path of Exile is a trademark of Grinding Gear Games.
