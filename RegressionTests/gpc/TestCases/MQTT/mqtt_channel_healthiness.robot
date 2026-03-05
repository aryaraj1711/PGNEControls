*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../../GlobalResources/IEC104MasterSimulatorResource.robot
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Resource                mqttPeerResource.robot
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
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Pull and tag docker image from repo     ${IEC104_simulator}

Suite Teardown    Run Keywords    Remove 104 simulator file from external device
...    AND    start mosquitto broker
...    AND    Close all connections

*** Variables ***
${config_mqtt_without_timeout}      ${TestFilesCommonDir}/MQTT/mqtt_subscriber_withtimeout.xml
${config_mqtt_with_timeout}         ${TestFilesCommonDir}/MQTT/mqtt_subscriber_diganostic_withtimeout10.xml
${config_mqtt_chhelath}             ${TestFilesCommonDir}/MQTT/mqtt_subscriber_chhealthiness.xml
${config_mqtt_disconect}             ${TestFilesCommonDir}/MQTT/mqtt_subscriber_disconnect.xml
${config_mqtt_disconect_withtime}     ${TestFilesCommonDir}/MQTT/mqtt_subscriber_disconnect_timeout.xml
${config_mqtt_reconect_withtime}     ${TestFilesCommonDir}/MQTT/mqtt_subscriber_reconnect_timeout.xml
${config_mqtt_reconect_withtime_multi}     ${TestFilesCommonDir}/MQTT/mqtt_subscriber_withtimeout_multi.xml
${config_mqtt_reconect_withtime_diag}     ${TestFilesCommonDir}/MQTT/mqtt_subscriber_withtimeout_diagevent.xml
${config_mqtt_MultipleProfileEvents}     ${TestFilesCommonDir}/MQTT/mqtt_subscriber_MultipleProfileEvents.xml
${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
${restport}                             ${10000}
${autoreconnect}                        ${1}
${config_mqtt_retry}     ${TestFilesCommonDir}/MQTT/mqtt_brocker_retry.xml

*** Keywords ***
Config download and apply
    [Arguments]    ${configfilelocation}
    Set Broker IP And Download Configuration    ${configfilelocation} 
    Apply Configuration

*** test cases ***
MQTTSubscriber-ChannelHealthiness
    [Documentation]    = mqtt-points =
    [Tags]     protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_chhelath}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${chnlHealthMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${chnlHealthMsg}
    Log    ${chnlHealthMsg}

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":124,"id":0}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    15x    1s    Length should be    ${chnlHealthMsg}    ${2}
    Log    ${chnlHealthMsg}

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs1    payload={"value":124,"id":0}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    15x    1s    Length should be    ${chnlHealthMsg}    ${3}
    Log    ${chnlHealthMsg}

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs2    payload={"value":124,"id":0}    retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    15x    1s    Length should be    ${chnlHealthMsg}    ${4}
    Log    ${chnlHealthMsg}
    Set Suite Variable     ${chnlHealthMsg}

MQTTSubscriber-ChannelHealthiness3-AllOffline
    [Documentation]    = mqtt-points =
    [Tags]     protocol_mqttpx
    ${chnlHealthMsg}=    Set variable    ${chnlHealthMsg}[0]
    ${chnlHealthMsg}=    Convert string to json    ${chnlHealthMsg} 
    ${ChHealth}=    Get value from json    ${chnlHealthMsg}    $.value 
    ${value}=    Set variable    ${ChHealth}[0]
    Should be equal     ${value}       ${3}

MQTTSubscriber-ChannelHealthiness2-BelowHalf
    [Documentation]    = mqtt-points =
    [Tags]     protocol_mqttpx
    ${chnlHealthMsg}=    Set variable    ${chnlHealthMsg}[1]
    ${chnlHealthMsg}=    Convert string to json    ${chnlHealthMsg} 
    ${ChHealth}=    Get value from json    ${chnlHealthMsg}    $.value 
    ${value}=    Set variable    ${ChHealth}[0]
    Should be equal     ${value}       ${2}
MQTTSubscriber-ChannelHealthiness1-HalfOrAbove
    [Documentation]    = mqtt-points =
    [Tags]     protocol_mqttpx
    ${chnlHealthMsg}=    Set variable    ${chnlHealthMsg}[2]
    ${chnlHealthMsg}=    Convert string to json    ${chnlHealthMsg} 
    ${ChHealth}=    Get value from json    ${chnlHealthMsg}    $.value 
    ${value}=    Set variable    ${ChHealth}[0]
    Should be equal     ${value}       ${1}
MQTTSubscriber-ChannelHealthiness0-AllOnline
    [Documentation]    = mqtt-points =
    [Tags]     protocol_mqttpx
    ${chnlHealthMsg}=    Set variable    ${chnlHealthMsg}[3]
    ${chnlHealthMsg}=    Convert string to json    ${chnlHealthMsg} 
    ${ChHealth}=    Get value from json    ${chnlHealthMsg}    $.value 
    ${value}=    Set variable    ${ChHealth}[0]
    Should be equal     ${value}       ${0}


Subscriber-WithTimeout-AfterTimeoutPeriod
    [Documentation]    = mqtt-points =
    [Tags]     protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_with_timeout}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords  MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop all IEC104 master simulators
    ...    AND    fetch log and check Leak
    ...    AND    post teardown actions

    ${TimeoutMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"v1":2}   retain=False
    Sleep    12s
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"v1":2}   retain=False
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    7x    1s    Length should be    ${TimeoutMsg}    ${3}
    Set suite variable      ${TimeoutMsg}
    ${recvdMsg}=    Set variable    ${TimeoutMsg}[1]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${quality}=    Get value from json    ${recvdMsg}    $.quality 
    ${quality}=    Set variable    ${quality}[0]
    Should be equal     ${quality}       ${8192}

