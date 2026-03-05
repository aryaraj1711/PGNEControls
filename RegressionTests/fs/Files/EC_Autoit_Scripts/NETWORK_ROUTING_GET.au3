#include <File.au3>
#include <String.au3>
#include <Constants.au3>
#RequireAdmin
Opt("SendKeyDelay", 100)
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $EC_ECC_FILE_Location = (_StringBetween($hFileContent,"ECC_File_Location:",@CRLF))[0]
Local $EC_ECC_FILE_NAME = GetFileName($EC_ECC_FILE_Location)
LogMessage("Fail")
Sleep(2000)
If WinActive("EasyConnect - "&$EC_ECC_FILE_NAME,"Get Routing Configuration") Then
   ControlClick("EasyConnect - "&$EC_ECC_FILE_NAME, "", "Get Routing Configuration")
   If WinWait("Get Rounting Configuration","",3)Then
	  Send("{ENTER}")
	  If WinWait("Success","Successfully",3) Then
		 LogMessage("Pass")
	  EndIf
	  Send("{ENTER}")
	  WinClose("Get Rounting Configuration")
   EndIf
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"NETWORK_ROUTING_GET:"&$Result&@CRLF)
EndFunc

Func GetFileName($sFilePath)
    Local $aFolders = ""
    Local $FileName = ""
    Local $iArrayFoldersSize = 0

    If (Not IsString($sFilePath)) Then
        Return SetError(1, 0, -1)
    EndIf

    $aFolders = StringSplit($sFilePath, "\")
    $iArrayFoldersSize = UBound($aFolders)
    $FileName = $aFolders[($iArrayFoldersSize - 1)]
    Return $FileName
EndFunc