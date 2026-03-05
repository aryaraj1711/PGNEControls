#include <Constants.au3>
#include <File.au3>
LogMessage("NT")
If FileExists(@ScriptDir&"\Settings.txt") Then
   Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
   Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
    If $hFileOpen == -1 Then
        LogMessage("Fail")
		Return False
	EndIf
	 LogMessage("Pass")
Else
   LogMessage("Fail")
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"CHECK_TESTCASE_SETTINGS_FILE:"&$Result&@CRLF)
EndFunc
