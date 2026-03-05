*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../IEEE2030.5/Resource.robot
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Resource                mqttPeerResource.robot
Library                 ../../../Libs/Utils/iputils.py
Library                 Collections
Library                 DateTime
Library                 String


Resource                Resource.robot
Resource                sunspecmodel.robot
Library                 MQTTLibrary
Library                 String
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Check and Install Mosquitto
...    AND    Setup 2030.5 server
...    AND    setup sunspec modbus simulator
...    AND    start sunspec simulator
...    AND    Setup And Run Mosquitto 
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running


Suite Teardown    Run Keywords    Close all connections
...    AND    stop 2030.5 server
...    AND    stop sunspec simulator

*** Variables ***
${701_read}                 ${TestFilesCommonDir}/MQTT/mqtt_sunspec_701_read.xml
${702_read}                 ${TestFilesCommonDir}/MQTT/mqtt_sunspec_702_read.xml
${703_read}                 ${TestFilesCommonDir}/MQTT/mqtt_sunspec_703_read.xml
${704_read}                 ${TestFilesCommonDir}/MQTT/mqtt_sunspec_704_read.xml
${705_read}                 ${TestFilesCommonDir}/MQTT/mqtt_sunspec_705_read.xml

${706_read}                 ${TestFilesCommonDir}/MQTT/mqtt_sunspec_706_read.xml
${707_read}                 ${TestFilesCommonDir}/MQTT/mqtt_sunspec_707_read.xml
${708_read}                 ${TestFilesCommonDir}/MQTT/mqtt_sunspec_708_read.xml
${709_read}                 ${TestFilesCommonDir}/MQTT/mqtt_sunspec_709_read.xml
${710_read}                 ${TestFilesCommonDir}/MQTT/mqtt_sunspec_710_read.xml

${711_read}                 ${TestFilesCommonDir}/MQTT/mqtt_sunspec_711_read.xml
${712_read}                 ${TestFilesCommonDir}/MQTT/mqtt_sunspec_712_read.xml
${713_read}                 ${TestFilesCommonDir}/MQTT/mqtt_sunspec_713_read.xml
${714_read}                 ${TestFilesCommonDir}/MQTT/mqtt_sunspec_714_read.xml
${715_read}                 ${TestFilesCommonDir}/MQTT/mqtt_sunspec_715_read.xml






