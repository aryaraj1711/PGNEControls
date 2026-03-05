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


${ScleFactorTag-Multiplier}                  ${TestFilesCommonDir}/MQTT/mqtt_ScleFactorTag-Multiplier.xml
${ScleFactorTag-PowerOfTen}                  ${TestFilesCommonDir}/MQTT/mqtt_ScleFactorTag-PowerOfTen.xml
${ScleFactorTag-Multiplier-and-PowerOfTen}                  ${TestFilesCommonDir}/MQTT/mqtt_ScleFactorTag-Multiplier-and-PowerOfTen.xml
${ScleFactorTag-MuliplerPowerOfTen-DifferentSFTag}                  ${TestFilesCommonDir}/MQTT/mqtt_ScleFactorTag-MuliplerPowerOfTen-DifferentSFTag.xml
${ScleFactorTag-MuliplerPowerOfTen-fromJsonArray}                  ${TestFilesCommonDir}/MQTT/mqtt_ScleFactorTag-MuliplerPowerOfTen-fromJsonArray.xml
${ScleFactorTag-NotInJson}                  ${TestFilesCommonDir}/MQTT/mqtt_ScleFactorTag-NotInJson.xml

*** Keywords ***

Config download
    [Arguments]    ${configfilelocation}
    Set Broker IP And Download Configuration    ${configfilelocation} 



*** test cases ***
MQTTSubscriber-ScleFactorTag-Multiplier
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download   ${ScleFactorTag-Multiplier}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=s/s    payload={"a":2,"sf":5}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.v
    ${value}=    Set variable    ${value}[0]  
    Should Be Equal As Numbers    ${value}     ${10}

MQTTSubscriber-ScleFactorTag-PowerOfTen
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download   ${ScleFactorTag-PowerOfTen}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=s/s    payload={"a":2,"sf":2}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.v
    ${value}=    Set variable    ${value}[0]  
    Should Be Equal As Numbers    ${value}     ${200}

MQTTSubscriber-ScleFactorTag-Multiplier-and-PowerOfTen
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download   ${ScleFactorTag-Multiplier-and-PowerOfTen}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=s/s    payload={"a":2,"sf":2}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.v
    ${value}=    Set variable    ${value}[0]  
    Should Be Equal As Numbers    ${value}     ${200}
    ${value1}=    Get value from json    ${recvdMsg}    $.b
    ${value1}=    Set variable    ${value1}[0]
    Should Be Equal As Numbers    ${value1}     ${4}

MQTTSubscriber-ScleFactorTag-MuliplerPowerOfTen-DifferentSFTag
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download   ${ScleFactorTag-MuliplerPowerOfTen-DifferentSFTag}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=s/s    payload={"a":2,"sf1":2,"sf2":3}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.v
    ${value}=    Set variable    ${value}[0]  
     Should Be Equal As Numbers    ${value}     ${200}
    ${value1}=    Get value from json    ${recvdMsg}    $.b
    ${value1}=    Set variable    ${value1}[0]
    Should Be Equal As Numbers    ${value1}     ${6}

MQTT-ScleFactorTag-MuliplerPowerOfTen-fromJsonArray
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download   ${ScleFactorTag-MuliplerPowerOfTen-fromJsonArray}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=s/s    payload={"gen":[{"a":3,"sf":4}]}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.v
    ${value}=    Set variable    ${value}[0]  
    Should Be Equal As Numbers    ${value}     ${12}

MQTTSubscriber-ScleFactorTag-NotInJson
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download   ${ScleFactorTag-NotInJson}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=s/s    payload={"a":3}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.v
    ${value}=    Set variable    ${value}[0]  
    Should Be Equal As Numbers    ${value}     ${3}

