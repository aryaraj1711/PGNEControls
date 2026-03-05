# Generic DCCP features which are always enabled in generic KIOE installation.

*** Settings ***
Resource          ../../GlobalResources/Resource.robot
Resource          Resource.robot
Library           Collections
Variables         Variables.py
Suite Setup       Run Keywords    Install and License Syncconnect
...    AND    Check whether Firmware is running
Test Teardown     Run Keywords    DCCP Disconnect
...    AND    check for memory leak

Test Timeout        300 seconds

*** Variables ***
${DEV_IP}         192.168.100.17
${PORT}           5683
${USERNAME}       user
${PASSWORD}       kalki

${config_gpc_restart}           ${CURDIR}/../../Files/XML_files/config_gpc_resatrt_loggingsize.xml

*** Test Cases ***
Get Version Info
    [Documentation]    = AT-DCCP-Dccp_GenericFunctions-1 =
    [Tags]    settings_all    settings_dccp_application_functions
    [Setup]    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Get Data    9
    Log    Log level:INFO: Version info is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}

Get IpConfiguration Info
    [Documentation]    = AT-DCCP-Dccp_GenericFunctions-2 =
    [Tags]    settings_all    settings_dccp_application_functions
    [Setup]    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Get Data    1
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}

Get Time Info
    [Documentation]    = AT-DCCP-Dccp_GenericFunctions-3 =
    [Tags]    settings_all    settings_dccp_application_functions
    [Setup]    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Get Data    5
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}

StartStop GPC
    [Documentation]    = AT-DCCP-Dccp_GenericFunctions-4 =
    [Tags]    settings_all    settings_dccp_application_functions
    Start GPC
    Stop GPC
    Start GPC

Get Peripherals
    [Documentation]    = AT-DCCP-Dccp_GenericFunctions-7 =
    [Tags]    settings_all    settings_dccp_application_functions
    [Setup]    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Get Data    14
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}

Pre-requisite for starting SyncDb
    [Documentation]    = AT-DCCP-Dccp_GenericFunctions-8 =
    [Tags]    settings_all    settings_dccp_application_functions
    [Setup]    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    GetDataWithArgs    0    fc=22
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}


Get Config Xml File Hash
    [Documentation]    = AT-DCCP-Dccp_GenericFunctions-9 =
    [Tags]    settings_all    settings_dccp_application_functions
    [Setup]    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    GetDataWithArgs    0    fc=1
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}

Get Routing Settings
    [Documentation]    = AT-DCCP-Dccp_GenericFunctions-10 =
    [Tags]    settings_all    settings_dccp_application_functions
    [Setup]    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Get Data    4
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}

Download Empty Configuration
    [Tags]    settings_all    settings_dccp_application_functions
    Download and Apply Configuration From Path
    ...    ${CURDIR}/../../Files/ConfigWrapper_EmptyConfig.tar.gz

Check CPU Speed value in Version Info
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    [Setup]    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Get Data    9
    Log    Message is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    Should Not Be Equal    ${msg}[DT][SYS][CS]    ${0}
DccpAction-DbDelete
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-21 =
    Dccp-DbDelete
GPCrestart-FromSCT-ThroughConfigDownload
    [Tags]    settings_all    settings_dccp_application_functions    
    [Documentation]    = AT-DCCP-Dccp_GenericFunctions-22 =
    [setup]    Run Keyword    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    [Teardown]    Run Keywords     DCCP Disconnect
    ...    AND    Close All Connections
    ${oldpid}=    Get process pid    sgl.hex
    make bundle and download configuration      ${config_gpc_restart}
    Apply configuration
    ${newpid}=    Get process pid    sgl.hex
    Should Not Be Equal As Numbers     ${oldpid}         ${newpid}  
GPCKeepAlive-ForceStopGPC
    [Tags]    settings_all    settings_dccp_application_functions
    [Documentation]    = AT-DCCP-Dccp_GenericFunctions-23 =
    [setup]    Run Keyword    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    [Teardown]       Close All Connections
    ${oldpid}=    Get process pid    sgl.hex
    ${sudo_cmd}=    Detect Sudo Command Privilege    
    Execute command       kill -9 $(pgrep -f sgl.hex)      sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    ${newpid}=    Wait Until Keyword Succeeds     5x    2s    Get process pid    sgl.hex
    Should Not Be Equal As Numbers      ${oldpid}         ${newpid}  
