#include <File.au3>
#include <String.au3>
#include <Constants.au3>
#RequireAdmin
LogMessage("NT")
Sleep(2000)
if WinActive("Ethernet Packet Capture","Capture Size (In KB)") Then
   ControlClick("Ethernet Packet Capture", "", "Connect")
   Sleep(1500)
   $isvisible=ControlCommand('Ethernet Packet Capture', '', 'Start Capture', 'IsVisible', '')
   if ($isvisible==1) Then
	  LogMessage("Pass")
   EndIf
   if WinWaitActive("Error","",5) Then
	  Send("{ENTER}")
   EndIf
   If WinWaitActive("Ethernet Packet Capture","",1) Then
	  WinClose("Ethernet Packet Capture")
   EndIf
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"ETH_PKT_CONNECT:"&$Result&@CRLF)
EndFunc
