# AGENTS.md — Task-Tapper Project Guide

## Overview

**Task-Tapper** is a Windows desktop mascot application (inspired by Bongo Cat and Wuthering Waves Tappo) featuring 2D pixel-art Kuromi tapping a keyboard in real time as you type and click anywhere on your PC, paired with a cozy Kuromi-themed customization studio and a 1-hour / 30-minute task check-in system.

- **Frontend & App Runtime:** Godot Engine `4.7.2` (GDScript, `GL Compatibility` renderer, per-pixel transparent overlay window, native `StatusIndicator` Windows system tray icon).
- **Global Input Hook:** Minimal headless Rust binary (`native_hook/` → `bin/input-hook.exe`, using `windows` crate `0.58`) that captures Win32 `WH_KEYBOARD_LL` and `WH_MOUSE_LL` events globally and streams 6-byte packets to Godot over localhost UDP.

---

## Repository Structure

```text
c:\Users\comba\Documents\Task\
├── assets/                     # 1024x1024 transparent pixel-art PNG sprites (+ .import files)
│   ├── kuromi_idle.png         # Classic Kuromi (both paws raised)
│   ├── kuromi_right_hit.png    # Classic Kuromi (right paw tapping left keys)
│   ├── kuromi_left_hit.png     # Classic Kuromi (left paw tapping right keys)
│   ├── kuromi_dino_*.png       # Green Dinosaur costume (idle, right_hit, left_hit)
│   └── kuromi_spidey_*.png     # Spider-Man costume (idle, right_hit, left_hit)
├── bin/
│   └── input-hook.exe          # Prebuilt release Rust hook binary (embedded in exported .exe)
├── dist/                       # Gitignored build output (dist/Task-Tapper.exe)
├── native_hook/
│   ├── Cargo.toml
│   ├── Cargo.lock
│   └── src/main.rs             # Win32 WH_KEYBOARD_LL + WH_MOUSE_LL -> UDP sender
├── scenes/
│   ├── main.tscn               # Transparent overlay root, chest CounterBadge, TrayIcon, HubWindow, ReminderPopup
│   ├── hub_window.tscn         # Resizable "Task-Tapper Studio" window
│   └── reminder_popup.tscn     # "Kuromi Check-In" / "Current Task" popup window
├── scripts/
│   ├── theme_data.gd           # class_name TaskTapperData: costumes, keyboard skins, counter styles, formatters
│   ├── main.gd                 # Overlay controller, UDP listener, task timers, settings persistence
│   ├── hub_window.gd           # Studio Hub UI (Customization, Tasks, Settings)
│   └── reminder_popup.gd       # Task check-in / idle prompt / current task bubble UI
├── build.ps1                   # Rebuilds input-hook.exe (if Cargo present) + exports dist/Task-Tapper.exe
├── export_presets.cfg          # Godot Windows Desktop preset (embed_pck=true, includes bin/input-hook.exe)
├── project.godot               # Godot 4.7 project config (transparent, borderless, always_on_top, Nearest filter)
├── README.md                   # User-facing overview & controls
└── AGENTS.md                   # This file
```

---

## Core Systems & Behavior

### 1. Global Input Hook (`native_hook/src/main.rs` ↔ `scripts/main.gd`)
- `main.gd` binds a `PacketPeerUDP` socket on `127.0.0.1` (ephemeral port) and launches `input-hook.exe <port> <godot_pid>`.
- In exported single-file builds (`dist/Task-Tapper.exe`), `_resolve_hook_path()` extracts `res://bin/input-hook.exe` to `user://input-hook.exe` (`%APPDATA%\Godot\app_userdata\Task-Tapper\input-hook.exe`).
- Each UDP packet is **6 bytes**:
  - `byte[0]`: `kind` (`1` = keyboard `vkCode`, `2` = mouse button: `1` LMB, `2` RMB, `3` MMB, `4` XButton).
  - `byte[1]`: `is_down` (`1` = press, `0` = release).
  - `bytes[2..6]`: `u32` little-endian key/button code.
- `input-hook.exe` spawns a watcher thread (`OpenProcess(PROCESS_SYNCHRONIZE)` + `WaitForSingleObject`) on `<godot_pid>` so it exits automatically if Godot closes or crashes.
- `main.gd` tracks `_pressed_inputs` to ignore OS key-repeat floods, alternates paws by default (`_alternate_hands = true`) or splits left/right when disabled, plays a quick `Tween` bounce, and returns to `Pose.IDLE` after `RELEASE_HOLD_SEC = 0.08`.

### 2. Overlay Interactions & Tray (`scenes/main.tscn`, `scripts/main.gd`)
- **Left-click (< 6 px movement):** Shows `ReminderPopup` with your current active task and remaining time (or *"What's next?"* if no tasks exist).
- **Left-click & drag (≥ 6 px movement):** Calls `DisplayServer.window_start_drag()` to move Kuromi anywhere on screen.
- **Right-click:** Opens `HubWindow` (opens directly to the **Tasks** page if counting is paused for an overdue task, otherwise **Customization**).
- **Mouse wheel:** Resizes Kuromi in `32 px` steps (`128..=512`).
- **Windows System Tray (`StatusIndicator`):** Crops Kuromi's head (`32×32`, nearest-neighbor) from the active costume's idle sprite. Left-click toggles visibility; right-click opens `TrayMenu` (`Taps`, `Open Studio`, `Open Tasks`, `Show Kuromi`, `Exit`).

