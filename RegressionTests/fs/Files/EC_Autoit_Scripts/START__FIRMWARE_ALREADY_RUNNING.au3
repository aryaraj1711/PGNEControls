#include <File.au3>
#include <Constants.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
Sleep(5000)
LogMessage("NT")
Send("{ALT }+S")
Send("{DOWN 7}")
Send("{ENTER}")
sleep(500)
If WinWaitActive("Start","",10) Then
   Send("{ENTER}")
   Sleep(200)
   if  WinWaitActive("Error","already running",20)  Then
	  LogMessage("Pass")
   Else
	  LogMessage("Fail")
   EndIf
   Send("{ENTER}")
   WinClose("Start")
Else
   LogMessage("Fail")
EndIf

 Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"START__FIRMWARE_ALREADY_RUNNING:"&$Result&@CRLF)
EndFunc