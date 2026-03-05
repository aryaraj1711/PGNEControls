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
${opcua_endpointuriPN4900}                         opc.tcp://${DEV_IP}:4900
${OPCUAServer_portNumber_conf}                     ${OPCUAServer_SCTConf_DIR}/opcuaServer_portNumber.xml
${OPCUAServer_sessionsecurity_conf}                ${OPCUAServer_SCTConf_DIR}/opcuaServer_SessionSecurity.xml
${OPCUAServer_user_conf}                           ${OPCUAServer_SCTConf_DIR}/opcuaServer_wrong_user.xml
${OPCUAServer_anon_conf}                           ${OPCUAServer_SCTConf_DIR}/opcuaServer_Anonymous.xml
${OPCUAServer_usr_pwd_none_conf}                   ${OPCUAServer_SCTConf_DIR}/opcuaServer_usr-pwd-none-added.xml
${modbus_configuration_zeros}                      ${Modbus_Simulator_Dir}/conf/reg_config_zeros.json

*** Test Cases ***
OpcuaServer-Portnumber
    [Tags]    protocol_opcuasx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${opcua_endpointuriPN4900}
    ...    AND    OPCUA Client simulator set user    user    pass
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_portNumber_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    4900
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Write value to Modbus simulator    ${3}    ${0}     414C CCCD            # 12.8
    Sleep    2s
    ${Read_float}=     OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Set test variable    ${Read_float}
    OPCUA Client simulator Disconnect
    Check Value received from OPCUA Server    ${Read_float}    ${12.8}    ${1}

OpcuaServer-MessageSecurityMode-None                    #Message Security: None (Enabled)
    [Tags]    protocol_opcuasx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_sessionsecurity_conf}    Node_2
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
    Sleep    2s
    ${Read_float}=     OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Set test variable    ${Read_float}
    OPCUA Client simulator Disconnect
    Check Value received from OPCUA Server    ${Read_float}    ${12.8}    ${1}

OpcuaServer-SecurityPolicy-Basic256Sha256               #Anonymous,Sign,Basic256Sha256
    [Tags]    protocol_opcuasx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_sessionsecurity_conf}    Node_2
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
    Write value to Modbus simulator    ${3}    ${0}     414C CCCD            # 12.8
    Sleep    2s
    ${Read_float}=     OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Set test variable    ${Read_float}
    OPCUA Client simulator Disconnect
    Check Value received from OPCUA Server    ${Read_float}    ${12.8}    ${1}

OpcuaServer-SecurityPolicy-Basic256(deprecated)         #Anonymous,SignAndEncrypt,Basic256
    [Tags]    protocol_opcuasx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_sessionsecurity_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client set security mode and security policy    2    2
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Write value to Modbus simulator    ${3}    ${0}     414C CCCD            # 12.8
    Sleep    2s
    ${Read_float}=     OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Set test variable    ${Read_float}
    OPCUA Client simulator Disconnect
    Check Value received from OPCUA Server    ${Read_float}    ${12.8}    ${1}

OpcuaServer-SecurityPolicy-Basic128Rsa15(deprecated)    #User/Password,SignAndEncrypt,Basic128Rsa15(deprecated)
    [Tags]    protocol_opcuasx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    user    pass
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_sessionsecurity_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client set security mode and security policy    2    3
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Write value to Modbus simulator    ${3}    ${0}     414C CCCD            # 12.8
    Sleep    2s
    ${Read_float}=     OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Set test variable    ${Read_float}
    OPCUA Client simulator Disconnect
    Check Value received from OPCUA Server    ${Read_float}    ${12.8}    ${1}

OpcuaServer-SecurityPolicy-AppInstanceCertificate       #User/Password,SignAndEncrypt,Basic256Sha256
    [Tags]    protocol_opcuasx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    user    pass
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_sessionsecurity_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client set security mode and security policy    2    1
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Write value to Modbus simulator    ${3}    ${0}     414C CCCD            # 12.8
    Sleep    2s
    ${Read_float}=     OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Set test variable    ${Read_float}
    OPCUA Client simulator Disconnect
    Check Value received from OPCUA Server    ${Read_float}    ${12.8}    ${1}

OpcuaServer-SessionSecurity-None                        #Anonymous,Sign,Basic128Rsa15(deprecated)
    [Tags]    protocol_opcuasx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_sessionsecurity_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client set security mode and security policy    1    3
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Write value to Modbus simulator    ${3}    ${0}     414C CCCD            # 12.8
    Sleep    2s
    ${Read_float}=     OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Set test variable    ${Read_float}
    OPCUA Client simulator Disconnect
    Check Value received from OPCUA Server    ${Read_float}    ${12.8}    ${1}

