# Performance Optimizer for LogCatch
# Optimizes log reading, processing, and UI updates for maximum speed

namespace eval ::LogCatch::Performance {
    
    # Performance configuration
    variable Config {
        batchSize 50
        updateInterval 100
        maxBufferSize 1000
        enableBatching 1
        enableAsyncProcessing 1
        enableSmartFiltering 1
        enableMemoryOptimization 1
    }
    
    # Performance state
    variable State {
        batchCount 0
        lastUpdate 0
        pendingLines {}
        processingQueue {}
        memoryUsage 0
        performanceStats {
            linesPerSecond 0
            averageProcessingTime 0
            memoryPeak 0
        }
    }
    
    # Initialize performance optimizer
    proc init {} {
        variable Config
        variable State
        
        # Set optimal configuration for real-time performance
        set Config(batchSize) 200
        set Config(updateInterval) 25
        set Config(maxBufferSize) 5000
        set Config(enableBatching) 1
        set Config(enableAsyncProcessing) 1
        set Config(enableSmartFiltering) 1
        set Config(enableMemoryOptimization) 1
        
        # Reset state
        set State(batchCount) 0
        set State(lastUpdate) 0
        set State(pendingLines) {}
        set State(processingQueue) {}
        set State(memoryUsage) 0
        
        puts "Performance optimizer initialized"
    }
    
    # Optimized batch processing
    proc processBatch {lines} {
        variable Config
        variable State
        
        if {!$Config(enableBatching)} {
            return [processLinesIndividually $lines]
        }
        
        set startTime [clock milliseconds]
        set processedLines {}
        
        # Batch process lines
        foreach line $lines {
            if {$Config(enableSmartFiltering)} {
                if {[shouldSkipLine $line]} {
                    continue
                }
            }
            
            set processedLine [processLineOptimized $line]
            if {$processedLine ne ""} {
                lappend processedLines $processedLine
            }
        }
        
        # Update performance stats
        set processingTime [expr {[clock milliseconds] - $startTime}]
        updatePerformanceStats [llength $processedLines] $processingTime
        
        return $processedLines
    }
    
    # Optimized line processing
    proc processLineOptimized {line} {
        global LogLevels LogLevelsLong LogLevel LogType
        
        # Fast level check
        set loglevel [getLogLevelFast $line]
        if {![isLevelAccepted $loglevel]} {
            return ""
        }
        
        # Fast timestamp removal
        set displayLine [removeTimestampsFast $line]
        
        # Fast tag processing
        set tag [getTagFast $loglevel]
        
        return [list $displayLine $tag]
    }
    
    # Fast log level detection
    proc getLogLevelFast {line} {
        # Optimized regex for common patterns
        if {[regexp {^[0-9-]+\s+[0-9:]+\s+[0-9.]+\s+([VDIWEFA])} $line match level]} {
            return $level
        }
        if {[regexp {^([VDIWEFA])\s+} $line match level]} {
            return $level
        }
        return "V"
    }
    
    # Fast level acceptance check
    proc isLevelAccepted {loglevel} {
        global LogLevels LogLevelsLong LogLevel LogType
        
        if {$LogType == "none"} {
            return 1
        }
        
        set sel_index [lsearch $LogLevelsLong $LogLevel(selected)]
        set index [lsearch $LogLevels $loglevel]
        
        return [expr {$sel_index <= $index}]
    }
    
    # Fast timestamp removal
    proc removeTimestampsFast {line} {
        global ShowTimestamps ShowModule ShowUID ShowPID ShowTID
        
        # If all columns are shown, return original line
        if {$ShowTimestamps && $ShowModule && $ShowUID && $ShowPID && $ShowTID} {
            return $line
        }
        
        # Remove timestamp if needed
        set processedLine $line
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
        
        # Apply column formatting if any columns are hidden
        if {!$ShowModule || !$ShowUID || !$ShowPID || !$ShowTID} {
            set processedLine [formatLogColumns $processedLine]
        }
        
        return $processedLine
    }
    
    # Fast tag processing
    proc getTagFast {loglevel} {
        global LogLevelTags LogLevels LastLogLevel CONST_DEFAULT_LOGLEVEL
        
        set index [lsearch $LogLevels $loglevel]
        if {$index == -1} {
            set index [lsearch $LogLevels $LastLogLevel]
            if {$index > -1} {
                set loglevel $LastLogLevel
            } else {
                set loglevel $CONST_DEFAULT_LOGLEVEL
                set index [lsearch $LogLevels $loglevel]
            }
        }
        set LastLogLevel $loglevel
        return [lindex $LogLevelTags $index]
    }
    
