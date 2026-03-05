*** Settings ***
Resource          mqttPeerResource.robot
Resource          Resource.robot
Resource          ../../GlobalResources/Resource.robot

# Suite Setup       Run Keywords     Install and License SyncConnect
# ...    AND    Check and Install Mosquitto
# ...    AND    Setup And Run Mosquitto
# ...    AND    Check whether Firmware is running
# ...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
# ...    AND    Clear Asan Logs
# ...    AND    Get interface name
Test Setup    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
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


MqttPeerPublisher-Quality-0x0000-Valid
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0000}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    good
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity not as expected ${json_recvd}
    Should Be Equal As Strings
    ...    process
    ...    ${json_recvd["Quality"]["qc"]["source"]}
    ...    msg=source not as expected ${json_recvd}
    Should Not Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be false ${json_recvd}
    Should Not Be True
    ...    ${json_recvd["Quality"]["qc"]["disconnected"]}
    ...    msg=disconnected should be false ${json_recvd}

MqttPeerPublisher-Quality-0x0010 inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0010}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0020 inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0020}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate ${json_recvd}


MqttPeerPublisher-Quality-0x0030 inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0030}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0040 badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0040}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference ${json_recvd}

MqttPeerPublisher-Quality-0x0050 badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0050}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0060 badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0060}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate ${json_recvd}

MqttPeerPublisher-Quality-0x0070 badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0070}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0100 outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0100}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange ${json_recvd}

MqttPeerPublisher-Quality-0x0110 outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0110}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inconsistent ${json_recvd}


MqttPeerPublisher-Quality-0x0120 outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0120}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate ${json_recvd}


MqttPeerPublisher-Quality-0x0130 outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0130}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0140 outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0140}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference ${json_recvd}

MqttPeerPublisher-Quality-0x0150 outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0150}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0160 outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0160}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate ${json_recvd}

MqttPeerPublisher-Quality-0x0170 outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0170}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate;inconsistent ${json_recvd}


##

MqttPeerPublisher-Quality-0x0011 overflow;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0011}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0021 overflow;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0021}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate ${json_recvd}


MqttPeerPublisher-Quality-0x0031 overflow;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0031}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0041 overflow;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0041}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference ${json_recvd}

MqttPeerPublisher-Quality-0x0051 overflow;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0051}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0061 overflow;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0061}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate ${json_recvd}

MqttPeerPublisher-Quality-0x0071 overflow;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0071}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0101 overflow;outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0101}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange ${json_recvd}

MqttPeerPublisher-Quality-0x0111 overflow;outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0111}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inconsistent ${json_recvd}


MqttPeerPublisher-Quality-0x0121 overflow;outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0121}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate ${json_recvd}


MqttPeerPublisher-Quality-0x0131 overflow;outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0131}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0141 overflow;outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0141}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference ${json_recvd}

MqttPeerPublisher-Quality-0x0151 overflow;outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0151}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0161 overflow;outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0161}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate ${json_recvd}

MqttPeerPublisher-Quality-0x0171 overflow;outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0171}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate;inconsistent ${json_recvd}

# END


# Adding questionable flag


MqttPeerPublisher-Quality-0x2010 inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2010}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


MqttPeerPublisher-Quality-0x2020 inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2020}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


MqttPeerPublisher-Quality-0x2030 inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2030}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2040 badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2040}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2050 badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2050}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2060 badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2060}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2070 badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2070}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2100 outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2100}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2110 outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2110}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


MqttPeerPublisher-Quality-0x2120 outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2120}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


MqttPeerPublisher-Quality-0x2130 outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2130}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2140 outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2140}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2150 outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2150}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2160 outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2160}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2170 outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2170}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2011 overflow;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2011}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2021 overflow;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2021}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


MqttPeerPublisher-Quality-0x2031 overflow;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2031}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2041 overflow;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2041}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2051 overflow;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2051}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2061 overflow;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2061}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2071 overflow;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2071}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2101 overflow;outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2101}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2111 overflow;outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2111}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


MqttPeerPublisher-Quality-0x2121 overflow;outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2121}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


MqttPeerPublisher-Quality-0x2131 overflow;outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2131}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2141 overflow;outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2141}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2151 overflow;outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2151}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2161 overflow;outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2161}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2171 overflow;outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2171}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


