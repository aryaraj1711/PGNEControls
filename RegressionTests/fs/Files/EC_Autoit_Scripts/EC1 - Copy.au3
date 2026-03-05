#include <Constants.au3>
#include <File.au3>



; Prompt the user to run the script - use a Yes/No prompt with the flag parameter set at 4 (see the help file for more details)
Local $iAnswer = MsgBox(BitOR($MB_YESNO, $MB_SYSTEMMODAL), "AutoIt Example", "This script will run EasyConnect Testing with DCCP")

; Check the user's answer to the prompt (see the help file for MsgBox return values)
; If "No" was clicked (7) then exit the script
If $iAnswer = 7 Then
	MsgBox($MB_SYSTEMMODAL, "AutoIt", "OK.  Bye!")
	Exit
EndIf
 #RequireAdmin
;Variable list
;------------------------------------------------
;Existing IP

Global $ip = "192.168.100.43"
$ip0="192"
$ip1 ="168"
$ip2="100"
$ip3="43"    ;Existing IP
;New IP
$ipn0="192"
$ipn1 ="168"
$ipn2="100"
$ipn3="43"    ;New IP
$ipeth1="1"     ;eth1 network address
$ipeth2="2"		;eth2 network address
$ipeth3="3"		;eth3 network address
$ipeth4="4"		;eth4 network address
$ipeth5="5"		;eth5 network address
$old_ip= $ip0&"."&$ip1&"."&$ip2&"."&$ip3
$new_ip= $ipn0&"."&$ipn1&"."&$ipn2&"."&$ipn3
$Str1 = "EasyConnect version Name 	6.2.1"
$Str2 = "DCCP version Name 	3.6.1 "
$Str3 = "GPC version Name 	3.6.1"
$Str4 = "Build Date 	16 May 2018 21:51:40"
$Str6 = "Device Generation	GEN_A"
$Str5 = "Configuration is successfully applied."
$n = 400

$program_location="C:\Program Files (x86)\Kalkitech\EasyConnect\EasyConnect.exe"
$file_location = "E:\EC_AUTO\test.ecc"
$GPC_location ="E:\EC_AUTO\files\gpc"
$DCCP_location = "E:\EC_AUTO\files\dccp"
$file = FileOpen("F:\EasyConnect\EasyConnect_Testing\RobotTesting\test_log.txt", $FO_APPEND)
;-----------------------------------------------------
;End Variable list
Opt("SendKeyDelay", 100) ;

; Run EasyConnect
;MsgBox($Str2, & $Str2 )
;MsgBox("", $Str2, & $Str2)
;Test case 1

Func EC_open()
;MsgBox($MB_SYSTEMMODAL, "EC_open() fn called", "OK.  Bye!")
Run( $program_location )

 FileWrite($file, "   Test case 1 "& @CRLF)
   FileWrite($file, "------------------- "& @CRLF)
  If WinWaitActive("EasyConnect") Then
	    FileWrite($file, "EasyConnect Login screen success - PASSED"& @CRLF) ; The CRLF at the end is a line break
		Else
        FileWrite($file,"EasyConnect Login screen - FAILED " & @CRLF)
		EndIf

;Add code to jump to the next test case if it fails

;test case for invalid user name and valid password
Sleep(900)
Send("user")
Send("{TAB}")
Sleep(500)
Send("kalki123")

Send("{ENTER}")

FileWrite($file, "   Test case 2_1 "& @CRLF)
   FileWrite($file, "------------------- "& @CRLF)
   If WinWaitActive("Error","") Then
	    FileWrite($file, "invalid user name and valid password- PASSED"& @CRLF)
		Send("{ENTER}")
		Else
        FileWrite($file,"invalid user name and valid password - FAILED " & @CRLF)
	 EndIf

;test case for valid user name and invalid password
Sleep(900)
Send("Admin")
Send("{TAB}")
Sleep(500)
Send("kalki")

Send("{ENTER}")

FileWrite($file, "   Test case 2_2 "& @CRLF)
   FileWrite($file, "------------------- "& @CRLF)
   If WinWaitActive("Error","") Then
	    FileWrite($file, "invalid user name and valid password- PASSED"& @CRLF)
		Send("{ENTER}")
		Else
        FileWrite($file,"invalid user name and valid password - FAILED " & @CRLF)
	 EndIf




