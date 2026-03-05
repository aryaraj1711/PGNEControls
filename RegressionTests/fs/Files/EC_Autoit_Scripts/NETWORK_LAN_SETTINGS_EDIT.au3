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
Local $ECPassword = StringStripWS((_StringBetween($hFileContent,"Password:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
LogMessage("Fail")
Sleep(2000)
If WinActive("EasyConnect - "&$EC_ECC_FILE_NAME) Then
   MsgBox($MB_OK,"","hi")
   ControlClick("EasyConnect - "&$EC_ECC_FILE_NAME, "", "Edit Lan Settings")
   Sleep(500)
   if WinActive("Password Required for Admin") Then
	   Sleep(500)
	   Send($ECPassword)
	   Send("{TAB 3}" & "{SPACE}" & "{ENTER}")
	EndIf
	If WinWait("EasyConnect - "&$EC_ECC_FILE_NAME,"Edit Lan Settings",3) Then
	   Sleep(1000)
	  winclose("Lan Settings")
	  LogMessage("Pass")
	EndIf
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"NETWORK_LAN_SETTINGS_EDIT:"&$Result&@CRLF)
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