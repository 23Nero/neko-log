' LogCatch Launcher for Windows
' Auto-detect Wish from msys-git or Tcl/Tk installation and launch application
' This script runs silently without showing console window

Option Explicit

Dim objShell, objFSO, objWMI
Dim scriptPath, projectRoot, srcDir, wishPath
Dim searchPaths, path, found
Dim errorMsg

Set objShell = CreateObject("WScript.Shell")
Set objFSO = CreateObject("Scripting.FileSystemObject")

' Get project root directory
scriptPath = objFSO.GetParentFolderName(WScript.ScriptFullName)
projectRoot = objFSO.GetParentFolderName(objFSO.GetParentFolderName(scriptPath))
srcDir = objFSO.BuildPath(projectRoot, "src")

' Search paths for wish.exe (prioritize msys-git, then ActiveTcl)
searchPaths = Array( _
    "C:\Program Files\Git\usr\bin\wish.exe", _
    "C:\Program Files (x86)\Git\usr\bin\wish.exe", _
    "C:\msysgit\usr\bin\wish.exe", _
    "C:\Program Files\Git\mingw64\bin\wish.exe", _
    "C:\Tcl\bin\wish.exe", _
    "C:\ActiveTcl\bin\wish.exe", _
    "C:\Program Files\Tcl\bin\wish.exe", _
    "C:\Program Files (x86)\Tcl\bin\wish.exe" _
)

' Try to find wish in PATH first
On Error Resume Next
wishPath = objShell.Exec("where wish.exe").StdOut.ReadLine()
On Error GoTo 0

If wishPath <> "" And objFSO.FileExists(wishPath) Then
    found = True
Else
    ' Search in predefined paths
    found = False
    For Each path In searchPaths
        If objFSO.FileExists(path) Then
            wishPath = path
            found = True
            Exit For
        End If
    Next
End If

' Check if wish.exe was found
If Not found Or wishPath = "" Then
    errorMsg = "ERROR: Wish.exe not found!" & vbCrLf & vbCrLf & _
               "LogCatch requires Tcl/Tk (wish.exe)." & vbCrLf & vbCrLf & _
               "Please install one of the following:" & vbCrLf & _
               "  1. Git for Windows (recommended)" & vbCrLf & _
               "     Download: https://git-scm.com/download/win" & vbCrLf & _
               "  2. ActiveTcl" & vbCrLf & _
               "     Download: https://www.activestate.com/products/tcl/" & vbCrLf & vbCrLf & _
               "After installation, restart this script."
    
    MsgBox errorMsg, vbCritical, "LogCatch - Missing Dependencies"
    WScript.Quit 1
End If

' Check if src directory exists
If Not objFSO.FolderExists(srcDir) Then
    MsgBox "ERROR: Source directory not found!" & vbCrLf & _
           "Expected: " & srcDir, vbCritical, "LogCatch - Error"
    WScript.Quit 1
End If

' Build command to launch LogCatch
Dim mainTcl, cmd
mainTcl = objFSO.BuildPath(srcDir, "main.tcl")

If Not objFSO.FileExists(mainTcl) Then
    MsgBox "ERROR: main.tcl not found!" & vbCrLf & _
           "Expected: " & mainTcl, vbCritical, "LogCatch - Error"
    WScript.Quit 1
End If

' Launch LogCatch silently (window will appear from wish)
cmd = """" & wishPath & """ """ & mainTcl & """ --dir """ & projectRoot & """"

' Run in background (vbHide = 0 means show the Tk window, hide the console)
objShell.Run cmd, 0, False

' Clean up
Set objShell = Nothing
Set objFSO = Nothing

