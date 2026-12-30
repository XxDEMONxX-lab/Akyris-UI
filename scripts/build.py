#!/usr/bin/env python3
"""Bundles src/ modules into a single-file, zero-dependency AkyrisUI.lua release."""

from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "src"
OUT = ROOT / "AkyrisUI.lua"

MODULES = [
    ("core/Services", SRC / "core/Services.lua"),
    ("core/Animation", SRC / "core/Animation.lua"),
    ("core/Icons", SRC / "core/Icons.lua"),
    ("core/Themes", SRC / "core/Themes.lua"),
    ("features/DragResize", SRC / "features/DragResize.lua"),
    ("features/Config", SRC / "features/Config.lua"),
    ("features/Notify", SRC / "features/Notify.lua"),
    ("features/KeySystem", SRC / "features/KeySystem.lua"),
    ("components/Basic", SRC / "components/Basic.lua"),
    ("components/Interactive", SRC / "components/Interactive.lua"),
    ("Akyris", SRC / "Akyris.lua"),
]

HEADER = '''--[[
    ╔══════════════════════════════════════════════════════════════╗
    ║                         AKYRIS UI                            ║
    ║      Ultra-Smooth, Glassmorphic Roblox Luau UI Library       ║
    ║                      Version 2.0.0                           ║
    ║                                                              ║
    ║  Features:                                                   ║
    ║   • Real damped spring physics engine (zero idle CPU)        ║
    ║   • 6 handcrafted live themes + custom accent ColorPicker    ║
    ║   • Command Palette (Ctrl+K) with pulse-highlight jump       ║
    ║   • Stacking glass toast notifications w/ progress bars      ║
    ║   • Full JSON Config Manager (auto-load, export, fallback)   ║
    ║   • Optional animated Key System gate modal                  ║
    ║   • Floating Watermark (FPS/Ping/Clock) & Mini Toggle Pill   ║
    ║   • Dual-column responsive layout + PC & Mobile touch ready  ║
    ║   • Pure geometric UI primitives (zero broken asset IDs)     ║
    ║                                                              ║
    ║  Usage:                                                      ║
    ║   local Akyris = loadstring(game:HttpGet(                    ║
    ║     "https://raw.githubusercontent.com/XxDEMONxX-lab/        ║
    ║      Akyris-UI/main/AkyrisUI.lua"))()                        ║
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
        error("[Akyris UI] Missing internal module: " .. tostring(name), 2)
    end
    local result = loader(__AkyrisRequire)
    __AkyrisCache[name] = result
    return result
end
'''

def build() -> None:
    parts = [HEADER.rstrip(), ""]
    for mod_name, path in MODULES:
        if not path.exists():
            raise FileNotFoundError(f"Missing module file: {path}")
        content = path.read_text(encoding="utf-8").strip()
        indented = "\n".join(("    " + line if line else "") for line in content.splitlines())
        parts.append(f'-- ── Module: {mod_name} ─────────────────────────────────────────')
        parts.append(f'__AkyrisModules["{mod_name}"] = function(require)')
        parts.append(indented)
        parts.append("end")
        parts.append("")

    parts.append('return __AkyrisRequire("Akyris")')
    parts.append("")

    bundle = "\n".join(parts)
    OUT.write_text(bundle, encoding="utf-8")
    lines = bundle.count("\n")
    kb = len(bundle.encode("utf-8")) / 1024
    print(f"Built {OUT.name}: {len(MODULES)} modules, {lines} lines, {kb:.1f} KB")

if __name__ == "__main__":
    build()
