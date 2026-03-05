*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 MQTTLibrary
Library                 Collections

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Pull and tag docker image from repo    ${OPCUA_simulator}
Suite Teardown    Run Keywords     stop OPCUA simulator
...    AND        Close all connections

*** Variables ***
${OPCUA_read_conf_acceptall}             ${OPCUA_SCTConf_DIR}/opcua_cert_acceptall_read.xml
${OPCUA_read_conf_rejectall}             ${OPCUA_SCTConf_DIR}/opcua_cert_rejectall_read.xml
${OPCUA_read_conf_trusted_cert}          ${OPCUA_SCTConf_DIR}/opcua_cert_trusted_cert.xml
${OPCUA_read_conf_untrusted_cert}        ${OPCUA_SCTConf_DIR}/opcua_cert_untrusted_cert.xml
${numberOfPoints}                        ${22}
${failedpoints}                          ${0}
${PN}                                    ${5683}

*** Keywords ***
*** Test Cases ***
OpcuaClient-TrustList-AcceptAllCertificate
    [Tags]     protocol_opcuamx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_conf_acceptall}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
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

OpcuaClient-TrustList-AcceptAllCertificate-Read-SByte
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     sbyte    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6203
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-TrustList-AcceptAllCertificate-Read-UInt32
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint32    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6205
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-TrustList-noCertificatesAdded
    [Tags]     protocol_opcuamx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_conf_rejectall}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    Sleep     18s
    Get_Traff_Monitor_log_opcua_and_verify    ${1}    ${DEV_IP}

OpcuaClient-TrustList-UnTrustedCertificates
    [Tags]     protocol_opcuamx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_conf_untrusted_cert}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper    ConfigWrapper_WrongCerts.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    Sleep     18s
    Get_Traff_Monitor_log_opcua_and_verify    ${1}    ${DEV_IP}

OpcuaClient-TrustList-TrustedCertificates
    [Tags]     protocol_opcuamx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_conf_trusted_cert}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper   ConfigWrapper_CorrectCerts.tar.gz 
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

OpcuaClient-TrustList-TrustedCertificates-Read-SByte
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     sbyte    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6203
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-TrustList-TrustedCertificates-Read-UInt32
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint32    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6205
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-TrustList-ConnectAfterTrusting
    [Tags]     protocol_opcuamx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_conf_rejectall}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    Stop_Traff_Monitor
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    Sleep     18s
    Get_Traff_Monitor_log_opcua_and_verify    ${1}    ${DEV_IP}
    Stop_Traff_Monitor    ${DEV_IP}
    Create Directory      ${OPCUA_File_DIR}/certificateBundles
    DCCP Connect    ${DEV_IP}    ${PN}
    ${ret}=    GetCoAPFile    25    ${OPCUA_File_DIR}/certificateBundles/Untrusted.tar.gz
    DCCP Disconnect 
    extract_tarfile    ${OPCUA_File_DIR}/certificateBundles/Untrusted.tar.gz    ${OPCUA_File_DIR}/certificateBundles/BundleExtracted/
    ${paths}=    OS.List Directory    ${OPCUA_File_DIR}/certificateBundles/BundleExtracted/    CH_*.der
    Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_conf_untrusted_cert} 
    Add Certificate Name to xml       ${test_config_file}    ${paths}[0]
    Modify and Put Config in Bundle and Download Configuration    ${test_config_file}    ${OPCUA_File_DIR}/certificateBundles/BundleExtracted/    ${paths}[0]    ${OPCUA_File_DIR}/configWrapper    ConfigWrapper_WrongCerts.tar.gz
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${numberOfPoints}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be    ${recvdMsg}    ${numberOfPoints}
    Set Suite Variable    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    Should Not Be Empty    ${recvdMsg}
    Stop_Traff_Monitor    ${DEV_IP} 

OpcuaClient-TrustList-ConnectAfterTrusting-Read-SByte
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     sbyte    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6203
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-TrustList-ConnectAfterTrusting-Read-UInt32
    [Tags]    protocol_opcuamx
    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint32    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6205
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

OpcuaClient-Server-Changes-Certificate
    [Tags]     protocol_opcuamx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_conf_trusted_cert}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper   ConfigWrapper_CorrectCerts.tar.gz 
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${numberOfPoints}
    Apply configuration
    Check whether process port established    sgl.hex    1883
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be    ${recvdMsg}    ${numberOfPoints}
    Set Suite Variable    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    Should Not Be Empty    ${recvdMsg}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     sbyte    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6203
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

    ${recevdvalue}=    get recevdvalue value    ${recvdMsg}     uint32    read
    ${actualvalue}=    Read value from OPCUA simulator    2    6205
    Should Be Equal    ${recevdvalue}    ${actualvalue}    msg=recevdvalue ${recevdvalue} actualvalue ${actualvalue}

    Sleep     10s
    Start_Traff_Monitor    ${1}    ${2}
    stop OPCUA simulator
    Close all connections
    Sleep     20s
    start OPCUA simulator with custom cert
    Sleep    120s
    Get_Traff_Monitor_log_opcua_and_verify    ${1}    ${DEV_IP}
