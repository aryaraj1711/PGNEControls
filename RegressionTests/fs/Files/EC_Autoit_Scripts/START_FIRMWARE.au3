#include <File.au3>
#include <Constants.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
Sleep(5000)
LogMessage("NT")
Sleep(100)
Send("{ALT }+S")
Send("{DOWN 7}")
Send("{ENTER}")
If WinWaitActive("Start","",10) Then
   Send("{ENTER}")
   Sleep(200)
   If(False) Then ; for genB device
	   if  WinWaitActive("Start","Firmware starts successfully",20)  Then
		 LogMessage("Pass")
		 Send("{ENTER}")
	  Else
		 Send("{ENTER}")
		 Send("!{F4}")
		 LogMessage("Fail")
	  EndIf
   Else
	  if  WinWaitActive("Success","starts successfully",20)  Then
		 LogMessage("Pass")
		 Send("{ENTER}")
	  Else
		 Send("{ENTER}")
		 WinClose("Stop")
	  EndIf
   EndIf
Else
   LogMessage("Fail")
EndIf

 Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"START_FIRMWARE:"&$Result&@CRLF)
EndFunc