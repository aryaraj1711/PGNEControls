***Settings***
Resource                ../../GlobalResources/Resource.robot
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Resource                ../MQTT/mqttPeerResource.robot
Library                 ../../../Libs/Utils/iputils.py
Resource                ../../GlobalResources/IEC104MasterSimulatorResource.robot
Library                 DateTime
Library                 String
#Resource                Resource.robot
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
...    AND    setup sunspec modbus simulator    ${sunspec_file}
...    AND    start sunspec simulator
...    AND    configure sunspec modbus simulator tcp
...    AND    bulk value change in Sunspec simulator
...    AND    Setting up Logic Master Configuration and Trigger using sunspec server    ${config_file}
...    AND    Start_Traff_Monitor    ${1}    ${2}

Suite Teardown    Run Keywords    Close all connections
...    AND    stop sunspec simulator
...    AND    Check for Memory Leak
...    AND    Log_Traff_Monitor_On_Any_Test_Failure    ${1}    ${2}
...    AND    Stop_Traff_Monitor
...    AND    Fetch Mosquitto Logs Remotely

***Variables***
${sunspec_file}                          ${TestFilesCommonDir}/LOGICENGINE/dev_map_700Series.xml
${config_file}                           ${TestFilesCommonDir}/LOGICENGINE/logic_logical_operations.xml
${broker_address}                        ${EXT_DEV_IP}

***Keywords***

bulk value change in Sunspec simulator

    create value change in sunspec for 32 bit mem    ${2}    114
    change value in simulator    ${101}    AphA       fixed    ${0}    00 0C
    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 02
    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 0C
    change value in simulator    ${101}    PPVphCA    fixed    ${0}    00 02
    change value in simulator    ${101}    PhVphA     fixed    ${0}    00 08
    change value in simulator    ${101}    AphB       fixed    ${0}    00 05
    change value in simulator    ${101}    AphC       fixed    ${0}    00 05
    
    change value in simulator    ${102}    AphA       fixed    ${0}    00 0A
    change value in simulator    ${102}    AphB       fixed    ${0}    00 0A
    change value in simulator    ${102}    AphC       fixed    ${0}    00 0A
    change value in simulator    ${102}    PPVphAB    fixed    ${0}    00 0A
    

Setting up Logic Master Configuration and Trigger using sunspec server
    [Arguments]    ${config_file}  
    MQTTLibrary.Connect    ${broker_address}
    ${recvdMsg_dig}=    MQTTLibrary.Subscribe    topic=logic/a   qos=${0}    timeout=${0}    limit=${1}
    Set sunspec ip and broker in configuration file as suite variable      ${config_file}
    make bundle and download configuration    ${test_config_file}
    Apply configuration
    Set Suite variable      ${recvdMsg_dig}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg_dig}
    Log    ${recvdMsg_dig}
    [Teardown]   Run Keywords    MQTTLibrary.Unsubscribe    topic=logic/a
    ...    AND    MQTTLibrary.disconnect
    # ...    AND    Stop_Traff_Monitor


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

SingleBitIndication-LessThanOp-FalseCondition
    [Tags]   protocol_logicmx      
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v1             
    Should be equal     ${val}       ${0}



SingleBitIndication-GreaterThanOp-FalseCondition
    [Tags]   protocol_logicmx   
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v2             
    Should be equal     ${val}       ${0}



SingleBitIndication-LessThanOrEqualOp-FalseCondition
    [Tags]   protocol_logicmx   
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v3             
    Should be equal     ${val}       ${0}



SingleBitIndication-GreaterThanOrEqualOp-FalseCondition
    [Tags]   protocol_logicmx    
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v4             
    Should be equal     ${val}       ${0}
    
SingleBitIndication-EqualOp-FalseCondition
    [Tags]   protocol_logicmx    
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v5             
    Should be equal     ${val}       ${0}

AnalogInputFloat-PrecedenceOrder
    [Tags]   protocol_logicmx    
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v6             
    Should be equal     ${val}       ${20}

SingleBitIndication-BitOp-TrueCondition
    [Tags]   protocol_logicmx    
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v7             
    Should be equal     ${val}       ${1}


SingleBitIndication-LessThanOp-FalseCondition-WithEqualValue
    [Tags]   protocol_logicmx     
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v8             
    Should be equal     ${val}       ${0}

SingleBitIndication-LessThanOrEqualOp-TrueCondition-WithEqualValue
    [Tags]   protocol_logicmx     
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v9             
    Should be equal     ${val}       ${1}

SingleBitIndication-GreaterThanOrEqualOp-TrueCondition-WithEqualValue
    [Tags]   protocol_logicmx    
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v10             
    Should be equal     ${val}       ${1}

SingleBitIndication-GreaterThanOp-FalseCondition-WithEqualValue
    [Tags]   protocol_logicmx    
    ${val}=     Get tag value from custom template msg List      ${recvdMsg_dig}      -1      v11            
    Should be equal     ${val}       ${0}





