#include <File.au3>
#include <String.au3>
#include <Constants.au3>
 #RequireAdmin
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $EC_Device_IPAddress = (_StringBetween($hFileContent,"Device_IPAddress:",@CRLF))[0]
Local $ECPassword = StringStripWS((_StringBetween($hFileContent,"Password:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $EC_ECC_FILE_Location = (_StringBetween($hFileContent,"ECC_File_Location:",@CRLF))[0]
Local $EC_ECC_FILE_NAME = GetFileName($EC_ECC_FILE_Location)
LogMessage("NT")
Sleep(2000)
If WinActive("EasyConnect - "&$EC_ECC_FILE_NAME) Then
   Send("{ALT }+S")
   Send ("{TAB 4}"&"{ENTER}")
   if WinWaitActive("Password Required for Admin","",2) Then
		 Sleep(500)
		 Send($ECPassword)
		 Send("{TAB 3}" & "{SPACE}" & "{ENTER}")
   EndIf
   if WinWait("Lan Settings","IP Address",3) Then
	  sleep(2000)
	  Send("{ENTER}")
	  If WinWaitActive("Lan Settings","",3) Then
		 LogMessage("Pass")
	  Else
		 LogMessage("Fail")
	  EndIf
   Else
	  LogMessage("Fail")
	  Send("{ENTER}")
	  if WinWait("Lan Settings","IP Address",2) Then
		 Send("!{F4}")
	  EndIf
   EndIf
Else
   LogMessage("Fail")
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"IP_CONFIGURATION_OPEN_WINDOW:"&$Result&@CRLF)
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