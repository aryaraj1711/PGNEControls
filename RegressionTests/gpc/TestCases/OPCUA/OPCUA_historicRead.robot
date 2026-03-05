*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 MQTTLibrary
Library                 Collections
Library                 JSONLibrary

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Pull and tag docker image from repo    ${OPCUA_simulator}
Suite Teardown    Run Keywords     stop OPCUA simulator
...    AND        Close all connections

*** Variables ***
${OPCUA_read_conf}                               ${OPCUA_SCTConf_DIR}/opcua_hread.xml
${numberOfPoints}                                ${22}

*** Keywords ***
triggering value changes
    Write value to OPCUA simulator    2    6001    ${10.6}
    Write value to OPCUA simulator    2    6195    ${12346}
    Write value to OPCUA simulator    2    6153    false
    Write value to OPCUA simulator    2    6200    ${223}
    Write value to OPCUA simulator    2    6207    ${13}
    Write value to OPCUA simulator    2    6201    ${-233334}
    Write value to OPCUA simulator    2    6203    ${-31}
    Write value to OPCUA simulator    2    6205    ${77871}
    Write value to OPCUA simulator    2    6182    ${23.334}
    Write value to OPCUA simulator    2    6211    ${222234455}
    Write value to OPCUA simulator    2    6212    ${-222144}

    Write value to OPCUA simulator    2    6001    ${10.7}
    Write value to OPCUA simulator    2    6195    ${12347}
    Write value to OPCUA simulator    2    6153    true
    Write value to OPCUA simulator    2    6200    ${224}
    Write value to OPCUA simulator    2    6207    ${14}
    Write value to OPCUA simulator    2    6201    ${-233335}
    Write value to OPCUA simulator    2    6203    ${-32}
    Write value to OPCUA simulator    2    6205    ${77872}
    Write value to OPCUA simulator    2    6182    ${24.334}
    Write value to OPCUA simulator    2    6211    ${222234456}
    Write value to OPCUA simulator    2    6212    ${-222145}

    Write value to OPCUA simulator    2    6001    ${11.5}
    Write value to OPCUA simulator    2    6195    ${12348}
    Write value to OPCUA simulator    2    6153    false
    Write value to OPCUA simulator    2    6200    ${225}
    Write value to OPCUA simulator    2    6207    ${15}
    Write value to OPCUA simulator    2    6201    ${-233336}
    Write value to OPCUA simulator    2    6203    ${-33}
    Write value to OPCUA simulator    2    6205    ${77873}
    Write value to OPCUA simulator    2    6182    ${25.334}
    Write value to OPCUA simulator    2    6211    ${222234457}
    Write value to OPCUA simulator    2    6212    ${-222146}

    Write value to OPCUA simulator    2    6001    ${11.6}
    Write value to OPCUA simulator    2    6195    ${12349}
    Write value to OPCUA simulator    2    6153    true
    Write value to OPCUA simulator    2    6200    ${226}
    Write value to OPCUA simulator    2    6207    ${16}
    Write value to OPCUA simulator    2    6201    ${-233337}
    Write value to OPCUA simulator    2    6203    ${-34}
    Write value to OPCUA simulator    2    6205    ${77874}
    Write value to OPCUA simulator    2    6182    ${26.334}
    Write value to OPCUA simulator    2    6211    ${222234458}
    Write value to OPCUA simulator    2    6212    ${-222147}

Historise Nodes
    Historise Node in OPCUA simulator    2    6001
    Historise Node in OPCUA simulator    2    6195
    Historise Node in OPCUA simulator    2    6153
    Historise Node in OPCUA simulator    2    6200
    Historise Node in OPCUA simulator    2    6207
    Historise Node in OPCUA simulator    2    6201
    Historise Node in OPCUA simulator    2    6203
    Historise Node in OPCUA simulator    2    6205
    Historise Node in OPCUA simulator    2    6182
    Historise Node in OPCUA simulator    2    6211
    Historise Node in OPCUA simulator    2    6212

