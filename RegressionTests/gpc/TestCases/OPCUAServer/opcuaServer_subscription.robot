*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Resource                ../../GlobalResources/HTTPrequest.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Pull and tag docker image from repo    ${OPCUAClient_image_name}
...    AND        Pull and tag docker image from repo    ${Modbus_sim}
Suite Teardown    Run Keywords     stop OPCUA Client simulator
...    AND        Close all connections

*** Variables ***
${OPCUAServer_read_conf}                           ${OPCUAServer_SCTConf_DIR}/opcuaServer_read.xml
${modbus_configuration_zeros}                      ${Modbus_Simulator_Dir}/conf/reg_config_zeros.json
*** Keywords ***
*** Test Cases ***

OpcuaServer-OpcuaObjects-Subscription
    [Tags]    protocol_opcuasx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    user    pass
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_read_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz          
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions

    ${sub_bool_val}=     Create List    ${False}    ${True}     ${False}    ${True}
    ${sub_byte_val}=     Create List    ${0}        ${255}      ${0}        ${1}    
    ${sub_float_val}=    Create List    ${0.0}      ${12.800000190734863}   ${13.800000190734863}    ${14.800000190734863}
    ${sub_sbyte_val}=    Create List    ${0}        ${-1}       ${0}    ${1}    
    ${sub_int16_val}=    Create List    ${0}        ${-10}      ${0}    ${10}
    ${sub_int32_val}=    Create List    ${0}        ${-20}      ${0}    ${20}
    ${sub_double_val}=   Create List    ${0.0}      ${8555.78}    ${9067.78}    ${9579.78}
    ${sub_uint16_val}=   Create List    ${0}        ${4896}       ${4897}       ${4898}
    ${sub_uint32_val}=   Create List    ${0}        ${3355476}    ${3355477}    ${3355478}
    Set Suite Variable    ${sub_bool_val}
    Set Suite Variable    ${sub_byte_val}
    Set Suite Variable    ${sub_float_val}
    Set Suite Variable    ${sub_sbyte_val}
    Set Suite Variable    ${sub_int16_val}
    Set Suite Variable    ${sub_int32_val} 
    Set Suite Variable    ${sub_double_val}
    Set Suite Variable    ${sub_uint16_val}
    Set Suite Variable    ${sub_uint32_val}
    OPCUA Client simulator subscribe    ${19}    urn:kalkitech:UaServer:Model
    OPCUA Client simulator subscribe    ${21}    urn:kalkitech:UaServer:Model
    OPCUA Client simulator subscribe    ${23}    urn:kalkitech:UaServer:Model
    OPCUA Client simulator subscribe    ${25}    urn:kalkitech:UaServer:Model
    OPCUA Client simulator subscribe    ${27}    urn:kalkitech:UaServer:Model
    OPCUA Client simulator subscribe    ${29}    urn:kalkitech:UaServer:Model
    OPCUA Client simulator subscribe    ${31}    urn:kalkitech:UaServer:Model
    OPCUA Client simulator subscribe    ${33}    urn:kalkitech:UaServer:Model
    OPCUA Client simulator subscribe    ${35}    urn:kalkitech:UaServer:Model
    Sleep    2
    Write value to Modbus simulator    ${3}    ${0}     414C CCCD
    Sleep    2
    Write value to Modbus simulator    ${3}    ${0}     415C CCCD
    Sleep    2
    Write value to Modbus simulator    ${3}    ${0}     416C CCCD
    Sleep    2
    Write value to Modbus simulator    ${3}    ${2}     40C0 B5E3 D70A 3D71
    Sleep    2
    Write value to Modbus simulator    ${3}    ${2}     40C1 B5E3 D70A 3D71
    Sleep    2
    Write value to Modbus simulator    ${3}    ${2}     40C2 B5E3 D70A 3D71
    Sleep    2
    Write value to Modbus simulator    ${3}    ${6}     1320
    Sleep    2
    Write value to Modbus simulator    ${3}    ${6}     1321
    Sleep    2
    Write value to Modbus simulator    ${3}    ${6}     1322
    Sleep    2
    Write value to Modbus simulator    ${3}    ${7}     0033 3354
    Sleep    2
    Write value to Modbus simulator    ${3}    ${7}     0033 3355
    Sleep    2
    Write value to Modbus simulator    ${3}    ${7}     0033 3356
    Sleep    2
    Write value to Modbus simulator    ${3}    ${9}     FFF6
    Sleep    2
    Write value to Modbus simulator    ${3}    ${9}     0000
    Sleep    2
    Write value to Modbus simulator    ${3}    ${9}     000A
    Sleep    2
    Write value to Modbus simulator    ${3}    ${10}    FFFF FFEC
    Sleep    2
    Write value to Modbus simulator    ${3}    ${10}    0000 0000
    Sleep    2
    Write value to Modbus simulator    ${3}    ${10}    0000 0014
    Sleep    2
    Write value to Modbus simulator    ${3}    ${12}    00FF
    Sleep    2
    Write value to Modbus simulator    ${3}    ${12}    0100
    Sleep    2
    Write value to Modbus simulator    ${3}    ${12}    0101
    Sleep    2
    Write value to Modbus simulator    ${3}    ${13}    00FF
    Sleep    2
    Write value to Modbus simulator    ${3}    ${13}    0100
    Sleep    2
    Write value to Modbus simulator    ${3}    ${13}    0101
    Sleep    2
    Write value to Modbus simulator    ${1}    ${0}     1
    Sleep    2
    Write value to Modbus simulator    ${1}    ${0}     0
    Sleep    2
    Write value to Modbus simulator    ${1}    ${0}     1
    Sleep    2
    OPCUA Client simulator Disconnect
    ${resp}=    OPCUA Client simulator get sub point data change list
    ${resp}=    Decode Bytes To String    ${resp}    UTF-8
    ${resp}=    Convert String to JSON    ${resp}
    ${sub_float}=     Get From Dictionary    ${resp}    19 
    Set Suite Variable    ${sub_float}
    ${sub_double}=    Get From Dictionary    ${resp}    21
    Set Suite Variable    ${sub_double}
    ${sub_UInt16}=    Get From Dictionary    ${resp}    23
    Set Suite Variable    ${sub_UInt16}
    ${sub_UInt32}=    Get From Dictionary    ${resp}    25
    Set Suite Variable    ${sub_UInt32}
    ${sub_Int16}=     Get From Dictionary    ${resp}    27
    Set Suite Variable    ${sub_Int16}
    ${sub_Int32}=     Get From Dictionary    ${resp}    29
    Set Suite Variable    ${sub_Int32}
    ${sub_Byte}=      Get From Dictionary    ${resp}    31
    Set Suite Variable    ${sub_Byte}
    ${sub_SByte}=     Get From Dictionary    ${resp}    33
    Set Suite Variable    ${sub_SByte}
    ${sub_Bool}=      Get From Dictionary    ${resp}    35
    Set Suite Variable    ${sub_Bool}

