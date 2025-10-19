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

# Line numbers toggle button
pack [button .b.linenumbers -text "Line Numbers" -command "toggleLineNumbers" \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 8 -pady 2] -side left -padx 2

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


# Column control dropdown (replaces timestamp button)
pack [menubutton $t.columnControl -text "Columns" -menu $t.columnControl.menu \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 8 -pady 2] -side right -padx 2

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
source $runDir/core/log/types/detector.tcl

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

# Filter Help button
pack [button $filsi.help -text "Help" -command "source src/ui/filter_help.tcl; showFilterHelp" \
    -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
    -relief flat -bd 0 -padx 8 -pady 2] -side right -padx 5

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

# Create dual text widgets: line numbers and log content
# Line numbers text widget
text $r.linenums -width 6 -bg $dark_bg -fg $dark_fg \
    -insertbackground $dark_fg -selectbackground $dark_button_bg \
    -selectforeground $dark_button_fg -state disabled \
    -wrap none -font "TkFixedFont"

# Main log content text widget
eval text $r.l $TextViewColorOptions \
    -xscrollcommand \"$r.s0 set\" \
    -yscrollcommand \"$r.s1 set\" \
    -wrap $WrapMode -bg $dark_entry_bg -fg $dark_entry_fg \
    -insertbackground $dark_fg -selectbackground $dark_button_bg \
    -selectforeground $dark_button_fg

# Scrollbars
scrollbar $r.s0 -orient horizontal -command "$r.l xview" \
    -bg $dark_frame_bg -troughcolor $dark_bg \
    -activebackground $dark_button_bg -relief flat -bd 0
scrollbar $r.s1 -command "syncScroll" \
    -bg $dark_frame_bg -troughcolor $dark_bg \
    -activebackground $dark_button_bg -relief flat -bd 0

# Bind events (optimized)
bind $LogView <1> "focus $LogView"
bind $r.l <KeyPress> "syncLineNumbers"
bind $r.l <Button-1> "syncLineNumbers"
bind $r.l <MouseWheel> "syncLineNumbers"
bind $r.l <Configure> "syncLineNumbers"
bind $r.l <Button-4> "syncLineNumbers"
bind $r.l <Button-5> "syncLineNumbers"
bind $r.l <KeyPress-Up> "syncLineNumbers"
bind $r.l <KeyPress-Down> "syncLineNumbers"
bind $r.l <KeyPress-Prior> "syncLineNumbers"
bind $r.l <KeyPress-Next> "syncLineNumbers"
bind $r.l <KeyPress-Home> "syncLineNumbers"
bind $r.l <KeyPress-End> "syncLineNumbers"

# Pack widgets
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


    
    # Always format columns for consistent alignment
    return [formatLogColumns $processedLine]
}

# Format log columns for better alignment (optimized)
proc formatLogColumns {logLine} {
    global ShowModule ShowUID ShowPID ShowTID
    
    # Fast pattern matching with optimized regex
    # Format 1: Module UID PID TID Level Component: Message (full format with module)
    if {[regexp {^([a-zA-Z]+)\s+([0-9]+)\s+([0-9]+)\s+([0-9]+)\s+([VDIWEF])\s+([^:]+):\s*(.*)} $logLine match module uid pid tid level component message]} {
        return [formatLogColumnsFast $module $uid $pid $tid $level $component $message]
    }
    
    # Format 2: UID PID TID Level Tag: Message (standard Android threadtime)
    if {[regexp {^([0-9]+)\s+([0-9]+)\s+([0-9]+)\s+([VDIWEF])\s+([^:]+):\s*(.*)} $logLine match uid pid tid level tag message]} {
        return [formatLogColumnsFast "" $uid $pid $tid $level $tag $message]
    }
    
    # Format 3: Module PID TID Level Component: Message (no UID)
    if {[regexp {^([a-zA-Z]+)\s+([0-9]+)\s+([0-9]+)\s+([VDIWEF])\s+([^:]+):\s*(.*)} $logLine match module pid tid level component message]} {
        return [formatLogColumnsFast $module "" $pid $tid $level $component $message]
    }
    
    # Format 4: PID TID Level Tag: Message (no UID)
    if {[regexp {^([0-9]+)\s+([0-9]+)\s+([VDIWEF])\s+([^:]+):\s*(.*)} $logLine match pid tid level tag message]} {
        return [formatLogColumnsFast "" "" $pid $tid $level $tag $message]
    }
    
    # Format 5: Just Level Tag: Message (simple format)
    if {[regexp {^([VDIWEF])\s+([^:]+):\s*(.*)} $logLine match level tag message]} {
        return [formatLogColumnsFast "" "" "" "" $level $tag $message]
    }
    
    # Format 6: Handle lines that don't match standard patterns
    # Try to extract level and tag from any line
    if {[regexp {([VDIWEF])\s+([^:]+):\s*(.*)} $logLine match level tag message]} {
        return [formatLogColumnsFast "" "" "" "" $level $tag $message]
    }
    
    # Format 7: Handle lines with module but no PID/TID (like "radio D Component: Message")
    if {[regexp {^([a-zA-Z]+)\s+([VDIWEF])\s+([^:]+):\s*(.*)} $logLine match module level component message]} {
        set component [string trim $component]
        set result ""
        
        # Add module if enabled
        if {$ShowModule} {
            append result [format "%-6s " $module]
        }
        
        # Add level and component
        append result [format "%-1s " $level] [format "%-16s" $component] ": $message"
        
        return $result
    }
    
    # Format 7: Handle any other line (fallback) - treat as message only
    return [formatLogColumnsFast "" "" "" "" "" "" $logLine]
}

