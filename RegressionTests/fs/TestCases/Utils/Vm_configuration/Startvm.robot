*** Settings ***
Resource          Resource.robot

*** Variables ***
${item}           ubuntu-18.04.1-server-amd64

*** Test Cases ***
Start vm
    Vm Command    cd "C:\\Program Files\\Oracle\\VirtualBox" && VBoxManage startvm ${item}
    ${msg}=    check_status_online    ${DEV_IP}
    Log Many    message is    ${msg}
    Should be Equal    ${msg}    ${1}
	Sleep   10s
