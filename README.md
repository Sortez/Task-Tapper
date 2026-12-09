# Task-Tapper

A Windows desktop mascot app built with **Godot 4 (GDScript)** and a tiny **Rust global input hook** featuring 2D pixel-art Kuromi tapping a keyboard in real time as you type and click (inspired by Bongo Cat and Wuthering Waves Tappo).

## Architecture

- **Godot 4 (`scenes/main.tscn`, `scripts/main.gd`):** Transparent, borderless, always-on-top desktop window, Kuromi sprite & bounce animation, tap counter badge, right-click menu, settings persistence (`user://settings.cfg`), and Windows system tray icon (`StatusIndicator`).
- **Rust Input Hook (`native_hook/`, compiled to `bin/input-hook.exe`):** Lightweight headless Win32 `WH_KEYBOARD_LL` + `WH_MOUSE_LL` listener that streams global keyboard and mouse events to Godot over localhost UDP and automatically exits when Godot closes. In exported builds, `bin/input-hook.exe` is embedded inside `Task-Tapper.exe` and extracted automatically on launch.

## Controls

- **Type or click anywhere:** Kuromi taps her right or left paw (Spacebar and middle/side mouse buttons alternate paws).
- **Left-click & drag:** Move Kuromi anywhere on your screen.
- **Mouse wheel:** Resize Kuromi (`128 px` to `512 px`).
- **Right-click (on Kuromi or the tray icon):** Open the menu (live tap count, Show/Hide Kuromi, Show/Hide Counter, Reset Counter, Always on Top, preset sizes, Exit).
- **Left-click the tray icon:** Show or hide Kuromi.

## Building a Standalone `.exe` to Share

Run:

```powershell
.\build.ps1
```

This builds a self-contained single-file executable at `dist\Task-Tapper.exe` that you can send directly to friends (no Godot installation required).

## Running from Godot / Source

1. Open `project.godot` in **Godot 4.7+** and press **F5**, or run:
   ```powershell
   godot --path .
   ```
2. To rebuild only the Rust global input hook (`bin/input-hook.exe`):
   ```powershell
   cd native_hook
   cargo test
   cargo build --release
   Copy-Item target\release\input-hook.exe ..\bin\input-hook.exe -Force
   ```
