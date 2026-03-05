*** Settings ***
Resource          mqttPeerResource.robot
Resource          Resource.robot
Resource          ../../GlobalResources/Resource.robot

Suite Setup       Run Keywords     Install and License SyncConnect
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Check whether Firmware is running
...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}     main     ${DEV_PORT}
...    AND    Clear Asan Logs
...    AND    Get interface name
Test Setup    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}     main     ${DEV_PORT}
Test Teardown     Run Keywords    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}
...    AND    Stop_Traff_Monitor
...    AND    Check for Memory Leak
...    AND    post teardown actions
Suite Teardown    Close all connections

*** Variables ***
${DEV_IP}         192.168.100.37
${PORT}           5683
${USERNAME}       user
${PASSWORD}       kalki
#${SYNC_Location}  /home/${USERNAME}/SYNCConnect
${msg}            {"GENPOINT": [{"Gateway PointId": 1,"Tag Id": "xyz","Value": 100.0,"Time": 1569487883,"Quality": 128,"Event": true,"Alias Name": "Source data point Alias Name","Description": "This is a published point description"}]}
${DNPport}        ${20000}
${broker_address}   ${EXT_DEV_IP}
${broker_port}    ${1883}
${sub_topic}      SyncConnect/Publisher1
${pub_topic}      SyncConnect/test
${sub_topic2}     SyncConnect/Publisher2
${pointer}        /GENPOINT/0/Gateway PointId
${numberOfPoints}    ${600}
${slaveName}         MQTT
${baseValue}        ${40}
${baseslno}         100001BD
${broker_username}
${broker_password}
${isTls}            False
${mainip}           ${DEV_IP}
${STANDBY_IP}       192.168.100.27
${ethname}           enp0s3
${CONFIG_FILE}          ${CURDIR}/../../../Libs/Config_Gen/ConfigBundle/Config.xml
${CONFIG_FILE_PERIODIC_TEST}    ${CURDIR}/../../../Libs/MQTT_Periodic_Config_Gen/Config.xml
${CustomConfig_download_required}    True
${EventqueueConfig_download_required}    True
${broker_host_username}    ${EXT_DEV_USERNAME}
${broker_host_password}    ${EXT_DEV_PASSWORD}
${broker_host_port}        ${EXT_DEV_PORT}
${brokeralias}    192.168.65.65

*** Test Cases ***


Test_MQTT_PEER_EVENT_QUEUE_CONNECTION_BROKEN_INITIALLY
    [Documentation]    = AT-GPC-MqttPeerEventQueueTest-1 =
    [Tags]    protocol_mqttpx
    [Setup]    Run Keyword If    ${EventqueueConfig_download_required}    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}     main     ${DEV_PORT}
    ...    AND    Set Broker IP and clientid then Download Configuration    ${TestFilesCommonDir}/MQTT/mqtt_eventqueue.xml
    ...    AND    Apply Configuration
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Open Connection And Log In     ${broker_address}    ${broker_host_username}    ${broker_host_password}    broker    ${broker_host_port}
    ...    AND    Set Suite Variable    ${EventqueueConfig_download_required}    False
    ...    ELSE   Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}     main     ${DEV_PORT}
    ...    AND    Open Connection And Log In     ${broker_address}    ${broker_host_username}    ${broker_host_password}    broker    ${broker_host_port}

    [Teardown]    Run Keywords        Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Check for memory leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=SyncConnect/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    Remove alias ip    ${broker_address}   ${broker_host_username}    ${broker_host_password}    ${broker_host_port}    broker       True    mqtt
    ...    AND    Remove alias ip    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${DEV_PORT}     main    ${sudo_cmd}    mqtt

    ${ifacebroker}=    Get interface name    ${broker_address}    ${broker_host_username}    ${broker_host_password}    ${broker_host_port}     broker    True    ${False}
    ${aliasRangeip}=    Get an ip in same subnet    ${brokeralias}    66
    Add alias ip    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${DEV_PORT}      main    ${sudo_cmd}    ${aliasRangeip}    mqtt
    MQTT Publish N times     ${TestFilesCommonDir}/MQTT/mqtteventqueue_payload.json    SyncConnect/Subscriber1    ${150}
    MQTTLibrary.Connect    ${broker_address}
    Enable Mosquitto Broker Logging
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=SyncConnect/Publisher2  qos=${0}  timeout=${0}    limit=${0}
    Sleep    15s
    Add alias ip    ${broker_address}    ${broker_host_username}    ${broker_host_password}    ${broker_host_port}  broker    True    ${brokeralias}    mqtt
    Check whether process port established    sgl.hex    ${brokeralias}:1883
    Sleep    15s
    log    ${recvdMsg}
    Validate Received Msg    ${recvdMsg}    ${100}    ${50}


