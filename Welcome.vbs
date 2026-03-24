'---------------------------------------------------------------
' Windows Welcome Message - Main Script
' Reads settings from config.ini and speaks a welcome greeting.
' Place in shell:startup or run via Task Scheduler.
'---------------------------------------------------------------
On Error Resume Next

' Get script directory for config file path
Dim fso, scriptDir, configPath
Set fso = CreateObject("Scripting.FileSystemObject")
scriptDir = fso.GetParentFolderName(WScript.ScriptFullName)
configPath = scriptDir & "\config.ini"

' Defaults
Dim name, voiceName, rate, volume, messages()
ReDim messages(0)
name = ""
voiceName = ""
rate = 0
volume = 100
messages(0) = "Welcome! Have a great day!"

' Read config file
If fso.FileExists(configPath) Then
    Dim file, line, key, value
    Set file = fso.OpenTextFile(configPath, 1)
    Dim msgList
    msgList = ""
    Do While Not file.AtEndOfStream
        line = Trim(file.ReadLine)
        If InStr(line, "=") > 0 And Left(line, 1) <> "#" Then
            key = Trim(Left(line, InStr(line, "=") - 1))
            value = Trim(Mid(line, InStr(line, "=") + 1))
            Select Case LCase(key)
                Case "name"
                    name = value
                Case "voice"
                    voiceName = value
                Case "rate"
                    rate = CInt(value)
                Case "volume"
                    volume = CInt(value)
                Case "message"
                    If msgList = "" Then
                        msgList = value
                    Else
                        msgList = msgList & "|" & value
                    End If
            End Select
        End If
    Loop
    file.Close

    ' Parse messages
    If msgList <> "" Then
        Dim parts
        parts = Split(msgList, "|")
        ReDim messages(UBound(parts))
        Dim j
        For j = 0 To UBound(parts)
            messages(j) = parts(j)
        Next
    End If
End If

' If no name configured, detect from Windows username
If name = "" Then
    Dim shell
    Set shell = CreateObject("WScript.Shell")
    Dim rawUser
    rawUser = shell.ExpandEnvironmentStrings("%USERNAME%")
    If InStr(rawUser, ".") > 0 Then
        name = Split(rawUser, ".")(0)
    Else
        name = rawUser
    End If
    ' Capitalize first letter
    If Len(name) > 0 Then
        name = UCase(Left(name, 1)) & Mid(name, 2)
    End If
End If

' Build time-aware greeting
Dim currentHour, greeting, dayName
currentHour = Hour(Now)
If currentHour < 12 Then
    greeting = "Good morning"
ElseIf currentHour < 17 Then
    greeting = "Good afternoon"
Else
    greeting = "Good evening"
End If

' Get day of week name
dayName = WeekdayName(Weekday(Now))

' Filter messages by day-specific tags, then pick randomly
Dim eligible(), eligibleCount
eligibleCount = 0
ReDim eligible(UBound(messages))

Dim m
For Each m In messages
    Dim tag, tagEnd, msgBody
    If Left(m, 1) = "[" Then
        tagEnd = InStr(m, "]")
        If tagEnd > 0 Then
            tag = LCase(Mid(m, 2, tagEnd - 2))
            msgBody = Trim(Mid(m, tagEnd + 1))
            ' Check if today matches the tag
            If tag = LCase(dayName) Or tag = LCase(Left(dayName, 3)) Then
                eligible(eligibleCount) = msgBody
                eligibleCount = eligibleCount + 1
            End If
        Else
            eligible(eligibleCount) = m
            eligibleCount = eligibleCount + 1
        End If
    Else
        eligible(eligibleCount) = m
        eligibleCount = eligibleCount + 1
    End If
Next

' If no day-specific messages matched, use all non-tagged messages
If eligibleCount = 0 Then
    For Each m In messages
        If Left(m, 1) <> "[" Then
            eligible(eligibleCount) = m
            eligibleCount = eligibleCount + 1
        End If
    Next
End If

' If still nothing, use a default
If eligibleCount = 0 Then
    eligibleCount = 1
    eligible(0) = "Welcome, {name}!"
End If

' Pick a random message
Randomize
Dim idx
idx = Int(eligibleCount * Rnd)
Dim finalMessage
finalMessage = eligible(idx)

' Replace all placeholders
finalMessage = Replace(finalMessage, "{name}", name)
finalMessage = Replace(finalMessage, "{greeting}", greeting)
finalMessage = Replace(finalMessage, "{day}", dayName)

' Create speech object
Dim speech
Set speech = CreateObject("SAPI.SpVoice")

' Set voice if specified
If voiceName <> "" Then
    Dim voices, v, i
    Set voices = speech.GetVoices
    For i = 0 To voices.Count - 1
        Set v = voices.Item(i)
        If InStr(1, v.GetDescription, voiceName, 1) > 0 Then
            Set speech.Voice = v
            Exit For
        End If
    Next
End If

' Set rate and volume
speech.Rate = rate
speech.Volume = volume

' Speak!
speech.Speak finalMessage

If Err.Number <> 0 Then
    MsgBox "Welcome Message Error: " & Err.Description, vbCritical, "Error"
End If
