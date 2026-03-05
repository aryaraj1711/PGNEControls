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
...    AND    Get_Traff_Monitor_log    ${1}
...    AND    Stop_Traff_Monitor
...    AND    Check for Memory Leak
...    AND    post teardown actions
Suite Teardown    Close all connections
Test Template    MQTT_Test_Template
Default Tags        protocol_mqttpx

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
${broker_host_username}    vagrant
${broker_host_password}    vagrant
${brokeralias}    192.168.65.65

*** Keywords ***
MQTT_Test_Template
    [Tags]    protocol_mqttpx
    [Arguments]    ${noofPoints}
    ${result}=   MQTT_peer_test    ${noofPoints}   ${slaveName}  ${DEV_IP}    ${USERNAME}    ${PASSWORD}  ${SYNC_Location}  ${broker_address}    ${broker_port}     ${pub_topic}   ${sub_topic2}    ${baseslno}     ${baseValue}    ${broker_username}     ${broker_password}      ${isTls}     ${mainip}       ${STANDBY_IP}
    Log Many     ${result}
    Run Keyword If  ${result}[0]==${1}   Log    Test successful
    ...       ELSE   Fail
    Log Many    Expected responses = ${noofPoints}  Responses Received =  ${result}[2]
    Should be Equal  ${result}[0]   ${1}


*** Test Cases ***                  noofPoints

Test_MQTT_PEER_With_10_points       ${10}
    [Documentation]    = AT-GPC-MqttPeerMultiPointTest-1 =

Test_MQTT_PEER_With_100_points      ${100}
    [Documentation]    = AT-GPC-MqttPeerMultiPointTest-2 =

Test_MQTT_PEER_With_200_points      ${200}
    [Documentation]    = AT-GPC-MqttPeerMultiPointTest-3 =

Test_MQTT_PEER_With_300_points      ${300}
    [Documentation]    = AT-GPC-MqttPeerMultiPointTest-4 =

Test_MQTT_PEER_With_400_points      ${400}
    [Documentation]    = AT-GPC-MqttPeerMultiPointTest-5 =

Test_MQTT_PEER_With_500_points      ${500}
    [Documentation]    = AT-GPC-MqttPeerMultiPointTest-6 =

Test_MQTT_PEER_With_600_points      ${600}
    [Documentation]    = AT-GPC-MqttPeerMultiPointTest-7 =
    [Tags]    protocol_mqttpx

Test_MQTT_PEER_With_800_points      ${800}
    [Documentation]    = AT-GPC-MqttPeerMultiPointTest-8 =
    [Tags]    protocol_mqttpx

Test_MQTT_PEER_With_980_points     ${980}
    [Documentation]    = AT-GPC-MqttPeerMultiPointTest-9 =
    [Tags]    protocol_mqttpx