OpcuaServer-SessionSecurity-Server-Username/Password-And-Anonymous-Client-Connect-Anonymous
    [Tags]    protocol_opcuasx               
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_sessionsecurity_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client set security mode and security policy    1    2
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Write value to Modbus simulator    ${3}    ${0}     414C CCCD            # 12.8
    Sleep    2s
    ${Read_float}=     OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Set test variable    ${Read_float}
    OPCUA Client simulator Disconnect
    Check Value received from OPCUA Server    ${Read_float}    ${12.8}    ${1}

OpcuaServer-SessionSecurity-Server-Username/Password-And-Anonymous-Client-Connect-Correct-Username/Password
    [Tags]    protocol_opcuasx           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    user    pass
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_sessionsecurity_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client set security mode and security policy    1    2
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Write value to Modbus simulator    ${3}    ${0}     414C CCCD            # 12.8
    Sleep    2s
    ${Read_float}=     OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Set test variable    ${Read_float}
    OPCUA Client simulator Disconnect
    Check Value received from OPCUA Server    ${Read_float}    ${12.8}    ${1}

OpcuaServer-SessionSecurity-Server-Username/Password-And-Anonymous-Client-Connect-InCorrect-User/Password
    [Tags]     protocol_opcuasx       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    abcd    1234
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_sessionsecurity_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Sleep    2s
    ${status}=    Get Connection Status From OPCUAClient Simulator
    ${string}=    Convert to String    ${status}
    Should Contain    ${string}    BadUserAccessDenied
    OPCUA Client simulator Disconnect

OpcuaServer-SessionSecurity-Server-Username/Password-Client-Connect-Anonymous
    [Tags]     protocol_opcuasx       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_user_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Sleep    2s
    ${status}=    Get Connection Status From OPCUAClient Simulator
    ${string}=    Convert to String    ${status}
    Should Contain    ${string}    BadIdentityTokenInvalid
    OPCUA Client simulator Disconnect

OpcuaServer-SessionSecurity-Server-Username/Password-Client-Connect-Correct-Username/Password
    [Tags]    protocol_opcuasx           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    abcd    1234
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_user_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client set security mode and security policy    1    2
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Write value to Modbus simulator    ${3}    ${0}     414C CCCD            # 12.8
    Sleep    2s
    ${Read_float}=     OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Set test variable    ${Read_float}
    OPCUA Client simulator Disconnect
    Check Value received from OPCUA Server    ${Read_float}    ${12.8}    ${1}

OpcuaServer-SessionSecurity-Server-Username/Password-Client-Connect-InCorrect-User/Password
    [Tags]     protocol_opcuasx       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    user    pass
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_user_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Sleep    2s
    ${status}=    Get Connection Status From OPCUAClient Simulator
    ${string}=    Convert to String    ${status}
    Should Contain    ${string}    BadUserAccessDenied
    OPCUA Client simulator Disconnect

OpcuaServer-SessionSecurity-Server-Username/Password-NoUsers-Client-Connect-User/Password
    [Tags]     protocol_opcuasx       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    user    pass
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_usr_pwd_none_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Sleep    2s
    ${status}=    Get Connection Status From OPCUAClient Simulator
    ${string}=    Convert to String    ${status}
    Should Contain    ${string}    BadUserAccessDenied
    OPCUA Client simulator Disconnect

OpcuaServer-SessionSecurity-Server-Username/Password-NoUsers-Client-Connect-Anonymous
    [Tags]     protocol_opcuasx       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_usr_pwd_none_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Sleep    2s
    ${status}=    Get Connection Status From OPCUAClient Simulator
    ${string}=    Convert to String    ${status}
    Should Contain    ${string}    BadIdentityTokenInvalid
    OPCUA Client simulator Disconnect

OpcuaServer-SessionSecurity-Server-Anonymous-Client-Connect-Anonymous
    [Tags]    protocol_opcuasx           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_anon_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client set security mode and security policy    1    2
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Write value to Modbus simulator    ${3}    ${0}     414C CCCD            # 12.8
    Sleep    2s
    ${Read_float}=     OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Set test variable    ${Read_float}
    OPCUA Client simulator Disconnect
    Check Value received from OPCUA Server    ${Read_float}    ${12.8}    ${1}

OpcuaServer-SessionSecurity-Server-Anonymous-Client-Connect-User/Password
    [Tags]     protocol_opcuasx           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    user    pass
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${OPCUAServer_anon_conf}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    stop modbus simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    post teardown actions
    Sleep    2s
    ${status}=    Get Connection Status From OPCUAClient Simulator
    ${string}=    Convert to String    ${status}
    Should Contain    ${string}    BadUserAccessDenied
    OPCUA Client simulator Disconnect