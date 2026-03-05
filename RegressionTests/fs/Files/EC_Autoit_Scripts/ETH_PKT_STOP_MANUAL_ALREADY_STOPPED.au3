#include <File.au3>
#include <String.au3>
#include <Constants.au3>
#RequireAdmin
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $EC_ECC_FILE_Location = (_StringBetween($hFileContent,"ECC_File_Location:",@CRLF))[0]
Local $EC_ECC_FILE_NAME = GetFileName($EC_ECC_FILE_Location)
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
			if WinWait("Ethernet Packet Capture","Capture Size (In KB)",3) Then
			   sleep(1000)
			   ControlClick("Ethernet Packet Capture", "", "Stop Capture")
			   if WinWait("Information","Successfully",3) Then
				 Send("{ENTER}")
				 if WinWait("Ethernet Packet Capture","Capture Size (In KB)",3) Then
					 ControlClick("Ethernet Packet Capture", "", "Stop Capture")
					 if WinWait ("Information","already stopped",3) Then
						LogMessage("Pass")
					 EndIf
					 Send("{ENTER}")
				 EndIf
			   Else
				  Send("{ENTER}")
				  sleep(1000)
			   EndIf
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
   FileWrite($File,"ETH_PKT_STOP_MANUAL_ALREADY_STOPPED:"&$Result&@CRLF)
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