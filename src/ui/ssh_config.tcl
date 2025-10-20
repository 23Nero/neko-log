# SSH Configuration UI for LogCatch
# Provides GUI for configuring SSH connections

namespace eval ::LogCatch::SSH::UI {
    
    # SSH Configuration window
    variable sshConfigWin ""
    variable sshHost ""
    variable sshPort ""
    variable sshUsername ""
    variable sshPassword ""
    variable sshKeyfile ""
    variable sshTestResult ""
    
    # Create SSH configuration dialog
    proc createSshConfigDialog {} {
        variable sshConfigWin
        variable sshHost
        variable sshPort
        variable sshUsername
        variable sshPassword
        variable sshKeyfile
        variable sshTestResult
        
        # Create toplevel window
        set sshConfigWin .sshconfig
        if {[winfo exists $sshConfigWin]} {
            destroy $sshConfigWin
        }
        
        toplevel $sshConfigWin
        wm title $sshConfigWin "SSH Configuration"
        wm geometry $sshConfigWin "500x400"
        wm resizable $sshConfigWin 1 1
        
        # Center window
        set x [expr {([winfo screenwidth .] - 500) / 2}]
        set y [expr {([winfo screenheight .] - 400) / 2}]
        wm geometry $sshConfigWin "+$x+$y"
        
        # Main frame
        set mainFrame [frame $sshConfigWin.main -padx 10 -pady 10]
        pack $mainFrame -fill both -expand 1
        
        # Title
        label $mainFrame.title -text "SSH Connection Configuration" -font {Arial 12 bold}
        pack $mainFrame.title -pady 5
        
        # Connection frame (grid 2-3 columns)
        set connFrame [frame $mainFrame.conn]
        pack $connFrame -fill x -pady 5

        # Host
        label $connFrame.hostLabel -text "Host:" -width 12 -anchor w
        entry $connFrame.hostEntry -textvariable ::LogCatch::SSH::UI::sshHost -width 30
        grid $connFrame.hostLabel  -row 0 -column 0 -sticky w -padx 5 -pady 2
        grid $connFrame.hostEntry  -row 0 -column 1 -sticky we -padx 5 -pady 2

        # Port
        label $connFrame.portLabel -text "Port:" -width 12 -anchor w
        entry $connFrame.portEntry -textvariable ::LogCatch::SSH::UI::sshPort -width 10
        grid $connFrame.portLabel  -row 1 -column 0 -sticky w -padx 5 -pady 2
        grid $connFrame.portEntry  -row 1 -column 1 -sticky w -padx 5 -pady 2

        # Username
        label $connFrame.userLabel -text "Username:" -width 12 -anchor w
        entry $connFrame.userEntry -textvariable ::LogCatch::SSH::UI::sshUsername -width 30
        grid $connFrame.userLabel  -row 2 -column 0 -sticky w -padx 5 -pady 2
        grid $connFrame.userEntry  -row 2 -column 1 -sticky we -padx 5 -pady 2

        # Password
        label $connFrame.passLabel -text "Password:" -width 12 -anchor w
        entry $connFrame.passEntry -textvariable ::LogCatch::SSH::UI::sshPassword -width 30 -show "*"
        grid $connFrame.passLabel  -row 3 -column 0 -sticky w -padx 5 -pady 2
        grid $connFrame.passEntry  -row 3 -column 1 -sticky we -padx 5 -pady 2

        # Key file
        label $connFrame.keyLabel -text "Key File:" -width 12 -anchor w
        entry $connFrame.keyEntry -textvariable ::LogCatch::SSH::UI::sshKeyfile -width 25
        button $connFrame.browseBtn -text "Browse..." -command [list ::LogCatch::SSH::UI::browseKeyFile]
        grid $connFrame.keyLabel  -row 4 -column 0 -sticky w -padx 5 -pady 2
        grid $connFrame.keyEntry  -row 4 -column 1 -sticky we -padx 5 -pady 2
        grid $connFrame.browseBtn -row 4 -column 2 -sticky w -padx 5 -pady 2

        grid columnconfigure $connFrame 1 -weight 1
        
        # Test connection frame
        set testFrame [frame $mainFrame.test]
        pack $testFrame -fill x -pady 10
        
        button $testFrame.testBtn -text "Test Connection" -command [list ::LogCatch::SSH::UI::testConnection]
        label $testFrame.testResult -textvariable ::LogCatch::SSH::UI::sshTestResult -fg red
        pack $testFrame.testBtn $testFrame.testResult -side left -padx 5
        
        # Buttons frame
        set btnFrame [frame $mainFrame.buttons]
        pack $btnFrame -fill x -pady 10
        
        button $btnFrame.saveBtn -text "Save & Connect" -command [list ::LogCatch::SSH::UI::saveAndConnect]
        button $btnFrame.cancelBtn -text "Cancel" -command [list ::LogCatch::SSH::UI::cancelConfig]
        pack $btnFrame.saveBtn $btnFrame.cancelBtn -side left -padx 10
        
        # Set default values
        set sshPort "22"
        set sshTestResult ""
        
        # Focus on host entry
        focus $connFrame.hostEntry
    }
    
