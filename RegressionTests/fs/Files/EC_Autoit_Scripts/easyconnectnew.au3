#include <Constants.au3>
#include <Array.au3>
#RequireAdmin
Opt("SendKeyDelay", 25) ;25 milliseconds
$file = FileOpen("F:\EasyConnect\EasyConnect_Testing\RobotTesting\test_log.txt", $FO_OVERWRITE)
if FileExists("C:\Program Files (x86)\KalkiTech\EasyConnect\EasyConnect.exe") then
   ; Run("C:\Program Files (x86)\KalkiTech\EasyConnect\EasyConnect.exe")
   ; WinWaitActive("EasyConnect")
    ;Sleep(900)
    ;Send("Admin")
   ; Send("{TAB}")
   ; Sleep(500)
    ;Send("Admin")
    ;Sleep(500)
    ;FileWrite($file,"Login : Pass"& @CRLF)
    ;Send("{TAB}")
    ;Send("{ENTER}")
    ;Sleep(3000)
    $aPL = ProcessList("EasyConnect.exe")
    $aWL = WinList()
     _ArrayDisplay($aPL, "1D display")
     _ArrayDisplay($aWL, "1D display")
     For $iCC = 1 To $aWL[0][0]
        For $xCC = 1 To $aPL[0][0]
            If $aWL[$iCC][0] <> '' And _
                WinGetProcess($aWL[$iCC][1]) = $aPL[$xCC][1] And _
                BitAND(WinGetState($aWL[$iCC][1]), 2) Then
                If Not WinActive($aWL[$iCC][1]) Then
                    WinActivate($aWL[$iCC][1])
                EndIf
            EndIf
        Next
    Next
    Send("^o" )
    ;MsgBox($MB_SYSTEMMODAL, $aPL)
    ;$PID = ProcessExists("EasyConnect.exe"); Will return the PID or 0 if the process isn't found.
    ;While $PID > 0
    ;If $PID Then
        ;ProcessClose($PID)
    ; Waits until no instance of the process exists
        ;ProcessWaitClose($process_name)
       ; $PID = ProcessExists("EasyConnect.exe")
    ;EndIf
    ;WEnd
Else
    MsgBox($MB_SYSTEMMODAL, "AutoIt", "OK.  Bye!")
    FileWrite($file,"Login : Fail" & @CRLF)
EndIf




