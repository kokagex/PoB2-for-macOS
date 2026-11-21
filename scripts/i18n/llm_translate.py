#!/usr/bin/env python3
"""
LLM翻訳 — remaining_miss.txt のテンプレートをClaude APIで翻訳

Usage:
    ANTHROPIC_API_KEY=sk-ant-... python llm_translate.py

    python llm_translate.py --prepare-only

    python llm_translate.py --apply results.json
"""
import re
import os
import json
import time
import argparse

from common import (CACHE_DIR, CUSTOM_LUA, MANUAL_LUA, MISS_FILE, MOD_STAT_LUA, VERIFIED_LUA,
                    parse_lua_dict, read_template_list, validate_placeholders, write_lua_dict)

BATCH_DIR = os.path.join(CACHE_DIR, "llm_batches")
RESULTS_DIR = os.path.join(CACHE_DIR, "llm_results")
ALL_RESULTS_FILE = os.path.join(CACHE_DIR, "llm_translations.json")
MANUAL_HEADER = ["手動翻訳・LLM翻訳結果（永続・パイプラインで上書きされない）", "Total entries: {total}"]

BATCH_SIZE = 50
MODEL = "claude-sonnet-4-20250514"


def build_examples(combined, count=25):
    """Select diverse translation examples."""
    patterns = [
        "Supported Skills deal", "% increased", "% more", "% reduced", "% less",
        "per second", "metre", "Duration", "Projectile", "Area of Effect",
        "Critical", "Ailment", "Bleeding", "Ignite", "Minion",
        "Totem", "Curse", "Mark", "Combo", "Aftershock",
        "Fissure", "Bolt", "Strike", "Slam", "Aura grants",
    ]
    examples = []
    used = set()
    for pattern in patterns:
        for en_key, jp_val in combined.items():
            if pattern in en_key and en_key not in used and len(en_key) > 15:
                examples.append((en_key, jp_val))
                used.add(en_key)
                break
    return examples[:count]


def build_prompt(templates, examples, batch_num, total_batches):
    example_text = "\n".join(f'  ["{en}"] = "{jp}",' for en, jp in examples)
    template_text = "\n".join(f"  {i+1}. {t}" for i, t in enumerate(templates))

    return f"""あなたはPath of Exile 2の日本語翻訳者です。以下のスキルジェムstat行テンプレートを日本語に翻訳してください。

## ルール
1. {{0}}, {{1}}等のプレースホルダは**そのまま保持**してください
2. "%"はそのまま保持
3. ゲーム固有の用語は以下の訳語を使ってください:
   - Supported Skills → 補助されたスキル
   - increased → 増加する, reduced → 減少する
   - more → 上昇する, less → 低下する
   - Physical Damage → 物理ダメージ, Fire Damage → 火ダメージ
   - Cold Damage → 冷気ダメージ, Lightning Damage → 雷ダメージ
   - Chaos Damage → カオスダメージ, Elemental Damage → エレメンタルダメージ
   - Critical Hit → クリティカルヒット, Mana → マナ, Life → ライフ
   - Energy Shield → エナジーシールド, Armour → アーマー
   - Area of Effect → 効果範囲, Projectile → 投射物
   - Duration → 持続時間, Cooldown → クールダウン
   - Attack Speed → 攻撃速度, Cast Speed → キャスト速度
   - Movement Speed → 移動速度, Stun → スタン
   - Bleeding → 出血, Poison → 毒, Ignite → 発火
   - Shock → ショック, Freeze → 凍結, Ailment → 状態異常
   - Totem → トーテム, Minion → ミニオン, Aura → オーラ
   - Curse → 呪い, Mark → マーク, Charge → チャージ
   - Combo → コンボ, Exerted → 発揮された
   - Aftershock → アフターショック, Fissure → フィッシャー
   - metre/metres → メートル, second/seconds → 秒
   - Resistance → レジスタンス, Hit → ヒット
   - Magnitude → 効果量, Overkill → オーバーキル
   - Ancestral Boost → 先祖の加護, Slam → スラム
   - Strike → ストライク, Melee → 近接
   - Evasion Rating → 回避力, Block → ブロック
   - Pierce → 貫通, Chain → チェイン, Fork → フォーク
4. "Deals" + damage → "〜ダメージを与える" パターン
5. 文末の自然な日本語表現を維持

## 既存翻訳の例
{example_text}

## 翻訳対象（バッチ {batch_num}/{total_batches}）
{template_text}

## 出力形式
各行を以下のJSON配列形式で出力してください。他のテキストは一切出力しないでください:
[
  {{"en": "原文テンプレート", "ja": "日本語翻訳"}},
  ...
]"""


def validate_translation(en_key, jp_val):
    if not validate_placeholders(en_key, jp_val):
        return False
    if len(jp_val) < 3 and len(en_key) > 20:
        return False
    return True


