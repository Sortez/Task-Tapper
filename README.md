# Task-Tapper

A lightweight Windows desktop mascot app built in Rust featuring 2D pixel-art Kuromi tapping a keyboard in real time as you type (inspired by Bongo Cat and Wuthering Waves Tappo).

## Controls

- **Type anywhere:** Kuromi taps her right or left paw based on which side of the keyboard you press (Spacebar alternates paws).
- **Left-click & drag:** Move Kuromi anywhere on your screen.
- **Mouse wheel:** Resize Kuromi (`128 px` to `512 px`).
- **Right-click:** Open the context menu (toggle Always on Top, preset sizes, or Exit).

## Build & Run

```powershell
cargo run --release
```

The standalone release executable is output to `target/release/task-tapper.exe`.
