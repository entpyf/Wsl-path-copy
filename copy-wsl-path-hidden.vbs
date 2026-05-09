' Author: Yufei
' Created: 2026-05-05
' Purpose: Convert a Windows Explorer path to a WSL Linux path and copy it without showing a console window.

Option Explicit

Dim inputPath, linuxPath

If WScript.Arguments.Count < 1 Then
    WScript.Quit 1
End If

inputPath = WScript.Arguments(0)
linuxPath = ConvertToWslPath(inputPath)

If WScript.Arguments.Count >= 2 Then
    If LCase(WScript.Arguments(1)) = "--print" Then
        WScript.Echo linuxPath
        WScript.Quit 0
    End If
End If

CopyTextToClipboard linuxPath

Function ConvertToWslPath(pathValue)
    Dim re, match, tailPath, driveLetter

    pathValue = TrimOuterQuotes(Trim(pathValue))

    Set re = New RegExp
    re.IgnoreCase = True
    re.Global = False

    re.Pattern = "^\\\\wsl(\.localhost|\$)\\([^\\]+)(\\.*)?$"
    If re.Test(pathValue) Then
        Set match = re.Execute(pathValue)(0)
        tailPath = match.SubMatches(2)

        If Len(tailPath) = 0 Then
            ConvertToWslPath = "/"
        Else
            ConvertToWslPath = Replace(tailPath, "\", "/")
        End If
        Exit Function
    End If

    re.Pattern = "^([A-Za-z]):\\?(.*)$"
    If re.Test(pathValue) Then
        Set match = re.Execute(pathValue)(0)
        driveLetter = LCase(match.SubMatches(0))
        tailPath = Replace(match.SubMatches(1), "\", "/")

        If Len(tailPath) = 0 Then
            ConvertToWslPath = "/mnt/" & driveLetter
        Else
            ConvertToWslPath = "/mnt/" & driveLetter & "/" & tailPath
        End If
        Exit Function
    End If

    ConvertToWslPath = pathValue
End Function

Function TrimOuterQuotes(value)
    If Len(value) >= 2 Then
        If Left(value, 1) = Chr(34) And Right(value, 1) = Chr(34) Then
            TrimOuterQuotes = Mid(value, 2, Len(value) - 2)
            Exit Function
        End If
    End If

    TrimOuterQuotes = value
End Function

Sub CopyTextToClipboard(textValue)
    Dim shell, clipProcess

    Set shell = CreateObject("WScript.Shell")
    Set clipProcess = shell.Exec("%SystemRoot%\System32\clip.exe")
    clipProcess.StdIn.Write textValue
    clipProcess.StdIn.Close

    Do While clipProcess.Status = 0
        WScript.Sleep 10
    Loop
End Sub
