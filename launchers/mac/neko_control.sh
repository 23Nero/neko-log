#!/bin/bash
#
# LogCatch Launcher for macOS
# Auto-detect Tk version and launch application
# Note: Tk 8.6.12+ from Homebrew is recommended for macOS Monterey and later
#

# Get the directory of this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SRC_DIR="$PROJECT_ROOT/src"

echo "========================================"
echo "  LogCatch - Log Viewer"
echo "========================================"
echo "Platform: macOS"
echo "Project root: $PROJECT_ROOT"
echo ""

# macOS specific note
MACOS_VERSION=$(sw_vers -productVersion 2>/dev/null || echo "unknown")
echo "macOS version: $MACOS_VERSION"
echo ""
echo "NOTE: For macOS Monterey (12.0+) and later,"
echo "      Tk 8.6.12+ from Homebrew is recommended."
echo "      Install: brew install tcl-tk"
echo ""

# Find wish executable
WISH_PATH=""
WISH_VERSION="0.0"
SYSTEM_WISH="/usr/bin/wish"

echo "Searching for Tk/Wish..."

# Search for wish in common macOS locations
# Prioritize Homebrew installation over system wish
WISH_LOCATIONS=(
    "/usr/local/opt/tcl-tk/bin/wish"
    "/opt/homebrew/opt/tcl-tk/bin/wish"
    "$(which wish 2>/dev/null)"
    "/usr/local/bin/wish"
    "$SYSTEM_WISH"
)

for wish_bin in "${WISH_LOCATIONS[@]}"; do
    if [ -f "$wish_bin" ] && [ -x "$wish_bin" ]; then
        # Skip system wish if better version exists
        if [ "$wish_bin" = "$SYSTEM_WISH" ] && [ -n "$WISH_PATH" ]; then
            echo "  Skipping: $wish_bin (system version, better version found)"
            continue
        fi
        
        # Get version
        version=$($wish_bin <<< 'puts $tcl_version; exit' 2>/dev/null || echo "0.0")
        
        echo "  Found: $wish_bin (version: $version)"
        
        # Compare versions (simple string comparison)
        if [[ "$version" > "$WISH_VERSION" ]]; then
            WISH_VERSION=$version
            WISH_PATH=$wish_bin
        fi
    fi
done

echo ""

# Check if wish was found
if [ -z "$WISH_PATH" ] || [ "$WISH_VERSION" = "0.0" ]; then
    echo "ERROR: Tk/Wish not found!"
    echo ""
    echo "Please install Tk via Homebrew:"
    echo "  brew install tcl-tk"
    echo ""
    echo "If you don't have Homebrew, install it first:"
    echo "  /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
    echo ""
    exit 1
fi

echo "Using Tk version: $WISH_VERSION"
echo "Wish path: $WISH_PATH"
echo ""

# Warning for old Tk versions on recent macOS
if [[ "$MACOS_VERSION" > "12.0" ]] && [[ "$WISH_VERSION" < "8.6.12" ]]; then
    echo "WARNING: You're using Tk $WISH_VERSION on macOS $MACOS_VERSION"
    echo "         This may cause display issues."
    echo "         Consider upgrading: brew install tcl-tk"
    echo ""
fi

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