;test case for valid user name and valid password
Sleep(900)
Send("Admin")
Send("{TAB}")
Sleep(500)
Send("kalki123")

Send("{ENTER}")
WinWaitActive("EasyConnect")
Sleep(1000)

  FileWrite($file, "   Test case 2 "& @CRLF)
   FileWrite($file, "------------------- "& @CRLF)
   If WinWaitActive("EasyConnect") Then
	    FileWrite($file, "EasyConnect open success - PASSED"& @CRLF) ; The CRLF at the end is a line break
		Else
        FileWrite($file,"EasyConnect open failed - FAILED " & @CRLF)
	 EndIf
;Add code to jump to the next test case if it fails

EndFunc
Sleep(500)

;Test case 3
;ECC file open
Func ECC_open()
Sleep(1000)
WinWaitActive("EasyConnect")
Send("^o" )
WinWaitActive("Open File")
Sleep(500)
Send($file_location)
Sleep(500)
Send("{ENTER}")
WinWaitActive("EasyConnect - test.ecc")

  FileWrite($file, "   Test case 3 "& @CRLF)
   FileWrite($file, "------------------- "& @CRLF)
  If WinActive("EasyConnect - test.ecc") Then
	    FileWrite($file, "ecc file open success - PASSED"& @CRLF) ; The CRLF at the end is a line break
		Else
        FileWrite($file,"ecc open failed - FAILED " & @CRLF)
	 EndIf
;;Add code to jump to the next test case if it fails

EndFunc
;Test case 4
;Configuration download

;Send("{DOWN}")
Func download()
Send("{DOWN}")
Send("{ALT }+S")
Send("{ENTER}");To open download window
FileWrite($file, "   Test case 4 "& @CRLF)
FileWrite($file, "------------------- "& @CRLF)
if   WinWaitActive("Download","")  Then
	 FileWrite($file, "Download window is displayed - PASSED"& @CRLF) ;
	 	  Else
        FileWrite($file,"Download window displayed- FAILED " & @error & @CRLF)
    EndIf

;Add code to jump to the next test case if it fails



Send("{TAB 2}")
Send($ip0 & $ip1 & $ip2 & $ip3)
Send("{TAB}" & "{SPACE}" & "{ENTER}")

;Test case 5
;Warning message with Apply configuration prompt

FileWrite($file, "   Test case 5 "& @CRLF)
FileWrite($file, "------------------- "& @CRLF)
if WinWaitActive("Warning") Then

   FileWrite($file, "Warning message with Apply configuration prompt message window displayed - PASSED"& @CRLF) ;
		 Send("{ENTER}") ;ok to warning message and Apply configuration
	 	  Else
        FileWrite($file,"Warning message with Apply configuration prompt message window displayed- FAILED " & @error & @CRLF)
		;Add code to jump to the next test case if it fails
    EndIf


;Test case 6
;Information with DB delete option


FileWrite($file, "   Test case 6 "& @CRLF)
FileWrite($file, "------------------- "& @CRLF)

if WinWaitActive("Information") Then

FileWrite($file, "Information with DB delete option message is displayed - PASSED"& @CRLF) ;
		 Send("{ENTER}") ;ok to Information window
	 	  Else
        FileWrite($file,"Information with DB delete option message is displayed displayed- FAILED " & @error & @CRLF)
		;Add code to jump to the next test case if it fails
    EndIf


;Test case 7
;Password Required for Admin for Apply configuration


   FileWrite($file, "   Test case 7 "& @CRLF)
FileWrite($file, "------------------- "& @CRLF)

if WinWaitActive("Password Required for Admin") Then
  FileWrite($file, "Password Required for Admin window displayed for Apply the configuration- PASSED"& @CRLF) ;
		 	 	  Else
        FileWrite($file,"Password Required for Admin window displayed for Apply the configuration- FAILED " & @error & @CRLF)
		;Add code to jump to the next test case if it fails
    EndIf