    # Smart line filtering
    proc shouldSkipLine {line} {
        # Skip empty lines
        if {[string trim $line] eq ""} {
            return 1
        }
        
        # Skip lines that are too short (likely corrupted)
        if {[string length $line] < 10} {
            return 1
        }
        
        return 0
    }
    
    # Process lines individually (fallback)
    proc processLinesIndividually {lines} {
        set processedLines {}
        foreach line $lines {
            set processedLine [processLineOptimized $line]
            if {$processedLine ne ""} {
                lappend processedLines $processedLine
            }
        }
        return $processedLines
    }
    
    # Update performance statistics
    proc updatePerformanceStats {lineCount processingTime} {
        variable State
        
        set State(performanceStats,linesPerSecond) [expr {$lineCount * 1000 / $processingTime}]
        set State(performanceStats,averageProcessingTime) [expr {$processingTime / $lineCount}]
        
        # Update memory usage
        set State(memoryUsage) [expr {[memory info] / 1024}]
        if {$State(memoryUsage) > $State(performanceStats,memoryPeak)} {
            set State(performanceStats,memoryPeak) $State(memoryUsage)
        }
    }
    
    # Get performance statistics
    proc getPerformanceStats {} {
        variable State
        return $State(performanceStats)
    }
    
    # Memory optimization
    proc optimizeMemory {} {
        variable State
        
        if {$State(memoryUsage) > 100000} {  # 100MB
            # Force garbage collection
            update
            after idle {update}
        }
    }
    
    # Async processing queue
    proc addToQueue {lines} {
        variable Config
        variable State
        
        if {!$Config(enableAsyncProcessing)} {
            return [processBatch $lines]
        }
        
        # Add to processing queue
        lappend State(processingQueue) $lines
        
        # Process queue if it's getting too large
        if {[llength $State(processingQueue)] > 10} {
            return [processQueue]
        }
        
        return {}
    }
    
    # Process the queue
    proc processQueue {} {
        variable State
        
        set allProcessedLines {}
        foreach lines $State(processingQueue) {
            set processedLines [processBatch $lines]
            lappend allProcessedLines {*}$processedLines
        }
        
        set State(processingQueue) {}
        return $allProcessedLines
    }
    
    # Optimized UI update
    proc updateUI {logview lines} {
        variable Config
        
        if {!$Config(enableBatching)} {
            return [updateUIIndividually $LogView $lines]
        }
        
        # Batch UI update
        $LogView config -state normal
        
        set batchText ""
        set batchTags {}
        
        foreach lineData $lines {
            set displayLine [lindex $lineData 0]
            set tag [lindex $lineData 1]
            
            append batchText "$displayLine\n"
            lappend batchTags $tag
        }
        
        # Single insert operation
        $LogView insert end $batchText $batchTags
        $LogView config -state disabled
        
        # Update status less frequently
        updateStatusOptimized
    }
    
    # Individual UI update (fallback)
    proc updateUIIndividually {logview lines} {
        $LogView config -state normal
        
        foreach lineData $lines {
            set displayLine [lindex $lineData 0]
            set tag [lindex $lineData 1]
            
            $LogView insert end "$displayLine\n" $tag
        }
        
        $LogView config -state disabled
        updateStatusOptimized
    }
    
    # Optimized status update
    proc updateStatusOptimized {} {
        global LineCount statusOne
        
        # Update line count
        $statusOne config -text $LineCount
        
        # Less frequent UI updates
        after idle {update idletasks}
    }
    
    # Performance monitoring
    proc startMonitoring {} {
        after 1000 [namespace current]::monitorPerformance
    }
    
    # Monitor performance
    proc monitorPerformance {} {
        variable State
        
        set stats [getPerformanceStats]
        puts "Performance: [dict get $stats linesPerSecond] lines/sec, [dict get $stats averageProcessingTime]ms/line"
        
        # Continue monitoring
        after 5000 [namespace current]::monitorPerformance
    }
    
    # Cleanup
    proc cleanup {} {
        variable State
        
        set State(pendingLines) {}
        set State(processingQueue) {}
        set State(memoryUsage) 0
    }
}

# Initialize performance optimizer
::LogCatch::Performance::init
