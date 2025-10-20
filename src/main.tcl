#!/bin/sh
# \
exec wish "$0" -- "$@"

# LogCatch - Log viewer for Linux/Mac/Windows
# Main entry point (refactored structure)

# Parse command line arguments
set runDir [pwd]
foreach {opt val} $argv {
    if {"$opt" == "--dir"} {
        set runDir $val
    }
}

puts "LogCatch starting..."
puts "Run directory: $runDir"

# Source core modules first
source $runDir/src/core/constants.tcl
source $runDir/src/core/state.tcl
source $runDir/src/core/config.tcl
source $runDir/src/core/app.tcl
source $runDir/src/core/ssh_connection.tcl

# Initialize application and SSH
::LogCatch::init $runDir
::LogCatch::SSH::init

# Source utilities
source $runDir/src/utils/path_import.tcl

# Source encoding module  
source $runDir/src/core/encoding/definitions.tcl

# Source log type detector
source $runDir/src/core/log/types/detector.tcl

# ===================================================================
# TEMPORARY: Map namespace values to globals for backward compatibility
# ===================================================================

global AppName SDK_PATH ADB_PATH NO_ADB CONST_MODEL CONST_VERSION
global CONST_DEFAULT_ENCODING CONST_DEFAULT_LOGLEVEL
global Devices Device Fd AutoSaveDeviceLog AutoSaveFileName
global HOME_PATH AutoSaveDirectory AutoSaveProcessId
global LoadFile LoadFiles LoadedFiles LoadFileMode
global LineCount statusOne statusTwo status3rd
global MaxRow TrackTail WrapMode OS PLATFORM
global WaitingLabel WaitingFd ReadingLabel EOFLabel
global Encoding ProcessPackageList ProcessFilters ProcessFiltersOld
global ProcessFilterExpression FilterDeadProcess ProcessAndOrTag
global ProcessTagFilter TagFilter IgnoreCaseFilter UseGnuAwk AwkFound
global LogView LastLogLevel Win PollingUpdateTask Loading
global NextFiles NextDevice LoadBufferSize
global eFilter iFilter sWord sIdx sIndex pIndex sDir sCnt
global AUTO_HIGHLIGHT_DELAY LastKeyPress trackTailTask Editor
global ClearAuto MenuFace LogViewFontName LogViewFontSize
global LogLevels LogLevelsLong LogLevel LogType LogTypes
global LogLevelTags TextColorTags TextViewColorOptions
global HighlightWord hWord wProcessFilter wProcessAndOr

# Map constants
set AppName [::LogCatch::Constants::get APP_NAME]
set CONST_MODEL [::LogCatch::Constants::get CONST_MODEL]
set CONST_VERSION [::LogCatch::Constants::get CONST_VERSION]
set CONST_DEFAULT_ENCODING [::LogCatch::Constants::get DEFAULT_ENCODING]
set CONST_DEFAULT_LOGLEVEL [::LogCatch::Constants::get DEFAULT_LOGLEVEL]
set MaxRow [::LogCatch::Constants::get MAX_ROW]
set LoadBufferSize [::LogCatch::Constants::get LOAD_BUFFER_SIZE]
set AUTO_HIGHLIGHT_DELAY [::LogCatch::Constants::get AUTO_HIGHLIGHT_DELAY]
set WaitingLabel [::LogCatch::Constants::get WAITING_LABEL]
set ReadingLabel [::LogCatch::Constants::get READING_LABEL]
set EOFLabel [::LogCatch::Constants::get EOF_LABEL]

set OS $::LogCatch::OS
set PLATFORM $::LogCatch::PLATFORM

# Initialize from state
set Devices ""
set Device ""
set LoadFile ""
set LoadFiles ""
set LoadedFiles ""
set LoadFileMode 0
set Fd ""
set LineCount 0
set Loading 0
set LogType "none"
set LastLogLevel "V"
set Encoding $CONST_DEFAULT_ENCODING
set eFilter ""
set iFilter ""
set ProcessFilters ""
set ProcessFiltersOld ""
set ProcessFilterExpression ""
set FilterDeadProcess 1
set ProcessAndOrTag "or"
set TagFilter ""
set IgnoreCaseFilter 0
set sWord ""
set sIndex 1.0
set TrackTail 0
set WrapMode "none"
set MenuFace "button"
set LogViewFontName "TkFixedFont"
set LogViewFontSize 10
set SDK_PATH $env(HOME)
set ADB_PATH ""
set NO_ADB 0
set Editor [::LogCatch::State::get Config Editor]
set AutoSaveDeviceLog 0
set HOME_PATH [regsub -all {\\} $env(HOME) {/}]
set AutoSaveDirectory "$HOME_PATH/${AppName}_AutoSavedDeviceLogs"
set AutoSaveFileName ""
set AutoSaveProcessId ""
set WaitingFd ""
set PollingUpdateTask ""
set trackTailTask ""
set NextFiles ""
set NextDevice ""
set Win "."
set sIdx 0
set pIndex 0.0
set sDir "-forward"
set sCnt 0
set LastKeyPress ""
set ClearAuto "none"
set ProcessPackageList ""
set UseGnuAwk [::LogCatch::State::get Config UseGnuAwk]
set AwkFound [::LogCatch::State::get Config AwkFound]

# Initialize UI status variables
set statusOne .b.linecount
set statusTwo .b.eof
set status3rd .b.source

# Initialize column display variables
set ShowTimestamps 1
set ShowModule 1
set ShowUID 1
set ShowPID 1
set ShowTID 1

# Initialize arrays
array set LogLevel {}
set LogLevel(selected) "Verbose"
array set hWord {}
array set HighlightWord {}

# Load UI
puts "Loading UI..."
source $runDir/src/ui/main_window.tcl
source $runDir/src/ui/ssh_config.tcl

# Load remaining procedures from LogCatch.tcl (everything after line 134)
puts "Loading core procedures..."
source $runDir/src/LogCatch.tcl

puts "LogCatch loaded successfully!"

# Check if awk is available and warn user
if {!$AwkFound} {
    puts "WARNING: awk not found!"
    after 1000 {
        global AwkFound PLATFORM
        if {!$AwkFound} {
            set msg "WARNING: 'awk' command not found!\n\n"
            append msg "LogCatch requires 'awk' to filter and process log files.\n"
            append msg "You will not be able to load log files until awk is installed.\n\n"
            
            if {$PLATFORM == "windows" || [info exists ::tcl_platform(os)] && $::tcl_platform(os) == "Windows NT"} {
                append msg "Please install Git for Windows (recommended):\n"
                append msg "  https://git-scm.com/download/win\n\n"
                append msg "Git for Windows includes awk and other useful Unix tools."
            } else {
                append msg "Please install awk/gawk using your package manager."
            }
            
            tk_messageBox \
                -title "LogCatch - Missing Dependency" \
                -message $msg \
                -type ok \
                -icon warning
        }
    }
}

