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
        variable PLATFORM
        variable OS
        
        # Try to find awk executable
        set awkFound 0
        set useGnuAwk 0
        
        # First check if awk is in PATH
        set awkStatus [catch {exec awk --version} awkVersion]
        
        if {$awkStatus == 0} {
            # awk found, check if it's GNU Awk
            if {[string match "*GNU Awk*" $awkVersion] || [string match "*gawk*" $awkVersion]} {
                set useGnuAwk 1
                set awkFound 1
                puts "GNU Awk found: awk is available"
            } else {
                # Some other awk (BSD awk, etc.)
                set awkFound 1
                puts "Non-GNU awk found: $awkVersion"
            }
        } else {
            # awk not found in PATH
            puts "awk not found in PATH"
            
            # On Windows, try to find awk in common Git for Windows locations
            if {$PLATFORM == "windows" || $OS == "Windows NT"} {
                set gitAwkPaths [list \
                    "C:/Program Files/Git/usr/bin/awk.exe" \
                    "C:/Program Files (x86)/Git/usr/bin/awk.exe" \
                    "C:/msysgit/usr/bin/awk.exe" \
                ]
                
                foreach awkPath $gitAwkPaths {
                    if {[file executable $awkPath]} {
                        # Found awk, add it to PATH for this session
                        set binDir [file dirname $awkPath]
                        set ::env(PATH) "$binDir;$::env(PATH)"
                        puts "Found awk at: $awkPath"
                        puts "Added to PATH: $binDir"
                        
                        # Verify it works now
                        set testStatus [catch {exec awk --version} testVersion]
                        if {$testStatus == 0} {
                            set awkFound 1
                            if {[string match "*GNU Awk*" $testVersion]} {
                                set useGnuAwk 1
                            }
                            puts "Successfully configured awk"
                        }
                        break
                    }
                }
            }
        }
        
        ::LogCatch::State::setValue Config UseGnuAwk $useGnuAwk
        ::LogCatch::State::setValue Config AwkFound $awkFound
        puts "UseGnuAwk: $useGnuAwk, AwkFound: $awkFound"
        
        return $awkFound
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

