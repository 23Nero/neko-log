# State management for LogCatch application
# All application state variables organized in namespaces

namespace eval ::LogCatch::State {
    
    # Device state
    namespace eval Device {
        variable Devices ""
        variable Device ""
        variable Serial ""
    }
    
    # File state
    namespace eval File {
        variable LoadFile ""
        variable LoadFiles ""
        variable LoadedFiles ""
        variable LoadFileMode 0  ;# 0: one shot, 1: incremental
    }
    
    # Log reading state
    namespace eval Log {
        variable Fd ""
        variable LineCount 0
        variable Loading 0  ;# 0: not loading, 1: waiting, 2: loading, -1: stop
        variable LogType "none"
        variable LastLogLevel "V"
        variable Encoding "utf-8"
    }
    
    # Filter state
    namespace eval Filter {
        variable eFilter ""
        variable iFilter ""
        variable ProcessFilters ""
        variable ProcessFiltersOld ""
        variable ProcessFilterExpression ""
        variable FilterDeadProcess 1
        variable ProcessAndOrTag "or"
        variable ProcessTagFilter ""
        variable TagFilter ""
        variable IgnoreCaseFilter 0
    }
    
    # Search state
    namespace eval Search {
        variable sWord ""
        variable sIdx 0
        variable sIndex 1.0
        variable pIndex 0.0
        variable sDir "-forward"
        variable sCnt 0
    }
    
    # UI state
    namespace eval UI {
        variable LogView ""
        variable statusOne ""
        variable statusTwo ""
        variable status3rd ""
        variable LogLevelView ""
        variable TrackTail 0
        variable WrapMode "none"
        variable MenuFace "button"
        variable LogViewFontName "TkFixedFont"
        variable LogViewFontSize 10
    }
    
    # Configuration state
    namespace eval Config {
        variable SDK_PATH ""
        variable ADB_PATH ""
        variable NO_ADB 0
        variable Editor ""
        variable MaxRow 2500
        variable LoadBufferSize 2048
        variable AutoSaveDeviceLog 0
        variable AutoSaveFileName ""
        variable AutoSaveDirectory ""
        variable AutoSaveProcessId ""
        variable UseGnuAwk 0
        variable AwkFound 0
    }
    
    # Task state
    namespace eval Task {
        variable WaitingFd ""
        variable PollingUpdateTask ""
        variable trackTailTask ""
        variable NextFiles ""
        variable NextDevice ""
    }
    
    # Process package list
    namespace eval Process {
        variable PackageList ""
    }
    
    # Highlight words
    namespace eval Highlight {
        variable Words
        array set Words {}
    }
}

# Initialize state
proc ::LogCatch::State::init {} {
    # Set defaults using constants
    global env
    ::set HOME_PATH [regsub -all {\\} $env(HOME) {/}]
    
    ::set ::LogCatch::State::Log::Encoding [::LogCatch::Constants::get DEFAULT_ENCODING]
    ::set ::LogCatch::State::Log::LastLogLevel [::LogCatch::Constants::get DEFAULT_LOGLEVEL]
    ::set ::LogCatch::State::Config::MaxRow [::LogCatch::Constants::get MAX_ROW]
    ::set ::LogCatch::State::Config::LoadBufferSize [::LogCatch::Constants::get LOAD_BUFFER_SIZE]
    ::set ::LogCatch::State::Config::AutoSaveDirectory "$HOME_PATH/[::LogCatch::Constants::get APP_NAME]_AutoSavedDeviceLogs"
    
    # Initialize SDK_PATH if not set
    if {$::LogCatch::State::Config::SDK_PATH == ""} {
        ::set ::LogCatch::State::Config::SDK_PATH $env(HOME)
    }
}

# Getter/Setter helpers
proc ::LogCatch::State::get {namespace var} {
    return [::set ::LogCatch::State::${namespace}::${var}]
}

proc ::LogCatch::State::setValue {namespace var value} {
    ::set ::LogCatch::State::${namespace}::${var} $value
}

