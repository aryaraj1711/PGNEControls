*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 MQTTLibrary
Library                 Collections
Library                 ../../../Libs/Custom_Requests.py
Resource                ../../GlobalResources/PortForwarder.robot
Resource                ../../GlobalResources/DNP3_M_SimulatorResource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Pull and tag docker image from repo    ${OPCUA_simulator}
...    AND        Pull and tag docker image from repo    ${DNP3M_SIM_image_name}
...    AND        Pull and tag docker image from repo    ${portForwarder_image_name}
...    AND        setup portForwarder
Suite Teardown    Run Keywords     stop OPCUA simulator
...    AND        Close all connections

*** Variables ***
${OPCUA_read_conf}                                                 ${OPCUA_SCTConf_DIR}/opcua_read.xml
${OPCUA_timeouthint_conf}                                          ${OPCUA_SCTConf_DIR}/opcua_TimeoutHint.xml
${OPCUA_long_run}                                                  ${OPCUA_SCTConf_DIR}/opcua_long_run.xml
${OPCUA_inactive_conf}                                             ${OPCUA_SCTConf_DIR}/opcua_inactivity.xml
${OPCUA_inactive_custom}                                           ${OPCUA_SCTConf_DIR}/opcua_inactivity_custom.xml
${OPCUA_sub_inactive_conf}                                         ${OPCUA_SCTConf_DIR}/opcua_subscription_inactivity.xml
${OPCUA_diagnosticpoint_conf}                                      ${OPCUA_SCTConf_DIR}/opcua_diag.xml
${Datatypemismatch_float_and_int16_conf}                           ${OPCUA_SCTConf_DIR}/datatype_mismatch_float_and_int16.xml
${WithoutMessageSecurityandWithSessionSecurity}                    ${OPCUA_SCTConf_DIR}/WithoutMessageSecurityandWithSessionSecurity.xml
${WithoutMessageSecurityandWithoutSessionSecurity}                 ${OPCUA_SCTConf_DIR}/WithoutMessageSecurityandWithoutSessionSecurity.xml
${WithMessageSecurity(sign)andWithSessionSecurity}                 ${OPCUA_SCTConf_DIR}/WithMessageSecurity(sign)andWithSessionSecurity.xml
${WithMessageSecurity(sign)andWithoutSessionSecurity}              ${OPCUA_SCTConf_DIR}/WithMessageSecurity(sign)andWithoutSessionSecurity.xml
${WithMessageSecurity(signandencrypt)andWithSessionSecurity}       ${OPCUA_SCTConf_DIR}/WithMessageSecurity(signandencrypt)andWithSessionSecurity.xml
${WithMessageSecurity(signandencrypt)andWithoutSessionSecurity}    ${OPCUA_SCTConf_DIR}/WithMessageSecurity(signandencrypt)andWithoutSessionSecurity.xml
${config_opcua_dnp3_CommandTimeout}                                 ${OPCUA_SCTConf_DIR}/opcua_dnp3_ConnectTimeout.xml
${config_opcua_dnp3_CommandFailure}                                 ${OPCUA_SCTConf_DIR}/opcua_dnp3_ConnectFailure.xml

${numberOfPoints}                                                  ${22}

${DNPMasterDestport}                   ${20000}
${DNPMasterDestip}                     ${DEV_IP}

*** Keywords ***
check json message
    [Arguments]    ${msg}    ${i}
    ${value1}=    Get value from json    ${msg}    $.v1
    ${value1}=    Set variable    ${value1}[0]
    Should Be Equal As Numbers    ${value1}    ${i}
    ${value2}=    Get value from json    ${msg}    $.v2
    ${value2}=    Set variable    ${value2}[0]
    Should Be Equal As Numbers    ${value2}    ${i}
    ${value3}=    Get value from json    ${msg}    $.v3
    ${value3}=    Set variable    ${value3}[0]
    Should Be Equal As Numbers    ${value3}    ${i}
    ${value4}=    Get value from json    ${msg}    $.v4
    ${value4}=    Set variable    ${value4}[0]
    Should Be Equal As Numbers    ${value4}    ${i}
    ${value5}=    Get value from json    ${msg}    $.v5
    ${value5}=    Set variable    ${value5}[0]
    Should Be Equal As Numbers    ${value5}    ${i}
    ${value6}=    Get value from json    ${msg}    $.v6
    ${value6}=    Set variable    ${value6}[0]
    Should Be Equal As Numbers    ${value6}    ${i}
    ${value7}=    Get value from json    ${msg}    $.v7
    ${value7}=    Set variable    ${value7}[0]
    Should Be Equal As Numbers    ${value7}    ${i}
    ${value8}=    Get value from json    ${msg}    $.v8
    ${value8}=    Set variable    ${value8}[0]
    Should Be Equal As Numbers    ${value8}    ${i}
    ${value9}=    Get value from json    ${msg}    $.v9
    ${value9}=    Set variable    ${value9}[0]
    Should Be Equal As Numbers    ${value9}    ${i}

