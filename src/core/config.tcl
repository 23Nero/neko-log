# Configuration management - Load and save application state
# Handles persistent storage of user preferences and state

namespace eval ::LogCatch::Config {
    
    # Get config directory
    proc getConfigDir {} {
        global env
        return "$env(HOME)/.logcatch"
    }
    
    # Get state file path
    proc getStateFile {} {
        return "[getConfigDir]/last.state"
    }
    
    # Ensure config directory exists
    proc ensureConfigDir {} {
        set dir [getConfigDir]
        if {![file isdirectory $dir]} {
            file mkdir $dir
        }
        return [file isdirectory $dir]
    }
    
    # Save current state to file
    proc saveState {} {
        if {![ensureConfigDir]} {
            return
        }
        
        set stateFile [getStateFile]
        set fdW [open $stateFile w+]
        
        if {$fdW == ""} {
            return
        }
        
        # Save loaded files list
        puts $fdW ":LoadedFiles"
        foreach file [::LogCatch::State::get File LoadedFiles] {
            puts $fdW $file
        }
        
        # Save filter strings
        puts $fdW ":iFilter"
        puts $fdW [::LogCatch::State::get Filter iFilter]
        
        puts $fdW ":eFilter"
        puts $fdW [::LogCatch::State::get Filter eFilter]
        
        puts $fdW ":sWord"
        puts $fdW [::LogCatch::State::get Search sWord]
        
        puts $fdW ":WrapMode"
        puts $fdW [::LogCatch::State::get UI WrapMode]
        
        puts $fdW ":Editor"
        puts $fdW [::LogCatch::State::get Config Editor]
        
        puts $fdW ":Encoding"
        puts $fdW [::LogCatch::State::get Log Encoding]
        
        puts $fdW ":SDK_PATH"
        puts $fdW [::LogCatch::State::get Config SDK_PATH]
        
        puts $fdW ":ADB_PATH"
        puts $fdW [::LogCatch::State::get Config ADB_PATH]
        
        puts $fdW ":NO_ADB"
        puts $fdW [::LogCatch::State::get Config NO_ADB]
        
        puts $fdW ":MenuFace"
        puts $fdW [::LogCatch::State::get UI MenuFace]
        
        puts $fdW ":TagFilter"
        puts $fdW [::LogCatch::State::get Filter TagFilter]
        
        # Highlight words
        array set hWords [array get ::LogCatch::State::Highlight::Words]
        foreach colorTag [array names hWords] {
            puts $fdW ":hWord(${colorTag})"
            puts $fdW $hWords(${colorTag})
        }
        
        puts $fdW ":LogViewFontName"
        puts $fdW [::LogCatch::State::get UI LogViewFontName]
        
        puts $fdW ":LogViewFontSize"
        puts $fdW [::LogCatch::State::get UI LogViewFontSize]
        
        puts $fdW ":FilterDeadProcess"
        puts $fdW [::LogCatch::State::get Filter FilterDeadProcess]
        
        puts $fdW ":LoadFileMode"
        puts $fdW [::LogCatch::State::get File LoadFileMode]
        
        puts $fdW ":AutoSaveDeviceLog"
        puts $fdW [::LogCatch::State::get Config AutoSaveDeviceLog]
        
        puts $fdW ":IgnoreCaseFilter"
        puts $fdW [::LogCatch::State::get Filter IgnoreCaseFilter]
        
        puts $fdW ":"
        close $fdW
    }
    
    # Load state from file
    proc loadState {} {
        if {![ensureConfigDir]} {
            return
        }
        
        set stateFile [getStateFile]
        if {![file readable $stateFile]} {
            return
        }
        
        set fd [open $stateFile r]
        if {$fd == ""} {
            return
        }
        
        set flag 0
        while {[gets $fd line] > -1} {
            if {[string match ":*" $line]} {
                switch -exact -- $line {
                    ":LoadedFiles" { set flag 1 }
                    ":iFilter" { set flag 2 }
                    ":eFilter" { set flag 3 }
                    ":sWord" { set flag 4 }
                    ":WrapMode" { set flag 5 }
                    ":Editor" { set flag 6 }
                    ":Encoding" { set flag 7 }
                    ":SDK_PATH" { set flag 8 }
                    ":ADB_PATH" { set flag 9 }
                    ":NO_ADB" { set flag 10 }
                    ":MenuFace" { set flag 11 }
                    ":TagFilter" { set flag 12 }
                    ":LogViewFontName" { set flag 20 }
                    ":LogViewFontSize" { set flag 21 }
                    ":FilterDeadProcess" { set flag 22 }
                    ":LoadFileMode" { set flag 23 }
                    ":AutoSaveDeviceLog" { set flag 24 }
                    ":IgnoreCaseFilter" { set flag 25 }
                    default {
                        # Handle hWord entries
                        if {[string match ":hWord(*" $line]} {
                            set colorTag [lindex [split $line "()"] 1]
                            gets $fd value
                            ::LogCatch::State::Highlight::Words($colorTag) $value
                        } else {
                            set flag 0
                        }
                    }
                }
            } else {
                switch -- $flag {
                    1 { 
                        set files [::LogCatch::State::get File LoadedFiles]
                        lappend files $line
                        ::LogCatch::State::set File LoadedFiles $files
                    }
                    2 { ::LogCatch::State::set Filter iFilter $line }
                    3 { ::LogCatch::State::set Filter eFilter $line }
                    4 { ::LogCatch::State::set Search sWord $line }
                    5 { ::LogCatch::State::set UI WrapMode $line }
                    6 { ::LogCatch::State::set Config Editor $line }
                    7 { ::LogCatch::State::set Log Encoding $line }
                    8 { ::LogCatch::State::set Config SDK_PATH $line }
                    9 { ::LogCatch::State::set Config ADB_PATH $line }
                    10 { ::LogCatch::State::set Config NO_ADB $line }
                    11 { ::LogCatch::State::set UI MenuFace $line }
                    12 { ::LogCatch::State::set Filter TagFilter $line }
                    20 { ::LogCatch::State::set UI LogViewFontName $line }
                    21 { ::LogCatch::State::set UI LogViewFontSize $line }
                    22 { ::LogCatch::State::set Filter FilterDeadProcess $line }
                    23 { ::LogCatch::State::set File LoadFileMode $line }
                    24 { ::LogCatch::State::set Config AutoSaveDeviceLog $line }
                    25 { ::LogCatch::State::set Filter IgnoreCaseFilter $line }
                }
            }
        }
        
        close $fd
    }
}

