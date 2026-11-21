#!/usr/bin/env python3
"""
統合翻訳パイプライン — ワンコマンドで辞書を再構築

Usage:
    python translate_pipeline.py              # 全ステップ実行（自動マッチ＋バリアント）
    python translate_pipeline.py --check      # カバレッジチェックのみ
    python translate_pipeline.py --dry-run    # 書き込みなし（プレビュー）
    python translate_pipeline.py --with-llm   # LLM翻訳も実行（要ANTHROPIC_API_KEY）

ステップ:
1. poe2db EN/JP HTMLからEN→JPテンプレートペアを構築（行数一致ファイル）
2. poe2db EN/JP HTMLからEN→JPテンプレートペアを構築（行数不一致ファイル・部分マッチ）
3. increased/reduced, more/less バリアント自動展開
4. singular/plural バリアント自動展開
5. ja/stat_descriptions_custom.lua に書き出し
6. カバレッジレポート出力
7. (オプション) LLM翻訳で残りをカバー → manual.lua に追加

ファイル構成:
  ja/mod_stat_lines.lua        — 手動翻訳（上流から同期）
  ja/stat_descriptions.lua     — poe2db検証済み翻訳
  ja/stat_descriptions_custom.lua — ★自動生成（このスクリプトで再生成）
  ja/stat_descriptions_manual.lua — 手動追加・LLM翻訳結果（永続）
"""
import re
import os
import sys
import glob
import argparse
from collections import defaultdict

from common import (CUSTOM_LUA, GEM_STAT_FILE, HTML_EN_DIR, HTML_JP_DIR, MANUAL_LUA, MISS_FILE,
                    MOD_STAT_LUA, REPO, SPECIFIC_DIR, VERIFIED_LUA, parse_lua_dict,
                    validate_placeholders, write_lua_dict, write_template_list)


PLURAL_TO_SINGULAR = [
    (' metres', ' metre'), (' seconds', ' second'),
    (' Charges', ' Charge'), (' Stages', ' Stage'),
    (' Targets', ' Target'), (' targets', ' target'),
    (' Enemies', ' Enemy'), (' enemies', ' enemy'),
    (' Seals', ' Seal'), (' times', ' time'),
    (' Projectiles', ' Projectile'), (' Bolts', ' Bolt'),
    (' Aftershocks', ' Aftershock'), (' Fissures', ' Fissure'),
    (' Spikes', ' Spike'), (' Remnants', ' Remnant'),
    (' Spears', ' Spear'), (' Beetles', ' Beetle'),
    (' Plants', ' Plant'), (' pustules', ' pustule'),
    (' Meteors', ' Meteor'), (' Arrows', ' Arrow'),
    (' Traps', ' Trap'), (' Mines', ' Mine'),
    (' Vines', ' Vine'), (' Totems', ' Totem'),
    (' Minions', ' Minion'), (' Curses', ' Curse'),
    (' Marks', ' Mark'), (' Hits', ' Hit'),
    (' Firestorms', ' Firestorm'),
    (' Stones', ' Stone'), (' Skeletons', ' Skeleton'),
]

MODIFIER_PAIRS = [
    ("increased", "reduced", "増加", "減少"),
    ("more", "less", "上昇", "低下"),
]



def extract_mod_lines(html_path):
    """Extract stat mod lines from poe2db HTML."""
    if not os.path.exists(html_path):
        return []
    with open(html_path, 'r', errors='replace') as f:
        html = f.read()
    lines = []
    for cls in ['explicitMod', 'qualityMod']:
        for m in re.finditer(rf'<div[^>]*class="[^"]*{cls}[^"]*"[^>]*>(.*?)</div>', html, re.DOTALL):
            text = m.group(1)
            parts = re.split(r'<br\s*/?>', text)
            for part in parts:
                part = re.sub(r'<[^>]+>', '', part).strip()
                if part:
                    lines.append(part)
    return lines


