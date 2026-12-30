# Akyris Hub UI

> **Private internal UI framework exclusively for Akyris Hub Roblox Lua / Luau scripts.**
> Not intended for public distribution or third-party use.

![Version](https://img.shields.io/badge/version-2.1.0-8b5cf6?style=flat-square)
![Scope](https://img.shields.io/badge/scope-Akyris_Hub_Internal-f43f5e?style=flat-square)
![Luau](https://img.shields.io/badge/Luau-0.751_verified-38bdf8?style=flat-square)
![Dependencies](https://img.shields.io/badge/dependencies-zero-34d399?style=flat-square)

---

## Core Capabilities

- **Damped Spring Physics Engine** — Zero-idle-CPU `RenderStepped` harmonic oscillator springs powering switches, sliding tab indicator bar, collapsible sidebar rail, segmented pills, progress bars, dropdown expansion, slider thumbs, drag/resize, and toast slide-ins.
- **6 Live Themes + Custom Accent** — *Obsidian Glass*, *Cyber Violet*, *Midnight Ocean*, *Emerald Frost*, *Crimson Core*, and *Solar Light* with real-time reactive property binding.
- **Command Palette (`Ctrl+K`) with Auto-Scroll** — Instant spotlight search across every tab/section/element, smoothly scrolling off-screen matches into view before pulse-highlighting them.
- **Collapsible Icon-Only Sidebar Rail** — Spring-toggle between `190px` full sidebar and `58px` icon strip with hover tooltips.
- **Active Keybinds HUD Overlay** — Draggable floating glass panel listing every active `Toggle` / `Hold` keybind live.
- **Inline Toggle Attachments** — Attach compact keybind pills (`Toggle:AddKeybind`) and color swatches (`Toggle:AddColorPicker`) directly inside a toggle row.
- **Reactive `DependsOn` Visibility** — Automatically show/hide controls based on another flag or predicate function.
- **Hover Tooltip System** — Delayed floating glass tooltips on any element via `Tooltip = "..."`.
- **Full JSON Config Manager** — Save, load, delete, list, auto-load, export, and **import** JSON configs (supports `Color3`, `Enum.KeyCode`, arrays, and in-memory fallback).
- **Optional Key System** — Glassmorphic gate modal with `KeySystem.ClearSavedKey()`, custom verify callbacks, caching, attempt limits, and shake feedback.
- **Dual Output Builds** — Readable `AkyrisUI.lua` + lexer-safe stripped `AkyrisUI.min.lua` for fast `HttpGet` loads.
- **Roblox Studio / Rojo Ready** — Includes `default.project.json` for optional Studio workflows.
- **Automated Luau CI** — `.github/workflows/verify.yml` rebuilds bundles and compile-checks every module on every push to `main`.

---

## Internal Usage (Akyris Hub Scripts Only)

```lua
-- Fast compact build (recommended for production Akyris Hub scripts)
local Akyris = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/XxDEMONxX-lab/Akyris-UI/main/AkyrisUI.min.lua"
))()

-- Readable build (debugging)
-- .../AkyrisUI.lua

local Window = Akyris:CreateWindow({
    Name = "Akyris Hub",
    Subtitle = "v2.1",
    Theme = "Obsidian Glass",
    ToggleKey = Enum.KeyCode.RightShift,
    Watermark = true,
    KeybindHUD = true,
    Blur = true,
    AmbientGlow = true,
    ConfigFolder = "AkyrisHub/MyScript",
})
```

### Quick Component Reference

| Component | Key Options |
| --- | --- |
| `AddToggle` | `Default`, `Flag`, `DependsOn`, `Tooltip`, plus `:AddKeybind()` & `:AddColorPicker()` inline |
| `AddSlider` | `Min`, `Max`, `Increment`, `Suffix`, `Default`, `Flag`, `DependsOn`, `Tooltip` |
| `AddDropdown` | `Options`, `Multi`, `Searchable`, `AllowEmpty`, `:Refresh(items)` |
| `AddSegmented` | `Options`, `Default`, `Flag`, `Callback` (animated sliding pill selector) |
| `AddProgressBar` | `Value`, `Max`, `ShowPercent`, `Color`, `:Set(val, max, text)` |
| `AddStatCard` | `Value`, `Delta`, `Icon`, `Color`, `:Set(val, delta, deltaColor)` |
| `AddColorPicker` | `Default`, `Alpha`, `DefaultAlpha`, `Presets`, Hex input, Rainbow mode |
| `AddKeybind` | `Default`, `Mode` (`Toggle` / `Hold` / `Always`), auto-wired to `KeybindHUD` |
| `AddInput` | `Placeholder`, `Numeric`, `EnterOnly`, `OnChange` |
| `AddButton` | `Style` (`default`/`primary`/`danger`/`success`), `HoldDuration`, ripple wave |
| `AddParagraph` | `Title`, `Content` (RichText), `Badge`, `CopyText` |
| `AddLabel` / `AddDivider` | Dynamic status text and section separators |

### Separate Value Flags vs. Control APIs

```lua
local speed = Akyris.Flags.WalkSpeed       -- raw value
Akyris.Elements.WalkSpeed:Set(60)          -- control API
Window.OnFlagChanged:Connect(function(flag, value)
    -- react globally to any flag change
end)
```

---

## Rebuilding Bundles

```bash
python3 scripts/build.py
```

Outputs both `AkyrisUI.lua` and `AkyrisUI.min.lua`.

---

## Repository Notice

**Private / Internal Use Only.** This codebase is tailored exclusively for **Akyris Hub** Roblox Lua scripts. All rights reserved.