Check if recevdvalue is
    [Arguments]    ${recvdMsg}    ${tagId}    ${desc}    ${val}
    Log    ${recvdMsg}    repr=True
    ${recevd}=    Check recevdvalue value    ${recvdMsg}    ${tagId}    ${desc}    ${val}
    Should be equal    ${recevd}    ${TRUE}

Download Configuration and apply
    [Arguments]    ${configfilelocation}
    ${bundlelocation}=    Make Config Bundle    ${configfilelocation}
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz
    Apply configuration

Check DNP3 Command Status
    [Arguments]    ${address}    ${status}
    ${resp}=    DNP3M Fetch Command Response    ${address}
    Should Be Equal As Strings    ${resp.content}    ${status}

*** Test Cases ***
OpcuaClient-OpcuaObjects-Read
    [Tags]        protocol_opcuamx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${numberOfPoints}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be    ${recvdMsg}    ${numberOfPoints}
    Set Suite Variable    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    Should Not Be Empty    ${recvdMsg}

OpcuaClient-OpcuaObjects-Read-Float
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     float    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6001
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-OpcuaObjects-Read-boolean
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     boolean    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6153
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-OpcuaObjects-Read-UInt16
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint16    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6195
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-OpcuaObjects-Read-Int16
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int16    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6200
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-OpcuaObjects-Read-Byte
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     byte    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6207
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-OpcuaObjects-Read-Int32
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int32    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6201
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-OpcuaObjects-Read-SByte
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     sbyte    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6203
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-OpcuaObjects-Read-UInt32
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint32    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6205
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-OpcuaObjects-Read-Double
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     double    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6182
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-OpcuaObjects-Read-UInt64
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint64    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6211
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-OpcuaObjects-Read-Int64
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int64    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6212
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-OpcuaObjects-Read-ByteString
    [Tags]    protocol_opcuamx    not_ready
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     bytestring    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6180
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OPCUA Initial Subscription Event Point Float
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     float    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6001
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OPCUA Initial Subscription Event Point boolean
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     boolean    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6153
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OPCUA Initial Subscription Event Point UInt16
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint16    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6195
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OPCUA Initial Subscription Event Point Int16
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int16    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6200
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OPCUA Initial Subscription Event Point Byte
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     byte    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6207
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OPCUA Initial Subscription Event Point Int32
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int32    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6201
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OPCUA Initial Subscription Event Point SByte
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     sbyte    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6203
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OPCUA Initial Subscription Event Point UInt32
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint32    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6205
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OPCUA Initial Subscription Event Point Double
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     double    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6182
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OPCUA Initial Subscription Event Point UInt64
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint64    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6211
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OPCUA Initial Subscription Event Point Int64
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int64    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6212
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OPCUA Initial Subscription Event Point ByteString
    [Tags]    protocol_opcuamx    not_ready
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     bytestring    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6180
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-DiagnosticPoint-OnEvent
    [Tags]        protocol_opcuamx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_diagnosticpoint_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    Check whether process port established    sgl.hex    4840
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${2}
    stop OPCUA simulator
    sleep    3s
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}    repr=True
    ${recvdMsg1}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $.v
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    0

    start OPCUA simulator
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}    repr=True
    ${recvdMsg1}=    Set variable    ${recvdMsg}[1]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $.v
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    1


OpcuaClient-DiagnosticPoint-OffEvent
    [Tags]        protocol_opcuamx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_diagnosticpoint_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    Check whether process port established    sgl.hex    4840
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${2}
    stop OPCUA simulator
    sleep    3s
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}    repr=True
    ${recvdMsg1}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $.v
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    0

    start OPCUA simulator
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}    repr=True
    ${recvdMsg1}=    Set variable    ${recvdMsg}[1]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $.v
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    1

    stop OPCUA simulator
    sleep    3s
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${3}
    Log    ${recvdMsg}    repr=True
    ${recvdMsg1}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $.v
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    0

