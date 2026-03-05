#include <File.au3>
#include <String.au3>
#include <Constants.au3>
 #RequireAdmin
 Opt("SendKeyDelay", 100)
 LogMessage("NT")
 Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $Device_Generation_genc = StringStripWS((_StringBetween($hFileContent,"DEVICE_GENERATION_GENC:",@CRLF))[0],$STR_STRIPALL)
Local $Device_Generation_others = StringStripWS((_StringBetween($hFileContent,"DEVICE_GENERATION_OTHERS:",@CRLF))[0],$STR_STRIPALL)
Sleep(1000)
If WinWaitActive("Device Information","",5) Then
   Sleep(100)
   Send("{TAB}")
   Send("{DOWN 16}")
   Send("^c")
   Local $parameter1= StringStripWS(ClipGet(),$STR_STRIPALL)
   $iCmp1 = StringCompare($parameter1,"DeviceGeneration")
   if $iCmp1 == 0 Then
	  Send("{RIGHT}")
	  Local $parameter2= StringStripWS(ClipGet(),$STR_STRIPALL)
	  $iCmp2 = StringCompare($parameter2, $Device_Generation_genc)
	  if $iCmp1 == 0 Then
		 LogMessage("Pass")
	  Else
		 LogMessage("Fail")
	  EndIf
   EndIf
Else
   LogMessage("Fail")
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"VERSIONINFO_CHECK_DEVICE_GENERATION:"&$Result&@CRLF)
EndFunc