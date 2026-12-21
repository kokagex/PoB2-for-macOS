# 上流同期ステータス / Upstream Sync Status

上流: `PathOfBuildingCommunity/PathOfBuilding-PoE2` `dev` ブランチ
ローカル: `kokagex/PoB2-for-macOS` `main` ブランチ
最終同期: 2026-12-12 (Phase 16, 上流 commit `9a094f808` / dev = Release 0.25.0)

---

## 同期済み / Synced

### ✅ Phase 1 — v0.3.0 (2026-02-19): 計算エンジン9ファイル

| ファイル | 差分行数 | 内容 |
|---|---|---|
| `src/Modules/CalcOffence.lua` | 3,399 | DPS計算（Firestorm/RoA等） |
| `src/Modules/CalcDefence.lua` | 1,579 | 防御計算（Deflection、アーマー） |
| `src/Modules/CalcPerform.lua` | 1,566 | Spirit計算、mergeKeystones |
| `src/Modules/CalcSetup.lua` | 873 | characterConstants、statSets |
| `src/Modules/CalcActiveSkill.lua` | 439 | statSet構造、baseMods |
| `src/Modules/ModParser.lua` | 4,191 | Conquerors（Vorana等）、Mod解析 |
| `src/Modules/ItemTools.lua` | 351 | formatValue、PoE2 influence |
| `src/Modules/CalcTriggers.lua` | 190 | CanRapidFire |
| `src/Modules/CalcMirages.lua` | 72 | General's Cry |

互換性修正（ローカル追加）:
- `Data.lua`: statMap初期化、data.misc同期、buildupTypes、defaultAilmentDamageTypes、modScalability、additionalGrantedEffects
- `CalcActiveSkill.lua`: skillFlags後方互換性（Build.lua向け）
- `CalcSetup.lua`: i18n翻訳復元、srcInstance追加
- `SkillsTab.lua`: displaySkillList nilガード
- `Build.lua`: displaySkillList nilガード6箇所

### ✅ Phase 2 — v0.4.0 (2026-02-20): データファイル24ファイル

#### 自動生成系データ

| ファイル | 差分行数 | 内容 |
|---|---|---|
| `src/Data/StatDescriptions/stat_descriptions.lua` | 334,518 | Mod説明文マッピング |
| `src/Data/StatDescriptions/skill_stat_descriptions.lua` | 62,845 | スキルstat説明文 |
| `src/Data/StatDescriptions/gem_stat_descriptions.lua` | 21,477 | ジェムstat説明文 |
| `src/Data/StatDescriptions/active_skill_gem_stat_descriptions.lua` | 4,865 | アクティブジェム説明文 |
| `src/Data/StatDescriptions/monster_stat_descriptions.lua` | 95 | モンスターstat説明文 |
| `src/Data/ModCache.lua` | 15,865 | Modパース結果キャッシュ |

#### ゲームデータ

| ファイル | 差分行数 | 内容 |
|---|---|---|
| `src/Data/Uniques/Special/New.lua` | 315 | 新ユニークアイテム |
| `src/Data/Bases/sword.lua` | 212 | 剣ベース |
| `src/Data/Bases/axe.lua` | 196 | 斧ベース |
| `src/Data/Spectres.lua` | 164 | スペクターデータ |
| `src/Data/Bases/mace.lua` | 106 | メイスベース |
| `src/Data/Uniques/Special/race.lua` | 128 | レースユニーク（新規） |
| `src/Data/Bases/flail.lua` | 73 | フレイルベース（新規） |
| `src/Data/Bases/dagger.lua` | 72 | ダガーベース（新規） |
| `src/Data/ModScalability.lua` | 42 | Modスケーラビリティ |
| `src/Data/Minions.lua` | 13 | ミニオンデータ |
| `src/Data/SkillStatMap.lua` | 11 | スキルstatマッピング |
| `src/Data/Bases/staff.lua` | 9 | スタッフベース |
| `src/Data/Misc.lua` | 4 | 雑定数 |
| `src/Data/ModItemExclusive.lua` | 2 | アイテム専用Mod |
| `src/Data/Gems.lua` | 2 | ジェムデータ |
| `src/Data/Global.lua` | 1 | グローバル定数 |

#### TimelessJewel データ

| ファイル | 差分行数 | 内容 |
|---|---|---|
| `src/Data/TimelessJewelData/LegionPassives.lua` | 4,626 | レギオンパッシブ |
| `src/Data/TimelessJewelData/NodeIndexMapping.lua` | 3,478 | ノードマッピング |

互換性修正（ローカル追加）:
- `Data.lua`: metatableガードをMisc.luaから移設、weaponTypeInfoレガシーエイリアス保持、unarmedWeaponData PoE2クラス対応
- `ModTools.lua`: formatTag/formatValueの混合キー型ソートcomparator追加（上流はformatValueのみ。formatTagへの追加はローカル独自の防御的措置）

---

### ✅ Phase 3 — v0.5.0 (2026-02-20): 計算エンジン残りモジュール11ファイル

丸ごと置換（6）:

| ファイル | 内容 |
|---|---|
| `src/Modules/CalcSections.lua` | Calcsタブ表示セクション定義 |
| `src/Modules/Calcs.lua` | 計算エンジンメインループ |
| `src/Modules/CalcTools.lua` | 計算ユーティリティ関数 |
| `src/Modules/BuildDisplayStats.lua` | ステータス表示定義 |
| `src/Modules/CalcBreakdown.lua` | 計算内訳 |
| `src/Modules/BuildSiteTools.lua` | ビルドサイト連携 |

手動マージ（5）:

| ファイル | ローカル保持 |
|---|---|
| `src/Modules/Data.lua` | metatableガード、weaponTypeエイリアス、rebuildItemListLabels、removedSupports |
| `src/Modules/Common.lua` | UTF-8バリデータ、nilガード2箇所 |
| `src/Modules/ModTools.lua` | formatTag混合キー型sort comparator |
| `src/Modules/StatDescriber.lua` | i18n stat翻訳lookup、io.openパス修正 |
| `src/Modules/BuildList.lua` | screenScale、i18n.t()、textInputActiveガード |

呼び出し側修正:
- `SkillsTab.lua`, `GemSelectControl.lua`: getGemStatRequirement引数順 `(level, multi, isSupport)`

i18n翻訳追加:
- `ItemTools.lua`: formatModLineにtranslateModLine適用
- `GemSelectControl.lua`: ジェムstat行にtranslateModLineフォールバック
- `PassiveTreeView.lua`: ツリーノードstat行にtranslateModLineフォールバック

---

### ✅ Phase 4 — v0.5.1 (2026-02-21): UI Classes cherry-pick + 確認

66ファイル調査の結果、大半はローカルPoE2カスタマイズ済みでsync不要。
upstreamの有用な変更のみcherry-pick。

#### cherry-pick実施

| ファイル | 変更内容 |
|---|---|
| `src/Classes/CalcBreakdownControl.lua` | damageTypes `Gain`カラム追加 |
| `src/Classes/TreeTab.lua` | FindTimelessJewelボタン再有効化、treeSubType汎用化、versionSelect幅修正 |
| `src/Classes/ModStore.lua` | `replace`パラメータ、`noFloor`/`limitStat`タグ、`Graft`除外、`nameCond` |

#### 確認済み — sync不要