# end questionable


# start invalid;questionable


MqttPeerPublisher-Quality-0x2090 inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2090}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}


MqttPeerPublisher-Quality-0x20A0 inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20A0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}


MqttPeerPublisher-Quality-0x20B0 inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20B0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x20C0 badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20C0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x20D0 badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20D0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x20E0 badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20E0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x20F0 badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20F0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2180 outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2180}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2190 outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2190}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}


MqttPeerPublisher-Quality-0x21A0 outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21A0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}


MqttPeerPublisher-Quality-0x21B0 outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21B0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x21C0 outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21C0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x21D0 outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21D0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x21E0 outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21E0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x21F0 outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21F0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2091 overflow;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2091}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x20A1 overflow;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20A1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}


MqttPeerPublisher-Quality-0x20B1 overflow;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20B1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x20C1 overflow;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20C1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x20D1 overflow;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20D1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x20E1 overflow;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20E1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x20F1 overflow;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20F1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2181 overflow;outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2181}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2191 overflow;outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2191}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}


MqttPeerPublisher-Quality-0x21A1 overflow;outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21A1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}


MqttPeerPublisher-Quality-0x21B1 overflow;outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21B1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x21C1 overflow;outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21C1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x21D1 overflow;outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21D1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x21E1 overflow;outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21E1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

MqttPeerPublisher-Quality-0x21F1 overflow;outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21F1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable ${json_recvd}

# end invalid questionable


#start invalid


MqttPeerPublisher-Quality-0x0090 inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0090}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}


MqttPeerPublisher-Quality-0x00A0 inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00A0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}


MqttPeerPublisher-Quality-0x00B0 inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00B0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x00C0 badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00C0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x00D0 badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00D0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x00E0 badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00E0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x00F0 badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00F0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x0180 outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0180}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x0190 outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0190}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}


MqttPeerPublisher-Quality-0x01A0 outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01A0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}


MqttPeerPublisher-Quality-0x01B0 outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01B0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x01C0 outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01C0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x01D0 outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01D0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x01E0 outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01E0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x01F0 outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01F0}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x0091 overflow;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0091}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x00A1 overflow;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00A1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}


MqttPeerPublisher-Quality-0x00B1 overflow;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00B1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x00C1 overflow;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00C1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x00D1 overflow;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00D1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x00E1 overflow;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00E1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x00F1 overflow;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00F1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x0181 overflow;outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0181}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x0191 overflow;outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0191}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}


MqttPeerPublisher-Quality-0x01A1 overflow;outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01A1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}


MqttPeerPublisher-Quality-0x01B1 overflow;outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01B1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x01C1 overflow;outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01C1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x01D1 overflow;outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01D1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x01E1 overflow;outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01E1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}

MqttPeerPublisher-Quality-0x01F1 overflow;outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01F1}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}


#end of invalid



MqttPeerPublisher-Quality-0x0012 inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0012}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0022 inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0022}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate ${json_recvd}


MqttPeerPublisher-Quality-0x0032 inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0032}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0042 badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0042}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference ${json_recvd}

MqttPeerPublisher-Quality-0x0052 badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0052}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0062 badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0062}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate ${json_recvd}

MqttPeerPublisher-Quality-0x0072 badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0072}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0102 outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0102}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange ${json_recvd}

MqttPeerPublisher-Quality-0x0112 outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0112}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inconsistent ${json_recvd}


MqttPeerPublisher-Quality-0x0122 outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0122}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate ${json_recvd}


MqttPeerPublisher-Quality-0x0132 outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0132}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0142 outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0142}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference ${json_recvd}

MqttPeerPublisher-Quality-0x0152 outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0152}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0162 outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0162}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate ${json_recvd}

MqttPeerPublisher-Quality-0x0172 outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0172}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate;inconsistent ${json_recvd}


##

MqttPeerPublisher-Quality-0x0013 overflow;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0013}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0023 overflow;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0023}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate ${json_recvd}


MqttPeerPublisher-Quality-0x0033 overflow;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0033}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0043 overflow;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0043}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference ${json_recvd}

MqttPeerPublisher-Quality-0x0053 overflow;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0053}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0063 overflow;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0063}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate ${json_recvd}