def prepare_batches(miss_templates, examples):
    """Generate batch JSON files for LLM translation."""
    os.makedirs(BATCH_DIR, exist_ok=True)
    total_batches = (len(miss_templates) + BATCH_SIZE - 1) // BATCH_SIZE
    batch_files = []

    for i in range(0, len(miss_templates), BATCH_SIZE):
        batch = miss_templates[i:i+BATCH_SIZE]
        batch_num = i // BATCH_SIZE + 1
        prompt = build_prompt(batch, examples, batch_num, total_batches)

        batch_file = os.path.join(BATCH_DIR, f"batch_{batch_num:03d}.json")
        with open(batch_file, "w", encoding="utf-8") as f:
            json.dump({
                "batch_num": batch_num,
                "total_batches": total_batches,
                "templates": batch,
                "prompt": prompt
            }, f, ensure_ascii=False, indent=2)
        batch_files.append(batch_file)

    print(f"  {total_batches} バッチファイル生成: {BATCH_DIR}/")
    return batch_files


def translate_with_api(batch_files, examples):
    """Call Anthropic API for each batch."""
    try:
        import anthropic
    except ImportError:
        print("  ERROR: anthropic パッケージが見つかりません。pip install anthropic")
        return {}

    api_key = os.environ.get("ANTHROPIC_API_KEY")
    if not api_key:
        print("  ERROR: ANTHROPIC_API_KEY 環境変数が設定されていません")
        return {}

    client = anthropic.Anthropic(api_key=api_key)
    os.makedirs(RESULTS_DIR, exist_ok=True)
    all_translations = {}

    for batch_file in batch_files:
        with open(batch_file) as f:
            batch_data = json.load(f)

        batch_num = batch_data["batch_num"]
        total = batch_data["total_batches"]
        templates = batch_data["templates"]
        prompt = batch_data["prompt"]

        print(f"  Batch {batch_num}/{total} ({len(templates)} templates)...", end="", flush=True)

        try:
            message = client.messages.create(
                model=MODEL,
                max_tokens=4096,
                messages=[{"role": "user", "content": prompt}]
            )
            response = message.content[0].text

            json_match = re.search(r'\[[\s\S]*\]', response)
            if json_match:
                pairs = json.loads(json_match.group(0))
                valid = 0
                batch_result = {}
                for pair in pairs:
                    if isinstance(pair, dict) and "en" in pair and "ja" in pair:
                        if validate_translation(pair["en"], pair["ja"]):
                            batch_result[pair["en"]] = pair["ja"]
                            valid += 1

                result_file = os.path.join(RESULTS_DIR, f"result_{batch_num:03d}.json")
                with open(result_file, "w", encoding="utf-8") as f:
                    json.dump(batch_result, f, ensure_ascii=False, indent=2)

                all_translations.update(batch_result)
                print(f" {valid}/{len(templates)} valid")
            else:
                print(f" JSON parse failed")

        except Exception as e:
            print(f" Error: {e}")

        if batch_num < total:
            time.sleep(1)

    return all_translations


def apply_results(results_path):
    """Apply translation results from a JSON file to manual.lua."""
    with open(results_path, "r", encoding="utf-8") as f:
        translations = json.load(f)

    manual = parse_lua_dict(MANUAL_LUA)
    added = 0
    for en, jp in translations.items():
        if en not in manual and validate_translation(en, jp):
            manual[en] = jp
            added += 1

    write_lua_dict(MANUAL_LUA, MANUAL_HEADER, manual)

    print(f"  Added {added} to manual.lua (total: {len(manual)})")


def main():
    parser = argparse.ArgumentParser(description="LLM翻訳")
    parser.add_argument("--prepare-only", action="store_true", help="バッチJSON生成のみ")
    parser.add_argument("--apply", type=str, help="翻訳結果JSONを適用")
    parser.add_argument("--miss-file", default=MISS_FILE, help="未訳の型の一覧 (1 行 1 型、改行は \\n)")
    args = parser.parse_args()

    if args.apply:
        print("── 翻訳結果の適用 ──")
        apply_results(args.apply)
        return

    print("═" * 50)
    print("  LLM翻訳")
    print("═" * 50)

    mod_stat = parse_lua_dict(MOD_STAT_LUA)
    verified = parse_lua_dict(VERIFIED_LUA)
    manual = parse_lua_dict(MANUAL_LUA)
    custom = parse_lua_dict(CUSTOM_LUA)
    combined = {}
    combined.update(mod_stat)
    combined.update(verified)
    combined.update(custom)
    combined.update(manual)
    print(f"  辞書合計: {len(combined)} entries")

    miss = read_template_list(args.miss_file)

    truly_missing = [t for t in miss if t not in combined]
    print(f"  未翻訳: {len(truly_missing)}")

    examples = build_examples(combined)
    print(f"  翻訳例: {len(examples)}")

    batch_files = prepare_batches(truly_missing, examples)

    if args.prepare_only:
        print(f"\n  [PREPARE ONLY] バッチファイル生成完了")
        print(f"  翻訳するには: ANTHROPIC_API_KEY=... python {__file__}")
        return

    print(f"\n── API翻訳 ──")
    translations = translate_with_api(batch_files, examples)
    print(f"\n  翻訳完了: {len(translations)} entries")

    with open(ALL_RESULTS_FILE, "w", encoding="utf-8") as f:
        json.dump(translations, f, ensure_ascii=False, indent=2)
    print(f"  結果保存: {ALL_RESULTS_FILE}")

    apply_results(ALL_RESULTS_FILE)


if __name__ == "__main__":
    main()