${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
${db_diagnostics}                                   ${serverdbDir}/2030_5_srv_ScheduledControls.xml


${2030_restport}    ${8081} 
${offlineTimeout}    60

${uint32}    uint32
${uint64}    uint64
${bitfield32}    bitfield32
${string}    string




*** Keywords ***
configure sunspec modbus simulator tcp mqtt
    [Arguments]    ${mod_ip}=${EXT_DEV_IP}       ${sim_port}=1502   ${broker_ip}=${EXT_DEV_IP}    ${mqtt_port}=1883   ${mqttenble}=0    ${mqtt_pubfreq}=30
    &{headers}=    Create Dictionary    Content-Type=application/json
    # create session    session    http://${EXT_DEV_IP}:${2030_restport}
    # ${resp}=    POST on session    session   url=/modbus/setdetails?modip=${mod_ip}&modport=${sim_port}&mqttip=${broker_ip}&mqttport=${mqtt_port}&mqttenable=${mqttenble}&mqttpubfreq=${mqtt_pubfreq}
    ${response}=    Post To Url    http://${EXT_DEV_IP}:${2030_restport}    /modbus/setdetails?modip=${mod_ip}&modport=${sim_port}&mqttip=${broker_ip}&mqttport=${mqtt_port}&mqttenable=${mqttenble}&mqttpubfreq=${mqtt_pubfreq}        headers=${headers}        
   
enable model Publish
    [Arguments]    ${model}
    # create session    session    http://${EXT_DEV_IP}:${2030_restport}
    # ${resp}=    POST on session    session   url=/modbus/enablepublish?modelid=${model}&value=enabled
    ${response}=    Post To Url    http://${EXT_DEV_IP}:${2030_restport}    /modbus/enablepublish?modelid=${model}&value=enabled   
   

disable model Publish
    [Arguments]    ${model}
    # create session    session    http://${EXT_DEV_IP}:${2030_restport}
    ${response}=    Post To Url    http://${EXT_DEV_IP}:${2030_restport}    /modbus/enablepublish?modelid=${model}&value=disabled

Set 2030.5 ip and broker ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Config download 
    [Arguments]    ${configfilelocation}
    Set Broker IP And Download Configuration    ${configfilelocation} 
    



Set Broker Ip
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${EXT_DEV_IP}    Type    URL
    ${id}=    Generate Random String    10
    Set Suite Variable    ${clientid1}    ${id}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    CLIENTID    ${clientid1}    Type    CLIENTID
    ${bundlelocation}=    Run Keyword If    ${changed}==True    Make Config Bundle    ${modifiedConfiglocation}
    ...    ELSE    fail    Unable to set broker ip
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    return    ${CURDIR}

make value change in 
    [Arguments]    ${model}
    ${i}=    Set variable    ${1}
    ${j}=    Set variable    ${0}
    
   IF    "${model}" == "701"
        ${address}    Set Variable    ${701_address}
        ${SF_address}    Set Variable    ${701_SF_address}
        ${type}    Set Variable    ${701_Type}
    ELSE IF    "${model}" == "702"
        ${address}    Set Variable    ${702_address}
        ${SF_address}    Set Variable    ${702_SF_address}
        ${type}    Set Variable    ${702_Type}
    ELSE IF    "${model}" == "703"
        ${address}    Set Variable    ${703_address}
        ${SF_address}    Set Variable    ${703_SF_address}
        ${type}    Set Variable    ${703_Type}
    ELSE IF    "${model}" == "704"
        ${address}    Set Variable    ${704_address}
        ${SF_address}    Set Variable    ${704_SF_address}
        ${type}    Set Variable    ${704_Type}
    ELSE IF    "${model}" == "705"
        ${address}    Set Variable    ${705_address}
        ${SF_address}    Set Variable    ${705_SF_address}
        ${type}    Set Variable    ${705_Type}
    ELSE IF    "${model}" == "706"
        ${address}    Set Variable    ${706_address}
        ${SF_address}    Set Variable    ${706_SF_address}
        ${type}    Set Variable    ${706_Type}
    ELSE IF    "${model}" == "707"
        ${address}    Set Variable    ${707_address}
        ${SF_address}    Set Variable    ${707_SF_address}
        ${type}    Set Variable    ${707_Type}
    ELSE IF    "${model}" == "708"
        ${address}    Set Variable    ${708_address}
        ${SF_address}    Set Variable    ${708_SF_address}
        ${type}    Set Variable    ${708_Type}
    ELSE IF    "${model}" == "709"
        ${address}    Set Variable    ${709_address}
        ${SF_address}    Set Variable    ${709_SF_address}
        ${type}    Set Variable    ${709_Type}
    ELSE IF    "${model}" == "710"
        ${address}    Set Variable    ${710_address}
        ${SF_address}    Set Variable    ${710_SF_address}
        ${type}    Set Variable    ${710_Type}
    ELSE IF    "${model}" == "711"
        ${address}    Set Variable    ${711_address}
        ${SF_address}    Set Variable    ${711_SF_address}
        ${type}    Set Variable    ${711_Type}
    ELSE IF    "${model}" == "712"
        ${address}    Set Variable    ${712_address}
        ${SF_address}    Set Variable    ${712_SF_address}
        ${type}    Set Variable    ${712_Type}
    ELSE IF    "${model}" == "713"
        ${address}    Set Variable    ${713_address}
        ${SF_address}    Set Variable    ${713_SF_address}
        ${type}    Set Variable    ${713_Type}
    ELSE IF    "${model}" == "714"
        ${address}    Set Variable    ${714_address}
        ${SF_address}    Set Variable    ${714_SF_address}
        ${type}    Set Variable    ${714_Type}
    ELSE IF    "${model}" == "715"
        ${address}    Set Variable    ${715_address}
        ${SF_address}    Set Variable    ${715_SF_address}
        ${type}    Set Variable    ${715_Type}
    END


    FOR    ${addr}    IN    @{address}
        IF    "${type}[${j}]" == "${uint64}"
            Change Value in Simulator with Address    ${addr}    ${i}   ${16}
        ELSE IF    "${type}[${j}]" == "${uint32}" or "${type}[${j}]" == "${bitfield32}"
            Change Value in Simulator with Address    ${addr}    ${i}   ${8}
        ELSE IF    "${type}[${j}]" == "${string}"
            Change Value in Simulator with Address    ${addr}    ${60}   ${4}
        ELSE
            Change Value in Simulator with Address    ${addr}    ${i}   ${4}   
        END
        ${i}=    Evaluate    ${i} + ${1}  
        ${j}=    Evaluate    ${j} + ${1}
    END
    FOR    ${addr}    IN    @{SF_address}
        Change Value in Simulator with Address    ${addr}    ${0}    ${4}  
    END
check received mag value  
     [Arguments]    ${recvdMsg}    ${model}
     IF    "${model}" == "${704}"
        ${tag_list}=    Get Dictionary Keys    ${recvdMsg}
        Should Be Equal    ${704_Tags}    ${tag_list}
        ${i}=    Set variable    ${1}
        FOR     ${name}    IN    @{704_Tags}
            ${value}=    Get value from json    ${recvdMsg}    ${name}
            Should Be Equal As Numbers    ${value}    ${i}
            ${i}=    Set variable    ${${i}+1}
        END
        FOR     ${name}    IN    @{704_SF_Tags}
            ${value}=    Get value from json    ${recvdMsg}    ${name}
            Should Be Equal As Numbers    ${value}    ${1}
        END
    END
*** Test Cases ***  
sever start
    [Documentation]    = mqtt-points =
    [Tags]    testalby
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_diagnostics} 

    configure sunspec modbus simulator tcp mqtt    ${sunspec_simulator_ip}    1502    ${sunspec_simulator_ip}    1883    0    5
    sleep    35s
    Log to console    "enable it"
    

