*** Settings ***
Resource          ../../GlobalResources/Resource.robot
Resource          Resource.robot
Suite Setup       Setup Suite
Test Setup        Run Keywords    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether firmware is running
Test Teardown     Run Keywords    Check for Memory Leak
...    AND        post teardown actions
Suite Teardown    Close All Connections

*** Variables ***
${DEV_IP}         192.168.100.52
${PORT}           5683
${USERNAME}       user
${PASSWORD}       kalki

*** Keywords ***
Setup Suite
    Install and License Syncconnect
    61131_License_Check
    Download_Configuration_Bundle_With_Logic_Settings

61131_License_Check
    [Tags]    protocol_iec61131mx
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Get Data    9
    Should Contain    ${msg}[DT][LIC][0][LAM]    1.3.6.1.4.1.4295.2.1.2.4.5.48
    [Teardown]        DCCP Disconnect

Download_Configuration_Bundle_With_Logic_Settings
    [Tags]    protocol_iec61131mx
    Download Config Bundle    ConfigWrapper_61131.tar.gz
    Apply Configuration

*** Test Cases ***
Checking_Isagraf_Process
    [Documentation]    = AT-GPC-61131-1 =
    [Tags]    protocol_iec61131mx
    Check whether process is running    ISaGRAF
    Check whether process is running    ETCP

Checking_Isagraf_Listen_Ports
    [Documentation]    = AT-GPC-61131-2 =
    [Tags]    protocol_iec61131mx
    Check whether process port listening    sgl.hex    port=1131
    Check whether process port listening    sgl.hex    port=1113
