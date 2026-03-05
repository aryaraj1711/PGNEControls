#include <File.au3>
#include <Constants.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
Sleep(2000)
LogMessage("NT")
Send("{ALT }+S")
Send("{DOWN 8}")
Send("{ENTER}")
sleep(500)
If WinWaitActive("Stop","",5) Then
   Send("{ENTER}")
   Sleep(200)
   if  WinWaitActive("Error","already stopped",20) Then
	  LogMessage("Pass")
   Else
	  LogMessage("Fail")
   EndIf
   Send("{ENTER}")
   WinClose("Stop")
Else
   LogMessage("Fail")
EndIf

 Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"STOP_ALREADY_STOPPED_FIRMWARE:"&$Result&@CRLF)
EndFunc