# Fast column formatting
proc formatLogColumnsFast {module uid pid tid level tag message} {
    global ShowModule ShowUID ShowPID ShowTID
    
    set result ""
    
    # Trim whitespace from tag
    set tag [string trim $tag]
    
    # Always format all columns with fixed widths for perfect alignment

    # Module: 8 chars (left-aligned)
    append result [format "%-8s " $module]
    
    # UID: 8 chars (right-aligned)
    append result [format "%8s " $uid]
    
    # PID: 8 chars (right-aligned)
    append result [format "%8s " $pid]
    
    # TID: 8 chars (right-aligned)
    append result [format "%8s " $tid]
    
    # Level: 2 chars (left-aligned)
    append result [format "%-2s " $level]
    
    # Tag: 20 chars (left-aligned)
    append result [format "%-20s " $tag]
    
    # Message
    append result ": $message"
    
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
    pack [button $navFrame.prev -text "Prev" -command "findPrevious" \
        -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
        -relief flat -bd 0 -padx 8 -pady 2 -font "TkDefaultFont 10 bold"] -side left -padx 1
    
    pack [button $navFrame.next -text "Next" -command "findNext" \
        -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
        -relief flat -bd 0 -padx 8 -pady 2 -font "TkDefaultFont 10 bold"] -side left -padx 1
    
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
    global searchText lastSearchText searchResults currentSearchIndex logview showLineNumbers
    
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
    
    # Move to next result
    incr currentSearchIndex
    if {$currentSearchIndex >= [llength $searchResults]} {
        set currentSearchIndex 0
    }
    
    # Jump to line
    set targetLine [lindex $searchResults $currentSearchIndex]
    jumpToLine $targetLine
    
    # Update line numbers if enabled
    if {$showLineNumbers} {
        updateLineNumbers
    }
    
    # Update status
    updateSearchStatus
    
    # Keep focus on search entry for continuous searching
    if {[winfo exists .search]} {
        focus .search.frame.top.entry
    }
}

# Find previous occurrence
proc findPrevious {} {
    global searchText lastSearchText searchResults currentSearchIndex logview showLineNumbers
    
    if {$searchText eq ""} {
        return
    }
    
    # If search text changed, clear old results and search again
    if {$searchText ne $lastSearchText} {
        set searchResults {}
        set currentSearchIndex 0
        set lastSearchText $searchText
        performSearch
        if {[llength $searchResults] == 0} {
            tk_messageBox -title "Search" -message "No matches found" -type ok -icon info
            return
        }
        # Start from last result when going backwards
        set currentSearchIndex [expr {[llength $searchResults] - 1}]
        set targetLine [lindex $searchResults $currentSearchIndex]
        jumpToLine $targetLine
        updateSearchStatus
        if {[winfo exists .search]} {
            focus .search.frame.top.entry
        }
        return
    }
    
    # If no results cached, search all
    if {[llength $searchResults] == 0} {
        performSearch
    }
    
    if {[llength $searchResults] == 0} {
        tk_messageBox -title "Search" -message "No matches found" -type ok -icon info
        return
    }
    
    # Move to previous result
    incr currentSearchIndex -1
    if {$currentSearchIndex < 0} {
        set currentSearchIndex [expr {[llength $searchResults] - 1}]
    }
    
    # Jump to line
    set targetLine [lindex $searchResults $currentSearchIndex]
    jumpToLine $targetLine
    
    # Update line numbers if enabled
    if {$showLineNumbers} {
        updateLineNumbers
    }
    
    # Update status
    updateSearchStatus
    
    # Keep focus on search entry for continuous searching
    if {[winfo exists .search]} {
        focus .search.frame.top.entry
    }
}

