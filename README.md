# Akyris UI

> **Ultra-smooth, glassmorphic Roblox Luau UI library** powered by a real damped spring physics engine, 6 live themes, Command Palette (`Ctrl+K`), JSON config manager, optional Key System, and zero external dependencies.

![Version](https://img.shields.io/badge/version-2.0.0-8b5cf6?style=flat-square)
![Luau](https://img.shields.io/badge/Luau-0.751_verified-38bdf8?style=flat-square)
![Dependencies](https://img.shields.io/badge/dependencies-zero-34d399?style=flat-square)

---

## Highlights

- **Real Damped Spring Physics** — Silky harmonic oscillator springs drive toggle switches, sliding tab indicator pills, dropdown expansion, slider thumbs, drag/resize, and toast slide-ins. The `RenderStepped` loop **auto-sleeps when settled** for **0% idle CPU cost**.
- **6 Handcrafted Live Themes** — Switch instantly between *Obsidian Glass*, *Cyber Violet*, *Midnight Ocean*, *Emerald Frost*, *Crimson Core*, and *Solar Light*, or drag a live **Custom Accent ColorPicker** to re-tint the entire interface in real time.
- **Command Palette (`Ctrl+K`)** — Built-in spotlight search across every tab, section, and element. Select any result to jump straight to that tab and **pulse-highlight** the target control.
- **Zero Broken Assets** — Core chrome, prism logo, checkmarks, chevrons, search icons, close/minimize buttons, and HSV color picker squares are drawn using **pure resolution-independent Roblox UI primitives**.
- **Full JSON Config Manager** — Save, load, delete, list, auto-load, and export JSON configs (serializes booleans, numbers, strings, multi-select arrays, `Color3`, and `Enum.KeyCode`), with automatic in-memory fallback in Studio or sandboxed executors.
- **Built-in Key System** — Optional glassmorphic gate modal with static key lists or custom verification callbacks (e.g. HTTP checks), remember-key caching, attempt limits, shake feedback, and clipboard Get Key button.
- **Stacking Toast Notifications** — Severity-accented glass notifications (`info`, `success`, `warning`, `error`) with animated countdown bars, click-to-dismiss, and optional action buttons.
- **Desktop & Mobile First-Class** — Full mouse & touch drag/resize/scrubbing, responsive `UIScale` auto-adjustment, and a draggable **Floating Minimize Pill**.
- **Safe & Leak-Free** — `cloneref` + `gethui()`/`CoreGui`/`PlayerGui` fallback, isolated `xpcall` callbacks, Maid connection cleanup, and automatic singleton unload on script re-execution.

---

## Quick Start

```lua
local Akyris = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/XxDEMONxX-lab/Akyris-UI/main/AkyrisUI.lua"
))()

local Window = Akyris:CreateWindow({
    Name = "Akyris UI",
    Subtitle = "v2.0",
    Theme = "Obsidian Glass",
    ToggleKey = Enum.KeyCode.RightShift,
    Watermark = true,
    Blur = true,
    AmbientGlow = true,
})

local Home = Window:AddTab({
    Name = "Dashboard",
    Icon = "dashboard",
    Title = "Welcome",
    Description = "Press Ctrl+K to search or RightShift to toggle.",
    Badge = "NEW",
})

local Section = Home:AddSection({ Name = "Controls", Side = "Left" })

Section:AddToggle({
    Name = "Enable Feature",
    Description = "Spring-animated pill switch",
    Default = false,
    Flag = "MyFeature",
    Callback = function(enabled)
        print("Feature:", enabled)
    end,
})

Section:AddSlider({
    Name = "Walk Speed",
    Min = 16,
    Max = 150,
    Increment = 1,
    Default = 24,
    Suffix = " ws",
    Flag = "WalkSpeed",
    Callback = function(value)
        print("Speed:", value)
    end,
})

-- Built-in Settings, Live Theme Picker, Custom Accent & Config Manager tab!
Window:AddSettingsTab("Settings")
Window:LoadAutoConfig()
```

See [`Example.lua`](Example.lua) for a full showcase covering every component.

---

## Themes

| Theme | Accent | Style |
| --- | --- | --- |
| `Obsidian Glass` | `#8B5CF6` Violet | Deep slate dark (default) |
| `Cyber Violet` | `#D946EF` Magenta | Neon synthwave dark |
| `Midnight Ocean` | `#38BDF8` Sky Cyan | Crisp navy dark |
| `Emerald Frost` | `#10B981` Emerald | Botanical dark |
| `Crimson Core` | `#F43F5E` Rose | High-contrast dark |
| `Solar Light` | `#6366F1` Indigo | Clean bright frosted light |

Change theme or accent at runtime:

```lua
Window.Theme:SetTheme("Midnight Ocean", true)
Window.Theme:SetAccent(Color3.fromRGB(56, 189, 248))
Window.Theme:SetTransparency(0.12)
```

---

## Components API

All components can be created on a `Section` (`Section:AddX(...)`) or directly on a `Tab` (`Tab:AddX(...)`).

| Component | Highlights |
| --- | --- |
| `AddLabel` | Text/RichText label with optional icon and live `:Set(text, color)` |
| `AddDivider` | Clean hairline divider with optional centered label |
| `AddParagraph` | Card with title, RichText body, optional `Badge` or `CopyText` button |
| `AddButton` | Ripple click effect, `Style` (`default`, `primary`, `danger`, `success`), optional `HoldDuration` hold-to-confirm |
| `AddToggle` | Spring pill switch, glow halo, squash-stretch feel, `Locked`, `Flag` |
| `AddSlider` | Smooth drag track, floating live value tooltip, editable numeric input box, decimal `Increment`, `Suffix` |
| `AddDropdown` | Single or `Multi` select, auto-enabled live search (`>5` items), spring expand, dynamic `:Refresh(items)` |
| `AddInput` | Styled TextBox with `Numeric`, `EnterOnly`, `OnChange`, `ClearOnFocus` |
| `AddKeybind` | Records keyboard & mouse buttons (`Toggle`, `Hold`, `Always`), `Esc` cancel, `Backspace` clear |
| `AddColorPicker` | Pure-gradient HSV square, Hue bar, live hex badge + editable hex input, Rainbow toggle |

### Flags vs. Element APIs

Akyris UI keeps live values and element controls cleanly separated so they never overwrite each other:

```lua
local speed = Akyris.Flags.WalkSpeed       -- raw value (e.g. 24)
Akyris.Elements.WalkSpeed:Set(60)          -- control API (:Get / :Set / :SetVisible)
```

### Window Methods

- `Window:AddCategory(text)` — Add a sidebar group header
- `Window:AddTab({ Name, Icon, Title, Description, Badge, Columns })`
- `Window:AddSettingsTab(tabName?)` — One-line appearance + config manager tab
- `Window:Notify({ Title, Content, Type, Duration, Action })`
- `Window:Dialog({ Title, Content, Buttons })`
- `Window:SetVisible(bool)` / `Window:Toggle()` / `Window:Minimize()` / `Window:Restore()`
- `Window:SetScale(scale)` / `Window:SetWatermark(bool)` / `Window:SetAmbientGlow(bool)`
- `Window:LoadAutoConfig()` / `Window:Destroy()`

---

## Project Structure

```text
Akyris-UI/
├── AkyrisUI.lua            # Bundled single-file release (loadstring-ready)
├── Example.lua             # Full feature showcase script
├── README.md
├── scripts/
│   └── build.py            # Deterministic bundler (src/ → AkyrisUI.lua)
└── src/
    ├── Akyris.lua          # Window shell, sidebar, command palette, dialogs, settings tab
    ├── core/
    │   ├── Services.lua    # Executor-safe services, Signal, Maid, instance builder
    │   ├── Animation.lua   # Damped spring physics, tweens, ripple, shake, pulse highlight
    │   ├── Icons.lua       # Pure geometric UI primitives & Akyris crystal prism emblem
    │   └── Themes.lua      # 6 handcrafted themes + reactive live theme manager
    ├── features/
    │   ├── DragResize.lua  # Smooth damped drag & corner resize (mouse + touch)
    │   ├── Config.lua      # JSON config serializer, auto-load, clipboard export
    │   ├── Notify.lua      # Stacking toast notification engine
    │   └── KeySystem.lua   # Optional animated key verification modal
    └── components/
        ├── Basic.lua       # Label, Divider, Paragraph, Button, Toggle
        └── Interactive.lua # Slider, Dropdown, Input, Keybind, ColorPicker
```

To rebuild the single-file bundle after editing modules inside `src/`:

```bash
python3 scripts/build.py
```

---

## Verification

Every source file, `AkyrisUI.lua`, and `Example.lua` has been compiled and verified with the official **Luau 0.751** toolchain (`luau-compile`), and executed end-to-end against a headless mock Roblox runtime testing all components, spring ticks, live themes, config save/load/auto-load, notifications, dialogs, minimize/restore, singleton cleanup, and full teardown with zero errors or warnings.

---

## License

MIT — feel free to use, customize, and build awesome scripts with Akyris UI.
