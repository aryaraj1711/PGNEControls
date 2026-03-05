#include <File.au3>
#include <Constants.au3>
#include <String.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
Sleep(5000)
LogMessage("NT")
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $EC_Device_IPAddress = StringStripWS((_StringBetween($hFileContent,"Device_IPAddress:",@CRLF))[0],$STR_STRIPALL )
Local $ping_n = StringStripWS((_StringBetween($hFileContent,"Ping_Retry:",@CRLF))[0],$STR_STRIPALL)
SplashTextOn("Info", "Please wait few seconds for restarting the gateway", 300, 100, -1, -1, $DLG_TEXTLEFT, "", 18)
For $j = 1 to $ping_n										;waiting for device to restart after timezone change
   Local $iPing = Ping($EC_Device_IPAddress, 500)
   If $iPing Then
	  LogMessage("Pass")
	  ExitLoop
   Else
	  $j = $j + 1
	  If $j = $ping_n Then
		LogMessage("Fail")
	  EndIf
   EndIf
Next
SplashOff()
Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"TIMESETTINGS_CHECK_DEVICE_RESTART:"&$Result&@CRLF)
EndFunc