# Perform search and cache results with enhanced highlighting
proc performSearch {} {
    global searchText searchResults logview
    
    # Get all text from logview
    set allText [$logview get 1.0 end]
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
    global searchText logview
    
    # Clear previous highlights
    $logview tag remove searchHighlight 1.0 end
    $logview tag remove currentMatch 1.0 end
    
    if {$searchText eq ""} {
        return
    }
    
    # Get all text
    set allText [$logview get 1.0 end]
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
            
            # Add search highlight tag (ensure proper coverage)
            $logview tag add searchHighlight $matchStart $matchEnd
            $logview tag configure searchHighlight -background "#ffeb3b" -foreground "#000000"
            
            set start [expr {$pos + 1}]
        }
        incr lineNum
    }
}

# Jump to specific line with enhanced highlighting
proc jumpToLine {lineNum} {
    global logview showLineNumbers
    
    # Calculate line position
    set lineStart "$lineNum.0"
    set lineEnd "$lineNum.end"
    
    # Clear previous current match highlights
    $logview tag remove currentMatch 1.0 end
    
    # Add current match highlight to entire line
    $logview tag add currentMatch $lineStart $lineEnd
    $logview tag configure currentMatch -background "#4fc3f7" -foreground "#000000"
    
    # Scroll to line
    $logview see $lineStart
    
    # Update line numbers if enabled
    if {$showLineNumbers} {
        updateLineNumbers
    }
    
    # Focus on logview
    focus $logview
}

