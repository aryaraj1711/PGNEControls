*** Settings ***
Resource          ../../GlobalResources/Resource.robot
Resource          ../../../fs/GlobalResources/Resource.robot
Resource          Resource.robot
Resource          mqttPeerResource.robot
Resource          ../../../dccp/GlobalResources/Resource.robot
Suite Setup       Run Keywords     Install and License SyncConnect
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Check whether Firmware is running
...    AND    Switch to standby
...    AND    Check whether Firmware is running    ${STANDBY_IP}    ${STANDBYUSERNAME}    ${STANDBYPASSWORD}     standby

Test Setup    Run Keywords    Open Connection And Log In     ${STANDBY_IP}    ${STANDBYUSERNAME}    ${STANDBYPASSWORD}    standby
...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    main
...    AND    Check whether firmware is running
Test Teardown     Run Keywords    Check for Memory Leak
...    AND     Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
...    AND     Run Keyword If Test Failed    Log communication log    ${STANDBY_IP}    5683
...    AND     Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}    ${mainip}
...    AND     Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}    ${standbyip}
...    AND     Stop_Traff_Monitor    ${mainip}
...    AND     Stop_Traff_Monitor    ${standbyip}
...    AND     post teardown actions
Suite Teardown    Run Keywords     Uninstall SyncConnect on standby
...    AND    Close all connections

*** Variables ***
${DEV_IP}               192.168.100.214
${PORT}                 5683
${USERNAME}             user
${PASSWORD}             kalki
${STANDBYUSERNAME}      ${USERNAME}
${STANDBYPASSWORD}      ${PASSWORD}
# ${SYNC_Location}        /home/${USERNAME}/SYNCConnect
${ROOT_Location}        ${SYNC_Location}
${msg}                  {"GENPOINT": [{"Gateway PointId": 1,"Tag Id": "xyz","Value": 100.0,"Time": 1569487883,"Quality": 128,"Event": true,"Alias Name": "Source data point Alias Name","Description": "This is a published point description"}]}
${DNPport}              ${20000}
${sub_topic}            SyncConnect/Publisher1
${pub_topic}            SyncConnect/test
${sub_topic2}           SyncConnect/Publisher2
${pointer}              /GENPOINT/0/Gateway PointId
${numberOfPoints}       ${10}
${slaveName}            MQTT
${baseValue}            ${40}
${baseslno}             100001BD
${broker_username}
${broker_password}
${isTls}                False
${mainip}               ${DEV_IP}
${STANDBY_IP}            192.168.100.18
${mainaliasip}		    192.168.155.42
${standbyaliasip}        192.168.155.52
# Loopback ip should be used always
${broker_address}        192.168.100.65
#${ethname}              enp0s3
${killmosquitto}        systemctl stop mosquitto
${broker_port}          ${1883}
${CONFIG_FILE}          ${CURDIR}/../../../Libs/Config_Gen/ConfigBundle/Config.xml
${HSB_CONFIG_FILE}       ${CURDIR}/../../../Libs/Config_Gen/HSBConfig.xml
${HSB_MQTT_FILE_MAIN}       ${TestFilesCommonDir}/MQTT/Hsb_mqttMain.xml
${HSB_MQTT_FILE_STANDBY}       ${TestFilesCommonDir}/MQTT//Hsb_mqttStandby.xml
${HSB_WRAPPER}                  ${CURDIR}/../../../TestFiles/common/MQTT/ConfigWrapper/ConfigWrapper.tar.gz



*** Keywords ***



*** Test Cases ***

Test_MQTT_PEER_With_10_points
    [Tags]    protocol_mqttpx    not_ready
    ${result}=   Run Test With HSB    ${10}   ${slaveName}  ${DEV_IP}    ${USERNAME}    ${PASSWORD}  ${SYNC_Location}  ${broker_address}    ${broker_port}     ${pub_topic}   ${sub_topic2}    ${baseslno}     ${baseValue}    ${broker_username}     ${broker_password}      ${isTls}     ${mainip}       ${STANDBY_IP}
    Log Many     ${result}
    Run Keyword If  ${result}[0]==${1}   Log    Test successful
    ...       ELSE    Log   test failed
    Log Many    Expected responses = 10  Responses Received =  ${result}[2]
    Should be Equal  ${result}[0]   ${1}