Sleep(500)
Send("kalki123")

Send("{TAB 3}" & "{SPACE}" & "{ENTER}") ;Enabling to save the password

;Test case 8
;Configuration is successfully applied message

FileWrite($file, "   Test case 8 "& @CRLF)
FileWrite($file, "------------------- "& @CRLF)
if   WinWaitActive("Information","Configuration is successfully applied.",800)  Then
	 FileWrite($file, "Configuration download and apply is success - PASSED"& @CRLF)
	 Send("{ENTER}")
	  Else
        FileWrite($file,"Configuration download and apply is Failed - FAILED " & @error & @CRLF)
		;Add code to jump to the next test case if it fails
    EndIf
Send("{ENTER}")
EndFunc



;Test case 9
;Configuration upload window
Func upload()
Send("{ALT }+S")
Send("{TAB}" & "{ENTER}")
FileWrite($file, "   Test case 9 "& @CRLF)
   FileWrite($file, "------------------- "& @CRLF)

If WinWaitActive("Upload") Then
    FileWrite($file, "Upload window is displayed - PASSED"& @CRLF) ; The CRLF at the end is a line break
		Else
        FileWrite($file,"Upload window is displayed - FAILED " & @CRLF)
		;Else part to do for failed case
	 EndIf

;Test case 10
;Configuration upload warning message Settings.xml/webconfig.xml

Send("{TAB}")
Send($ip0 & $ip1 & $ip2 & $ip3)
Send("{TAB 3}")
;Send("{TAB 3}"&"{DOWN}")
;MouseClick($MOUSE_CLICK_LEFT, 635, 452, 1)
Send("{ENTER}")

FileWrite($file, "   Test case 10 "& @CRLF)
   FileWrite($file, "------------------- "& @CRLF)

if WinWaitActive("Information") Then ;/Couldnt find the Settings.xml/webconfig.xml file message is displaying

   FileWrite($file, "Warning message reagrding Settings.xml/webconfig.xml file is displayed - PASSED"& @CRLF) ; The CRLF at the end is a line break
		Else
        FileWrite($file,"Warning message reagrding Settings.xml/webconfig.xml file is displayed - FAILED " & @CRLF)
		;Else part to do for failed case
	EndIf


 ;Test case 11
;Configuration upload success

Send("{ENTER}")
WinWaitActive("EasyConnect - test.ecc")
 FileWrite($file, "   Test case 11 "& @CRLF)
   FileWrite($file, "------------------- "& @CRLF)
  If WinActive("EasyConnect - test.ecc") Then
	    FileWrite($file, "configuration upload success - PASSED"& @CRLF) ; The CRLF at the end is a line break
		Else
        FileWrite($file,"configuration upload failed - FAILED " & @CRLF)
		;Else part to do for failed case
	EndIf
 EndFunc


;Test case 12
;Device restart window is displayed

Func restart_TC()
Send("{ALT }+S")
Send("{TAB 2}" & "{ENTER}")
FileWrite($file, "   Test case 12 "& @CRLF)
   FileWrite($file, "------------------- "& @CRLF)
If WinWaitActive("Restart") Then
   FileWrite($file, "Restart window is displayed - PASSED"& @CRLF) ; The CRLF at the end is a line break
		Else
        FileWrite($file,"Restart window is displayed - FAILED " & @CRLF)
		;Else part to do for failed case
	EndIf

;Test case 13
;Device restart
Send("{TAB 4}")
Send($ip0 & $ip1 & $ip2 & $ip3)
Send("{ENTER}")
Sleep(1000)
FileWrite($file, "   Test case 13 "& @CRLF)
   FileWrite($file, "------------------- "& @CRLF)

If WinWaitActive("Restart") Then
   FileWrite($file, "Device is about to restart message is displayed - PASSED"& @CRLF) ; The CRLF at the end is a line break
   Send("{ENTER}")
		Else
        FileWrite($file,"Device is about to restart message is displayed - FAILED " & @CRLF)
		;Else part to do for failed case
	EndIf

