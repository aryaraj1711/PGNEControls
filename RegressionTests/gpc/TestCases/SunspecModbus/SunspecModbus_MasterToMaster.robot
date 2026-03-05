*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../MQTT/mqttPeerResource.robot
Resource                ../IEEE2030.5/Resource.robot
Resource                ../MQTT/Resource.robot
Resource                ../../GlobalResources/OPCUASimulatorResource.robot
Resource                ../../GlobalResources/DNP3_M_SimulatorResource.robot

Library                 MQTTLibrary
Library                 String
Library                 Process
Library                 Collections
Library 	        JSONLibrary
Library                 XML    use_lxml=True


Suite Setup         Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND          Install and License SyncConnect
...    AND          Check whether Firmware is running
...    AND          setup sunspec modbus simulator
...    AND          Pull and tag docker image from repo    ${OPCUA_simulator}
...    AND          Setup 2030.5 server
...    AND          Pull and tag docker image from repo    ${DNP3M_SIM_image_name}

...    AND          Clear Asan Logs
Suite Teardown      Close all connections


*** Variables ***
${config_single}                    ${sunspecFilesDir}/SunspecMaster_To_Master.xml
${config_multiple}                  ${sunspecFilesDir}/SunspecMaster_To_Master_Multiple.xml
${config_sunspec_mqtt}              ${sunspecFilesDir}/SunspecMaster_To_Master_mqtt.xml
${config_sunspec_dnp3}              ${sunspecFilesDir}/Sunspec_dnp3_2030.xml
${config_mqtt_dnp3}              ${sunspecFilesDir}/Sunspec_mqtt_2030.xml
${config_sunspec_mqtt_m2m_wmax}              ${sunspecFilesDir}/sunspec_m2m_sf_command.xml

${config_sunspec_mqtt_2030}              ${sunspecFilesDir}/sunspec_mqtt_2030_M2M.xml
${db_defaultcontrol_opModfixedW}            ${serverdbDir}/2030_default_control_M2M.xml
${db_defaultcontrol_opModfixedW_suns}            ${serverdbDir}/2030_sunspec_dnp_2030_M2M.xml