def templatize(line):
    """Convert a concrete stat line to a template with {0}, {1}, etc."""
    PH = chr(1)
    tmpl = line
    tmpl = re.sub(r'\(-?\d+\.?\d*\u2014-?\d+\.?\d*\)', lambda m: PH, tmpl)
    tmpl = re.sub(r'\(-?\d+\.?\d*--?\d+\.?\d*\)', lambda m: PH, tmpl)
    tmpl = re.sub(r'#', lambda m: PH, tmpl)
    tmpl = re.sub(r'-?\d+\.?\d*', lambda m: PH, tmpl)
    idx = 0
    result = ''
    for ch in tmpl:
        if ch == PH:
            result += '{' + str(idx) + '}'
            idx += 1
        else:
            result += ch
    return result, idx


def extract_pob_templates(lua_file):
    """Extract all text templates from a PoB stat description file."""
    templates = []
    with open(lua_file, 'r', encoding='utf-8', errors='replace') as f:
        content = f.read()
    for m in re.finditer(r'text\s*=\s*"((?:[^"\\]|\\.)*)"', content):
        text = m.group(1)
        text = text.replace('\\n', '\n').replace('\\t', '\t').replace('\\"', '"').replace('\\\\', '\\')
        for line in text.split('\n'):
            line = line.strip()
            if line:
                line = re.sub(r'\{(\d+):[+\-]?d\}', r'{\1}', line)
                line = re.sub(r'\{:[+\-]?d\}', '{0}', line)
                line = re.sub(r'\{\}', '{0}', line)
                templates.append(line)
    return templates


def get_all_pob_templates():
    """Get all unique templates from gem-related PoB stat description files.

    Scope: Specific_Skill_Stat_Descriptions + gem_stat_descriptions only.
    stat_descriptions.lua is the root scope with ALL stat types (gear, passive, etc.)
    and is too broad for gem tooltip coverage tracking.
    """
    templates = set()
    for f in glob.glob(os.path.join(SPECIFIC_DIR, "*.lua")):
        templates.update(extract_pob_templates(f))
    templates.update(extract_pob_templates(GEM_STAT_FILE))
    return templates


def plural_variants(tmpl):
    """Generate singular and plural variants of a template."""
    variants = set()
    variants.add(tmpl)
    alt = tmpl
    for plural, singular in PLURAL_TO_SINGULAR:
        alt = alt.replace(plural, singular)
    if alt != tmpl:
        variants.add(alt)
    alt = tmpl
    for plural, singular in PLURAL_TO_SINGULAR:
        alt = alt.replace(singular, plural)
    if alt != tmpl:
        variants.add(alt)
    return variants


def lookup_with_fallback(tmpl, combined):
    """Check if template is in dictionary (with singular/plural fallback)."""
    if tmpl in combined:
        return True
    for variant in plural_variants(tmpl):
        if variant != tmpl and variant in combined:
            return True
    return False


def step1_matched_files(existing):
    """Step 1: Extract EN→JP pairs from line-count-matched poe2db files."""
    print("\n── Step 1: poe2db直接マッチ（行数一致ファイル）──")
    en_files = sorted(glob.glob(os.path.join(HTML_EN_DIR, '*.html')))
    new = {}
    matched_files = 0
    skipped_files = 0

    for en_path in en_files:
        fname = os.path.basename(en_path)
        jp_path = os.path.join(HTML_JP_DIR, fname)
        en_lines = extract_mod_lines(en_path)
        jp_lines = extract_mod_lines(jp_path)

        if len(en_lines) != len(jp_lines) or len(en_lines) == 0:
            skipped_files += 1
            continue

        matched_files += 1
        for en_line, jp_line in zip(en_lines, jp_lines):
            en_t, en_c = templatize(en_line)
            jp_t, jp_c = templatize(jp_line)
            if en_c == jp_c and en_t not in existing and en_t not in new:
                if validate_placeholders(en_t, jp_t):
                    new[en_t] = jp_t

    print(f"  ファイル: {matched_files} 一致 / {skipped_files} 不一致")
    print(f"  新規ペア: {len(new)}")
    return new


