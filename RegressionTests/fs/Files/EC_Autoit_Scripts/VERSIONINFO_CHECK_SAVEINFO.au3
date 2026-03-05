#include <File.au3>
#include <String.au3>
#include <Constants.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
LogMessage("NT")
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $Save_Location = StringStripWS((_StringBetween($hFileContent,"Location_to_save_version_info:",@CRLF))[0],$STR_STRIPALL)
Sleep(1000)
WinWaitActive("Device Information","")
ControlClick("Device Information", "", "Save")
If WinWaitActive("Save Device Information","Namespace Tree Contr") Then
  Send($Save_Location)
  Send("{ENTER}")
  Sleep(500)
  If WinActive("Confirm Save As") Then
	  Send("{LEFT}")
	 Send("{ENTER}")
	 LogMessage("Pass")
  EndIf

  If WinWaitActive("Device Information","") Then
	 LogMessage("Pass")
  EndIf
ControlClick("Device Information", "", "OK")
Else
  LogMessage("Fail")
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"VERSIONINFO_CHECK_SAVEINFO:"&$Result&@CRLF)
EndFunc