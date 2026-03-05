#include <File.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
Sleep(2000)
LogMessage("Fail")
If WinActive("EasyConnect","SYNCConnect-M1") Then
   ControlClick("EasyConnect","","[CLASS:WindowsForms10.BUTTON.app.0.2780b98_r35_ad1; INSTANCE:1]")
   Sleep(1000)
   If WinWait("Details Required","",2) Then
		 ControlClick("Details Required","","[CLASS:WindowsForms10.EDIT.app.0.2780b98_r35_ad1; INSTANCE:2]")
		 Send("15")
		 ControlClick("Details Required","","[CLASS:WindowsForms10.EDIT.app.0.2780b98_r35_ad1; INSTANCE:1]")
		 Send("9")
		 ControlClick("Details Required","","[CLASS:WindowsForms10.BUTTON.app.0.2780b98_r35_ad1; INSTANCE:1]")
		 If WinWait("Error","Enter Ethernet ports value between",2) Then
			LogMessage("Pass")
		 EndIf
		 Send("{Enter}")
		 WinClose("Details Required")
	  LogMessage("Pass")
   EndIf
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"NETWORK_DNS:"&$Result&@CRLF)
EndFunc