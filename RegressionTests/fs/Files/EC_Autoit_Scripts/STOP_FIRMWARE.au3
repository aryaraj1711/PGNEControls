#include <File.au3>
#include <Constants.au3>
#include <String.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $ECPassword = StringStripWS((_StringBetween($hFileContent,"Password:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Sleep(2000)
LogMessage("NT")
Send("{ALT }+S")
Send("{DOWN 8}")
Send("{ENTER}")
sleep(500)
if WinActive("Password Required for Admin") Then
    Sleep(500)
    Send($ECPassword)
    Send("{TAB 3}" & "{SPACE}" & "{ENTER}")
EndIf
If WinWaitActive("Stop","",5) Then
   Send("{ENTER}")
   Sleep(200)
   If(False) Then ; for genB device
	  if  WinWaitActive("Stop","Firmware Successfully stopped",20)  Then
		 LogMessage("Pass")
	  ElseIf WinActive("Error") Then
		 Send("{ENTER}")
		 Sleep(500)
		 Send("{TAB 2}")
		 LogMessage("Fail")
	  EndIf
	  Send("{ENTER}")
   Else
	  if  WinWaitActive("Success","Firmware Successfully stopped",20)  Then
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
   FileWrite($File,"STOP_FIRMWARE:"&$Result&@CRLF)
EndFunc