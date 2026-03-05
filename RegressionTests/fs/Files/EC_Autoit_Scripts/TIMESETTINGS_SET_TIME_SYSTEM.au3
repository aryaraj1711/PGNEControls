#include <File.au3>
#include <String.au3>
#include <Constants.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
LogMessage("NT")
Sleep(5000)
If WinWaitActive("Time Settings") Then
   ControlClick("Time Settings", "", "Use System Settings")
   ControlClick("Time Settings", "", "Set Time")
   If(False) Then ;ffor genb device
	  if  WinWaitActive("Time","Time set Successfully.",20)  Then
		 LogMessage("Pass")
	  Else
		 LogMessage("Fail")
	  EndIf
   Else
	  if  WinWaitActive("Success","successfully",20)  Then
		 LogMessage("Pass")
	  Else
		 LogMessage("Fail")
	  EndIf
   EndIf
   Send("{ENTER}")
Else
	  LogMessage("Fail")
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"TIMESETTINGS_SET_TIME_SYSTEM:"&$Result&@CRLF)
EndFunc