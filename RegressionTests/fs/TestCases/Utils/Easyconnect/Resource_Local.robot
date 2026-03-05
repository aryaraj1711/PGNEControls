*** Settings ***
Library           SSHLibrary
Library           ../../../../Libs/Easyconnect/LaunchAutoIT.py

*** Keywords ***
Launch AutoIt ${ScriptName} Script
    ${returnval} =    StartAutoITScript    ${ScriptName}
    [Return]    ${returnval}

stop start dccp
    [Arguments]    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    Open Connection    ${DEV_IP}
    Login    ${USERNAME}    ${PASSWORD}
    Sleep    1s
    Execute Command    systemctl stop dccp    sudo=True    sudo_password=${PASSWORD}
    Sleep    3s
    Execute Command    systemctl start dccp    sudo=True    sudo_password=${PASSWORD}
    Close All Connections