remove value from msg
    [Arguments]    ${message}    ${tagId}    ${desc}    ${recevdvalue}
    FOR    ${msg_str}    IN    @{message}
        ${msg}=    evaluate    json.loads('''${msg_str}''')    json
        ${GENPOINT}=    Get From Dictionary    ${msg}    GENPOINT
        ${msg_tagid}=    Get From Dictionary    ${GENPOINT}[0]    Tag Id
        ${msg_desc}=    Get From Dictionary    ${GENPOINT}[0]    Description
        ${msg_val}=    Get From Dictionary    ${GENPOINT}[0]    Value
        ${qulty_val}=    Get From Dictionary    ${GENPOINT}[0]    Quality
        Run Keyword If    '${tagId}'=='${msg_tagid}' and '${desc}'=='${msg_desc}' and '${recevdvalue}'=='${msg_val}'    Run Keywords    Remove Values From List    ${message}    ${msg_str}
        ...    AND    Return from keyword    ${message}
    END
    [Return]    ${message}

Check Publish Tag Values
    [Arguments]    ${jsonstring}    ${tagpath}    ${value}
    Log     ${jsonstring}       
    ${json}=    Convert String to JSON    ${jsonstring}
    ${jsonval}=    Get Value From Json    ${json}    ${tagpath}
    Should be equal As Numbers    ${jsonval}[0]    ${value}



*** Test Cases ***

OpcuaClient-OpcuaObjects-HistoricValue
    [Tags]    protocol_opcuamx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    fetch opcua and gpc logs also check Leak any
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    ${recvdMsg0}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    start OPCUA simulator
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Length should be    ${recvdMsg0}    ${1}
    Log     ${recvdMsg0}
    Check Publish Tag Values    ${recvdMsg0}[0]    $.GENPOINT[-1].Value    ${1}
    MQTTLibrary.Unsubscribe    topic=opcua/1
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${55}
    Log to Console    Subscribing...
    Historise Nodes
    triggering value changes
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Length should be    ${recvdMsg}    ${55}
    Should Not Be Empty    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    Set Suite Variable    ${recvdMsg}
    MQTTLibrary.Unsubscribe    topic=opcua/1
    ${recvdMsg1}=    MQTTLibrary.Subscribe    topic=opcua/1    qos=${0}    timeout=${0}    limit=${44}
    triggering value changes
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Length should be    ${recvdMsg1}    ${44}
    Should Not Be Empty    ${recvdMsg1}
    Log    ${recvdMsg1}    repr=True
    Set Suite Variable    ${recvdMsg1}


OpcuaClient-OpcuaObjects-HistoricValue-Float-Initial
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     float    History Value
    should be equal    ${recevdvalue}    ${10.1}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    float    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     float    History Value
    should be equal    ${recevdvalue}    ${10.6}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    float    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     float    History Value
    should be equal    ${recevdvalue}    ${10.7}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    float    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     float    History Value
    should be equal    ${recevdvalue}    ${11.5}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    float    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     float    History Value
    should be equal    ${recevdvalue}    ${11.6}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    float    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

OpcuaClient-OpcuaObjects-HistoricValue-Boolean-Initial
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     boolean    History Value
    should be equal    ${recevdvalue}    ${TRUE}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    boolean    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     boolean    History Value
    should be equal    ${recevdvalue}    ${FALSE}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    boolean    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     boolean    History Value
    should be equal    ${recevdvalue}    ${TRUE}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    boolean    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     boolean    History Value
    should be equal    ${recevdvalue}    ${FALSE}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    boolean    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     boolean    History Value
    should be equal    ${recevdvalue}    ${TRUE}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    boolean    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

OpcuaClient-OpcuaObjects-HistoricValue-Double-Initial
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     double    History Value
    should be equal    ${recevdvalue}    ${500.2}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    double    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     double    History Value
    should be equal    ${recevdvalue}    ${23.334}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    double    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     double    History Value
    should be equal    ${recevdvalue}    ${24.334}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    double    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     double    History Value
    should be equal    ${recevdvalue}    ${25.334}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    double    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     double    History Value
    should be equal    ${recevdvalue}    ${26.334}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    double    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

OpcuaClient-OpcuaObjects-HistoricValue-UInt16-Initial
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint16    History Value
    should be equal    ${recevdvalue}    ${500}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    uint16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint16    History Value
    should be equal    ${recevdvalue}    ${12346}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    uint16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint16    History Value
    should be equal    ${recevdvalue}    ${12347}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    uint16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint16    History Value
    should be equal    ${recevdvalue}    ${12348}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    uint16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint16    History Value
    should be equal    ${recevdvalue}    ${12349}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    uint16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

