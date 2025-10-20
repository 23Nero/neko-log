#==============================================================================
# Main Window UI - LogCatch Application
#==============================================================================

#------------------------------------------------------------------------------
# Modern Rounded Styles
#------------------------------------------------------------------------------

# Configure modern rounded button styles with shadow effect
ttk::style configure Rounded.TButton \
    -background #4A90E2 -foreground white \
    -relief raised -borderwidth 3 \
    -padding {12 6} -font "TkDefaultFont 9 bold" \
    -lightcolor #6BB6FF -darkcolor #2C5F8A
ttk::style map Rounded.TButton \
    -background {active #357ABD pressed #2C5F8A} \
    -lightcolor {active #5A9FE8 pressed #4A8FCC} \
    -darkcolor {active #1E4A6B pressed #0F2A3B}

ttk::style configure Rounded.TMenubutton \
    -background #8E44AD -foreground white \
    -relief raised -borderwidth 3 \
    -padding {8 4} -font "TkDefaultFont 9 bold" \
    -lightcolor #B19CD9 -darkcolor #6A3480
ttk::style map Rounded.TMenubutton \
    -background {active #7D3C98 pressed #6A3480} \
    -lightcolor {active #A68CC9 pressed #9B7BC9} \
    -darkcolor {active #5A2A70 pressed #4A1A60}

# Clear button style with enhanced 3D effect
ttk::style configure Clear.TButton \
    -background #E74C3C -foreground white \
    -relief raised -borderwidth 3 \
    -padding {8 4} -font "TkDefaultFont 8 bold" \
    -lightcolor #F1948A -darkcolor #A93226
ttk::style map Clear.TButton \
    -background {active #C0392B pressed #A93226} \
    -lightcolor {active #E67E22 pressed #D35400} \
    -darkcolor {active #922B21 pressed #7B241C}

# Process button style
ttk::style configure Process.TButton \
    -background #27AE60 -foreground white \
    -relief raised -borderwidth 2 \
    -padding {8 2} -font "TkDefaultFont 8 bold"
ttk::style map Process.TButton \
    -background {active #229954 pressed #1E8449}

# OR button style
ttk::style configure OR.TButton \
    -background #9B59B6 -foreground white \
    -relief raised -borderwidth 2 \
    -padding {8 2} -font "TkDefaultFont 8 bold"
ttk::style map OR.TButton \
    -background {active #8E44AD pressed #7D3C98}

# Clear Log button style
ttk::style configure ClearLog.TButton \
    -background #E67E22 -foreground white \
    -relief raised -borderwidth 2 \
    -padding {12 4} -font "TkDefaultFont 9 bold"
ttk::style map ClearLog.TButton \
    -background {active #D35400 pressed #BA4A00}

# Search button style
ttk::style configure Search.TButton \
    -background #3498DB -foreground white \
    -relief raised -borderwidth 2 \
    -padding {8 2} -font "TkDefaultFont 10 bold"
ttk::style map Search.TButton \
    -background {active #2980B9 pressed #1F618D}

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
image create photo app_icon -file $runDir/src/icon_logcatch.gif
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

# Modern rounded button style with ttk
ttk::button .b.editor -text "Editor" -command openEditor \
    -style "Rounded.TButton"
pack .b.editor -side left -padx 2

# Right side controls
pack [label .b.zoom -text "100%" -relief ridge -bg $dark_frame_bg -fg $dark_fg] -side right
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

# SSH submenu
.mbar.i add cascade -menu .mbar.i.s -label "SSH" -underline 0
menu .mbar.i.s -bg $dark_frame_bg -fg $dark_fg \
    -activebackground $dark_button_bg -activeforeground $dark_button_fg \
    -selectcolor $dark_button_bg
.mbar.i.s add command -label "Configure SSH" -command "::LogCatch::SSH::UI::createSshConfigDialog" -underline 0
.mbar.i.s add command -label "SSH Status" -command "::LogCatch::SSH::UI::showSshStatus" -underline 0
.mbar.i.s add separator
.mbar.i.s add command -label "Stop SSH" -command "::LogCatch::SSH::UI::stopSshConnection" -underline 0

.mbar.i add separator

# Files submenu
.mbar.i add cascade -menu .mbar.i.f -label "Files" -underline 0
menu .mbar.i.f -bg $dark_frame_bg -fg $dark_fg \
    -activebackground $dark_button_bg -activeforeground $dark_button_fg \
    -selectcolor $dark_button_bg
.mbar.i.f add command -label "Select File" -command "loadFile" -underline 0
.mbar.i.f add separator

# View menu
.mbar add cascade -menu .mbar.v -label "View" -underline 0
menu .mbar.v -tearoff 0 -bg $dark_frame_bg -fg $dark_fg \
    -activebackground $dark_button_bg -activeforeground $dark_button_fg \
    -selectcolor $dark_button_bg
.mbar.v add command -label "Zoom In" -command "changeFontSize LogViewFontName LogViewFontSize 1" \
    -accelerator "Ctrl++"
.mbar.v add command -label "Zoom Out" -command "changeFontSize LogViewFontName LogViewFontSize -1" \
    -accelerator "Ctrl+-"
.mbar.v add command -label "Reset Zoom" -command "resetFontSize LogViewFontName LogViewFontSize \$DefaultFontSize" \
    -accelerator "Ctrl+0"
.mbar.v add separator
.mbar.v add command -label "Search Panel" -command "toggleSearchPanel" -accelerator "Ctrl+Shift+F"
.mbar.v add command -label "Search Dialog" -command "openSearchDialog" -accelerator "Ctrl+F"

#------------------------------------------------------------------------------
# Top Toolbar
#------------------------------------------------------------------------------

set t [frame .top -bg $dark_bg]
pack $t -side top -fill x -padx 5

# Rounded menu button with ttk
ttk::button $t.menu -text "Menus" -command "menuLogcatch $t.menu" \
    -style "Rounded.TButton"
pack $t.menu -side left -padx 2

# Rounded source frame
pack [labelframe $t.sources -text "Source: " -labelanchor w \
    -bg $dark_frame_bg -fg $dark_fg -relief flat -bd 1] -side left


# Column control dropdown (replaces timestamp button)
ttk::menubutton $t.columnControl -text "Columns" -menu $t.columnControl.menu \
    -style "Rounded.TMenubutton"
pack $t.columnControl -side right -padx 2

# Create column control menu
menu $t.columnControl.menu -bg $dark_bg -fg $dark_fg -activebackground $dark_button_active \
    -relief flat -bd 1

# Add column toggle options
$t.columnControl.menu add checkbutton -label "Show Time" -variable ShowTimestamps \
    -command toggleColumnDisplay

$t.columnControl.menu add checkbutton -label "Show Module" -variable ShowModule \
    -command toggleColumnDisplay

$t.columnControl.menu add checkbutton -label "Show UID" -variable ShowUID \
    -command toggleColumnDisplay

$t.columnControl.menu add checkbutton -label "Show PID" -variable ShowPID \
    -command toggleColumnDisplay

$t.columnControl.menu add checkbutton -label "Show TID" -variable ShowTID \
    -command toggleColumnDisplay

$t.columnControl.menu add separator

$t.columnControl.menu add command -label "Show All Columns" -command "showAllColumns"

$t.columnControl.menu add command -label "Hide All Columns" -command "hideAllColumns"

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
source $runDir/src/core/log/types/detector.tcl

# Search panel (VS Code style - right side)
set searchPanel [frame .p.search_panel -bg $dark_bg -width 300]
# Initially hidden
pack forget $searchPanel

# Right pane (main log viewer area)
set r [frame .p.rf -bg $dark_bg]
pack $r -side right -anchor e -fill both -expand yes -padx 5 -pady 5

#------------------------------------------------------------------------------
# Filter Controls
#------------------------------------------------------------------------------


# Log Level and Process/Tag filters
set hks [frame .p.rf.hks -bg $dark_bg]
pack $hks -fill x

# Log Level selector
pack [labelframe $hks.loglevelframe -text "LogLevel: " -labelanchor w \
    -bg $dark_frame_bg -fg $dark_fg -relief flat -bd 1] \
    -side left -padx 2
set LogLevelView ".p.rf.hks.loglevelframe.loglevel"
# Modern LogLevel combobox with custom styling
ttk::combobox $LogLevelView -textvariable LogLevel(selected) \
    -state readonly -values $LogLevelsLong -width 7
# Configure modern style
ttk::style configure Modern.TCombobox \
    -fieldbackground #2C3E50 -foreground white -borderwidth 2 \
    -relief raised -arrowcolor white
ttk::style map Modern.TCombobox \
    -fieldbackground {readonly #2C3E50} \
    -foreground {readonly white}
pack $LogLevelView -side left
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
ttk::button $wProcessFilter -command "after 0 showProcessList $wProcessFilter" \
    -style "Process.TButton"
pack $wProcessFilter -side left

# Process/Tag operator (AND/OR)
set wProcessAndOr $hks.or
ttk::button $wProcessAndOr -text " OR " \
    -command "changeProcessTagComplex $hks.or" \
    -style "OR.TButton"
pack $wProcessAndOr -side left

# Tag filter
pack [label $hks.taglbl -text "Tag Filter: " -bg $dark_bg -fg $dark_fg] -side left
pack [entry $hks.tagent -textvariable TagFilter -bg $dark_entry_bg -fg $dark_entry_fg \
    -insertbackground $dark_fg -relief flat -bd 1] \
    -side left -fill x -expand yes
ttk::button $hks.tagclr -text "Clear" \
    -command "set TagFilter \"\"" -takefocus 0 \
    -style "Clear.TButton"
pack $hks.tagclr -side right
bind $hks.tagent <Return> openSource

# Inclusive filter
set filsi [frame .p.rf.filsi -bg $dark_bg]
pack $filsi -fill x
pack [label $filsi.label -text "Inclusive Filter:" -bg $dark_bg -fg $dark_fg] -side left
pack [entry $filsi.entry -textvariable iFilter -bg $dark_entry_bg -fg $dark_entry_fg \
    -insertbackground $dark_fg -relief flat -bd 1] \
    -side left -expand yes -fill x
ttk::button $filsi.clear -text "Clear" \
    -command "set iFilter \"\"" -takefocus 0 \
    -style "Clear.TButton"
pack $filsi.clear -side right

# Exclusive filter
set filse [frame .p.rf.filse -bg $dark_bg]
pack $filse -fill x
pack [label $filse.label -text "Exclusive Filter:" -bg $dark_bg -fg $dark_fg] -side left
pack [entry $filse.entry -textvariable eFilter -bg $dark_entry_bg -fg $dark_entry_fg \
    -insertbackground $dark_fg -relief flat -bd 1] \
    -side left -expand yes -fill x
ttk::button $filse.clear -text "Clear" \
    -command "set eFilter \"\"" -takefocus 0 \
    -style "Clear.TButton"
pack $filse.clear -side right

# Bind filter entries after both are created
bind $filsi.entry <Return> "updateFilter $filsi.entry $filse.entry"
bind $filse.entry <Return> "updateFilter $filsi.entry $filse.entry"

#------------------------------------------------------------------------------
# Search and Highlight Controls
#------------------------------------------------------------------------------

set fsrch [frame .p.rf.search -bg $dark_bg]
pack $fsrch -fill x

# Clear Log button with rounded style
ttk::button $fsrch.clear -text "Clear Log" -command clearLogView \
    -style "ClearLog.TButton"
pack $fsrch.clear -side right

# Highlight label
pack [label $fsrch.highlight -text "Highlight:" -bg $dark_bg -fg $dark_fg] -side left

# Initialize color tags
global LogLevelTags TextViewColorOptions
# Map log levels to color tags: V D I W E A F
set LogLevelTags [list colorBlk colorBlu colorGre colorOrg colorRed colorRed colorFat]
set TextViewColorTag "colorTextView"

# Load text color definitions
source $runDir/src/utils/text_colors.tcl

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

# Scrollbars (create first)
scrollbar $r.s0 -orient horizontal -command "$r.l xview" \
    -bg #505050 -troughcolor $dark_bg \
    -activebackground #707070 -relief raised -bd 1 \
    -highlightthickness 0 -width 12
scrollbar $r.s1 -orient vertical -command "syncScroll" \
    -bg #505050 -troughcolor $dark_bg \
    -activebackground #707070 -relief raised -bd 1 \
    -highlightthickness 0 -width 12

# Line number text widget (VSCode-style)
text $r.linenum -width 6 -bg "#1e1e1e" -fg "#858585" \
    -relief flat -bd 0 -highlightthickness 0 \
    -state disabled -takefocus 0 \
    -font $LogViewFontName \
    -cursor arrow

# Main log content text widget
eval text $r.l $TextViewColorOptions \
    -xscrollcommand \"$r.s0 set\" \
    -yscrollcommand \"syncScrollbar\" \
    -wrap $WrapMode -bg $dark_entry_bg -fg $dark_entry_fg \
    -insertbackground #ffffff -selectbackground $dark_button_bg \
    -selectforeground $dark_button_fg \
    -insertwidth 3 -insertofftime 300 -insertontime 600 \
    -takefocus 1 -highlightthickness 1 -highlightcolor #4a90d9

# Bind events
# Single click - position cursor
bind $LogView <1> {
    focus %W
    %W mark set insert @%x,%y
    %W mark set anchor insert
    %W tag remove sel 1.0 end
    highlightCurrentLine
    break
}

# Click and drag - select text
bind $LogView <B1-Motion> {
    set pos [%W index @%x,%y]
    if {[%W compare $pos < anchor]} {
        %W tag remove sel 1.0 end
        %W tag add sel $pos anchor
    } else {
        %W tag remove sel 1.0 end
        %W tag add sel anchor $pos
    }
    %W mark set insert $pos
    break
}

# Double click - select word
bind $LogView <Double-1> {
    focus %W
    set pos [%W index @%x,%y]
    set start [%W index "$pos wordstart"]
    set end [%W index "$pos wordend"]
    %W tag remove sel 1.0 end
    %W tag add sel $start $end
    %W mark set insert $end
    break
}

# Triple click - select line
bind $LogView <Triple-1> {
    focus %W
    set pos [%W index @%x,%y]
    set start [%W index "$pos linestart"]
    set end [%W index "$pos lineend"]
    %W tag remove sel 1.0 end
    %W tag add sel $start $end
    %W mark set insert $end
    break
}

# Shift+Click - extend selection
bind $LogView <Shift-1> {
    set pos [%W index @%x,%y]
    if {[%W tag ranges sel] ne ""} {
        set selStart [lindex [%W tag ranges sel] 0]
        if {[%W compare $pos < $selStart]} {
            %W tag remove sel 1.0 end
            %W tag add sel $pos $selStart
        } else {
            %W tag remove sel 1.0 end
            %W tag add sel $selStart $pos
        }
    } else {
        if {[%W compare $pos < insert]} {
            %W tag add sel $pos insert
        } else {
            %W tag add sel insert $pos
        }
    }
    %W mark set insert $pos
    break
}

# Arrow keys to move cursor
bind $LogView <Up> {
    %W mark set insert "insert - 1 line"
    %W see insert
    highlightCurrentLine
    break
}
bind $LogView <Down> {
    %W mark set insert "insert + 1 line"
    %W see insert
    highlightCurrentLine
    break
}
bind $LogView <Left> {
    %W mark set insert "insert - 1 char"
    %W see insert
    break
}
bind $LogView <Right> {
    %W mark set insert "insert + 1 char"
    %W see insert
    break
}

# Home/End keys for line navigation
bind $LogView <Home> {
    %W mark set insert "insert linestart"
    %W see insert
    break
}
bind $LogView <End> {
    %W mark set insert "insert lineend"
    %W see insert
    break
}

# Page Up/Down for page navigation
bind $LogView <Prior> {
    %W yview scroll -1 pages
    %W mark set insert @0,0
    highlightCurrentLine
    break
}
bind $LogView <Next> {
    %W yview scroll 1 pages
    %W mark set insert @0,0
    highlightCurrentLine
    break
}

# Ctrl+Home/End for document navigation
bind $LogView <Control-Home> {
    %W mark set insert 1.0
    %W see insert
    highlightCurrentLine
    break
}
bind $LogView <Control-End> {
    %W mark set insert end
    %W see insert
    highlightCurrentLine
    break
}

# Shift+Arrow keys for text selection
bind $LogView <Shift-Up> {
    set oldPos [%W index insert]
    %W mark set insert "insert - 1 line"
    if {[%W tag ranges sel] eq ""} {
        %W tag add sel $oldPos insert
    } else {
        set selStart [lindex [%W tag ranges sel] 0]
        set selEnd [lindex [%W tag ranges sel] 1]
        if {[%W compare insert < $selStart]} {
            %W tag remove sel 1.0 end
            %W tag add sel insert $selEnd
        } else {
            %W tag remove sel 1.0 end
            %W tag add sel $selStart insert
        }
    }
    %W see insert
    break
}
bind $LogView <Shift-Down> {
    set oldPos [%W index insert]
    %W mark set insert "insert + 1 line"
    if {[%W tag ranges sel] eq ""} {
        %W tag add sel $oldPos insert
    } else {
        set selStart [lindex [%W tag ranges sel] 0]
        set selEnd [lindex [%W tag ranges sel] 1]
        if {[%W compare insert > $selEnd]} {
            %W tag remove sel 1.0 end
            %W tag add sel $selStart insert
        } else {
            %W tag remove sel 1.0 end
            %W tag add sel insert $selEnd
        }
    }
    %W see insert
    break
}
bind $LogView <Shift-Left> {
    set oldPos [%W index insert]
    %W mark set insert "insert - 1 char"
    if {[%W tag ranges sel] eq ""} {
        %W tag add sel insert $oldPos
    } else {
        set selStart [lindex [%W tag ranges sel] 0]
        set selEnd [lindex [%W tag ranges sel] 1]
        if {[%W compare insert < $selStart]} {
            %W tag remove sel 1.0 end
            %W tag add sel insert $selEnd
        } else {
            %W tag remove sel 1.0 end
            %W tag add sel $selStart insert
        }
    }
    %W see insert
    break
}
bind $LogView <Shift-Right> {
    set oldPos [%W index insert]
    %W mark set insert "insert + 1 char"
    if {[%W tag ranges sel] eq ""} {
        %W tag add sel $oldPos insert
    } else {
        set selStart [lindex [%W tag ranges sel] 0]
        set selEnd [lindex [%W tag ranges sel] 1]
        if {[%W compare insert > $selEnd]} {
            %W tag remove sel 1.0 end
            %W tag add sel $selStart insert
        } else {
            %W tag remove sel 1.0 end
            %W tag add sel insert $selEnd
        }
    }
    %W see insert
    break
}

# Ctrl+A - Select all
bind $LogView <Control-a> {
    %W tag remove sel 1.0 end
    %W tag add sel 1.0 end
    break
}
bind $LogView <Control-A> {
    %W tag remove sel 1.0 end
    %W tag add sel 1.0 end
    break
}

# Focus events - highlight current line when focused
bind $LogView <FocusIn> {
    highlightCurrentLine
}

# Key press events - update current line highlight
bind $LogView <KeyRelease> {
    highlightCurrentLine
}

# Pack widgets
pack $r.s1 -side right -anchor e -fill y
pack $r.linenum -side left -anchor w -fill y
pack $r.l -anchor e -fill both -expand yes
pack $r.s0 -anchor s -fill x

# Set global reference
global LogView linenumview
set logview $r.l
set linenumview $r.linenum

# Initialize cursor position and highlight
$LogView mark set insert 1.0
after 100 {
    focus $LogView
    highlightCurrentLine
}

#------------------------------------------------------------------------------
# Line Number Synchronization Procedures
#------------------------------------------------------------------------------

# Sync scrolling between line numbers and main text
proc syncScroll {args} {
    global LogView linenumview
    
    # Check if widgets exist
    if {![info exists LogView] || ![winfo exists $LogView]} {
        return
    }
    if {![info exists linenumview] || ![winfo exists $linenumview]} {
        return
    }
    
    # Scroll both widgets
    eval $LogView yview $args
    eval $linenumview yview $args
}

# Sync scrollbar with both widgets
proc syncScrollbar {first last} {
    global LogView linenumview
    
    # Update scrollbar with the two fraction values
    if {[winfo exists .p.rf.s1]} {
        .p.rf.s1 set $first $last
    }
    
    # Check if widgets exist before syncing
    if {![info exists LogView] || ![winfo exists $LogView]} {
        return
    }
    if {![info exists linenumview] || ![winfo exists $linenumview]} {
        return
    }
    
    # Sync line number view
    $linenumview yview moveto [lindex [$LogView yview] 0]
    
    # Update mini-map if visible
    if {[info exists searchCurrentTab] && $searchCurrentTab eq "minimap"} {
        updateMiniMapScrollbar
    }
}

# Global variables for line number optimization
set lineNumberUpdatePending 0
set lineNumberLastCount 0

# Optimized: Schedule line number update (throttled)
proc updateLineNumbers {} {
    global lineNumberUpdatePending
    
    # If update is already scheduled, skip
    if {$lineNumberUpdatePending} {
        return
    }
    
    # Schedule update to run later (throttle)
    set lineNumberUpdatePending 1
    after 500 updateLineNumbersNow
}

# Immediate line number update (internal use)
proc updateLineNumbersNow {} {
    global LogView linenumview lineNumberUpdatePending lineNumberLastCount
    
    set lineNumberUpdatePending 0
    
    # Check if widgets exist
    if {![info exists LogView] || ![winfo exists $LogView]} {
        return
    }
    if {![info exists linenumview] || ![winfo exists $linenumview]} {
        return
    }
    
    # Get total number of lines in log view
    set totalLines [expr {int([$LogView index end-1c])}]
    
    # Skip if line count hasn't changed significantly (optimization)
    if {$totalLines == $lineNumberLastCount} {
        return
    }
    
    set lineNumberLastCount $totalLines
    
    # Enable editing temporarily
    $linenumview configure -state normal
    
    # Use efficient bulk insert instead of loop
    if {$totalLines < 10000} {
        # For small logs, regenerate all
        $linenumview delete 1.0 end
        set lineText ""
        for {set i 1} {$i <= $totalLines} {incr i} {
            append lineText [format "%5d\n" $i]
        }
        $linenumview insert 1.0 $lineText
    } else {
        # For large logs, append only new lines
        set currentLines [expr {int([$linenumview index end-1c])}]
        if {$currentLines < $totalLines} {
            set lineText ""
            for {set i [expr {$currentLines + 1}]} {$i <= $totalLines} {incr i} {
                append lineText [format "%5d\n" $i]
            }
            $linenumview insert end $lineText
        } elseif {$currentLines > $totalLines} {
            # If cleared, regenerate
            $linenumview delete 1.0 end
            set lineText ""
            for {set i 1} {$i <= $totalLines} {incr i} {
                append lineText [format "%5d\n" $i]
            }
            $linenumview insert 1.0 $lineText
        }
    }
    
    # Disable editing
    $linenumview configure -state disabled
    
    # Sync scrolling
    $linenumview yview moveto [lindex [$LogView yview] 0]
}

# Force immediate line number update (for external use)
proc updateLineNumbersForce {} {
    global lineNumberUpdatePending
    
    # Cancel any pending update
    if {$lineNumberUpdatePending} {
        set lineNumberUpdatePending 0
    }
    
    # Update immediately
    updateLineNumbersNow
}

# Configure color tags for log view
foreach colorTag [array names TextColorTags] {
    if {$colorTag eq $TextViewColorTag} {
        continue
    }
    
    set fgcolor [lindex $TextColorTags($colorTag) 0]
    set bgcolor [lindex $TextColorTags($colorTag) 1]
    set colorOptions [buildColorOptions $fgcolor $bgcolor]
    
    puts "Configuring tag $colorTag: $colorOptions"
    eval $LogView tag config $colorTag $colorOptions
}

# Configure current line highlighting tag (VSCode-style)
# Using a more visible color for current line (like VSCode)
$LogView tag configure currentLine -background "#2a4661"

# Configure search-related tags with higher priority
$LogView tag configure searchHighlight -background "#ffeb3b" -foreground "#000000"
$LogView tag configure currentMatch -background "#4fc3f7" -foreground "#000000"

# Set tag priorities (lower tags drawn first, higher tags on top)
$LogView tag raise currentLine
$LogView tag raise searchHighlight
$LogView tag raise currentMatch

#------------------------------------------------------------------------------
# Current Line Highlighting (VSCode-style)
#------------------------------------------------------------------------------

# Procedure to highlight the current line
proc highlightCurrentLine {} {
    global LogView
    
    # Check if widget exists
    if {![info exists LogView] || ![winfo exists $LogView]} {
        return
    }
    
    # Remove previous current line highlight
    $LogView tag remove currentLine 1.0 end
    
    # Get current cursor position
    set cursorPos [$LogView index insert]
    set lineNum [lindex [split $cursorPos "."] 0]
    
    # Highlight the entire current line (including the newline)
    set lineStart "$lineNum.0"
    set lineEnd "$lineNum.end + 1 char"
    $LogView tag add currentLine $lineStart $lineEnd
    
    # Make sure cursor is visible
    $LogView see insert
}

# Bind events to update current line highlight
bind $LogView <ButtonRelease-1> "+highlightCurrentLine"
bind $LogView <KeyRelease-Up> "+highlightCurrentLine"
bind $LogView <KeyRelease-Down> "+highlightCurrentLine"
bind $LogView <KeyRelease-Left> "+highlightCurrentLine"
bind $LogView <KeyRelease-Right> "+highlightCurrentLine"
bind $LogView <KeyRelease-Home> "+highlightCurrentLine"
bind $LogView <KeyRelease-End> "+highlightCurrentLine"
bind $LogView <KeyRelease-Prior> "+highlightCurrentLine"
bind $LogView <KeyRelease-Next> "+highlightCurrentLine"
bind $LogView <KeyRelease-Return> "+highlightCurrentLine"
bind $LogView <FocusIn> "+highlightCurrentLine"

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
bind $LogView <3> {tk_popup .logmenu %X %Y}
bind $LogView <2> {tk_popup .logmenu %X %Y}

#------------------------------------------------------------------------------
# Log View Font Configuration
#------------------------------------------------------------------------------

$LogView config -font $LogViewFontName
set LogViewFontSize [font config $LogViewFontName -size]
set DefaultFontSize $LogViewFontSize

# Platform-specific font zoom bindings (mouse wheel)
if {$OS eq "Linux"} {
    bind $LogView <Control-Button-4> "+ changeFontSize LogViewFontName LogViewFontSize 1"
    bind $LogView <Control-Button-5> "+ changeFontSize LogViewFontName LogViewFontSize -1"
} else {
    bind $LogView <Control-MouseWheel> "+ changeFontSize LogViewFontName LogViewFontSize %D"
}

# VS Code-style keyboard shortcuts for zoom
# Zoom In: Ctrl+Plus and Ctrl+Equal (since + and = share the same key)
bind . <Control-plus> "+ changeFontSize LogViewFontName LogViewFontSize 1"
bind . <Control-equal> "+ changeFontSize LogViewFontName LogViewFontSize 1"
bind . <Control-KP_Add> "+ changeFontSize LogViewFontName LogViewFontSize 1"

# Zoom Out: Ctrl+Minus
bind . <Control-minus> "+ changeFontSize LogViewFontName LogViewFontSize -1"
bind . <Control-KP_Subtract> "+ changeFontSize LogViewFontName LogViewFontSize -1"

# Reset Zoom: Ctrl+0
bind . <Control-0> "+ resetFontSize LogViewFontName LogViewFontSize \$DefaultFontSize"
bind . <Control-KP_0> "+ resetFontSize LogViewFontName LogViewFontSize \$DefaultFontSize"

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
# Column Control Procedures
#------------------------------------------------------------------------------

# Toggle column display when menu items are clicked
proc toggleColumnDisplay {} {
    global ShowTimestamps ShowModule ShowUID ShowPID ShowTID Device LoadFile
    
    puts "\n=== Toggle Column Display ==="
    puts "Column settings: Timestamps=$ShowTimestamps, Module=$ShowModule, UID=$ShowUID, PID=$ShowPID, TID=$ShowTID"
    
    set deviceExists [info exists Device]
    set deviceValue [expr {$deviceExists ? $Device : "NOT SET"}]
    set loadFileExists [info exists LoadFile]
    set loadFileValue [expr {$loadFileExists ? $LoadFile : "NOT SET"}]
    
    puts "Device exists: $deviceExists, value: '$deviceValue'"
    puts "LoadFile exists: $loadFileExists, value: '$loadFileValue'"
    
    # Clear log view to apply new column settings
    clearLogView
    
    # Check conditions separately for better debugging
    set deviceOK [expr {$deviceExists && $deviceValue ne ""}]
    set loadFileOK [expr {$loadFileExists && $loadFileValue ne ""}]
    
    puts "Device OK: $deviceOK, LoadFile OK: $loadFileOK"
    
    # Only reload source if a source is already loaded (either Device or LoadFile)
    if {$deviceOK || $loadFileOK} {
        puts "Reloading source..."
        openSource
    } else {
        puts "No source to reload - skipping openSource"
    }
    puts "=== Toggle Complete ===\n"
}

# Show all columns
proc showAllColumns {} {
    global ShowTimestamps ShowModule ShowUID ShowPID ShowTID Device LoadFile
    
    set ShowTimestamps 1
    set ShowModule 1
    set ShowUID 1
    set ShowPID 1
    set ShowTID 1
    
    puts "All columns enabled"
    clearLogView
    
    # Only reload source if a source is already loaded (either Device or LoadFile)
    if {([info exists Device] && $Device ne "") || ([info exists LoadFile] && $LoadFile ne "")} {
        openSource
    }
}

# Hide all columns
proc hideAllColumns {} {
    global ShowTimestamps ShowModule ShowUID ShowPID ShowTID Device LoadFile
    
    set ShowTimestamps 0
    set ShowModule 0
    set ShowUID 0
    set ShowPID 0
    set ShowTID 0
    
    puts "All columns hidden"
    clearLogView
    
    # Only reload source if a source is already loaded (either Device or LoadFile)
    if {([info exists Device] && $Device ne "") || ([info exists LoadFile] && $LoadFile ne "")} {
        openSource
    }
}

# Process log line based on column display settings
proc removeTimestamps {logLine} {
    global ShowTimestamps ShowModule ShowUID ShowPID ShowTID
    
    # If all columns are shown, return original line
    if {$ShowTimestamps && $ShowModule && $ShowUID && $ShowPID && $ShowTID} {
        return $logLine
    }
    
    # Remove Android log timestamp if needed
    set processedLine $logLine
    if {!$ShowTimestamps} {
        # Remove Android log timestamp (MM-DD HH:MM:SS.mmm format)
        if {[regexp {^([0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{3})\s+(.*)} $processedLine match timestamp rest]} {
            set processedLine $rest
        } elseif {[regexp {^([0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2})\s+(.*)} $processedLine match timestamp rest]} {
            set processedLine $rest
        } elseif {[regexp {^([0-9]{2}/[0-9]{2}/[0-9]{4} [0-9]{2}:[0-9]{2}:[0-9]{2})\s+(.*)} $processedLine match timestamp rest]} {
            set processedLine $rest
        }
    }
    
    # Format columns based on display settings
    return [formatLogColumns $processedLine]
}

# Format log columns for better alignment (optimized)
proc formatLogColumns {logLine} {
    global ShowModule ShowUID ShowPID ShowTID
    
    # Fast pattern matching with optimized regex
    # Format 1: Module UID PID TID Level Component: Message (full format with module)
    if {[regexp {^([a-zA-Z]+)\s+([0-9]+)\s+([0-9]+)\s+([0-9]+)\s+([VDIWEFA])\s+([^:]+):\s*(.*)} $logLine match module uid pid tid level component message]} {
        return [formatLogColumnsFast $module $uid $pid $tid $level $component $message]
    }
    
    # Format 2: UID PID TID Level Tag: Message (standard Android threadtime)
    if {[regexp {^([0-9]+)\s+([0-9]+)\s+([0-9]+)\s+([VDIWEFA])\s+([^:]+):\s*(.*)} $logLine match uid pid tid level tag message]} {
        return [formatLogColumnsFast "" $uid $pid $tid $level $tag $message]
    }
    
    # Format 3: Module PID TID Level Component: Message (no UID)
    if {[regexp {^([a-zA-Z]+)\s+([0-9]+)\s+([0-9]+)\s+([VDIWEFA])\s+([^:]+):\s*(.*)} $logLine match module pid tid level component message]} {
        return [formatLogColumnsFast $module "" $pid $tid $level $component $message]
    }
    
    # Format 4: PID TID Level Tag: Message (no UID)
    if {[regexp {^([0-9]+)\s+([0-9]+)\s+([VDIWEFA])\s+([^:]+):\s*(.*)} $logLine match pid tid level tag message]} {
        set result ""
        
        # Add PID if enabled
        if {$ShowPID} {
            append result [format "%-8s" $pid]
        }
        
        # Add TID if enabled
        if {$ShowTID} {
            if {$ShowPID} {append result " "}
            append result [format "%-8s" $tid]
        }
        
        # Add level and tag
        if {$ShowPID || $ShowTID} {append result " "}
        append result [format "%-3s" $level] " " [format "%-20s" $tag] ": $message"
        
        return $result
    }
    
    # Format 5: Just Level Tag: Message (simple format)
    if {[regexp {^([VDIWEFA])\s+([^:]+):\s*(.*)} $logLine match level tag message]} {
        set formattedLevel [format "%-3s" $level]
        set formattedTag [format "%-20s" $tag]
        
        return "$formattedLevel $formattedTag: $message"
    }
    
    # Format 6: Handle lines that don't match standard patterns
    # Try to extract level and tag from any line
    if {[regexp {([VDIWEFA])\s+([^:]+):\s*(.*)} $logLine match level tag message]} {
        # Trim extra spaces from tag name
        set tag [string trim $tag]
        set formattedLevel [format "%-3s" $level]
        set formattedTag [format "%-20s" $tag]
        
        return "$formattedLevel $formattedTag: $message"
    }
    
    # Format 7: Handle lines with module but no PID/TID (like "radio D Component: Message")
    if {[regexp {^([a-zA-Z]+)\s+([VDIWEFA])\s+([^:]+):\s*(.*)} $logLine match module level component message]} {
        # Trim extra spaces from component name
        set component [string trim $component]
        set result ""
        
        # Add module if enabled
        if {$ShowModule} {
            append result [format "%-12s" $module]
        }
        
        # Add level and component
        append result " " [format "%-3s" $level] " " [format "%-20s" $component] ": $message"
        
        return $result
    }
    
    # If no standard format found, return original line
    return $logLine
}

# Fast column formatting
proc formatLogColumnsFast {module uid pid tid level tag message} {
    global ShowModule ShowUID ShowPID ShowTID
    
    set result ""
    set needSpace 0
    
    # Add module if enabled
    if {$ShowModule && $module ne ""} {
        append result [format "%-12s" $module]
        set needSpace 1
    }
    
    # Add UID if enabled
    if {$ShowUID && $uid ne ""} {
        if {$needSpace} {append result " "}
        append result [format "%-8s" $uid]
        set needSpace 1
    }
    
    # Add PID if enabled
    if {$ShowPID && $pid ne ""} {
        if {$needSpace} {append result " "}
        append result [format "%-8s" $pid]
        set needSpace 1
    }
    
    # Add TID if enabled
    if {$ShowTID && $tid ne ""} {
        if {$needSpace} {append result " "}
        append result [format "%-8s" $tid]
        set needSpace 1
    }
    
    # Add level and tag - always show these
    if {$level ne ""} {
        if {$needSpace} {append result " "}
        append result [format "%-3s" $level] " " [format "%-20s" $tag] ": $message"
    }
    
    return $result
}


#------------------------------------------------------------------------------
# Search Dialog and Procedures
#------------------------------------------------------------------------------

# Global variables for search
set searchDialog ""
set searchText ""
set lastSearchText ""
set searchResults {}
set currentSearchIndex 0


# Open search dialog
proc openSearchDialog {} {
    global searchDialog searchText dark_bg dark_fg dark_button_bg dark_button_fg dark_button_active dark_entry_bg dark_entry_fg
    
    if {[winfo exists .search]} {
        wm deiconify .search
        focus .search.frame.top.entry
        return
    }
    
    # Create search dialog
    toplevel .search -bg $dark_bg
    wm title .search "Search in Logs"
    wm geometry .search "600x160"
    wm resizable .search 0 0
    
    # Make dialog stay on top
    wm attributes .search -topmost 1
    
    # Search frame
    set searchFrame [frame .search.frame -bg $dark_bg]
    pack $searchFrame -fill both -expand 1 -padx 10 -pady 10
    
    # Top row: Search entry and navigation
    set topFrame [frame $searchFrame.top -bg $dark_bg]
    pack $topFrame -fill x -pady 2
    
    # Search entry
    pack [label $topFrame.label -text "Search:" -bg $dark_bg -fg $dark_fg] -side left
    pack [entry $topFrame.entry -textvariable searchText -bg $dark_entry_bg -fg $dark_entry_fg \
        -insertbackground $dark_fg -relief flat -bd 1 -width 30] -side left -padx 5
    
    # Navigation buttons frame
    set navFrame [frame $topFrame.nav -bg $dark_bg]
    pack $navFrame -side left -padx 5
    
    # Search navigation buttons (VS Code style with Prev/Next)
    ttk::button $navFrame.prev -text "Prev" -command "findPrevious" \
        -style "Search.TButton"
    pack $navFrame.prev -side left -padx 1
    
    ttk::button $navFrame.next -text "Next" -command "findNext" \
        -style "Search.TButton"
    pack $navFrame.next -side left -padx 1
    
    # Bottom row: Status and line info
    set bottomFrame [frame $searchFrame.bottom -bg $dark_bg]
    pack $bottomFrame -fill x -pady 5
    
    # Status label
    pack [label $bottomFrame.status -text "Ready to search..." -bg $dark_bg -fg $dark_fg \
        -font "TkDefaultFont 9"] -side left
    
    # Bind keyboard shortcuts
    bind $topFrame.entry <Return> "findNext"
    bind $topFrame.entry <Escape> "closeSearchDialog"
    bind $topFrame.entry <Up> "findPrevious"
    bind $topFrame.entry <Down> "findNext"
    bind $topFrame.entry <F3> "findNext"
    bind $topFrame.entry <Shift-F3> "findPrevious"
    
    # Focus on entry
    focus $topFrame.entry
    
    # Store dialog reference
    set searchDialog .search
}

# Close search dialog
proc closeSearchDialog {} {
    global searchDialog
    if {[winfo exists $searchDialog]} {
        destroy $searchDialog
    }
}

# Find next occurrence
proc findNext {} {
    global searchText lastSearchText searchResults currentSearchIndex LogView
    
    if {$searchText eq ""} {
        return
    }
    
    # If search text changed, clear old results and search again
    if {$searchText ne $lastSearchText} {
        set searchResults {}
        set currentSearchIndex -1
        set lastSearchText $searchText
    }
    
    # If no results cached, search all
    if {[llength $searchResults] == 0} {
        performSearch
    }
    
    if {[llength $searchResults] == 0} {
        tk_messageBox -title "Search" -message "No matches found" -type ok -icon info
        return
    }
    
    # Get current cursor position (line number)
    set cursorPos [$LogView index insert]
    set currentLine [lindex [split $cursorPos "."] 0]
    
    # Find the nearest match after current position (VS Code style)
    set found 0
    set nextIndex -1
    for {set i 0} {$i < [llength $searchResults]} {incr i} {
        set matchLine [lindex $searchResults $i]
        if {$matchLine > $currentLine} {
            set nextIndex $i
            set found 1
            break
        }
    }
    
    # If no match found after current position, wrap to beginning
    if {!$found} {
        set nextIndex 0
    }
    
    set currentSearchIndex $nextIndex
    
    # Jump to line
    set targetLine [lindex $searchResults $currentSearchIndex]
    jumpToLine $targetLine
    
    # Update status
    updateSearchStatus
    
    # Keep focus on search entry for continuous searching
    if {[winfo exists .search]} {
        focus .search.frame.top.entry
    }
}

# Find previous occurrence
proc findPrevious {} {
    global searchText lastSearchText searchResults currentSearchIndex LogView
    
    if {$searchText eq ""} {
        return
    }
    
    # If search text changed, clear old results and search again
    if {$searchText ne $lastSearchText} {
        set searchResults {}
        set currentSearchIndex 0
        set lastSearchText $searchText
    }
    
    # If no results cached, search all
    if {[llength $searchResults] == 0} {
        performSearch
    }
    
    if {[llength $searchResults] == 0} {
        tk_messageBox -title "Search" -message "No matches found" -type ok -icon info
        return
    }
    
    # Get current cursor position (line number)
    set cursorPos [$LogView index insert]
    set currentLine [lindex [split $cursorPos "."] 0]
    
    # Find the nearest match before current position (VS Code style)
    set found 0
    set prevIndex -1
    for {set i [expr {[llength $searchResults] - 1}]} {$i >= 0} {incr i -1} {
        set matchLine [lindex $searchResults $i]
        if {$matchLine < $currentLine} {
            set prevIndex $i
            set found 1
            break
        }
    }
    
    # If no match found before current position, wrap to end
    if {!$found} {
        set prevIndex [expr {[llength $searchResults] - 1}]
    }
    
    set currentSearchIndex $prevIndex
    
    # Jump to line
    set targetLine [lindex $searchResults $currentSearchIndex]
    jumpToLine $targetLine
    
    # Update status
    updateSearchStatus
    
    # Keep focus on search entry for continuous searching
    if {[winfo exists .search]} {
        focus .search.frame.top.entry
    }
}

# Perform search and cache results with enhanced highlighting
proc performSearch {} {
    global searchText searchResults LogView
    
    # Get all text from LogView
    set allText [$LogView get 1.0 end]
    set lines [split $allText "\n"]
    
    # Find all matches (case-insensitive)
    set searchResults {}
    set lineNum 1
    set searchTextLower [string tolower $searchText]
    
    foreach line $lines {
        set lineLower [string tolower $line]
        if {[string match "*$searchTextLower*" $lineLower]} {
            lappend searchResults $lineNum
        }
        incr lineNum
    }
    
    # Highlight all matches
    highlightAllMatches
}

# Highlight all search matches (improved)
proc highlightAllMatches {} {
    global searchText LogView
    
    # Clear previous highlights
    $LogView tag remove searchHighlight 1.0 end
    $LogView tag remove currentMatch 1.0 end
    
    if {$searchText eq ""} {
        return
    }
    
    # Get all text
    set allText [$LogView get 1.0 end]
    set lines [split $allText "\n"]
    
    set lineNum 1
    foreach line $lines {
        # Find all occurrences of search text in this line (case-insensitive)
        set start 0
        set searchTextLower [string tolower $searchText]
        set lineLower [string tolower $line]
        
        while {[set pos [string first $searchTextLower $lineLower $start]] != -1} {
            set lineStart "$lineNum.0"
            set matchStart "$lineNum.$pos"
            set matchEnd "$lineNum.[expr {$pos + [string length $searchText]}]"
            
            # Add search highlight tag
            $LogView tag add searchHighlight $matchStart $matchEnd
            
            set start [expr {$pos + 1}]
        }
        incr lineNum
    }
}

# Jump to specific line with enhanced highlighting
proc jumpToLine {lineNum} {
    global LogView
    
    # Calculate line position
    set lineStart "$lineNum.0"
    set lineEnd "$lineNum.end"
    
    # Clear previous current match highlights
    $LogView tag remove currentMatch 1.0 end
    
    # Add current match highlight to entire line
    $LogView tag add currentMatch $lineStart $lineEnd
    
    # Move cursor to the line
    $LogView mark set insert $lineStart
    
    # Scroll to line
    $LogView see $lineStart
    
    # Update current line highlight
    highlightCurrentLine
    
    # Focus on logview
    focus $LogView
}

# Clear search highlights
proc clearSearch {} {
    global LogView searchText lastSearchText searchResults currentSearchIndex
    
    # Clear all highlights
    $LogView tag remove searchHighlight 1.0 end
    $LogView tag remove currentMatch 1.0 end
    
    # Reset search
    set searchText ""
    set lastSearchText ""
    set searchResults {}
    set currentSearchIndex 0
    
    # Clear entry if dialog exists
    if {[winfo exists .search]} {
        .search.frame.top.entry delete 0 end
        .search.frame.bottom.status configure -text "Ready to search..."
        focus .search.frame.top.entry
    }
}

# Update search status
proc updateSearchStatus {} {
    global searchResults currentSearchIndex
    
    if {[llength $searchResults] > 0} {
        set current [expr {$currentSearchIndex + 1}]
        set total [llength $searchResults]
        set currentLine [lindex $searchResults $currentSearchIndex]
        
        # Update status in dialog if it exists
        if {[winfo exists .search]} {
            .search.frame.bottom.status configure -text "Match $current of $total (Line $currentLine)"
        }
        
        puts "Search: $current of $total matches (Line $currentLine)"
    } else {
        if {[winfo exists .search]} {
            .search.frame.bottom.status configure -text "No matches found"
        }
    }
}

# Bind keyboard shortcuts for search
bind . <Control-f> "openSearchDialog"
bind . <Control-F> "openSearchDialog"
bind . <Control-Shift-f> "toggleSearchPanel"
bind . <Control-Shift-F> "toggleSearchPanel"

#------------------------------------------------------------------------------
# VS Code Style Search Panel (Right Side)
#------------------------------------------------------------------------------

# Global variable for search panel state
set searchPanelVisible 0

# Create search panel header
frame $searchPanel.header -bg $dark_frame_bg -height 30
pack $searchPanel.header -side top -fill x

# Search panel title
label $searchPanel.header.title -text "SEARCH" -bg $dark_frame_bg -fg $dark_fg \
    -font "TkDefaultFont 9 bold"
pack $searchPanel.header.title -side left -padx 5 -pady 5

# Close button for search panel
button $searchPanel.header.close -text "×" -command "toggleSearchPanel" \
    -bg $dark_frame_bg -fg $dark_fg -activebackground $dark_button_bg \
    -relief flat -bd 0 -width 3 -font "TkDefaultFont 12 bold"
pack $searchPanel.header.close -side right -padx 5 -pady 2

# Search input frame
frame $searchPanel.input_frame -bg $dark_bg
pack $searchPanel.input_frame -side top -fill x -padx 5 -pady 5

# Search entry
label $searchPanel.input_frame.label -text "Search:" -bg $dark_bg -fg $dark_fg
pack $searchPanel.input_frame.label -side left

entry $searchPanel.input_frame.entry -textvariable searchPanelText \
    -bg $dark_entry_bg -fg $dark_entry_fg -insertbackground $dark_fg \
    -relief flat -bd 1 -width 25
pack $searchPanel.input_frame.entry -side left -padx 5 -fill x -expand yes

# Search options frame
frame $searchPanel.options -bg $dark_bg
pack $searchPanel.options -side top -fill x -padx 5 -pady 2

# Case sensitive checkbox
checkbutton $searchPanel.options.case -text "Match case" \
    -variable searchPanelCaseSensitive -bg $dark_bg -fg $dark_fg \
    -selectcolor $dark_button_bg -activebackground $dark_bg
pack $searchPanel.options.case -side left

# Whole word checkbox  
checkbutton $searchPanel.options.whole -text "Whole word" \
    -variable searchPanelWholeWord -bg $dark_bg -fg $dark_fg \
    -selectcolor $dark_button_bg -activebackground $dark_bg
pack $searchPanel.options.whole -side left

# Search controls frame
frame $searchPanel.controls -bg $dark_bg
pack $searchPanel.controls -side top -fill x -padx 5 -pady 5

# Previous/Next buttons
button $searchPanel.controls.prev -text "Prev" -command "searchPanelFindPrevious" \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -width 6 -font "TkDefaultFont 10 bold"
pack $searchPanel.controls.prev -side left -padx 2

button $searchPanel.controls.next -text "Next" -command "searchPanelFindNext" \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -width 6 -font "TkDefaultFont 10 bold"
pack $searchPanel.controls.next -side left -padx 2

# Clear button
button $searchPanel.controls.clear -text "Clear" -command "searchPanelClear" \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 8 -pady 2
pack $searchPanel.controls.clear -side left -padx 5

# Search results frame with tabs
frame $searchPanel.results -bg $dark_bg
pack $searchPanel.results -side top -fill both -expand yes -padx 5 -pady 5

# Tab frame for different views
frame $searchPanel.results.tabs -bg $dark_bg
pack $searchPanel.results.tabs -side top -fill x -pady 2

# Tab buttons
button $searchPanel.results.tabs.list -text "List" -command "showSearchTab list" \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 8 -pady 2 -font "TkDefaultFont 8"
button $searchPanel.results.tabs.minimap -text "Mini-Map" -command "showSearchTab minimap" \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 8 -pady 2 -font "TkDefaultFont 8"

pack $searchPanel.results.tabs.list -side left -padx 2
pack $searchPanel.results.tabs.minimap -side left -padx 2

# List view frame
frame $searchPanel.results.list_view -bg $dark_bg
pack $searchPanel.results.list_view -side top -fill both -expand yes

# Results listbox with scrollbar
frame $searchPanel.results.list_view.frame -bg $dark_bg
pack $searchPanel.results.list_view.frame -fill both -expand yes

listbox $searchPanel.results.list_view.list -bg $dark_entry_bg -fg $dark_entry_fg \
    -selectbackground $dark_button_bg -selectforeground $dark_button_fg \
    -relief flat -bd 1 -height 15 -font "TkDefaultFont 9"
scrollbar $searchPanel.results.list_view.scroll -orient vertical \
    -command "$searchPanel.results.list_view.list yview" \
    -bg #505050 -troughcolor $dark_bg -activebackground #707070 \
    -relief raised -bd 1 -highlightthickness 0 -width 12

pack $searchPanel.results.list_view.scroll -side right -fill y
pack $searchPanel.results.list_view.list -side left -fill both -expand yes

# Mini-map view frame
frame $searchPanel.results.minimap_view -bg $dark_bg
pack $searchPanel.results.minimap_view -side top -fill both -expand yes

# Mini-map canvas with scrollbar
frame $searchPanel.results.minimap_view.frame -bg $dark_bg
pack $searchPanel.results.minimap_view.frame -fill both -expand yes

canvas $searchPanel.results.minimap_view.canvas -bg $dark_entry_bg -relief flat -bd 1 \
    -highlightthickness 0 -height 200 -width 280
scrollbar $searchPanel.results.minimap_view.scroll -orient vertical \
    -command "minimapScroll" \
    -bg #505050 -troughcolor $dark_bg -activebackground #707070 \
    -relief raised -bd 1 -highlightthickness 0 -width 12

pack $searchPanel.results.minimap_view.scroll -side right -fill y
pack $searchPanel.results.minimap_view.canvas -side left -fill both -expand yes

# Results status
label $searchPanel.results.status -text "No search performed" -bg $dark_bg -fg $dark_fg \
    -font "TkDefaultFont 8"
pack $searchPanel.results.status -side bottom -pady 2

# Initially show minimap view (searchCurrentTab is initialized above)
# The initial view will be set when the search panel is first opened

# Bind events for search panel
bind $searchPanel.input_frame.entry <Return> "searchPanelFindNext"
bind $searchPanel.input_frame.entry <Up> "searchPanelFindPrevious"
bind $searchPanel.input_frame.entry <Down> "searchPanelFindNext"
bind $searchPanel.input_frame.entry <Left> "searchPanelFindPrevious"
bind $searchPanel.input_frame.entry <Right> "searchPanelFindNext"
bind $searchPanel.input_frame.entry <Escape> "toggleSearchPanel"
bind $searchPanel.results.list_view.list <Double-1> "searchPanelJumpToResult"
bind $searchPanel.results.list_view.list <Return> "searchPanelJumpToResult"
bind $searchPanel.results.minimap_view.canvas <Button-1> "minimapClick %x %y"
bind $searchPanel.results.minimap_view.canvas <B1-Motion> "minimapClick %x %y"
bind $searchPanel.results.minimap_view.canvas <KeyPress-Up> "minimapNavigateUp"
bind $searchPanel.results.minimap_view.canvas <KeyPress-Down> "minimapNavigateDown"

# Initialize search panel variables
set searchPanelText ""
set searchPanelCaseSensitive 0
set searchPanelWholeWord 0
set searchPanelResults {}
set searchPanelCurrentIndex -1
set searchCurrentTab "minimap"

# Toggle search panel visibility
proc toggleSearchPanel {} {
    global searchPanelVisible searchPanel searchCurrentTab
    if {$searchPanelVisible} {
        pack forget $searchPanel
        set searchPanelVisible 0
    } else {
        pack $searchPanel -side right -fill y -before .p.rf -padx 5 -pady 5
        set searchPanelVisible 1
        focus .p.search_panel.input_frame.entry
        
        # Show minimap by default when panel is first opened
        if {$searchCurrentTab eq "minimap"} {
            showSearchTab "minimap"
        }
    }
}

# Search panel find next
proc searchPanelFindNext {} {
    global searchPanelText searchPanelResults searchPanelCurrentIndex LogView
    
    if {$searchPanelText eq ""} {
        return
    }
    
    if {[llength $searchPanelResults] == 0} {
        searchPanelPerformSearch
    }
    
    if {[llength $searchPanelResults] == 0} {
        .p.search_panel.results.status configure -text "No matches found"
        return
    }
    
    # Get current cursor position
    set cursorPos [$LogView index insert]
    set currentLine [lindex [split $cursorPos "."] 0]
    
    # Find next match
    set found 0
    set nextIndex -1
    for {set i 0} {$i < [llength $searchPanelResults]} {incr i} {
        set matchLine [lindex $searchPanelResults $i]
        if {$matchLine > $currentLine} {
            set nextIndex $i
            set found 1
            break
        }
    }
    
    # Wrap to beginning if no match found
    if {!$found} {
        set nextIndex 0
    }
    
    set searchPanelCurrentIndex $nextIndex
    searchPanelJumpToResult
    searchPanelUpdateStatus
}

# Search panel find previous
proc searchPanelFindPrevious {} {
    global searchPanelText searchPanelResults searchPanelCurrentIndex LogView
    
    if {$searchPanelText eq ""} {
        return
    }
    
    if {[llength $searchPanelResults] == 0} {
        searchPanelPerformSearch
    }
    
    if {[llength $searchPanelResults] == 0} {
        .p.search_panel.results.status configure -text "No matches found"
        return
    }
    
    # Get current cursor position
    set cursorPos [$LogView index insert]
    set currentLine [lindex [split $cursorPos "."] 0]
    
    # Find previous match
    set found 0
    set prevIndex -1
    for {set i [expr {[llength $searchPanelResults] - 1}]} {$i >= 0} {incr i -1} {
        set matchLine [lindex $searchPanelResults $i]
        if {$matchLine < $currentLine} {
            set prevIndex $i
            set found 1
            break
        }
    }
    
    # Wrap to end if no match found
    if {!$found} {
        set prevIndex [expr {[llength $searchPanelResults] - 1}]
    }
    
    set searchPanelCurrentIndex $prevIndex
    searchPanelJumpToResult
    searchPanelUpdateStatus
}

# Perform search and update results
proc searchPanelPerformSearch {} {
    global searchPanelText searchPanelResults searchPanelCaseSensitive searchPanelWholeWord searchCurrentTab LogView
    
    set searchPanelResults {}
    .p.search_panel.results.list_view.list delete 0 end
    
    if {$searchPanelText eq ""} {
        .p.search_panel.results.status configure -text "No search performed"
        return
    }
    
    # Get all text from logview
    set allText [$LogView get 1.0 end]
    set lines [split $allText "\n"]
    
    # Prepare search pattern
    set searchPattern $searchPanelText
    if {!$searchPanelCaseSensitive} {
        set searchPattern [string tolower $searchPattern]
    }
    
    # Find all matches
    set lineNum 1
    foreach line $lines {
        set searchLine $line
        if {!$searchPanelCaseSensitive} {
            set searchLine [string tolower $line]
        }
        
        if {$searchPanelWholeWord} {
            # Whole word search
            set words [split $searchLine]
            if {[lsearch $words $searchPattern] >= 0} {
                lappend searchPanelResults $lineNum
                .p.search_panel.results.list insert end "Line $lineNum: [string range $line 0 60]..."
            }
        } else {
            # Substring search
            if {[string match "*$searchPattern*" $searchLine]} {
                lappend searchPanelResults $lineNum
                .p.search_panel.results.list_view.list insert end "Line $lineNum: [string range $line 0 60]..."
            }
        }
        incr lineNum
    }
    
    # Highlight all matches
    searchPanelHighlightMatches
    searchPanelUpdateStatus
    
    # Update mini-map if visible
    if {$searchCurrentTab eq "minimap"} {
        updateMiniMap
    }
}

# Highlight search matches
proc searchPanelHighlightMatches {} {
    global searchPanelText LogView searchPanelCaseSensitive
    
    # Clear previous highlights
    $LogView tag remove searchPanelHighlight 1.0 end
    $LogView tag remove searchPanelCurrentMatch 1.0 end
    
    if {$searchPanelText eq ""} {
        return
    }
    
    # Configure highlight tags
    $LogView tag configure searchPanelHighlight -background "#ffeb3b" -foreground "#000000"
    $LogView tag configure searchPanelCurrentMatch -background "#4fc3f7" -foreground "#000000"
    
    # Get all text
    set allText [$LogView get 1.0 end]
    set lines [split $allText "\n"]
    
    set lineNum 1
    foreach line $lines {
        set searchLine $line
        if {!$searchPanelCaseSensitive} {
            set searchLine [string tolower $line]
        }
        
        # Find all occurrences of search text in this line
        set start 0
        set searchPattern $searchPanelText
        if {!$searchPanelCaseSensitive} {
            set searchPattern [string tolower $searchPanelText]
        }
        
        while {[set pos [string first $searchPattern $searchLine $start]] != -1} {
            set lineStart "$lineNum.0"
            set matchStart "$lineNum.$pos"
            set matchEnd "$lineNum.[expr {$pos + [string length $searchPanelText]}]"
            
            # Add search highlight tag
            $LogView tag add searchPanelHighlight $matchStart $matchEnd
            
            set start [expr {$pos + 1}]
        }
        incr lineNum
    }
    
    # Set tag priorities
    $LogView tag raise searchPanelHighlight
    $LogView tag raise searchPanelCurrentMatch
}

# Jump to search result
proc searchPanelJumpToResult {} {
    global searchPanelResults searchPanelCurrentIndex searchCurrentTab LogView
    
    if {$searchPanelCurrentIndex >= 0 && $searchPanelCurrentIndex < [llength $searchPanelResults]} {
        set targetLine [lindex $searchPanelResults $searchPanelCurrentIndex]
        set lineStart "$targetLine.0"
        set lineEnd "$targetLine.end"
        
        # Clear previous current match highlights
        $LogView tag remove searchPanelCurrentMatch 1.0 end
        
        # Add current match highlight to entire line
        $LogView tag add searchPanelCurrentMatch $lineStart $lineEnd
        
        # Move cursor to the line
        $LogView mark set insert $lineStart
        
        # Scroll to line
        $LogView see $lineStart
        
        # Update current line highlight
        highlightCurrentLine
        
        # Focus on logview
        focus $LogView
        
        # Update listbox selection
        .p.search_panel.results.list_view.list selection clear 0 end
        .p.search_panel.results.list_view.list selection set $searchPanelCurrentIndex
        .p.search_panel.results.list_view.list see $searchPanelCurrentIndex
        
        # Update mini-map if visible
        if {$searchCurrentTab eq "minimap"} {
            updateMiniMapScrollbar
        }
    }
}

# Update search panel status
proc searchPanelUpdateStatus {} {
    global searchPanelResults searchPanelCurrentIndex LogView
    
    if {[llength $searchPanelResults] > 0} {
        set current [expr {$searchPanelCurrentIndex + 1}]
        set total [llength $searchPanelResults]
        
        # Get current line number
        set currentLineNum [lindex $searchPanelResults $searchPanelCurrentIndex]
        set totalLines [expr {int([$LogView index end-1c])}]
        
        .p.search_panel.results.status configure -text "$current of $total matches (Line $currentLineNum/$totalLines)"
    } else {
        .p.search_panel.results.status configure -text "No matches found"
    }
}

# Update search as user types
proc searchPanelUpdate {} {
    global searchPanelText
    # Debounce search updates - faster response
    after cancel "searchPanelPerformSearch"
    after 100 "searchPanelPerformSearch"
}

# Show search tab (list or minimap)
proc showSearchTab {tab} {
    global searchCurrentTab dark_button_active dark_button_bg
    
    set searchCurrentTab $tab
    
    if {$tab eq "list"} {
        pack forget .p.search_panel.results.minimap_view
        pack .p.search_panel.results.list_view -side top -fill both -expand yes
        .p.search_panel.results.tabs.list configure -bg $dark_button_active
        .p.search_panel.results.tabs.minimap configure -bg $dark_button_bg
    } else {
        pack forget .p.search_panel.results.list_view
        pack .p.search_panel.results.minimap_view -side top -fill both -expand yes
        .p.search_panel.results.tabs.minimap configure -bg $dark_button_active
        .p.search_panel.results.tabs.list configure -bg $dark_button_bg
        
        # Update mini-map when switching to it
        updateMiniMap
    }
}

# Update mini-map view
proc updateMiniMap {} {
    global LogView searchPanelText searchPanelCaseSensitive
    
    set canvas .p.search_panel.results.minimap_view.canvas
    $canvas delete all
    
    # Get all text from logview
    set allText [$LogView get 1.0 end]
    set lines [split $allText "\n"]
    set totalLines [llength $lines]
    
    if {$totalLines == 0} {
        $canvas create text 10 10 -text "No log content" -fill $dark_fg -anchor nw
        return
    }
    
    # Calculate mini-map dimensions
    set canvasHeight 200
    set lineHeight [expr {max(1, $canvasHeight / $totalLines)}]
    set canvasWidth 280
    
    # Configure canvas scroll region
    $canvas configure -scrollregion "0 0 $canvasWidth [expr {$totalLines * $lineHeight}]"
    
    # Prepare search pattern
    set searchPattern ""
    if {$searchPanelText ne ""} {
        set searchPattern $searchPanelText
        if {!$searchPanelCaseSensitive} {
            set searchPattern [string tolower $searchPattern]
        }
    }
    
    # Draw mini-map lines
    set y 0
    for {set i 0} {$i < $totalLines} {incr i} {
        set line [lindex $lines $i]
        set lineNum [expr {$i + 1}]
        
        # Determine line color based on content and search
        set lineColor "#666666"  ;# Default gray
        
        # Check if line contains search pattern
        if {$searchPattern ne ""} {
            set searchLine $line
            if {!$searchPanelCaseSensitive} {
                set searchLine [string tolower $line]
            }
            
            if {[string match "*$searchPattern*" $searchLine]} {
                set lineColor "#ffeb3b"  ;# Yellow for search matches
            }
        }
        
        # Different colors for different log levels
        if {[regexp {^[0-9-]+\s+[0-9:]+\s+[0-9.]+\s+([VDIWEFA])} $line match level]} {
            switch $level {
                "E" { set lineColor "#ff4444" }  ;# Red for errors
                "W" { set lineColor "#ffaa00" }  ;# Orange for warnings
                "I" { set lineColor "#44ff44" }  ;# Green for info
                "D" { set lineColor "#4488ff" }  ;# Blue for debug
                "V" { set lineColor "#888888" }  ;# Gray for verbose
                "A" { set lineColor "#ff6600" }  ;# Orange-red for assert
                "F" { set lineColor "#ff0000" }  ;# Bright red for fatal
            }
        }
        
        # Override with search highlight if found
        if {$searchPattern ne "" && [string match "*$searchPattern*" $searchLine]} {
            set lineColor "#ffeb3b"
        }
        
        # Draw line rectangle
        $canvas create rectangle 0 $y $canvasWidth [expr {$y + $lineHeight}] \
            -fill $lineColor -outline "" -tags "line_$lineNum"
        
        # Add line number text for important lines
        if {$lineHeight >= 8} {
            $canvas create text 2 [expr {$y + 2}] -text $lineNum \
                -fill "#ffffff" -anchor nw -font "TkDefaultFont 6" \
                -tags "text_$lineNum"
        }
        
        set y [expr {$y + $lineHeight}]
    }
    
    # Update scrollbar
    updateMiniMapScrollbar
}

# Update mini-map scrollbar
proc updateMiniMapScrollbar {} {
    global LogView
    
    set canvas .p.search_panel.results.minimap_view.canvas
    set scrollbar .p.search_panel.results.minimap_view.scroll
    
    # Get current view position from main log view
    set logViewport [$LogView yview]
    set logFirst [lindex $logViewport 0]
    set logLast [lindex $logViewport 1]
    
    # Update mini-map scrollbar to match
    $scrollbar set $logFirst $logLast
    
    # Draw viewport indicator
    drawViewportIndicator $logFirst $logLast
}

# Draw viewport indicator on mini-map
proc drawViewportIndicator {first last} {
    set canvas .p.search_panel.results.minimap_view.canvas
    
    # Remove previous indicator
    $canvas delete viewport_indicator
    
    # Get canvas dimensions
    set canvasHeight [$canvas cget -height]
    set canvasWidth [$canvas cget -width]
    
    # Calculate indicator position
    set indicatorTop [expr {$first * $canvasHeight}]
    set indicatorBottom [expr {$last * $canvasHeight}]
    set indicatorHeight [expr {$indicatorBottom - $indicatorTop}]
    
    # Ensure minimum height
    if {$indicatorHeight < 2} {
        set indicatorHeight 2
    }
    
    # Draw viewport indicator
    $canvas create rectangle 0 $indicatorTop [expr {$canvasWidth - 1}] $indicatorBottom \
        -fill "#4fc3f7" -outline "#2196f3" -width 1 \
        -tags "viewport_indicator"
}

# Mini-map scroll command
proc minimapScroll {args} {
    global LogView
    
    # Scroll main log view
    eval $LogView yview $args
    
    # Update mini-map viewport indicator
    set logViewport [$LogView yview]
    set logFirst [lindex $logViewport 0]
    set logLast [lindex $logViewport 1]
    drawViewportIndicator $logFirst $logLast
}

# Handle mini-map click
proc minimapClick {x y} {
    global LogView
    
    set canvas .p.search_panel.results.minimap_view.canvas
    set scrollbar .p.search_panel.results.minimap_view.scroll
    
    # Get click position - convert screen coordinates to canvas coordinates
    set clickY [$canvas canvasy $y]
    set canvasHeight [$canvas cget -height]
    
    # Get total scroll region
    set scrollRegion [$canvas cget -scrollregion]
    set totalHeight [lindex $scrollRegion 3]
    
    if {$totalHeight > 0} {
        # Calculate target position
        set targetFraction [expr {$clickY / $totalHeight}]
        
        # Jump to that position in main log view
        set totalLines [expr {int([$LogView index end-1c])}]
        set targetLine [expr {int($targetFraction * $totalLines)}]
        if {$targetLine < 1} { set targetLine 1 }
        if {$targetLine > $totalLines} { set targetLine $totalLines }
        $LogView see $targetLine.0
        
        # Update mini-map
        updateMiniMapScrollbar
    }
}

# Mini-map navigation up
proc minimapNavigateUp {} {
    global LogView
    
    # Scroll up by one page in main log view
    $LogView yview scroll -1 pages
    
    # Update mini-map
    updateMiniMapScrollbar
}

# Mini-map navigation down  
proc minimapNavigateDown {} {
    global LogView
    
    # Scroll down by one page in main log view
    $LogView yview scroll 1 pages
    
    # Update mini-map
    updateMiniMapScrollbar
}

# Clear search panel
proc searchPanelClear {} {
    global searchPanelText searchPanelResults searchPanelCurrentIndex searchCurrentTab logview
    
    set searchPanelText ""
    set searchPanelResults {}
    set searchPanelCurrentIndex -1
    
    .p.search_panel.results.list_view.list delete 0 end
    .p.search_panel.results.status configure -text "No search performed"
    
    # Clear highlights
    $LogView tag remove searchPanelHighlight 1.0 end
    $LogView tag remove searchPanelCurrentMatch 1.0 end
    
    # Update mini-map if visible
    if {$searchCurrentTab eq "minimap"} {
        updateMiniMap
    }
    
    # Clear entry
    .p.search_panel.input_frame.entry delete 0 end
    focus .p.search_panel.input_frame.entry
}

#==============================================================================
# End of Main Window UI
#==============================================================================
