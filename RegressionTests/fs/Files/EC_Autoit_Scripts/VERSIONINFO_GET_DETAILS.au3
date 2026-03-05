#include <File.au3>
#include <String.au3>
#include <Constants.au3>
 #RequireAdmin
 Opt("SendKeyDelay", 100)
LogMessage("NT")
Sleep(3000)
Send("{ALT }+S")
Send("{V}")
Sleep(500)
If WinWaitActive("Device Information","",10) Then
   ControlClick("Device Information", "", "OK")
   Sleep(2000)
   If WinWaitActive("Device Information","",10) Then
	  LogMessage("Pass")
   Else
	  LogMessage("Fail")
   EndIf
Else
   LogMessage("Fail")
EndIf


Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"VERSIONINFO_GET_DETAILS:"&$Result&@CRLF)
EndFunc