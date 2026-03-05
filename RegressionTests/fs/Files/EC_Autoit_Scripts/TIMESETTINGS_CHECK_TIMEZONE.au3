#include <File.au3>
#include <String.au3>
#include <Constants.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
LogMessage("NT")
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $EC_TIMEZONE = StringStripWS((_StringBetween($hFileContent,"TIMEZONE:",@CRLF))[0],$STR_STRIPALL)
Sleep(5000)
If WinWaitActive("Time Settings") Then
   ControlClick("Time Settings", "", "Get")
   WinWaitActive("Time Settings")
   Sleep(4000)
   Send("{TAB}"&"{DOWN 2}")
   Sleep(200)
   Send("^c")
   Sleep(200)
   Local $parameter= StringStripWS(ClipGet(),$STR_STRIPALL )
   Sleep(300)
   $iCmp = StringCompare($parameter, $EC_TIMEZONE)
   if $iCmp == 0 Then
	  LogMessage("Pass")
   Else
	  LogMessage("Fail")
   EndIf

Else
   LogMessage("Fail")
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"TIMESETTINGS_CHECK_TIMEZONE:"&$Result&@CRLF)
EndFunc