OpcuaClient-CommunicationBreakandReconnect-WithoutMessageSecurityandWithSessionSecurity
    [Tags]        protocol_opcuamx    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator without certificate
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${WithoutMessageSecurityandWithSessionSecurity}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Check whether process port established    sgl.hex    4840
    ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    Should Not Be Empty      ${value}
    ${status}=    Get from Dictionary    ${value}    status
    Should Be Equal    ${status}    ${0}
    stop OPCUA simulator
    Sleep    3s
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${numberOfPoints}
    start OPCUA simulator
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${numberOfPoints}
    Set Suite Variable    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    Should Not Be Empty    ${recvdMsg}
    ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    Should Not Be Empty      ${value}
    ${status}=    Get from Dictionary    ${value}    status
    Should Be Equal    ${status}    ${0}
    Should Not Be Equal     ${status}    ${-1}

OpcuaClient-CommunicationBreakandReconnect-WithoutMessageSecurityandWithoutSessionSecurity
    [Tags]        protocol_opcuamx    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator without certificate
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${WithoutMessageSecurityandWithoutSessionSecurity}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Check whether process port established    sgl.hex    4840
    ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    Should Not Be Empty      ${value}
    ${status}=    Get from Dictionary    ${value}    status
    Should Be Equal    ${status}    ${0}
    stop OPCUA simulator
    Sleep    3s
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${numberOfPoints}
    start OPCUA simulator
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${numberOfPoints}
    Set Suite Variable    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    Should Not Be Empty    ${recvdMsg}
    ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    Should Not Be Empty      ${value}
    ${status}=    Get from Dictionary    ${value}    status
    Should Be Equal    ${status}    ${0}
    Should Not Be Equal     ${status}    ${-1}

OpcuaClient-CommunicationBreakandReconnect-WithMessageSecurity(sign)andWithSessionSecurity
    [Tags]        protocol_opcuamx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${WithMessageSecurity(sign)andWithSessionSecurity}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Check whether process port established    sgl.hex    4840
    ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    Should Not Be Empty      ${value}
    ${status}=    Get from Dictionary    ${value}    status
    Should Be Equal    ${status}    ${0}
    stop OPCUA simulator
    Sleep    3s
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${numberOfPoints}
    start OPCUA simulator
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${numberOfPoints}
    Set Suite Variable    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    Should Not Be Empty    ${recvdMsg}
    ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    Should Not Be Empty      ${value}
    ${status}=    Get from Dictionary    ${value}    status
    Should Be Equal    ${status}    ${0}
    Should Not Be Equal     ${status}    ${-1}

OpcuaClient-CommunicationBreakandReconnect-WithMessageSecurity(sign)andWithoutSessionSecurity
    [Tags]        protocol_opcuamx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${WithMessageSecurity(sign)andWithoutSessionSecurity}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Check whether process port established    sgl.hex    4840
    ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    Should Not Be Empty      ${value}
    ${status}=    Get from Dictionary    ${value}    status
    Should Be Equal    ${status}    ${0}
    stop OPCUA simulator
    Sleep    3s
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${numberOfPoints}
    start OPCUA simulator
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${numberOfPoints}
    Set Suite Variable    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    Should Not Be Empty    ${recvdMsg}
    ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    Should Not Be Empty      ${value}
    ${status}=    Get from Dictionary    ${value}    status
    Should Be Equal    ${status}    ${0}
    Should Not Be Equal     ${status}    ${-1}

OpcuaClient-CommunicationBreakandReconnect-WithMessageSecurity(signandencrypt)andWithSessionSecurity
    [Tags]        protocol_opcuamx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${WithMessageSecurity(signandencrypt)andWithSessionSecurity}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Check whether process port established    sgl.hex    4840
    ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    Should Not Be Empty      ${value}
    ${status}=    Get from Dictionary    ${value}    status
    Should Be Equal    ${status}    ${0}
    stop OPCUA simulator
    Sleep    3s
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${numberOfPoints}
    start OPCUA simulator
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${numberOfPoints}
    Set Suite Variable    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    Should Not Be Empty    ${recvdMsg}
    ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    Should Not Be Empty      ${value}
    ${status}=    Get from Dictionary    ${value}    status
    Should Be Equal    ${status}    ${0}
    Should Not Be Equal     ${status}    ${-1}