def step2_mismatched_files(existing):
    """Step 2: Extract EN→JP pairs from line-count-mismatched poe2db files."""
    print("\n── Step 2: poe2db部分マッチ（行数不一致ファイル）──")
    en_files = sorted(glob.glob(os.path.join(HTML_EN_DIR, '*.html')))
    new = {}
    mismatch_count = 0

    for en_path in en_files:
        fname = os.path.basename(en_path)
        jp_path = os.path.join(HTML_JP_DIR, fname)
        en_lines = extract_mod_lines(en_path)
        jp_lines = extract_mod_lines(jp_path)

        if len(en_lines) == len(jp_lines) or len(en_lines) == 0 or len(jp_lines) == 0:
            continue

        mismatch_count += 1
        en_templates = [(templatize(l), l) for l in en_lines]
        jp_templates = [(templatize(l), l) for l in jp_lines]

        en_by_count = defaultdict(list)
        for (tmpl, count), raw in en_templates:
            en_by_count[count].append((tmpl, raw))
        jp_by_count = defaultdict(list)
        for (tmpl, count), raw in jp_templates:
            jp_by_count[count].append((tmpl, raw))

        for count, en_items in en_by_count.items():
            if count in jp_by_count:
                jp_items = jp_by_count[count]
                if len(en_items) == len(jp_items):
                    for (en_t, _), (jp_t, _) in zip(en_items, jp_items):
                        if en_t not in existing and en_t not in new:
                            if validate_placeholders(en_t, jp_t):
                                new[en_t] = jp_t

    print(f"  不一致ファイル: {mismatch_count}")
    print(f"  新規ペア: {len(new)}")
    return new


def step3_modifier_variants(existing, needed):
    """Step 3: Generate increased/reduced, more/less variants (only for needed templates)."""
    print("\n── Step 3: increased/reduced, more/less バリアント展開 ──")
    new = {}
    for en_key, jp_val in list(existing.items()):
        for word_a, word_b, jp_a, jp_b in MODIFIER_PAIRS:
            if word_a in en_key:
                new_en = en_key.replace(word_a, word_b, 1)
                if new_en in needed and new_en not in existing and new_en not in new:
                    new_jp = jp_val.replace(jp_a, jp_b)
                    if new_jp != jp_val and validate_placeholders(new_en, new_jp):
                        new[new_en] = new_jp
            if word_b in en_key:
                new_en = en_key.replace(word_b, word_a, 1)
                if new_en in needed and new_en not in existing and new_en not in new:
                    new_jp = jp_val.replace(jp_b, jp_a)
                    if new_jp != jp_val and validate_placeholders(new_en, new_jp):
                        new[new_en] = new_jp

    print(f"  新規バリアント: {len(new)}")
    return new


def step4_plural_variants(existing, needed):
    """Step 4: Generate singular/plural variants (only for needed templates)."""
    print("\n── Step 4: singular/plural バリアント展開 ──")
    new = {}
    for en_key, jp_val in list(existing.items()):
        singular_en = en_key
        for plural, singular in PLURAL_TO_SINGULAR:
            singular_en = singular_en.replace(plural, singular)
        if singular_en != en_key and singular_en in needed and singular_en not in existing and singular_en not in new:
            new[singular_en] = jp_val

        plural_en = en_key
        for plural, singular in PLURAL_TO_SINGULAR:
            plural_en = plural_en.replace(singular, plural)
        if plural_en != en_key and plural_en in needed and plural_en not in existing and plural_en not in new:
            new[plural_en] = jp_val

    print(f"  新規バリアント: {len(new)}")
    return new