;Test case 14
;Device restart verify by ping command

 FileWrite($file, "   Test case 14 "& @CRLF)
   FileWrite($file, "------------------- "& @CRLF)
  If WinWaitActive("EasyConnect - test.ecc") Then
	    FileWrite($file, "Device restart command issued successfully from easyconnect - PASSED"& @CRLF) ; The CRLF at the end is a line break
		Sleep(2000)
		Local $iPing = Ping($old_ip, 500)
		If $iPing Then
			 FileWrite($file, "Device not restarted - PASSED"& @CRLF)
		Else
			  FileWrite($file, "Device restarted - FAILED" & @CRLF)
			  ;Else part to do for failed case
		EndIf
	Else
        FileWrite($file,"Device restart command from easyconnect failed - FAILED" & @CRLF)
		;Else part to do for failed case
	EndIf
Send("{ENTER}")
EndFunc



Func ping_TC()
  WinWaitActive("EasyConnect - test.ecc")
  Sleep(500); wait for restart to take effect
  SplashTextOn("Info", "Gateway is restarting.Please wait...", 300, 100, -1, -1, $DLG_TEXTLEFT, "", 18)
	global $status  = "false"
For $i = 1 to $n
	Local $iPing = Ping($ip, 500)

	If $iPing Then
	   $status  = "true"
		SplashOff()
		ExitLoop
	Else
		$i = $i + 1
	EndIf
Next
return($status)
EndFunc




Func getlan()

WinWaitActive("EasyConnect - test.ecc")
ControlClick("EasyConnect - test.ecc", "", "Get Lan Settings")
;WinWait("Lan Settings","IP Address")
 FileWrite($file, "   Test case 16 "& @CRLF)
   FileWrite($file, "------------------- "& @CRLF)
if WinWait("Lan Settings","IP Address") Then

   FileWrite($file, "Lan settings window is displayed - PASSED"& @CRLF) ; The CRLF at the end is a line break
	  Else
        FileWrite($file,"Lan settings window is not displayed -  FAILED"& @error & @CRLF)
		;Else part to do for failed case
	 EndIf
    Send("{ENTER}")
  EndFunc



;Sleep(2000)
;Test case 16
;Test case to verify the Lansettings window

