# Task-Tapper

A Windows desktop mascot app built with **Godot 4 (GDScript)** and a tiny **Rust global input hook** featuring 2D pixel-art Kuromi tapping a keyboard in real time as you type and click (inspired by Bongo Cat and Wuthering Waves Tappo).

## Features

- **Cozy Studio Hub (Right-click Kuromi):**
  - **Live Setup Preview:** See your active Kuromi outfit, counter decoration, and tap animation preview.
  - **Customization Categories:**
    - **Costume (Skin):** Classic Kuromi, Green Dinosaur, Spider-Man.
    - **Keyboard Skin:** Classic Black & Pink (ready for more keyboard skins!).
    - **Counter Decoration:** 7 chest counter styles (*Match Costume*, *Kuromi Pink*, *Dino Lime*, *Spidey Red*, *Lavender Dream*, *Midnight Gold*, *Cozy Cream*).
  - **Tasks & Reminders:**
    - Add active tasks with **1-hour Kuromi check-ins** — if a task check-in arrives, tap counting pauses until you **Extend (+1h)** or **Solve** it.
    - With no tasks listed, Kuromi checks in every **30 minutes** (*"What's next?"*) while keeping your tap counter running.
- **Global Keyboard & Mouse Reactive:** Every key press and global mouse click alternates Kuromi's paws (or splits left/right if you disable *Alternate Hands*).
- **Windows System Tray Icon:** Shows Kuromi in your taskbar tray; click to show/hide Kuromi or right-click to open Studio / Tasks.

## Building a Standalone `.exe` to Share

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1
```

Outputs a self-contained single-file executable at `dist\Task-Tapper.exe` (no Godot installation required).

## Running from Godot / Source

Open `project.godot` in **Godot 4.7+** and press **F5**, or run:

```powershell
godot --path .
```
