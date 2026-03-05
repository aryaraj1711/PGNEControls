*** Settings ***
Resource                Resource.robot
Resource                ../TimeSynchronization/Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Pull and tag docker image from repo    agentsnmp:V1
...    AND        Pull and tag docker image from repo    tripleagentsnmp:V1
...    AND        Pull and tag docker image from repo    singletripleagentsnmp:V1
...    AND        Setup And Run Mosquitto    secure=${0}

Suite Teardown    Run Keywords     Close all connections  
...   AND         Remove SNMP TestCase Files Directory 

*** Variables ***   
${broker_address}                                            ${EXT_DEV_IP}                                                   
${SNMP_Conf1}                                                ${SNMP_SCTConf_DIR}/mqtt_snmptest1.xml
${SNMP_Conf2}                                                ${SNMP_SCTConf_DIR}/mqtt_snmptest2.xml 
${ObjValue}                                                  ${1389}
${ObjValue1}                                                 ${1222}
${ObjValue2}                                                 ${1333}
${ObjValue3}                                                 ${4545}
${JsonPath}                                                  $.GENPOINT[-1].Value
${JsonPath1}                                                 $.GENPOINT[-1].Value1
${JsonPath2}                                                 $.GENPOINT[-1].Value2
${JsonPath3}                                                 $.GENPOINT[-1].Value3
${singleport}                                                33564
${port1}                                                     33564
${port2}                                                     44565
${port3}                                                     44566
${dockername0}                                               single
${dockername1}                                               triple1
${dockername2}                                               triple2
${dockername3}                                               triple3
${dockername4}                                               singletriple
${Value1}                                                    ${555}
${Value2}                                                    ${666}
${Value3}                                                    ${777}
${docker_imagename1}                                         agentsnmp:V1
${docker_imagename2}                                         tripleagentsnmp:V1
${docker_imagename3}                                         singletripleagentsnmp:V1
${snmp_dockerfilename1}                                      agentsnmp.tar.gz
${snmp_dockerfilename2}                                      tripleagentsnmp.tar.gz
${snmp_dockerfilename3}                                      singletripleagentsnmp.tar.gz
${subscribe_topic1}                                          pubs/snmp                           
${subscribe_topic2}                                          pubs/snmp2

*** Test Cases ***
SNMP-singleOIDdataTransfer
    [Tags]        protocol_snmpmx        
    [setup]       Run Keywords    Set ip in SNMP Manager    ${SNMP_Conf1}    
    ...    AND    Set port for SNMP Manager    ${test_config_file}    ${singleport} 
    ...    AND    Set ip for MQTT publisher    ${test_config_file}    ${EXT_DEV_IP}     
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${SNMP_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Log To Console    Stopping SNMP dockers    
    ...    AND    Wait Until Keyword Succeeds    30s    5s    stop SNMP docker    ${docker_imagename1}
    ...    AND    MQTTLibrary.Unsubscribe    topic=${subscribe_topic1}
    ...    AND    MQTTLibrary.disconnect
    ...    AND    Close all connections

    ${json}=    MQTTLibrary.Subscribe    topic=${subscribe_topic1}  qos=${0}  timeout=${0}    limit=${1}
    # transfer and load SNMP docker file to external device    ${snmp_dockerfilename1}
    Initiate snmp agent       ${ObjValue}    ${singleport}    ${dockername0}    ${docker_imagename1}
    Sleep         30s
    Wait Until Keyword Succeeds    10x    5s    Should Not Be Empty     ${json}
    Log             ${json}
    Matching pubValue         ${json}[-1]    ${JsonPath}     ${ObjValue}

SNMP-multiple-OIDdataTransfer-multiplenode-multipleport
    [Tags]         protocol_snmpmx
    [setup]        Run Keywords    Set ip multiple times in SNMP Manager    ${SNMP_Conf2}      
    ...    AND     Set ports for SNMP Manager nodes    ${test_config_file}    ${port1}    ${port2}    ${port3}  
    ...    AND     Set ip for MQTT publisher    ${test_config_file}    ${EXT_DEV_IP}  
    ...    AND     Put config in Bundle and download configuration    ${test_config_file}    ${SNMP_File_DIR}/configWrapper
    ...    AND     Apply configuration
    ...    AND     MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND     Start_Traff_Monitor    ${1}    ${2}
    [Teardown]     Run Keywords     fetch log and check Leak
    ...    AND     Log To Console    Stopping SNMP dockers
    ...    AND     Wait Until Keyword Succeeds    30s    5s    stop SNMP docker    ${docker_imagename2}
    ...    AND     MQTTLibrary.Unsubscribe    topic=${subscribe_topic2}
    ...    AND     MQTTLibrary.disconnect
    ...    AND     Close all connections
    
    ${json}=    MQTTLibrary.Subscribe    topic=${subscribe_topic2}  qos=${0}  timeout=${0}    limit=${1}
    # transfer and load SNMP docker file to external device    ${snmp_dockerfilename2}
    Initiate snmp agent multiple node           ${port1}    ${port2}    ${port3}    ${dockername1}    ${dockername2}    ${dockername3}    ${Value1}    ${Value2}    ${Value3}    ${docker_imagename2}
    Sleep           30s 
    Log      ${json}
    Wait Until Keyword Succeeds     10x     5s      Should Not Be Empty    ${json}
    Log      ${json}
    Matching pubValue         ${json}[-1]    ${JsonPath1}    ${Value1}
    Matching pubValue         ${json}[-1]    ${JsonPath2}    ${Value2}
    Matching pubValue         ${json}[-1]    ${JsonPath3}    ${Value3} 

SNMP-multiple-OIDdataTransfer-multiplenode-singleport
    [Tags]         protocol_snmpmx
    [setup]        Run Keywords    Set ip multiple times in SNMP Manager    ${SNMP_Conf2}       
    ...    AND     Set ports for SNMP Manager nodes    ${test_config_file}    ${port1}    ${port1}    ${port1}  
    ...    AND     Set ip for MQTT publisher    ${test_config_file}    ${EXT_DEV_IP}  
    ...    AND     Put config in Bundle and download configuration    ${test_config_file}    ${SNMP_File_DIR}/configWrapper
    ...    AND     Apply configuration
    ...    AND     MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND     Start_Traff_Monitor    ${1}    ${2}
    [Teardown]     Run Keywords     fetch log and check Leak
    ...    AND     Log To Console    Stopping SNMP dockers
    ...    AND     Wait Until Keyword Succeeds    30s    5s    stop SNMP docker    ${docker_imagename3}
    ...    AND     MQTTLibrary.Unsubscribe    topic=${subscribe_topic2}
    ...    AND     MQTTLibrary.disconnect
    ...    AND     Close all connections

    ${json}=    MQTTLibrary.Subscribe    topic=${subscribe_topic2}  qos=${0}  timeout=${0}    limit=${1}
    # transfer and load SNMP docker file to external device    ${snmp_dockerfilename3}
    Initiate snmp agent multiple node single port     ${port1}    ${dockername4}    ${docker_imagename3}    ${ObjValue1}    ${ObjValue2}    ${ObjValue3}
    Sleep           30s 
    Log     ${json}[-1]
    Wait Until Keyword Succeeds     10x     5s      Should Not Be Empty    ${json}
    Matching pubValue         ${json}[-1]    ${JsonPath1}    ${ObjValue1}
    Matching pubValue         ${json}[-1]    ${JsonPath2}    ${ObjValue2}
    Matching pubValue         ${json}[-1]    ${JsonPath3}    ${ObjValue3}