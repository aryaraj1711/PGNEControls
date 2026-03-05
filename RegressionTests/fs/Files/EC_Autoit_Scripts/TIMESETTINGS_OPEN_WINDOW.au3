 #include <File.au3>
 #RequireAdmin
Opt("SendKeyDelay", 100)
Sleep(5000)
LogMessage("NT")
Send("!s" & "t")
If WinWaitActive("Time Settings") Then
   LogMessage("Pass")
Else
   LogMessage("Fail")
EndIf

 Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"TIMESETTINGS_OPEN_WINDOW:"&$Result&@CRLF)
EndFunc