| ファイル | 差分行数 | 理由 |
|---|---|---|
| `src/Classes/CalcsTab.lua` | 134 | ローカルが既にStatSet/BeastLibrary/MinionStatSet等を実装済み |
| `src/Classes/PassiveTreeView.lua` | 2,221 | ローカルPoE2描画+Metal対応。showStatDifferences=false は意図的（MINIMAL mode safety） |
| `src/Classes/GemSelectControl.lua` | 694 | ローカルi18nジェムツールチップ、SyncSelection の表示名照合、サポートの欄にアクティブジェムを出さない絞りこみ (AcceptsActiveGem)。欄に入っている legacy のジェムは、legacy を隠していても一覧に残す (閉じたときに消えないように)。reservationMapは将来検討 |
| `src/Classes/Tooltip.lua` | 417 | ローカルCJKフォント+Metal deferred描画。upstream追加はOil recipe（PoE1） |
| `src/Classes/PassiveTree.lua` | 1,240 | ローカルPoE2専用書き換え済み |
| `src/Classes/ItemsTab.lua` | 3,017 | ローカルPoE2アイテム対応済み |
| `src/Classes/PassiveSpec.lua` | 1,205 | ローカルPoE2パッシブ仕様済み |
| `src/Classes/Item.lua` | 1,135 | ローカルPoE2アイテムクラス済み |
| `src/Classes/ImportTab.lua` | 1,099 | ローカルPoE2インポート対応済み |
| `src/Classes/TradeQueryGenerator.lua` | 1,077 | ローカルPoE2 API対応済み |
| `src/Classes/SkillsTab.lua` | 816 | ローカルi18n+PoE2スキル対応済み |
| `src/Classes/TradeQueryRateLimiter.lua` | 486 | ローカルPoE2 API対応済み |
| `src/Classes/TradeQueryRequests.lua` | 426 | ローカルPoE2 API対応済み |
| `src/Classes/TradeQuery.lua` | 297 | ローカルPoE2 API対応済み |
| `src/Classes/ConfigTab.lua` | 262 | ローカルi18n+PoE2設定対応済み |
| `src/Classes/DropDownControl.lua` | 182 | ローカルmacOSカスタマイズ（screenScale, textInputActive, 開いたときの検索の IME） |
| `src/Classes/EditControl.lua` | 157 | ローカルmacOSカスタマイズ（IME の変換中の字と候補の窓の位置、弾かれる全角英数の半角化、日本語の貼り付け、textInputActive） |
| `src/Classes/PartyTab.lua` | 140 | ローカルi18n対応済み |
| `src/Classes/ItemSlotControl.lua` | 138 | ローカルi18n対応済み |
| `src/Classes/ItemDBControl.lua` | 127 | ローカルi18n対応済み |
| `src/Classes/NotableDBControl.lua` | 113 | ローカルi18n対応済み |
| `src/Classes/MinionListControl.lua` | 108 | ローカルi18n対応済み |
| `src/Classes/MinionSearchListControl.lua` | 98 | ローカルi18n対応済み |
| `src/Classes/ControlHost.lua` | 97 | ローカルmacOSカスタマイズ |
| `src/Classes/ItemListControl.lua` | 93 | ローカルi18n対応済み |
| `src/Classes/PoEAPI.lua` | LOCAL_ONLY | macOS OAuth専用（upstream非対応） |
| `src/Modules/BuriedBladeRate.lua` | LOCAL_ONLY | 埋もれた刃の当たる速さ (Charged Blades は `blade_pillar_beam_frequency_ms` / 刃の数、Eruption は Duration / 刃の数)。外すときはこのファイルと `CalcOffence.lua` の `buriedBladeRate` の 2 行と `test/headless/test_buried_blade_rate.lua` を消す。上流の取りこみで CalcOffence を 3-way するときは 2 行を残す |
| `src/Modules/EviscerateKills.lua` | LOCAL_ONLY | イヴィセレートの倒した敵で増える Strike の数と、フレンジー 0 個では使えない扱い。チャージで増える数は上流 3d1307f50 (#2822) の `act_str.lua` の Eviscerate の block を先取りしたもの。外すときはこのファイルと `CalcOffence.lua` の `eviscerateKills` の 2 行と ConfigOptions の Eviscerate の 4 行 (見出しと欄 3 つ) と `Locales/ja.lua` の `multiplierEviscerate*` の 3 キーと `test/headless/test_eviscerate_strikes.lua` を消す。上流が倒した敵の分を入れたら、二重に数えるので外す。上流の取りこみで CalcOffence を 3-way するときは 2 行を残す |
| `src/Modules/SelectedStatSet.lua` | LOCAL_ONLY | 選んでいる stat set と、その constantStats を読む補助。`BuriedBladeRate.lua` と `EviscerateKills.lua` が使う。2 つとも外すときに消す |
| `src/Modules/ModParser.lua` の `^skills that have consumed an? (%a+) charge ` と `src/Data/ModCache.lua` の "Skills that have consumed a Frenzy Charge Gain 15% of Damage as Extra Lightning/Cold/Fire Damage" の 3 行 | LOCAL_ONLY | パッシブ Viridi's Will / Lunaris' Despair / Solaris' Wrath の追加ダメージを、フレンジーを使う技にだけ付ける。ModCache は上流のまま置き直すと 3 行が nil に戻り、ModParser の 1 行が残っていても読まれないので、取りこみのあとに 2 つ一緒に戻して `test/headless/test_consumed_charge_gain.lua` を回す。上流がこの文を読むようになったら 2 つとも外す |
| `src/Modules/QuestRewardRepair.lua` | LOCAL_ONLY | 1.0 の API がクエスト報酬を `quest_stats` でなく `hashes` で返すので、上流で取り込んだビルドは報酬が全部 false になる (上流 #2835)。倒したボスの数があるのに報酬が全部 false のビルドだけ、レベルで取れる報酬を戻す。上流が直し、壊れたコードが出回らなくなったら、このファイルと `ConfigTab.lua` の `repairQuestRewards` の 2 行と `test/headless/test_quest_reward_repair.lua` を消す |
| `src/Modules/RemovedGems.lua` | LOCAL_ONLY | 1.0 で手に入らなくなったサポート 72 個 (poe2db の更新ノート 0.2〜1.0.0 で「Can no longer be obtained」などと書かれた物と、更新ノートに無く `Data/Gems.lua` の `Tier = 0` で poe2db に Lineage の印も落とす敵も Runeshape も無い物) に `legacy` を付け、ジェムを選ぶ一覧から外す。上流の `Export/Skills/*.txt` は手で `legacy = true` を付けており、この 72 個にはまだ無い。外すときはこのファイルと `Modules/Data.lua` の `data.removedSupports` の 1 行と `test/headless/test_support_slot_gem_list.lua` の末尾の `removedNames` を作る輪から「come back with legacy gems shown」までの確かめを消す。上流が 72 個に `legacy` を付けたら外す |
| 小差分22ファイル（diff < 50行） | — | ローカルi18n/macOSカスタマイズのみ |
| 同一23ファイル（diff = 0） | — | 変更なし |

将来検討:
- `GemSelectControl.lua`: reservationMap（PoE2リザベーション表示）をi18nツールチップに統合

---

### ✅ Phase 5 — (2026-03-17): upstream/dev 6ebe367 まで同期

上流 `75f06dc..6ebe367` の差分は**1コミット・1ファイルのみ**:

| ファイル | 変更内容 |
|---|---|
| `src/Classes/TradeQueryGenerator.lua` | modWeightsソート改善: meanStatDiff同値時にabs(weight)でタイブレイク、重複ソート削除 (#1779) |

Data/, Modules/ の変更なし。翻訳辞書更新不要。

---

### ✅ Phase 6 — (2026-05-03): upstream/dev 31dabfaa1 まで同期

上流 `6ebe367..31dabfaa1` の 18 commits / 25 files / +241/-122 行を機能別に取り込み。
worktree `.worktrees/upstream-sync-phase6` (branch `sync/upstream-phase6`) で 4 commit に分割。

#### Modules (commit `2f25905`)

| ファイル | 変更内容 |
|---|---|
| `src/Modules/CalcDefence.lua` | pob1-port: negative eHP / NaN Max hit fix (#1799) |
| `src/Modules/CalcOffence.lua` | pob1-port: skill repeat 計算修正 + trap/mine 二重カウント fix (#1791) |
| `src/Modules/BuildSiteTools.lua` | URL spoofing fix: `matchURL` に `^https:/` 強制 (#1792, security) |
| `src/Modules/CalcSetup.lua` | alternate quality 廃止: `qualityId` 参照削除 (#1794) |
| `src/Modules/ModParser.lua` | `magnitude of ailments` mod 追加 (#1793) + Molten One's Gift fix (#1803) + Duelist mod 移設 |

ローカル衝突: BuildSiteTools.lua と CalcSetup.lua は変更箇所が離れていて自動マージ可。ModParser.lua はローカル変更ゼロで完全 fast-forward。

#### Data (commit `e792a38`) — 完全 fast-forward (ローカル変更ゼロ)

| ファイル | 変更内容 |
|---|---|
| `src/Data/StatDescriptions/stat_descriptions.lua` | `canonical_stat` / `canonical_line` キー順序入れ替えのメタ変更のみ (`desc.text` 本文変更なし → `ja_stat_descriptions.lua` 追従不要) |
| `src/Data/ModCache.lua` | 自動再生成 |
| `src/Data/SkillStatMap.lua` | mod マッピング追加 6 行 |
| `src/Data/Uniques/body.lua` | Keeper of the Arc legacy mod 修正 (#1784) |
| `src/Data/Uniques/{helmet,jewel,amulet}.lua` | variant text ordering fix: The Adorned, Yoke of Suffering 等 (#1783) |

#### Classes (commit `7063014`)

| ファイル | 変更内容 |
|---|---|
| `src/Classes/Tooltip.lua` | spell-checker directives 追加のみ (#1771) |
| `src/Classes/SkillsTab.lua` | `alternateGemQualityList` 削除 (#1794) — ローカル i18n 化リストは温存、未使用関数のみ削除 |
| `src/Classes/GemSelectControl.lua` | `GetQualityType` メソッド削除 + `UpdateGem` 引数調整 (#1794) |
| `src/Classes/ImportTab.lua` | Remember league for imported characters (#1795) — `lastLeague` の Save/Load + `DownloadCharacterList` 復元ロジック |

3-way merge: SkillsTab.lua のみ衝突、ローカル i18n を維持しつつ alternate quality 関連のみ削除で手動解決。

#### その他 (commit `14df3f0`)

| ファイル | 変更内容 |
|---|---|
| `src/HeadlessWrapper.lua` | `GetVirtualScreenSize` stub 追加 (#1789) |
| `src/UpdateCheck.lua` | 絶対パス対応 (PoB1 PR #9777 移植 #1802) |

#### スキップ判定 (Phase 6 で取り込まないファイル)

| ファイル | 理由 |
|---|---|
| `CONTRIBUTING.md` | ローカル独自化 372 行差、上流 doc 変更 (spell-checker directives 追加) は取り込み価値低 |
| `src/Export/*` (6 ファイル) | ローカル PoE2 export 大幅改造、上流変更との 3-way merge は影響範囲不明 → 別 sprint で扱う |

#### 検証

- 全 18 ファイル LuaJIT syntax check PASS (`luajit -bl <file> /dev/null`)
- busted 単体テスト: 環境に未インストールのため未実施 (要 `luarocks install busted` for LuaJIT)
- `scripts/build-app.sh --dev` 起動確認: ユーザー側で実施推奨

---

### ✅ Phase 7 — (2026-05-23): upstream/dev f0ed15fd4 まで同期

上流 `31dabfaa1..f0ed15fd4` の 64 commits / 84 files / +17890/-8628 行の差分。
worktree `.worktrees/upstream-sync-phase7` (branch `sync/upstream-phase7`) で 3 commit に分割。
**Build comparison tab (#1830, 30 files / +14998/-7838) は Phase 8 へ分離**。

#### Modules (commit `493ddf38d`) — 10 files

| ファイル | 内容 |
|---|---|
| `src/Modules/BuildSiteTools.lua` | 末尾改行修正 (fast-forward) |
| `src/Modules/CalcDefence.lua` | バグ修正各種 (fast-forward, ローカル変更ゼロ) |
| `src/Modules/CalcOffence.lua` | バグ修正各種 (fast-forward, ローカル変更ゼロ) |
| `src/Modules/CalcPerform.lua` | バグ修正各種 (fast-forward, ローカル変更ゼロ) |
| `src/Modules/ConfigOptions.lua` | 設定追加 (fast-forward, ローカル変更ゼロ) |
| `src/Modules/ModParser.lua` | 大量 unique mod 追加 (fast-forward, ローカル変更ゼロ) |
| `src/Modules/CalcActiveSkill.lua` | 上流変更 + `skillFlags` 後方互換性パッチ温存 |
| `src/Modules/ItemTools.lua` | 上流変更 + `i18n.translateModLine` パッチ温存 |
| `src/Modules/CalcSections.lua` | 上流変更 + `MindOverMatter` modName table 構文修正温存 (Physical/Cold/Fire 3 箇所) |
| `src/Modules/CalcSetup.lua` | 上流変更 + `gemName` i18n.t() 翻訳 / `srcInstance` 追加パッチ温存 |

#### Data (commit `a71cc5df1`) — 10 files (全 fast-forward)

| ファイル | 主な変更 |
|---|---|
| `src/Data/Gems.lua` | Eternal Mark Support export (#1858) |
| `src/Data/ModCache.lua` | 自動再生成 |
| `src/Data/SkillStatMap.lua` | Flame Breath attack rate fix (#1912), Zarokh's Revolt (#1811), Inhibitor consumed charge fix |
| `src/Data/Skills/act_dex.lua` | バグ修正各種 |
| `src/Data/Skills/act_int.lua` | Dark Effigy DPS scaling (#1939), Palm skills Quarterstaff fix (#1903), Temporal Chains support (#1812) |
| `src/Data/Skills/act_str.lua` | バグ修正各種 |
| `src/Data/Skills/other.lua` | バグ修正各種 |
| `src/Data/Skills/sup_dex.lua` | バグ修正各種 |
| `src/Data/Skills/sup_int.lua` | Dark Effigy DPS scaling (#1939), Zarokh's Revolt (#1811), Glacial Cascade Final Burst (#1815) |
| `src/Data/Skills/sup_str.lua` | Stomping Ground / Ferocious Roar Talisman fix (#1901), Lineage supports (#1828), Corrupting Cry fix (#1831) |

#### Classes (commit `8722c9a38`) — 9 files

3-way merge は `git apply --3way` 方式で実施 (`git merge-file -p` は unrelated histories で silent に theirs を採用する罠あり)。i18n.t() / macOS カスタマイズ全て温存確認。

| ファイル | 主な変更 |
|---|---|
| `src/Classes/PowerReportListControl.lua` | PoB1 PR #9823 取り込み (#1834) — local 変更ゼロ |
| `src/Classes/Item.lua` | Charm quality (#1940), Adnonia's Ego crash (#1936), pasted runes (#1877) |
| `src/Classes/ConfigTab.lua` | Show All Configurations filter (#1892), Corrupted Blood (#1831) |
| `src/Classes/EditControl.lua` | fractional full DPS (#1916) |
| `src/Classes/ItemDBControl.lua` | damage taken sort fix (#1889) |
| `src/Classes/PartyTab.lua` | party member stat decimal parsing (#1872) |
| `src/Classes/TreeTab.lua` | PoB1 PR #9823 (#1834) |
| `src/Classes/CalcBreakdownControl.lua` | Commanding Rage / Expendable Army (#1846) |
| `src/Classes/ModStore.lua` | 手動マージ: `getActor` ヘルパー追加 (上流必須) + `noFloor`/`scalar` 統合 + `replace`/`limitStat` パッチ温存 (Commanding Rage #1846, Deadeye Thrilling Chase #1860) |

#### Phase 8 へ分離 (大型 / 高衝突)

**Build comparison tab (#1830) — 30 files / +14998/-7838**:
- Modules: Build.lua, Main.lua, BuildList.lua, BuildListHelpers.lua, CalcFormat.lua, Data.lua
- Classes 新規: Compare{BuySimilar, CalcsHelpers, Entry, PowerReportListControl, Tab, TradeHelpers}.lua
- Classes 既存改造: CalcSectionControl, ControlHost, ImportTab, ItemsTab, PassiveMasteryControl, PassiveTreeView, TradeQueryGenerator, TradeQueryHelpers
- Data: ModCharm, ModCorrupted, ModFlask, ModIncursionLimb, ModItem, ModItemExclusive, ModJewel, ModVeiled, Global

理由: Build.lua/Main.lua のローカル独自カスタマイズ +515/+198 行との 3-way merge 衝突リスク、i18n 対応コスト、新 Tab 機能の macOS UI 適合性検証が独立 sprint 必要。

**高衝突 3 files**:
| ファイル | 上流 PR |
|---|---|
| `src/Classes/PassiveSpec.lua` | #1904 weapon set + node color, #1925 crash on old builds |
| `src/Classes/PoEAPI.lua` | #1922 OAuth error surfacing |
| `src/Classes/SkillsTab.lua` | #1916 fractional DPS, #1883 item-granted skill socket limit |

`git apply --3way` で conflict 残存。ローカル独自カスタマイズが大きく、Phase 8 で個別 cherry-pick を慎重に検討。

#### スキップ判定 (Phase 7 で取り込まないファイル)

| ファイル | 理由 |
|---|---|
| `CONTRIBUTING.md` | Phase 6 と同じく上流 doc 変更は取り込み価値低 |
| `src/Export/*` (10 ファイル) | Phase 6 と同じく別 sprint で扱う |
| `spec/*` (10 ファイル) | ローカルに `spec/` ディレクトリ自体なし (test/unit/ 構造) |
| `.busted`, `.github/workflows/test.yml` | ローカル独自完全カスタマイズ (luajit + test/unit/) と構造ずれ |

#### 検証

- 全 29 ファイル LuaJIT syntax check PASS (`luajit -bl <file> /dev/null`)
- i18n.t() / macOS カスタマイズ温存確認 (HEAD 出現数と一致):
  - ConfigTab=10, EditControl=0, ItemDBControl=10, PartyTab=24, TreeTab=1
- busted 単体テスト: 環境に未インストールのため未実施
- `scripts/build-app.sh --dev` 起動確認: ユーザー側で実施推奨

---

### ✅ Phase 8 — (2026-05-23): Compare Tab (#1830) + 高衝突 3 files

Phase 7 で分離していた **Compare Tab + PassiveSpec/PoEAPI/SkillsTab** を取り込み。
来週予定の大型アップデート前に upstream 追従するためユーザー指示で実施。
worktree `.worktrees/upstream-sync-phase8` (branch `sync/upstream-phase8`) で 2 commit に分割。

#### Phase 8a Compare Tab (commit `3f2ed6ad6`) — 28 files

**git apply --3way** + 手動マージで ローカル独自パッチ温存。
**`git merge-file -p` は unrelated histories で silent theirs 採用バグあり、`git apply --3way` 必須**。

新規 NEW 9 files (上流から checkout):
| ファイル | 内容 |
|---|---|
| `src/Modules/BuildListHelpers.lua` | buildSortDropList を Compare Tab と共有 |
| `src/Modules/CalcFormat.lua` | `formatCalcStr` グローバル関数 (Compare Tab で共通利用) |
| `src/Classes/Compare{BuySimilar, CalcsHelpers, Entry, PowerReportListControl, Tab, TradeHelpers}.lua` | Compare Tab 本体 6 files |
| `src/Classes/TradeQueryHelpers.lua` | `GetTradeCategory()` 関数化 |

CLEAN fast-forward 11 files (ローカル変更ゼロ):
| ファイル | 内容 |
|---|---|
| `src/Classes/PassiveMasteryControl.lua` | Mastery node 拡張 |
| `src/Modules/Data.lua`, `src/Classes/ControlHost.lua` | clean --3way apply |
| `src/Data/{Global, ModCharm, ModCorrupted, ModFlask, ModIncursionLimb, ModItem, ModItemExclusive, ModJewel, ModVeiled}.lua` | 大量 Mod データ更新 (+14000 行) |

手動マージ 8 files:
| ファイル | 統合内容 |
|---|---|
| `src/Modules/BuildList.lua` | BuildListHelpers shared list + i18n.t() label 上書き再適用 |
| `src/Modules/Main.lua` | isJapanese レイアウト + popupWidth ベース統合 + migrateAugments checkbox 取り込み |
| `src/Modules/Build.lua` | 7 conflicts 統合: save/saveAs ボタン (i18n) + buildName.x/y 動的 + secondaryAscendDrop (PoE2 alternate ascendancy) + Spec nil-safety + alternate_ascendancies sorting + statSet.skillFlags 経路 + Spectre/Companion 分岐 + buildNameConditional layout |
| `src/Classes/CalcSectionControl.lua` | displayLabel (i18n) + formatCalcStr (上流 global) 統合 |
| `src/Classes/ImportTab.lua` | ours (同期 OAuth) 維持 — ローカル PoEAPI と互換性確保 |
| `src/Classes/ItemsTab.lua` | clean apply + addCompareForSlot 関数の i18n.t() 化 |
| `src/Classes/TradeQueryGenerator.lua` | theirs 採用 (大量 elseif → tradeHelpers.GetTradeCategory 関数化) |

#### Phase 8b 高衝突 3 files (commit `fee57c35e`) — 2 files (PoEAPI は実質スキップ)

| ファイル | 内容 |
|---|---|
| `src/Classes/PassiveSpec.lua` | weapon set alloc + node color (#1904), crash on old builds (#1925), pathRoot + CanPathThroughAllocMode 取り込み (path 関数結果使用に統一)、PRJ-003 pathDist nil-safety + MINIMAL_PASSIVE_TEST (12 件) 温存 |
| `src/Classes/SkillsTab.lua` | fractional DPS (#1916), item-granted skill socket limit (#1883)、i18n.t (71 件) 温存 |
| `src/Classes/PoEAPI.lua` | 上流の LaunchSubScript 方式 OAuth は不採用 (ローカル macOS BeginAuth/secure_random_bytes/LaunchServer.lua dofile 実装と互換性なし)。v0.21.2 から `FetchAuthToken(callback)` の callback だけ受け、`main:OnFrame` が `PollAuth` を回して呼ぶ (ImportTab と TradeQuery が共用) |

#### Phase 9 へ分離

| ファイル | 理由 |
|---|---|
| `src/Classes/PassiveTreeView.lua` | 描画ループ構造が完全に異なる: ローカル Metal/MINIMAL_PASSIVE_TEST + secondaryAscendNameMap + calcsTab nil-safety + Phase 1 描画書き換え と 上流 compareSpec hover + allocMode + jewel art が同領域で根本的衝突。compareSpec ツリー比較は機能しないが Compare Tab 本体 (テキスト比較) は動作 |

#### スキップ判定 (Phase 8 で取り込まないファイル)

Phase 7 と同じ。

#### 検証

- 全 30 files (Phase 8a 28 + Phase 8b 2) LuaJIT syntax check PASS
- ローカル独自パッチ温存確認 (HEAD 出現数と一致):
  - isJapanese=4, fontScale=7, deferTooltips=8, MINIMAL_PASSIVE_TEST=14 (PassiveTreeView 温存分含む)
  - PassiveSpec MINIMAL_PASSIVE_TEST=12, PoEAPI BeginAuth/secure_random_bytes=5, SkillsTab i18n.t=71
- busted 単体テスト: 環境に未インストールのため未実施
- `scripts/build-app.sh --dev` 起動確認: ユーザー側で実施推奨

#### i18n 新 UI 文字列の後追い (Phase 8 後の別 sprint)

Compare Tab + 新 UI 機能で英語ラベルが追加された。`ja.lua` への翻訳キー追加が必要:
- `migrateAugments` checkbox (Main.lua "Copy augments onto display item:")
- `Anoint 2/3/4` ボタン (ItemsTab.lua)
- "Auto"/"Manual" levelScaling button (Build.lua の英語ラベル温存)
- "Import/Export Build" (Build.lua)
- `gemNameHeader` 系 (SkillsTab i18n.t は温存済、新 UI のみ)
- Compare Tab 本体 UI ラベル

`MEMORY.md` の翻訳ワークフロー: grep で全使用箇所洗い出し → ja.lua/en.lua にキー追加 → label を i18n.t() に巻き直し。

---

### ✅ Phase 9 — v0.8.0 (2026-05-30): upstream/dev `9c2bf0316` (Release 0.16.0) まで同期

上流 `f0ed15fd4..9c2bf0316` を取り込み。0.5 ツリー大型更新。
worktree `.worktrees/upstream-sync-phase9` で分割 commit、main へ merge 済 (release v0.8.0)。

主な取り込み:
- `#1865` Loadout management UI (ItemSet/SkillSet サービス化、Build.lua fork機能/i18n 保全)
- `#1984` 0.5 JSON skill tree サポート + `#1998` orbit 値修正/node overlay
- `#1841` Tooltip multi-column (fork descFrame 統合)
- Modules 計算エンジン 13 files、SkillsTab/ItemsTab/Item/ConfigTab i18n 移植
- PassiveTree + PassiveTreeView: 0.5 JSONツリー採用 + macOS Metal 描画/MINIMAL_PASSIVE_TEST 保全

> 注: 当時 UPSTREAM.md への記録が漏れていたため Phase 10 で遡及記載。

### ✅ Phase 10 — v0.9.0 (2026-06-03): upstream/dev `adda26750` (Release 0.17.1) まで同期

上流 `9c2bf0316..adda26750` の 23 commits を取り込み。worktree `.worktrees/upstream-sync-phase10`
(branch `feature/upstream-sync-phase10`) で 3 commit に分割。

#### Phase 10a 計算/データ層 (commit `ad00e4f0f`) — 229 files

clean fast-forward 219 files (`git diff 9c2bf0316 upstream/dev | git apply --index`):
- Data/Bases/*, Mod*, Skills/*, StatDescriptions/* (再生成), Costs/Essence/Gems/Global/
  Minions/Misc/ModCache/QueryMods/QuestRewards/Rares/SkillStatMap/FlavourText/
  LegionPassives/Uniques/gloves。soulcore.lua は Bases→Uniques 移動。
- Modules: CalcDefence/CalcOffence/ConfigOptions/ModParser (ローカル変更ゼロ)

3-way merge 10 files (ローカル i18n/macOS パッチ温存):
- Build.lua/PassiveSpec.lua: `#2023` searchStrCached リセット + MINIMAL ガード温存
- ItemsTab.lua: 11衝突全て ours (i18n.t 136 + textInputActive ガード、`#2019`/`#2035` はクリーン適用部)
- ImportTab/Item/CalcActiveSkill/CalcSetup/Common/HeadlessWrapper: clean 3way
- PassiveTreeView.lua: `#2023`(Unseen Path search hide)のみ → Metal描画/deferred tooltip 保全でローカル版維持

主要 upstream 修正: Zarokh's Revolt inf DPS `#2045`, Aggravated bleeding `#2054`,
Amazon crit `#2039`, Trarthan Cannon crash `#2048`, Rapid Casting III `#1965`,
New Loadout Link `#2038`, 0.5新Data `#2035`/runes `#2019`/quest rewards `#2027`。

検証: 全229 LuaJIT syntax PASS。不変量 HEAD一致。headless calc golden (TotalDPS 25062.57) 一致。

#### Phase 10b tree texture-array → 2D atlas 変換 (commit `cfb90bf81` + fix `1aeb2821c`)

upstream 0.17 はツリーアートを `.dds.zst` テクスチャ配列(BC7/BC1/RGBA, 1アイコン=1配列レイヤ)で
配布し tree.lua は `ddsCoords[sheet][name]=layerIndex` で参照。macOS dylib は stb_image=2D画像のみ
(配列DDS不可, dylibリビルド禁止)。0.16以前の `spriteCoords[sheet][name]={x,y,w,h}` 2D blit が唯一の実績。

変換パイプライン (レンダラ無改変):
- `scripts/dds_to_png.py`: 単一DDS(BC1/BC7/RGBA)→PNG デコーダ (imagecodecs + Pillow)
- `scripts/convert_tree_dds.py`: 各シートの配列レイヤをデコード→2Dアトラス PNG に再パック →
  tree.lua を ddsCoords→spriteCoords 書換 (冪等)。skills-disabled は除外(レンダラが desaturate)。
- `scripts/convert-tree-dds.sh` + build-app.sh 統合 (webp変換の直後、冪等)
- 26シート→.png atlas (skills/group-background/legion/oils/jewel-sockets/mastery 等)

GUI 実機テストで判明し fix `1aeb2821c` で修正した2バグ:
1. ddsCoords の裸識別子キー(`JewelFrameAllocated=16` 等の frame sprite)をパーサが取りこぼし
   → nodeOverlay 解決不能で PassiveTree.lua:302 クラッシュ。両キー構文捕捉で解決(166/166)。
2. atlas を `.dds.zst` 名で出力 → dylib が拡張子で DDS 経路に回し読込失敗 → `.png` 名出力に修正。

検証: 実機 dist build で OnInit 完走 + フレーム描画継続、全 atlas 読込成功、ユーザー目視で
ツリー描画 OK。node.icon 528/579 (欠落51=mastery, upstream ddsCoords自体に不在で専用描画経路)。

> 既知の非致命: `CharacterPlanned_orbit_*.png` は upstream が 0_4 のみ配布・0_5 未同梱 (上流不整合)。
> planned node の orbit overlay のみ未描画、ツリー本体に影響なし。

#### tree-data の同期モデル
- `tree-data/0_5/tree.lua` は tracked (spriteCoords 形式の renderable 版を commit)。
- 画像アセット(`.dds.zst`/`.png`/`.webp`)は gitignore のビルド入力。同期時に upstream から
  `.dds.zst` を取得 → convert-tree-dds で .png atlas 生成。fresh checkout は同期ワークフローで再生成。

#### スキップ判定 (Phase 10 で取り込まないファイル)
- `src/Export/*` (spec.lua +64k 等): ローカル独自改造のため別 sprint (Phase 6-9 と同じ)
- gem-icons texture array (`src/Data/Skills/gem-icons_64_64_BC1.dds.zst`): 同方式で別途対応可

### ✅ Phase 11 — v0.10.0 (2026-06-05): upstream `470dc5389` (Release 0.18.0) まで同期

上流 0.17.1 (`adda26750`) → 0.18.0 (`470dc5389`) を取り込み。worktree
`.worktrees/upstream-sync-phase11` (branch `feature/upstream-sync-phase11`) で 2 commit に分割し
main へ fast-forward マージ (`a63ff8a79..05a1ed506`, 59 files, +85980/−23950)。

#### Phase 11a 計算/データ層 (commit `8762bb97a`) — 47 files

計算・データ層はコンフリクトなし (`git apply --3way` / fast-forward, ローカル変更ゼロ):
- Modules (12): CalcActiveSkill, CalcDefence, CalcOffence, CalcPerform, CalcSections,
  CalcSetup, CalcTools, Common, ConfigOptions, ItemTools, ModParser, StatDescriber
- Data (20): Bases/gloves, Gems, Global, Minions, ModCache, ModItemExclusive, ModJewel,
  ModVeiled, QueryMods, Skills/{act_int,act_str,minion,other,spectre,sup_int,sup_str},
  SkillStatMap, Spectres, WorldAreas, +TradeSiteStats.lua (新規)
- Assets (15): runicitemsheader{foil,magic,rare,unique,white}{left,middle,right}.png
  — SGPAK (assets.sgpak) にパック。build-app.sh --release で rebuild_archives.sh が再構築

#### Phase 11b Classes 3-way merge (commit `05a1ed506`) — 12 files

UI/タブ層を 0.18.0 同期。大半は `git apply --3way` でクリーン適用。2 ファイルは手動 3-way:
- ItemsTab.lua: armour tooltip を上流の `item:GetArmourDataValue(name, level)` API に追随
  (Item.lua:1639 に level 引数追加) しつつ macOS の i18n ラベルを保全
- ConfigTab.lua: ifFlag ハンドラに上流 0.18.0 の minion-flag 分岐を nil-safety 付きで統合
  (mainSkill 不在時 false、minion.mainSkill も nil-safe)
- clean 3way (10): CompareTab, EditControl, ImportTab, Item, MinionListControl,
  NotesTab, SkillsTab, Tooltip, TradeHelpers, TradeQueryRequests

主要 upstream 修正: minion crit chance (`470dc5389`)。

#### スキップ判定 / Phase 12 へ deferred
- `src/Modules/Build.lua` / `src/Classes/TradeQuery.lua` / `src/Classes/TradeQueryGenerator.lua`:
  trade 系の大規模改修のため Phase 12 へ持ち越し (**既知ギャップ**)。TradeHelpers.lua /
  TradeQueryRequests.lua のみ先行同期したため、trade タブの実機起動確認が必要。
- `src/Export/*`: ローカル独自改造のため別 sprint (Phase 6-10 と同じ)

### ✅ Phase 12 — (2026-06-06): upstream/dev `2df5a7433` まで同期

上流 0.18.0 (`470dc5389`) → dev HEAD (`2df5a7433`) の 4 commits (bugfix 3件 + master→dev マージ)
を取り込み。デルタは 4 files / +8/−8 と小規模なため worktree を使わず main へ直接適用。
対象 2 ファイルは local==base のクリーン状態で、`git checkout 2df5a7433 -- <file>` で upstream の
正確な diff を取り込み (手打ち転記リスク回避)。

#### 取り込み (2 files)

| ファイル | commit | 内容 |
|---|---|---|
| `src/Modules/CalcDefence.lua` | `46bce3c46` (#2100) | Deflect chance が 95% cap されないバグ修正。`100 - m_max(m_min(round(x), cap), 0)` → `m_max(m_min(100 - round(x), cap), 0)` (cap を超過確率にも適用) |
| `src/Data/Skills/other.lua` | `7e9d26bf3` (#2099) | Hollow Form (`SupportHollowFormPlayer`) の statMap 2エントリが入れ替わっていたのを修正。`attack_speed_+%_final` → `Speed/Attack`、`damage_+%_final` → `Damage` |

#### スキップ判定 (Phase 12 で取り込まないファイル)

| ファイル | commit | 理由 |
|---|---|---|
| `src/Classes/ImportTab.lua` | `2df5a7433` (#2098) | **N/A — fork に対象コードが存在しない**。#2098 は「Facebreaker 装備キャラ import 時の `items[weapon1Sel].base.type` nil 参照クラッシュ」を Mace Strike デフォルト武器ジェム解決ブロックに nil ガード追加で修正するもの。fork の `funcGetGemInstance` は PoE2 向けに独自書き換え済み (`Spectre:`/`Companion:` ミニオン import 分岐) で、武器種別デフォルトジェム解決ブロック自体が不在 (`weapon1Sel`/`One Hand Mace`/`SkillGemPlayerDefault` grep 0件)。クラッシュ経路が無いため適用不要 |
| `src/Export/Skills/other.txt` | `7e9d26bf3` (#2099) | ローカルに不在。fork は `src/Export/*` を trim 済 (GGPK→Lua 生成ソース、ランタイム非使用)。runtime 修正は `src/Data/Skills/other.lua` 側に適用済 (Phase 6-11 と同じ方針) |
| `b49fb4bab` master→dev マージ | — | ファイル変更なし |

> **既知の上流乖離 (Phase 13 候補)**: fork の `funcGetGemInstance` は upstream の Mace Strike
> デフォルト武器ジェム解決ブロックを持たず PoE2 ミニオン import に書き換えられている。
> 将来 upstream がこの領域を更に変更した場合、3-way reconcile が必要になる可能性あり。

#### Phase 13 へ持ち越し (Phase 11 から継続)

Phase 11 で「Phase 12 へ deferred」とした **trade 系大規模改修**
(`src/Modules/Build.lua` / `src/Classes/TradeQuery.lua` / `src/Classes/TradeQueryGenerator.lua`)
は本 Phase 12 (dev デルタ同期) とは別案件のため **Phase 13 へ再持ち越し**。TradeHelpers.lua /
TradeQueryRequests.lua のみ先行同期済のため、trade タブの実機起動確認が引き続き必要。

#### 検証

- 両ファイル LuaJIT syntax check PASS (`luajit -bl <file> /dev/null`)
- `git diff` で #2100 reorder / #2099 2エントリ swap のみ取り込み確認 (余分な変更なし)
- dylib リビルド不要 (Lua はソースから実行)。deflect 計算式 + support statMap swap は構文チェック +
  upstream テスト済 diff とバイト一致で担保

---

### ✅ Phase 13 — v0.18.0 (2026-09-05): upstream/dev `3887ae68a` まで同期

上流 `11337eddc` → `3887ae68a` の 107 commits (Release 0.23.0 / 0.23.1 + 後続 dev) を worktree
`sync/upstream-dev-3887ae68a` で取り込み。196 files / +60,689 / −40,764。

主要 upstream 変更:
- ctor 規約変更 `new("X", args)` → `new("X"):X(args)` (#2384) + 型ヒント全面付与 (#2414)。
  `Modules/Common.lua` の `new()` は余分な引数を **エラーにする** ため、旧規約の呼び出しは全滅する
- trade 大規模改修 (#2374 スコア breakdown / #2447 NOT filter / #2445 pseudo stat weights / #2442
  Currency Exchange API)。`TradeQueryGenerator.lua` は上流 wholesale、`TradeQueryHelpers.lua` は削除
- サイドバー stat の mouseover breakdown + pin (#2435)、BuildPlanner `.build` export (#2432)
- ツールチップ画像キャッシュ (#2493)、SimpleGraphic 2.5.4 (#2391、Lua 側の `_SimpleGraphic.def.lua` 新規)
- 新規: `Modules/BuildExportPoE2.lua` `CalcBase.lua` `ConfigModBrowser.lua` `Utils.lua`、
  `Data/CurrencyNames.lua` `InventorySlots.lua`

#### 方針別の扱い

| 区分 | 対象 | 扱い |
|---|---|---|
| CLEAN (wholesale) | `src/Data/*` 77 files、`Classes/*` の fork 未改変分、`HeadlessWrapper.lua` (stub は `_SimpleGraphic.def.lua` へ移動) | `git checkout 3887ae68a -- <file>` |
| FORK-EDIT (3-way) | `Modules/Main.lua` `Modules/Build.lua` `Classes/ItemsTab.lua` `Classes/Tooltip.lua` `Classes/Item.lua` `Modules/CalcSetup.lua` `Modules/CalcOffence.lua` 等 | diff3 hunk 単位で theirs/ours/両方 を選択 |
| keep-ours | `src/Export/*`、`PoEAPI.lua`/`ImportTab.lua` の認証、`GemSelectControl` ツールチップ、`Pantheons`、Main.lua オプション popup (単一カラム)、Build.lua の InitMinimal/OnFrameMinimal 前段 + fork 簡易 spectre popup | 上流変更を捨てる |
| 新規 FORK-EDIT | `src/_SimpleGraphic.def.lua` | 上流新規だが nil 耐性 `ConPrintf` (pcall(string.format)) を fork 側で上書き。headless worker の Init で `%d` に nil が渡ると落ちるため |

#### macOS (Homebrew stock LuaJIT 2.1) 向け構文変換

上流は拡張 LuaJIT 前提で `continue` / `+=` `-=` / `?.` / `|a,b| -> expr` を使う。全て標準 Lua へ書き換え:
- `continue` → `goto continue_<name>` + ループ末尾直前の `::continue_<name>::` (Item.lua 3 箇所、BuildExportPoE2.lua)
- `x += n` → `x = x + n` (Item.lua / CalcSetup.lua / Tooltip.lua / Main.lua)
- `a?.b` → `(a or {}).b` (BuildExportPoE2.lua)
- ラムダ → `function` (CalcOffence.lua `critMetatable`)

#### fork 側で追加対応した回帰

- `Tooltip.lua`: #2493 で `self.headerLeft/Middle/Right` `influenceIcon1/2` が消え、fork の `IsValid()` ガード付き描画が nil index に。`getHeaderImage` / `getInfluenceIconImage` を取得してから 5 箇所すべて `IsValid()` ガードで再実装 (無効ハンドルは Metal で白矩形になるため必須)
- `ItemsTab.lua`: 上流の tooltip mod トグルを fork の Metal 遅延描画に合わせ `ProcessDisplayItemTooltipModToggle(inputEvents)` として切り出し、`Build.lua` の `displayItemTooltip:Draw` 直後で呼ぶ
- `PassiveTree.lua`: `assetsLoaded` 未定義 (fork 既存バグ、C 側 ConPrintf が黙認) → local で計数
- `mcp/worker/patch.lua` `query.lua`: `new("Item", raw)` → `new("Item"):Item(raw)`
- `tree-data/0_5/tree.{lua,json}`: 上流 TreeData を overlay → `scripts/convert-tree-dds.sh` で spriteCoords 化

#### 既知ギャップ

- `src/Export/*` は keep-ours のまま旧 ctor 規約 (`new("LabelControl", nil, ...)`) で、`../Modules/Common.lua` を共有するため上流 Common では起動時にエラーになる。ランタイム非使用の GGPK→Lua 生成ツールなので据え置き (Phase 6-12 と同じ別 sprint 扱い)。復活させる場合は上流 `src/Export/` を wholesale で取る
- `ItemsTab.lua` の stat 差分 "enable" ヒント 1 行は英語のまま (`tree.tooltip.tipEnableStatDiff` を当てれば i18n 化可能)
- manifest.xml / Info.plist のバージョンは 0.17.1 のまま (release 時に bump)

#### worktree でビルド/テストする際の注意 (今回の「UI がおかしい」の原因)

以下は gitignored で worktree に存在しないため、main checkout からコピー/symlink しないと
テストビルドが壊れる:
- `pob2macos/` (symlink 可) — SGPAK rebuild ツール
- `tree-data/*.png` (トップレベル 180 枚) — 無いと `rebuild_archives.sh` が途中で落ち `treedata_0_5.sgpak` が作られない
- `runtime/fonts/LiberationSans-*.ttf` — 無いと文字が一切描画されない
- `src/TreeData -> ../tree-data` symlink — 無いと headless worker が tree.lua を開けず mcp テストが全滅

#### 検証

- 変更全 Lua ファイル `luajit -bl` PASS (stock LuaJIT 2.1)
- `cd mcp/server && npm test` 53/53 PASS
- `scripts/build-app.sh --release` (SGPAK 3 archive 生成) + `scripts/smoke-test.sh 30` PASS
- 実機 .app: ツリー / アイテムツールチップ (unique ヘッダー、granted-skill サブツールチップ) / トレード検索 popup (league 一覧取得) / サイドバー breakdown hover を目視確認、ログに Lua エラーなし
  (rare/magic/runic ヘッダーは同じ `IsValid()` ガード経路のため目視は unique のみ)


### ✅ Phase 14 — (2026-11-21): upstream/dev `601768bd1` まで同期

`3887ae68a` → `601768bd1` の 32 commits / 206 files。主な上流変更:
武器セット別のスキル枠 (#2498)、ツリータブ高速化 (#2492)、DDS シート座標の新形式 (#2523)、
Runeforged/mastered の unique・DB 変種 (#2511 #2544)、ルーン mod 対応 (#2525 #2524)、
ジェム品質の内訳 (#2528)、取引の Gzip リンク (#2502)、xml の安定した並び (#2513 #2514)、0.5.5 データ (#2505)。

#### 方針別の扱い

Phase 13 の表と同じ。今回の内訳: mod-clean 56 (上流をそのまま)、mod-forkedit 33 (3-way)、
added-new の Lua 2 (`Data/CharacterMeleeSkills.lua` `Data/VerisiumCrafts.lua`)。
`runtime/*.dll`・`spec/`・`src/Export/*` は取らない。`src/TreeData/*` は `tree-data/` に重ねる。

#### fork 側で合わせたところ

- `SkillsTab.lua`: 上流が「ソケット先」ドロップダウンを Set 1 / Set 2 チェックに替えた。上流の形を取り、文言は i18n (`skills.ui.weaponSet`、`skills.tooltips.weaponSet*`)
- `PassiveTreeView.lua`: fork の描画構造は残し、上流の線のキュー描画 (`connectorQueue`) と画面外の間引き (`connector.minX..maxY`) だけ取る。subgraph の connector は `assetNames` を持たないので名前を組み立てて引く
- `PassiveTree.lua`: fork の link の意味 (connector を作れたときだけ linkedId) と上流の connector 前計算を合わせる
- `pob2_launch.lua` `Deflate(data, isGzip)`: 既定を zlib ヘッダーに直し (生 deflate は自分の Inflate も上流も読めなかった)、`isGzip` で gzip (`TradeHelpers.B64GzipEncode`)
- `scripts/convert_tree_dds.py`: #2523 で ddsCoords の値に `{x,y,w,h,層}` が増えた。切り出して atlas に詰める (前は空として捨て、グループ背景・宝石ソケット・マスタリー絵が消えていた)
- `CalcsTab.lua` / `ItemsTab.lua`: 上流が再計算のたびに "Main Skill: Both" / "Socket Group: Both" を英語で書き、"Rune-Influenced" も直書き。表示は `SkillsTab:GetSocketGroupWeaponSetDisplayLabel` で i18n を通す。コピーの "Weapon Set: Set N" は貼り付けが英語で読むので英語のまま
- 構文変換: `+=` `..=` `?.` を 9 か所 (CompareBuySimilar / GemTooltip / ItemsTab / ItemTools / ModParser / PassiveTreeView)

#### 既知の穴

- ジェムのツールチップの背景絵 (`Data/Skills/*.dds.zst`) は mac に無い。`found=false` で描かずに飛ばす (Phase 13 から同じ)
- `Data/Assets.lua` の `monster-categories` の絵は描くコードが無く、取っていない
- 実機での見た目 (ツリーの絵・武器セットのチェック・取引の gzip URL) は目視待ち

#### headless での確かめ方

`src/` を cwd にして `HeadlessWrapper.lua` を dofile する。要るもの:
`eval "$(luarocks --lua-version 5.1 path)"` (`lua-utf8.so`)、`ResetViewport` の stub (fork の Build.lua が呼ぶ)、
stdin を `</dev/null` (起動エラーの画面が Enter 待ちで止まるため)。

#### 検証

- 追跡中の runtime Lua 1049/1049 が `luajit -bl` PASS、busted 117/117、`python3 scripts/test_convert_tree_dds.py` 2/2
- `scripts/build-app.sh --release` + `scripts/smoke-test.sh 30` PASS
- headless で 4 ビルドを読み込み計算: DPS / Life / EHP は Phase 13 と一致。スキル枠数の減りは上流が装備・ツリー由来の重複枠をまとめた結果
- headless で tree / skills / items / calcs / config の Draw がエラー無し
- `scripts/mobalytics-ja/tree_svg.py` の出力が Phase 13 と同じ
- `test/headless/test_ja_labels_after_buildoutput.lua` (ja で再計算のあとの label が日本語) 4/4


### ✅ Phase 15 — v0.19.0 (2026-12-06): upstream/dev `97b8e1d34` まで同期

`601768bd1` → `97b8e1d34` の 6 commits。src は 11 files (spec/ は取らない)。
Baryanic Leylines の Time-Lost 半径の拡大 (#1804)、呪文ヒットへのパッシブのブロック (#2609)、
login を更新できないときの crash (#2604)、Mirrored の色 (#2605)、属性ノードの切り替えが共有ツリーに書き込む不具合 (#2606)、
"they have Pierced" の解析 (#2607)。

#### 方針別の扱い

`git diff 601768bd1 97b8e1d34 -- src | git apply --3way`。きれいに当たった 8 files は上流のまま。衝突 3 files:

- `ItemsTab.lua`: 半径の行は上流の拡大の計算を取り、見出しは `i18n.t("items.tooltip.radius")` のまま。Mirrored は上流の色 (MAGIC) と fork の `i18n.t("items.tooltip.mirrored")`
- `PassiveTreeView.lua`: 上流の `isIncreased` と `radiusProbeIndexes` を取り、fork の nil ガード (PRJ-003) を残す
- `PoEAPI.lua`: keep-ours。fork は応答が無いときの戻りを前から持ち、fork の `UpdateFromHeader` は policy の引数を取らない

#### 既知の穴

- "(+N% from tree)" (Time-Lost 半径の拡大の注記) は上流の英語のまま
- 上流が 3887ae68a から持つ Sanctified の表示 (`item.sanctified`) は fork の ItemsTab に無い (Phase 13 から)
- ノードのツールチップで `Data/StatDescriptions/<scope>.lua` を読みにいき、上流の置き場 `Specific_Skill_Stat_Descriptions/` に無いので落ちるノードがある (summon_water_djinn 32705、temporal_rift 26638)。Phase 15 の前から同じ
- (v0.19.0 で直した) ツリーのジュエルの円 (ホバー時と割り当て時) が描かれなかった。fork のソケットの輪が `tree.nodes` の node を `hoverNode` (spec の node) と比べ、`node.alloc` (spec の node にだけ立つ) を見ていたため。上流と同じ `spec.nodes[nodeId]`、`compareNode` / `cJewel`、`GetCompareJewel` に戻した (`test/headless/test_jewel_radius_ring.lua`)

#### 検証

- 変えた Lua が `luajit -bl` PASS、busted 117/117
- `test/headless/test_ja_labels_after_buildoutput.lua` 4/4、`test_count_untranslated.lua` PASS
- `scripts/i18n/count_untranslated.lua` の前後で、増えた英語の行 0 (9 分けとも)
- headless で 4 ビルドを計算: Chrono_RotA_derived / Lich_FotV は同じ。Chrono_RotA (Minion 234,069 → 272,472、ES 8,182 → 8,434) と sample (Minion 1,486,244 → 2,476,434、ES 12,367 → 13,934) は #1804 だけを戻すと前の数に戻る (Disciple of Varashta + Time-Lost ジュエル)
- headless で 3 ビルドの tree / skills / items / calcs / config の Draw、ノードのツールチップ 410、アイテムのツールチップ 70 がエラー無し (上の既知の穴の 3 件を除く。前と同じ)
- `scripts/build-app.sh --release` + `scripts/smoke-test.sh 30` PASS

### ✅ Phase 16 — (2026-12-12): upstream/dev `9a094f808` (Release 0.25.0) まで同期

`97b8e1d34` → `9a094f808` の 69 commits。src は 205 files (spec/ は取らない)。
PoE2 1.0 のパッシブツリー `1_0` (最新のツリーになる)、3 つめの武器セット (#2684)、PoE2 のトリガー (#2589) とリーチ (#2626)、
同じ名前の土台 (#2652、`data.itemBases` の鍵が Metadata の ID になる)、Withered (#2658)、Critical Weakness (#2659) ほか。
GGG の poe2-skilltree-export 1.0.0 の data.json は、starthome の `knowledge/national-operations/tasks/poe2-1.0-tree/` に置いた。

#### 方針別の扱い

計算とデータ、画面、ツリーの 3 つの層に分け、別の写しで取り込んでから 1 つにまとめた。

- calc (`bde0a7f50`、`7362f65fc`): Data 42 files と Modules 17 files、GameVersions に `1_0`。`CalcMirages.lua` は上流で消えたので消す。衝突 0。fork と上流の差の行数は前と同じで、増えたのは CalcTriggers.lua の `+=` を直した 4 行だけ
- ui (`e43523642`、`0ccb886ae`、`151a76e68`): Classes 17 files、Build.lua / Main.lua、足した文言の i18n キー。衝突した 7 files は hunk ごとに選んだ。`IsKeyDown` の判定は `== 1` にそろえた
- tree (`dfc4abfb9`): `tree-data/1_0` を足し、0_4 / 0_5 を更新。1_0 の .webp は `scripts/convert-tree-webp.sh` で PNG にする。0_4 は上流が今回から絵を配るが、アプリには入れない (先生 2026-12-12「基本的に旧ビルドはあたらしいシーズンではツリー自体が違うのでつかえないのは仕様です」、絵を外す問いに「はい」)。0_4 は tree.lua と tree.json だけで、絵が無くても `main:LoadTree("0_4")` で読める (ノード 4,701)
- `src/Export/*` (`761aa9634`): keep-ours をやめ、上流の形にそろえた (先生 2026-12-12「本家PoB2と開発を切り離す計画は破棄で」)。fork の Export 67 files のうち 24 は上流のどの版とも中身が合わなかったが、違いは Windows 用の書き方 (`bun_extract_file.exe`、`del /Q`) と PoE1 の名残で、macOS / i18n / PRJ- の印は 0 件だった。前の中身は main の歴史 (14ac28943 まで) に残る。PoE1 の名残 13 files は消える
- 構文の変換: CalcTriggers.lua の `+=`、Item.lua の `+=` と `?.`、uModsToText.lua の `..=`
- `pob2macos/tools/rebuild_archives.sh` (git の外): 版のループを `0_*` から `[0-9]*_*` にした。前のままでは 1_0 が sgpak に入らない

#### 上流の変更で直した fork の所

- `scripts/i18n/untranslated.lua`: #2652 のあと鍵を名前として読み、baseNames を 1,819/1,819 未訳と数えていた。`base.name` で数える
- `src/Modules/Data.lua`: 土台の一覧の訳が、同じ名前の土台を見分ける ` (...)` を消していた (42 件)。訳した名前のあとに残す
- 上の 2 つは `test/headless/test_count_untranslated.lua` に足した 2 つのテストで見る (直す前のコードで落ちることを確かめた)
- `src/Classes/TreeTab.lua`: ui の層 (`e43523642`) で衝突を解いたとき、上流 #1769 の `local function findToastIndex` を落とし、パワーレポートを作るたびに「nil を呼んだ」エラーになっていた。上流の形に戻した (`e71ddecc2`、`test/headless/test_power_report_toast.lua`)。取り込んだ全ファイルで、上流の local 関数の名前が写しに定義されているかを照らし、ほかに落ちは無かった
- `scripts/build-app.sh`: release の zip を `zip -r` で足し書きしていて、アプリから消したファイル (0_4 の絵) が zip に残っていた。作る前に古い zip を消す

#### 日本語化

1.0 で増えた英語の行 894 (ノード名 358、ノードの効果 519、土台の名前 7、土台の固有の効果 8、ユニークの効果 2) を訳した (`4fd47771a`)。
868 は poe2db の 1.0 ツリーの英日をノード ID で結んだ。26 は poe2db に無いか、poe2db の日本語の数や名前が誤っていたので、既存の辞書の言葉で訳した。
上流 0.25.0 で増えた画面の文言 (Calcs の label 22、Config の label 10、Empowered Sparks II の名前と説明、パワーレポートの toast 2) も訳した (`e71ddecc2`)。`test/unit/test_ja_ui_labels_translated.lua` が、ja の訳が無い Calcs の label と Config の項目の数を見る

#### 既知の穴

- i18n を通していない英語: Build の武器セットの警告、ConfigTab の source の文字、TreeTab の "Show / Hide Power Report" (前から英語)
- ノードのツールチップで `Data/StatDescriptions/<scope>.lua` が無くて落ちるノードは、1_0 の newBuild で 33 (Phase 15 の前から同じ種類)
- 1_0 のツリーには宝石の絵 (Time-Lost Sapphire など) が無く、ソケットの宝石の絵が出ない (`missing asset with name Time-Lost Sapphire`)。上流の 1_0 の tree.lua も同じ
- アプリの zip は 423MB (v0.19.1) から 609MB になった。1_0 の絵が増えた分。絵はそのままの PNG と sgpak の両方で入る (前から同じ)

#### 検証

- 変えた Lua が `luajit -bl` PASS (まとめ先 84/84、Export 73/73)。`luarocks path` を eval した shell では LUA_PATH が jit.* を隠し `-bl` が落ちるので、eval しない shell で回す
- busted 125/125
- `test_power_report_toast.lua` 6/6、`test_count_untranslated.lua` 19/19、`test_ja_labels_after_buildoutput.lua` 4/4、`test_jewel_radius_ring.lua` 3/3
- `count_untranslated` の未訳の行の集合を取り込む前 (tree 0_5) と比べ、tree 0_5 / 1_0 とも 9 つの分けで増えた行 0
- headless で 1_0 の newBuild: ノード 5,422、5 つのタブの Draw 5/5、ノードのツールチップ 5,389/5,422
- headless で 4 ビルド (どれも tree 0_5): Draw 5/5、ノードのツールチップ 519/524、アイテムのツールチップ 76/76 (前と同じ)
- headless で 4 ビルドを計算: Chrono_RotA のミニオン DPS だけが 272,472.2 → 222,931.9。このビルドは Withered を 10 重ねる設定で、#2658 が Withered を混沌の被ダメージ増加から継続ダメージの被ダメージ増加に変えた。CalcPerform.lua の Withered の 2 行だけを前に戻すと 272,472.2 に戻る。ほかの 3 ビルドは同じ
- `scripts/build-app.sh --release` (sgpak 4 つ: assets、common、0_5、1_0。zip 608,587,617 bytes) + `scripts/smoke-test.sh 30` PASS
- ミュトスとロゴスに 1 回見せた。ロゴスは 14 の所のうち 7 を見て、Item.lua の goto (:819-835、:1145-1154)、ItemsTab.lua:1968、CalcTriggers の `+=`、uModsToText、Data.lua は見られなかった
- `cd mcp/server && npm test` は、MCP を ab0d88b42 で消したので回す物が無い

---

### ✅ Phase 17 — v0.20.1 (2026-12-12): upstream/dev `c5f803d89` まで同期

`9a094f808` → `c5f803d89` の 27 commits (新しいリリースのタグは無い)。src は 523 files (spec/ と `*.dds.zst` の宝石の絵は取らない)。
1.0 のスキル (`d6633d642` 1.0 Export #2725、宝石 971 → 1,248)、Warband のノード (variantRequirement)、Sanctified、Prospero's Coin の装備枠、ディケイとガード、#2737 (Full DPS で落ちる直し) ほか。

#### 方針別の扱い

- 1 つの写しで `git diff 9a094f808 c5f803d89 -- src ':!src/TreeData' | git apply --3way` (`24d44241e`)。衝突 6 files を hunk ごとに選んだ
  - `Data/Skills/act_str.lua`、`sup_dex.lua`、`sup_int.lua`: 上流
  - `Data/Pantheons.lua`: fork の形 (keep-ours、前から同じ)
  - `Classes/Item.lua`: 上流の `inGrantedSkillSection = false` と Sanctified の読み取りを取り、fork に無かった Sanctified の書き出し (#1727) も足した
  - `Classes/PassiveTreeView.lua`: Warband の判定を fork のノードを描く loop と検索に入れ、LessLuminance は fork の形を残した。`checkUnlockConstraints` の `?.` を `(… or {}).alloc` に変換した
- tree-data: 0_5 の tree.lua / tree.json と dds.zst 29 個を上流で置き直し、`scripts/convert-tree-dds.sh` で atlas を作り直した (25 sheets)。1_0 の tree.lua も上流で置き直した
- 上流 `d6633d642` は 0_5 の tree.lua を 1.0 とほぼ同じ中身にした (ノード 5,441 のうち 5,421 が 1_0 と同じ)。保存した 0_5 のビルドは取ったノードが減る (Chrono_RotA 130 → 26)。先生 2026-12-12「基本的に旧ビルドはあたらしいシーズンではツリー自体が違うのでつかえないのは仕様です」に合うので、上流のとおりにした

#### 上流の変更で直した fork の所

- `src/Modules/StatDescriber.lua`: スキル個別の説明ファイルを fork だけ `src/Data/StatDescriptions/...` で探していて (1e8697e25 から)、headless では宝石の説明窓 568/1,244 とノードの説明窓 33 が落ちていた (Phase 15 と 16 の既知の穴)。上流と同じ `Data/...` にした (`27d364a40`、`test/headless/test_skill_stat_scope.lua`)。アプリは Resources に `Data -> src/Data` の symlink があるので、どちらの道でも当たる
- `src/Classes/PassiveTreeView.lua`: 衝突を解いたとき、上流が `DoesNodeMatchSearchParams(build, node)` の引数で受ける build を使う 1 行を、fork の `(node)` の関数に入れていた。global の build を立てるのは HeadlessWrapper だけなので、アプリでは 1_0 の木で検索すると毎フレーム落ちる。署名を上流にそろえた (`38be90d6c`、`test/headless/test_tree_search_without_global_build.lua`)。変えた Classes / Modules で global の build を引く所は、ほかに無い (`luajit -bl` の `GGET "build"` で数えた)

#### 日本語化

- 宝石 (`72e8a14d2`、`2cccfd5cd`): 名前 322、状態名と二次スキル名 97、系統名 11、説明 104、フレーバー 13、説明窓の行 885 (stat_descriptions_custom)、宝石の種類 5、タグ 11、武器の要求 8、ルーンワードのコスト。訳語は poe2db の日本語を借り、無い物は既存の辞書の言葉で訳した
- アイテム (`8db9e475a`): mod の型 742 (mod_stat_lines)、土台の名前 103
- 画面 (`303e3812d`、`38be90d6c`): Config 4、Calcs 6、サイドバー 15 (ディケイ、ガード、リーチ量と持続時間、ルーンワード)、Prospero's Coin の装備枠と種類。`test/headless/test_ja_screen_labels_lookup.lua` が、サイドバーの label と装備枠と種類の名前に ja の訳があるかを見る

#### 既知の穴

- 宝石の説明窓の「(Not supported in PoB yet)」は `Main.lua` で英語に固定されている (前から同じ)
- 宝石の絵: 上流の `gem-icons_64_64_BC1.dds.zst` を取っていない。`src/Data/Skills` の背景は 700_372 などで、SkillAssets は 708_380 を指す (前から合っていない)
- 訳語がゲームの表示と合っているかは、ゲームで確かめていない

#### 検証

- 変えた Lua 510 が `luajit -bl` PASS
- busted 125/125
- headless: `test_count_untranslated` 19/19、`test_ja_labels_after_buildoutput` 4/4、`test_jewel_radius_ring` 3/3、`test_power_report_toast` 6/6、`test_skill_stat_scope` 2/2、`test_tree_search_without_global_build` 3/3、`test_ja_screen_labels_lookup` PASS
- `python3 scripts/test_convert_tree_dds.py` OK
- 宝石 1,244 の説明窓: エラー 0、名前の未訳 0、説明の未訳 0。1.0 で増えた説明窓の英語の行 2,096 種のうち、残りは「(Not supported in PoB yet)」の付いた 124 だけ
- `count_untranslated` (tree 1_0) の未訳の行の集合を取り込む前と比べ、9 つの分けで増えた行 0。itemMods 1,842 → 1,611、uniqueMods 825 → 770、baseNames 772 → 758、baseImplicits 89 → 75
- headless で 1_0 の newBuild: ノード 5,422、Draw 5/5、ノードのツールチップ 5,422/5,422。4 ビルド: Draw 5/5、ノード 134/134、アイテム 76/76、エラー 0
- 4 ビルドの宝石: 数は前と同じで欠けた宝石は増えない。Overcharge → Overamplification、Bidding III → Master's Will、Blind II → Blinding Potency などは上流の読み替えで新しい名前になる
- 4 ビルドの計算は、ツリーが 1.0 に近くなった分で大きく変わる (Lich_FotV の DPS 5,132 → 2,690.9)。古い 0_5 の tree.lua に一時的に戻すと宝石の 1.0 の数値だけの差になる (Lich_FotV 6,220.2、Chrono_RotA のミニオン DPS 222,931.9 → 93,641.7)
- `scripts/build-app.sh --release` (zip 645,388,094 bytes) + `scripts/smoke-test.sh 30` PASS
- ミュトスとロゴスに 1 回見せ、2 つを直した (上の PassiveTreeView と画面の名前)

---

### ✅ Phase 18 — (2026-12-15): upstream/dev `3d6df1a66` (Release 0.26.0) まで同期

`c5f803d89` → `3d6df1a66` の 31 commits。src は 69 files (足し 1、変え 65、衝突 3)。spec/、CHANGELOG、manifest は取らない。
Darkness → Nightguard (#2764)、選べるノードの説明に選択肢を出す (#2793)、罠の土台 (#2749)、1.0 の Brutality、Knight と Master at Arms の言い回し、取りこみの直しほか。

#### 方針別の扱い

- 1 つの写しで `git diff c5f803d89 3d6df1a66 -- src ':!src/TreeData' | git apply --3way` (`d0c5ca30b`)。衝突 3 files を hunk ごとに選んだ
  - `Classes/CalcsTab.lua`: 検索欄は fork の訳つきラベルのまま、上流の nil の引数を取った
  - `Classes/PassiveTreeView.lua`: #2793 の見出しを fork の `nodeMod` の形に合わせた。ファイル末尾は fork の LessLuminance のまま
  - `Classes/SkillsTab.lua`: PasteSocketGroup は上流の形 (skillId: の行頭)
- `GetVirtualScreenSize` は上流が Common.lua から Launch.lua に移した。中身は同じで、pob2_launch.lua の定義を上書きする順も前と同じ
- tree-data: 0_5 の tree.lua / tree.json と dds.zst 29 個を上流で置き直し、`scripts/convert-tree-dds.sh` で atlas を作り直した (25 sheets)。1_0 の tree.lua も上流で置き直した
- 上流 `63297b17c` が、Phase 17 で入った 0_5 の tree.lua の書きかえ (1.0 とほぼ同じ中身) を戻した。保存した 0_5 のビルドは取ったノードが元に戻る (Chrono_RotA 26 → 122、ファイルには 130)

#### 日本語化 (`9962a9e87`)

- 選べるノード: 上流が `node.sd` に選択肢の名前 (`isVariantName`) を混ぜるので、`ApplyDisplayTranslations` でその行を passiveNames で引く。見出しは `tree.tooltip.variantOptionsHeader`。ノードと同じ名前の選択肢を出さない比べは英語の行どうしにした (`test/headless/test_variant_options_ja.lua`)
- 選択肢の名前 27、付くスキル 21、ノードの行 13、罠の土台 14、罠のスキル 3、リビングボム。訳は poe2db の日本語を借りた
- Nightguard は「ナイトガード」(poe2db の日本語はまだ「ダークネス」。mod_stat_lines の前からの訳に合わせた)。設定 2、サイドバー 2、計算の画面「ES % Cost」
- 選択肢に切り替えたら、説明窓の題名と行を選んだ選択肢の訳にする (`248c9ac3f`)。`PassiveSpec:ReplaceNode` が dn_display と sd_display を元のノードのまま残していた (取りこむ前から同じ)
- 言語を変えたら、開いているビルドと比べるタブのビルドのノードも訳し直す (`e3b1b6743`、v0.21.1)。前は `main.build` を読む写しが一度も走らなかった。木が自分を使う spec を弱い表 `openSpecs` に覚え、`PassiveTree:TranslateNodeDisplay` で自分の dn と sd から訳す (`test/headless/test_locale_switch_respec.lua`、`test_locale_switch_compare.lua`)

#### 既知の穴

- 取りこみの画面の「Unrecognised Gems」の知らせ、設定の小見出し「Adhesive Grenades:」と説明、ノードのフレーバーは英語 (前からそれぞれ訳していない所)
- 訳語がゲームの表示と合っているかは、ゲームで確かめていない

#### 検証

- 変えた Lua 59 が `luajit -bl` PASS、`python3 scripts/test_convert_tree_dds.py` OK。衝突 3 files で上流と fork に無い global の読み 0
- busted 127/127 (`test_ja_ui_labels_translated` は ES % Cost で一度落ち、訳を足して通った)
- headless 10 本 FAIL 0 (`test_variant_options_ja` 5/5 は、直しを戻すと落ちる)
- `count_untranslated` (tree 1_0) の未訳の行の集合を取りこむ前と比べ、9 つの分けで増えた行 0 (ロゴスは 0_5 の木でも 0)
- 宝石: 名前の未訳 0、説明の未訳は前と同じ 5。説明窓の英語の行の型は増えていない (上流が対応した 28 の型は「(Not supported in PoB yet)」が取れただけ)
- 4 ビルド: Chrono_RotA ノード 26 → 122、ミニオン DPS 17,350.3 → 93,641.7。Chrono_RotA_derived 40 → 152、47,901.0 → 174,059.2。Lich_FotV 45 → 110、DPS 2,690.9 → 6,220.2。sample 23 → 124、90,140.9 → 325,662.8。差は 0_5 の木が戻った分 (`63297b17c`)。Lich_FotV の 6,220.2 は、Phase 17 で古い 0_5 の木に戻して測った数と同じ。宝石の数は前と同じ
- `scripts/build-app.sh --release` (zip 622,232,047 bytes) + `scripts/smoke-test.sh 30` PASS
- ミュトスとロゴスに 1 回見せ、直す指摘 0 (上の既知の穴の 1 つ目はミュトスの見立てをロゴスが前の版でも再現した)

---

## ✅ 完了 — i18n翻訳辞書 / Completed — i18n Dictionary Updates

Phase 2のStatDescriptionsデータ同期でdesc.textが変わったため更新を実施:

- [x] `ja_stat_descriptions.lua`: StatDescriptionsデータファイルの現在の`desc.text`キーに合わせて再生成済み
  - レンジ形式修正、キー再マッピング、PoE2新規翻訳追加
- [x] `ja_mod_stat_lines.lua`: PoE2固有stat 681件の日本語翻訳追加済み
  - Freeze Buildup, Bonded:, Spirit等のPoE2新規mod対応

---

## 触らないファイル / Do Not Sync

macOS固有カスタマイズが入っているため上流版で置換しない。

| ファイル | 理由 |
|---|---|
| `src/Modules/Build.lua` | macOS固有 +515行カスタマイズ |
| `src/Modules/Main.lua` | macOS固有 +198行カスタマイズ |
| `pob2_launch.lua` | macOS起動スクリプト（ローカル専用） |
| `src/Modules/BuildStub.lua` | ローカル専用 |
| `src/Modules/i18n.lua` | 日本語ローカライゼーション（ローカル専用） |
| `src/Data/Skills/act_*.lua` | 既に同一 |
| `src/Data/ConfigOptions.lua` | 既に同一 |
| `src/Data/Uniques.lua` | 既に同一 |
| `src/Data/ModRunes.lua` | 既に同一 |
| ローカル独自ファイル全般 | Crucible, Enchantment, Tattoo, PantheonTools 等 |