OpcuaClient-CommunicationBreakandReconnect-WithMessageSecurity(signandencrypt)andWithoutSessionSecurity
    [Tags]        protocol_opcuamx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${WithMessageSecurity(signandencrypt)andWithoutSessionSecurity}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Check whether process port established    sgl.hex    4840
    ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    Should Not Be Empty      ${value}
    ${status}=    Get from Dictionary    ${value}    status
    Should Be Equal    ${status}    ${0}
    stop OPCUA simulator
    Sleep    3s
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${numberOfPoints}
    start OPCUA simulator
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${numberOfPoints}
    Set Suite Variable    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    Should Not Be Empty    ${recvdMsg}
    ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    Should Not Be Empty      ${value}
    ${status}=    Get from Dictionary    ${value}    status
    Should Be Equal    ${status}    ${0}
    Should Not Be Equal     ${status}    ${-1}

OpcuaClient-ConnectionParameters-SendBufferSize
    [Tags]        protocol_opcuamx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Check whether process port established    sgl.hex    4840
    ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    Should Not Be Empty      ${value}
    Set Suite Variable       ${value}
    ${status}=    Get from Dictionary    ${value}    status
    Should Be Equal    ${status}    ${0}
    ${SendBufferSize}=    Get from Dictionary    ${value}    SendBufferSize
    Should Be Equal       ${SendBufferSize}      ${65535}

OpcuaClient-ConnectionParameters-ReceiveBufferSize
    [Tags]    protocol_opcuamx
    ${ReceiveBufferSize}=    Get from Dictionary    ${value}    ReceiveBufferSize
    Should Be Equal       ${ReceiveBufferSize}      ${65535}

OpcuaClient-ConnectionParameters-RemoteMaximumMessageSize
    [Tags]    protocol_opcuamx
    ${RemoteMaximumMessageSize}=    Get from Dictionary    ${value}    MaxMessageSize
    Should Be Equal       ${RemoteMaximumMessageSize}      ${0}

OpcuaClient-ConnectionParameters-RemoteMaximumChunkCount
    [Tags]    protocol_opcuamx
    ${RemoteMaximumChunkCount}=    Get from Dictionary    ${value}     MaxChunkCount
    Should Be Equal       ${RemoteMaximumChunkCount}      ${0}