Subscriber-WithtTimeout-SubMsg-AfterTimeout
    [Documentation]    = mqtt-points =
    [Tags]     protocol_mqttpx
    ${recvdMsg}=    Set variable    ${TimeoutMsg}[2]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${recvdMsg}=    Get value from json    ${recvdMsg}    $.quality 
    ${quality}=    Set variable    ${recvdMsg}[0]
    Should be equal     ${quality}       ${0}

Subscriber-WithTimeout-BrokerDisconnection
    [Documentation]    = mqtt-points =
    [Tags]     protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_disconect_withtime}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup IEC104 master simulator    ${restport}    ${autoreconnect}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop all IEC104 master simulators
    ...    AND    start mosquitto broker
    ...    AND    post teardown actions

     MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"v1":10}   retain=False
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    stop mosquitto broker
    ${v1}=    get data from connection point    ${restport}    ${34}    ${1}
    ${v2}=    get data from connection point    ${restport}    ${30}    ${1}

    ${v1}=    Convert string to json    ${v1}
    ${val1}=    Get value from json    ${v1}    $.value
    ${qaul1}=    Get value from json    ${v1}    $.quality
    Should be equal    ${val1}[0]    10
    Should be equal    ${qaul1}[0]    0
    ${v2}=    Convert string to json    ${v2}
    ${val2}=    Get value from json    ${v2}    $.value
    Should be equal    ${val2}[0]    1
    sleep    20s
     ${v1}=    get data from connection point    ${restport}    ${34}    ${1}
    ${v2}=    get data from connection point    ${restport}    ${30}    ${1}
    Log    ${v1}
    Log    ${v2}
    ${v1}=    Convert string to json    ${v1}
    ${val1}=    Get value from json    ${v1}    $.value
    ${qaul1}=    Get value from json    ${v1}    $.quality
    Should be equal    ${val1}[0]    10
    Should be equal    ${qaul1}[0]    64
    ${v2}=    Convert string to json    ${v2}
    ${val2}=    Get value from json    ${v2}    $.value
    Should be equal    ${val2}[0]    0


