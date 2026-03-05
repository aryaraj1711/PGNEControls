#include <File.au3>
#include <Constants.au3>

 #RequireAdmin
Opt("SendKeyDelay", 100)
Sleep(5000)
LogMessage("NT")
If WinWaitActive("Time Settings") Then
   ControlClick("Time Settings","","[CLASS:WindowsForms10.SysTabControl32.app.0.2780b98_r9_ad1; INSTANCE:1]")
   Send("{RIGHT}")
   Send("{TAB}"&"{DOWN 47}")
   ControlClick("Time Settings", "", "Set Time Zone")
   If(False) Then ; for genb device
	  If  WinWaitActive("Time Settings","Timezone set Successfully. The device will get restarted",20)  Then
		 LogMessage("Pass")
		 Send("{ENTER}")
	  Else
		 LogMessage("Fail")
		 Send("{ENTER}")
		 Send("!{F4}")
	  EndIf
   Else
	  if  WinWaitActive("Success","successfully",20)  Then
		 LogMessage("Pass")
	  Else
		 LogMessage("Fail")
	  EndIf
	  Send("{ENTER}")
   EndIf
Else
   LogMessage("Fail")
EndIf

 Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"TIMESETTINGS_SET_TIMEZONE:"&$Result&@CRLF)
EndFunc