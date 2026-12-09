# Task-Tapper

A lightweight Windows desktop mascot app built in Rust featuring 2D pixel-art Kuromi tapping a keyboard in real time as you type and click (inspired by Bongo Cat and Wuthering Waves Tappo).

## Features & Controls

- **Keyboard & mouse reactive:** Every key press and global mouse click (left, right, middle, side buttons) triggers Kuromi's paws.
- **Persistent tap counter:** Pixel-art counter badge below the keyboard tracks your total taps across sessions (`%APPDATA%\Task-Tapper\count.txt`), with toggle and reset options.
- **Windows System Tray icon:** Shows Kuromi in your taskbar tray so you can see it's running, click to show/hide Kuromi, or right-click for the menu.
- **Left-click & drag:** Move Kuromi anywhere on your screen.
- **Mouse wheel:** Resize Kuromi (`128 px` to `512 px`).
- **Right-click (on Kuromi or the tray icon):** Open the menu (live tap count, Show/Hide Kuromi, Show/Hide Counter, Reset Counter, Always on Top, preset sizes, Exit).

## Build & Run

```powershell
cargo run --release
```

The standalone release executable is output to `target/release/task-tapper.exe`.
