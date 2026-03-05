#include <File.au3>
#include <String.au3>
#include <Constants.au3>
#RequireAdmin
Opt("SendKeyDelay", 100) ;
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $EC_ECC_FILE_Location = (_StringBetween($hFileContent,"ECC_File_Location:",@CRLF))[0]
Local $EC_ECC_FILE_NAME = GetFileName($EC_ECC_FILE_Location)
Local $Save_Location = StringStripWS((_StringBetween($hFileContent,"Location_to_save_packet_capture:",@CRLF))[0],$STR_STRIPALL)
LogMessage("Fail")
Sleep(2000)
If WinActive("EasyConnect - "&$EC_ECC_FILE_NAME) Then
   Send("{ALTDOWN}d{ALTUP}e")
   if WinWaitActive("Ethernet Packet Capture","Capture Size (In KB)",10) Then
	  ControlClick("Ethernet Packet Capture", "", "Connect")
	  Sleep(1500)
	  $isvisible=ControlCommand('Ethernet Packet Capture', '', 'Start Capture', 'IsVisible', '')
	  if ($isvisible==1) Then
		 Send("{ENTER}")
		 if WinWait("Information","Successfully",3) Then
			sleep(1000)
			Send("{ENTER}")
			SplashTextOn("Info", "Please wait for 60 seconds to log the data", 300, 100, -1, -1, $DLG_TEXTLEFT, "", 18)
			sleep(65000)
			SplashOff()
			if WinWait("Ethernet Packet Capture","Capture Size (In KB)",3) Then
			   Send("{TAB}{TAB}{TAB}{TAB}{TAB}{TAB}{ENTER}")
			   Sleep(1500)
			   if WinWait("Save Device Information") Then
				  Send($Save_Location)
				  Send("{ENTER}")
				  Sleep(500)
				  If WinActive("Confirm Save As") Then
					 Send("{LEFT}")
					 Send("{ENTER}")
				  EndIf
				  LogMessage("Pass")
			   EndIf
			   Send("{ENTER}")
			   sleep(1000)
			EndIf
		 Else
			Send("{ENTER}")
			sleep(1000)
		 EndIf
	  EndIf
	  WinClose ( "Ethernet Packet Capture" )
   EndIf
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"ETH_PKT_RETRIEVE_FILE:"&$Result&@CRLF)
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