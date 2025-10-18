#==============================================================================
# Main Window UI - LogCatch Application
#==============================================================================

#------------------------------------------------------------------------------
# Helper Procedures
#------------------------------------------------------------------------------

# Build color options from foreground and background colors
proc buildColorOptions {fgcolor bgcolor} {
    set options ""
    if {$fgcolor ne ""} {
        append options "-foreground $fgcolor "
    }
    if {$bgcolor ne ""} {
        append options "-background $bgcolor"
    }
    return [string trim $options]
}

# Create a labeled entry with clear button
proc createFilterEntry {parent label varname clearCommand} {
    frame $parent
    pack [label $parent.label -text $label] -side left
    pack [entry $parent.entry -textvariable $varname] -side left -expand yes -fill x
    pack [button $parent.clear -text "Clear" -command $clearCommand -takefocus 0] -side right
    return $parent
}

#------------------------------------------------------------------------------
# Window Configuration
#------------------------------------------------------------------------------

wm deiconify .
wm title . $AppName
wm protocol . WM_DELETE_WINDOW safeQuit

# Set application icon
image create photo app_icon -file $runDir/icon_logcatch.gif
wm iconphoto . app_icon

#------------------------------------------------------------------------------
# Dark Theme Configuration
#------------------------------------------------------------------------------

# Configure dark theme colors
set dark_bg "#2b2b2b"
set dark_fg "#ffffff"
set dark_button_bg "#404040"
set dark_button_fg "#ffffff"
set dark_button_active "#606060"
set dark_entry_bg "#3a3a3a"
set dark_entry_fg "#ffffff"
set dark_frame_bg "#2b2b2b"

# Apply dark theme to main window
. configure -bg $dark_bg

#------------------------------------------------------------------------------
# Bottom Status Bar
#------------------------------------------------------------------------------

frame .b -relief raised -bg $dark_frame_bg
pack .b -side bottom -fill x

# Left side status items
pack [label .b.linecount -text "0" -relief ridge -bg $dark_frame_bg -fg $dark_fg] -side left
pack [label .b.eof -text $EOFLabel -relief ridge -fg red -bg $dark_frame_bg] -side left
pack [label .b.source -text "Source:" -relief ridge -bg $dark_frame_bg -fg $dark_fg] -side left

# Rounded button style
pack [button .b.editor -text "Editor" -command openEditor \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 8 -pady 2] -side left -padx 2

# Right side controls
pack [checkbutton .b.tracktail -text "TrackTail" -command "trackTail" \
    -variable TrackTail -relief ridge -bg $dark_frame_bg -fg $dark_fg \
    -selectcolor $dark_button_bg -activebackground $dark_frame_bg] -side right -padx 3
pack [label .b.wmode -text "LineWrap" -relief ridge -bg $dark_frame_bg -fg $dark_fg] -side right
pack [label .b.encode -text "Encoding" -relief ridge -bg $dark_frame_bg -fg $dark_fg] -side right
pack [label .b.logtype -text "LogType:" -relief ridge -bg $dark_frame_bg -fg $dark_fg] -side right

#------------------------------------------------------------------------------
# Menu Bar
#------------------------------------------------------------------------------

menu .mbar -bg $dark_frame_bg -fg $dark_fg -activebackground $dark_button_bg \
    -activeforeground $dark_button_fg -selectcolor $dark_button_bg

# Application menu
menu .mbar.f -tearoff 0 -bg $dark_frame_bg -fg $dark_fg \
    -activebackground $dark_button_bg -activeforeground $dark_button_fg \
    -selectcolor $dark_button_bg
.mbar.f add command -label "About" -command "showAbout" -underline 0
.mbar.f add separator
.mbar.f add command -label "Preferences" -command "showPreferences" -underline 0
.mbar.f add separator
.mbar.f add command -label "Quit" -command "safeQuit" -underline 0
.mbar add cascade -menu .mbar.f -label $AppName -underline 0

# Input Source menu
global InputSrc
.mbar add cascade -menu .mbar.i -label "Input Source" -underline 0
menu .mbar.i -tearoff 1 -bg $dark_frame_bg -fg $dark_fg \
    -activebackground $dark_button_bg -activeforeground $dark_button_fg \
    -selectcolor $dark_button_bg