def step5_cross_variants(existing, modifier_new, plural_new, needed):
    """Step 5: Cross-generate modifier + plural variants (only for needed templates)."""
    print("\n── Step 5: クロスバリアント（modifier × plural）──")
    new = {}

    for en_key, jp_val in list(modifier_new.items()):
        for pv in plural_variants(en_key):
            if pv != en_key and pv in needed and pv not in existing and pv not in new:
                new[pv] = jp_val

    for en_key, jp_val in list(plural_new.items()):
        for word_a, word_b, jp_a, jp_b in MODIFIER_PAIRS:
            if word_a in en_key:
                new_en = en_key.replace(word_a, word_b, 1)
                if new_en in needed and new_en not in existing and new_en not in new:
                    new_jp = jp_val.replace(jp_a, jp_b)
                    if new_jp != jp_val and validate_placeholders(new_en, new_jp):
                        new[new_en] = new_jp
            if word_b in en_key:
                new_en = en_key.replace(word_b, word_a, 1)
                if new_en in needed and new_en not in existing and new_en not in new:
                    new_jp = jp_val.replace(jp_b, jp_a)
                    if new_jp != jp_val and validate_placeholders(new_en, new_jp):
                        new[new_en] = new_jp

    print(f"  新規クロスバリアント: {len(new)}")
    return new


CUSTOM_HEADER = [
    "独自翻訳・自動生成分 (translate_pipeline.py で再生成可能)",
    "Total entries: {total}",
    "手動追加分は ja/stat_descriptions_manual.lua に記載",
]


def step6_write_custom(custom_entries, dry_run=False):
    """Step 6: Write ja/stat_descriptions_custom.lua."""
    print(f"\n── Step 6: ja/stat_descriptions_custom.lua 書き出し ──")
    print(f"  エントリ数: {len(custom_entries)}")

    if dry_run:
        print("  [DRY RUN] 書き込みスキップ")
        return

    write_lua_dict(CUSTOM_LUA, CUSTOM_HEADER, custom_entries)

    print(f"  書き込み完了: {CUSTOM_LUA}")


def step7_coverage_report(all_dict):
    """Step 7: Coverage report."""
    print("\n══════════════════════════════════════")
    print("  カバレッジレポート")
    print("══════════════════════════════════════")

    all_templates = get_all_pob_templates()

    specific_files = glob.glob(os.path.join(SPECIFIC_DIR, "*.lua"))
    specific_hit = 0
    specific_total = 0
    for f in sorted(specific_files):
        for tmpl in extract_pob_templates(f):
            specific_total += 1
            if lookup_with_fallback(tmpl, all_dict):
                specific_hit += 1

    specific_pct = specific_hit / specific_total * 100 if specific_total > 0 else 0
    print(f"\n  Specific Skill ({len(specific_files)} files):")
    print(f"    {specific_hit}/{specific_total} ({specific_pct:.1f}%)")

    gem_templates = extract_pob_templates(GEM_STAT_FILE)
    gem_hit = sum(1 for t in gem_templates if lookup_with_fallback(t, all_dict))
    gem_pct = gem_hit / len(gem_templates) * 100 if gem_templates else 0
    print(f"\n  gem_stat_descriptions:")
    print(f"    {gem_hit}/{len(gem_templates)} ({gem_pct:.1f}%)")

    covered = sum(1 for t in all_templates if lookup_with_fallback(t, all_dict))
    total_pct = covered / len(all_templates) * 100 if all_templates else 0
    missing = sorted(t for t in all_templates if not lookup_with_fallback(t, all_dict))

    print(f"\n  合計 (ユニークテンプレート):")
    print(f"    {covered}/{len(all_templates)} ({total_pct:.1f}%)")
    print(f"    未翻訳: {len(missing)}")

    write_template_list(MISS_FILE, missing)
    print(f"\n  未翻訳リスト: {MISS_FILE}")

    return missing



