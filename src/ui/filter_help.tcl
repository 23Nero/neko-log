# Filter Help Dialog
# Provides help and examples for using filters in LogCatch

proc showFilterHelp {} {
    global dark_bg dark_fg dark_button_bg dark_button_fg dark_button_active
    
    if {[winfo exists .filterhelp]} {
        wm deiconify .filterhelp
        focus .filterhelp
        return
    }
    
    # Create help dialog
    toplevel .filterhelp -bg $dark_bg
    wm title .filterhelp "Filter Help"
    wm geometry .filterhelp "700x500"
    wm resizable .filterhelp 1 1
    
    # Make dialog stay on top
    wm attributes .filterhelp -topmost 1
    
    # Main frame
    set mainFrame [frame .filterhelp.main -bg $dark_bg]
    pack $mainFrame -fill both -expand 1 -padx 10 -pady 10
    
    # Title
    pack [label $mainFrame.title -text "LogCatch Filter Help" -bg $dark_bg -fg $dark_fg \
        -font "TkDefaultFont 16 bold"] -pady 10
    
    # Create notebook for different filter types
    set notebook [ttk::notebook $mainFrame.notebook]
    pack $notebook -fill both -expand 1 -pady 10
    
    # Inclusive Filter Tab
    set inclusiveFrame [frame $notebook.inclusive -bg $dark_bg]
    $notebook add $inclusiveFrame -text "Inclusive Filter"
    
    pack [label $inclusiveFrame.title -text "Inclusive Filter - Show only matching lines" \
        -bg $dark_bg -fg $dark_fg -font "TkDefaultFont 12 bold"] -pady 5
    
    pack [label $inclusiveFrame.desc -text "Enter text or regex pattern to show only lines containing the pattern" \
        -bg $dark_bg -fg $dark_fg -wraplength 650] -pady 5
    
    # Examples
    pack [label $inclusiveFrame.examples_title -text "Examples:" \
        -bg $dark_bg -fg $dark_fg -font "TkDefaultFont 10 bold"] -pady 10 -anchor w
    
    set examples {
        "error" - "Show only lines containing 'error'"
        "E/" - "Show only Error level logs"
        "SystemUI" - "Show only SystemUI process logs"
        "audio.*config" - "Show lines matching audio config patterns"
        "\\d{4}-\\d{2}-\\d{2}" - "Show lines with date pattern"
    }
    
    foreach {pattern description} $examples {
        set exampleFrame [frame $inclusiveFrame.example_[incr i] -bg $dark_bg]
        pack $exampleFrame -fill x -pady 2
        
        pack [label $exampleFrame.pattern -text "Pattern: $pattern" -bg $dark_bg -fg $dark_button_fg \
            -font "TkFixedFont 9"] -side left
        pack [label $exampleFrame.desc -text "$description" -bg $dark_bg -fg $dark_fg \
            -font "TkDefaultFont 9"] -side left -padx 10
    }
    
    # Exclusive Filter Tab
    set exclusiveFrame [frame $notebook.exclusive -bg $dark_bg]
    $notebook add $exclusiveFrame -text "Exclusive Filter"
    
    pack [label $exclusiveFrame.title -text "Exclusive Filter - Hide matching lines" \
        -bg $dark_bg -fg $dark_fg -font "TkDefaultFont 12 bold"] -pady 5
    
    pack [label $exclusiveFrame.desc -text "Enter text or regex pattern to hide lines containing the pattern" \
        -bg $dark_bg -fg $dark_fg -wraplength 650] -pady 5
    
    # Examples
    pack [label $exclusiveFrame.examples_title -text "Examples:" \
        -bg $dark_bg -fg $dark_fg -font "TkDefaultFont 10 bold"] -pady 10 -anchor w
    
    set examples {
        "debug" - "Hide all debug messages"
        "V/" - "Hide Verbose level logs"
        "SystemUI" - "Hide SystemUI process logs"
        ".*config.*" - "Hide all configuration messages"
        "\\d{4}-\\d{2}-\\d{2}" - "Hide lines with date pattern"
    }
    
    set i 0
    foreach {pattern description} $examples {
        set exampleFrame [frame $exclusiveFrame.example_[incr i] -bg $dark_bg]
        pack $exampleFrame -fill x -pady 2
        
        pack [label $exampleFrame.pattern -text "Pattern: $pattern" -bg $dark_bg -fg $dark_button_fg \
            -font "TkFixedFont 9"] -side left
        pack [label $exampleFrame.desc -text "$description" -bg $dark_bg -fg $dark_fg \
            -font "TkDefaultFont 9"] -side left -padx 10
    }
    
    # Tag Filter Tab
    set tagFrame [frame $notebook.tag -bg $dark_bg]
    $notebook add $tagFrame -text "Tag Filter"
    
    pack [label $tagFrame.title -text "Tag Filter - Filter by log tags" \
        -bg $dark_bg -fg $dark_fg -font "TkDefaultFont 12 bold"] -pady 5
    
    pack [label $tagFrame.desc -text "Enter tag names to filter logs by specific tags" \
        -bg $dark_bg -fg $dark_fg -wraplength 650] -pady 5
    
    # Examples
    pack [label $tagFrame.examples_title -text "Examples:" \
        -bg $dark_bg -fg $dark_fg -font "TkDefaultFont 10 bold"] -pady 10 -anchor w
    
    set examples {
        "SystemUI" - "Show only SystemUI tag logs"
        "AudioService" - "Show only AudioService tag logs"
        "ActivityManager" - "Show only ActivityManager tag logs"
        "PowerManager" - "Show only PowerManager tag logs"
    }
    
    set i 0
    foreach {pattern description} $examples {
        set exampleFrame [frame $tagFrame.example_[incr i] -bg $dark_bg]
        pack $exampleFrame -fill x -pady 2
        
        pack [label $exampleFrame.pattern -text "Tag: $pattern" -bg $dark_bg -fg $dark_button_fg \
            -font "TkFixedFont 9"] -side left
        pack [label $exampleFrame.desc -text "$description" -bg $dark_bg -fg $dark_fg \
            -font "TkDefaultFont 9"] -side left -padx 10
    }
    
    # Tips Tab
    set tipsFrame [frame $notebook.tips -bg $dark_bg]
    $notebook add $tipsFrame -text "Tips & Tricks"
    
    pack [label $tipsFrame.title -text "Filter Tips & Tricks" \
        -bg $dark_bg -fg $dark_fg -font "TkDefaultFont 12 bold"] -pady 5
    
    set tips {
        "Use regex patterns for advanced filtering"
        "Combine Inclusive and Exclusive filters for complex filtering"
        "Use Tag Filter with Process Filter for precise control"
        "Press Enter in filter fields to apply immediately"
        "Use Clear buttons to reset filters"
        "Filters are case-sensitive by default"
        "Use .* for wildcard matching"
        "Use ^ and $ for start/end of line matching"
    }
    
    set i 0
    foreach tip $tips {
        pack [label $tipsFrame.tip_[incr i] -text "• $tip" -bg $dark_bg -fg $dark_fg \
            -wraplength 650 -justify left] -pady 2 -anchor w
    }
    
    # Close button
    pack [button $mainFrame.close -text "Close" -command "destroy .filterhelp" \
        -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
        -relief flat -bd 0 -padx 20 -pady 5] -pady 10
    
    # Focus on dialog
    focus .filterhelp
}

# Bind to help key
bind . <F1> "showFilterHelp"
