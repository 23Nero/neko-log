# SSH Connection Module for LogCatch
# Handles remote adb logcat via SSH

namespace eval ::LogCatch::SSH {
    
    # SSH Configuration (array)
    array set Config {
        host ""
        port 22
        username ""
        password ""
        keyfile ""
        timeout 30
        enabled 0
    }
    
    # Connection state (array)
    array set State {
        connected 0
        processId ""
        lastError ""
        connectionStartTime 0
    }
    
    # Initialize SSH module
    proc init {} {
        variable Config
        variable State
        # Ensure arrays are initialized correctly
        if {![array exists Config]} {
            catch {unset Config}
            array set Config {
                host ""
                port 22
                username ""
                password ""
                keyfile ""
                timeout 30
                enabled 0
            }
        }
        
        # Reset state
        set State(connected) 0
        set State(processId) ""
        set State(lastError) ""
        set State(connectionStartTime) 0
        
        puts "SSH module initialized"
    }
    
    # Configure SSH connection
    proc configure {host port username {password ""} {keyfile ""}} {
        variable Config
        # Ensure array exists (handles legacy scalar values)
        if {![array exists Config]} {
            catch {unset Config}
            array set Config {
                host ""
                port 22
                username ""
                password ""
                keyfile ""
                timeout 30
                enabled 0
            }
        }
        
        set Config(host) $host
        set Config(port) $port
        set Config(username) $username
        set Config(password) $password
        set Config(keyfile) $keyfile
        set Config(enabled) 1
        
        puts "SSH configured: $username@$host:$port"
    }
    
    # Test SSH connection
    proc testConnection {} {
        variable Config
        variable State
        
        if {!$Config(enabled)} {
            set State(lastError) "SSH not configured"
            return 0
        }
        # Resolve ssh binary
        set sshBin [auto_execok ssh]
        if {$sshBin eq ""} {
            set State(lastError) "ssh not found in PATH"
            puts "SSH connection test failed: ssh not found"
            return 0
        }

        # Build argv list for exec (avoid shell quoting issues)
        set argv [list $sshBin -o ConnectTimeout=$Config(timeout) -o StrictHostKeyChecking=no]
        if {$Config(keyfile) ne ""} {
            lappend argv -i $Config(keyfile)
        }
        lappend argv -p $Config(port) "$Config(username)@$Config(host)" echo SSH_TEST_OK

        # If password provided, prefer sshpass for non-interactive auth
        if {$Config(password) ne ""} {
            set sshpassBin [auto_execok sshpass]
            if {$sshpassBin ne ""} {
                set argv [linsert $argv 0 $sshpassBin -p $Config(password)]
                set printable [concat $sshpassBin -p ***** [lrange $argv 2 end]]
                puts "Testing SSH connection: [join $printable " "]"
            } else {
                puts "Testing SSH connection without sshpass (may prompt)."
            }
        } else {
            puts "Testing SSH connection: [join $argv " "]"
        }
        
        set result [catch {exec {*}$argv} output error]
        
        if {$result == 0 && [string match "*SSH_TEST_OK*" $output]} {
            set State(connected) 1
            set State(lastError) ""
            puts "SSH connection test successful"
            return 1
        } else {
            set State(connected) 0
            set State(lastError) "SSH test failed: $error"
            puts "SSH connection test failed: $error"
            return 0
        }
    }
    
    # Start SSH adb logcat
    proc startAdbLogcat {callback} {
        variable Config
        variable State
        
        if {!$Config(enabled)} {
            set State(lastError) "SSH not configured"
            return 0
        }
        
        # Build SSH command for adb logcat
        # Resolve ssh binary
        set sshBin [auto_execok ssh]
        if {$sshBin eq ""} {
            set State(lastError) "ssh not found in PATH"
            return 0
        }
        # Build argv list for exec
        set cmdList [list $sshBin -o ConnectTimeout=$Config(timeout) -o StrictHostKeyChecking=no]
        if {$Config(keyfile) ne ""} {
            lappend cmdList -i $Config(keyfile)
        }
        lappend cmdList -p $Config(port) "$Config(username)@$Config(host)" adb logcat -v threadtime

        # Use sshpass if password provided
        set printable $cmdList
        if {$Config(password) ne ""} {
            set sshpassBin [auto_execok sshpass]
            if {$sshpassBin ne ""} {
                set cmdList [linsert $cmdList 0 $sshpassBin -p $Config(password)]
                set printable [concat $sshpassBin -p ***** [lrange $printable 1 end]]
            } else {
                puts "Warning: sshpass not found; SSH may prompt for password."
            }
        }
        
        puts "Starting SSH adb logcat: [join $printable " "]"
        
        # Start SSH process
        set State(connectionStartTime) [clock seconds]
        
        if {[catch {open [list | {*}$cmdList] r} fd]} {
            set State(lastError) "Failed to start SSH: $fd"
            puts "SSH start error: $fd"
            return 0
        }
        
        set State(processId) $fd
        set State(connected) 1
        set State(lastError) ""
        
        # Configure file descriptor
        fconfigure $fd -buffering line -translation auto
        
        # Set up callback for reading
        fileevent $fd readable [list ::LogCatch::SSH::readSshData $fd $callback]
        
        puts "SSH adb logcat started successfully"
        return 1
    }
    
    # Read data from SSH connection
    proc readSshData {fd callback} {
        variable State
        
        if {[eof $fd]} {
            puts "SSH connection closed"
            closeSshConnection
            return
        }
        
        if {[catch {gets $fd line} result]} {
            puts "SSH read error: $result"
            set State(lastError) "SSH read error: $result"
            closeSshConnection
            return
        }
        
        if {$result >= 0 && $line != ""} {
            # Call the callback with the log line
            if {$callback != ""} {
                eval $callback [list $line]
            }
        }
    }
    
    # Stop SSH connection
    proc stopAdbLogcat {} {
        variable State
        
        if {$State(processId) != ""} {
            puts "Stopping SSH adb logcat"
            closeSshConnection
        }
    }
    
    # Close SSH connection
    proc closeSshConnection {} {
        variable State
        
        if {$State(processId) != ""} {
            catch {close $State(processId)}
            set State(processId) ""
        }
        
        set State(connected) 0
        set State(lastError) ""
        
        puts "SSH connection closed"
    }
    
    # Get connection status
    proc getStatus {} {
        variable State
        variable Config
        
        return [list \
            connected $State(connected) \
            enabled $Config(enabled) \
            host $Config(host) \
            username $Config(username) \
            lastError $State(lastError) \
            processId $State(processId) \
            connectionTime [expr {[clock seconds] - $State(connectionStartTime)}]]
    }
    
    # Get last error
    proc getLastError {} {
        variable State
        return $State(lastError)
    }
    
    # Check if connected
    proc isConnected {} {
        variable State
        return $State(connected)
    }
}