# Devices submenu
.mbar.i add cascade -menu .mbar.i.d -label "Devices" -underline 0
menu .mbar.i.d -bg $dark_frame_bg -fg $dark_fg \
    -activebackground $dark_button_bg -activeforeground $dark_button_fg \
    -selectcolor $dark_button_bg
.mbar.i.d add command -label "Detect Devices" -command "detectDevices" -underline 0
.mbar.i.d add separator

.mbar.i add separator

# Files submenu
.mbar.i add cascade -menu .mbar.i.f -label "Files" -underline 0
menu .mbar.i.f -bg $dark_frame_bg -fg $dark_fg \
    -activebackground $dark_button_bg -activeforeground $dark_button_fg \
    -selectcolor $dark_button_bg
.mbar.i.f add command -label "Select File" -command "loadFile" -underline 0
.mbar.i.f add separator

#------------------------------------------------------------------------------
# Top Toolbar
#------------------------------------------------------------------------------

set t [frame .top -bg $dark_bg]
pack $t -side top -fill x -padx 5

# Rounded menu button
button $t.menu -text "Menus" -command "menuLogcatch $t.menu" \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 12 -pady 4
pack $t.menu -side left -padx 2

# Rounded source frame
pack [labelframe $t.sources -text "Source: " -labelanchor w \
    -bg $dark_frame_bg -fg $dark_fg -relief flat -bd 1] -side left

#------------------------------------------------------------------------------
# Menu Procedures
#------------------------------------------------------------------------------

# Show popup menu for LogCatch
proc menuLogcatch {w} {
    global dark_frame_bg dark_fg dark_button_bg dark_button_fg
    
    set m .logcatchmenu
    if {[winfo exist $m]} {
        destroy $m
    }
    
    menu $m -tearoff 0 -bg $dark_frame_bg -fg $dark_fg \
        -activebackground $dark_button_bg -activeforeground $dark_button_fg \
        -selectcolor $dark_button_bg
    $m add command -label "About" -command "showAbout"
    $m add separator
    $m add command -label "Preferences" -command "showPreferences"
    $m add separator
    $m add command -label "Quit" -command "safeQuit"
    
    # Position menu near button
    set x [expr {[winfo rootx $w] - [winfo width $w]}]
    set y [winfo rooty $w]
    tk_popup $m $x $y
}

# Show preferences dialog
proc showPreferences {} {
    global ADB_PATH MenuFace Editor dark_bg dark_fg dark_button_bg dark_button_fg \
           dark_button_active dark_entry_bg dark_entry_fg dark_frame_bg
    
    set w .preferences
    if {[winfo exists $w]} {
        raise $w
        return
    }
    
    # Create preferences window with dark theme
    toplevel $w -bg $dark_bg
    wm title $w "Preferences"
    wm protocol $w WM_DELETE_WINDOW "destroy $w"
    wm transient $w .
    
    # Bottom button frame
    pack [frame $w.bottom -relief raised -bg $dark_frame_bg] -fill x -expand yes -side bottom -anchor s
    pack [button $w.bottom.close -text "Close" -command "destroy $w" \
        -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
        -relief flat -bd 0 -padx 12 -pady 4] -side right
    
    # ADB Path configuration
    pack [frame $w.f1 -bg $dark_bg] -fill x
    pack [label $w.f1.label -text "ADB_PATH: " -bg $dark_bg -fg $dark_fg] -side left
    pack [label $w.f1.value -text "$ADB_PATH" -bg $dark_bg -fg $dark_fg] -side left
    pack [button $w.f1.change -text "Change" \
        -command "getAdbPath $w $w.f1.value" \
        -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
        -relief flat -bd 0 -padx 8 -pady 2] -side right
    
    # Menu Face configuration
    pack [frame $w.f2 -bg $dark_bg] -fill x
    pack [label $w.f2.label -text "Menu Face: " -bg $dark_bg -fg $dark_fg] -side left
    pack [radiobutton $w.f2.menubar -text "Menubar" \
        -value bar -variable MenuFace -command "changeMenuFace" \
        -bg $dark_bg -fg $dark_fg -selectcolor $dark_button_bg \
        -activebackground $dark_bg] -side left
    pack [radiobutton $w.f2.menubutton -text "MenuButton" \
        -value button -variable MenuFace -command "changeMenuFace" \
        -bg $dark_bg -fg $dark_fg -selectcolor $dark_button_bg \
        -activebackground $dark_bg] -side left
    pack [radiobutton $w.f2.menuboth -text "MenuBar and MenuButton" \
        -value both -variable MenuFace -command "changeMenuFace" \
        -bg $dark_bg -fg $dark_fg -selectcolor $dark_button_bg \
        -activebackground $dark_bg] -side left
    
    # External Editor configuration
    pack [frame $w.f3 -bg $dark_bg] -fill x
    pack [label $w.f3.label -text "External Editor Path: " -bg $dark_bg -fg $dark_fg] -side left
    pack [entry $w.f3.entry -textvariable Editor -bg $dark_entry_bg -fg $dark_entry_fg \
        -insertbackground $dark_fg -relief flat -bd 1] -side left -fill x -expand yes
    pack [button $w.f3.browse -text "Browse" \
        -command "changeEditor $w" \
        -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
        -relief flat -bd 0 -padx 8 -pady 2] -side right
    
    after 300 refreshGeometry $w
}

