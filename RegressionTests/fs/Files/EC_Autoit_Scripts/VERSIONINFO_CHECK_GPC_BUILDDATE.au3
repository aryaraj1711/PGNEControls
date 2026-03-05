#include <File.au3>
#include <String.au3>
#include <Constants.au3>
 #RequireAdmin
 Opt("SendKeyDelay", 100)
 LogMessage("NT")
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $GPC_Buid_Date_Genc = StringStripWS((_StringBetween($hFileContent,"GPC_BUILD_DATE_GENC:",@CRLF))[0],$STR_STRIPALL)
Local $GPC_Buid_Date_others = StringStripWS((_StringBetween($hFileContent,"GPC_BUILD_DATE_OTHERS:",@CRLF))[0],$STR_STRIPALL)
Sleep(1000)
If WinWaitActive("Device Information","",20) Then
   If(False) Then ; for genB devices
	  Sleep(100)
	  Send("{DOWN 7}")
	  Send("^c")
	  Local $parameter1= StringStripWS(ClipGet(),$STR_STRIPALL)
	  Sleep(300)
	  $iCmp1 = StringCompare($parameter1, $GPC_Buid_Date_others)
	  if $iCmp1 == 0 Then
		 LogMessage("Pass")
	  Else
		 LogMessage("Fail")
	  EndIf
   Else
	  Send("{TAB}")
	  Send("^c")
	  Local $parameter1= StringStripWS(ClipGet(),$STR_STRIPALL)
	  $iCmp1 = StringCompare($parameter1,"GPCBuilddate")
	  Send("{TAB}")
	  if $iCmp1 == 0 Then
		 Send("^c")
		 Local $parameter2= StringStripWS(ClipGet(),$STR_STRIPALL)
		 $iCmp2 = StringCompare($parameter2, $GPC_Buid_Date_Genc)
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
   FileWrite($File,"VERSIONINFO_CHECK_GPC_BUILDDATE:"&$Result&@CRLF)
EndFunc