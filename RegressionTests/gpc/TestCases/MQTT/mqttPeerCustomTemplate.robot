*** Settings ***
Resource          mqttPeerResource.robot
Resource          Resource.robot
Resource          ../../GlobalResources/Resource.robot

Suite Setup       Run Keywords     Install and License SyncConnect
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Check whether Firmware is running
...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Clear Asan Logs
...    AND    Get interface name
Test Setup    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
Test Teardown     Run Keywords    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}
...    AND    Stop_Traff_Monitor
...    AND    Check for Memory Leak
...    AND    post teardown actions
Suite Teardown    Run Keywords    make bundle and download configuration    ${TestFilesCommonDir}/Sunspec/sunspec_blankconfig.xml
...    AND    Apply configuration
...    AND    Close all connections


*** Variables ***
${DEV_IP}         192.168.100.37
${PORT}           5683
${USERNAME}       user
${PASSWORD}       kalki
${broker_address}   ${EXT_DEV_IP}
${broker_port}    ${1883}
${sub_topic}      SyncConnect/Publisher1
${pub_topic}      SyncConnect/test
${sub_topic2}     SyncConnect/Publisher2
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
${CustomQualConfig_download_required}    True

*** Keywords ***

Download And Apply Custom Template Config With Quality Code Information
    Run Keyword If    ${CustomQualConfig_download_required}  Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set Broker IP And Download Configuration    ${TestFilesCommonDir}/MQTT/mqttcustomquality.xml
    ...    AND    Apply Configuration
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set Suite Variable    ${CustomQualConfig_download_required}    False
    ...    ELSE    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

Subscribe For Custom JSON After Triggering With Input Quality Flag
    [Arguments]    ${qualityFlag}
    ${json}  OS.Get Binary File  ${TestFilesCommonDir}/MQTT/mqttcustom_payload_quality.json
    ${json}=    evaluate    json.loads('''${json}''')    json
    set to dictionary    ${json["nodes"][0]}    quality=${qualityFlag}
    set to dictionary    ${json["nodes"][1]}    quality=${qualityFlag}
    ${json_string}=    evaluate    json.dumps(${json})    json
    OS.Create File    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json    ${json_string}
    ${alarm}  ${epochTime}=  Subscribe and Publish topic    tiscada/data/alarm/Monitoring System/1    SyncConnect/Subscriber1    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json
    Log    ${json_string}
    #${alarm}=    evaluate    json.loads('''${alarm}''')    json
    #Log  ${alarm["Quality"]["qc"]["detailQual"]}
    [Return]    ${alarm}

*** Test Cases ***

Test_MQTT_PEER_Default_Template_As_Custom_Template_With_10_points
    [Documentation]    = AT-GPC-MqttPeerCustomTemplate-1 =
    [Tags]    protocol_mqttpx
    ${result}=   MQTT_peer_test    ${10}   MQTTCUSTOM  ${DEV_IP}    ${USERNAME}    ${PASSWORD}  ${SYNC_Location}  ${broker_address}    ${broker_port}     ${pub_topic}   ${sub_topic2}    ${baseslno}     ${baseValue}    ${broker_username}     ${broker_password}      ${isTls}     ${mainip}       ${STANDBY_IP}
    Log Many     ${result}
    Run Keyword If  ${result}[0]==${1}   Log    Test successful
    ...       ELSE    Fail
    Log Many    Expected responses = 10  Responses Received =  ${result}[2]
    Should be Equal  ${result}[0]   ${1}


