# LogCatch Launcher for Windows

## Usage

### Recommended Method
**Double-click** `neko_control.vbs` in Windows Explorer

This will:
- Run silently without showing a console window
- Automatically detect Tk/Wish installation
- Launch LogCatch GUI directly

### Features

The launcher automatically:
- Searches for `wish.exe` in common locations:
  - Git for Windows (msys-git)
  - ActiveTcl
  - Standard Tcl installations
- Validates the installation
- Shows helpful error messages if dependencies are missing
- Runs silently (no console flash)

## Requirements

**One of the following is required:**

### Option 1: Git for Windows (Recommended)
- Includes Tk/Wish, bash, and gawk
- Download: https://git-scm.com/download/win
- Choose "Git Bash Here" option during installation

### Option 2: ActiveTcl
- Standalone Tcl/Tk installation
- Download: https://www.activestate.com/products/tcl/

### Optional: Android Platform Tools
- Only needed for viewing Android device logs
- Download: https://developer.android.com/studio/releases/platform-tools

## Installation Steps

1. **Install Git for Windows** (easiest option):
   - Download from https://git-scm.com/download/win
   - Run installer with default options
   - This installs wish.exe automatically

2. **Clone or download LogCatch**:
   ```
   git clone https://github.com/pikey8706/LogCatch.git
   ```
   Or download ZIP and extract

3. **Launch**:
   - Navigate to `launchers\windows\`
   - Double-click `neko_control.vbs`

## Troubleshooting

### Error: "Wish.exe not found"
**Solution**: Install Git for Windows or ActiveTcl (see above)

### Script won't run / Security warning
**Solution**: 
- Right-click `neko_control.vbs`
- Select "Properties"
- Click "Unblock" if present
- Click "OK"

### Need console output for debugging
**Alternative launcher** (shows console):
1. Create `neko_control.bat` with content:
   ```batch
   @echo off
   wish "%~dp0..\..\src\main.tcl" --dir "%~dp0..\..\src"
   pause
   ```
2. Double-click to run with visible console

## Search Paths

The launcher searches for wish.exe in:
- `C:\Program Files\Git\usr\bin\wish.exe`
- `C:\Program Files (x86)\Git\usr\bin\wish.exe`
- `C:\msysgit\usr\bin\wish.exe`
- `C:\Program Files\Git\mingw64\bin\wish.exe`
- `C:\Tcl\bin\wish.exe`
- `C:\ActiveTcl\bin\wish.exe`
- `C:\Program Files\Tcl\bin\wish.exe`
- `C:\Program Files (x86)\Tcl\bin\wish.exe`
- System PATH

## Creating a Desktop Shortcut

1. Right-click `neko_control.vbs`
2. Select "Send to" → "Desktop (create shortcut)"
3. Optionally rename the shortcut to "LogCatch"

