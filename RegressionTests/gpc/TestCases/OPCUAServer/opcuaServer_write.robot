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

OpcuaServer-OpcuaObjects-Write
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

    Run Keyword And Continue On Failure    OPCUA Client simulator write    ${20}    urn:kalkitech:UaServer:Model    ${12.8}
    Run Keyword And Continue On Failure    OPCUA Client simulator write    ${22}    urn:kalkitech:UaServer:Model    ${8555.78}
    Run Keyword And Continue On Failure    OPCUA Client simulator write    ${24}    urn:kalkitech:UaServer:Model    ${4896}
    Run Keyword And Continue On Failure    OPCUA Client simulator write    ${26}    urn:kalkitech:UaServer:Model    ${3355476}
    Run Keyword And Continue On Failure    OPCUA Client simulator write    ${28}    urn:kalkitech:UaServer:Model    ${-1}
    Run Keyword And Continue On Failure    OPCUA Client simulator write    ${30}    urn:kalkitech:UaServer:Model    ${-1}
    Run Keyword And Continue On Failure    OPCUA Client simulator write    ${32}    urn:kalkitech:UaServer:Model    ${255}
    Run Keyword And Continue On Failure    OPCUA Client simulator write    ${34}    urn:kalkitech:UaServer:Model    ${-1}
    Run Keyword And Continue On Failure    OPCUA Client simulator write    ${36}    urn:kalkitech:UaServer:Model    ${1}
    Sleep    2s

    ${Read_float}=    Read value from Modbus simulator    ${3}    ${0}    ${2}
    Set Suite Variable    ${Read_float}
    ${Read_double}=    Read value from Modbus simulator    ${3}    ${2}    ${4}
    Set Suite Variable    ${Read_double}
    ${Read_UInt16}=    Read value from Modbus simulator    ${3}    ${6}    ${1}
    Set Suite Variable    ${Read_UInt16}
    ${Read_UInt32}=    Read value from Modbus simulator    ${3}    ${7}    ${2}
    Set Suite Variable    ${Read_UInt32}
    ${Read_Int16}=    Read value from Modbus simulator    ${3}    ${9}    ${1}
    Set Suite Variable    ${Read_Int16}
    ${Read_Int32}=    Read value from Modbus simulator    ${3}    ${10}    ${2}
    Set Suite Variable    ${Read_Int32}
    ${Read_Byte}=    Read value from Modbus simulator    ${3}    ${12}    ${1}
    Set Suite Variable    ${Read_Byte}
    ${Read_SByte}=    Read value from Modbus simulator    ${3}    ${13}    ${1}
    Set Suite Variable    ${Read_SByte}
    ${Read_Bool}=    Read value from Modbus simulator    ${1}    ${0}    ${1}
    Set Suite Variable    ${Read_Bool}

    OPCUA Client simulator Disconnect

OpcuaServer-OpcuaObjects-Write-Float
    [Tags]    protocol_opcuasx
    ${val}=    Hex register 2 actual value    ${Read_float}    ${3}    ${2}    float_double=f
    ${val}=    Convert to Number    ${val}    1
    should be equal    ${12.8}    ${val}
OpcuaServer-OpcuaObjects-Write-UInt16
    [Tags]    protocol_opcuasx
    ${val}=    Hex register 2 actual value    ${Read_UInt16}    ${3}    ${1}
    should be equal    ${val}    ${4896}
OpcuaServer-OpcuaObjects-Write-UInt32
    [Tags]    protocol_opcuasx
    ${val}=    Hex register 2 actual value    ${Read_UInt32}    ${3}    ${2}
    should be equal    ${val}    ${3355476}
OpcuaServer-OpcuaObjects-Write-Int16
    [Tags]    protocol_opcuasx
    ${val}=    Hex register 2 actual value   ${Read_Int16}    ${3}    ${1}    signed=${TRUE}
    should be equal    ${val}    ${-1}
OpcuaServer-OpcuaObjects-Write-Int32
    [Tags]    protocol_opcuasx
    ${val}=    Hex register 2 actual value   ${Read_Int32}    ${3}    ${2}    signed=${TRUE}
    should be equal    ${val}    ${-1}
OpcuaServer-OpcuaObjects-Write-Byte
    [Tags]    protocol_opcuasx
    ${val}=    Hex register 2 actual value   ${Read_Byte}    ${3}    ${1}
    should be equal    ${val}    ${255}
OpcuaServer-OpcuaObjects-Write-SByte
    [Tags]    protocol_opcuasx
    ${val}=    Hex register 2 actual value   ${Read_SByte}    ${3}    ${1}    signed=${TRUE}
    should be equal    ${val}    ${-1}
OpcuaServer-OpcuaObjects-Write-Boolean
    [Tags]    protocol_opcuasx
    ${val}=    Hex register 2 actual value   ${Read_Bool}    ${1}    ${1}    single_indication=${TRUE}
    should be equal    ${val}    ${1}