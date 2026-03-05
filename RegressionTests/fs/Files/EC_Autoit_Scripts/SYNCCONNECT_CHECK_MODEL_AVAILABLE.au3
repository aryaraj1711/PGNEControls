#include <File.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
Sleep(2000)
LogMessage("Fail")
If WinActive("EasyConnect") Then
   Send("{DOWN}")
   If WinActive("EasyConnect","SYNC") Then
	  ControlClick("EasyConnect","","SYNC")
	  Sleep(1000)
	  If WinWait("EasyConnect","SYNCConnect : Edge Gateway Software",2) Then
		ControlClick("EasyConnect","","SYNCConnect : Edge Gateway Software")
		Sleep(500)
		If WinWait("EasyConnect","SYNCConnect-M1",2) Then
			ControlClick("EasyConnect","","SYNCConnect-M1")
			LogMessage("Pass")
		 EndIf
	  EndIf
   EndIf

EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"SYNCCONNECT_CHECK_MODEL_AVAILABLE:"&$Result&@CRLF)
EndFunc