Test_MQTT_PEER_Custom_Template_Keywords_Analog
    [Documentation]    = AT-GPC-MqttPeerCustomTemplate-2 =
    [Tags]    protocol_mqttpx
    [Setup]    Run Keyword If    ${CustomConfig_download_required}  Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set Broker IP And Download Configuration    ${TestFilesCommonDir}/MQTT/mqttcustom.xml
    ...    AND    Apply Configuration
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set Suite Variable    ${CustomConfig_download_required}    False
    ...    ELSE    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    ${json}  OS.Get Binary File  ${TestFilesCommonDir}/MQTT/mqttcustom_payload.json
    ${json}=    evaluate    json.loads('''${json}''')    json
    set to dictionary    ${json["nodes"][0]}    value=${10}
    set to dictionary    ${json["nodes"][1]}    value=${True}
    ${json_string}=    evaluate    json.dumps(${json})    json
    OS.Create File    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json    ${json_string}
    ${data1}  ${epochTime}=  Subscribe and Publish topic    SyncConnect/keywords/Analog    SyncConnect/Subscriber1    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json
    Log  ${data1}    formatter=repr
    #${data1}=    evaluate    json.loads('''${data1}''')    json
    ${scaledValue}=    Evaluate    ${json["nodes"][0]["value"]}*${10}
    Should Be Equal As Strings    bcd                             ${data1["MessageTemplate"]}   msg=MessageTemplate not equal
    Should Be Equal As Numbers    ${scaledValue}                  ${data1["valueAnalog"]}       msg=Analog Value not equal  # testing scaling
    Should Be Equal As Strings    ${epochTime}                    ${data1["time"]}              msg=time not equal
    Should Be Equal As Numbers    ${2}                            ${data1["datatype"]}          msg=datatype not equal
    Should Be Equal As Numbers    ${17}                           ${data1["pointId"]}           msg=pointId not equal
    Should Be Equal As Strings    CH1N1PR17                       ${data1["AliasName"]}         msg=AliasName not equal
    Should Be True                                                ${data1["IsEvent"]}           msg=IsEvent not True
    Should Be Equal As Strings    ${broker_address}               ${data1["BrokerAddress"]}     msg=Broker Address not equal
    Should Be Equal As Strings    ${clientid1}                    ${data1["clientId"]}          msg=clientId not equal
    Should Not Be Empty                                           ${data1["PublishTime"]}       msg=Publish Time is empty
    Should Not Be Empty                                           ${data1["MqttVersion"]}       msg=Mqtt Version is empty
    Should Be Equal As Strings    user defined                    ${data1["userDefined"]}       msg=clientId not equal

Test_MQTT_PEER_Custom_Template_Keywords_Digital
    [Documentation]    = AT-GPC-MqttPeerCustomTemplate-3 =
    [Tags]    protocol_mqttpx
    [Setup]    Run Keyword If    ${CustomConfig_download_required}  Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set Broker IP And Download Configuration    ${TestFilesCommonDir}/MQTT/mqttcustom.xml
    ...    AND    Apply Configuration
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set Suite Variable    ${CustomConfig_download_required}    False
    ...    ELSE    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    ${json}  OS.Get Binary File  ${TestFilesCommonDir}/MQTT/mqttcustom_payload.json
    ${json}=    evaluate    json.loads('''${json}''')    json
    set to dictionary    ${json["nodes"][0]}    value=${10}
    set to dictionary    ${json["nodes"][1]}    value=${True}
    ${json_string}=    evaluate    json.dumps(${json})    json
    OS.Create File    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json    ${json_string}
    ${data2}  ${epochTime}=  Subscribe and Publish topic    SyncConnect/keywords/Digital    SyncConnect/Subscriber1    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json
    Log  ${data2}    formatter=repr
    #${data2}=    evaluate    json.loads('''${data2}''')     json
    Should Be Equal As Strings    bcd                             ${data2["MessageTemplate"]}   msg=MessageTemplate not equal
    Should Be Equal               ${True}                         ${data2["valueDigital"]}      msg=Digital Value not equal
    Should Be Equal As Strings    ${epochTime}                    ${data2["time"]}              msg=time not equal
    Should Be Equal As Numbers    ${1}                            ${data2["datatype"]}          msg=datatype not equal
    Should Be Equal As Numbers    ${18}                           ${data2["pointId"]}           msg=pointId not equal
    Should Be Equal As Strings    CH1N1PR18                       ${data2["AliasName"]}         msg=AliasName not equal
    Should Be True                                                ${data2["IsEvent"]}           msg=IsEvent not True
    Should Be Equal As Strings    ${broker_address}               ${data2["BrokerAddress"]}     msg=Broker Address not equal
    Should Be Equal As Strings    ${clientid1}                    ${data2["clientId"]}          msg=clientId not equal
    Should Not Be Empty                                           ${data2["PublishTime"]}       msg=Publish Time is empty
    Should Not Be Empty                                           ${data2["MqttVersion"]}       msg=Mqtt Version is empty
    Should Be Equal As Strings    user defined                    ${data2["userDefined"]}       msg=clientId not equal


