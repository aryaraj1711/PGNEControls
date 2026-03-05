*** Settings ***
Library           SSHLibrary
Library           ../../../Libs/DCCP_Connectivity/DccpConnectivity.py
Library           ../../../Libs/DCCP_Connectivity/zip2tar.py
Library           OperatingSystem
Library           Collections
Library           ../../../Libs/VMProvisioning/Pingstatus.py

*** Variables ***

*** Keywords ***
# Open Connection And Log In
    # [Arguments]    ${IP_Addr}    ${USERNAME}    ${PASSWORD}
    # Open Connection    ${IP_Addr}
    # Login    ${USERNAME}    ${PASSWORD}
#
# Execute command via SSH
    # [Arguments]    ${arg1}    ${arg2}=False    ${arg3}=${EMPTY}
    # ${output}=    Execute Command    ${arg1}    sudo=${arg2}    sudo_password=${arg3}
    # [Return]    ${output}

DCCP Connect
    [Arguments]    ${IP_Addr}    ${Port}
    ${var}=    ConnectToDccp    ${IP_Addr}    ${Port}
    Run Keyword If    ${var}==${0}    Fail

DCCP Disconnect
    DisconnectFromDCCP

# Device Reboot
#     [Arguments]    ${IP_Addr}    ${USERNAME}    ${PASSWORD}
#     Open Connection    ${IP_Addr}
#     Login    ${USERNAME}    ${PASSWORD}
#     Execute Command    reboot    return_stdout=False    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
#     ${msg} =    PingOffTest    '90'    ${IP_Addr}
#     Close All Connections
#     ${msg} =    PingTest    '90'    ${IP_Addr}
#     Log Many    PingTesting message ${msg}
#     Sleep   30s

stop start dccp
    [Arguments]    ${IP_Addr}    ${USERNAME}    ${PASSWORD}
    Open Connection    ${IP_Addr}
    Login    ${USERNAME}    ${PASSWORD}
    Sleep    3s
    Execute Command    systemctl stop dccp    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Sleep    3s
    Execute Command    systemctl start dccp    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Close All Connections

Get hardware key
    [Arguments]    ${Destination_path}
    ${message2} =    SSHLibrary.Get File    /home/user/LicReq.hky    ${Destination_path}
    Log    Output is ${message2}

check_status_online
    [Arguments]    ${DEV_IP}
    ${Var}=    check_ping_status_online    ${DEV_IP}
    Should be Equal    ${Var}    ${1}
    [Return]    ${Var}

check_status_offline
    [Arguments]    ${DEV_IP}
    ${Var}=    check_ping_status_offline    ${DEV_IP}
    Should be Equal    ${Var}    ${1}
    [Return]    ${Var}