# Change menu display mode (bar, button, or both)
proc changeMenuFace {args} {
    global MenuFace
    
    puts "changeMenuFace: $MenuFace"
    pack forget .top.menu .top.sources
    
    switch $MenuFace {
        "bar" {
            . config -menu .mbar
            pack .top.sources -side left
        }
        "button" {
            . config -menu ""
            pack .top.menu -side left
            pack .top.sources -side left
        }
        "both" {
            . config -menu .mbar
            pack .top.menu -side left
            pack .top.sources -side left
        }
    }
}

# Browse and select external editor
proc changeEditor {w} {
    global Editor
    
    set path [tk_getOpenFile -parent $w]
    puts "changeEditor: $path"
    
    # Check if path is valid executable or macOS app bundle
    if {([file isdirectory $path] && \
         ([string match "*.app" $path] || [string match "*.app/" $path])) || \
        [file executable $path]} {
        set Editor $path
    }
}

# Placeholder for history browser feature
proc showHistoryBrowser {} {
    # TODO: Implement history browser
}

# Initialize menu face
changeMenuFace

#------------------------------------------------------------------------------
# Main Content Pane
#------------------------------------------------------------------------------

frame .p -bg $dark_bg
pack .p -side top -expand yes -fill both -ipadx 5 -ipady 5

# Source log type detector
source $runDir/core/log/types/detector.tcl

# Right pane (main log viewer area)
set r [frame .p.rf -bg $dark_bg]
pack $r -side right -anchor e -fill both -expand yes -padx 5 -pady 5

#------------------------------------------------------------------------------
# Filter Controls
#------------------------------------------------------------------------------

# Time Filter Section
set timeFilter [frame .p.rf.timefilter -bg $dark_bg]
pack $timeFilter -fill x -pady 2

# Time filter label
pack [label $timeFilter.label -text "Time Filter:" -bg $dark_bg -fg $dark_fg] -side left

# Start time
pack [label $timeFilter.startlabel -text "From:" -bg $dark_bg -fg $dark_fg] -side left
pack [entry $timeFilter.starttime -textvariable TimeFilterStart -bg $dark_entry_bg -fg $dark_entry_fg \
    -insertbackground $dark_fg -relief flat -bd 1 -width 16] -side left -padx 2

# End time  
pack [label $timeFilter.endlabel -text "To:" -bg $dark_bg -fg $dark_fg] -side left
pack [entry $timeFilter.endtime -textvariable TimeFilterEnd -bg $dark_entry_bg -fg $dark_entry_fg \
    -insertbackground $dark_fg -relief flat -bd 1 -width 16] -side left -padx 2

# Time filter buttons
pack [button $timeFilter.clear -text "Clear Time" -command "clearTimeFilter" \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 8 -pady 2] -side left -padx 2

pack [button $timeFilter.apply -text "Apply Time Filter" -command "applyTimeFilter" \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 8 -pady 2] -side left -padx 2

# Quick time presets
pack [button $timeFilter.last1h -text "Last 1H" -command "setTimeFilterLast 1" \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 6 -pady 2] -side left -padx 1

pack [button $timeFilter.last6h -text "Last 6H" -command "setTimeFilterLast 6" \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 6 -pady 2] -side left -padx 1

