#include <File.au3>
#include <String.au3>
#include <Constants.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
LogMessage("NT")
Sleep(5000)
If WinWaitActive("Time Settings") Then
   ControlClick("Time Settings", "", "Get")
   WinWaitActive("Time Settings","Current Gateway Sett")
   Sleep(300)
   Send("{TAB}{UP}{UP}{UP}")
   Send("{CTRLDOWN}c{CTRLUP}")
   Local $man_time_full= ClipGet()
   Local $man_time_part =StringSplit($man_time_full," )")
   Local $manual_time = StringSplit($man_time_part[5],":")
   if  ($manual_time[1] =14  And $manual_time[2] = 14)  Then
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
   FileWrite($File,"TIMESETTINGS_CHECK_TIME:"&$Result&@CRLF)
EndFunc