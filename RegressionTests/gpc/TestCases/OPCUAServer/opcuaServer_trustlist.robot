*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Resource                ../../GlobalResources/HTTPrequest.robot

Suite Setup         Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND          Check whether Firmware is running
...    AND          Pull and tag docker image from repo    ${OPCUAClient_image_name}
...    AND          Pull and tag docker image from repo    ${Modbus_sim}
Suite Teardown      Run Keywords     stop OPCUA Client simulator
...    AND          Close all connections

*** Variables ***
${opcua_endpointuriPN4900}                         opc.tcp://${DEV_IP}:4900

*** Variables ***
${OPCUAServer_read_conf_acceptall}                 ${OPCUAServer_SCTConf_DIR}/opcuaServer_read_acceptall.xml
${OPCUAServer_read_conf_rejectall}                 ${OPCUAServer_SCTConf_DIR}/opcuaServer_read_rejectall.xml
${OPCUAServer_read_conf_trustedcert}               ${OPCUAServer_SCTConf_DIR}/opcuaServer_read_trustedcert.xml
${OPCUAServer_read_conf_untrustedcert}             ${OPCUAServer_SCTConf_DIR}/opcuaServer_read_untrustedcert.xml
${modbus_configuration_zeros}                      ${Modbus_Simulator_Dir}/conf/reg_config_zeros.json
${PN}                                              ${5683}

*** Keywords ***
*** Test Cases ***
OpcuaServer-TrustList-AcceptAllCertificate
    [Tags]    protocol_opcuasx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    user    pass
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_read_conf_acceptall}    Node_2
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
    Write value to Modbus simulator    ${3}    ${7}     0033 3354            # 3355476
    Sleep    2s
    ${Read_float}=     OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_float}
    ${Read_UInt32}=    OPCUA Client simulator read    ${25}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_UInt32}
    OPCUA Client simulator Disconnect

OpcuaServer-TrustList-AcceptAllCertificate-Read-Float
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_float}    ${12.8}    ${1}

OpcuaServer-TrustList-AcceptAllCertificate-Read-UInt32
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_UInt32}    ${3355476}

OpcuaServer-TrustList-noCertificatesAdded
    [Tags]     protocol_opcuasx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    user    pass
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_read_conf_rejectall}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client set security mode and security policy    1    1
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Get_Traff_Monitor_log_opcua_and_verify    ${1}    ${DEV_IP}
    OPCUA Client simulator Disconnect

OpcuaServer-TrustList-UnTrustedCertificates
    [Tags]     protocol_opcuasx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    user    pass
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_read_conf_untrustedcert}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper_WrongCerts.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client set security mode and security policy    1    1
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Get_Traff_Monitor_log_opcua_and_verify    ${1}    ${DEV_IP}
    OPCUA Client simulator Disconnect

OpcuaServer-TrustList-TrustedCertificates
    [Tags]     protocol_opcuasx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    user    pass
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_read_conf_trustedcert}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper_CorrectCerts.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client set security mode and security policy    1    1
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Write value to Modbus simulator    ${3}    ${0}     414C CCCD            # 12.8
    Write value to Modbus simulator    ${3}    ${7}     0033 3354            # 3355476
    Sleep    2s
    ${Read_float}=     OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_float}
    ${Read_UInt32}=    OPCUA Client simulator read    ${25}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_UInt32}
    OPCUA Client simulator Disconnect

OpcuaServer-TrustList-TrustedCertificates-Read-Float
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_float}    ${12.8}    ${1}

OpcuaServer-TrustList-TrustedCertificates-Read-UInt32
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_UInt32}    ${3355476}

OpcuaServer-TrustList-ConnectAfterTrusting
    [Tags]    protocol_opcuasx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    user    pass
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_read_conf_rejectall}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client set security mode and security policy    1    1
    ...    AND    OPCUA Client simulator Connect
    
    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Get_Traff_Monitor_log_opcua_and_verify    ${1}    ${DEV_IP}
    OPCUA Client simulator Disconnect
    Create Directory      ${OPCUAServer_File_DIR}/certificateBundles
    DCCP Connect    ${DEV_IP}    ${PN}
    ${ret}=    GetCoAPFile    25    ${OPCUAServer_File_DIR}/certificateBundles/Untrusted.tar.gz
    DCCP Disconnect 
    extract_tarfile    ${OPCUAServer_File_DIR}/certificateBundles/Untrusted.tar.gz    ${OPCUAServer_File_DIR}/certificateBundles/BundleExtracted/
    ${paths}=    OS.List Directory    ${OPCUAServer_File_DIR}/certificateBundles/BundleExtracted/    CH_*.der
    Set Modbus ip in configuration file    ${OPCUAServer_read_conf_untrustedcert}    Node_2 
    Add Certificate Name to xml       ${test_config_file}    ${paths}[0]
    Modify and Put Config in Bundle and Download Configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/certificateBundles/BundleExtracted/    ${paths}[0]    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper_WrongCerts.tar.gz
    Apply configuration
    Sleep    5s
    OPCUA Client simulator Connect
    Write value to Modbus simulator    ${3}    ${6}     1320                 # 4896
    Write value to Modbus simulator    ${3}    ${9}     FFFF                 # -1
    Sleep    5s
    ${Read_UInt16}=    OPCUA Client simulator read    ${23}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_UInt16}
    ${Read_Int16}=     OPCUA Client simulator read    ${27}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_Int16}
    OPCUA Client simulator Disconnect

OpcuaServer-TrustList-ConnectAfterTrusting-Read-UInt16
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_UInt16}    ${4896}

OpcuaServer-TrustList-ConnectAfterTrusting-Read-Int16
    [Tags]    protocol_opcuasx
    Check Value received from OPCUA Server    ${Read_Int16}    ${-1}