OpcuaClient-OpcuaObjects-HistoricValue-UInt32-Initial
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint32    History Value
    should be equal    ${recevdvalue}    ${200}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    uint32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint32    History Value
    should be equal    ${recevdvalue}    ${77871}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    uint32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint32    History Value
    should be equal    ${recevdvalue}    ${77872}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    uint32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint32    History Value
    should be equal    ${recevdvalue}    ${77873}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    uint32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint32    History Value
    should be equal    ${recevdvalue}    ${77874}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    uint32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

OpcuaClient-OpcuaObjects-HistoricValue-UInt64-Initial
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint64    History Value
    should be equal    ${recevdvalue}    ${600}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    uint64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint64    History Value
    should be equal    ${recevdvalue}    ${222234455}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    uint64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint64    History Value
    should be equal    ${recevdvalue}    ${222234456}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    uint64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint64    History Value
    should be equal    ${recevdvalue}    ${222234457}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    uint64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint64    History Value
    should be equal    ${recevdvalue}    ${222234458}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    uint64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

OpcuaClient-OpcuaObjects-HistoricValue-Int16-Initial
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int16    History Value
    should be equal    ${recevdvalue}    ${0}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    int16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int16    History Value
    should be equal    ${recevdvalue}    ${223}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    int16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int16    History Value
    should be equal    ${recevdvalue}    ${224}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    int16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int16    History Value
    should be equal    ${recevdvalue}    ${225}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    int16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int16    History Value
    should be equal    ${recevdvalue}    ${226}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    int16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

OpcuaClient-OpcuaObjects-HistoricValue-Int32-Initial
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int32    History Value
    should be equal    ${recevdvalue}    ${-12}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    int32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int32    History Value
    should be equal    ${recevdvalue}    ${-233334}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    int32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int32    History Value
    should be equal    ${recevdvalue}    ${-233335}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    int32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int32    History Value
    should be equal    ${recevdvalue}    ${-233336}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    int32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int32    History Value
    should be equal    ${recevdvalue}    ${-233337}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    int32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

OpcuaClient-OpcuaObjects-HistoricValue-Int64-Initial
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int64    History Value
    should be equal    ${recevdvalue}    ${-800}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    int64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int64    History Value
    should be equal    ${recevdvalue}    ${-222144}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    int64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int64    History Value
    should be equal    ${recevdvalue}    ${-222145}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    int64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int64    History Value
    should be equal    ${recevdvalue}    ${-222146}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    int64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     int64    History Value
    should be equal    ${recevdvalue}    ${-222147}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    int64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

OpcuaClient-OpcuaObjects-HistoricValue-Byte-Initial
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     byte    History Value
    should be equal    ${recevdvalue}    ${8}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    byte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     byte    History Value
    should be equal    ${recevdvalue}    ${13}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    byte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     byte    History Value
    should be equal    ${recevdvalue}    ${14}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    byte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     byte    History Value
    should be equal    ${recevdvalue}    ${15}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    byte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     byte    History Value
    should be equal    ${recevdvalue}    ${16}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    byte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

OpcuaClient-OpcuaObjects-HistoricValue-SByte-Initial
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     sbyte    History Value
    should be equal    ${recevdvalue}    ${-125}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    sbyte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     sbyte    History Value
    should be equal    ${recevdvalue}    ${-31}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    sbyte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     sbyte    History Value
    should be equal    ${recevdvalue}    ${-32}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    sbyte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     sbyte    History Value
    should be equal    ${recevdvalue}    ${-33}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    sbyte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     sbyte    History Value
    should be equal    ${recevdvalue}    ${-34}
    ${recvdMsg}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg}    sbyte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg}
    Log    ${recvdMsg}    repr=True

OpcuaClient-OpcuaObjects-HistoricValue-Float
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     float    History Value
    should be equal    ${recevdvalue}    ${10.6}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    float    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     float    History Value
    should be equal    ${recevdvalue}    ${10.7}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    float    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     float    History Value
    should be equal    ${recevdvalue}    ${11.5}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    float    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     float    History Value
    should be equal    ${recevdvalue}    ${11.6}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    float    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

OpcuaClient-OpcuaObjects-HistoricValue-Boolean
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     boolean    History Value
    should be equal    ${recevdvalue}    ${FALSE}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    boolean    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     boolean    History Value
    should be equal    ${recevdvalue}    ${TRUE}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    boolean    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     boolean    History Value
    should be equal    ${recevdvalue}    ${FALSE}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    boolean    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     boolean    History Value
    should be equal    ${recevdvalue}    ${TRUE}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    boolean    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

