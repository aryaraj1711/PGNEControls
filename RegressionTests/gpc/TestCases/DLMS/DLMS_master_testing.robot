***Settings***
Resource                ../../GlobalResources/Resource.robot
Resource                ../MQTT/mqttPeerResource.robot
Resource                ../TimeSynchronization/Resource.robot
Library                 DateTime
Library                 String
Library                 MQTTLibrary
Library                 String
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True


Suite Setup        Run Keywords   Open Connection And Log In    ${DEV_IP}   ${USERNAME}   ${PASSWORD}
...    AND    Setup And Run Mosquitto    secure=${0}
...    AND    Check whether Firmware is running


Suite Teardown       Close all connections



***Variables***
${config_file}                           ${TestFilesCommonDir}/DLMS/dlmsm2m.xml
${broker_address}                        ${EXT_DEV_IP}

*** Keywords ***
Get tag value from custom template msg List
    [Arguments]     ${list}    ${lis_index}    ${tag}
    ${recvd}=    Get From List    ${list}     ${lis_index}
    ${recvd}=    Convert string to json    ${recvd} 
    ${recvd}=    Get value from json    ${recvd}    $.${tag} 
    [Return]    ${recvd}[0]

Config download and apply
    [Arguments]    ${configfilelocation}
    Set Broker IP And Download Configuration    ${configfilelocation} 
    Apply Configuration

***Test Cases***

DLMS-Master-to-Master
    [Documentation]    = AT-GPC-DLMS-1 =
    [tags]     protocol_dlmsmx       
    [setup]    Run Keywords    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    MQTTLibrary.Unsubscribe    topic=meter/value
    ...    AND    MQTTLibrary.Disconnect


    
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=meter/value    qos=${0}    timeout=${0}    limit=${1}
    Set Suite variable      ${recvdMsg}

    Config download and apply    ${config_file}
    Start_Traff_Monitor    ${1}    ${2}

    MQTTLibrary.Publish     topic=sensor/data     message={"metervalue" :45}    retain=False

    Wait Until Keyword Succeeds    40x    2s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${val}=     Get tag value from custom template msg List      ${recvdMsg}      0      value              
    Should be equal     ${val}       ${45}