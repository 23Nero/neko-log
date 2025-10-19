# LogCatch Launcher for Linux

## Usage

### Run normally (with console output)
```bash
./neko_control.sh
```

### Run in background
```bash
./neko_control.sh -bg
```

## Requirements

- **Tk/Wish**: Required for GUI
  - Ubuntu/Debian: `sudo apt-get install tk`
  - Arch Linux: `sudo pacman -S tk`
  - Fedora/RHEL: `sudo dnf install tk`

- **gawk**: Required for log filtering
  - Ubuntu/Debian: `sudo apt-get install gawk`
  - Arch Linux: `sudo pacman -S gawk`
  - Fedora/RHEL: `sudo dnf install gawk`

- **adb** (optional): Only needed for viewing Android device logs
  - Ubuntu/Debian: `sudo apt-get install android-tools-adb`
  - Arch Linux: `sudo pacman -S android-tools`

## Features

The launcher automatically:
- Detects and verifies Tk/Wish installation
- Finds the best available Tk version
- Provides helpful error messages if dependencies are missing
- Supports both foreground and background execution

## Troubleshooting

If the launcher fails to start:
1. Ensure Tk is installed: `wish -h`
2. Check file permissions: `chmod +x neko_control.sh`
3. Verify project structure (src/ directory should exist)