Subscriber-WithoutTimeout-BrokerReconnect
    [Documentation]    = mqtt-points =
    [Tags]     protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_disconect}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup IEC104 master simulator    ${restport}    ${autoreconnect}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop all IEC104 master simulators
    ...    AND    start mosquitto broker
    ...    AND    post teardown actions

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"v1":10}   retain=False
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    stop mosquitto broker
    ${v1_timeout}=    get data from connection point    ${restport}    ${34}    ${1}
    ${v2_timeout}=    get data from connection point    ${restport}    ${30}    ${1}
    Set suite variable      ${v2_timeout}
    Set suite variable      ${v1_timeout}
    ${v2_timeout}=    Convert string to json    ${v2_timeout}
    ${v2_timeout}=    Get value from json    ${v2_timeout}    $.value
    Should be equal    ${v2_timeout}[0]    0
    start mosquitto broker
    sleep     8s
    ${v2}=    get data from connection point    ${restport}    ${30}    ${1}
    ${v2}=    Convert string to json    ${v2}
    ${val2}=    Get value from json    ${v2}    $.value
    Should be equal    ${val2}[0]    1

Subscriber-WithoutTimeout-BrokerDisconnect
    [Documentation]    = mqtt-points =
    [Tags]     protocol_mqttpx
    ${v1}=    Convert string to json    ${v1_timeout}
    ${val1}=    Get value from json    ${v1}    $.value
    ${qaul1}=    Get value from json    ${v1}    $.quality
    Should be equal    ${val1}[0]    10
    Should be equal    ${qaul1}[0]    64
    ${v2}=    Convert string to json    ${v2_timeout}
    ${val2}=    Get value from json    ${v2}    $.value
    Should be equal    ${val2}[0]    0

Subscriber-WithAndWithoutTimeout-MultipleNodes
    [Documentation]    = mqtt-points =
    [Tags]     protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_reconect_withtime_multi}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup IEC104 master simulator    ${restport}    ${autoreconnect}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop all IEC104 master simulators
    ...    AND    start mosquitto broker
    ...    AND    post teardown actions

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"v1":10}   retain=False
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs1    payload={"v1":10}   retain=False
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs2    payload={"v1":10}   retain=False
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    stop mosquitto broker
    ${v1}=    get data from connection point    ${restport}    ${30}    ${1}
    ${v2}=    get data from connection point    ${restport}    ${30}    ${2}
    ${v3}=    get data from connection point    ${restport}    ${30}    ${3}
    Log    ${v1}
    Log    ${v2}
    Log    ${v3}
    ${v1}=    Convert string to json    ${v1}
    ${val1}=    Get value from json    ${v1}    $.value
    Should be equal    ${val1}[0]    1
    ${v2}=    Convert string to json    ${v2}
    ${val2}=    Get value from json    ${v2}    $.value
    Should be equal    ${val2}[0]    1
    ${v3}=    Convert string to json    ${v3}
    ${val3}=    Get value from json    ${v3}    $.value
    Should be equal    ${val3}[0]    1
    sleep    20s
    ${v1}=    get data from connection point    ${restport}    ${30}    ${1}
    ${v2}=    get data from connection point    ${restport}    ${30}    ${2}
    ${v3}=    get data from connection point    ${restport}    ${30}    ${3}
    Log    ${v1}
    Log    ${v2}
    Log    ${v3}
    ${v1}=    Convert string to json    ${v1}
    ${val1}=    Get value from json    ${v1}    $.value
    Should be equal    ${val1}[0]    0
    ${v2}=    Convert string to json    ${v2}
    ${val2}=    Get value from json    ${v2}    $.value
    Should be equal    ${val2}[0]    0
    ${v3}=    Convert string to json    ${v3}
    ${val3}=    Get value from json    ${v3}    $.value
    Should be equal    ${val3}[0]    0

