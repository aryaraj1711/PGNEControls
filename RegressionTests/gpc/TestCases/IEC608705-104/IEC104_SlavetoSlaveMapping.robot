*** Settings ***
Resource                ../../GlobalResources/DNP3_M_SimulatorResource.robot
Resource                ../../GlobalResources/IEC104MasterSimulatorResource.robot
Resource                ../../GlobalResources/OPCUAClientSimulatorResource.robot
Resource                ../OPCUAServer/Resource.robot
Resource                ../MQTT/mqttPeerResource.robot
Resource                ../MQTT/Resource.robot
Library                 MQTTLibrary
Library                 Collections
Library                 DateTime
Library                 ../../../Libs/Utils/iputils.py

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Pull and tag docker image from repo    ${DNP3M_SIM_image_name}
...    AND        Pull and tag docker image from repo    ${IEC104_simulator}
...    AND        Pull and tag docker image from repo    ${OPCUAClient_image_name}

Suite Teardown    Run Keywords    stop DNP3M simulator
...    AND        stop OPCUA Client simulator
...    AND        Close all connections

*** Variables ***
${config_iec104SetpointCmd_DnpAnlg}                    ${iec104FilesDir}/config_iec104SetpointCmd_DnpAnlg.xml
${config_iec104SetpointCmd_OpcSrvr}                    ${iec104FilesDir}/config_iec104SetpointCmd_OpcSrvr.xml
${config_iec104SetpointCmd_mqtt}                       ${iec104FilesDir}/config_iec104SetpointCmd_mqttPublisher.xml

${restport}                             ${10000}
${autoreconnect}                        ${1}
${NConnections}                         ${1}
${alias_subnet_range}                   ${10}
@{arr}=    ${15}    ${15}    ${15}    ${15}

${DNPMasterDestport}                   ${20000}
${Mrestport}                           ${10000}
${DNPMasterDestip}                     ${DEV_IP}

${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}

${OPCUAServer_port}                    48140

*** Keywords ***

Config download and apply
    [Arguments]    ${configfilelocation}
    Set Broker IP And Download Configuration    ${configfilelocation} 
    Apply Configuration
setup N IEC104 masters
    ${tmp}=    Set Variable    ${restport}
    FOR    ${i}    IN RANGE    ${NConnections}
        ${tmp1}=    Evaluate    ${tmp} + ${i}
        # Log to console   Port number: ${tmp1}
        setup IEC104 master simulator    ${tmp1}    ${autoreconnect}
    END

connect N IEC104 masters
    [Arguments]    ${alias_ip_list}
    ${tmp}=    Set Variable    ${restport}
    FOR    ${i}    IN RANGE    ${NConnections}
        # Log to console    ${i}
        ${tmp1}=    Evaluate    ${tmp} + ${i}
        sleep    3s
        connect IEC104 master to slave    ${alias_ip_list}[${i}]    ${tmp1}
    END

validate point data
    [Arguments]    ${value}    ${type}    ${index}    ${event}
    IF  ${event} == 0
        DNP3M Class0123 poll
    END
    ${data}=    DNP3M read value from DNP3M simulator    ${type}    ${index}
    ${data}=    Convert string to json     ${data.content}
    ${data}=    Get value from json        ${data}           $.point_details
    IF  "${data}" != "[{}]"  
        ${data}=    Get value from json        ${data}[0]        $.value   
        ${data}=    Set variable               ${data}[0]
    ELSE
        ${data}=    Set variable               ${EMPTY}
    END
    Set Suite Variable    ${data_ret}    ${data} 
    Should Be Equal       ${data}        ${value}

*** Test Cases ***

IEC104Slave-DNPTCPSlave-SlaveToSlaveMapping-GenPointUpdation-basicCommunication
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    template_all    template_iec104sx_dnp3sx                
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    make bundle and download configuration    ${config_iec104SetpointCmd_DnpAnlg}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    
    DNP3M connect
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    Send Set measured normalized value command    ${restport}    ${10}    ${1}
    sleep    5s
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=10.0    type=Analog    index=1    event=0
    Send Set measured normalized value command    ${restport}    ${50}    ${1}
    sleep    5s
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=50.0    type=Analog    index=1    event=0 

IEC104Slave-OPCUAServer-SlaveToSlaveMapping-GenPointUpdation-basicCommunication
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    template_all    template_iec104sx_opcuasx                        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    OPCUA Client simulator set user    user    pass
    ...    AND    make bundle and download configuration    ${config_iec104SetpointCmd_OpcSrvr}
    ...    AND    Put config in Bundle and download configuration    ${config_iec104SetpointCmd_OpcSrvr}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper_slave2slave.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAServer_port}
    ...    AND    OPCUA Client simulator Connect

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    fetch opcua log and check Leak  ignore_failure=${1}
    ...    AND    stop OPCUA Client simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    Send Set measured scaled value command    ${restport}    ${55}    ${1}
    sleep    5s
    ${Read_float}=     OPCUA Client simulator read    ${17}    urn:kalkitech:UaServer:Model 
    Log    ${Read_float}
    Check Value received from OPCUA Server    ${Read_float}    ${55}    ${1}
    Send Set measured scaled value command    ${restport}    ${77}    ${1}
    sleep    5s
    ${Read_float}=     OPCUA Client simulator read    ${17}    urn:kalkitech:UaServer:Model 
    Log    ${Read_float}
    Check Value received from OPCUA Server    ${Read_float}    ${77}    ${1}


IEC104Slave-MQTTPublisher-SlaveToSlaveMapping-GenPointUpdation-basicCommunication
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    template_all    template_iec104sx_mqttpx                
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    Config download and apply    ${config_iec104SetpointCmd_mqtt}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/iec
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    Close all connections
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/iec    qos=${0}    timeout=${0}    limit=${1}
    Set Suite variable      ${recvdMsg}

    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}

    Send Set measured normalized value command  ${restport}    ${77}    ${1}

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v
    Should Be Equal As Numbers    ${value}    ${77} 

