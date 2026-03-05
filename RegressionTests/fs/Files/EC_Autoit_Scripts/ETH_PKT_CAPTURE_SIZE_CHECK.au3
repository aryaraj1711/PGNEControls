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
	  if WinWait("Ethernet Packet Capture","Capture Size (In KB)",4) Then
		 ControlSetText("Ethernet Packet Capture", "Capture Size (In KB)","[CLASS:WindowsForms10.EDIT.app.0.2780b98_r9_ad1; INSTANCE:2]", "10")
		 Sleep(1000)
		 Send("{ENTER}")
		 if WinWait("Information","Successfully",3) Then
			sleep(1000)
			Send("{ENTER}")
			if WinWait("Ethernet Packet Capture","Capture Size (In KB)",3) Then
			   SplashTextOn("Info", "Please wait few seconds to log the data", 300, 100, -1, -1, $DLG_TEXTLEFT, "", 18)
			   sleep(30000);Time to capture the log to get 10 kb data in dump files.
			   SplashOff()
			   ControlClick("Ethernet Packet Capture", "", "Stop Capture") ;Stop capture
			   if WinWait("Information","Successfully",3) Then
				  Send("{ENTER}")
				  if WinWait("Ethernet Packet Capture","Capture Size (In KB)",3) Then
					 Send("{RIGHT}{ENTER}");Retrieve file
					 If WinWaitActive("Save Device Information","",2) Then
						Send($Save_Location)
						Send("{ENTER}")
						Sleep(500)
						If WinActive("Confirm Save As") Then
						   Send("{LEFT}")
						   Send("{ENTER}")
						EndIf
						if WinWait("Information","Successfully",3) Then
						   $file_eth = FileOpen($Save_Location, $FO_READ)
						   FileClose($file_eth)
						   Local $iFileCapSize =FileGetSize ($Save_Location)
						   if (10 >= $iFileCapSize/1000) Then
							  LogMessage("Pass")
						   EndIf
						EndIf
					 EndIf
					 Send("{ENTER}")
				  EndIf
			   Else
				  Send("{ENTER}")
			   EndIf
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
   FileWrite($File,"ETH_PKT_CAPTURE_SIZE_CHECK:"&$Result&@CRLF)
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