Test_MQTT_PEER_CUSTOM_TEMPLATE_alarm_analog_LOWLOW
    [Documentation]    = AT-GPC-MqttPeerCustomTemplate-4 =
    [Tags]    protocol_mqttpx
    [Setup]    Run Keyword If    ${CustomConfig_download_required}  Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set Broker IP And Download Configuration    ${TestFilesCommonDir}/MQTT/mqttcustom.xml
    ...    AND    Apply Configuration
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set Suite Variable    ${CustomConfig_download_required}    False
    ...    ELSE    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    ${json}  OS.Get Binary File  ${TestFilesCommonDir}/MQTT/mqttcustom_payload.json
    ${json}=    evaluate    json.loads('''${json}''')    json
    set to dictionary    ${json["nodes"][0]}    value=${10}
    ${json_string}=    evaluate    json.dumps(${json})    json
    OS.Create File    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json    ${json_string}
    ${alarm}  ${epochTime}=  Subscribe and Publish topic    tiscada/data/alarm/Monitoring System/1    SyncConnect/Subscriber1    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json
    Log  ${alarm}    formatter=repr
    ##${alarm}=    evaluate    json.loads('''${alarm}''')    json
    Should Be Equal As Strings    low low                    ${alarm["message"]}       msg=message not Low low
    Should Be Equal As Numbers    ${10}                      ${alarm["valueAsNum"]}    msg=alarm value not equal


Test_MQTT_PEER_CUSTOM_TEMPLATE_alarm_analog_LOW
    [Documentation]    = AT-GPC-MqttPeerCustomTemplate-5 =
    [Tags]    protocol_mqttpx
    [Setup]    Run Keyword If    ${CustomConfig_download_required}  Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set Broker IP And Download Configuration    ${TestFilesCommonDir}/MQTT/mqttcustom.xml
    ...    AND    Apply Configuration
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set Suite Variable    ${CustomConfig_download_required}    False
    ...    ELSE    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    ${json}  OS.Get Binary File  ${TestFilesCommonDir}/MQTT/mqttcustom_payload.json
    ${json}=    evaluate    json.loads('''${json}''')    json
    set to dictionary    ${json["nodes"][0]}    value=${40}
    ${json_string}=    evaluate    json.dumps(${json})    json
    OS.Create File    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json    ${json_string}
    ${alarm}  ${epochTime}=  Subscribe and Publish topic    tiscada/data/alarm/Monitoring System/1    SyncConnect/Subscriber1    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json
    Log  ${alarm}    formatter=repr
    #${alarm}=    evaluate    json.loads('''${alarm}''')    json
    Should Be Equal As Strings    low                    ${alarm["message"]}       msg=message not Low
    Should Be Equal As Numbers    ${40}                  ${alarm["valueAsNum"]}    msg=alarm value not equal

Test_MQTT_PEER_CUSTOM_TEMPLATE_alarm_analog_FINE
    [Documentation]    = AT-GPC-MqttPeerCustomTemplate-6 =
    [Tags]    protocol_mqttpx
    [Setup]    Run Keyword If    ${CustomConfig_download_required}  Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set Broker IP And Download Configuration    ${TestFilesCommonDir}/MQTT/mqttcustom.xml
    ...    AND    Apply Configuration
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set Suite Variable    ${CustomConfig_download_required}    False
    ...    ELSE    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    ${json}  OS.Get Binary File  ${TestFilesCommonDir}/MQTT/mqttcustom_payload.json
    ${json}=    evaluate    json.loads('''${json}''')    json
    set to dictionary    ${json["nodes"][0]}    value=${70}
    ${json_string}=    evaluate    json.dumps(${json})    json
    OS.Create File    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json    ${json_string}
    ${alarm}  ${epochTime}=  Subscribe and Publish topic    tiscada/data/alarm/Monitoring System/1    SyncConnect/Subscriber1    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json
    Log  ${alarm}    formatter=repr
    #${alarm}=    evaluate    json.loads('''${alarm}''')    json
    Should Be Equal As Strings    fine                    ${alarm["message"]}       msg=message not fine
    Should Be Equal As Numbers    ${70}                   ${alarm["valueAsNum"]}    msg=alarm value not equal