def main():
    parser = argparse.ArgumentParser(description="統合翻訳パイプライン")
    parser.add_argument("--check", action="store_true", help="カバレッジチェックのみ")
    parser.add_argument("--dry-run", action="store_true", help="書き込みなし")
    parser.add_argument("--with-llm", action="store_true", help="LLM翻訳も実行（要ANTHROPIC_API_KEY）")
    args = parser.parse_args()

    print("═" * 50)
    print("  PoB2 stat翻訳パイプライン")
    print("═" * 50)

    mod_stat = parse_lua_dict(MOD_STAT_LUA)
    verified = parse_lua_dict(VERIFIED_LUA)
    print(f"\n  mod_stat_lines: {len(mod_stat)} entries")
    print(f"  stat_descriptions (poe2db verified): {len(verified)} entries")

    if args.check:
        custom = parse_lua_dict(CUSTOM_LUA)
        manual = parse_lua_dict(MANUAL_LUA)
        print(f"  stat_descriptions_custom: {len(custom)} entries")
        print(f"  stat_descriptions_manual: {len(manual)} entries")
        all_dict = {}
        all_dict.update(mod_stat)
        all_dict.update(verified)
        all_dict.update(custom)
        all_dict.update(manual)
        step7_coverage_report(all_dict)
        return

    manual = parse_lua_dict(MANUAL_LUA)
    print(f"  stat_descriptions_manual: {len(manual)} entries")

    base_dict = {}
    base_dict.update(mod_stat)
    base_dict.update(verified)
    base_dict.update(manual)
    print(f"\n  ベース辞書合計: {len(base_dict)} entries")

    all_pob_templates = get_all_pob_templates()
    print(f"  PoBテンプレート数: {len(all_pob_templates)}")

    step1_new = step1_matched_files(base_dict)

    step2_new = step2_mismatched_files({**base_dict, **step1_new})

    poe2db_dict = {}
    poe2db_dict.update(step1_new)
    poe2db_dict.update(step2_new)
    print(f"\n  poe2db合計: {len(poe2db_dict)} 新規ペア")

    all_so_far = {**base_dict, **poe2db_dict}
    step3_new = step3_modifier_variants(all_so_far, all_pob_templates)

    all_so_far.update(step3_new)
    step4_new = step4_plural_variants(all_so_far, all_pob_templates)

    all_so_far.update(step4_new)
    step5_new = step5_cross_variants(all_so_far, step3_new, step4_new, all_pob_templates)

    custom = {}
    custom.update(poe2db_dict)
    custom.update(step3_new)
    custom.update(step4_new)
    custom.update(step5_new)
    custom.update(manual)  # manual overrides everything

    for key in list(custom.keys()):
        if key in mod_stat or key in verified:
            del custom[key]

    print(f"\n  custom辞書エントリ数: {len(custom)}")

    step6_write_custom(custom, dry_run=args.dry_run)

    all_dict = {}
    all_dict.update(mod_stat)
    all_dict.update(verified)
    all_dict.update(custom)
    missing = step7_coverage_report(all_dict)

    if args.with_llm and missing:
        print(f"\n── Step 8: LLM翻訳 ({len(missing)} テンプレート) ──")
        import subprocess
        llm_script = os.path.join(os.path.dirname(os.path.abspath(__file__)), "llm_translate.py")
        result = subprocess.run(
            [sys.executable, llm_script],
            cwd=REPO
        )
        if result.returncode == 0:
            print("\n── パイプライン再実行（LLM結果を統合）──")
            subprocess.run(
                [sys.executable, __file__],
                cwd=REPO
            )
            return
    elif missing:
        print(f"\n  残り{len(missing)}テンプレートをLLM翻訳するには:")
        print(f"    ANTHROPIC_API_KEY=... python {os.path.basename(__file__)} --with-llm")
        print(f"  または:")
        print(f"    python llm_translate.py --prepare-only  # バッチJSON生成")
        print(f"    # 手動で翻訳結果JSONを作成")
        print(f"    python llm_translate.py --apply results.json")

    print(f"\n{'═' * 50}")
    print(f"  完了")
    print(f"{'═' * 50}")


if __name__ == "__main__":
    main()
