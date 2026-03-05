*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Resource                opcuaServerMultipleClientResource.robot
Resource                ../../GlobalResources/HTTPrequest.robot

Suite Setup         Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND          Check whether Firmware is running
...    AND          Pull and tag docker image from repo    ${Modbus_sim}
...    AND          Pull and tag docker image from repo    opcuaclient:V1
...    AND          Pull and tag docker image from repo    opcuaclient_instance1:V1
...    AND          Pull and tag docker image from repo    opcuaclient_instance2:V1
Suite Teardown      Run Keywords     stop OPCUA Client simulator
...    AND          Close all connections

*** Variables ***
${opcua_endpointuriPN4900}                         opc.tcp://${DEV_IP}:4900

*** Variables ***
${OPCUAServer_read_conf_acceptall}                 ${OPCUAServer_SCTConf_DIR}/opcuaServer_read_acceptall.xml
${OPCUAServer_read_conf_rejectall}                 ${OPCUAServer_SCTConf_DIR}/opcuaServer_read_rejectall.xml
${OPCUAServer_read_conf_trustedcert}               ${OPCUAServer_SCTConf_DIR}/opcuaServer_read_trustedcert.xml
${OPCUAServer_read_conf_trustedcert_multiple}      ${OPCUAServer_SCTConf_DIR}/opcuaServer_read_trustedcertmultiple.xml
${OPCUAServer_read_conf_untrustedcert}             ${OPCUAServer_SCTConf_DIR}/opcuaServer_read_untrustedcert.xml
${modbus_configuration_zeros}                      ${Modbus_Simulator_Dir}/conf/reg_config_zeros.json
${OPCUAClient_simulator_ip}                        ${EXT_DEV_IP}
${OPCUAClient_simulator_port}                      8090
${OPCUAClient_simulator_port_instance1}            8091
${OPCUAClient_simulator_port_instance2}            8092
${OPCUAClient_simulator_port_instance3}            8093
${OPCUAClient_Base_URL}                            http://${OPCUAClient_simulator_ip}:${OPCUAClient_simulator_port}
${OPCUAClient_Base_URL_ins1}                       http://${OPCUAClient_simulator_ip}:${OPCUAClient_simulator_port_instance1}
${OPCUAClient_Base_URL_ins2}                       http://${OPCUAClient_simulator_ip}:${OPCUAClient_simulator_port_instance2}
${OPCUAClient_Base_URL_ins3}                       http://${OPCUAClient_simulator_ip}:${OPCUAClient_simulator_port_instance3}
${PN}                                              ${5683}

*** Test Cases ***
OpcuaServer-TrustList-MultipleClients
    [Tags]     protocol_opcuasx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator Multiple    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user Multiple    user    pass
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_read_conf_trustedcert_multiple}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapperMultiple.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client set security mode and security policy Multiple    1    1
    ...    AND    OPCUA Client simulator Connect Multiple
    [Teardown]    Run Keywords    Get Modbus Log
    ...    AND    stop modbus simulator
    ...    AND    fetch opcua log and check Leak  ignore_failure=${1}
    ...    AND    stop OPCUA Client simulator Multiple
    ...    AND    fetch address sanitizer logs
    Write value to Modbus simulator    ${3}    ${0}     414C CCCD            # 12.8
    Write value to Modbus simulator    ${3}    ${2}     40C0 B5E3 D70A 3D71  # 8555.78
    Write value to Modbus simulator    ${3}    ${6}     1320                 # 4896
    Write value to Modbus simulator    ${3}    ${7}     0033 3354            # 3355476
    Sleep    2s
    ${Read_float}=     OPCUA Client simulator read Multiple    ${19}    urn:kalkitech:UaServer:Model    ${OPCUAClient_Base_URL} 
    Set Suite Variable    ${Read_float}
    ${Read_double}=    OPCUA Client simulator read Multiple    ${21}    urn:kalkitech:UaServer:Model    ${OPCUAClient_Base_URL_ins1}
    Set Suite Variable    ${Read_double}
    ${Read_UInt16}=    OPCUA Client simulator read Multiple    ${23}    urn:kalkitech:UaServer:Model    ${OPCUAClient_Base_URL_ins2}
    Set Suite Variable    ${Read_UInt16}
    ${Read_UInt32}=    OPCUA Client simulator read Multiple    ${25}    urn:kalkitech:UaServer:Model    ${OPCUAClient_Base_URL_ins2}
    Set Suite Variable    ${Read_UInt32}
    OPCUA Client simulator Disconnect

OpcuaServer-TrustList-MultipleClients-Read-Float
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_float}     ${12.8}    ${1}
OpcuaServer-TrustList-MultipleClients-Read-Double
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_double}    ${8555.78}
OpcuaServer-TrustList-MultipleClients-Read-UInt16
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_UInt16}    ${4896}
OpcuaServer-TrustList-MultipleClients-Read-UInt32
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_UInt32}    ${3355476}