Func IP_set()
Send("{ALT }+S")
Send ("{TAB 4}"&"{ENTER}")
FileWrite($file, "   Test case 16 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
if WinWait("Lan Settings","IP Address") Then
   sleep(2000)

   FileWrite($file, "Lan settings window 1 is displayed - PASSED"& @CRLF) ; The CRLF at the end is a line break
	  Else
        FileWrite($file,"Lan settings window 1 is not displayed -  FAILED"& @error & @CRLF)
		;Else part to do for failed case
	 EndIf
;Send($ip0 & $ip1 & $ip2 & $ip3)
Send("{ENTER}")

;Test case 17
;Test case to verify the Lansettings window2

FileWrite($file, "   Test case 17 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
If WinWaitActive("Lan Settings") Then
   FileWrite($file, "Lan settings window 2 is displayed - PASSED"& @CRLF) ; The CRLF at the end is a line break
	  Else
        FileWrite($file,"Lan settings window 2 is not displayed -  FAILED"& @error & @CRLF)
		;Else part to do for failed case
	 EndIf

;Test case 18
;Test case to enter the IP1 IP2 IP3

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
Send("{TAB 5}")
Send("{ENTER}")

FileWrite($file, "   Test case 18 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
If WinWaitActive("Lan Settings") Then
   FileWrite($file, "Device will get restarted message is displayed - PASSED"& @CRLF) ; The CRLF at the end is a line break
	  Else
        FileWrite($file,"Device will get restarted message is displayed -  FAILED"& @error & @CRLF)
		;Else part to do for failed case
	 EndIf



Send("{ENTER}")

;Test case 19
;Device IP set command issued successfully from easyconnect
WinWaitActive("Lan Settings")
If WinActive("Lan Settings") Then
	    FileWrite($file, "   Test case 19 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
	    FileWrite($file, "Device IP set command issued successfully from easyconnect - PASSED"& @CRLF) ; The CRLF at the end is a line break
		Sleep(2000)
;Test Case 7
;IP change in device
		 For $i = 1 to $n
	       Local $iPing = Ping($new_ip, 500)
	        If $iPing Then
			 FileWrite($file, "   Test case 20 "& @CRLF)
             FileWrite($file, "------------------- "& @CRLF)
		    FileWrite($file, "Device IP changed successfully from easyconnect - PASSED"& @CRLF)
	    	ExitLoop
		    Else
		    $i = $i + 1
			    If $i = $n Then
					FileWrite($file, "   Test case 20 "& @CRLF)
                    FileWrite($file, "------------------- "& @CRLF)
		        FileWrite($file, "Device IP is not changed - FAILED"& @CRLF)
	            EndIf
	        EndIf
	    Next
	   Else
	FileWrite($file, "Device IP set command issue failed from easyconnect - FAILED"& @CRLF)
	FileWrite($file, "   Test case 20 "& @CRLF)
                    FileWrite($file, "------------------- "& @CRLF)
		        FileWrite($file, "Device IP is not changed - FAILED"& @CRLF)
	EndIf
	Send("{ENTER}")
 EndFunc




;//******************************************GPC Update*******************************//
;//****************************************************************************************//

;GPC and DCCP update
Func fw_GPC_update()

;Test case 21
;Software update window is displayed

Send("{ALT }+S")

Send("{TAB 6}"&"{ENTER}")
FileWrite($file, "   Test case 21 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
If WinWaitActive("Software Update","Update Package") Then
    FileWrite($file, "Software Update window is displayed - PASSED"& @CRLF)
	  Else
        FileWrite($file,"Software Update window is displayed -  FAILED"& @error & @CRLF)
		;Else part to do for failed case
	 EndIf

;Test case 22
;Select firmware tree window

Send("{TAB 3}"&"{ENTER}")

FileWrite($file, "   Test case 22 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)

If WinWaitActive("Select Firmware","Namespace Tree Contr") Then
   FileWrite($file, "Select firmware option available is displayed - PASSED"& @CRLF)
	  Else
        FileWrite($file,"Select firmware option available is displayed -  FAILED"& @error & @CRLF)
		;Else part to do for failed case
	 EndIf
Send($GPC_location)
Send("{ENTER}")

;Test case 23
;GPC file can be selected from the tree window

FileWrite($file, "   Test case 23 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)

If WinWaitActive("Software Update","Update Package") Then
   FileWrite($file, "GPC file can be selected from the tree window - PASSED"& @CRLF)
	  Else
        FileWrite($file,"GPC file can be selected from the tree window -  FAILED"& @error & @CRLF)
		;Else part to do for failed case
	 EndIf


;Test case 24
;GPC Checkbox

;Send("{TAB}{TAB}{SPACE}") ;T0 check the GPC checkbox

$IsSelected = ControlClick("Software Update", "GPC","[CLASS:WindowsForms10.BUTTON.app.0.2780b98_r9_ad1; INSTANCE:3]");T0 check the GPC checkbox
FileWrite($file, "   Test case 24 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
If  $IsSelected  Then
   FileWrite($file, "GPC Checkbox is available for selection - PASSED"& @CRLF)
	  Else
        FileWrite($file,"GPC Checkbox is available for selection -  FAILED"& @error & @CRLF)
		;Else part to do for failed case
	 EndIf

;Test case 25
;After selecting checkbox selecting OK button,verify the warning message

;Send("{SHIFTDOWN}{TAB}{TAB}{TAB}{TAB}{SHIFTUP}{ENTER}")
ControlClick("Software Update", "", "OK") ;To  Select OK button after selection of GPC

FileWrite($file, "   Test case 25 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
If WinWaitActive("Software Update","This will update the") Then
   FileWrite($file, "Update the firmware warning message is displayed - PASSED"& @CRLF)
	  Else
        FileWrite($file,"Update the firmware warning message is displayed -  FAILED"& @error & @CRLF)
		;Else part to do for failed case
	 EndIf

;Test case 26
;Succesfully updated the message is displayed


Send("{ENTER}")


  FileWrite($file, "   Test case 26 "& @CRLF)
   FileWrite($file, "------------------- "& @CRLF)
	if   WinWaitActive("Software Update","Successfully Updated",100)  Then     ; timeout in seconds, here it is 2 seconds
	 FileWrite($file, "GPC Update success - PASSED"& @CRLF) ; The CRLF at the end is a line break
	 Send("{ENTER}")
	  Else
        FileWrite($file,"An error occurred with GPC Update - FAILED" & @error & @CRLF)
	    Send("!{F4}")
    EndIf
;Send("{ENTER}")
Sleep(300)
EndFunc

;//*****************************************************************************************//
;//****************************************************************************************//

;//******************************************DCCP Update*******************************//
;//****************************************************************************************//

Func fw_DCCP_update()

Send("{ALT }+S")
Send("{TAB 6}"&"{ENTER}")

;Test case 27
;Software update window is displayed

FileWrite($file, "   Test case 27 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
If WinWaitActive("Software Update","Update Package") Then
    FileWrite($file, "Software Update window is displayed - PASSED"& @CRLF)
	  Else
        FileWrite($file,"Software Update window is displayed -  FAILED"& @error & @CRLF)
		;Else part to do for failed case
	 EndIf
;Test case 28
;Select firmware tree window

Send("{TAB 4}"&"{ENTER}")
FileWrite($file, "   Test case 28 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)

If WinWaitActive("Select Firmware","Namespace Tree Contr") Then
   FileWrite($file, "Select firmware option available is displayed - PASSED"& @CRLF)
	  Else
        FileWrite($file,"Select firmware option available is displayed -  FAILED"& @error & @CRLF)
		;Else part to do for failed case
	 EndIf


Send($DCCP_location)
Send("{ENTER}")

;Test case 29
;DCCP file can be selected from the tree window

FileWrite($file, "   Test case 29 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)

If WinWaitActive("Software Update","Update Package") Then
   FileWrite($file, "DCCP file can be selected from the tree window - PASSED"& @CRLF)
	  Else
        FileWrite($file,"DCCP file can be selected from the tree window -  FAILED"& @error & @CRLF)
		;Else part to do for failed case
	 EndIf


;Test case 30
;DCCP Checkbox

;Send("{TAB}{TAB}{SPACE}") ;T0 check the GPC checkbox

$IsSelected = ControlClick("Software Update", "DCCP","[CLASS:WindowsForms10.BUTTON.app.0.2780b98_r9_ad1; INSTANCE:5]]");T0 check the DCCP checkbox
FileWrite($file, "   Test case 30 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
If  $IsSelected  Then
   FileWrite($file, "DCCP Checkbox is available for selection - PASSED"& @CRLF)
	  Else
        FileWrite($file,"DCCP Checkbox is available for selection -  FAILED"& @error & @CRLF)
		;Else part to do for failed case
	 EndIf

;Test case 31
;After selecting checkbox selecting OK button,verify the warning message

;Send("{SHIFTDOWN}{TAB}{TAB}{TAB}{TAB}{SHIFTUP}{ENTER}")
ControlClick("Software Update", "", "OK") ;To  Select OK button after selection of DCCP

FileWrite($file, "   Test case 31 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
If WinWaitActive("Software Update","This will update the") Then
   FileWrite($file, "Update the firmware warning message is displayed - PASSED"& @CRLF)
	  Else
        FileWrite($file,"Update the firmware warning message is displayed -  FAILED"& @error & @CRLF)
		;Else part to do for failed case
	 EndIf

Send("{ENTER}")

;Test case 32
;Succesfully updated the message is displayed

  FileWrite($file, "   Test case 32 "& @CRLF)
   FileWrite($file, "------------------- "& @CRLF)
	if   WinWaitActive("Software Update","Successfully Updated",100)  Then     ; timeout in seconds, here it is 2 seconds
	 FileWrite($file, "DCCP Update success - PASSED"& @CRLF) ; The CRLF at the end is a line break
	 Send("{ENTER}")
	  Else
        FileWrite($file,"An error occurred with DCCP Update - FAILED" & @error & @CRLF)
    EndIf

Sleep(200)
EndFunc

;//*****************************************************************************************************************************************//
;//***************************************************** Restart ******************************************************************************//


Func retsart()
Send("{ALT }+S") 									;Restart command issue from Easyconnect
Send("{TAB 2}" & "{ENTER}")
WinWaitActive("Restart")
Send("{TAB 4}")
Send($new_ip)
Send("{ENTER}")
WinWaitActive("Restart")
Send("{ENTER}")
Sleep(2000)
EndFunc

Func test()
For $j = 1 to $n										;waiting for device to restart after firmware update
	Local $iPing = Ping($new_ip, 500)
	     If $iPing Then
	 	    	ExitLoop
	    Else
	    $j = $j + 1
		    If $j = $n Then
		FileWrite($file, "Device not restarted after Firmware update - FAILED"& @CRLF)
	      EndIf
	    EndIf
	Next
Send("{ENTER}")
EndFunc


;//**************************************************Version Info***************************************************//
;//******************************************************************************************************************//
;Test case
;Version Information

Func VersionInfo_TC()
WinWaitActive("EasyConnect - test.ecc")
Send("{ALT }+S")
Send("{V}")
FileWrite($file, "   Test case 33 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
If WinWaitActive("Device Information","") Then
	  FileWrite($file, "Device Information window 1 is displayed - PASSED"& @CRLF) ; The CRLF at the end is a line break
	  Else
        FileWrite($file,"Device Information window 1 is displayed - FAILED" & @error & @CRLF)
    EndIf

ControlClick("Device Information", "", "OK")
;Test case 13
;Easyconnect version in version info
Sleep(500)
FileWrite($file, "   Test case 34 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)

If WinWaitActive("Device Information","",20)Then

      FileWrite($file, "Device Information window 2 is displayed - PASSED"& @CRLF) ; The CRLF at the end is a line break
	  Else
        FileWrite($file,"Device Information window 2 is displayed - FAILED" & @error & @CRLF)
    EndIf

;WinWaitActive("Device Information")
;Send("{TAB 2}")
;Send($ip)
;Send("{ENTER}")
;Send("{TAB 5}"&"{DOWN 1}")

Send("{TAB 3}")
Send("^c")

Local $parameter1= ClipGet()
Sleep(300)
    	$iCmp1 = StringCompare($parameter1, $Str1)

		FileWrite($file, "   Test case 35 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
	if $iCmp1 == 0 Then
    FileWrite($file, " Easyconnect version is correct - PASSED"& @CRLF ) ; The CRLF at the end is a line break

Else
FileWrite($file, " Incorrect Easyconnect version - FAILED"& @CRLF ) ; The CRLF at the end is a line break
EndIf
;Test case 14
;DCCP version in version info
Sleep(100)
Send("{DOWN}")
Send("^c")
Local $parameter2= ClipGet()
Sleep(300)
    	$iCmp1 = StringCompare($parameter2, $Str2)

		FileWrite($file, "   Test case 36 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
	if $iCmp1 == 0 Then
    FileWrite($file, " DCCP version is correct - PASSED"& @CRLF ) ; The CRLF at the end is a line break

Else
FileWrite($file, " Incorrect DCCP version - FAILED"& @CRLF ) ; The CRLF at the end is a line break
EndIf

;Test case 15
;GPC version in version info
Sleep(100)
Send("{DOWN 2}")
Send("^c")
Local $parameter3= ClipGet()
Sleep(300)
    	$iCmp1 = StringCompare($parameter3, $Str3)

		FileWrite($file, "   Test case 37 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
	if $iCmp1 == 0 Then
    FileWrite($file, " GPC version is correct - PASSED"& @CRLF ) ; The CRLF at the end is a line break

Else
FileWrite($file, " Incorrect GPC version - FAILED"& @CRLF ) ; The CRLF at the end is a line break
EndIf

;Test case 16
;GPC build version in version info
Sleep(100)
Send("{DOWN 7}")
Send("^c")
Local $parameter4= ClipGet()
Sleep(300)
    	$iCmp1 = StringCompare($parameter4, $Str4)

		FileWrite($file, "   Test case 38 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
	if $iCmp1 == 0 Then
    FileWrite($file, " GPC build Date is correct - PASSED"& @CRLF ) ; The CRLF at the end is a line break

Else
FileWrite($file, " Incorrect GPC build Date - FAILED"& @CRLF ) ; The CRLF at the end is a line break
EndIf


;Test case 16
;Device Generation
Sleep(100)
Send("{DOWN 6}")
Send("^c")
Local $parameter4= ClipGet()
Sleep(300)
    	$iCmp1 = StringCompare($parameter4, $Str6)

		FileWrite($file, "   Test case 38 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
	if $iCmp1 == 0 Then
    FileWrite($file, "Device Generation is correct - PASSED"& @CRLF ) ; The CRLF at the end is a line break

Else
FileWrite($file, " Device Generation is correct - FAILED"& @CRLF ) ; The CRLF at the end is a line break
EndIf

;Test case 17
;SAVE button

   WinWaitActive("Device Information","")
   ControlClick("Device Information", "", "Save") ;SAVE button

   	FileWrite($file, "   Test case 39 "& @CRLF)
    FileWrite($file, "------------------- "& @CRLF)

   If WinWaitActive("Save Device Information","Namespace Tree Contr")Then
	   FileWrite($file, "Save file tree window is displayed - PASSED"& @CRLF)
	  Else
        FileWrite($file,"Save file tree window is displayed -  FAILED"& @error & @CRLF)
		;Else part to do for failed case
	 EndIf

Send("E:\EC_AUTO\DeviceInfo.txt")
Send("{ENTER}")
FileWrite($file, "   Test case 40 "& @CRLF)
    FileWrite($file, "------------------- "& @CRLF)
If WinWaitActive("Device Information","") Then
	  FileWrite($file, "Device log is saved as a text file - PASSED"& @CRLF) ; The CRLF at the end is a line break
	  Else
        FileWrite($file,"Device log is saved as a text file - FAILED" & @error & @CRLF)
    EndIf


;Test case 17
;OK button
ControlClick("Device Information", "", "OK") ;OK button

FileWrite($file, "   Test case 41 "& @CRLF)
    FileWrite($file, "------------------- "& @CRLF)
 If WinWaitActive("EasyConnect - test.ecc") Then
		 FileWrite($file, "OK button in Device information window - PASSED"& @CRLF) ; The CRLF at the end is a line break
	  Else
         FileWrite($file,"OK button in Device information window - FAILED" & @error & @CRLF)
    EndIf

Endfunc




;Test case starts here

;Test Case
;Easyconnect open

call("EC_open")
sleep(500)

;Test Case
;ecc file open
call ("ECC_open")
sleep(500)
;Test Case
;download the configuration
call ("download")
sleep(500)
;Test Case
;upload the configuration
call ("upload")
sleep(500)
;Test case
;Device restart
call ("restart_TC")
sleep(500)



;Test case
;Device restart

ping_TC()


FileWrite($file, "   Test case 15 "& @CRLF)
        FileWrite($file, "------------------- "& @CRLF)
if  $status = "true"   Then
	 FileWrite($file, "Restart is succesful- PASSED"& @CRLF) ; The CRLF at the end is a line break

Else
        FileWrite($file,"Restart is failure - FAILED " & @CRLF)
EndIf
sleep(500)




;Lan settings window

call ("IP_set")



;Test case
;GPC update
WinWaitActive("EasyConnect - test.ecc")
 ;Opt("SendKeyDelay", 500)


call ("fw_GPC_update")




;Test case
;DCCP update
WinWaitActive("EasyConnect - test.ecc")
call ("fw_DCCP_update")

;Restart after GPC and DCCP firmware update

sub_restart()


ping_TC()

FileWrite($file, "   Test case 33 "& @CRLF)
       FileWrite($file, "------------------- "& @CRLF)
if  $status = "true"   Then
	 FileWrite($file, "Restart is succesful after firmware update- PASSED"& @CRLF) ; The CRLF at the end is a line break

Else
        FileWrite($file,"Restart is failure after firmware update - FAILED " & @CRLF)
EndIf

;Test case
;GPC and DCCP version info

VersionInfo_TC()





;finish message

MsgBox($MB_OK, "Message", "Testing completed")