pack [button $timeFilter.last24h -text "Last 24H" -command "setTimeFilterLast 24" \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 6 -pady 2] -side left -padx 1

# Bind time filter entries
bind $timeFilter.starttime <Return> "applyTimeFilter"
bind $timeFilter.endtime <Return> "applyTimeFilter"

# Log Level and Process/Tag filters
set hks [frame .p.rf.hks -bg $dark_bg]
pack $hks -fill x

# Log Level selector
pack [labelframe $hks.loglevelframe -text "LogLevel: " -labelanchor w \
    -bg $dark_frame_bg -fg $dark_fg -relief flat -bd 1] \
    -side left -padx 2
set LogLevelView ".p.rf.hks.loglevelframe.loglevel"
pack [ttk::combobox $LogLevelView -textvariable LogLevel(selected) \
    -state readonly -values $LogLevelsLong -width 7] -side left
bind $LogLevelView <<ComboboxSelected>> "after 300 openSource"

# Case sensitivity toggle (if GNU Awk is available)
if {$UseGnuAwk} {
    pack [checkbutton $hks.caseinsensitive -text "Ignore case for filters" \
        -command "after 300 openSource" -variable IgnoreCaseFilter \
        -relief ridge -bg $dark_bg -fg $dark_fg -selectcolor $dark_button_bg \
        -activebackground $dark_bg] -side left
}

# Process filter
set wProcessFilter $hks.process
pack [label $hks.labelprocess -text "Process Filter: " -bg $dark_bg -fg $dark_fg] -side left
pack [button $wProcessFilter -command "after 0 showProcessList $wProcessFilter" \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 8 -pady 2] -side left

# Process/Tag operator (AND/OR)
set wProcessAndOr $hks.or
pack [button $wProcessAndOr -text " OR " \
    -command "changeProcessTagComplex $hks.or" \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 8 -pady 2] -side left

# Tag filter
pack [label $hks.taglbl -text "Tag Filter: " -bg $dark_bg -fg $dark_fg] -side left
pack [entry $hks.tagent -textvariable TagFilter -bg $dark_entry_bg -fg $dark_entry_fg \
    -insertbackground $dark_fg -relief flat -bd 1] \
    -side left -fill x -expand yes
pack [button $hks.tagclr -text "Clear" \
    -command "set TagFilter \"\"" -takefocus 0 \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 8 -pady 2] -side right
bind $hks.tagent <Return> openSource

# Inclusive filter
set filsi [frame .p.rf.filsi -bg $dark_bg]
pack $filsi -fill x
pack [label $filsi.label -text "Inclusive Filter:" -bg $dark_bg -fg $dark_fg] -side left
pack [entry $filsi.entry -textvariable iFilter -bg $dark_entry_bg -fg $dark_entry_fg \
    -insertbackground $dark_fg -relief flat -bd 1] \
    -side left -expand yes -fill x
pack [button $filsi.clear -text "Clear" \
    -command "set iFilter \"\"" -takefocus 0 \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 8 -pady 2] -side right

# Exclusive filter
set filse [frame .p.rf.filse -bg $dark_bg]
pack $filse -fill x
pack [label $filse.label -text "Exclusive Filter:" -bg $dark_bg -fg $dark_fg] -side left
pack [entry $filse.entry -textvariable eFilter -bg $dark_entry_bg -fg $dark_entry_fg \
    -insertbackground $dark_fg -relief flat -bd 1] \
    -side left -expand yes -fill x
pack [button $filse.clear -text "Clear" \
    -command "set eFilter \"\"" -takefocus 0 \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 8 -pady 2] -side right

# Bind filter entries after both are created
bind $filsi.entry <Return> "updateFilter $filsi.entry $filse.entry"
bind $filse.entry <Return> "updateFilter $filsi.entry $filse.entry"

#------------------------------------------------------------------------------
# Search and Highlight Controls
#------------------------------------------------------------------------------

set fsrch [frame .p.rf.search -bg $dark_bg]
pack $fsrch -fill x

# Clear Log button with rounded style
pack [button $fsrch.clear -text "Clear Log" -command clearLogView \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 12 -pady 4] -side right

# Highlight label
pack [label $fsrch.highlight -text "Highlight:" -bg $dark_bg -fg $dark_fg] -side left

