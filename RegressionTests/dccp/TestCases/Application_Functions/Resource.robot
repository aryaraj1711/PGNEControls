*** Settings ***
Resource          ../../GlobalResources/Resource.robot
*** Variables ***

*** Keywords ***
Stop Firmware
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-9 =
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Post Data    102
    Log    Message value is &{msg}
    DCCP Disconnect
Start Firmware
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-11 =
    DCCP Connect    ${DEV_IP}    ${PORT}    
    &{msg}=    Post Data    101
    Log    Message value is &{msg}
    DCCP Disconnect
Get Version Info
    [Documentation]    = AT-DCCP-Dccp_GenericFunctions-1 =
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Get Data    9
    Log    Log level:INFO: Version info is &{msg}    level=WARN
    Should Be Equal    ${msg}[RC]    ${0}

myKeyword
    Log    test

XML Put and Post
    [Arguments]    ${Payload}
    Create Session    session1    ${Base_URL}
    ${file_data}=    Get Binary File    ${Payload}
    ${files}=    Create Dictionary    file=${file_data}
    ${resp}=    Put Request    session1    v1.0/configuration    files=${files}
    Log    ${resp}
    ${var}=    post request    session1    v1.0/configuration/apply
    Log to console    ${var.status_code}
    Log to console    ${var.content}
    Delete All Sessions
    [Return]    ${var}

Get sync_rsyslog configuration file
    Sleep    5s
    ${msg}=    Execute command via SSH    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ls -l /etc/rsyslog.d/sync_rsyslog.conf
    Log    Message value is ${msg}
    ${ret}=    Run Keyword And Return Status    Should Contain    ${msg}    /etc/rsyslog.d/sync_rsyslog.conf
    Remove File    ${CURDIR}/../../Files/XML_files/sync_rsyslog.conf
    Run Keyword If    ${ret} == ${1}    Get File via SSH    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    /etc/rsyslog.d/sync_rsyslog.conf
    ...    ${CURDIR}/../../Files/XML_files/sync_rsyslog.conf
    ${var}=    Get Binary File    ${CURDIR}/../../Files/XML_files/sync_rsyslog.conf
    Log Many    ${var}
    [Return]    ${var}
