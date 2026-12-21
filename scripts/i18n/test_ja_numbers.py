import os, re, sys, unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import LOCALE_JA, parse_lua_dict
from fetch_and_build import templatize

PLACEHOLDER = re.compile(r'\{\d+\}')
GLUED = re.compile(r'[\d.]+\{\d+\}|\{\d+\}[\d.]+')
DICTS = ["stat_descriptions", "stat_descriptions_custom", "stat_descriptions_manual", "mod_stat_lines"]


class TemplatizeJapanese(unittest.TestCase):
    """数字の前がひらがなでも、数字を丸ごと {N} にする (1 字目が型に残ると 30 が 330% と出る)"""

    def test_whole_number_after_hiragana_becomes_one_placeholder(self):
        cases = {
            "最大値が30%上昇する": ("最大値が{0}%上昇する", ["30"]),
            "半径は1.8m": ("半径は{0}m", ["1.8"]),
            "ダメージの70%": ("ダメージの{0}%", ["70"]),
            "クールダウンは8秒": ("クールダウンは{0}秒", ["8"]),
        }
        for text, want in cases.items():
            self.assertEqual(templatize(text), want, text)

    def test_period_after_percent_is_not_a_number(self):
        self.assertEqual(templatize("Gain 200%."), ("Gain {0}%.", ["200"]))

    def test_digits_after_letters_stay_text_but_units_after_numbers_do_not_block(self):
        self.assertEqual(templatize("x2 Level3 deals 5 damage within 4m"),
                         ("x2 Level3 deals {0} damage within {1}m", ["5", "4"]))


class JaDictionaryNumbers(unittest.TestCase):
    """訳の値で {N} に数字がくっついていない (くっつくと、入る数の前後に余計な数字が出る)"""

    def test_no_digit_glued_to_placeholder_unless_english_has_it(self):
        bad = []
        for name in DICTS:
            for key, value in parse_lua_dict(os.path.join(LOCALE_JA, name + ".lua")).items():
                if GLUED.search(value) and not GLUED.search(key):
                    bad.append(f"{name}: {key} => {value}")
        self.assertEqual(bad, [], f"{len(bad)} 行:\n" + "\n".join(bad[:10]))

    def test_every_english_placeholder_is_kept_in_japanese(self):
        """英語の {N} が訳に無いと、ジェムの数ではなく訳に書きこまれた数が出る (Hourglass の 10 秒が 8 秒になる)"""
        bad = []
        for name in DICTS:
            for key, value in parse_lua_dict(os.path.join(LOCALE_JA, name + ".lua")).items():
                if set(PLACEHOLDER.findall(key)) - set(PLACEHOLDER.findall(value)):
                    bad.append(f"{name}: {key} => {value}")
        self.assertEqual(bad, [], f"{len(bad)} 行:\n" + "\n".join(bad[:10]))


if __name__ == "__main__":
    unittest.main()