MqttPeerPublisher-Quality-0x0073 overflow;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0073}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0103 overflow;outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0103}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange ${json_recvd}

MqttPeerPublisher-Quality-0x0113 overflow;outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0113}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inconsistent ${json_recvd}


MqttPeerPublisher-Quality-0x0123 overflow;outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0123}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate ${json_recvd}


MqttPeerPublisher-Quality-0x0133 overflow;outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0133}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0143 overflow;outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0143}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference ${json_recvd}

MqttPeerPublisher-Quality-0x0153 overflow;outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0153}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inconsistent ${json_recvd}

MqttPeerPublisher-Quality-0x0163 overflow;outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0163}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate ${json_recvd}

MqttPeerPublisher-Quality-0x0173 overflow;outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0173}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate;inconsistent ${json_recvd}

# END


# Adding questionable flag


MqttPeerPublisher-Quality-0x2012 inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2012}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


MqttPeerPublisher-Quality-0x2022 inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2022}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


MqttPeerPublisher-Quality-0x2032 inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2032}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2042 badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2042}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2052 badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2052}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2062 badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2062}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2072 badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2072}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2102 outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2102}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2112 outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2112}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


MqttPeerPublisher-Quality-0x2122 outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2122}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


MqttPeerPublisher-Quality-0x2132 outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2132}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2142 outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2142}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2152 outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2152}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2162 outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2162}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2172 outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2172}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2013 overflow;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2013}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2023 overflow;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2023}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


MqttPeerPublisher-Quality-0x2033 overflow;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2033}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2043 overflow;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2043}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2053 overflow;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2053}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2063 overflow;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2063}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2073 overflow;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2073}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2103 overflow;outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2103}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2113 overflow;outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2113}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


MqttPeerPublisher-Quality-0x2123 overflow;outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2123}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


MqttPeerPublisher-Quality-0x2133 overflow;outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2133}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2143 overflow;outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2143}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2153 overflow;outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2153}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2163 overflow;outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2163}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}

MqttPeerPublisher-Quality-0x2173 overflow;outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2173}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=valdity tag should be questionable ${json_recvd}


# end questionable


# start invalid;questionable


MqttPeerPublisher-Quality-0x2092 inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2092}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}


MqttPeerPublisher-Quality-0x20A2 inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20A2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}


MqttPeerPublisher-Quality-0x20B2 inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20B2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x20C2 badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20C2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x20D2 badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20D2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x20E2 badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20E2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x20F2 badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20F2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x2182 outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2182}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x2192 outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2192}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}


MqttPeerPublisher-Quality-0x21A2 outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21A2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}


MqttPeerPublisher-Quality-0x21B2 outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21B2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x21C2 outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21C2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x21D2 outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21D2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x21E2 outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21E2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x21F2 outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21F2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x2093 overflow;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2093}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x20A3 overflow;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20A3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}


MqttPeerPublisher-Quality-0x20B3 overflow;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20B3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x20C3 overflow;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20C3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x20D3 overflow;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20D3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x20E3 overflow;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20E3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x20F3 overflow;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x20F3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x2183 overflow;outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2183}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x2193 overflow;outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x2193}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}


MqttPeerPublisher-Quality-0x21A3 overflow;outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21A3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}


MqttPeerPublisher-Quality-0x21B3 overflow;outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21B3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x21C3 overflow;outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21C3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x21D3 overflow;outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21D3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x21E3 overflow;outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21E3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x21F3 overflow;outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x21F3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid;questionable
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid;questionable
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

# end invalid questionable


#start invalid


MqttPeerPublisher-Quality-0x0092 inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0092}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}


MqttPeerPublisher-Quality-0x00A2 inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00A2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}


MqttPeerPublisher-Quality-0x00B2 inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00B2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x00C2 badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00C2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x00D2 badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00D2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x00E2 badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00E2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x00F2 badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00F2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x0182 outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0182}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x0192 outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0192}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}


MqttPeerPublisher-Quality-0x01A2 outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01A2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}


MqttPeerPublisher-Quality-0x01B2 outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01B2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x01C2 outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01C2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x01D2 outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01D2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x01E2 outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01E2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x01F2 outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01F2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x0093 overflow;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0093}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x00A3 overflow;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00A3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}


