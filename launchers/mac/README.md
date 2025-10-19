# LogCatch Launcher for macOS

## Usage

### Run normally (with console output)
```bash
./neko_control.sh
```

### Run in background
```bash
./neko_control.sh -bg
```

### Alternative: Double-click in Finder
You can also double-click `neko_control.sh` in Finder to launch LogCatch.

## Requirements

- **Tk/Wish**: Required for GUI (Homebrew version recommended)
  ```bash
  brew install tcl-tk
  ```

- **gawk**: Required for log filtering
  ```bash
  brew install gawk
  ```

- **adb** (optional): Only needed for viewing Android device logs
  - Install Android SDK or platform-tools

## Important Notes for macOS

### Tk Version Requirements
- **macOS Monterey (12.0) and later**: Requires Tk 8.6.12+ from Homebrew
- **Older macOS versions**: System Tk should work fine

### Why Homebrew Tk?
The system-provided Tk on modern macOS may have display issues. The launcher will:
1. Prioritize Homebrew Tk over system Tk
2. Warn if using an old Tk version on recent macOS
3. Provide installation instructions if Tk is not found

### Homebrew Installation Paths
The launcher searches for Tk in:
- `/usr/local/opt/tcl-tk/bin/wish` (Intel Mac)
- `/opt/homebrew/opt/tcl-tk/bin/wish` (Apple Silicon)
- `/usr/local/bin/wish`
- `/usr/bin/wish` (system, used as fallback)

## Features

The launcher automatically:
- Detects macOS version
- Finds and uses the best available Tk version
- Provides helpful warnings and installation instructions
- Supports both foreground and background execution

## Troubleshooting

### Tk not found
```bash
# Install Homebrew if needed
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Tk
brew install tcl-tk
```

### Display issues on recent macOS
```bash
# Upgrade to latest Tk from Homebrew
brew upgrade tcl-tk
```

### Permission denied
```bash
chmod +x neko_control.sh
```

