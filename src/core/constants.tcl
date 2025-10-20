# Constants for LogCatch application
# All constant values used throughout the application

namespace eval ::LogCatch::Constants {
    # Application info
    variable APP_NAME "LogCatch"
    
    # Default values
    variable DEFAULT_ENCODING "utf-8"
    variable DEFAULT_LOGLEVEL "V"
    variable DEFAULT_SDK_PATH ""
    
    # Device constants
    variable CONST_MODEL "ro.product.model"
    variable CONST_VERSION "ro.build.version.release"
    
    # Buffer and display settings (optimized for real-time performance)
    variable MAX_ROW 5000
    variable LOAD_BUFFER_SIZE 8192
    
    # Timing (optimized for real-time performance)
    variable AUTO_HIGHLIGHT_DELAY 500
    variable POLLING_UPDATE_INTERVAL 100
    variable TRACK_TAIL_DELAY 50
    
    # UI Labels
    variable WAITING_LABEL "Waiting..."
    variable READING_LABEL "Reading..."
    variable EOF_LABEL "End Of File"
    
    # Menu face options
    variable MENU_FACE_BAR "bar"
    variable MENU_FACE_BUTTON "button"
    variable MENU_FACE_BOTH "both"
    
    # Log levels
    variable LOG_LEVELS "V D I W E A F"
    variable LOG_LEVELS_LONG "Verbose Debug Info Warning Error Assert Fatal"
    
    # Log types
    variable LOG_TYPES "none brief process tag time thread threadtime long time_eclipse studio"
    
    # Wrap modes
    variable WRAP_MODE_NONE "none"
    variable WRAP_MODE_CHAR "char"
    variable WRAP_MODE_WORD "word"
}

# Helper procedure to get constant values
proc ::LogCatch::Constants::get {name} {
    variable $name
    return [set $name]
}

