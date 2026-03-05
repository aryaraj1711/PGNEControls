*** Settings ***
Resource          ../../GlobalResources/Resource.robot
Resource          Resource.robot
Suite Setup       Run Keywords    Check whether firmware is running
...    AND        Pull and tag docker image from repo    agentsnmp:V1
...    AND        Pull and tag docker image from repo    tripleagentsnmp:V1
...    AND        Pull and tag docker image from repo    singletripleagentsnmp:V1
...    AND        Setup SNMP Daemon
...    AND        Setup Suite
Test Teardown     Check for Memory Leak
Suite Teardown    Remove SNMP Daemon


*** Variables ***
${DEV_IP}         192.168.100.52
${PORT}           5683
${USERNAME}       user
${PASSWORD}       kalki
${PKG_TYPE_RPM}   "RPM"
# SNMP_Robot.ecc is loaded and external 104 simulator database MeasuredValue(N) address 500 value is 25

*** Keywords ***
Setup Suite
    DownloadBundle
    Open Snmp V1 Connection

DownloadBundle
    [Tags]    protocol_snmpsx
    Download Configuration Bundle    ${TestFilesPkgDir}/SNMPV1Bundle.tar.gz
    Apply Configuration


Open Snmp V1 Connection
    [Tags]    protocol_snmpsx
    ${var1}=    Open Snmp Connection    ${DEV_IP}    community_string=public    timeout=10
    Log    Message value is ${var1}
    Wait until keyword succeeds    10x    2s     SnmpLibrary.Get    .1.3.6.1.4.1.4295.1.3.3.1.1.2    1

*** Test Cases ***
GetRequestV1_Test1_noobject
    [Documentation]    = AT-GPC-SNMP_V1-1 =
    [Tags]    protocol_snmpsx
    ${status}    ${var1}=    Run Keyword And Ignore Error    SnmpLibrary.Get    .1.3.6.1.4.1.4295.1.3.3.1.1.2    10
    Log    Message value is ${status}
    Should Be Equal    ${status}    FAIL

GetRequestV1_Test2
    [Documentation]    = AT-GPC-SNMP_V1-2 =
    [Tags]    protocol_snmpsx
    ${var1}=    SnmpLibrary.Get    .1.3.6.1.4.1.4295.1.3.3.1.1.2    1
    Log    Message value is ${var1}
    Should Not Be Empty    ${var1}

GetRequestV1_Test3
    [Documentation]    = AT-GPC-SNMP_V1-3 =
    [Tags]    protocol_snmpsx
    ${var1}=    SnmpLibrary.Get    .1.3.6.1.4.1.4295.1.3.3.1.1.2    2
    Log    Message value is ${var1}
    Should Not Be Empty    ${var1}


GetRequestV1_Test4
    [Documentation]    = AT-GPC-SNMP_V1-4 =
    [Tags]    protocol_snmpsx
    ${var1}=    SnmpLibrary.Get    .1.3.6.1.4.1.4295.1.3.3.1.1.2    3
    Log    Message value is ${var1}
    Should Not Be Empty    ${var1}


WalkReqV1
    [Documentation]    = AT-GPC-SNMP_V1-5 =
    [Tags]    protocol_snmpsx
    ${var1}=    Walk    .1.3.6.1.4.1.4295.1.3.3.1.1.2
    Log    Message value is ${var1}
    Should Not Be Empty    ${var1}

Open Snmp V3 ConnectiononV1
    [Documentation]    = AT-GPC-SNMP_V1-6 =
    [Tags]    protocol_snmpsx
    ${var1}=    Open Snmp V3 Connection    ${DEV_IP}    community_string=None, port=161, timeout=1.0, retries=5, alias=sync

GetRequestV3onV1_errorcase
    [Documentation]    = AT-GPC-SNMP_V1-7 =
    [Tags]    protocol_snmpsx
    ${status}    ${var1}=    Run Keyword And Ignore Error    SnmpLibrary.Get    .1.3.6.1.4.1.4295.1.3.3.1.1.2    10
    Log    Message value is ${status}
    Should Be Equal    ${status}    FAIL

WalkReqV3onV1_errorcase
    [Documentation]    = AT-GPC-SNMP_V1-8 =
    [Tags]    protocol_snmpsx
    ${status}    ${var1}=    Run Keyword And Ignore Error    Walk    .1.3.6.1.4.1.4295.1.3.3.1.1.2
    Log    Message value is ${status}
    Should Be Equal    ${status}    FAIL

Close Snmp Connection
    [Documentation]    = AT-GPC-SNMP_V1-9 =
    [Tags]    protocol_snmpsx
    ${var2}=    Close Snmp Connection
    Log    Message value is ${var2}
