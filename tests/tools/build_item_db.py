#!/usr/bin/env python3
"""Build auxForever/data/ending_stats.lua from SavedVariables/auxForever.lua.

Extracts account_data.ending_stats.entries captured during Full scans and
merges them into a compact, lazily parsed Lua table shipped with auxForever.

Usage:
    python3 tests/tools/build_item_db.py "/Applications/World of Warcraft/_forever_/WTF/Account/<acct>/SavedVariables/auxForever.lua"
"""

from __future__ import annotations

import argparse
from collections import defaultdict
from pathlib import Path
import re
import sys

REPO_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_OUT = REPO_ROOT / "auxForever" / "data" / "ending_stats.lua"

SV_ENTRY_RE = re.compile(
    r'\["(\d+:\d+:[^"]+)"\]\s*=\s*\{\s*\["at"\]\s*=\s*\d+,\s*\["stats"\]\s*=\s*\{([^}]*)\}',
    re.S,
)
SV_STAT_RE = re.compile(r'\["([^"]+)"\]\s*=\s*(-?[\d.]+)')
LUA_KEY_RE = re.compile(r'\[\s*(\d+)\s*\]\s*=\s*"((?:[^"\\]|\\.)*)"')
LUA_ITEM_RE = re.compile(r'\["(\d+:\d+)"\]\s*=\s*"((?:[^"\\]|\\.)*)"')

DELIMITERS = ("\t", "|", ";", "\n", "\r")


def format_num(raw: str) -> str:
    val = float(raw)
    if val.is_integer():
        return str(int(val))
    text = f"{val:.2f}".rstrip("0").rstrip(".")
    return "0" if text == "-0" else text


def lua_unescape(text: str) -> str:
    out: list[str] = []
    i = 0
    n = len(text)
    while i < n:
        ch = text[i]
        if ch == "\\" and i + 1 < n:
            nxt = text[i + 1]
            if nxt == "t":
                out.append("\t")
            elif nxt == "n":
                out.append("\n")
            elif nxt == "r":
                out.append("\r")
            elif nxt == "\\":
                out.append("\\")
            elif nxt == '"':
                out.append('"')
            else:
                out.append(nxt)
            i += 2
        else:
            out.append(ch)
            i += 1
    return "".join(out)


def lua_escape(text: str) -> str:
    return (
        text.replace("\\", "\\\\")
        .replace('"', '\\"')
        .replace("\t", "\\t")
        .replace("\n", "\\n")
        .replace("\r", "\\r")
    )


def parse_existing_db(path: Path) -> dict[tuple[str, str, str], dict[str, str]]:
    text = path.read_text(encoding="utf-8", errors="replace").replace("\r\n", "\n")
    keys_start = text.find("M.KEYS")
    items_start = text.find("M.ITEMS")
    if keys_start == -1 or items_start == -1:
        return {}

    code_to_key: dict[str, str] = {}
    for m in LUA_KEY_RE.finditer(text[keys_start:items_start]):
        code_to_key[m.group(1)] = lua_unescape(m.group(2))

    entries: dict[tuple[str, str, str], dict[str, str]] = {}
    for m in LUA_ITEM_RE.finditer(text[items_start:]):
        group_key = m.group(1)
        item_id, ilvl = group_key.split(":", 1)
        packed = lua_unescape(m.group(2))
        if "\t" not in packed:
            continue
        lcp, rest = packed.split("\t", 1)
        for rec in rest.split(";"):
            if "|" not in rec:
                continue
            suf, stats_str = rec.split("|", 1)
            name = lcp + suf
            stats: dict[str, str] = {}
            for pair in stats_str.split():
                if "=" not in pair:
                    continue
                code, val = pair.split("=", 1)
                stat_key = code_to_key.get(code)
                if stat_key:
                    stats[stat_key] = val
            if stats:
                entries[(item_id, ilvl, name)] = stats
    return entries


