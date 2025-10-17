# Main application namespace and initialization
# This file sets up the LogCatch application structure

namespace eval ::LogCatch {
    # Version information
    variable version "2.0.0-refactored"
    
    # Run directory
    variable runDir
    
    # Platform information  
    variable OS
    variable PLATFORM
    
    # Initialize the application
    proc init {dir} {
        variable runDir $dir
        variable OS
        variable PLATFORM
        
        global tcl_platform env
        set OS $tcl_platform(os)
        set PLATFORM $tcl_platform(platform)
        
        # Initialize state
        ::LogCatch::State::init
        
        # Set HOME_PATH for cross-platform compatibility
        set HOME_PATH [regsub -all {\\} $env(HOME) {/}]
        ::LogCatch::State::setValue Config AutoSaveDirectory \
            "$HOME_PATH/[::LogCatch::Constants::get APP_NAME]_AutoSavedDeviceLogs"
        
        # Ensure auto save directory exists
        initAutoSaveDirectory
        
        # Platform-specific initialization
        if {$OS == "Darwin"} {
            # Mac-specific setup
            proc tk::mac::Quit {} {
                ::LogCatch::safeQuit
            }
            ::LogCatch::State::setValue UI LogViewFontName "systemSystemFont"
        }
        
        # Check if GNU Awk is available
        checkGnuAwk
        
        # Set default editor
        setEditor
        
        puts "LogCatch v$::LogCatch::version initialized"
        puts "Platform: $OS ($PLATFORM)"
        puts "Run directory: $runDir"
    }
    
    # Check for GNU Awk support
    proc checkGnuAwk {} {
        set foundStatus [catch {exec awk --version | grep -qs "GNU Awk"}]
        set useGnuAwk [expr $foundStatus == 0 ? 1 : 0]
        ::LogCatch::State::setValue Config UseGnuAwk $useGnuAwk
        puts "UseGnuAwk: $useGnuAwk"
    }
    
    # Set default editor based on platform
    proc setEditor {} {
        global env
        variable OS
        
        set editor ""
        
        # Check EDITOR environment variable first
        if {[info exist env(EDITOR)] && $env(EDITOR) != ""} {
            set editor $env(EDITOR)
        }
        
        # Platform-specific defaults
        if {$editor == ""} {
            if {$OS == "Darwin"} {
                set editor "/Applications/TextEdit.app"
            } elseif {$OS == "Linux"} {
                set editor "nano"
            } else {
                set editor "Notepad"
            }
        }
        
        ::LogCatch::State::setValue Config Editor $editor
    }
    
    # Initialize auto save directory
    proc initAutoSaveDirectory {} {
        set dir [::LogCatch::State::get Config AutoSaveDirectory]
        if {![file isdirectory $dir]} {
            file mkdir $dir
        }
    }
    
    # Safe quit - cleanup and save state
    proc safeQuit {} {
        catch {puts "Safe quit..."}
        
        # Close file descriptors
        closeLoadingFd
        closeWaitingFd
        stopAutoSavingFile
        
        # Save state
        ::LogCatch::Config::saveState
        
        exit 0
    }
    
    # Placeholder procedures for procedures not yet refactored
    # These will be implemented in their respective modules
    proc closeLoadingFd {} {
        # TODO: Implement in file module
    }
    
    proc closeWaitingFd {} {
        # TODO: Implement in device module
    }
    
    proc stopAutoSavingFile {} {
        # TODO: Implement in device module
    }
}