${base_hex}                         ${16}
@{data_list}
@{empty_array}                 
${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
${DNPMasterDestport}                   ${20000}
${Mrestport}                           ${10000}
${DNPMasterDestip}                     ${DEV_IP}
###  Sunspec Model map  ###
${sunspecConfig_common}                                    ${TestFilesCommonDir}/2030.5/dev_map_DeviceInfo_DirectClient.xml
${sunspecConfig_controls}    ${2030.5FilesDir}/dev_map_controls.xml

****Keywords***
Set broker ip and sunspec ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${sunspec_simulator_ip}    Type    IP
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set opcua ip and sunspec ip in configuration file
    [Arguments]    ${configfilelocation}    ${node_number}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    EPURL    opc.tcp://${OPCUA_simulator_ip}:${OPCUA_simulator_server_port}${OPCUA_server_epurl}
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${sunspec_simulator_ip}    Type    IP    Node    DisplayName    ${node_number}
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

    Set test variable    ${test_config_file}    ${modifiedConfiglocation}
# fetch value and check if written
#     [Arguments]    ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}
#     ${val}=    get value from simulator    ${model}    ${point}    ${block}    ${blockNumber}
#     ${val}=    Convert To Integer    ${val}    base=16
#     Should Be Equal    ${val}    ${expected_val}
Set 2030.5 ip and sunspec ip and broker ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${sunspec_simulator_ip}    Type    IP
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

# Initial setup sunspec modbus
#     [Arguments]    ${config}=None
#     Run Keyword if    '${config}'=='None'    setup sunspec modbus simulator
#     ...   ELSE    setup sunspec modbus simulator    ${config}
#     #Create configuration and setup sunspec modbus simulator    ${1}    ${101}    ${120}    ${121}    ${122}    ${123}    ${126}    ${131}    ${132}    ${403}    ${102}
#     start sunspec simulator
#     configure sunspec modbus simulator tcp
Set 2030.5 ip and broker ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    ${sunspec_simulator_ip}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Check Entry in Received Message For Specified Value and Quality Combination
    [Arguments]          ${recvdMsg}       ${value}         ${Quality}  
    ${entry_exist}=  Evaluate  any(x['Value'] == ${value} and x['Quality'] == ${Quality} for x in ${recvdMsg['GENPOINT']})
    Should Be Equal    ${entry_exist}      ${False}

Get MUP and check monitored value
    [Arguments]          ${mRID}       ${value}       ${pointmrid}
    ${href}=    get mup href    ${mRID}
    ${V1}=    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    20x    1s    Get Monitoring point values    ${href}    ${pointmrid}
    ${pointmrid}=    Convert To Lowercase    ${pointmrid}
    Should Be Equal As Numbers    ${V1}[1][${pointmrid}]    ${value}

*** Test Cases ***
SunspecModbusMaster-MasterToMaster-InputEvents_To_Commands
    [Documentation]    = AT-GPC-Sunspec =
    [Tags]        protocol_sunspecmx   
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    start OPCUA simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set opcua ip and sunspec ip in configuration file    ${config_single}    Node_2
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    Resource.fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    
    @{data_list}        Set Variable   ${empty_array}
    ${node_ids}=        Create List    6002      6003          6018         6022     
    ${point_names}=     Create List    Conn      WMaxLimPct    VArMaxPct    VArPct_WinTms
    ${values}=          Create List    ${150}    ${250}        ${350}       ${450}

    FOR     ${node}     ${point}    ${value}       IN ZIP           ${node_ids}      ${point_names}    ${values}         
            Write value to OPCUA simulator    2    ${node}          ${value}
            sleep      2s
            ${val}=    get value from simulator    ${123}           ${point}         fixed    ${0}
            ${val}=    Convert To Integer          ${val}           ${base_hex}
            Append To List                         ${data_list}     ${val}
    END

    Log    Value Array ${values}
    Log    Data from simulator ${data_list}
    Lists Should Be Equal    ${values}      ${data_list}

SunspecModbusMaster-MasterToMaster-InputEvents_To_Commands_MultipleChannels
    [Documentation]    = AT-GPC-Sunspec =
    [Tags]        protocol_sunspecmx   
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    start OPCUA simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set opcua ip and sunspec ip in configuration file    ${config_multiple}       Node_2
    ...    AND    Set opcua ip and sunspec ip in configuration file    ${test_config_file}      Node_3
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    Resource.fetch log and check Leak   
    ...    AND    stop sunspec simulator
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs

    @{data_list}        Set Variable   ${empty_array}
    ${node_ids}=        Create List    6002      6003         
    ${point_names}=     Create List    Conn      WMaxLimPct
    ${values}=          Create List    ${150}    ${550}

    FOR     ${node}     ${point}    ${value}       IN ZIP           ${node_ids}      ${point_names}    ${values}         
            Write value to OPCUA simulator    2    ${node}          ${value}
            sleep      2s
            ${val}=    get value from simulator    ${123}           ${point}         fixed    ${0}
            ${val}=    Convert To Integer          ${val}           ${base_hex}
            Append To List                         ${data_list}     ${val}
    END

    Log    Value Array ${values}
    Log    Data from simulator ${data_list}
    Lists Should Be Equal    ${values}      ${data_list}

MQTTSubscriber-SunSpecModbusMaster-MasterToMasterMapping-BasicCommunication
    [Documentation]    = AT-GPC-Sunspec =
    [Tags]        protocol_sunspecmx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_sunspec_mqtt}   
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    Resource.fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Disconnect

    MQTTLibrary.Publish     topic=KIOE/m2m     message={"a" :45}

    verify command is being written to point    ${1}       DA       fixed         ${0}     ${45}


SunSpecModbusMaster-MQTTCommandPublisher-IEEE2030.5Client-BasicCommunication
    [Documentation]    = AT-GPC-Ieee2030.   
    [Tags]        protocol_sunspecmx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModfixedW}
    ...    AND    Set 2030.5 ip and sunspec ip and broker ip in configuration file   ${config_sunspec_mqtt_2030}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz      
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging


    [Teardown]    Run Keywords    Resource.fetch log and check Leak any
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}   
    ${value}=    Get value from json    ${recvdMsg}    $.v
    Should Be Equal As Numbers    ${value}[0]    ${10.00}

    Wait Until Keyword Succeeds    20x    1s    Get MUP and check monitored value          5A730E38C001AF561BE8358C000010C7       ${9999}       5A730E38C0010014891EB8B2000010C7
    verify command is being written to point    ${1}       DA       fixed         ${0}     ${9999}


