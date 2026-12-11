# Task-Tapper

![Task-Tapper Preview](docs/preview.png)

A cozy Windows desktop mascot app built with **Godot 4 (GDScript)** and a tiny **Rust global input hook** featuring 2D pixel-art Kuromi tapping a keyboard in real time as you type and click anywhere on your PC (inspired by Bongo Cat and Wuthering Waves Tappo).

## Download

Grab the latest standalone `Task-Tapper.exe` from **[GitHub Releases](https://github.com/Sortez/Task-Tapper/releases/latest)** — no Godot installation required.  
Task-Tapper checks for new releases automatically and can update itself in one click from **Settings → Updates** without losing your taps, unlocks, or tasks.

## Features

- **Global Keyboard & Mouse Reactive:** Every key press and mouse click anywhere on Windows animates Kuromi's paws in real time (alternating hands by default, or split left/right).
- **Cozy Studio Hub (Right-click Kuromi):**
  - **Mix & Match Costumes & Keyboards:** Character sprites and keyboards are independent layers so you can combine any costume with any keyboard, or use **Auto-Match Active Costume**.
    - **Costumes:** Classic Kuromi, Green Dinosaur, Spider-Man.
    - **Keyboard Skins:** Classic Black & Pink, Dino Forest & Lime, Spidey Red & Blue.
    - **Counter Decorations:** Auto-Match Active Costume plus 6 fixed chest badge themes (*Kuromi Pink*, *Dino Lime*, *Spidey Red*, *Lavender Dream*, *Midnight Gold*, *Cozy Cream*).
  - **Tap-Goal Achievements:** Extra costumes and keyboard skins start hidden behind black silhouettes and unlock automatically as you hit tap milestones.
- **Gaming Mode (Auto Click-Through):**
  - Automatically detects fullscreen and borderless-fullscreen games (e.g. League of Legends) and turns Kuromi click-through so you never accidentally eat a click or drag her mid-game.
  - Hold **`Shift + Right-Click`** over Kuromi to open Studio while Gaming Mode is active, or toggle Gaming Mode manually from **Settings** or the **System Tray**.
- **Tasks & Check-In Reminders:**
  - Add active tasks for **1-hour Kuromi check-ins** — when a check-in arrives, tap counting pauses until you **Extend (+1h)** or **Solve** it.
  - With no active tasks, Kuromi checks in every **30 minutes** (*"What's next?"*) while keeping your tap counter running (suppressed automatically during Gaming Mode).
- **Windows System Tray Icon:** Shows Kuromi in your taskbar tray — left-click to show/hide, right-click for quick access to Studio, Tasks, Gaming Mode, and Updates.

## Controls

| Action | Behavior |
| --- | --- |
| **Left-click** | Show current task & time remaining (or *"What's next?"*) |
| **Left-click & drag** | Move Kuromi anywhere on screen |
| **Right-click** | Open Task-Tapper Studio (`Shift + Right-Click` during Gaming Mode) |
| **Mouse wheel** | Resize Kuromi (`128 px` – `512 px`) |
| **Tray icon** | Left-click to show/hide; right-click for menu |

## Building & Releasing from Source

Open `project.godot` in **Godot 4.7+** and press **F5**, or run from PowerShell:

```powershell
# Run directly from source
godot --path .

# Build standalone dist\Task-Tapper.exe
powershell -ExecutionPolicy Bypass -File .\build.ps1

# Bump version, export, commit/push, and publish a GitHub Release
powershell -ExecutionPolicy Bypass -File .\release.ps1 -Version 1.1.0
```