# try
#     [Tags]    testalby
#     change value in simulator with address    ${6076}    ${0003}
#     sleep    5s
#     ${val} =  SunspecSimulatorResource.get value from simulator address    ${6076}    1
#     Log    ${val}

make change
    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD} 
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    MQTTLibrary.disconnect

    make value change in    ${701}
 


Model-701

    [Documentation]    = mqtt-points =
    [Tags]    testalby
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download     ${701_read}  
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    disable model Publish    701
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    make value change in    701
    enable model Publish    701
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${1}  timeout=${0}    limit=${0}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    20x    2s    Should Not Be Empty    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${701_json1}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result} 

Model-702

    [Documentation]    = mqtt-points =
    [Tags]    testalby
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download     ${702_read}  
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    disable model Publish    702
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    make value change in    702
    sleep    5s
    enable model Publish    702
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${1}  timeout=${0}    limit=${0}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    20x    2s    Should Not Be Empty    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${702_json1}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result} 

Model-703

    [Documentation]    = mqtt-points =
    [Tags]    testalby
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download     ${703_read}  
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    disable model Publish    703
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    make value change in    703
    sleep    5s
    enable model Publish    703
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${1}  timeout=${0}    limit=${0}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    20x    2s    Should Not Be Empty    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${703_json1}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result} 