    # Browse for SSH key file
    proc browseKeyFile {} {
        variable sshKeyfile
        
        set filename [tk_getOpenFile \
            -title "Select SSH Private Key" \
            -filetypes {
                {"All Files" *}
                {"SSH Keys" {*.pem *.key}}
            }]
        
        if {$filename != ""} {
            set sshKeyfile $filename
        }
    }
    
    # Test SSH connection
    proc testConnection {} {
        variable sshHost
        variable sshPort
        variable sshUsername
        variable sshPassword
        variable sshKeyfile
        variable sshTestResult

        # Normalize inputs: allow "user@host" in Host field and default port 22
        set host $sshHost
        set user $sshUsername
        if {$user eq "" && [regexp {^([^@]+)@(.+)$} $host -> parsedUser parsedHost]} {
            set user $parsedUser
            set host $parsedHost
        }
        if {$sshPort eq ""} { set sshPort 22 }
        
        if {$host eq "" || $user eq ""} {
            set sshTestResult "Please enter host and username"
            return
        }
        
        set sshTestResult "Testing connection..."
        update
        
        # Configure SSH
        ::LogCatch::SSH::configure $host $sshPort $user $sshPassword $sshKeyfile
        
        # Test connection
        if {[::LogCatch::SSH::testConnection]} {
            set sshTestResult "Connection successful!"
        } else {
            set sshTestResult "Connection failed: [::LogCatch::SSH::getLastError]"
        }
    }
    
    # Save configuration and connect
    proc saveAndConnect {} {
        variable sshConfigWin
        variable sshHost
        variable sshPort
        variable sshUsername
        variable sshPassword
        variable sshKeyfile

        # Normalize inputs: support "user@host" in Host, default port 22
        set host $sshHost
        set user $sshUsername
        if {$user eq "" && [regexp {^([^@]+)@(.+)$} $host -> parsedUser parsedHost]} {
            set user $parsedUser
            set host $parsedHost
        }
        if {$sshPort eq ""} { set sshPort 22 }

        if {$host eq "" || $user eq ""} {
            tk_messageBox -message "Please enter host and username" -type ok
            return
        }

        # Configure SSH
        ::LogCatch::SSH::configure $host $sshPort $user $sshPassword $sshKeyfile
        
        # Start SSH adb logcat
        if {[::LogCatch::SSH::startAdbLogcat ::LogCatch::SSH::UI::onSshLogLine]} {
            puts "SSH adb logcat started successfully"
            destroy $sshConfigWin
        } else {
            tk_messageBox -message "Failed to start SSH adb logcat: [::LogCatch::SSH::getLastError]" -type ok
        }
    }
    
    # Cancel configuration
    proc cancelConfig {} {
        variable sshConfigWin
        destroy $sshConfigWin
    }
    
    # Handle SSH log line
    proc onSshLogLine {line} {
        global LogView LineCount statusOne LogLevels Loading
        
        if {$Loading == -1} {
            return
        }
        
        # Process log line like regular adb logcat
        set loglevel [getLogLevelFast "$line"]
        if {[lsearch $LogLevels "$loglevel"] == -1} {
            set loglevel "V"
        }
        
        set acceptLevel [checkAcceptLevel $loglevel]
        if {$acceptLevel} {
            # Remove timestamps if enabled
            set displayLine [removeTimestamps $line]
            
            set tag [getTagFast $loglevel]
            incr LineCount
            $LogView config -state normal
            $LogView insert end "$displayLine\n" $tag
            $LogView config -state disabled
            $statusOne config -text $LineCount
            updateView
        }
    }
    
    # Show SSH status
    proc showSshStatus {} {
        set status [::LogCatch::SSH::getStatus]
        
        set connected [dict get $status connected]
        set enabled [dict get $status enabled]
        set host [dict get $status host]
        set username [dict get $status username]
        set lastError [dict get $status lastError]
        set connectionTime [dict get $status connectionTime]
        
        if {$enabled} {
            if {$connected} {
                set message "SSH Connected: $username@$host (${connectionTime}s)\nStatus: Active"
            } else {
                set message "SSH Disconnected: $username@$host\nError: $lastError"
            }
        } else {
            set message "SSH Not Configured"
        }
        
        tk_messageBox -message $message -title "SSH Status" -type ok
    }
    
    # Stop SSH connection
    proc stopSshConnection {} {
        ::LogCatch::SSH::stopAdbLogcat
        puts "SSH connection stopped"
    }
}