SunSpecModbusMaster-DNPTCPSlave-IEEE2030.5Client-BasicCommunication
    [Documentation]    = AT-GPC-Ieee2030.   
    [Tags]        protocol_sunspecmx    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    setup sunspec modbus simulator    ${sunspecConfig_controls}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModfixedW_suns}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_sunspec_dnp3}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz      



    [Teardown]    Run Keywords    Resource.fetch log and check Leak any
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    stop 2030.5 server
    


    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    DNP3M connect
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${111}
    sleep    10s
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int32     repeating           ${0}     ${111}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint32    repeating           ${0}     ${10}

MqttCommandPublisher-IEEE2030.5Client-DnpTcpSlave-BasicCommunication
    [Documentation]    = AT-GPC-Ieee2030.   
    [Tags]        protocol_sunspecmx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModfixedW_suns}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    Set 2030.5 ip and broker ip in configuration file   ${config_mqtt_dnp3}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz      
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging



    [Teardown]    Run Keywords    Resource.fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=k/k
    ...    AND    MQTTLibrary.Unsubscribe    topic=k2/k2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop DNP3M simulator
    ...    AND    stop 2030.5 server
    

    ${recvdMsg1}=    MQTTLibrary.Subscribe    topic=k/k  qos=${0}  timeout=${0}    limit=${1}
    ${recvdMsg2}=    MQTTLibrary.Subscribe    topic=k2/k2  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    
    DNP3M connect
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${111}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg1}
    Log    ${recvdMsg1}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg2}
    Log    ${recvdMsg2}
    ${recvdMsg1}=    Set variable    ${recvdMsg1}[0]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1}   
    ${value1}=    Get value from json    ${recvdMsg1}    $.v1
    Should Be Equal As Numbers    ${value1}[0]    ${1000}
    ${recvdMsg2}=    Set variable    ${recvdMsg2}[0]
    ${recvdMsg2}=    Convert string to json    ${recvdMsg2}   
    ${value2}=    Get value from json    ${recvdMsg2}    $.v2
    Should Be Equal As Numbers    ${value2}[0]    ${111}

SunspecModbusMaster-MQTTSubscriber-MasterToMasterMapping-SyncDBUpdation
    [Documentation]    = AT-GPC-Sunspec =
    [Tags]     protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file          ${config_sunspec_mqtt_m2m_wmax}  
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    Resource.fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher3
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop sunspec simulator

    MQTTLibrary.Publish     topic=KIOE/Subscriber1     message={"v" :4500}    retain=False
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher3   qos=${0}   timeout=${0}    #limit=${1}
    verify command is being written to point        ${123}    WMaxLimPct     fixed       ${0}     ${4500}
    Wait Until Keyword Succeeds    9x    1s    Should Not Be Empty      ${recvdMsg}    
    Log    ${recvdMsg}      #here instead of value 0 as descroibed in bug value 100 will be updated back to genpoint from 
                            # sunspec command trigger bcz, value 100 is filled in the wmaxlimpct register and sunspec is getting that value 
                            # before command write and it updates the mqtt genpoint value  usin value 100 it got after applying sf (100*10^0 =100)
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    Check Entry in Received Message For Specified Value and Quality Combination        ${recvdMsg}         100      0   

SunspecModbusMaster-MQTTSubscriber-MasterToMasterMapping-SendingCommandAfterConnection
    [Documentation]    = AT-GPC-Sunspec =
    [Tags]     protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file          ${config_sunspec_mqtt_m2m_wmax}  
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    Resource.fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher3
    ...    AND    MQTTLibrary.disconnect
    #stop sunspec not needed seperate since handled in tetstcase logic

    MQTTLibrary.Publish     topic=KIOE/Subscriber1     message={"v" :4500}    retain=False
    Sleep     1s
    MQTTLibrary.Publish     topic=KIOE/Subscriber1     message={"v" :4600}    retain=False
    verify command is being written to point        ${123}    WMaxLimPct     fixed       ${0}     ${4600}
    stop sunspec simulator
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher3   qos=${0}   timeout=${0}    #limit=${1}
    Wait Until Keyword Succeeds    9x    1s    Should Not Be Empty      ${recvdMsg}    
    Log    ${recvdMsg}      #here instead of value 0 as descroibed in bug value 100 will be updated back to genpoint from 
                            # sunspec command trigger bcz, value 100 is filled in the wmaxlimpct register and sunspec is getting that value 
                            # before command write and it updates the mqtt genpoint value  usin value 100 it got after applying sf (100*10^0 =100)
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    Check Entry in Received Message For Specified Value and Quality Combination        ${recvdMsg}         4600      8320 
