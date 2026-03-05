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
Local $ipn0 = StringStripWS((_StringBetween($hFileContent,"ipn0:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipn1 = StringStripWS((_StringBetween($hFileContent,"ipn1:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipn2 = StringStripWS((_StringBetween($hFileContent,"ipn2:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipn3 = StringStripWS((_StringBetween($hFileContent,"ipn3:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipeth1 = StringStripWS((_StringBetween($hFileContent,"ipeth1:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipeth2 = StringStripWS((_StringBetween($hFileContent,"ipeth2:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipeth3 = StringStripWS((_StringBetween($hFileContent,"ipeth3:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipeth4 = StringStripWS((_StringBetween($hFileContent,"ipeth4:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipeth5 = StringStripWS((_StringBetween($hFileContent,"ipeth5:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
LogMessage("Fail")
Sleep(2000)
If WinActive("EasyConnect - "&$EC_ECC_FILE_NAME) Then
   Send("{RIGHT}{DOWN}{DOWN}{RIGHT}{DOWN}")
   Send(1000)
   Send("{TAB}{TAB}")
   ControlClick("EasyConnect - "&$EC_ECC_FILE_NAME, "", "Get Lan Settings")
   If WinWait("Lan Settings","",3) Then
	  Send("{ENTER}")
	  Sleep(2000)
	  If WinWait("EasyConnect - "&$EC_ECC_FILE_NAME,"",3) Then
		 Sleep(300)
		 Send("{TAB}{TAB}")
		 Send("{CTRLDOWN}c{CTRLUP}")
		 Local $N0= ClipGet()
		 $N0_1 = StringSplit($N0,"	")
		 Sleep(300)
		  ;second row
		 Send("{DOWN}{CTRLDOWN}c{CTRLUP}")
		 Local $N1= ClipGet()
		 $N1_1 = StringSplit($N1,"	")
		 Sleep(300)
		 ;third row
		 Send("{DOWN}{CTRLDOWN}c{CTRLUP}")
		 Local $N2= ClipGet()
		 $N2_1 = StringSplit($N2,"	")
		 Sleep(300)
		 ;Forth row
		 Send("{DOWN}{CTRLDOWN}c{CTRLUP}")
		 Local $N3= ClipGet()
		 $N3_1 = StringSplit($N3,"	")
		 Sleep(300)
		 ;fifth row
		 Send("{DOWN}{CTRLDOWN}c{CTRLUP}")
		 Local $N4= ClipGet()
		 $N4_1 = StringSplit($N4,"	")
		 Sleep(300)
		 ;sixth row
		 Send("{DOWN}{CTRLDOWN}c{CTRLUP}")
		 Local $N5= ClipGet()
		 $N5_1 = StringSplit($N5,"	")
		 Sleep(1000)
		 ;MsgBox($MB_OK,"",StringStripWS($N0_1[2],$STR_STRIPALL)&"..."&StringStripWS(($ipn0 & "." & $ipn1 & "." & $ipn2 & "." & $ipn3),$STR_STRIPALL ))
		 ;MsgBox($MB_OK,"",StringStripWS($N1_1[2],$STR_STRIPALL)&"..."&StringStripWS(($ipn0 & "." & $ipn1 & "." & $ipeth1 & "." & $ipn3),$STR_STRIPALL ))
		 ;MsgBox($MB_OK,"",StringStripWS($N2_1[2],$STR_STRIPALL)&"..."&StringStripWS(($ipn0 & "." & $ipn1 & "." & $ipeth2 & "." & $ipn3),$STR_STRIPALL ))
		 ;MsgBox($MB_OK,"",StringStripWS($N3_1[2],$STR_STRIPALL)&"..."&StringStripWS(($ipn0 & "." & $ipn1 & "." & $ipeth3 & "." & $ipn3),$STR_STRIPALL ))
		 ;MsgBox($MB_OK,"",StringStripWS($N4_1[2],$STR_STRIPALL)&"..."&StringStripWS(($ipn0 & "." & $ipn1 & "." & $ipeth4 & "." & $ipn3),$STR_STRIPALL ))
		 ;MsgBox($MB_OK,"",StringStripWS($N5_1[2],$STR_STRIPALL)&"..."&StringStripWS(($ipn0 & "." & $ipn1 & "." & $ipeth5 & "." & $ipn3),$STR_STRIPALL ))
		 If (StringStripWS($N0_1[2],$STR_STRIPALL) = StringStripWS(($ipn0 & "." & $ipn1 & "." & $ipn2 & "." & $ipn3),$STR_STRIPALL )) And (StringStripWS($N1_1[2],$STR_STRIPALL) = StringStripWS(($ipn0 & "." & $ipn1 & "." & $ipeth1 & "." & $ipn3),$STR_STRIPALL )) And (StringStripWS($N2_1[2],$STR_STRIPALL) = StringStripWS(($ipn0 & "." & $ipn1 & "." & $ipeth2 & "." & $ipn3),$STR_STRIPALL )) And (StringStripWS($N3_1[2],$STR_STRIPALL) = StringStripWS(($ipn0 & "." & $ipn1 & "." & $ipeth3 & "." & $ipn3),$STR_STRIPALL )) And (StringStripWS($N4_1[2],$STR_STRIPALL) = StringStripWS(($ipn0 & "." & $ipn1 & "." & $ipeth4 & "." & $ipn3),$STR_STRIPALL )) And (StringStripWS($N5_1[2],$STR_STRIPALL) = StringStripWS(($ipn0 & "." & $ipn1 & "." & $ipeth5 & "." & $ipn3),$STR_STRIPALL )) Then
			LogMessage("Pass")
		 EndIf
	  EndIf
   EndIf
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"NETWORK_LAN_SETTINGS_GET:"&$Result&@CRLF)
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