Test_MQTT_PEER_EVENT_QUEUE_CONNECTION_BROKEN_AFTER_ESTABLISHED
    [Documentation]    = AT-GPC-MqttPeerEventQueueTest-2 =
    [Tags]    protocol_mqttpx
    [Setup]    Run Keyword If    ${EventqueueConfig_download_required}    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}     main     ${DEV_PORT}
    ...    AND    Set Broker IP and clientid then Download Configuration    ${TestFilesCommonDir}/MQTT/mqtt_eventqueue.xml
    ...    AND    Apply Configuration
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Open Connection And Log In     ${broker_address}    ${broker_host_username}    ${broker_host_password}    broker  ${broker_host_port}
    ...    AND    Set Suite Variable    ${EventqueueConfig_download_required}    False
    ...    ELSE   Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}     main     ${DEV_PORT}
    ...    AND    Open Connection And Log In     ${broker_address}    ${broker_host_username}    ${broker_host_password}    broker  ${broker_host_port}

    [Teardown]    Run Keywords    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Check for memory leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=SyncConnect/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    Remove alias ip    ${broker_address}   ${broker_host_username}    ${broker_host_password}    ${broker_host_port}      broker    True    mqtt
    ...    AND    Remove alias ip    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${DEV_PORT}     main    ${sudo_cmd}    mqtt

    ${ifacebroker}=    Get interface name    ${broker_address}    ${broker_host_username}    ${broker_host_password}    ${broker_host_port}     broker    True    ${False}
    ${aliasRangeip}=    Get an ip in same subnet    ${brokeralias}    66
    Add alias ip    ${broker_address}    ${broker_host_username}    ${broker_host_password}    ${broker_host_port}      broker    True    ${brokeralias}    mqtt
    Add alias ip    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${DEV_PORT}      Main    ${sudo_cmd}    ${aliasRangeip}    mqtt
    Check whether process port established    sgl.hex    ${broker_address}:1883
    Check whether process port established    sgl.hex    ${brokeralias}:1883
    #MQTT Publish N times     ${TestFilesCommonDir}/MQTT/mqtteventqueue_payload.json    SyncConnect/Subscriber1    ${50}
    Remove alias ip    ${broker_address}   ${broker_host_username}    ${broker_host_password}    ${broker_host_port}        broker    True    mqtt
    log to console    Removed alias of broker
    Sleep    5s
    MQTT Publish N times     ${TestFilesCommonDir}/MQTT/mqtteventqueue_payload.json    SyncConnect/Subscriber1    ${100}    ${50}
    log to console    publisher 100 points
    MQTTLibrary.Connect    ${broker_address}
    Enable Mosquitto Broker Logging
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=SyncConnect/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    log to console    waiting for Subscribe to initialise
    Sleep   20s
    Add alias ip    ${broker_address}    ${broker_host_username}    ${broker_host_password}    ${broker_host_port}      broker    True    ${brokeralias}    mqtt
    log to console    added alias ip
    Sleep   20s
    log    ${recvdMsg}
    log to console    validating
    Validate Received Msg    ${recvdMsg}    ${100}    ${50}