# Clear search highlights
proc clearSearch {} {
    global logview searchText lastSearchText searchResults currentSearchIndex
    
    # Clear all highlights
    $logview tag remove searchHighlight 1.0 end
    $logview tag remove currentMatch 1.0 end
    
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

# Update search status with line numbers
proc updateSearchStatus {} {
    global searchResults currentSearchIndex showLineNumbers
    
    if {[llength $searchResults] > 0} {
        set current [expr {$currentSearchIndex + 1}]
        set total [llength $searchResults]
        set currentLine [lindex $searchResults $currentSearchIndex]
        
        # Update status in dialog if it exists
        if {[winfo exists .search]} {
            if {$showLineNumbers} {
                .search.frame.bottom.status configure -text "Match $current of $total (Line $currentLine)"
            } else {
                .search.frame.bottom.status configure -text "Match $current of $total"
            }
        }
        
        puts "Search: $current of $total matches (Line $currentLine)"
    } else {
        if {[winfo exists .search]} {
            .search.frame.bottom.status configure -text "No matches found"
        }
    }
}

# Bind Ctrl+F to open search
bind . <Control-f> "openSearchDialog"
bind . <Control-F> "openSearchDialog"

#==============================================================================
# Line Numbers Management
#==============================================================================

# Global variable for line numbers state
set showLineNumbers 0

# Toggle line numbers display
proc toggleLineNumbers {} {
    global showLineNumbers logview
    
    set showLineNumbers [expr {!$showLineNumbers}]
    
    if {$showLineNumbers} {
        .b.linenumbers configure -text "Hide Line Numbers"
        showLineNumbers
    } else {
        .b.linenumbers configure -text "Line Numbers"
        hideLineNumbers
    }
    
    # Update search status to reflect line numbers state
    updateSearchStatus
}

# Show line numbers
proc showLineNumbers {} {
    global logview
    
    # Get the parent frame of logview
    set parent [winfo parent $logview]
    
    # Pack line numbers widget
    pack $parent.linenums -side left -fill y -before $logview
    
    # Update line numbers
    updateLineNumbers
}

# Hide line numbers
proc hideLineNumbers {} {
    global logview
    
    # Get the parent frame of logview
    set parent [winfo parent $logview]
    
    # Unpack line numbers widget
    pack forget $parent.linenums
}

# Update line numbers (optimized)
proc updateLineNumbers {} {
    global logview showLineNumbers lastLineCount
    
    if {!$showLineNumbers} {
        return
    }
    
    # Get the parent frame of logview
    set parent [winfo parent $logview]
    
    # Get current line count
    set lineCount [$logview index end-1c]
    set lineCount [lindex [split $lineCount .] 0]
    
    # Only update if line count changed
    if {[info exists lastLineCount] && $lineCount == $lastLineCount} {
        return
    }
    
    set lastLineCount $lineCount
    
    # Clear line numbers
    $parent.linenums configure -state normal
    $parent.linenums delete 1.0 end
    
    # Add line numbers (batch insert for performance)
    set lineNumbers ""
    for {set i 1} {$i <= $lineCount} {incr i} {
        append lineNumbers "$i\n"
    }
    
    $parent.linenums insert end $lineNumbers
    $parent.linenums configure -state disabled
}

# Sync scroll between line numbers and log content
proc syncScroll {args} {
    global logview showLineNumbers
    
    if {!$showLineNumbers} {
        return
    }
    
    # Get the parent frame of logview
    set parent [winfo parent $logview]
    
    # Sync scroll
    eval $parent.linenums yview $args
    eval $logview yview $args
    
    # Update search status when scrolling
    updateSearchStatus
}

# Sync line numbers when content changes (optimized)
proc syncLineNumbers {} {
    global logview showLineNumbers updatePending
    
    if {!$showLineNumbers} {
        return
    }
    
    # Prevent multiple updates
    if {[info exists updatePending] && $updatePending} {
        return
    }
    
    set updatePending 1
    after idle {
        global updatePending
        set updatePending 0
        updateLineNumbers
        recalculateSearchResults
    }
}

# Recalculate search results when line numbers change
proc recalculateSearchResults {} {
    global searchText searchResults currentSearchIndex logview
    
    if {$searchText eq ""} {
        return
    }
    
    # Get all text from logview
    set allText [$logview get 1.0 end]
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
    
    # Reset current index if needed
    if {$currentSearchIndex >= [llength $searchResults]} {
        set currentSearchIndex 0
    }
    
    # Highlight all matches
    highlightAllMatches
    
    # Update search status
    updateSearchStatus
}

#==============================================================================
# Font Zoom (VS Code style Ctrl+ / Ctrl-)
#==============================================================================

# Global variables for font zoom
set logFontSize 10
set logFontFamily "TkFixedFont"
set minFontSize 6
set maxFontSize 32

# Initialize log view font
proc initLogFont {} {
    global logview logFontSize logFontFamily
    
    # Set initial font
    $logview configure -font [list $logFontFamily $logFontSize]
}

# Zoom in (increase font size)
proc zoomIn {} {
    global logview logFontSize logFontFamily maxFontSize showLineNumbers
    
    if {$logFontSize < $maxFontSize} {
        incr logFontSize 1
        $logview configure -font [list $logFontFamily $logFontSize]
        
        # Update line numbers widget font if visible
        if {$showLineNumbers} {
            set parent [winfo parent $logview]
            if {[winfo exists $parent.linenums]} {
                $parent.linenums configure -font [list $logFontFamily $logFontSize]
            }
        }
        
        updateZoomStatus
    }
}

# Zoom out (decrease font size)
proc zoomOut {} {
    global logview logFontSize logFontFamily minFontSize showLineNumbers
    
    if {$logFontSize > $minFontSize} {
        incr logFontSize -1
        $logview configure -font [list $logFontFamily $logFontSize]
        
        # Update line numbers widget font if visible
        if {$showLineNumbers} {
            set parent [winfo parent $logview]
            if {[winfo exists $parent.linenums]} {
                $parent.linenums configure -font [list $logFontFamily $logFontSize]
            }
        }
        
        updateZoomStatus
    }
}

# Reset zoom to default
proc zoomReset {} {
    global logview logFontSize logFontFamily showLineNumbers
    
    set logFontSize 10
    $logview configure -font [list $logFontFamily $logFontSize]
    
    # Update line numbers widget font if visible
    if {$showLineNumbers} {
        set parent [winfo parent $logview]
        if {[winfo exists $parent.linenums]} {
            $parent.linenums configure -font [list $logFontFamily $logFontSize]
        }
    }
    
    updateZoomStatus
}

# Update zoom status (optional: show in status bar)
proc updateZoomStatus {} {
    global logFontSize
    puts "Font size: $logFontSize"
}

# Initialize font when logview is ready
after idle {
    initLogFont
}

# Bind keyboard shortcuts (VS Code style)
# Zoom in: Ctrl++ or Ctrl+= (same key as +)
bind . <Control-plus> "zoomIn"
bind . <Control-equal> "zoomIn"
bind . <Control-KP_Add> "zoomIn"

# Zoom out: Ctrl+-
bind . <Control-minus> "zoomOut"
bind . <Control-KP_Subtract> "zoomOut"

# Zoom reset: Ctrl+0
bind . <Control-0> "zoomReset"
bind . <Control-KP_0> "zoomReset"

# Also bind for logview widget specifically
bind $logview <Control-plus> "zoomIn; break"
bind $logview <Control-equal> "zoomIn; break"
bind $logview <Control-KP_Add> "zoomIn; break"
bind $logview <Control-minus> "zoomOut; break"
bind $logview <Control-KP_Subtract> "zoomOut; break"
bind $logview <Control-0> "zoomReset; break"
bind $logview <Control-KP_0> "zoomReset; break"


#==============================================================================
# End of Main Window UI
#==============================================================================
