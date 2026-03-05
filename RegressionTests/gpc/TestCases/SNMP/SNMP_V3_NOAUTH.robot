*** Settings ***
Resource          ../../GlobalResources/Resource.robot
Resource          Resource.robot
Suite Setup       Run Keywords    Check whether firmware is running 
...    AND        Pull and tag docker image from repo    agentsnmp:V1
...    AND        Pull and tag docker image from repo    tripleagentsnmp:V1
...    AND        Pull and tag docker image from repo    singletripleagentsnmp:V1
...    AND        Setup SNMP Daemon
Test Teardown     Check for Memory Leak
Suite Teardown    Remove SNMP Daemon

*** Variables ***
${DEV_IP}         192.168.100.17
${PORT}           5683
${USERNAME}       vagrant
${PASSWORD}       vagrant
# SNMP_Robot.ecc is loaded and external 104 simulator database MeasuredValue(N) address 500 value is 25

*** Test Cases ***
DownloadConfigurationBundle
    [Documentation]    = AT-GPC-SNMP_V3_NOAUTH-1 =
    [Tags]    protocol_snmpsx
    Download Configuration Bundle    ${TestFilesPkgDir}/SNMPV3_NOAUTHBundle.tar.gz
    Apply Configuration

Open Snmp V3 Connection
    [Documentation]    = AT-GPC-SNMP_V3_NOAUTH-2 =
    [Tags]    protocol_snmpsx
    ${var1}=    Open Snmp V3 Connection    ${DEV_IP}    sync    password=None    encryption_password=None    authentication_protocol=None
    ...    encryption_protocol=None    port=161    timeout=10    retries=5    alias=None
    #${var1}=    Open Snmp V3 Connection    ${DEV_IP}    sync
    Log    Message value is ${var1}

GetRequestV3AUTH_Test1
    [Documentation]    = AT-GPC-SNMP_V3_NOAUTH-3 =
    [Tags]    protocol_snmpsx
    ${status}    ${var1}=    Run Keyword And Ignore Error    Get    .1.3.6.1.4.1.4295.1.3.3.1.1.2    10
    Log    Message value is ${status}
    Should Be Equal    ${status}    FAIL
    #GetRequestV3AUTH_Test2
    #Tags]    package_docker    package_debian    sync2000
    #${var1}=    Get    .1.3.6.1.4.1.4295.1.3.3.1.1.2    1
    #Log    Message value is ${var1}
    #Sleep    10s
    #${var2}=    Get    .1.3.6.1.4.1.4295.1.3.3.1.1.2    1
    #Log    Message value is ${var2}
    # 1 Should Be Equal    ${var1}    25

GetRequestV3AUTH_Test2
    [Documentation]    = AT-GPC-SNMP_V3_NOAUTH-4 =
    [Tags]    protocol_snmpsx    not_ready
    ${var1}=    Get    .1.3.6.1.2.1.1.1
    Log    Message value is ${var1}
    Sleep    10s
    ${var2}=    Get    .1.3.6.1.2.1.1.1
    Log    Message value is ${var2}
    #    Should Be Equal    ${var1}    25

GetRequestV3AUTH_Test3
    [Documentation]    = AT-GPC-SNMP_V3_NOAUTH-5 =
    [Tags]    protocol_snmpsx    not_ready
    ${var1}=    Open Snmp V3 Connection    ${DEV_IP}    sync    password=None    encryption_password=None    authentication_protocol=None
    ...    encryption_protocol=None    port=161    timeout=1.0    retries=5    alias=None
    ${var1}=    Get    .1.3.6.1.4.1.4295.1.3.3.1.1.2    2
    Log    Message value is ${var1}
    Should Not Be Empty    ${var1}

GetRequestV3AUTH_Test4
    [Documentation]    = AT-GPC-SNMP_V3_NOAUTH-6 =
    [Tags]    protocol_snmpsx    not_ready
    ${var1}=    Get    .1.3.6.1.4.1.4295.1.3.3.1.1.2    3
    Log    Message value is ${var1}
    #Should Be Equal    ${var1}    25
    Should Not Be Empty    ${var1}

WALKRequestV3AUTH
    [Documentation]    = AT-GPC-SNMP_V3_NOAUTH-7 =
    [Tags]    protocol_snmpsx    not_ready
    ${var1}=    Walk    .1.3.6.1.4.1.4295.1.3.3.1.1.2
    Log    Message value is ${var1}
    Should Be Equal    ${var1}[2][1]    2

Open Snmp V1 Connection
    [Documentation]    = AT-GPC-SNMP_V3_NOAUTH-8 =
    [Tags]    protocol_snmpsx    not_ready
    ${var1}=    Open Snmp Connection    ${DEV_IP}    community_string=public
    Log    Message value is ${var1}

GetRequestV1onV3
    [Documentation]    = AT-GPC-SNMP_V3_NOAUTH-9 =
    [Tags]    protocol_snmpsx    not_ready
    ${status}    ${var1}=    Run Keyword And Ignore Error    Get    .1.3.6.1.4.1.4295.1.3.3.1.1.2    10
    Log    Message value is ${status}
    Should Be Equal    ${status}    FAIL

WalkReqV1onV3
    [Documentation]    = AT-GPC-SNMP_V3_NOAUTH-10 =
    [Tags]    protocol_snmpsx    not_ready
    ${status}    ${var1}=    Run Keyword And Ignore Error    Walk    .1.3.6.1.4.1.4295.1.3.3.1.1.2
    Log    Message value is ${status}
    Should Be Equal    ${status}    FAIL

Close Snmp Connection
    [Documentation]    = AT-GPC-SNMP_V3_NOAUTH-11 =
    [Tags]    protocol_snmpsx    not_ready
    ${var2}=    Close Snmp Connection
    Log    Message value is ${var2}
