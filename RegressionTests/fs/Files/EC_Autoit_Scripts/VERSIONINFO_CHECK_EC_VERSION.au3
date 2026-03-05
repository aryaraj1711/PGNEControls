#include <File.au3>
#include <String.au3>
#include <Constants.au3>
 #RequireAdmin
 Opt("SendKeyDelay", 100)
 LogMessage("NT")
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $ECVersion_genc = StringStripWS((_StringBetween($hFileContent,"EasyConnect_Version_genc:",@CRLF))[0],$STR_STRIPALL )
Local $ECVersion_others = StringStripWS((_StringBetween($hFileContent,"EasyConnect_Version_others:",@CRLF))[0],$STR_STRIPALL )
Sleep(1000)
If WinWaitActive("Device Information","",10) Then
   If(False) Then; for genB device
	  Send("^c")
	  Local $parameter1= StringStripWS(ClipGet(),$STR_STRIPALL)
	  Sleep(300)
	  $iCmp1 = StringCompare($parameter1, $ECVersion_others)
	  if $iCmp1 == 0 Then
		 LogMessage("Pass")
	  Else
		 LogMessage("Fail")
	  EndIf
   Else
	  Send("{TAB 7}")
	  Send("^c")
	  Local $parameter1= StringStripWS(ClipGet(),$STR_STRIPALL)
	  $iCmp1 = StringCompare($parameter1,"EasyConnectVersion")
	  Send("{TAB}")
	  if $iCmp1 == 0 Then
		 Send("^c")
		 Local $parameter2= StringStripWS(ClipGet(),$STR_STRIPALL)
		 $iCmp2 = StringCompare($parameter2, $ECVersion_genc)
		 if $iCmp2 == 0 Then
			LogMessage("Pass")
		 EndIf
	  EndIf
   EndIf
Else
   LogMessage("Fail")
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"VERSIONINFO_CHECK_EC_VERSION:"&$Result&@CRLF)
EndFunc
