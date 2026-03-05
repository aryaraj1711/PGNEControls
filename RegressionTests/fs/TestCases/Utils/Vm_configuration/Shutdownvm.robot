*** Settings ***
Resource          Resource.robot

*** Variables ***
${item}           ubuntu-18.04.1-desktop-amd64-

*** Test Cases ***
Poweroff machine
    Log in to remote device    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    Execute Command    shutdown -P now    sudo=True    sudo_password=${PASSWORD}
    Close All Connections
    ${msg}=    check_status_offline    ${DEV_IP}
    Should be Equal    ${msg}    ${1}