# Initialize color tags
global LogLevelTags TextViewColorOptions
set LogLevelTags [list colorBlk colorBlu colorGre colorOrg colorRed colorBlk colorBlk]
set TextViewColorTag "colorTextView"

# Load text color definitions
source $runDir/utils/text_colors.tcl

# Create highlight entry fields for each color tag
set colorIndex 1
foreach colorTag [lsort [array names TextColorTags]] {
    # Skip log level tags
    if {[lsearch $LogLevelTags $colorTag] >= 0} {
        continue
    }
    
    set fgcolor [lindex $TextColorTags($colorTag) 0]
    set bgcolor [lindex $TextColorTags($colorTag) 1]
    set colorOptions [buildColorOptions $fgcolor $bgcolor]
    
    # Handle text view color tag separately
    if {$colorTag eq $TextViewColorTag} {
        set TextViewColorOptions $colorOptions
        continue
    }
    
    puts "highlightColor: $colorOptions"
    
    # Create highlight entry and counter
    eval entry ${fsrch}.hword${colorIndex} -textvariable hWord(${colorTag}) $colorOptions
    pack ${fsrch}.hword${colorIndex} -side left
    
    eval label ${fsrch}.hword${colorIndex}cnt $colorOptions
    pack ${fsrch}.hword${colorIndex}cnt -side left
    
    # Bind events
    bind ${fsrch}.hword${colorIndex} <Return> "highlightWord $colorTag"
    bind ${fsrch}.hword${colorIndex} <KeyPress> "autoHighlight $colorTag"
    bind ${fsrch}.hword${colorIndex} <KeyPress> "+seekHighlight $colorTag %K"
    bind ${fsrch}.hword${colorIndex} <Triple-Left> "nearHighlight $colorTag %K %i"
    bind ${fsrch}.hword${colorIndex} <Triple-Right> "nearHighlight $colorTag %K %i"
    
    set HighlightWord($colorTag) "${fsrch}.hword${colorIndex} 0 0 {} {}"
    
    # macOS specific width adjustment
    if {$OS eq "Darwin"} {
        ${fsrch}.hword${colorIndex} config -width 13
    }
    
    incr colorIndex
}

#------------------------------------------------------------------------------
# Log Viewer Text Widget
#------------------------------------------------------------------------------

set LogView $r.l
puts "TextView Options: $TextViewColorOptions"

# Create text widget with scrollbars and dark theme
eval text $r.l $TextViewColorOptions \
    -xscrollcommand \"$r.s0 set\" \
    -yscrollcommand \"$r.s1 set\" \
    -wrap $WrapMode -bg $dark_entry_bg -fg $dark_entry_fg \
    -insertbackground $dark_fg -selectbackground $dark_button_bg \
    -selectforeground $dark_button_fg

scrollbar $r.s0 -orient horizontal -command "$r.l xview" \
    -bg $dark_frame_bg -troughcolor $dark_bg \
    -activebackground $dark_button_bg -relief flat -bd 0
scrollbar $r.s1 -command "$r.l yview" \
    -bg $dark_frame_bg -troughcolor $dark_bg \
    -activebackground $dark_button_bg -relief flat -bd 0

bind $LogView <1> "focus $LogView"

# Pack scrollbars and text widget
pack $r.s1 -side right -anchor e -fill y
pack $r.l -anchor e -fill both -expand yes
pack $r.s0 -anchor s -fill x

# Set global reference
global logview
set logview $r.l

# Configure color tags for log view
foreach colorTag [array names TextColorTags] {
    if {$colorTag eq $TextViewColorTag} {
        continue
    }
    
    set fgcolor [lindex $TextColorTags($colorTag) 0]
    set bgcolor [lindex $TextColorTags($colorTag) 1]
    set colorOptions [buildColorOptions $fgcolor $bgcolor]
    
    puts "Configuring tag $colorTag: $colorOptions"
    eval $logview tag config $colorTag $colorOptions
}

#------------------------------------------------------------------------------
# Log View Context Menu
#------------------------------------------------------------------------------

menu .logmenu -tearoff 0 -bg $dark_frame_bg -fg $dark_fg \
    -activebackground $dark_button_bg -activeforeground $dark_button_fg \
    -selectcolor $dark_button_bg

