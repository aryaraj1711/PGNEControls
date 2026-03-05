#include <Constants.au3>
#include <File.au3>
#include <String.au3>
#include <Array.au3>
LogMessage("NT")
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
If $hFileOpen == -1 Then
        LogMessage("Fail")
		Return False
	 EndIf
	  Local $hFileContent = FileRead($hFileOpen)
	  Local $ECLocation = _StringBetween($hFileContent,"Program_Location:",@CRLF)
	  if(FileExists($ECLocation[0])) Then
		 LogMessage("Pass")
	  Else
		 MsgBox($MB_SYSTEMMODAL, "",$ECLocation[0])
		 LogMessage("Fail")
	  EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"CHECK_EC_IN_PC:"&$Result&@CRLF)
EndFunc