Model-704

    [Documentation]    = mqtt-points =
    [Tags]    testalby
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download     ${704_read}  
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    make value change in    704
    sleep    5s
    enable model Publish    704
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${1}  timeout=${0}    limit=${0}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    20x    2s    Should Not Be Empty    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${704_json1}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}

Model-705

    [Documentation]    = mqtt-points =
    [Tags]    testalby
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download     ${705_read}  
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    make value change in    705
    sleep    5s
    enable model Publish    705
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${1}  timeout=${0}    limit=${0}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    20x    2s    Should Not Be Empty    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${705_json1}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}

Model-706

    [Documentation]    = mqtt-points =
    [Tags]    testalby
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download     ${706_read}  
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    make value change in    706
    sleep    5s
    enable model Publish    706
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${1}  timeout=${0}    limit=${0}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    20x    2s    Should Not Be Empty    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${706_json1}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}


Model-707

    [Documentation]    = mqtt-points =
    [Tags]    testalby
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download     ${707_read}  
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    make value change in    707
    sleep    5s
    enable model Publish    707
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${1}  timeout=${0}    limit=${0}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    20x    2s    Should Not Be Empty    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${707_json1}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}

Model-708

    [Documentation]    = mqtt-points =
    [Tags]    testalby
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download     ${708_read}  
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    make value change in    708
    enable model Publish    708
    Log to Console    Subscribing...
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${1}  timeout=${28}    limit=${1}
    # Wait Until Keyword Succeeds    20x    2s    Should Not Be Empty    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${708_json1}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}

Model-709

    [Documentation]    = mqtt-points =
    [Tags]    testalby
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download     ${709_read}  
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    make value change in    709
    enable model Publish    709
    Log to Console    Subscribing...
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${1}  timeout=${28}    limit=${1}
    # Wait Until Keyword Succeeds    20x    2s    Should Not Be Empty    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${709_json1}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}

Model-710

    [Documentation]    = mqtt-points =
    [Tags]    testalby2
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download     ${710_read}  
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    make value change in    710
    enable model Publish    710
    Log to Console    Subscribing...
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${1}  timeout=${28}    limit=${1}
    # Wait Until Keyword Succeeds    20x    2s    Should Not Be Empty    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${710_json1}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}

Model-711

    [Documentation]    = mqtt-points =
    [Tags]    testalby2
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download     ${711_read}  
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    make value change in    711
    enable model Publish    711
    Log to Console    Subscribing...
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${1}  timeout=${28}    limit=${1}
    # Wait Until Keyword Succeeds    20x    2s    Should Not Be Empty    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${711_json1}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}

Model-712

    [Documentation]    = mqtt-points =
    [Tags]    testalby2
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download     ${712_read}  
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    make value change in    712
    enable model Publish    712
    Log to Console    Subscribing...
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${1}  timeout=${28}    limit=${1}
    # Wait Until Keyword Succeeds    20x    2s    Should Not Be Empty    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${712_json1}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}

Model-713

    [Documentation]    = mqtt-points =
    [Tags]    testalby2
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download     ${713_read}  
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    make value change in    713
    enable model Publish    713
    Log to Console    Subscribing...
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${1}  timeout=${28}    limit=${1}
    # Wait Until Keyword Succeeds    20x    2s    Should Not Be Empty    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${713_json1}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}

Model-714

    [Documentation]    = mqtt-points =
    [Tags]    testalby
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download     ${714_read}  
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    make value change in    714
    enable model Publish    714
    Log to Console    Subscribing...
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${1}  timeout=${0}    limit=${1}
    Wait Until Keyword Succeeds    20x    2s    Should Not Be Empty    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${714_json1}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}

Model-715

    [Documentation]    = mqtt-points =
    [Tags]    testalby2
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download     ${715_read}  
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch address sanitizer logs

    
    make value change in    715
    enable model Publish    715
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${1}  timeout=${0}    limit=${1}
    Wait Until Keyword Succeeds    30x    2s    Should Not Be Empty    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${715_json1}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}