OpcuaClient-OpcuaObjects-HistoricValue-Double
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     double    History Value
    should be equal    ${recevdvalue}    ${23.334}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    double    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     double    History Value
    should be equal    ${recevdvalue}    ${24.334}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    double    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     double    History Value
    should be equal    ${recevdvalue}    ${25.334}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    double    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     double    History Value
    should be equal    ${recevdvalue}    ${26.334}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    double    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

OpcuaClient-OpcuaObjects-HistoricValue-UInt16
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     uint16    History Value
    should be equal    ${recevdvalue}    ${12346}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    uint16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     uint16    History Value
    should be equal    ${recevdvalue}    ${12347}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    uint16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     uint16    History Value
    should be equal    ${recevdvalue}    ${12348}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    uint16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     uint16    History Value
    should be equal    ${recevdvalue}    ${12349}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    uint16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

OpcuaClient-OpcuaObjects-HistoricValue-UInt32
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     uint32    History Value
    should be equal    ${recevdvalue}    ${77871}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    uint32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     uint32    History Value
    should be equal    ${recevdvalue}    ${77872}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    uint32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     uint32    History Value
    should be equal    ${recevdvalue}    ${77873}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    uint32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     uint32    History Value
    should be equal    ${recevdvalue}    ${77874}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    uint32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

OpcuaClient-OpcuaObjects-HistoricValue-UInt64
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     uint64    History Value
    should be equal    ${recevdvalue}    ${222234455}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    uint64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     uint64    History Value
    should be equal    ${recevdvalue}    ${222234456}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    uint64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     uint64    History Value
    should be equal    ${recevdvalue}    ${222234457}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    uint64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     uint64    History Value
    should be equal    ${recevdvalue}    ${222234458}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    uint64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

OpcuaClient-OpcuaObjects-HistoricValue-Int16
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     int16    History Value
    should be equal    ${recevdvalue}    ${223}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    int16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     int16    History Value
    should be equal    ${recevdvalue}    ${224}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    int16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     int16    History Value
    should be equal    ${recevdvalue}    ${225}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    int16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     int16    History Value
    should be equal    ${recevdvalue}    ${226}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    int16    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

OpcuaClient-OpcuaObjects-HistoricValue-Int32
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     int32    History Value
    should be equal    ${recevdvalue}    ${-233334}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    int32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     int32    History Value
    should be equal    ${recevdvalue}    ${-233335}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    int32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     int32    History Value
    should be equal    ${recevdvalue}    ${-233336}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    int32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     int32    History Value
    should be equal    ${recevdvalue}    ${-233337}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    int32    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

OpcuaClient-OpcuaObjects-HistoricValue-Int64
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     int64    History Value
    should be equal    ${recevdvalue}    ${-222144}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    int64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     int64    History Value
    should be equal    ${recevdvalue}    ${-222145}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    int64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     int64    History Value
    should be equal    ${recevdvalue}    ${-222146}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    int64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     int64    History Value
    should be equal    ${recevdvalue}    ${-222147}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    int64    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

OpcuaClient-OpcuaObjects-HistoricValue-Byte
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     byte    History Value
    should be equal    ${recevdvalue}    ${13}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    byte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     byte    History Value
    should be equal    ${recevdvalue}    ${14}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    byte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     byte    History Value
    should be equal    ${recevdvalue}    ${15}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    byte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     byte    History Value
    should be equal    ${recevdvalue}    ${16}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    byte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

OpcuaClient-OpcuaObjects-HistoricValue-SByte
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     sbyte    History Value
    should be equal    ${recevdvalue}    ${-31}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    sbyte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     sbyte    History Value
    should be equal    ${recevdvalue}    ${-32}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    sbyte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     sbyte    History Value
    should be equal    ${recevdvalue}    ${-33}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    sbyte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg1}     sbyte    History Value
    should be equal    ${recevdvalue}    ${-34}
    ${recvdMsg1}=    Run keyword If    ${recevdvalue} != ${None}    remove value from msg    ${recvdMsg1}    sbyte    History Value    ${recevdvalue}
    Set Suite Variable    ${recvdMsg1}
    Log    ${recvdMsg1}    repr=True
