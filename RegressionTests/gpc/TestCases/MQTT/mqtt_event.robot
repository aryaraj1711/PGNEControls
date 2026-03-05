*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../MQTT/mqttPeerResource.robot
Resource                ../MQTT/Resource.robot
Library                 MQTTLibrary
Library                 String
Library                 Process
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup And Run Mosquitto    secure=${0}

Suite Teardown    Close all connections 

*** Variables ***
${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}


${config_mqtt_Subscriber_Mapping_UpdateAsEvent_Always}                                  ${TestFilesCommonDir}/MQTT/mqtt_Subscriber_Mapping_UpdateAsEvent_Always.xml
${config_mqtt_Subscriber_Mapping_UpdateAsEvent_OnValueChange}                           ${TestFilesCommonDir}/MQTT/mqtt_Subscriber_Mapping_UpdateAsEvent_OnValueChange.xml
${config_mqtt_Subscriber_Mapping_UpdateAsEvent_Disable}                                 ${TestFilesCommonDir}/MQTT/mqtt_Subscriber_Mapping_UpdateAsEvent_Disable.xml
${config_mqtt_Subscriber_Mapping_UpdateAsEvent_Disable_PeriodicCapture}                 ${TestFilesCommonDir}/MQTT/mqtt_Subscriber_Mapping_UpdateAsEvent_Disable_PeriodicCapture.xml
${config_mqtt_Subscriber_EventOnQualityChange_UpdateAsEvent_Always}                     ${TestFilesCommonDir}/MQTT/mqtt_Subscriber_EventOnQualityChange_UpdateAsEvent_Always.xml
${config_mqtt_Subscriber_EventOnQualityChange_UpdateAsEvent_OnValueChange}              ${TestFilesCommonDir}/MQTT/mqtt_Subscriber_EventOnQualityChange_UpdateAsEvent_OnValueChange.xml
${config_mqtt_Subscriber_EventOnQualityChange_UpdateAsEvent_Disable}                    ${TestFilesCommonDir}/MQTT/mqtt_Subscriber_EventOnQualityChange_UpdateAsEvent_Disable.xml
${config_mqtt_Subscriber_EventOnQualityChangeDisabled_UpdateAsEvent_Disable}            ${TestFilesCommonDir}/MQTT/mqtt_Subscriber_EventOnQualityChangeDisabled_UpdateAsEvent_Disable.xml
${config_mqtt_Subscriber_EventOnQualityChangeDisabled_UpdateAsEvent_OnValueChange}      ${TestFilesCommonDir}/MQTT/mqtt_Subscriber_EventOnQualityChangeDisabled_UpdateAsEvent_OnValueChange.xml
          


*** Keywords ***
Get tag value from custom template msg List
    [Arguments]     ${list}    ${lis_index}    ${tag}
    ${recvd}=    Get From List    ${list}     ${lis_index}
    ${recvd}=    Convert string to json    ${recvd} 
    ${recvd}=    Get value from json    ${recvd}    $.${tag} 
    [Return]    ${recvd}[0]

Config download and apply
    [Arguments]    ${configfilelocation}
    Set Broker IP And Download Configuration    ${configfilelocation} 
    Apply Configuration


*** Test Cases ***

MQTT-Subscriber-Mapping-UpdateAsEvent-Always
    [Tags]     protocol_mqttpx            
    [setup]    Run Keywords    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Check for Memory Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=Publisher
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=Publisher   qos=${0}   timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    Config download and apply      ${config_mqtt_Subscriber_Mapping_UpdateAsEvent_Always}
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :45}    retain=False
    
    Wait Until Keyword Succeeds    12x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v 
    Should Be Equal As Numbers    ${value}    ${45}

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :45}    retain=False

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      v 
    Should Be Equal As Numbers    ${value}    ${45}

MQTT-Subscriber-Mapping-UpdateAsEvent-ValueChange
    [Tags]     protocol_mqttpx                    
    [setup]    Run Keywords    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Check for Memory Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=Publisher
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=Publisher   qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    Config download and apply      ${config_mqtt_Subscriber_Mapping_UpdateAsEvent_OnValueChange}
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :45}    retain=False
    
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v 
    Should Be Equal As Numbers    ${value}    ${45}

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :45}    retain=False
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :67}    retain=False

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      v 
    Should Be Equal As Numbers    ${value}    ${67}