Test_MQTT_PEER_CUSTOM_TEMPLATE_alarm_analog_HIGH
    [Documentation]    = AT-GPC-MqttPeerCustomTemplate-7 =
    [Tags]    protocol_mqttpx
    [Setup]    Run Keyword If    ${CustomConfig_download_required}  Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set Broker IP And Download Configuration    ${TestFilesCommonDir}/MQTT/mqttcustom.xml
    ...    AND    Apply Configuration
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set Suite Variable    ${CustomConfig_download_required}    False
    ...    ELSE    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    ${json}  OS.Get Binary File  ${TestFilesCommonDir}/MQTT/mqttcustom_payload.json
    ${json}=    evaluate    json.loads('''${json}''')    json
    set to dictionary    ${json["nodes"][0]}    value=${90}
    ${json_string}=    evaluate    json.dumps(${json})    json
    OS.Create File    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json    ${json_string}
    ${alarm}  ${epochTime}=  Subscribe and Publish topic    tiscada/data/alarm/Monitoring System/1    SyncConnect/Subscriber1    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json
    Log  ${alarm}    formatter=repr
    #${alarm}=    evaluate    json.loads('''${alarm}''')    json
    Should Be Equal As Strings    high                    ${alarm["message"]}       msg=message not high
    Should Be Equal As Numbers    ${90}                   ${alarm["valueAsNum"]}    msg=alarm value not equal

Test_MQTT_PEER_CUSTOM_TEMPLATE_alarm_analog_HIGHHIGH
    [Documentation]    = AT-GPC-MqttPeerCustomTemplate-8 =
    [Tags]    protocol_mqttpx
    [Setup]    Run Keyword If    ${CustomConfig_download_required}  Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set Broker IP And Download Configuration    ${TestFilesCommonDir}/MQTT/mqttcustom.xml
    ...    AND    Apply Configuration
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set Suite Variable    ${CustomConfig_download_required}    False
    ...    ELSE    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    ${json}  OS.Get Binary File  ${TestFilesCommonDir}/MQTT/mqttcustom_payload.json
    ${json}=    evaluate    json.loads('''${json}''')    json
    set to dictionary    ${json["nodes"][0]}    value=${120}
    ${json_string}=    evaluate    json.dumps(${json})    json
    OS.Create File    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json    ${json_string}
    ${alarm}  ${epochTime}=  Subscribe and Publish topic    tiscada/data/alarm/Monitoring System/1    SyncConnect/Subscriber1    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json
    Log  ${alarm}    formatter=repr
    #${alarm}=    evaluate    json.loads('''${alarm}''')    json
    Should Be Equal As Strings    high high                    ${alarm["message"]}       msg=message not high high
    Should Be Equal As Numbers    ${120}                       ${alarm["valueAsNum"]}    msg=alarm value not equal


Test_MQTT_PEER_CUSTOM_TEMPLATE_alarm_digital_ON
    [Documentation]    = AT-GPC-MqttPeerCustomTemplate-9 =
    [Tags]    protocol_mqttpx
    [Setup]    Run Keyword If    ${CustomConfig_download_required}  Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set Broker IP And Download Configuration    ${TestFilesCommonDir}/MQTT/mqttcustom.xml
    ...    AND    Apply Configuration
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set Suite Variable    ${CustomConfig_download_required}    False
    ...    ELSE    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    ${json}  OS.Get Binary File  ${TestFilesCommonDir}/MQTT/mqttcustom_payload.json
    ${json}=    evaluate    json.loads('''${json}''')    json
    set to dictionary    ${json["nodes"][1]}    value=${True}
    ${json_string}=    evaluate    json.dumps(${json})    json
    OS.Create File    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json    ${json_string}
    ${alarm}  ${epochTime}=  Subscribe and Publish topic    tiscada/data/alarm/Monitoring System/2    SyncConnect/Subscriber1    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json
    Log  ${alarm}    formatter=repr
    #${alarm}=    evaluate    json.loads('''${alarm}''')    json
    Should Be Equal As Strings    on                    ${alarm["message"]}       msg=message not on
    Should Be Equal As Numbers    ${1}                  ${alarm["valueAsNum"]}    msg=alarm value as number not equal
    Should Be Equal As Numbers    ${True}               ${alarm["valueAsBool"]}   msg=alarm value not as bool equal

