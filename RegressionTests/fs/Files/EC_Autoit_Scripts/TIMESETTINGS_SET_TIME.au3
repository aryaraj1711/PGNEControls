#include <File.au3>
#include <String.au3>
#include <Constants.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
LogMessage("NT")
Sleep(5000)
If WinWaitActive("Time Settings") Then
   ControlClick("Time Settings","","[CLASS:WindowsForms10.SysTabControl32.app.0.2780b98_r9_ad1; INSTANCE:1]")
   Send("{LEFT}")
   Send("{TAB}"&"{DOWN}")
   $isvisible1=ControlCommand('Time Settings', '', 'Manual Settings', 'IsVisible', '')
   $isvisible2=ControlCommand('Time Settings', '', 'Use System Settings', 'IsVisible', '')
   if $isvisible1 And $isvisible2  Then
	  Send("{RIGHT}{RIGHT}{RIGHT}{RIGHT}14{RIGHT}14{RIGHT}00")
	  ControlClick("Time Settings", "", "Set Time")
	  If(False) Then ; for genb device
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
Else
	  LogMessage("Fail")
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"TIMESETTINGS_SET_TIME:"&$Result&@CRLF)
EndFunc