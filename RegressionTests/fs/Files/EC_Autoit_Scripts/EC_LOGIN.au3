#include <File.au3>
#include <String.au3>
#include <Constants.au3>
 #RequireAdmin
Opt("SendKeyDelay", 10) ;
LogMessage("NT")
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $ECLocation = _StringBetween($hFileContent,"Program_Location:",@CRLF)
Run($ECLocation[0])
If WinWaitActive("EasyConnect") Then
   Local $ECUsername = StringStripWS((_StringBetween($hFileContent,"UserName:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
   Local $ECPassword = StringStripWS((_StringBetween($hFileContent,"Password:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
   Sleep(900)
   Send($ECUsername)
   Send("{TAB}")
   Sleep(500)
   Send($ECPassword)
   Send("{ENTER}")
   If WinWaitActive("EasyConnect") Then
	    LogMessage("Pass")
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
   FileWrite($File,"EC_LOGIN:"&$Result&@CRLF)
EndFunc