Subscriber-Diaganostic-Point-on-EventUpdate
    [Documentation]    = mqtt-points =
    [Tags]     protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_reconect_withtime_diag}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup IEC104 master simulator    ${restport}    ${autoreconnect}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop all IEC104 master simulators
    ...    AND    post teardown actions

    
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"v1":10}   retain=False
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs1    payload={"v1":10}   retain=False
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs2    payload={"v1":10}   retain=False
    sleep   4s
    ${v1}=    get data from connection point    ${restport}    ${30}    ${1}
    ${v2}=    get data from connection point    ${restport}    ${30}    ${2}
    ${v3}=    get data from connection point    ${restport}    ${30}    ${3}
    Log    ${v1}
    Log    ${v2}
    Log    ${v3}
    ${v1}=    Convert string to json    ${v1}
    ${val1}=    Get value from json    ${v1}    $.value
    Should be equal    ${val1}[0]    1
    ${v2}=    Convert string to json    ${v2}
    ${val2}=    Get value from json    ${v2}    $.value
    Should be equal    ${val2}[0]    1
    ${v3}=    Convert string to json    ${v3}
    ${val3}=    Get value from json    ${v3}    $.value
    Should be equal    ${val3}[0]    1

    sleep    15s
    ${v1_diagoff}=    get data from connection point    ${restport}    ${30}    ${1}
    ${v2_diagoff}=    get data from connection point    ${restport}    ${30}    ${2}
    ${v3_diagoff}=    get data from connection point    ${restport}    ${30}    ${3}
    Set Suite Variable     ${v1_diagoff}
    Set Suite Variable     ${v2_diagoff}
    Set Suite Variable     ${v3_diagoff}


Subscriber-Diaganostic-Point-Off-EventUpdate
    [Documentation]    = mqtt-points =
    [Tags]     protocol_mqttpx
    ${v1_diagoff}=    Convert string to json    ${v1_diagoff}
    ${v1_diagoff}=    Get value from json    ${v1_diagoff}    $.value
    Should be equal    ${v1_diagoff}[0]    0
    ${v2_diagoff}=    Convert string to json    ${v2_diagoff}
    ${v2_diagoff}=    Get value from json    ${v2_diagoff}    $.value
    Should be equal    ${v2_diagoff}[0]    0
    ${v3_diagoff}=    Convert string to json    ${v3_diagoff}
    ${v3_diagoff}=    Get value from json    ${v3_diagoff}    $.value
    Should be equal    ${v3_diagoff}[0]    0
    
