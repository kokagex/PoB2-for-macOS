import os, sys, tempfile, unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import escape_lua, parse_lua_dict, unescape_lua, validate_placeholders, write_lua_dict

TRICKY = {
    "Fires a bolt every {0} second, and when you\ncast a Spell": "{0}秒ごとに\n呪文",
    'Quoted "word" and back\\slash': '「語」と\\',
    " leading space kept": " 先頭の空白",
}


class LuaDictRoundTrip(unittest.TestCase):
    def test_write_then_parse_returns_the_same_strings_without_growing_backslashes(self):
        with tempfile.TemporaryDirectory() as d:
            path = os.path.join(d, "dict.lua")
            entries = dict(TRICKY)
            for _ in range(3):
                write_lua_dict(path, ["Total entries: {total}"], entries)
                entries = parse_lua_dict(path)
            self.assertEqual(entries, TRICKY)
            text = open(path, encoding="utf-8").read()
            self.assertIn("-- Total entries: 3\n", text)
            self.assertNotIn("\\\\n", text)

    def test_unescape_reverses_escape_and_leaves_unknown_escapes(self):
        for s in TRICKY:
            self.assertEqual(unescape_lua(escape_lua(s)), s)
        self.assertEqual(unescape_lua("a\\tb"), "a\\tb")

    def test_lines_that_are_not_entries_are_ignored(self):
        with tempfile.TemporaryDirectory() as d:
            path = os.path.join(d, "dict.lua")
            with open(path, "w", encoding="utf-8") as f:
                f.write('-- ["comment"] = "x",\nreturn {\n\t["a"] = "b",\n\t["broken = "c",\n}\n')
            self.assertEqual(parse_lua_dict(path), {"a": "b"})


class ValidatePlaceholders(unittest.TestCase):
    def test_translation_may_drop_but_not_invent_placeholders(self):
        self.assertTrue(validate_placeholders("{0} to {1}", "{1}から{0}"))
        self.assertTrue(validate_placeholders("{0} to {1}", "{0}"))
        self.assertFalse(validate_placeholders("{0} times", "{0}回{1}"))


if __name__ == "__main__":
    unittest.main()