OpcuaServer-OpcuaObjects-Subscription-Float
    [Tags]    protocol_opcuasx
    Lists Should Be Equal   ${sub_float}     ${sub_float_val}

OpcuaServer-OpcuaObjects-Subscription-Boolean
    [Tags]    protocol_opcuasx
    Lists Should Be Equal   ${sub_Bool}      ${sub_bool_val}

OpcuaServer-OpcuaObjects-Subscription-Double
    [Tags]    protocol_opcuasx
    Lists Should Be Equal   ${sub_double}    ${sub_double_val}

OpcuaServer-OpcuaObjects-Subscription-UInt16
    [Tags]    protocol_opcuasx
    Lists Should Be Equal   ${sub_UInt16}    ${sub_uint16_val}

OpcuaServer-OpcuaObjects-Subscription-UInt32
    [Tags]    protocol_opcuasx
    Lists Should Be Equal   ${sub_UInt32}    ${sub_uint32_val}

OpcuaServer-OpcuaObjects-Subscription-Int16
    [Tags]    protocol_opcuasx
    Lists Should Be Equal   ${sub_Int16}     ${sub_int16_val}

OpcuaServer-OpcuaObjects-Subscription-Int32
    [Tags]    protocol_opcuasx
    Lists Should Be Equal   ${sub_Int32}     ${sub_int32_val}

OpcuaServer-OpcuaObjects-Subscription-Byte
    [Tags]    protocol_opcuasx
    Lists Should Be Equal   ${sub_Byte}      ${sub_byte_val}   

OpcuaServer-OpcuaObjects-Subscription-SByte
    [Tags]    protocol_opcuasx
    Lists Should Be Equal   ${sub_SByte}      ${sub_sbyte_val}