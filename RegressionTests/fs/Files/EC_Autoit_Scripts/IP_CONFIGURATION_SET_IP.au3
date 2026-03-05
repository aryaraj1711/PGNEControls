#include <File.au3>
#include <String.au3>
#include <Constants.au3>
 #RequireAdmin
Opt("SendKeyDelay", 100)
Local $SettingsFile = _PathFull(@ScriptDir&"\Settings.txt")
Local $hFileOpen = FileOpen($SettingsFile, $FO_READ)
Local $hFileContent = FileRead($hFileOpen)
Local $EC_Device_IPAddress = (_StringBetween($hFileContent,"Device_IPAddress:",@CRLF))[0]
Local $ipn0 = StringStripWS((_StringBetween($hFileContent,"ipn0:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipn1 = StringStripWS((_StringBetween($hFileContent,"ipn1:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipn2 = StringStripWS((_StringBetween($hFileContent,"ipn2:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipn3 = StringStripWS((_StringBetween($hFileContent,"ipn3:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipeth1 = StringStripWS((_StringBetween($hFileContent,"ipeth1:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipeth2 = StringStripWS((_StringBetween($hFileContent,"ipeth2:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipeth3 = StringStripWS((_StringBetween($hFileContent,"ipeth3:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipeth4 = StringStripWS((_StringBetween($hFileContent,"ipeth4:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ipeth5 = StringStripWS((_StringBetween($hFileContent,"ipeth5:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $ping_n = StringStripWS((_StringBetween($hFileContent,"Ping_Retry:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
Local $new_ip = StringStripWS((_StringBetween($hFileContent,"Device_IPAddress_New:",@CRLF))[0],$STR_STRIPLEADING + $STR_STRIPTRAILING)
LogMessage("NT")
Sleep(2000)
If WinActive("Lan Settings") Then
   Send($ipn0 & $ipn1 & $ipn2 & $ipn3)
   Send("{TAB 3}")
   Send($ipn0 & $ipn1 & $ipeth2 &"{RIGHT}" & $ipn3)
   Send("{TAB 3}")
   Send($ipn0 & $ipn1 & $ipeth1 &"{RIGHT}" & $ipn3)
   Send("{TAB 3}")
   Send($ipn0 & $ipn1 & $ipeth3 &"{RIGHT}" & $ipn3)
   Send("{TAB 3}")
   Send($ipn0 & $ipn1 & $ipeth5 &"{RIGHT}" & $ipn3)
   Send("{TAB 3}")
   Send($ipn0 & $ipn1 & $ipeth4 &"{RIGHT}" & $ipn3)
   ControlClick("Lan Settings", "", "OK")
   If WinWaitActive("Lan Settings","The device will get restarted after setting the IP.Do you want to continue?",2) Then
	  Send("{ENTER}")
	  If WinWait("Lan Settings","",6) Then
		 Send("{ENTER}")
		 SplashTextOn("Info", "Please wait few seconds for restarting the gateway", 300, 100, -1, -1, $DLG_TEXTLEFT, "", 18)
		 Sleep(5000)
		 For $i = 1 to $ping_n
			Local $iPing = Ping($new_ip, 500)
			If $iPing Then
			   LogMessage("Pass")
			   ExitLoop
			Else
			   $i = $i + 1
			   If $i = $ping_n Then
				  LogMessage("Fail")
			   EndIf
	        EndIf
		 Next
		 SplashOff()
	  Else
		 Send("{ENTER}")
		 LogMessage("Fail")
		 If WinActive("Lan Settings") Then
			Send("!{F4}")
		 EndIf
	  EndIf
   Else
	  Send("{ENTER}")
	  LogMessage("Fail")
	  If WinActive("Lan Settings") Then
			Send("!{F4}")
	  EndIf
   EndIf
Else
   LogMessage("Fail")
EndIf

Func LogMessage($Result)
   $LogFile = _PathFull(@ScriptDir&"\test_log.txt")
   $File = FileOpen($LogFile,$FO_OVERWRITE)
   FileWrite($File,"IP_CONFIGURATION_SET_IP:"&$Result&@CRLF)
EndFunc
