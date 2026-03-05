#include <File.au3>
#include <String.au3>
#include <Constants.au3>
 #RequireAdmin
Opt("SendKeyDelay", 10) ;
LogMessage("NT")
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $EC_ECC_FILE_Location = (_StringBetween($hFileContent,"ECC_File_Location:",@CRLF))[0]
Local $EC_ECC_FILE_NAME = GetFileName($EC_ECC_FILE_Location)

Sleep(1000)
WinWaitActive("EasyConnect")
;Send("^o" )
Send("{CTRLDOWN}o{CTRLUP}")
WinWaitActive("Open File")
Sleep(500)
Send($EC_ECC_FILE_Location)
Sleep(500)
Send("{ENTER}")
WinWaitActive("EasyConnect - "&$EC_ECC_FILE_NAME)
  If WinActive("EasyConnect - "&$EC_ECC_FILE_NAME) Then
	    LogMessage("Pass") ; The CRLF at the end is a line break
		Send("{DOWN}")
		Else
        LogMessage("Fail")
	 EndIf
Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"OPEN_ECC_FILE:"&$Result&@CRLF)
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