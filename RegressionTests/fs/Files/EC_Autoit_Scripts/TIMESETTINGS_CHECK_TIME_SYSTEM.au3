#include <File.au3>
#include <String.au3>
#include <Constants.au3>
#include <Date.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
LogMessage("NT")
Sleep(5000)
If WinWaitActive("Time Settings") Then
   ControlClick("Time Settings", "", "Get")
   WinWaitActive("Time Settings","Current Gateway Sett")
   Send("{TAB}")
   Sleep(500)
   Send("{CTRLDOWN}c{CTRLUP}")
   Local $sys_time_full= ClipGet()
   Local $org_time = _NowTime()
   ;to split up the time from script function

   Local  $org_time_part =StringSplit($org_time,":")
   ;to split up the get time from EC
   Local  $sys_time_part =StringSplit($sys_time_full," )")
   Local $system_time = StringSplit($sys_time_part[5],":")
   Local $system_time_1 = StringStripWS($system_time[1],$STR_STRIPLEADING + $STR_STRIPTRAILING)
   Local $system_time_2 = StringStripWS($system_time[2],$STR_STRIPLEADING + $STR_STRIPTRAILING)
   if  (($system_time_1 =$org_time_part[1])  And ($system_time_2 =$org_time_part[2]))  Then
	   LogMessage("Pass")
	Else
	   LogMessage("Fail")
	EndIf
   WinClose("Time Settings")
Else
	  LogMessage("Fail")
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"TIMESETTINGS_CHECK_TIME_SYSTEM:"&$Result&@CRLF)
EndFunc