TEST_HSB_REVERSE_BROKER
    [Tags]    protocol_mqttpx    not_ready
    ${result}=   Do HSB Reverse Switchover    ${10}   ${slaveName}  ${DEV_IP}    ${USERNAME}    ${PASSWORD}  ${SYNC_Location}  ${broker_address}    ${broker_port}     ${pub_topic}   ${sub_topic2}    ${baseslno}     ${baseValue}    ${broker_username}     ${broker_password}      ${isTls}     ${mainip}       ${STANDBY_IP}
    Log Many     ${result}
    Run Keyword If  ${result}==${1}   Log    Test successful
    ...       ELSE    Log   test failed

#SECOND_TEST_HSB_REVERSE_BROKER
#    Sleep    2s
#    ${result}=   Do HSB Reverse Switchover    ${10}   ${slaveName}  ${DEV_IP}    ${USERNAME}    ${PASSWORD}  ${SYNC_Location}  ${broker_address}    ${broker_port}     ${pub_topic}   ${sub_topic2}    ${baseslno}     ${baseValue}    ${broker_username}     ${broker_password}      ${isTls}     ${mainip}       ${STANDBY_IP}
#    Log Many     ${result}
#    Run Keyword If  ${result}==${1}   Log    Test successful
#    ...       ELSE    Log   test failed


Test_MQTT_PEER_HSB_CLOSING_BROKER
    [Tags]    protocol_mqttpx    not_ready
   ${result}=   Run MQTT Client channelfailure With HSB    ${10}   ${slaveName}  ${DEV_IP}    ${USERNAME}    ${PASSWORD}  ${SYNC_Location}  ${broker_address}    ${broker_port}     ${pub_topic}   ${sub_topic2}    ${baseslno}     ${baseValue}    ${broker_username}     ${broker_password}      ${isTls}     ${mainip}       ${STANDBY_IP}
   Log Many     ${result}
    Run Keyword If  ${result}[0]==${1}   Log    Test successful
    ...       ELSE    Log   test failed
    Log Many    Expected responses = 10  Responses Received =  ${result}[2]
    Should be Equal  ${result}[0]   ${1}

MqttHsb-MainStandbySwitchOver-DeviceDown

    [Tags]      protocol_mqttpx    not_ready
    [setup]     Run Keywords        switch to main
    ...    AND    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    ...    AND    Put config in Bundle and download configuration     ${HSB_MQTT_FILE_MAIN}       ${TestFilesCommonDir}/MQTT/ConfigWrapper/         ConfigWrapper.tar.gz          
    ...    AND    Apply configuration
    ...    AND    Switch to standby
    ...    AND    Put config in Bundle and download configuration     ${HSB_MQTT_FILE_STANDBY}      ${TestFilesCommonDir}/MQTT/ConfigWrapper/         ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    # ...    AND    Start_Traff_Monitor    ${1}    ${2}

    # [Teardown]    Run Keywords    fetch
    # ...    AND    Stop_Traff_Monitor
    # ...    AND    MQTTLibrary.unsubscribe    topic=MainPub
    # ...    AND    MQTTLibrary.unsubscribe    topic=MainStandby
    # ...    AND    MQTTLibrary.Disconnect   

    ${MainPubs}=    MQTTLibrary.Subscribe    topic=MainPub  qos=${0}  timeout=${0}    limit=${0}
    ${StandbyPubs}=    MQTTLibrary.Subscribe    topic=MainStandby  qos=${0}  timeout=${0}    limit=${0}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=KIOE/Subscriber1    payload={"a1":10}   retain=False
    Run Keyword    Wait Until Keyword Succeeds    10x    1s    Length Should be     ${MainPubs}    ${1}
    Run Keyword    Wait Until Keyword Succeeds    10x    1s    Should Be Empty     ${StandbyPubs}
    Log     ${MainPubs}[0]
    Switch to main
    Stop SyncConnect
    Sleep   5s
    # Stop Firmware
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=KIOE/Subscriber1    payload={"a1":80}   retain=False
    Run Keyword and Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Length Should Be     ${StandbyPubs}      ${1}
    Run Keyword and Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Length Should Be     ${MainPubs}     ${1}     
    Log      ${StandbyPubs}[0]
    Start SyncConnect
    Switch to standby
    Stop SyncConnect
    Sleep     5s
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=KIOE/Subscriber1    payload={"a1":10}   retain=False
    Run Keyword and Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Length Should Be     ${MainPubs}     ${2}
    Run Keyword and Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Length Should Be     ${StandbyPubs}      ${1}
    Log    ${MainPubs}[1]
    MQTTLibrary.unubscribe    topic=MainPub
    MQTTLibrary.unubscribe    topic=MainStandby
    MQTTLibrary.Disconnect



