***Settings***
Resource                ../../GlobalResources/Resource.robot
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Resource                ../MQTT/mqttPeerResource.robot
Library                 ../../../Libs/Utils/iputils.py
Resource                ../../GlobalResources/IEC104MasterSimulatorResource.robot
Library                 DateTime
Library                 String
Library                 MQTTLibrary
Library                 String
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True

Suite Setup        Run Keywords   Open Connection And Log In    ${DEV_IP}   ${USERNAME}   ${PASSWORD}
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Pull and tag docker image from repo     ${IEC104_simulator}

Suite Teardown    Run Keywords    Close all connections
...    AND    Remove 104 simulator file from external device


***Variables***
${sunspec_file}                          ${TestFilesCommonDir}/LOGICENGINE/dev_map_700Series.xml
${config_file_trigger}                   ${TestFilesCommonDir}/LOGICENGINE/logic_trigger.xml
${config_file_delay}                     ${TestFilesCommonDir}/LOGICENGINE/logic_delay.xml
${config_file_defualt}                     ${TestFilesCommonDir}/LOGICENGINE/logic_defualt.xml
${broker_address}                        ${EXT_DEV_IP}
${restport}                              ${10000}
${autoreconnect}                         ${1}

*** Keywords ***

Find Difference And Check Range
    [Arguments]    ${string_value1}    ${string_value2}      ${Lower_limit}    ${upper_limit}
    ${value1} =    Convert To Integer    ${string_value1}
    ${value2} =    Convert To Integer    ${string_value2}
    ${difference} =    Evaluate    ${value2} - ${value1}
    Run Keyword If    ${difference} >= ${lower_limit} and ${difference} <= ${upper_limit}
    ...    Log    Difference is within the range
    ...    ELSE    Fail    Difference is not within the range: ${difference}


Apply config and connecting and Subscribing to mqtt
    [Arguments]    ${config_file}    ${sub}
    MQTTLibrary.Connect    ${broker_address}
    Enable Mosquitto Broker Logging
    ${recvdMsg_dig}=    MQTTLibrary.Subscribe    topic=${sub}   qos=${0}    timeout=${0}    limit=${1}
    Set sunspec ip and broker in configuration file as test variable    ${config_file}
    make bundle and download configuration    ${test_config_file}
    Apply configuration
    set Test variable     ${recvdMsg_dig}



Config download and apply
    [Arguments]    ${configfilelocation}
    Set Broker IP And Download Configuration    ${configfilelocation} 
    Apply Configuration

Get tag value from custom template msg List
    [Arguments]     ${list}    ${lis_index}    ${tag}
    ${recvd}=    Get From List    ${list}     ${lis_index}
    ${recvd}=    Convert string to json    ${recvd} 
    ${recvd}=    Get value from json    ${recvd}    $.${tag} 
    [Return]    ${recvd}[0]

***Test Cases***

LogicEngine-Trigger-OnCommand
    [Tags]    protocol_logicmx   
    [setup]    Run Keywords    stop all IEC104 master simulators
    ...    AND    setup IEC104 master simulator    ${restport}    ${autoreconnect}
    ...    AND    Apply config and connecting and Subscribing to mqtt    ${config_file_trigger}    KIOE/Publisher4
    ...    AND    Start_Traff_Monitor    ${1}    ${2}


    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    stop all IEC104 master simulators
    ...    AND     MQTTLibrary.Unsubscribe    topic = KIOE/Publisher4
    ...    AND    MQTTLibrary.disconnect
    ...    AND    Check for Memory Leak
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor

    sleep    2s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    Send Set measured normalized value command    ${restport}    ${10}    ${1}  
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg_dig}
    Log    ${recvdMsg_dig}
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      value             
    Should be equal     ${val}       ${12}



LogicEngine-delay
    [Documentation]    diff btwn mqtt publish time and  acquired time is calculated
    [Tags]     protocol_logicmx   
    [Setup]   Run Keywords    setup sunspec modbus simulator    ${sunspec_file}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Apply config and connecting and Subscribing to mqtt    ${config_file_delay}    logic/delay
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND     MQTTLibrary.Unsubscribe    topic = logic/delay
    ...    AND    MQTTLibrary.disconnect
    ...    AND    Check for Memory Leak
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor


    change value in simulator    ${101}    AphA       fixed    ${0}    00 02
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg_dig}
    Log    ${recvdMsg_dig}
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      value
    ${s_time}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1     sunspec_time      
    ${p_time}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      publish_time
    Should be equal     ${val}       ${4}
    Find Difference And Check Range    ${s_time}    ${p_time}    ${7000}    ${9000}

LogicEngine-DefaultCommand-On
    [Tags]    protocol_logicmx    
    [setup]    Run Keywords    stop all IEC104 master simulators
    ...    AND    setup IEC104 master simulator    ${restport}    ${autoreconnect}
    ...    AND    Apply config and connecting and Subscribing to mqtt    ${config_file_defualt}    KIOE/Publisher4
    ...    AND    Start_Traff_Monitor    ${1}    ${2}


    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    stop all IEC104 master simulators
    ...    AND     MQTTLibrary.Unsubscribe    topic = KIOE/Publisher4
    ...    AND    MQTTLibrary.disconnect
    ...    AND    Check for Memory Leak
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor

    sleep    2s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    Send Single Command    ${restport}    ${0}    ${2}
    sleep   2s
    Send Single Command    ${restport}    ${1}    ${1}  
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Length should be      ${recvdMsg_dig}    ${2}
    Log    ${recvdMsg_dig}
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      value             
    Should be equal     ${val}       ${1}

LogicEngine-DefaultCommand-off
    [Tags]    protocol_logicmx     
    [setup]    Run Keywords    stop all IEC104 master simulators
    ...    AND    setup IEC104 master simulator    ${restport}    ${autoreconnect}
    ...    AND    Apply config and connecting and Subscribing to mqtt    ${config_file_defualt}    KIOE/Publisher4
    ...    AND    Start_Traff_Monitor    ${1}    ${2}


    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    stop all IEC104 master simulators
    ...    AND     MQTTLibrary.Unsubscribe    topic = KIOE/Publisher4
    ...    AND    MQTTLibrary.disconnect
    ...    AND    Check for Memory Leak
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor

    sleep    2s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    Send Single Command    ${restport}    ${1}    ${4}
    sleep   2s
    Send Single Command    ${restport}    ${0}    ${3}  
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Length should be      ${recvdMsg_dig}    ${2}
    Log    ${recvdMsg_dig}
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      value             
    Should be equal     ${val}       ${0}


