*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                mqttPeerResource.robot
Resource                ../IEEE2030.5/Resource.robot
Library                 ../../../Libs/Utils/iputils.py
Library                 Collections
Library                 DateTime
Library                 String

Resource                Resource.robot
Library                 MQTTLibrary
Library                 String
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto   secure=${0}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Set Username And Password    user    kalki123

Suite Teardown    Run Keywords    Close all connections

*** Variables ***
${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}

${String-char-over-limit-custom}                          ${TestFilesCommonDir}/MQTT/mqtt_string-char-over-limit-custom.xml
${string-char-under-limit-custom}                          ${TestFilesCommonDir}/MQTT/mqtt_string-char-under-limit-custom.xml 
${string-char-in-limit-custom}                          ${TestFilesCommonDir}/MQTT/mqtt_string-char-in-limit-custom.xml

${string-char-under-limit-default}                          ${TestFilesCommonDir}/MQTT/mqtt_string-char-under-limit-default.xml
${string-char-over-limit-default}                          ${TestFilesCommonDir}/MQTT/mqtt_string-char-over-limit-default.xml
${string-char-in-limit-default}                          ${TestFilesCommonDir}/MQTT/mqtt_string-char-in-limit-default.xml

${string-char-under-limit-custom-periodic}                  ${TestFilesCommonDir}/MQTT/mqtt_string-char-under-limit-custom-periodic.xml
${string-char-under-limit-default-periodic}                  ${TestFilesCommonDir}/MQTT/mqtt_string-char-under-limit-default-periodic.xml
${string_broker_reconnection}                        ${TestFilesCommonDir}/MQTT/mqtt_string_broker_reconnection.xml


*** Keywords ***

Config download
    [Arguments]    ${configfilelocation}
    Set Broker IP And Download Configuration    ${configfilelocation} 



*** test cases ***

Mqtt-subscriber-publisher-string-char-under-limit-custom

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download   ${string-char-under-limit-custom}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=s/s    payload={"a":"KIOE"}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.v
    ${value}=    Set variable    ${value}[0]  
    Should Be Equal As Strings    ${value}     KIOE

Mqtt-subscriber-publisher-string-char-over-limit-custom

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download   ${String-char-over-limit-custom}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=s/s    payload={"a":"KIOE_SYNC"}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.v
    ${value}=    Set variable    ${value}[0]  
    Should Be Equal As Strings    ${value}     KIOE

Mqtt-subscriber-publisher-string-char-in-limit-custom

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download   ${string-char-in-limit-custom}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=s/s    payload={"a":"KIOE_SYNC"}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.v
    ${value}=    Set variable    ${value}[0]  
    Should Be Equal As Strings    ${value}     KIOE_SYNC

Mqtt-subscriber-publisher-string-char-under-limit-default
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download   ${string-char-under-limit-default}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=s/s    payload={"a":"KIOE"}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${recvdMsg}=    Get value from json    ${recvdMsg}    $.GENPOINT
    ${recvdMsg}=    Set variable    ${recvdMsg}[0][0]
    ${value}=    Get value from json    ${recvdMsg}    $.Value
    ${value}=    Set variable    ${value}[0]  
    Should Be Equal As Strings    ${value}     KIOE
Mqtt-subscriber-publisher-string-char-over-limit-default
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download   ${string-char-over-limit-default}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=s/s    payload={"a":"KIOE_SYNC"}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${recvdMsg}=    Get value from json    ${recvdMsg}    $.GENPOINT
    ${recvdMsg}=    Set variable    ${recvdMsg}[0][0]
    ${value}=    Get value from json    ${recvdMsg}    $.Value
    ${value}=    Set variable    ${value}[0]  
    Should Be Equal As Strings    ${value}     KIOE

Mqtt-subscriber-publisher-string-char-in-limit-default
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download   ${string-char-in-limit-default}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=s/s    payload={"a":"KIOE_SYNC"}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${recvdMsg}=    Get value from json    ${recvdMsg}    $.GENPOINT
    ${recvdMsg}=    Set variable    ${recvdMsg}[0][0]
    ${value}=    Get value from json    ${recvdMsg}    $.Value
    ${value}=    Set variable    ${value}[0]  
    Should Be Equal As Strings    ${value}     KIOE_SYNC


Mqtt-subscriber-publisher-string-char-under-limit-custom-periodic
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download   ${string-char-under-limit-custom-periodic}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=s/s    payload={"a":"KIOE"}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.v
    ${value}=    Set variable    ${value}[0]  
    Should Be Equal As Strings    ${value}     KIOE


Mqtt-subscriber-publisher-string-char-under-limit-default-periodic
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download   ${string-char-under-limit-default-periodic}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=s/s    payload={"a":"KIOE"}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${recvdMsg}=    Get value from json    ${recvdMsg}    $.GENPOINT
    ${recvdMsg}=    Set variable    ${recvdMsg}[0][0]
    ${value}=    Get value from json    ${recvdMsg}    $.Value
    ${value}=    Set variable    ${value}[0]  
    Should Be Equal As Strings    ${value}     KIOE

MQTTStringType-MsgAfter-BrokerReconnection
    [Documentation]    = Testing ASAN Crash doesnt occur when string datatype present in mqtt publisher   configuration and when 
    ...    mqtt broker is disconnected
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download   ${string_broker_reconnection}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    Apply configuration
    ${old_pid}=     Get process pid      sgl.hex
    Start_Traff_Monitor    ${1}    ${2}
    stop mosquitto broker
    Sleep    2s
    start mosquitto broker
    Check whether process pid has not changed      sgl.hex      ${old_pid}