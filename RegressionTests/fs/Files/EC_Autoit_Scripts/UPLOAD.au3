#include <File.au3>
#include <String.au3>
#include <Constants.au3>
#RequireAdmin
LogMessage("NT")
Sleep(5000)
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $EC_Device_IPAddress = (_StringBetween($hFileContent,"Device_IPAddress:",@CRLF))[0]
Sleep(2000)
Send("{ALT }+S")
Send("{TAB}" & "{ENTER}")
If WinWaitActive("Upload") Then
   Send("{TAB}")
   Send($EC_Device_IPAddress)
   Send("{TAB 3}")
   Send("{ENTER}")
   if WinWaitActive("Error","", 20) Then ;/Couldnt find the Settings.xml/webconfig.xml file message is displaying
	  LogMessage("Fail")
   Else
	  LogMessage("Pass")
   EndIf
   Send("{ENTER}")
Else
		LogMessage("Fail")
EndIf

Sleep(500)


Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"UPLOAD:"&$Result&@CRLF)
EndFunc