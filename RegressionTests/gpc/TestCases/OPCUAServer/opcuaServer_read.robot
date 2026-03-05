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

OpcuaServer-OpcuaObjects-Read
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
    Write value to Modbus simulator    ${3}    ${0}     414C CCCD            # 12.8
    Write value to Modbus simulator    ${3}    ${2}     40C0 B5E3 D70A 3D71  # 8555.78
    Write value to Modbus simulator    ${3}    ${6}     1320                 # 4896
    Write value to Modbus simulator    ${3}    ${7}     0033 3354            # 3355476
    Write value to Modbus simulator    ${3}    ${9}     FFFF                 # -1
    Write value to Modbus simulator    ${3}    ${10}    FFFF FFFF            # -1
    Write value to Modbus simulator    ${3}    ${12}    00FF                 # 255
    Write value to Modbus simulator    ${3}    ${13}    00FF                 # -1
    Write value to Modbus simulator    ${1}    ${0}     1                    # True
    Sleep    2s
    ${Read_float}=     OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_float}
    ${Read_double}=    OPCUA Client simulator read    ${21}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_double}
    ${Read_UInt16}=    OPCUA Client simulator read    ${23}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_UInt16}
    ${Read_UInt32}=    OPCUA Client simulator read    ${25}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_UInt32}
    ${Read_Int16}=     OPCUA Client simulator read    ${27}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_Int16}
    ${Read_Int32}=     OPCUA Client simulator read    ${29}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_Int32}
    ${Read_Byte}=      OPCUA Client simulator read    ${31}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_Byte}
    ${Read_SByte}=     OPCUA Client simulator read    ${33}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_SByte}
    ${Read_Bool}=      OPCUA Client simulator read    ${35}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_Bool}
    OPCUA Client simulator Disconnect

OpcuaServer-OpcuaObjects-Read-Float
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_float}    ${12.8}    ${1}
OpcuaServer-OpcuaObjects-Read-Double
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_double}    ${8555.78}
OpcuaServer-OpcuaObjects-Read-UInt16
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_UInt16}    ${4896}
OpcuaServer-OpcuaObjects-Read-UInt32
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_UInt32}    ${3355476}
OpcuaServer-OpcuaObjects-Read-Int16
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_Int16}    ${-1}
OpcuaServer-OpcuaObjects-Read-Int32
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_Int32}    ${-1}
OpcuaServer-OpcuaObjects-Read-Byte
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_Byte}    ${255}
OpcuaServer-OpcuaObjects-Read-SByte
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_SByte}    ${-1}
OpcuaServer-OpcuaObjects-Read-Boolean
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_Bool}    ${True}