# Basic commands
.logmenu add command -label "Save all lines" -command "saveLines all"
.logmenu add command -label "Save selected lines" -command "saveLines selected"
.logmenu add separator
.logmenu add command -label "Select all lines" -command "selectLines all"
.logmenu add separator

# Clear log submenu
.logmenu add cascade -menu .logmenu.clear -label "Clear Log..."
menu .logmenu.clear -tearoff 0 -bg $dark_frame_bg -fg $dark_fg \
    -activebackground $dark_button_bg -activeforeground $dark_button_fg \
    -selectcolor $dark_button_bg

# Auto-clear submenu (disabled)
.logmenu.clear add cascade -menu .logmenu.clear.auto \
    -label "Clear Auto (disabled)" -state disabled
menu .logmenu.clear.auto -tearoff 0 -bg $dark_frame_bg -fg $dark_fg \
    -activebackground $dark_button_bg -activeforeground $dark_button_fg \
    -selectcolor $dark_button_bg
.logmenu.clear.auto add radiobutton -value none -variable ClearAuto \
    -label "None - leaving all" -command ""
.logmenu.clear.auto add radiobutton -value 3000 -variable ClearAuto \
    -label "Auto - leaving latest 3000 lines" -command ""
.logmenu.clear.auto add radiobutton -value 5000 -variable ClearAuto \
    -label "Auto - leaving latest 5000 lines" -command ""
.logmenu.clear.auto add radiobutton -value 8000 -variable ClearAuto \
    -label "Auto - leaving latest 8000 lines" -command ""

.logmenu.clear add separator
.logmenu.clear add command -label "Clear All" -command "clearLogView"

# Highlight submenu (currently unused)
menu .logmenu.hi -tearoff 0 -bg $dark_frame_bg -fg $dark_fg \
    -activebackground $dark_button_bg -activeforeground $dark_button_fg \
    -selectcolor $dark_button_bg
.logmenu.hi add command -label "Yellow" -command "highlight yellow"
.logmenu.hi add command -label "Purple" -command "highlight purple"
.logmenu.hi add command -label "Pink" -command "highlight pink"
.logmenu.hi add command -label "Light Green" -command "highlight lightgreen"

# Filter inclusive submenu (currently unused)
menu .logmenu.fi -tearoff 0 -bg $dark_frame_bg -fg $dark_fg \
    -activebackground $dark_button_bg -activeforeground $dark_button_fg \
    -selectcolor $dark_button_bg
.logmenu.fi add command -label "Start time by this line" -command "addFilter stime in"
.logmenu.fi add command -label "Stop time by this line" -command "addFilter etime in"
.logmenu.fi add command -label "Process by this line" -command "addFilter process in"
.logmenu.fi add command -label "Tag by this line" -command "addFilter tag in"
.logmenu.fi add command -label "Thread by this line" -command "addFilter thread in"

# Filter exclusive submenu (currently unused)
menu .logmenu.fe -tearoff 0 -bg $dark_frame_bg -fg $dark_fg \
    -activebackground $dark_button_bg -activeforeground $dark_button_fg \
    -selectcolor $dark_button_bg
.logmenu.fe add command -label "Start time by this line" -command "addFilter stime ex"
.logmenu.fe add command -label "Stop time by this line" -command "addFilter etime ex"
.logmenu.fe add command -label "Process by this line" -command "addFilter process ex"
.logmenu.fe add command -label "Tag by this line" -command "addFilter tag ex"
.logmenu.fe add command -label "Thread by this line" -command "addFilter thread ex"

# Bind context menu to right-click and middle-click
bind $logview <3> {tk_popup .logmenu %X %Y}
bind $logview <2> {tk_popup .logmenu %X %Y}

#------------------------------------------------------------------------------
# Log View Font Configuration
#------------------------------------------------------------------------------

$logview config -font $LogViewFontName
set LogViewFontSize [font config $LogViewFontName -size]

# Platform-specific font zoom bindings
if {$OS eq "Linux"} {
    bind $logview <Control-Button-4> "+ changeFontSize LogViewFontName LogViewFontSize 1"
    bind $logview <Control-Button-5> "+ changeFontSize LogViewFontName LogViewFontSize -1"
} else {
    bind $logview <Control-MouseWheel> "+ changeFontSize LogViewFontName LogViewFontSize %D"
}