MQTT-Subscriber-Mapping-UpdateAsEvent-Disable
    [Tags]     protocol_mqttpx                    
    [setup]    Run Keywords    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Check for Memory Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=Publisher
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=Publisher   qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    Config download and apply      ${config_mqtt_Subscriber_Mapping_UpdateAsEvent_Disable}
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :45}    retain=False
    
    Wait Until Keyword Succeeds    10x    1s    Should Be Empty     ${recvdMsg}

MQTT-Subscriber-Mapping-UpdateAsEvent-Disable-PeriodicCapture
    [Tags]     protocol_mqttpx                  
    [setup]    Run Keywords    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Check for Memory Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=Publisher
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=Publisher   qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    Config download and apply      ${config_mqtt_Subscriber_Mapping_UpdateAsEvent_Disable_PeriodicCapture}
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :45}    retain=False
    
    Wait Until Keyword Succeeds    10x    1s    Should Be Empty     ${recvdMsg}

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v 
    Should Be Equal As Numbers    ${value}    ${45}

MQTT-Subscriber-EventOnQualityChange-UpdateAsEvent-Always
    [Tags]     protocol_mqttpx                  
    [setup]    Run Keywords    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Check for Memory Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=Publisher
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=Publisher   qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    Config download and apply      ${config_mqtt_Subscriber_EventOnQualityChange_UpdateAsEvent_Always}
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :45}    retain=False

    Wait Until Keyword Succeeds    12x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v 
    Should Be Equal As Numbers    ${value}    ${45}

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :45}    retain=False

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      v 
    Should Be Equal As Numbers    ${value}    ${45}

    Wait Until Keyword Succeeds    20x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      2      v 
    Should Be Equal As Numbers    ${value}    ${45}

MQTT-Subscriber-EventOnQualityChange-UpdateAsEvent-ValueChange
    [Tags]     protocol_mqttpx                  
    [setup]    Run Keywords    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Check for Memory Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=Publisher
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=Publisher   qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    Config download and apply      ${config_mqtt_Subscriber_EventOnQualityChange_UpdateAsEvent_OnValueChange}
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :45}    retain=False
    
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v 
    Should Be Equal As Numbers    ${value}    ${45}

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :45}    retain=False
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :67}    retain=False

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      v 
    Should Be Equal As Numbers    ${value}    ${67}


    Wait Until Keyword Succeeds    20x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      2      v 
    Should Be Equal As Numbers    ${value}    ${67}

MQTT-Subscriber-EventOnQualityChange-UpdateAsEvent-Disable
    [Tags]     protocol_mqttpx                  
    [setup]    Run Keywords    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Check for Memory Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=Publisher
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=Publisher   qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    Config download and apply      ${config_mqtt_Subscriber_EventOnQualityChange_UpdateAsEvent_Disable}
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :45}    retain=False

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v 
    Should Be Equal As Numbers    ${value}    ${45}

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v 
    Should Be Equal As Numbers    ${value}    ${45}

MQTT-Subscriber-EventOnQualityChangeDisabled-UpdateAsEvent-Disable
    [Tags]     protocol_mqttpx                  
    [setup]    Run Keywords    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Check for Memory Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=Publisher
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=Publisher   qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    Config download and apply      ${config_mqtt_Subscriber_EventOnQualityChangeDisabled_UpdateAsEvent_Disable}
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :45}    retain=False

    Wait Until Keyword Succeeds    10x    1s    Should Be Empty     ${recvdMsg}

    sleep   10s

    Wait Until Keyword Succeeds    20x    1s    Should Be Empty     ${recvdMsg}


MQTT-Subscriber-EventOnQualityChangeDisabled-UpdateAsEvent-ValueChange
    [Tags]     protocol_mqttpx              

    [setup]    Run Keywords    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Check for Memory Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=Publisher
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=Publisher   qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    Config download and apply      ${config_mqtt_Subscriber_Mapping_UpdateAsEvent_OnValueChange}
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :45}    retain=False
    
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v 
    Should Be Equal As Numbers    ${value}    ${45}

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :45}    retain=False
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=Subscriber     payload={"a" :67}    retain=False

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      v 
    Should Be Equal As Numbers    ${value}    ${67}
    ${recvdMsg}=    Set Variable    ${EMPTY}

    sleep   10s

    Wait Until Keyword Succeeds    10x    1s    Should Be Empty     ${recvdMsg}