Test_MQTT_PEER_CUSTOM_TEMPLATE_alarm_digital_OFF
    [Documentation]    = AT-GPC-MqttPeerCustomTemplate-10 =
    [Tags]    protocol_mqttpx
    [Setup]    Run Keyword If    ${CustomConfig_download_required}  Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set Broker IP And Download Configuration    ${TestFilesCommonDir}/MQTT/mqttcustom.xml
    ...    AND    Apply Configuration
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set Suite Variable    ${CustomConfig_download_required}    False
    ...    ELSE    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    ${json}  OS.Get Binary File  ${TestFilesCommonDir}/MQTT/mqttcustom_payload.json
    ${json}=    evaluate    json.loads('''${json}''')    json
    set to dictionary    ${json["nodes"][1]}    value=${False}
    ${json_string}=    evaluate    json.dumps(${json})    json
    OS.Create File    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json    ${json_string}
    ${alarm}  ${epochTime}=  Subscribe and Publish topic    tiscada/data/alarm/Monitoring System/2    SyncConnect/Subscriber1    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json
    Log  ${alarm}    formatter=repr
    #${alarm}=    evaluate    json.loads('''${alarm}''')    json
    Should Be Equal As Strings    off                   ${alarm["message"]}         msg=message not off
    Should Be Equal As Numbers    ${0}                  ${alarm["valueAsNum"]}      msg=value as number not equal
    Should Be Equal As Numbers    ${False}              ${alarm["valueAsBool"]}     msg=value not as bool equal

#    set to dictionary    ${json["nodes"][1]}    value=0
#    ${json_string}=    evaluate    json.dumps(${json})    json
#    OS.Create File    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json    ${json_string}
#    ${alarm}  ${epochTime}=  Subscribe and Publish topic    tiscada/data/alarm/Monitoring System/2    SyncConnect/Subscriber1    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json
#    Log  alarm ${alarm}
#    ${alarm}=    evaluate    json.loads('''${alarm}''')    json
#    Should Be Equal As Strings    intermediate                    ${alarm["message"]}       msg=message not intermediate
#
#    set to dictionary    ${json["nodes"][1]}    value=${None}
#    ${json_string}=    evaluate    json.dumps(${json})    json
#    OS.Create File    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json    ${json_string}
#    ${alarm}  ${epochTime}=  Subscribe and Publish topic    tiscada/data/alarm/Monitoring System/2    SyncConnect/Subscriber1    ${TestFilesCommonDir}/MQTT/mqttcustom_payload_temp.json
#    Log  alarm ${alarm}
#    ${alarm}=    evaluate    json.loads('''${alarm}''')    json
#    Should Be Equal As Strings    faulty                    ${alarm["message"]}       msg=message not faulty

#Detail quality tag tests

MqttPeerPublisher-Quality-Overflow-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detail quality not as expected ${json_recvd}

MqttPeerPublisher-Quality-OutOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x100}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=quality not invalid as expected ${json_recvd}

MqttPeerPublisher-Quality-BadReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x40}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual not as expected ${json_recvd}

MqttPeerPublisher-Quality-OverflowAndBadReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x41}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual not as expected ${json_recvd}

MqttPeerPublisher-Quality-Blocked-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked not as expected ${json_recvd}

MqttPeerPublisher-Quality-NonTopical-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2000}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity not as expected ${json_recvd}

MqttPeerPublisher-Quality-Valid
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    good
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity not as expected ${json_recvd}
    Should Be Equal As Strings
    ...    process
    ...    ${json_recvd["Quality"]["qc"]["source"]}
    ...    msg=source not as expected ${json_recvd}

# Tests for quality source tag

MqttPeerPublisher-Quality-Substituted-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    substituted
    ...    ${json_recvd["Quality"]["qc"]["source"]}
    ...    msg=source not substituted as expected ${json_recvd}
