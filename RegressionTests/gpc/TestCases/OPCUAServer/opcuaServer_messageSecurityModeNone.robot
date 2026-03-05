
*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Resource                ../../TestCases/SunspecModbus/Resource.robot
Resource                ../MQTT/mqttPeerResource.robot
Resource                ../MQTT/Resource.robot
Resource                ../OPCUA/Resource.robot
Library                 MQTTLibrary

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Pull and tag docker image from repo    ${OPCUAClient_image_name}
Suite Teardown    Run Keywords     stop OPCUA Client simulator
...    AND        Close all connections

*** Variables ***
${OPCUAServer_port}                                                   4840
${OPCUAServer_SunSpec_MsgSecurityModeNone_Enabled}                    ${OPCUAServer_SCTConf_DIR}/opcuaServer_messageSecurityModeNone_SunSpec.xml
${OPCUAServer_SunSpec_MsgSecurityModeNone_Disabled}                   ${OPCUAServer_SCTConf_DIR}/opcuaServer_messageSecurityModeNone_Disable.xml
${OPCUAServer_internalClient_MsgSecurityModeNone_Enabled}             ${OPCUAServer_SCTConf_DIR}/config_opcua_server_client_mqtt.xml
${sunspec_ip}                                                         ${EXT_DEV_IP}


*** Keywords ***
Set sunspec ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${sunspec_ip}    Type    IP    Channel    Name    SunSpec Modbus Master
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set broker ip configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

*** Test Cases ***
OPCUA-MessageSecurityModeNone-Enable-BasicCommunication
    [Tags]    protocol_opcuasx       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${OPCUAServer_SunSpec_MsgSecurityModeNone_Enabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client simulator Connect
    [Teardown]    Run Keywords  Log communication log    ${dev_ip}    5683  
    ...    AND    stop sunspec simulator
    ...    AND    fetch opcua log and check Leak  ignore_failure=${1}
    ...    AND    stop OPCUA Client simulator
    ...    AND    fetch address sanitizer logs
    change value in simulator    ${1}    DA    fixed    ${0}    00 01
    Sleep    15s
    ${Read_UInt16}=    OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Set Suite Variable    ${Read_UInt16}
    Sleep    18s
    OPCUA Client simulator Disconnect
    Check Value received from OPCUA Server    ${Read_UInt16}    ${1.0}    ${1}

OPCUA-MessageSecurityModeNone-Enable-BasicCommunication-InternalOPCUAClient

# OPCUA-MessageSecurityModeNone-Disable-BasicCommunication
#     [Tags]    protocol_opcuaserver_nrn
#     [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
#     ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
#     ...    AND    start sunspec simulator
#     ...    AND    configure sunspec modbus simulator tcp
#     ...    AND    Set sunspec ip in configuration file    ${OPCUAServer_SunSpec_MsgSecurityModeNone_Disabled}
#     ...    AND    make bundle and download configuration    ${test_config_file}
#     ...    AND    Apply configuration
#     ...    AND    Start_Traff_Monitor    ${1}    ${2}
#     ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
#     ...    AND    OPCUA Client simulator Connect
#     [Teardown]    Run Keywords  Log communication log    ${dev_ip}    5683  
#     ...    AND    stop sunspec simulator
#     ...    AND    fetch opcua log and check Leak  ignore_failure=${1}
#     ...    AND    stop OPCUA Client simulator
#     ...    AND    fetch address sanitizer logs

OPCUA-MessageSecurityModeNone-Enable-BasicCommunication-InternalOPCUAClient
    [Tags]    protocol_opcuasx    
    [Setup]   Run Keywords   Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    Set broker ip configuration file     ${OPCUAServer_internalClient_MsgSecurityModeNone_Enabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper    ConfigWrapper_clientServer.tar.gz
    ...    AND    Apply configuration
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
     
    [Teardown]    Run Keywords    fetch opcua log and check Leak    ignore_failure=${1}
    ...    AND    Stop_Traff_Monitor
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher1   qos=${0}   timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}

    Start_Traff_Monitor    ${1}    ${2}
    sleep   10s
    MQTTLibrary.Publish     topic=KIOE/Subscriber1     message={"v" :45}    retain=False

    Wait Until Keyword Succeeds    15x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v 
    Should Be Equal As Numbers    ${value}    ${45}