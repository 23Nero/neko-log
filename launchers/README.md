# LogCatch Launchers

Platform-specific launchers for LogCatch application.

## Quick Start

Choose your platform and follow the instructions:

### 🐧 Linux
```bash
cd linux/
./neko_control.sh
```
[See detailed instructions →](linux/README.md)

### 🍎 macOS
```bash
cd mac/
./neko_control.sh
```
[See detailed instructions →](mac/README.md)

### 🪟 Windows
```
Double-click: windows\neko_control.vbs
```
[See detailed instructions →](windows/README.md)

## Structure

```
launchers/
├── linux/
│   ├── neko_control.sh      # Linux launcher
│   └── README.md            # Linux-specific instructions
├── mac/
│   ├── neko_control.sh      # macOS launcher
│   └── README.md            # macOS-specific instructions
└── windows/
    ├── neko_control.vbs     # Windows launcher (silent)
    └── README.md            # Windows-specific instructions
```

## Features

All launchers provide:
- ✅ Automatic Tk/Wish detection
- ✅ Version verification
- ✅ Helpful error messages
- ✅ Installation guidance
- ✅ Best version selection (when multiple installations exist)

## Requirements Summary

| Platform | Required | Optional |
|----------|----------|----------|
| **Linux** | Tk, gawk | adb |
| **macOS** | Tk (Homebrew), gawk | adb |
| **Windows** | Git for Windows or ActiveTcl | adb |

## Common Issues

### "Wish not found" error
**Solution**: Install Tk/Wish for your platform (see platform-specific README)

### Permission denied (Linux/macOS)
```bash
chmod +x neko_control.sh
```

### Script won't run (Windows)
Right-click → Properties → Unblock

## Alternative Launch Method

You can also run LogCatch directly from the project root:
```bash
wish src/main.tcl --dir src
```

This requires `wish` to be in your system PATH.

