
*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../IEEE2030.5/Resource.robot
Resource                ../MQTT/mqttPeerResource.robot
Library                 ../../../Libs/Utils/iputils.py
Library                 Collections
Library                 DateTime
Library                 String

Resource                ../MQTT/Resource.robot
Library                 MQTTLibrary
Library                 String
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    MQTTLibrary.Connect    ${broker_address}
...    AND    Setting up Logic Master Configuration and Trigger using MQTT message       ${config_logicalengine_logical}

Suite Teardown    Run Keywords    Close all connections
...    AND    Log_Traff_Monitor_On_Any_Test_Failure    ${1}    ${2}
...    AND    Stop_Traff_Monitor
...    AND    Check for Memory Leak
...    AND    MQTTLibrary.disconnect
...    AND    Fetch Mosquitto Logs Remotely
*** Variables ***

${mqtt_sim_path}                    /home/${EXT_DEV_USERNAME}/mqttsim
${config_logicalengine_logical}                          ${TestFilesCommonDir}/LOGICENGINE/logic_mqtt_logical.xml  
${mqtt_sim}                          ${TestFilesCommonDir}/MQTT
${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
${sub_topic}      pubs
${pub_topic}      subs

*** Keywords ***

Setting up Logic Master Configuration and Trigger using MQTT message
    [Arguments]    ${config_logicalengine_logical}
    Config download and apply    ${config_logicalengine_logical}
    ${recvdMsg_dig}=    MQTTLibrary.Subscribe    topic=pubsdigi    qos=${0}    timeout=${0}    limit=${1}
    ${recvdMsg_ana}=    MQTTLibrary.Subscribe    topic=pubsanalog    qos=${0}    timeout=${0}    limit=${1}
    Set Suite variable      ${recvdMsg_dig}
    Set Suite variable      ${recvdMsg_ana}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish     topic=${pub_topic}    message={"v1":4,"v2":3,"v3":3,"v4":14,"v5":15,"vb1":5,"vb2":3,"vb3":0}    retain=False
    Sleep     6s
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    2s    Should Not Be Empty     ${recvdMsg_dig}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg_ana}
    Log    ${recvdMsg_dig}
    Log    ${recvdMsg_ana}
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe       pubsdigi   
    ...    AND    MQTTLibrary.Unsubscribe       pubsanalog  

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

*** test cases ***
LogicEngine-Logical>-DigitalIndicationSingleBit
    [Documentation]    = mqtt-points =
    [Tags]     protocol_logicmx
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v1              
    Should be equal     ${val}       ${1}
LogicEngine-Logical<-DigitalIndicationSingleBit
    [Documentation]    = mqtt-points =
    [Tags]     protocol_logicmx
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v2              
    Should be equal     ${val}       ${1}
LogicEngine-Logical<=-DigitalIndicationSingleBit
    [Documentation]    = mqtt-points =
    [Tags]     protocol_logicmx
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v3              
    Should be equal     ${val}       ${1}
LogicEngine-Logical>=-DigitalIndicationSingleBit
    [Documentation]    = mqtt-points =
    [Tags]     protocol_logicmx
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v4              
    Should be equal     ${val}       ${1}
LogicEngine-Logical==-DigitalIndicationSingleBit
    [Documentation]    = mqtt-points =
    [Tags]     protocol_logicmx
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v5              
    Should be equal     ${val}       ${1}


LogicEngine-Bitwise-&-AnalogInput32Bit
    [Documentation]    = mqtt-points =
    [Tags]     protocol_logicmx
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_ana}      -1      v1              
    Should be equal     ${val}       ${1}
LogicEngine-Bitwise-|-AnalogInput32Bit
    [Documentation]    = mqtt-points =
    [Tags]     protocol_logicmx
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_ana}      -1      v2              
    Should be equal     ${val}       ${7}
LogicEngine-Bitwise-!-AnalogInput32Bit
    [Documentation]    = mqtt-points =
    [Tags]     protocol_logicmx
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_ana}      -1      v3              
    Should be equal     ${val}       ${1}
LogicEngine-Bitwise-~-AnalogInput32Bit
    [Documentation]    = mqtt-points =
    [Tags]     protocol_logicmx
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_ana}      -1      v4             
    Should be equal     ${val}       ${4294967295}
LogicEngine-Bitwise->>-AnalogInput32Bit
    [Documentation]    = mqtt-points =
    [Tags]     protocol_logicmx
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_ana}      -1      v5              
    Should be equal     ${val}       ${2}
LogicEngine-Bitwise-<<-AnalogInput32Bit
    [Documentation]    = mqtt-points =
    [Tags]     protocol_logicmx
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_ana}      -1      v6              
    Should be equal     ${val}       ${10}

LogicEngine-Arithmetic-+-AnalogInputFloat
    [Documentation]    = mqtt-points =
    [Tags]     protocol_logicmx
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_ana}      -1      v7              
    Should be equal     ${val}       ${7}
LogicEngine-Arithmetic-'-'-AnalogInputFloat
    [Documentation]    = mqtt-points =
    [Tags]     protocol_logicmx
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_ana}      -1      v8              
    Should be equal     ${val}       ${1}
LogicEngine-Arithmetic-'*'-AnalogInputFloat
    [Documentation]    = mqtt-points =
    [Tags]     protocol_logicmx
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_ana}      -1      v9              
    Should be equal     ${val}       ${12}
LogicEngine-Arithmetic-'/'-AnalogInputFloat
    [Documentation]    = mqtt-points =
    [Tags]     protocol_logicmx
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_ana}      -1      v10             
    Should Be Equal As Numbers    ${val}    ${1.33}    precision=0.01
