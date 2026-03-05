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
${OPCUAServer_read_conf}                           ${OPCUAServer_SCTConf_DIR}/opcuaServer_multiple_nodeset.xml
${modbus_configuration_zeros}                      ${Modbus_Simulator_Dir}/conf/reg_config_zeros.json

*** Keywords ***
*** Test Cases ***

OpcuaServer-NodeSetXml-ImportMultipleNodeSet-DifferentNamespace-Read
    [Tags]     protocol_opcuasx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    user    pass
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_read_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapperMultipleNodeset.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions

    Write value to Modbus simulator    ${3}    ${6}     1320                 # 4896
    Write value to Modbus simulator    ${3}    ${7}     0033 3354            # 3355476
    Write value to Modbus simulator    ${3}    ${10}    FFFF FFFF            # -1
    Write value to Modbus simulator    ${3}    ${12}    00FF                 # 255
    Write value to Modbus simulator    ${1}    ${0}     1                    # True
    Sleep    2s
    ${Read_UInt16}=    OPCUA Client simulator read    ${6148}    http://opcfoundation.org/UA/Eumabois/
    Set Suite Variable    ${Read_UInt16}
    ${Read_UInt32}=    OPCUA Client simulator read    ${6065}    http://opcfoundation.org/UA/Eumabois/
    Set Suite Variable    ${Read_UInt32}
    ${Read_Int32}=     OPCUA Client simulator read    ${6009}    http://opcfoundation.org/UA/DI/
    Set Suite Variable    ${Read_Int32}
    ${Read_Byte}=      OPCUA Client simulator read    ${6005}    http://opcfoundation.org/UA/Machinery/
    Set Suite Variable    ${Read_Byte}
    ${Read_Bool}=      OPCUA Client simulator read    ${6195}    http://opcfoundation.org/UA/Eumabois/
    Set Suite Variable    ${Read_Bool}
    OPCUA Client simulator Disconnect

OpcuaServer-NodeSetXml-ImportMultipleNodeSet-DifferentNamespace-Read-UInt16
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_UInt16}    ${4896}
OpcuaServer-NodeSetXml-ImportMultipleNodeSet-DifferentNamespace-Read-UInt32
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_UInt32}    ${3355476}
OpcuaServer-NodeSetXml-ImportMultipleNodeSet-DifferentNamespace-Read-Int32
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_Int32}    ${-1}
OpcuaServer-NodeSetXml-ImportMultipleNodeSet-DifferentNamespace-Read-Byte
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_Byte}    ${255}
OpcuaServer-NodeSetXml-ImportMultipleNodeSet-DifferentNamespace-Read-Boolean
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_Bool}    ${True}

