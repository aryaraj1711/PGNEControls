#include <File.au3>
#include <String.au3>
#include <Constants.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
;Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
;Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $EC_ECC_FILE_Location = (_StringBetween($hFileContent,"ECC_File_Location:",@CRLF))[0]
Local $EC_ECC_FILE_NAME = GetFileName($EC_ECC_FILE_Location)
LogMessage("Fail")
Sleep(2000)
Send("{TAB 2}")
MsgBox($MB_OK,"ok","ok")
If WinActive("EasyConnect") Then
   For $j = 1 to 10
	  Send("{CTRLDOWN}{TAB}{CTRLUP}")
	  Sleep(500)
	  If WinWait("EasyConnect","Ethernet Ports:",2) Then
		 LogMessage("Pass")
	  ExitLoop
	  EndIf
   Next
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"NETWORK_DNS:"&$Result&@CRLF)
EndFunc