#------------------------------------------------------------------------------
# Wrap Mode Menu
#------------------------------------------------------------------------------

proc wrapMenu {} {
    global WrapMode dark_frame_bg dark_fg dark_button_bg dark_button_fg
    
    set m .wmode
    menu $m -tearoff 0 -bg $dark_frame_bg -fg $dark_fg \
        -activebackground $dark_button_bg -activeforeground $dark_button_fg \
        -selectcolor $dark_button_bg
    $m add radiobutton -label "None" -value none \
        -variable WrapMode -command changeWrapMode
    $m add radiobutton -label "Char" -value char \
        -variable WrapMode -command changeWrapMode
    $m add radiobutton -label "Word" -value word \
        -variable WrapMode -command changeWrapMode
    
    bind .b.wmode <1> "tk_popup $m %X %Y"
}

# Initialize wrap menu
wrapMenu

#------------------------------------------------------------------------------
# Time Filter Procedures
#------------------------------------------------------------------------------

# Clear time filter
proc clearTimeFilter {} {
    global TimeFilterStart TimeFilterEnd
    set TimeFilterStart ""
    set TimeFilterEnd ""
    applyTimeFilter
}

# Set time filter to last N hours
proc setTimeFilterLast {hours} {
    global TimeFilterStart TimeFilterEnd
    
    set currentTime [clock seconds]
    set startTime [expr {$currentTime - ($hours * 3600)}]
    
    set TimeFilterEnd [clock format $currentTime -format "%Y-%m-%d %H:%M:%S"]
    set TimeFilterStart [clock format $startTime -format "%Y-%m-%d %H:%M:%S"]
    
    applyTimeFilter
}

# Apply time filter
proc applyTimeFilter {} {
    global TimeFilterStart TimeFilterEnd TimeFilterActive
    
    if {$TimeFilterStart ne "" || $TimeFilterEnd ne ""} {
        set TimeFilterActive 1
        puts "Time Filter Applied: $TimeFilterStart to $TimeFilterEnd"
        # Trigger log refresh with time filter
        after 300 openSource
    } else {
        set TimeFilterActive 0
        puts "Time Filter Cleared"
        after 300 openSource
    }
}

# Parse time string to seconds
proc parseTimeString {timeStr} {
    # Support multiple time formats
    set formats {
        "%Y-%m-%d %H:%M:%S"
        "%Y-%m-%d %H:%M"
        "%m/%d/%Y %H:%M:%S"
        "%m/%d/%Y %H:%M"
        "%d/%m/%Y %H:%M:%S"
        "%d/%m/%Y %H:%M"
    }
    
    foreach format $formats {
        if {[catch {clock scan $timeStr -format $format} result]} {
            continue
        } else {
            return $result
        }
    }
    
    # Try default parsing
    if {[catch {clock scan $timeStr} result]} {
        return -1
    } else {
        return $result
    }
}

# Check if log line matches time filter
proc matchesTimeFilter {logLine} {
    global TimeFilterStart TimeFilterEnd TimeFilterActive
    
    if {!$TimeFilterActive} {
        return 1
    }
    
    # Extract timestamp from log line (assuming standard Android log format)
    if {[regexp {^(\d{2}-\d{2} \d{2}:\d{2}:\d{2}\.\d{3})} $logLine match timestamp]} {
        # Convert Android log timestamp to standard format
        set currentYear [clock format [clock seconds] -format "%Y"]
        set fullTimestamp "$currentYear-$timestamp"
        
        # Parse the timestamp
        if {[catch {clock scan $fullTimestamp -format "%Y-%m-%d %H:%M:%S.%N"} logTime]} {
            # If parsing fails, allow the line through
            return 1
        }
        
        # Check start time filter
        if {$TimeFilterStart ne ""} {
            set startTime [parseTimeString $TimeFilterStart]
            if {$startTime != -1 && $logTime < $startTime} {
                return 0
            }
        }
        
        # Check end time filter
        if {$TimeFilterEnd ne ""} {
            set endTime [parseTimeString $TimeFilterEnd]
            if {$endTime != -1 && $logTime > $endTime} {
                return 0
            }
        }
        
        return 1
    }
    
    # If no timestamp found, allow the line through
    return 1
}

#==============================================================================
# End of Main Window UI
#==============================================================================
