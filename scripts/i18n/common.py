import os
import re

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(REPO, "src")
LOCALE_JA = os.path.join(SRC, "Locales", "ja")
MOD_STAT_LUA = os.path.join(LOCALE_JA, "mod_stat_lines.lua")
VERIFIED_LUA = os.path.join(LOCALE_JA, "stat_descriptions.lua")
CUSTOM_LUA = os.path.join(LOCALE_JA, "stat_descriptions_custom.lua")
MANUAL_LUA = os.path.join(LOCALE_JA, "stat_descriptions_manual.lua")

STAT_DESC_DIR = os.path.join(SRC, "Data", "StatDescriptions")
SPECIFIC_DIR = os.path.join(STAT_DESC_DIR, "Specific_Skill_Stat_Descriptions")
GEM_STAT_FILE = os.path.join(STAT_DESC_DIR, "gem_stat_descriptions.lua")
GEMS_LUA = os.path.join(SRC, "Data", "Gems.lua")

CACHE_DIR = os.environ.get("POE2DB_CACHE", os.path.join(REPO, "tmp", "poe2db"))
HTML_EN_DIR = os.path.join(CACHE_DIR, "html_en")
HTML_JP_DIR = os.path.join(CACHE_DIR, "html_jp")
MISS_FILE = os.path.join(CACHE_DIR, "remaining_miss.txt")

_LUA_STRING = r'"((?:[^"\\]|\\.)*)"'
_ENTRY = re.compile(r'\s*\[' + _LUA_STRING + r'\]\s*=\s*' + _LUA_STRING + r',?\s*$')
_UNESCAPE = {"n": "\n", "\\": "\\", '"': '"'}


def unescape_lua(s):
    return re.sub(r'\\(.)', lambda m: _UNESCAPE.get(m.group(1), m.group(0)), s)


def escape_lua(s):
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def parse_lua_dict(path):
    d = {}
    if not os.path.exists(path):
        return d
    with open(path, "r", encoding="utf-8") as f:
        for line in f:
            m = _ENTRY.match(line)
            if m:
                d[unescape_lua(m.group(1))] = unescape_lua(m.group(2))
    return d


def write_lua_dict(path, header_lines, entries):
    with open(path, "w", encoding="utf-8") as f:
        for line in header_lines:
            f.write("-- " + line.format(total=len(entries)) + "\n")
        f.write("\nreturn {\n")
        for key in sorted(entries):
            f.write(f'\t["{escape_lua(key)}"] = "{escape_lua(entries[key])}",\n')
        f.write("}\n")


def write_template_list(path, templates):
    with open(path, "w", encoding="utf-8") as f:
        for t in templates:
            f.write(t.replace("\n", "\\n") + "\n")


def read_template_list(path):
    with open(path, "r", encoding="utf-8") as f:
        return [line.rstrip("\n").replace("\\n", "\n") for line in f if line.strip()]


def validate_placeholders(en_template, jp_template):
    en_phs = set(re.findall(r'\{\d+\}', en_template))
    jp_phs = set(re.findall(r'\{\d+\}', jp_template))
    return jp_phs <= en_phs