### 3. Cozy Studio Hub (`scenes/hub_window.tscn`, `scripts/hub_window.gd`)
- Styled in a **cozy Kuromi black & purple** palette (`#1A1523` velvet black-plum frame, `#251E33` main panel, `#2E2540` cards, `#C7A6FF` lavender active pills, `#FF8CC6` Kuromi pink equipped highlights).
- Native resizable `Window` (`880×600`, `min_size = 780×540`) with `clip_contents = true` on containers to prevent text overflow.
- **Left Menu:** `Customization`, `Tasks (N)`, `Settings`, and `Hide`.
- **Customization Page:**
  - Top: Clean circular Kuromi preview avatar (no counter badge on preview) + Current Setup summary + **Test Tap Preview** button.
  - Category tabs: **Costume (Skin)**, **Keyboard Skin** (currently Classic Black & Pink + Coming Soon slot), and **Counter Decoration** (7 chest badge themes in `TaskTapperData.COUNTER_DECORATIONS`).

### 4. Task & Reminder State Machine (`scripts/main.gd`, `scripts/reminder_popup.gd`)
- **Active tasks (`_tasks` non-empty):**
  - Each task counts down from `TASK_REMINDER_SEC = 3600.0` (1 hour).
  - When a task hits `0.0`, `_counting_paused = true`, `_pending_task_id` is set, the chest counter shows `⏸ <count>`, and `ReminderPopup` opens.
  - While `_counting_paused` is `true`, Kuromi still animates on taps, **but `_tap_count` does not increment** until you **Extend +1h**, **Solve ✓**, or **Delete** the overdue task.
- **No active tasks (`_tasks` empty):**
  - On startup (after `call_deferred("_show_startup_idle_prompt")`) and every `IDLE_PROMPT_SEC = 1800.0` (30 minutes), Kuromi opens the *"What's next?"* prompt while keeping tap counting active.
- **Persistence:** Saved to `user://settings.cfg` (`ConfigFile`) under `[stats]`, `[ui]`, and `[tasks]`.

---

## Extending the Project

- **Adding a New Costume:**
  1. Place 3 `1024×1024` transparent PNGs in `assets/` (`<name>_idle.png`, `<name>_right_hit.png`, `<name>_left_hit.png`) with the keyboard facing Kuromi (spacebar on the back edge) and **no horizontal desk line**.
  2. Register the costume ID in `TaskTapperData.COSTUME_ORDER` and `TaskTapperData.COSTUMES` in `scripts/theme_data.gd`.
  3. Run `godot_console --headless --editor --path . --quit` so Godot generates `.import` metadata before running or exporting.
- **Adding a New Counter Decoration:** Add an entry to `TaskTapperData.COUNTER_DECO_ORDER` and `TaskTapperData.COUNTER_DECORATIONS` in `scripts/theme_data.gd`.
- **Adding Keyboard Skins:** Add texture sets to `TaskTapperData.KEYBOARD_SKINS` and render/swap them in `main.gd` / `hub_window.gd` (the **Keyboard Skin** tab is already wired in `hub_window.gd`).

---

## Development, Verification & Build Commands (PowerShell)

```powershell
# Open in Godot Editor
godot --editor --path "c:\Users\comba\Documents\Task"

# Run directly from source
godot --path "c:\Users\comba\Documents\Task"

# Headless verification (zero parse/runtime errors)
godot_console --headless --path "c:\Users\comba\Documents\Task" --quit

# Test & rebuild Rust global input hook (native_hook/)
cd c:\Users\comba\Documents\Task\native_hook
cargo test
cargo build --release
Copy-Item target\release\input-hook.exe ..\bin\input-hook.exe -Force

# Full single-file Windows export -> dist\Task-Tapper.exe
cd c:\Users\comba\Documents\Task
powershell -ExecutionPolicy Bypass -File .\build.ps1
```

---

## Critical Invariants & Pitfalls

1. **Never `queue_free()` Hub buttons during taps or timer ticks:** Because `input-hook.exe` fires on mouse-down (`WM_LBUTTONDOWN`), rebuilding `CategoryGrid` or `TasksList` inside `register_tap()` or the 0.5s timer destroys the clicked button before mouse-up and breaks clicks. Keep using `update_live_counters()`, `update_task_timers_only()`, `_last_card_key`, and `_rendered_task_signature`.
2. **Keep `window/subwindows/embed_subwindows=false`** in `project.godot` so `PopupMenu` / subwindows are never clipped by the `256×256` overlay window.
3. **Headless guards:** Always guard `DisplayServer`, `get_window()`, `window_start_drag()`, and `TrayIcon` calls with `DisplayServer.get_name() != "headless"` so CLI checks pass cleanly.
4. **GDScript strict type inference:** When iterating untyped `Array`/`Dictionary` values (e.g. `for cid in TaskTapperData.COSTUME_ORDER`), declare explicit types (`var is_active: bool = ...`) rather than `:=`.
5. **File lock during export:** Close any running `dist\Task-Tapper.exe` before running `build.ps1`, otherwise Godot's PCK embedding cannot rename `dist/Task-Tapper.tmp`.