def parse_saved_variables(path: Path) -> dict[tuple[str, str, str], dict[str, str]]:
    text = path.read_text(encoding="utf-8", errors="replace").replace("\r\n", "\n")
    idx = text.find('["ending_stats"]')
    if idx == -1:
        return {}
    eidx = text.find('["entries"]', idx)
    if eidx == -1:
        return {}
    sub = text[eidx:]
    entries: dict[tuple[str, str, str], dict[str, str]] = {}
    for m in SV_ENTRY_RE.finditer(sub):
        full_key = m.group(1)
        parts = full_key.split(":", 2)
        if len(parts) != 3:
            continue
        item_id, ilvl, name = parts
        if any(d in name for d in DELIMITERS):
            continue
        stats: dict[str, str] = {}
        for sk, sv in SV_STAT_RE.findall(m.group(2)):
            if any(d in sk for d in DELIMITERS):
                continue
            stats[sk] = format_num(sv)
        if stats:
            entries[(item_id, ilvl, name)] = stats
    return entries


def build_lua(entries: dict[tuple[str, str, str], dict[str, str]]) -> str:
    stat_counts: dict[str, int] = defaultdict(int)
    groups: dict[tuple[str, str], list[tuple[str, dict[str, str]]]] = defaultdict(list)

    for (item_id, ilvl, name), stats in entries.items():
        groups[(item_id, ilvl)].append((name, stats))
        for sk in stats:
            stat_counts[sk] += 1

    sorted_keys = sorted(stat_counts.keys(), key=lambda k: (-stat_counts[k], k))
    code_map = {k: i + 1 for i, k in enumerate(sorted_keys)}

    out: list[str] = [
        "select(2, ...) 'aux.data.ending_stats'",
        "",
        "-- Generated by tests/tools/build_item_db.py from Full scan ending_stats (C_Item.GetItemStats).",
        "-- Re-run after a Full scan to merge new or updated endings:",
        '--   python3 tests/tools/build_item_db.py "/Applications/World of Warcraft/_forever_/WTF/Account/<acct>/SavedVariables/auxForever.lua"',
        "",
        f"M.count = {len(entries)}",
        "M.KEYS = {",
    ]
    for k in sorted_keys:
        out.append(f'    [{code_map[k]}] = "{lua_escape(k)}",')
    out.append("}")
    out.append("M.ITEMS = {")

    for item_id, ilvl in sorted(groups.keys(), key=lambda g: (int(g[0]), int(g[1]))):
        items = sorted(groups[(item_id, ilvl)], key=lambda x: x[0])
        if len(items) > 1:
            lcp = items[0][0]
            for name, _ in items[1:]:
                while lcp and not name.startswith(lcp):
                    lcp = lcp[:-1]
        else:
            lcp = ""
        recs: list[str] = []
        for name, stats in items:
            suf = name[len(lcp):]
            stat_pairs = " ".join(
                f"{code_map[sk]}={stats[sk]}"
                for sk in sorted(stats.keys(), key=lambda s: code_map[s])
            )
            recs.append(f"{suf}|{stat_pairs}")
        packed = f"{lcp}\t" + ";".join(recs)
        out.append(f'["{item_id}:{ilvl}"]="{lua_escape(packed)}",')

    out.append("}")
    out.append("")
    return "\n".join(out)


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description="Generate auxForever/data/ending_stats.lua")
    parser.add_argument("inputs", nargs="+", type=Path, help="SavedVariables/auxForever.lua file(s)")
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT, help="Output Lua file path")
    parser.add_argument("--no-merge", action="store_true", help="Overwrite instead of merging existing output")
    args = parser.parse_args(argv)

    merged: dict[tuple[str, str, str], dict[str, str]] = {}
    if not args.no_merge and args.out.exists():
        merged.update(parse_existing_db(args.out))

    before = len(merged)
    for src in args.inputs:
        if not src.exists():
            print(f"error: input file not found: {src}", file=sys.stderr)
            return 1
        parsed = parse_saved_variables(src)
        merged.update(parsed)
        print(f"Read {len(parsed)} entries from {src}")

    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(build_lua(merged), encoding="utf-8")
    print(f"Wrote {len(merged)} entries ({len(merged) - before:+d}) to {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