MqttPeerPublisher-Quality-0x00B3 overflow;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00B3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x00C3 overflow;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00C3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x00D3 overflow;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00D3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x00E3 overflow;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00E3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x00F3 overflow;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x00F3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x0183 overflow;outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0183}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x0193 overflow;outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x0193}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}


MqttPeerPublisher-Quality-0x01A3 overflow;outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01A3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}


MqttPeerPublisher-Quality-0x01B3 overflow;outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01B3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x01C3 overflow;outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01C3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x01D3 overflow;outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01D3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x01E3 overflow;outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01E3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}

MqttPeerPublisher-Quality-0x01F3 overflow;outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x01F3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}


#end of invalid


# Start of test flag set

MqttPeerPublisher-Quality-0x4012 inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4012}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x4022 inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4022}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x4032 inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4032}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate;inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4042 badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4042}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4052 badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4052}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4062 badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4062}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4072 badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4072}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate;inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4102 outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4102}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4112 outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4112}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x4122 outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4122}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x4132 outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4132}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4142 outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4142}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4152 outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4152}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4162 outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4162}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4172 outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4172}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


##

MqttPeerPublisher-Quality-0x4013 overflow;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4013}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4023 overflow;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4023}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x4033 overflow;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4033}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate;inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4043 overflow;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4043}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4053 overflow;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4053}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4063 overflow;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4063}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4073 overflow;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4073}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4103 overflow;outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4103}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4113 overflow;outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4113}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x4123 overflow;outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4123}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x4133 overflow;outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4133}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4143 overflow;outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4143}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4153 overflow;outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4153}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4163 overflow;outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4163}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

MqttPeerPublisher-Quality-0x4173 overflow;outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4173}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}

# END


#start invalid


MqttPeerPublisher-Quality-0x4092 inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4092}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}



MqttPeerPublisher-Quality-0x40A2 inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x40A2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}



MqttPeerPublisher-Quality-0x40B2 inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x40B2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x40C2 badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x40C2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x40D2 badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x40D2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x40E2 badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x40E2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x40F2 badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x40F2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x4182 outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4182}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x4192 outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4192}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}



MqttPeerPublisher-Quality-0x41A2 outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x41A2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}



MqttPeerPublisher-Quality-0x41B2 outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x41B2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x41C2 outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x41C2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x41D2 outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x41D2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x41E2 outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x41E2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x41F2 outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x41F2}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x4093 overflow;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4093}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x40A3 overflow;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x40A3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}



MqttPeerPublisher-Quality-0x40B3 overflow;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x40B3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x40C3 overflow;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x40C3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x40D3 overflow;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x40D3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x40E3 overflow;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x40E3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x40F3 overflow;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x40F3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x4183 overflow;outOfRange-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4183}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x4193 overflow;outOfRange;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x4193}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}



MqttPeerPublisher-Quality-0x41A3 overflow;outOfRange;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x41A3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}



MqttPeerPublisher-Quality-0x41B3 overflow;outOfRange;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x41B3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x41C3 overflow;outOfRange;badReference-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x41C3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x41D3 overflow;outOfRange;badReference;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x41D3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x41E3 overflow;outOfRange;badReference;inaccurate-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x41E3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}


MqttPeerPublisher-Quality-0x41F3 overflow;outOfRange;badReference;inaccurate;inconsistent-StringForValue1
    [Documentation]
    [Tags]    protocol_mqttpx
    [Setup]    Download And Apply Custom Template Config With Quality Code Information

    ${json_recvd}    Subscribe For Custom JSON After Triggering With Input Quality Flag    ${0x41F3}
    Log Many    ${json_recvd}    formatter=repr
    Should Be Equal As Strings
    ...    overflow;outOfRange;badReference;inaccurate;inconsistent
    ...    ${json_recvd["Quality"]["qc"]["detailQual"]}
    ...    msg=detailQual should be overflow;outOfRange;badReference;inaccurate;inconsistent ${json_recvd}
    Should Be Equal As Strings
    ...    invalid
    ...    ${json_recvd["Quality"]["qc"]["validity"]}
    ...    msg=validity should be invalid ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["operatorBlocked"]}
    ...    msg=operatorBlocked should be true ${json_recvd}
    Should Be True
    ...    ${json_recvd["Quality"]["qc"]["test"]}
    ...    msg=test tag should be true ${json_recvd}



#end of test tag

