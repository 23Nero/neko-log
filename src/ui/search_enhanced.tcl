# Enhanced Search Dialog with VS Code Style Features
# This file contains improved search functionality

# Global variables for enhanced search
set searchResults {}
set currentSearchIndex 0
set searchText ""
set searchDialog ""

# Enhanced search dialog with better UI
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
    wm geometry .search "500x140"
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
        -insertbackground $dark_fg -relief flat -bd 1 -width 35] -side left -padx 5
    
    # Search navigation buttons (VS Code style with better arrows)
    pack [button $topFrame.up -text "▲" -command "findPrevious" \
        -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
        -relief flat -bd 0 -padx 8 -pady 2 -font "TkDefaultFont 12 bold"] -side left -padx 2
    
    pack [button $topFrame.down -text "▼" -command "findNext" \
        -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
        -relief flat -bd 0 -padx 8 -pady 2 -font "TkDefaultFont 12 bold"] -side left -padx 2
    
    # Bottom row: Status and action buttons
    set bottomFrame [frame $searchFrame.bottom -bg $dark_bg]
    pack $bottomFrame -fill x -pady 5
    
    # Status label
    pack [label $bottomFrame.status -text "Ready to search..." -bg $dark_bg -fg $dark_fg \
        -font "TkDefaultFont 9"] -side left
    
    # Action buttons
    pack [button $bottomFrame.clear -text "Clear" -command "clearSearch" \
        -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
        -relief flat -bd 0 -padx 8 -pady 2] -side right -padx 2
    
    pack [button $bottomFrame.close -text "Close" -command "closeSearchDialog" \
        -bg $dark_button_bg -fg $dark_button_fg -activebackground $dark_button_active \
        -relief flat -bd 0 -padx 8 -pady 2] -side right -padx 2
    
    # Bind keyboard shortcuts
    bind $topFrame.entry <Return> "findNext"
    bind $topFrame.entry <Escape> "closeSearchDialog"
    bind $topFrame.entry <Up> "findPrevious"
    bind $topFrame.entry <Down> "findNext"
    bind $topFrame.entry <F3> "findNext"
    bind $topFrame.entry <Shift-F3> "findPrevious"
    
    # Focus on entry
    focus $topFrame.entry
}

# Close search dialog
proc closeSearchDialog {} {
    if {[winfo exists .search]} {
        destroy .search
    }
}

# Find next match with enhanced highlighting
proc findNext {} {
    global searchText searchResults currentSearchIndex logview
    
    if {$searchText eq ""} {
        return
    }
    
    # If no results cached, search all
    if {[llength $searchResults] == 0} {
        performEnhancedSearch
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
    
    # Jump to line with enhanced highlighting
    set targetLine [lindex $searchResults $currentSearchIndex]
    jumpToLineEnhanced $targetLine
    
    # Update status
    updateSearchStatusEnhanced
}

# Find previous match
proc findPrevious {} {
    global searchText searchResults currentSearchIndex logview
    
    if {$searchText eq ""} {
        return
    }
    
    # If no results cached, search all
    if {[llength $searchResults] == 0} {
        performEnhancedSearch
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
    
    # Jump to line with enhanced highlighting
    set targetLine [lindex $searchResults $currentSearchIndex]
    jumpToLineEnhanced $targetLine
    
    # Update status
    updateSearchStatusEnhanced
}

# Enhanced search with full highlighting
proc performEnhancedSearch {} {
    global searchText searchResults logview
    
    # Get all text from logview
    set allText [$LogView get 1.0 end]
    set lines [split $allText "\n"]
    
    # Find all matches
    set searchResults {}
    set lineNum 1
    
    foreach line $lines {
        if {[string match "*$searchText*" $line]} {
            lappend searchResults $lineNum
        }
        incr lineNum
    }
    
    # Highlight all matches
    highlightAllMatches
}

# Highlight all search matches
proc highlightAllMatches {} {
    global searchText logview
    
    # Clear previous highlights
    $LogView tag remove searchHighlight 1.0 end
    $LogView tag remove currentMatch 1.0 end
    
    # Get all text
    set allText [$LogView get 1.0 end]
    set lines [split $allText "\n"]
    
    set lineNum 1
    foreach line $lines {
        if {[string match "*$searchText*" $line]} {
            # Find all occurrences of search text in this line
            set start 0
            while {[set pos [string first $searchText $line $start]] != -1} {
                set lineStart "$lineNum.0"
                set matchStart "$lineNum.$pos"
                set matchEnd "$lineNum.[expr {$pos + [string length $searchText]}]"
                
                # Add search highlight tag
                $LogView tag add searchHighlight $matchStart $matchEnd
                $LogView tag configure searchHighlight -background "#ffeb3b" -foreground "#000000"
                
                set start [expr {$pos + 1}]
            }
        }
        incr lineNum
    }
}

# Enhanced jump to line with current match highlighting
proc jumpToLineEnhanced {lineNum} {
    global LogView
    
    # Calculate line position
    set lineStart "$lineNum.0"
    set lineEnd "$lineNum.end"
    
    # Clear previous current match highlights
    $LogView tag remove currentMatch 1.0 end
    
    # Add current match highlight to entire line
    $LogView tag add currentMatch $lineStart $lineEnd
    $LogView tag configure currentMatch -background "#4fc3f7" -foreground "#000000"
    
    # Scroll to line
    $LogView see $lineStart
    
    # Focus on logview
    focus $LogView
}

# Enhanced clear search
proc clearSearch {} {
    global LogView searchText searchResults currentSearchIndex
    
    # Clear all highlights
    $LogView tag remove searchHighlight 1.0 end
    $LogView tag remove currentMatch 1.0 end
    
    # Reset search
    set searchText ""
    set searchResults {}
    set currentSearchIndex 0
    
    # Clear entry if dialog exists
    if {[winfo exists .search]} {
        .search.frame.top.entry delete 0 end
        .search.frame.bottom.status configure -text "Ready to search..."
        focus .search.frame.top.entry
    }
}

# Enhanced search status update
proc updateSearchStatusEnhanced {} {
    global searchResults currentSearchIndex
    
    if {[winfo exists .search]} {
        if {[llength $searchResults] > 0} {
            set current [expr {$currentSearchIndex + 1}]
            set total [llength $searchResults]
            .search.frame.bottom.status configure -text "Match $current of $total (Line [lindex $searchResults $currentSearchIndex])"
        } else {
            .search.frame.bottom.status configure -text "No matches found"
        }
    }
}

# Bind Ctrl+F to open search
bind . <Control-f> "openSearchDialog"
bind . <Control-F> "openSearchDialog"