OpcuaClient-DataTypeMismatch-FloatAndShortInt
    #  To simulate data type misconfiguration case. Float is configured in SCT and Short int in OPCUA server
    [Tags]        protocol_opcuamx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${Datatypemismatch_float_and_int16_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Check whether process port established    sgl.hex    4840
    ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    Should Not Be Empty      ${value}
    ${status}=    Get from Dictionary    ${value}    status
    Should Be Equal    ${status}    ${0}
    Check whether Firmware is running

OpcuaClient-Subscription-Inactivity
    [Tags]        protocol_opcuamx  not_ready
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    setup and start port forwarder
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip and custom port in configuration file    ${OPCUA_sub_inactive_conf}    4841
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop port forwarder
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${numberOfPoints}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Sleep    15
    Check whether process port established    sgl.hex    1883
    FOR    ${i}    IN RANGE    5
        Write value to OPCUA simulator    2   6195    ${i}
        Sleep    1
    END
    ${response}=      Post To Url    http://${OPCUA_simulator_ip}:8082    /api/pauseresume?function=pause        
    Log to Console    Waiting for TCP Timeout........
    Sleep    500
    ${response}=      Post To Url    http://${OPCUA_simulator_ip}:8082    /api/pauseresume?function=resume
    Sleep    45
    FOR    ${i}    IN RANGE    5
        Write value to OPCUA simulator    2   6195    ${i+10}
        Sleep    1
    END
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be    ${recvdMsg}    ${13}
    Should Not Be Empty    ${recvdMsg}

OpcuaClient-Response-Timeout
    [Tags]        protocol_opcuamx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip and custom port in configuration file    ${OPCUA_inactive_conf}    4841
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    start portForwarder without protocol    4841    ${EXT_DEV_IP}    4840
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop port forwarder
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    ${recvdMsg}=      MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${numberOfPoints}
    Check whether process port established    sgl.hex    1883
    Check whether process port established    sgl.hex    4841
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be    ${recvdMsg}    ${1}
    ${response}=      Post To Url    http://${OPCUA_simulator_ip}:8082    /api/pauseresume?function=pause
    Log to Console    Waiting for Response Timeout ...
    Sleep   15        #read time + response time + offlinetimeout + some offset(5 + 5 + 5)
    ${response}=      Get From Url    http://${OPCUA_simulator_ip}:8082    /api/disconnectcount        
    Log    ${response.content}
    ${ok}=            Set Variable If   ${response.content} == 2    ${1}    #2 disconnections due to initial endpoint scan
    Should Be Equal   ${ok}    ${1}
    ${response}=      Post To Url    http://${OPCUA_simulator_ip}:8082    /api/pauseresume?function=resume
    Check whether process port established    sgl.hex    4841
    Sleep   40
    Write value to OPCUA simulator    2   6001    ${4}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be    ${recvdMsg}    ${4}
    ${value1}=    get recevdvalue value array     ${recvdMsg}     float    read    0
    ${value2}=    get recevdvalue value array     ${recvdMsg}     float    read    3
    Should Be Equal        ${value1}    ${10.1}
    Should Be Equal        ${value2}    ${4}

OpcuaClient-Inactivity-Timeout
    [Tags]        protocol_opcuamx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip and custom port in configuration file    ${OPCUA_inactive_custom}    4841
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    start portForwarder without protocol    4841    ${EXT_DEV_IP}    4840
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect 
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop port forwarder
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${numberOfPoints}
    Check whether process port established    sgl.hex    1883
    Check whether process port established    sgl.hex    4841
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be    ${recvdMsg}    ${1}
    ${response}=      Post To Url    http://${OPCUA_simulator_ip}:8082    /api/pauseresume?function=pause
    Log to Console    Waiting for Inactivity Timeout ...
    Sleep    40       #offline timeout + inactivity timer + offset(10 + 25 + 5)
    ${response}=      Get From Url    http://${OPCUA_simulator_ip}:8082    /api/disconnectcount
    Log    ${response.content}
    ${ok}=            Set Variable If   ${response.content} == 2    ${1}   #2 disconnections due to initial endpoint scan
    Should Be Equal   ${ok}    ${1}
    ${response}=      Post To Url    http://${OPCUA_simulator_ip}:8082    /api/pauseresume?function=resume
    Check whether process port established    sgl.hex    4841
    Sleep    40
    Write value to OPCUA simulator    2   6001    ${8}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be    ${recvdMsg}    ${4}
    ${value1}=    get recevdvalue value array     ${recvdMsg}     float    read    0
    ${value2}=    get recevdvalue value array     ${recvdMsg}     float    read    3
    Should Be Equal        ${value1}    ${10.1}
    Should Be Equal        ${value2}    ${8}

OPCUA-GenpointTimefix
    [Tags]        protocol_opcuamx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip and custom port in configuration file    ${OPCUA_inactive_custom}    4841
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    start portForwarder without protocol    4841    ${EXT_DEV_IP}    4840
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect   
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop port forwarder
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${numberOfPoints}
    Check whether process port established    sgl.hex    1883
    Check whether process port established    sgl.hex    4841
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be    ${recvdMsg}    ${1}
    ${response}=      Post To Url    http://${OPCUA_simulator_ip}:8082    /api/pauseresume?function=pause
    Log to Console    Waiting for Inactivity Timeout ...
    Sleep    40       #offline timeout + inactivity timer + offset(10 + 25 + 5)
    ${response}=      Get From Url    http://${OPCUA_simulator_ip}:8082    /api/disconnectcount    
    Log    ${response.content}
    ${ok}=            Set Variable If   ${response.content} == 2    ${1}   #2 disconnections due to initial endpoint scan
    Should Be Equal   ${ok}    ${1}
    ${response}=      Post To Url    http://${OPCUA_simulator_ip}:8082    /api/pauseresume?function=resume
    Check whether process port established    sgl.hex    4841
    Sleep    40
    Write value to OPCUA simulator    2   6001    ${8}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be    ${recvdMsg}    ${4}
    ${value1}=    get recevdvalue value array     ${recvdMsg}     float    read    0
    ${value2}=    get recevdvalue value array     ${recvdMsg}     float    read    3
    Should Be Equal        ${value1}    ${10.1}
    Should Be Equal        ${value2}    ${8}

OpcuaClient-TimeoutHInt
    [Tags]        protocol_opcuamx    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_timeouthint_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=SyncConnect/Publisher2
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=SyncConnect/Publisher2  qos=${0}  timeout=${0}    limit=${20}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    FOR    ${i}    IN RANGE    ${3}
        ${response}=    Post To Url    http://${OPCUA_simulator_ip}:8088    /blockWrite?ns=2&id-start=6001&id-end=6009&value=${i}
        sleep    40s
        Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
        Log to Console    ${recvdMsg}
        ${recvdMsgnew}=    Set variable    ${recvdMsg}[${i}]
        ${recvdMsgnew}=    Convert string to json    ${recvdMsgnew} 
        check json message  ${recvdMsgnew}    ${i}
    END
    ${response}=    Get From Url    http://${OPCUA_simulator_ip}:8088    /getfromframe        
    ${TimeoutHInt}=    Set Variable    ${response.text}
    Log    ${TimeoutHInt}
    ${TimeoutHInt}=    Convert string to json    ${TimeoutHInt}
    ${value}=    Get value from json    ${TimeoutHInt}    $.TimeoutHint
    Should Be Equal As Numbers    ${value}[0]    ${0}    

OpcuaClient-Reestablishing-Connection-LongRun
    [Tags]        protocol_opcuamx    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set OPCUA ip in configuration file    ${OPCUA_long_run}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    stop OPCUA simulator   
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
 
    FOR    ${i}    IN RANGE    ${5}
        stop OPCUA simulator
        sleep    3s
        start OPCUA simulator
        sleep    5s
    END
    ${spid}=    Get system process pid    sgl.hex
    Log     ${spid}  
    ${count}=    Execute Command    ls -l /proc/${spid}/fd | wc -l    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}     
    
    IF  ${count} <= ${20}
        Should Be Equal As Numbers    ${1}   ${1}
    ELSE
        Should Be Equal As Numbers    ${1}   ${0}
    END

