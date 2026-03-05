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
Local $ping_n = StringStripWS((_StringBetween($hFileContent,"Ping_Retry:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $new_ip = StringStripWS((_StringBetween($hFileContent,"Device_IPAddress_New:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
LogMessage("NT")
;Sleep(5000)
If WinActive("EasyConnect - "&$EC_ECC_FILE_NAME) Then
   Sleep(1000)
   Send("{ALT}+S")
   Send("{ENTER}");To open download window
   WinWaitActive("Download (Send) To Device")
   if   WinActive("Download (Send) To Device")  Then
	  Send("{TAB 2}")
	  Send($EC_Device_IPAddress)
	  Send("{TAB}" & "{SPACE}" & "{ENTER}")
	  If(False) Then
		 if WinWaitActive("Warning","",5) Then
			Send("{ENTER}")
		 EndIf
		 if WinWaitActive("Information","",5) Then
			Send("{ENTER}")
		 EndIf
		 if WinWaitActive("Error","",5) Then
			Send("{ENTER}")
		 EndIf
		 if WinWaitActive("Password Required for Admin","",5) Then
			Sleep(500)
			Send($ECPassword)
			Send("{TAB 3}" & "{SPACE}" & "{ENTER}")
		 EndIf
		 if   WinWaitActive("Information","successfully applied.",30)  Then
			LogMessage("Pass")
			Send("{ENTER}")
		 EndIf
		 Send("{ENTER}")
	  Else
		 WinWaitNotActive("Download (Send) To Device")
		 if WinActive("Apply Configuration","Successfully downloaded") Then
			Send("{ENTER}")
			WinWaitClose("Apply Configuration","Successfully downloaded")
			if WinActive("Password Required for Admin","") Then
			   Sleep(500)
			   Send($ECPassword)
			   Send("{TAB 3}" & "{SPACE}" & "{ENTER}")
			   WinWaitClose("Password Required for Admin","")
			EndIf
			WinWaitNotActive("Download (Send) To Device")
			if WinActive("Information","successfully applied") Then
			   LogMessage("Pass")
			   Send("{ENTER}")
			ElseIf WinActive("Information","Please reboot the system") Then
			   LogMessage("Pass")
			   Send("{ENTER}")
			EndIf
            ;if WinActive("Information","Please reboot the system") Then
			  ; LogMessage("Pass")
			 ;  Send("{ENTER}")
			;EndIf
		 EndIf
	  EndIf
   Else
	  LogMessage("Fail")
   EndIf
   Sleep(500)
Else
   LogMessage("Fail")
EndIf
Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"DOWNLOAD:"&$Result&@CRLF)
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