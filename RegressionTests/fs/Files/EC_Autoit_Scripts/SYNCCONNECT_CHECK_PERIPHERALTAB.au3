#include <File.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
Opt("WinDetectHiddenText", 1);
Sleep(2000)
LogMessage("Fail")
If WinActive("EasyConnect") Then
  Send("{UP}")
   Sleep(1000)
   If WinWait("EasyConnect","Peripherals",2) Then
	  LogMessage("Pass")
   EndIf
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"SYNCCONNECT_CHECK_PERIPHERALTAB:"&$Result&@CRLF)
EndFunc