OpcuaClient-DNP3slave-CommandTimeout
    [Tags]        protocol_opcuamx    not_ready
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set OPCUA ip and custom port in configuration file    ${config_opcua_dnp3_CommandTimeout}    3333
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DEV_IP}    ${20000}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol    3333    ${EXT_DEV_IP}    4840    host 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
 
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop DNP3M simulator
    ...    AND    stop port forwarder
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    ...    AND    Close all connections
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    post teardown actions
 
    DNP3M connect
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${12}
    Wait Until Keyword Succeeds    10x    1s    Check DNP3 Command Status    ${1}    SUCCESS
    ${value}=    Read value from OPCUA simulator    2    6182 
    Should Be Equal As Numbers    ${value}    12
 
    pause portForwarder
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${65}
    Wait Until Keyword Succeeds    15x    1s    Check DNP3 Command Status    ${1}    TIMEOUT

    resume portForwarder
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${89}
    Wait Until Keyword Succeeds    15x    1s    Check DNP3 Command Status    ${1}    SUCCESS
    ${value}=    Read value from OPCUA simulator    2    6182 
    Should Be Equal As Numbers    ${value}    89

OpcuaClient-DNP3slave-CommandFailure
    [Tags]        protocol_opcuamx    not_ready
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set OPCUA ip in configuration file    ${config_opcua_dnp3_CommandFailure}  
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
 
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop DNP3M simulator
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    ...    AND    Close all connections
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    post teardown actions
 
    DNP3M connect
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${12}
    Wait Until Keyword Succeeds    10x    1s    Check DNP3 Command Status    ${1}    SUCCESS
    ${value}=    Read value from OPCUA simulator    2    6182   
    Should Be Equal As Numbers    ${value}    12

    stop OPCUA simulator
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${65}
    Wait Until Keyword Succeeds    15x    1s    Check DNP3 Command Status    ${1}    NOT_SUPPORTED
    
    start OPCUA simulator
    Wait Until Keyword Succeeds    20x    1s    Check for port established in netstat in testDevice    sgl.hex    4840
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${89}
    Wait Until Keyword Succeeds    15x    1s    Check DNP3 Command Status    ${1}    SUCCESS
    ${value}=    Read value from OPCUA simulator    2    6182 
    Should Be Equal As Numbers    ${value}    89
