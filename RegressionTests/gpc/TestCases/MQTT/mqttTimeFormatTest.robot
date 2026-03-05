*** Settings ***
Resource          ../../GlobalResources/Resource.robot
Resource          mqttPeerResource.robot

Suite Setup       Run Keywords     Install and License SyncConnect
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Check whether Firmware is running

Test Teardown     Run Keywords    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
...    AND    Check for Memory Leak
...    AND    post teardown actions

Suite Teardown    Close all connections

*** Variables ***
${DEV_IP}         192.168.100.39
${PORT}           5683
${USERNAME}       user
${PASSWORD}       kalki
${broker_address}    ${EXT_DEV_IP}
${broker_port}    ${1883}
${sub_topic}      SyncConnect/Publisher1

*** Keywords ***

Configuration download and check mqtt port established
    [Arguments]    ${conf}
    Set Broker IP And Download Configuration    ${TestFilesCommonDir}/MQTT/${conf}
    Apply Configuration
    Check whether process port established    sgl.hex    1883

*** Test Cases ***
ISO8601_Time_Format_Test
    [Documentation]    = AT-GPC-MqttTimeFormatTest-1 =
    [Tags]    protocol_mqttpx
    [Setup]    Configuration download and check mqtt port established    Periodic_Push_Config.xml
    ${match}=    check_time_format_iso8601    ${broker_address}    ${broker_port}    ${sub_topic}
    Should Be True    ${match}

Milliseconds_Epoch_Time_Format_Test
    [Documentation]    = AT-GPC-MqttTimeFormatTest-2 =
    [Tags]    protocol_mqttpx
    [Setup]    Configuration download and check mqtt port established    Periodic_Push_Config_epoch.xml
    ${match}=    check_time_format_epoch    ${broker_address}    ${broker_port}    ${sub_topic}
    Should Be True    ${match}
