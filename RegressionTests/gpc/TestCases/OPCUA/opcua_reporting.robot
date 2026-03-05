*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 MQTTLibrary
Library                 Collections
Library                 String

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Pull and tag docker image from repo    ${OPCUA_simulator}
...    AND        start OPCUA simulator
...    AND        Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_conf}
...    AND        Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
...    AND        Apply configuration
...    AND        Check whether process port established    sgl.hex    1883
...    AND        MQTTLibrary.Connect    ${broker_address}

Test setup        Start_Traff_Monitor    ${1}    ${2}
Test Teardown     Run Keywords  fetch opcua and gpc logs also check Leak
...    AND        fetch address sanitizer logs
...    AND        Fetch Mosquitto Logs If Test Failed

Suite Teardown    Run Keywords     stop OPCUA simulator
...    AND        MQTTLibrary.disconnect
...    AND        Close all connections

*** Variables ***
${OPCUA_read_conf}                      ${OPCUA_SCTConf_DIR}/opcua_read.xml
${numberOfPoints}                       ${1}

*** Keywords ***
check if message should contain point
    [Arguments]    ${recvdMsg}    ${alias_name}    ${tagId}    ${desc}
    ${contain}=    Set Variable    ${FALSE}
    FOR    ${msg}    IN    @{recvdMsg}
        ${msg}=    evaluate    json.loads('''${msg}''')    json
        ${GENPOINT}=    Get From Dictionary    ${msg}    GENPOINT
        ${msg_alias}=    Get From Dictionary    ${GENPOINT}[0]    Alias Name
        ${msg_tagid}=    Get From Dictionary    ${GENPOINT}[0]    Tag Id
        ${msg_desc}=    Get From Dictionary    ${GENPOINT}[0]    Description
        ${msg_val}=    Get From Dictionary    ${GENPOINT}[0]    Value
        ${qulty_val}=    Get From Dictionary    ${GENPOINT}[0]    Quality
        ${contain}=    Run Keyword If    '${tagId}'=='${msg_tagid}' and '${desc}'=='${msg_desc}' and '${qulty_val}'=='0' and '${msg_alias}'=='${alias_name}'    set Variable    ${TRUE}
    END
    Run Keyword If    ${contain} is ${FALSE}    FAIL

*** Test Cases ***

OpcuaClient-OpcuaObjects-Subscription-Float
    [Tags]    protocol_opcuamx
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${1}
    Write value to OPCUA simulator    2    6001    ${10.5}
    sleep    8s
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    check if message should contain point    ${recvdMsg}   CH1N1PR33    float    subscription
    Should Not Be Empty    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}    float    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6001
    Should Be Equal    ${recevdvalue}    ${actualvalue}
    MQTTLibrary.Unsubscribe    topic=opcua/1
    

OpcuaClient-OpcuaObjects-Subscription-UInt16
    [Tags]    protocol_opcuamx
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${1}
    Write value to OPCUA simulator    2    6195    ${12345}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    check if message should contain point    ${recvdMsg}   CH1N1PR21    uint16    subscription
    Should Not Be Empty    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint16    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6195
    Should Be Equal    ${recevdvalue}    ${actualvalue}
    MQTTLibrary.Unsubscribe    topic=opcua/1

OpcuaClient-OpcuaObjects-Subscription-boolean
    [Tags]    protocol_opcuamx
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${1}
    Write value to OPCUA simulator    2    6153    false
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    check if message should contain point    ${recvdMsg}   CH1N1PR20    boolean    subscription
    Should Not Be Empty    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     boolean    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6153
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}
    MQTTLibrary.Unsubscribe    topic=opcua/1

OpcuaClient-OpcuaObjects-Subscription-Int16
    [Tags]    protocol_opcuamx
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${1}
    Write value to OPCUA simulator    2    6200    ${222}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    check if message should contain point    ${recvdMsg}   CH1N1PR24    int16    subscription
    Should Not Be Empty    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int16    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6200
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}
    MQTTLibrary.Unsubscribe    topic=opcua/1
    
OpcuaClient-OpcuaObjects-Subscription-Byte
    [Tags]    protocol_opcuamx
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${1}
    Write value to OPCUA simulator    2    6207    ${12}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    check if message should contain point    ${recvdMsg}   CH1N1PR26    byte    subscription
    Should Not Be Empty    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     byte    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6207
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}
    MQTTLibrary.Unsubscribe    topic=opcua/1
    
OpcuaClient-OpcuaObjects-Subscription-Int32
    [Tags]    protocol_opcuamx
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${1}
    Write value to OPCUA simulator    2    6201    ${-233333}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    check if message should contain point    ${recvdMsg}   CH1N1PR28    int32    subscription
    Should Not Be Empty    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int32    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6201
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}
    MQTTLibrary.Unsubscribe    topic=opcua/1
    
OpcuaClient-OpcuaObjects-Subscription-SByte
    [Tags]    protocol_opcuamx
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${1}
    Write value to OPCUA simulator    2    6203    ${-30}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    check if message should contain point    ${recvdMsg}   CH1N1PR30    sbyte    subscription
    Should Not Be Empty    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     sbyte    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6203
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}
    MQTTLibrary.Unsubscribe    topic=opcua/1
    
OpcuaClient-OpcuaObjects-Subscription-UInt32
    [Tags]    protocol_opcuamx
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${1}
    Write value to OPCUA simulator    2    6205    ${77878}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    check if message should contain point    ${recvdMsg}   CH1N1PR32    uint32    subscription
    Should Not Be Empty    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint32    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6205
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}
    MQTTLibrary.Unsubscribe    topic=opcua/1
    
OpcuaClient-OpcuaObjects-Subscription-Double
    [Tags]    protocol_opcuamx
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${1}
    Write value to OPCUA simulator    2    6182    ${22.334}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    check if message should contain point    ${recvdMsg}   CH1N1PR35    double    subscription
    Should Not Be Empty    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     double    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6182
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}
    MQTTLibrary.Unsubscribe    topic=opcua/1
    
OpcuaClient-OpcuaObjects-Subscription-UInt64
    [Tags]    protocol_opcuamx
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${1}
    Write value to OPCUA simulator    2    6211    ${222234455}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    check if message should contain point    ${recvdMsg}   CH1N1PR38    uint64    subscription
    Should Not Be Empty    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint64    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6211
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}
    MQTTLibrary.Unsubscribe    topic=opcua/1
    
OpcuaClient-OpcuaObjects-Subscription-Int64
    [Tags]    protocol_opcuamx
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${1}
    Write value to OPCUA simulator    2    6212    ${-222144}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    check if message should contain point    ${recvdMsg}   CH1N1PR39    int64    subscription
    Should Not Be Empty    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int64    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6212
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}
    MQTTLibrary.Unsubscribe    topic=opcua/1
    
OpcuaClient-OpcuaObjects-Subscription-ByteString
    [Tags]    protocol_opcuamx    not_ready
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${1}
    Write value to OPCUA simulator    2    6180    "b'DCBA'"
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    check if message should contain point    ${recvdMsg}   CH1N1PR37    bytestring    subscription
    Should Not Be Empty    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     bytestring    subscription
    ${actualvalue}=    Read value from OPCUA simulator    2    6180
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}
    MQTTLibrary.Unsubscribe    topic=opcua/1
    