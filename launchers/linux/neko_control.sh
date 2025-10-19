#!/bin/bash
#
# LogCatch Launcher for Linux
# Auto-detect Tk version and launch application
#

# Get the directory of this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SRC_DIR="$PROJECT_ROOT/src"

echo "========================================"
echo "  LogCatch - Log Viewer"
echo "========================================"
echo "Platform: Linux"
echo "Project root: $PROJECT_ROOT"
echo ""

# Find wish executable
WISH_PATH=""
WISH_VERSION="0.0"

echo "Searching for Tk/Wish..."

# Search for wish in common locations
WISH_LOCATIONS=(
    "$(which wish 2>/dev/null)"
    "/usr/bin/wish"
    "/usr/local/bin/wish"
)

for wish_bin in "${WISH_LOCATIONS[@]}"; do
    if [ -f "$wish_bin" ] && [ -x "$wish_bin" ]; then
        # Get version using echo command
        version=$(echo 'puts $tcl_version; exit' | $wish_bin 2>/dev/null)
        
        # If version is empty, try alternative method
        if [ -z "$version" ]; then
            version="8.6"  # Assume reasonable default if detection fails
        fi
        
        echo "  Found: $wish_bin (version: $version)"
        
        # Set the first valid wish as default
        if [ -z "$WISH_PATH" ]; then
            WISH_VERSION=$version
            WISH_PATH=$wish_bin
        fi
        
        # Compare versions (use bc for proper comparison if available)
        if command -v bc &> /dev/null; then
            if (( $(echo "$version > $WISH_VERSION" | bc -l) )); then
                WISH_VERSION=$version
                WISH_PATH=$wish_bin
            fi
        fi
    fi
done

echo ""

# Check if wish was found
if [ -z "$WISH_PATH" ] || [ "$WISH_VERSION" = "0.0" ]; then
    echo "ERROR: Tk/Wish not found!"
    echo ""
    echo "Please install Tk:"
    echo "  Ubuntu/Debian: sudo apt-get install tk"
    echo "  Arch Linux:    sudo pacman -S tk"
    echo "  Fedora/RHEL:   sudo dnf install tk"
    echo ""
    exit 1
fi

echo "Using Tk version: $WISH_VERSION"
echo "Wish path: $WISH_PATH"
echo ""

# Check if running in background mode
RUN_IN_BG=0
if [ $# -eq 1 ] && [ "$1" = "-bg" ]; then
    RUN_IN_BG=1
    echo "Running in background mode..."
fi

echo "Starting LogCatch..."
echo ""

# Launch application
if [ $RUN_IN_BG -eq 1 ]; then
    "$WISH_PATH" "$SRC_DIR/main.tcl" --dir "$PROJECT_ROOT" &
    echo "LogCatch started in background (PID: $!)"
else
    "$WISH_PATH" "$SRC_DIR/main.tcl" --dir "$PROJECT_ROOT"
fi

