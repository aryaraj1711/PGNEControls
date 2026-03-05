#include <File.au3>
#include <String.au3>
#include <Constants.au3>
 #RequireAdmin
 Opt("SendKeyDelay", 100)
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $EC_Device_IPAddress = (_StringBetween($hFileContent,"Device_IPAddress:",@CRLF))[0]
Local $ECPassword = StringStripWS((_StringBetween($hFileContent,"Password:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
LogMessage("NT")
Sleep(2000)
Send("{ALT }+S")
Send("{TAB 2}" & "{ENTER}")
Sleep(500)
if WinActive("Password Required for Admin") Then
    Sleep(500)
    Send($ECPassword)
    Send("{TAB 3}" & "{SPACE}" & "{ENTER}")
EndIf
Sleep(500)
If WinActive("Restart") Then
   Send("{TAB 4}")
   Send($EC_Device_IPAddress)
   Send("{ENTER}")
   Sleep(5000)
   Local $iPing = Ping($EC_Device_IPAddress,500)
   If $iPing Then
	  LogMessage("Fail")
   Else
	  LogMessage("Pass")
   EndIf

   SplashTextOn("Info", "Please wait 20 seconds for restarting the gateway", 300, 100, -1, -1, $DLG_TEXTLEFT, "", 18)
   Sleep(20000)
   SplashOff()

   If WinActive("Error") Then
	  Send("{ENTER}")
	  Send("{TAB}")
	  Send("{ENTER}")
	  LogMessage("Fail")
   EndIf
   If WinActive("Success","Device is about to restart") Then
	  Send("{ENTER}")
   EndIf
   Sleep(5000)
Else
   LogMessage("Fail")
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"RESTART:"&$Result&@CRLF)
EndFunc