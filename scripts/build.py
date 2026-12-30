#!/usr/bin/env python3
"""Bundles src/ into both readable AkyrisUI.lua and compact AkyrisUI.min.lua."""

from pathlib import Path
import re

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "src"
OUT_FULL = ROOT / "AkyrisUI.lua"
OUT_MIN = ROOT / "AkyrisUI.min.lua"

MODULES = [
    ("core/Services", SRC / "core/Services.lua"),
    ("core/Animation", SRC / "core/Animation.lua"),
    ("core/Icons", SRC / "core/Icons.lua"),
    ("core/Themes", SRC / "core/Themes.lua"),
    ("features/DragResize", SRC / "features/DragResize.lua"),
    ("features/Config", SRC / "features/Config.lua"),
    ("features/Notify", SRC / "features/Notify.lua"),
    ("features/KeySystem", SRC / "features/KeySystem.lua"),
    ("features/Tooltip", SRC / "features/Tooltip.lua"),
    ("features/KeybindHUD", SRC / "features/KeybindHUD.lua"),
    ("components/Helpers", SRC / "components/Helpers.lua"),
    ("components/Basic", SRC / "components/Basic.lua"),
    ("components/Interactive", SRC / "components/Interactive.lua"),
    ("components/Extras", SRC / "components/Extras.lua"),
    ("Akyris", SRC / "Akyris.lua"),
]

HEADER = '''--[[
    ╔══════════════════════════════════════════════════════════════╗
    ║                       AKYRIS HUB UI                          ║
    ║        Private Internal Roblox Luau UI Library               ║
    ║            Exclusively for Akyris Hub (Not Public)           ║
    ║                      Version 2.1.0                           ║
    ╚══════════════════════════════════════════════════════════════╝
]]

local __AkyrisModules = {}
local __AkyrisCache = {}

local function __AkyrisRequire(name)
    if __AkyrisCache[name] ~= nil then
        return __AkyrisCache[name]
    end
    local loader = __AkyrisModules[name]
    if not loader then
        error("[Akyris Hub UI] Missing internal module: " .. tostring(name), 2)
    end
    local result = loader(__AkyrisRequire)
    __AkyrisCache[name] = result
    return result
end
'''

MIN_HEADER = '-- Akyris Hub UI v2.1.0 (Private / Internal — Akyris Hub Only)\n'

def strip_lua_comments_and_compact(code: str) -> str:
    """Safe Luau lexer-aware comment stripper & whitespace compactor.
    Preserves string literals (single, double, and long [[...]] strings)."""
    out = []
    i = 0
    n = len(code)

    while i < n:
        c = code[i]
        # String literal "..." or '...'
        if c in ('"', "'"):
            quote = c
            j = i + 1
            while j < n:
                if code[j] == "\\":
                    j += 2
                    continue
                if code[j] == quote:
                    j += 1
                    break
                j += 1
            out.append(code[i:j])
            i = j
            continue

        # Comment --[[ ... ]] or -- ...
        if c == "-" and i + 1 < n and code[i + 1] == "-":
            if i + 3 < n and code[i + 2] == "[" and code[i + 3] in ("[", "="):
                m = re.match(r"\[(=*)\[", code[i + 2:])
                if m:
                    eq = m.group(1)
                    close_pat = "]" + eq + "]"
                    end_idx = code.find(close_pat, i + 2 + len(m.group(0)))
                    if end_idx != -1:
                        i = end_idx + len(close_pat)
                        out.append("\n")
                        continue
            # Single-line comment
            nl = code.find("\n", i + 2)
            i = n if nl == -1 else nl
            continue

        # Long bracket string [[ ... ]]
        if c == "[" and i + 1 < n and code[i + 1] in ("[", "="):
            m = re.match(r"\[(=*)\[", code[i:])
            if m:
                eq = m.group(1)
                close_pat = "]" + eq + "]"
                end_idx = code.find(close_pat, i + len(m.group(0)))
                if end_idx != -1:
                    end_pos = end_idx + len(close_pat)
                    out.append(code[i:end_pos])
                    i = end_pos
                    continue

        out.append(c)
        i += 1

    # Strip leading/trailing whitespace on each line and drop blank lines
    compact_lines = []
    for line in "".join(out).splitlines():
        stripped = line.strip()
        if stripped:
            compact_lines.append(stripped)
    return "\n".join(compact_lines)


def build() -> None:
    full_parts = [HEADER.rstrip(), ""]
    min_parts = [
        MIN_HEADER.rstrip(),
        "local __M,__C={},{}",
        "local function __R(n) if __C[n]~=nil then return __C[n] end local l=__M[n] if not l then error('[Akyris Hub UI] Missing: '..tostring(n),2) end local r=l(__R) __C[n]=r return r end",
    ]

    for mod_name, path in MODULES:
        if not path.exists():
            raise FileNotFoundError(f"Missing module file: {path}")
        content = path.read_text(encoding="utf-8").strip()
        indented = "\n".join(("    " + line if line else "") for line in content.splitlines())
        full_parts.append(f'-- ── Module: {mod_name} ─────────────────────────────────────────')
        full_parts.append(f'__AkyrisModules["{mod_name}"] = function(require)')
        full_parts.append(indented)
        full_parts.append("end")
        full_parts.append("")

        stripped = strip_lua_comments_and_compact(content)
        min_parts.append(f'__M["{mod_name}"]=function(require)\n{stripped}\nend')

    full_parts.append('return __AkyrisRequire("Akyris")')
    full_parts.append("")
    min_parts.append('return __R("Akyris")')
    min_parts.append("")

    full_bundle = "\n".join(full_parts)
    min_bundle = "\n".join(min_parts)

    OUT_FULL.write_text(full_bundle, encoding="utf-8")
    OUT_MIN.write_text(min_bundle, encoding="utf-8")

    f_kb = len(full_bundle.encode("utf-8")) / 1024
    m_kb = len(min_bundle.encode("utf-8")) / 1024
    savings = (1 - m_kb / f_kb) * 100
    print(f"Built {OUT_FULL.name}: {len(MODULES)} modules, {full_bundle.count(chr(10))} lines, {f_kb:.1f} KB")
    print(f"Built {OUT_MIN.name}: {min_bundle.count(chr(10))} lines, {m_kb:.1f} KB ({savings:.1f}% smaller)")


if __name__ == "__main__":
    build()