Subscriber-TimeoutEnabled-MultipleProfileEvents
    [Documentation]    = mqtt-points =
    [Tags]     protocol_mqttpx      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_MultipleProfileEvents}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup IEC104 master simulator    ${restport}    ${autoreconnect}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop all IEC104 master simulators
    ...    AND    post teardown actions

    
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"v1":10,"v2":10}   retain=False
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    ${v1}=    get data from connection point    ${restport}    ${34}    ${1}
    ${v3}=    get data from connection point    ${restport}    ${34}    ${2}
    ${v2}=    get data from connection point    ${restport}    ${30}    ${1}
    Log    ${v1}
    Log    ${v2}
    Log    ${v3}
    ${v1}=    Convert string to json    ${v1}
    ${val1}=    Get value from json    ${v1}    $.value
    ${qaul1}=    Get value from json    ${v1}    $.quality
    Should be equal    ${val1}[0]    10
    Should be equal    ${qaul1}[0]    0
    ${v3}=    Convert string to json    ${v3}
    ${val3}=    Get value from json    ${v3}    $.value
    ${qaul3}=    Get value from json    ${v3}    $.quality
    Should be equal    ${val3}[0]    10
    Should be equal    ${qaul3}[0]    0
    ${v2}=    Convert string to json    ${v2}
    ${val2}=    Get value from json    ${v2}    $.value
    Should be equal    ${val2}[0]   1

    sleep   10s
    ${v1}=    get data from connection point    ${restport}    ${34}    ${1}
    ${v3}=    get data from connection point    ${restport}    ${34}    ${2}
    ${v2}=    get data from connection point    ${restport}    ${30}    ${1}
    Log    ${v1}
    Log    ${v2}
    Log    ${v3}
    ${v1}=    Convert string to json    ${v1}
    ${val1}=    Get value from json    ${v1}    $.value
    ${qaul1}=    Get value from json    ${v1}    $.quality
    Should be equal    ${val1}[0]    10
    Should be equal    ${qaul1}[0]    64
    ${v3}=    Convert string to json    ${v3}
    ${val3}=    Get value from json    ${v3}    $.value
    ${qaul3}=    Get value from json    ${v3}    $.quality
    ${timefirstv3}=    Get value from json    ${v3}    $.time
     Should be equal    ${val3}[0]    10
    Should be equal    ${qaul3}[0]    64
    ${v2}=    Convert string to json    ${v2}
    ${val2}=    Get value from json    ${v2}    $.value
    Should be equal    ${val2}[0]   0

    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"v1":10}   retain=False
    sleep    4s
    ${v1}=    get data from connection point    ${restport}    ${34}    ${1}
    ${v3}=    get data from connection point    ${restport}    ${34}    ${2}
    Log    ${v1}
    Log    ${v3}
    ${v1}=    Convert string to json    ${v1}
    ${val1}=    Get value from json    ${v1}    $.value
    ${qaul1}=    Get value from json    ${v1}    $.quality
    ${time1}=    Get value from json    ${v1}    $.time
    Should be equal    ${val1}[0]    10
    Should be equal    ${qaul1}[0]    0
    ${v3}=    Convert string to json    ${v3}
    ${val3}=    Get value from json    ${v3}    $.value
    ${qaul3}=    Get value from json    ${v3}    $.quality
     ${time2}=    Get value from json    ${v3}    $.time
     Should be equal    ${val3}[0]    10
    Should be equal    ${qaul3}[0]    64
    Should Be Equal     ${time2}[0]    ${timefirstv3}[0]

    sleep    10s
    ${v1}=    get data from connection point    ${restport}    ${34}    ${1}
    ${v3}=    get data from connection point    ${restport}    ${34}    ${2}
    Log    ${v1}
    Log    ${v3}
    ${v1}=    Convert string to json    ${v1}
    ${val1}=    Get value from json    ${v1}    $.value
    ${qaul1}=    Get value from json    ${v1}    $.quality
    ${time1}=    Get value from json    ${v1}    $.time
    Should be equal    ${val1}[0]    10
    Should be equal    ${qaul1}[0]    64
    ${v3}=    Convert string to json    ${v3}
    ${val3}=    Get value from json    ${v3}    $.value
    ${qaul3}=    Get value from json    ${v3}    $.quality
    ${timenew}=    Get value from json    ${v3}    $.time
    Should be equal    ${val3}[0]    10
    Should be equal    ${qaul3}[0]    64
    Should Be Equal    ${timefirstv3}[0]    ${timenew}[0]

MQTT-Broker-Reconnecting-5seconds
    [Documentation]    = mqtt-points =
    [Tags]     protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop mosquitto broker
    ...    AND    Config download and apply   ${config_mqtt_retry}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    start mosquitto broker
    ...    AND    post teardown actions

    sleep    4s
    start mosquitto broker
    MQTTLibrary.Connect    ${broker_address}
    Enable Mosquitto Broker Logging
    ${recvdMsgt}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsgt}
    Log    ${recvdMsgt}
    ${recvdMsg}=    Set variable    ${recvdMsgt}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${val}=    Get value from json    ${recvdMsg}    $.v
    Should Be Equal As Numbers    ${val}[0]     ${1}