*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../IEEE2030.5/Resource.robot
Resource                ../../GlobalResources/IEC104MasterSimulatorResource.robot
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Resource                mqttPeerResource.robot
Library                 ../../../Libs/Utils/iputils.py
Library                 Collections
Library                 DateTime
Library                 String
Library                 ../../../Libs/Custom_Requests.py

Resource                Resource.robot
Library                 MQTTLibrary
Library                 String
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Check and Install Mosquitto
...    AND    Setup 2030.5 server
...    AND    Setup And Run Mosquitto    secure=${1}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Get interface name
...    AND    Set Username And Password    user    kalki123

Suite Teardown    Run Keywords    Setup And Run Mosquitto   secure=${0}
...    AND        Close all connections 


*** Variables ***

${mqtt_sim_path}                    /home/${EXT_DEV_USERNAME}/mqttsim

${config_mqtt_legacy}                          ${TestFilesCommonDir}/MQTT/mqtt_leagacy.xml  
${config_mqtt_legacy_ack}                          ${TestFilesCommonDir}/MQTT/mqtt_leagacy_withack.xml 
${config_mqtt_legacy_ack_extended}                          ${TestFilesCommonDir}/MQTT/mqtt_leagacy_withack_extended.xml 
${config_mqtt_legacy_extended}                          ${TestFilesCommonDir}/MQTT/mqtt_leagacy_extended.xml 
${config_mqtt_group}                          ${TestFilesCommonDir}/MQTT/mqtt_group.xml 
${config_mqtt_group_ack}                          ${TestFilesCommonDir}/MQTT/mqtt_group_withack.xml 
${config_mqtt_group_omit}                          ${TestFilesCommonDir}/MQTT/mqtt_group_omit.xml
${config_mqtt_group_null}                          ${TestFilesCommonDir}/MQTT/mqtt_group_null.xml
${config_mqtt_group_ack_omit}                          ${TestFilesCommonDir}/MQTT/mqtt_group_withack_omit.xml
${config_mqtt_legacy_bin}                          ${TestFilesCommonDir}/MQTT/mqtt_leagacy_binary.xml 
${config_mqtt_legacy_bin_ack}                          ${TestFilesCommonDir}/MQTT/mqtt_leagacy_binary_ack.xml 
${config_mqtt_legacy_noacktopic}                          ${TestFilesCommonDir}/MQTT/mqtt_leagacy_without_acktopic.xml
${config_mqtt_legacy_nocorrelation}                          ${TestFilesCommonDir}/MQTT/mqtt_leagacy_without_correlationatg.xml
${config_mqtt_legacy_OR}                          ${TestFilesCommonDir}/MQTT/mqtt_leagacy_OR_rule.xml
${config_mqtt_legacy_AND}                          ${TestFilesCommonDir}/MQTT/mqtt_leagacy_AND_rule.xml
${config_mqtt_group_legacy}                          ${TestFilesCommonDir}/MQTT/mqtt_group_legacy.xml
${config_mqtt_group_legacy_ack}                          ${TestFilesCommonDir}/MQTT/mqtt_group_legacy_withack.xml
${config_mqtt_gl_ack_point}                          ${TestFilesCommonDir}/MQTT/mqtt_gl_withack_point.xml 
${config_mqtt_legacy_ack_norule}                          ${TestFilesCommonDir}/MQTT/mqtt_leagacy_withack_norule.xml


${mqtt_sim}                          ${TestFilesCommonDir}/MQTT
${mqtt_py}                            mqttsim.py                        

${db_srv_ScheduledControls}            ${serverdbDir}/2030_5_srv_ScheduledControls.xml
${legacy_config_ScheduledControls}            ${serverdbDir}/2030_5_mqtt_legacy_ScheduledControls.xml
${group_config_ScheduledControls}            ${serverdbDir}/2030_5_mqtt_group_ScheduledControls.xml
${groupNull_config_ScheduledControls}            ${serverdbDir}/2030_5_mqtt_groupnull_ScheduledControls.xml
${legacy_bin_config_ScheduledControls}            ${serverdbDir}/2030_5_mqtt_legacy_bin_ScheduledControls.xml



${sunspec_map}                          ${iec104FilesDir}/dev_map_700Series.xml

${NConnections}                         ${1}
${alias_subnet_range}                   ${10}


${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
${sub_topic}      subs/subs
${pub_topic}      pubs/pubs

${USERNAME}       user
${PASSWORD}       kalki

${2030_restport}    ${8081}    





@{genpoint}    GENPOINT    alby     


${Tmessage}    {"method":"set","m_id":12345,"tag_id":0,"service":"demandresponse","response":65535}
${WCmessage}    {"method":"set","m_id":45678,"tag_id":0,"service":"demandresponse","response":65535}
${Fmessage}    {"method":"set","m_id":12345,"tag_id":0,"service":"demandresponse","response":0}

@{grpfulljson}    m_id    tag_id    value1    value2
@{grpomitjson}    m_id    tag_id    value2  
@{legacyjason}    m_id    tag_id    value

@{timediff}    4    6
@{complxval}

&{credentials}    username=user    password=kalki123

*** Keywords ***
Transfer and run mqtt simulator file to external device
    Log to console    Setting up Mqtt simulator.
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   ${1}
    Put File    ${mqtt_sim}/${mqtt_py}    ${mqtt_sim_path}/${mqtt_py} 
    # Execute command    "python3 ${mqtt_sim_path}/${mqtt_py} ${broker_address} ${broker_port}  subs/subs pubs/pubs m_id 12345"    sudo=True   sudo_password=${EXT_DEV_PASSWORD}    return_stdout=True
    ${handle}=    Start process    python3    ${mqtt_sim_path}/${mqtt_py}     ${broker_address}    ${broker_port}    subs/subs    pubs/pubs    m_id    12345
    Set Suite Variable   ${handle}

Stop mqttsim
    Terminate Process    ${handle}

decap count should be
    [Arguments]    ${numb}
    ${count_dcap}=    Get pollcount of resource    /dcap
    ${count_dcap}=          Convert To Integer    ${count_dcap}
    Should Be Equal As Integers    ${count_dcap}    ${numb}

Config download and apply
    [Arguments]    ${configfilelocation}
    Set Broker IP And Download Configuration    ${configfilelocation} 
    Apply Configuration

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

Set 2030.5 ip and broker ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set 2030.5 ip and wrong broker ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    192.168.10.2    Type    URL
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}
    

Publish to MQTT broker no retain
    [Arguments]    ${topic}    ${message}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=${topic}    payload=${message}    retain=False

get command response from 2030 server
    ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}     /rsps/schedule/rsp
    ${resp_root} = 	Parse XML 	${resp.content}
    Should Be Equal 	${resp_root.tag} 	DERControlResponse
    ${elem} = 	Get Elements 	${resp_root} 	.//Response
    FOR    ${element}    IN    @{elem}
        ${status} = 	Get Element Text 	${element} 	status
    END
    [Return]    ${status}

set Schedule control
    [Arguments]    ${servcontrol}
    ${location}=     Set interval_start in dbconfig    ${servcontrol}
    Configure 2030.5 server    ${location}
    

check json msg
    [Arguments]    ${orgjason}    ${list}
    ${tag_list}=    Get Dictionary Keys    ${orgjason}
    Should Be Equal    ${tag_list}    ${list}
    
check json msg omited
    [Arguments]    ${orgjason}    ${list}
    ${tag_list}=    Get Dictionary Keys    ${orgjason}
    Should Be Equal    ${tag_list}    ${list}

check received message and send ack
    [Arguments]    ${recvdMsgorg}    ${count}
    Should Not Be Empty     ${recvdMsgorg}   
    ${dbvalue1}=    get Tag Value In Config    ${group_config_ScheduledControls}    DERControlBase_opModFixedW
    ${dbvalue2}=    get Tag Value In Config    ${group_config_ScheduledControls}    DERControlBase_opModFixedVar_value
    Log    ${recvdMsgorg}
    ${recvdMsg}=    Set variable    ${recvdMsgorg}[-1]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    Log    ${value}
    ${cnt}=    Get Length  ${recvdMsgorg}   
    IF   "${cnt}" == "${1}"
        Should Be Equal As Numbers    ${value}    ${dbvalue1}
    ELSE
        Should Be Equal As Numbers    ${value}    ${dbvalue2}  
    END
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${Tmessage}    retain=False    auth=${credentials}
    Length Should Be   ${recvdMsgorg}   ${count}

check received message and send ack point spec
    [Arguments]    ${recvdMsgorg}    ${count}
    Should Not Be Empty     ${recvdMsgorg}   
    ${dbvalue1}=    get Tag Value In Config    ${group_config_ScheduledControls}    DERControlBase_opModFixedW
    ${dbvalue2}=    get Tag Value In Config    ${group_config_ScheduledControls}    DERControlBase_opModFixedVar_value
    Log    ${recvdMsgorg}
    ${recvdMsg}=    Set variable    ${recvdMsgorg}[-1]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    ${id}=    Get value from json    ${recvdMsg}    $.tag_id
    ${id}=    Set variable    ${id}[0]
    Log    ${value}
    ${cnt}=    Get Length  ${recvdMsgorg}   
    IF   "${cnt}" == "${1}"
        Should Be Equal As Numbers    ${value}    ${dbvalue2}
        Should Be Equal As Numbers    ${id}    ${6969}
    ELSE
        Should Be Equal As Numbers    ${value}    ${dbvalue1}  
        Should Be Equal As Numbers    ${id}    ${9696}
    END
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${Tmessage}    retain=False    auth=${credentials}
    Length Should Be   ${recvdMsgorg}   ${count}
    
check received message
    [Arguments]    ${recvdMsg}    ${count}
    Length Should Be   ${recvdMsg}   ${count}  
    ${dbvalue1}=    get Tag Value In Config    ${group_config_ScheduledControls}    DERControlBase_opModFixedW
    ${dbvalue2}=    get Tag Value In Config    ${group_config_ScheduledControls}    DERControlBase_opModFixedVar_value
    Log    ${recvdMsg}
    ${msg1}=    Set variable    ${recvdMsg}[0]
    ${msg2}=    Set variable    ${recvdMsg}[1]
    ${msg1}=    Convert string to json    ${msg1} 
    ${msg2}=    Convert string to json    ${msg2} 
    check json msg    ${msg1}    ${legacyjason}   
    check json msg    ${msg2}    ${legacyjason}
    ${value1}=    Get value from json    ${msg1}    $.value
    ${value1}=    Set variable    ${value1}[0]
    ${value2}=    Get value from json    ${msg2}    $.value
    ${value2}=    Set variable    ${value2}[0]
    Log    ${value1}
    Log    ${value2}
    Should Be Equal As Numbers    ${value1}    ${dbvalue1}   
    Should Be Equal As Numbers    ${value2}    ${dbvalue2}
    
    
Get command response and check status
    [Arguments]    ${expectedstatus}
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be equal    ${status}    ${expectedstatus}



*** test cases ***

MQTT-legacyCommand

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    # ${recvJson}=    get Tag Value In Config    ${config_mqtt_legacy}    MQSAMPMSG
    # ${recvJson}=    Convert string to json    ${recvJson}
    # Log    ${recvJson}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}  
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"
    

MQTT-legacyCommand-extended

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_extended}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"
    

MQTT-legacyCommand-withack

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_ack}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}
    
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${Tmessage}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"
    


MQTT-legacyCommand-withack-extended

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_ack_extended}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason} 
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${Tmessage}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"
    

MQTT-groupCommand

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${group_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_group}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue1}=    get Tag Value In Config    ${group_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s     Length Should Be    ${recvdMsg}   ${1}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  

    check json msg    ${recvdMsg}    ${grpfulljson} 

    ${value1}=    Get value from json    ${recvdMsg}    $.value1
    ${value1}=    Set variable    ${value1}[0]
    ${value2}=    Get value from json    ${recvdMsg}    $.value2
    ${value2}=    Set variable    ${value2}[0]

    Log to Console    value1:${value1}
    Log to Console    value2:${value2}

    Should Be Equal As Numbers    ${value2}    ${dbvalue1}   
    Should Be Equal As Numbers    ${value1}    ${1} 
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"
    

MQTT-groupCommand-withack

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${group_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_group_ack}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue1}=    get Tag Value In Config    ${group_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Length Should Be    ${recvdMsg}   ${1}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${grpfulljson} 
    ${value1}=    Get value from json    ${recvdMsg}    $.value1
    ${value1}=    Set variable    ${value1}[0]
    ${value2}=    Get value from json    ${recvdMsg}    $.value2
    ${value2}=    Set variable    ${value2}[0]
    Log to Console    value1:${value1}
    Log to Console    value2:${value2}
    Should Be Equal As Numbers    ${value1}    ${1}   
    Should Be Equal As Numbers    ${value2}    ${dbvalue1} 
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${Tmessage}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"
    

MQTT-groupCommand-setNUll-ack

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${groupNull_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_group_null}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue1}=    get Tag Value In Config    ${groupNull_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${grpfulljson}
    ${value1}=    Get value from json    ${recvdMsg}    $.value1
    ${value1}=    Set variable    ${value1}[0]
    ${value2}=    Get value from json    ${recvdMsg}    $.value2
    ${value2}=    Set variable    ${value2}[0]
    Log to Console    value1:${value1}
    Log to Console    value2:${value2}
    Should Be Equal    ${value1}    ${None}   
    Should Be Equal As Numbers    ${value2}    ${dbvalue1} 
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${Tmessage}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"
    

MQTT-groupCommand-omit-noack

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${groupNull_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_group_omit}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue1}=    get Tag Value In Config    ${groupNull_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg omited    ${recvdMsg}    ${grpomitjson}
    Run Keyword And Continue On Failure    Get value from json    ${recvdMsg}    $.value1
    ${value2}=    Get value from json    ${recvdMsg}    $.value2
    ${value2}=    Set variable    ${value2}[0]
    Log to Console    value2:${value2}
    Should Be Equal As Numbers    ${value2}    ${dbvalue1}   
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"
    
MQTT-groupCommand-null-noack

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${groupNull_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_group_null}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue1}=    get Tag Value In Config    ${groupNull_config_ScheduledControls}    DERControlBase_opModFixedW
 
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${grpfulljson}
    ${value1}=    Get value from json    ${recvdMsg}    $.value1
    ${value1}=    Set variable    ${value1}[0]
    ${value2}=    Get value from json    ${recvdMsg}    $.value2
    ${value2}=    Set variable    ${value2}[0]
    Log to Console    value1:${value1}
    Log to Console    value2:${value2}
    Should Be Equal    ${value1}    ${None}   
    Should Be Equal As Numbers    ${value2}    ${dbvalue1} 
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"
    

MQTT-groupCommand-omit-ack

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${groupNull_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_group_ack_omit}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue1}=    get Tag Value In Config    ${groupNull_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg omited    ${recvdMsg}    ${grpomitjson}
    Run Keyword And Continue On Failure    Get value from json    ${recvdMsg}    $.value1
    ${value2}=    Get value from json    ${recvdMsg}    $.value2
    ${value2}=    Set variable    ${value2}[0]
    Log to Console    value2:${value2}
    Should Be Equal As Numbers    ${value2}    ${dbvalue1}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${Tmessage}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"
    


MQTT-groupCommand-wrong-connectionparam

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${group_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and wrong broker ip in configuration file    ${config_mqtt_group}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    sleep    20s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="252"

MQTT-legacyCommand-wrong-connectionparam

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and wrong broker ip in configuration file    ${config_mqtt_legacy}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    sleep    20s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="252"

MQTT-legacyCommand-binary

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_bin}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${1}  
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"


MQTT-legacyCommand-bin-withack

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_bin_ack}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server  
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${1}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${Tmessage}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"


MQTT-legacyCommand-withack_timeout

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_ack}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    sleep    10s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="252"

MQTT-legacyCommand-bin-withack-timeout

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_bin_ack}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${1}   
    sleep    10s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="252"


MQTT-groupCommand-withack-timeout

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${group_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_group_ack}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue1}=    get Tag Value In Config    ${group_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${grpfulljson}
    ${value1}=    Get value from json    ${recvdMsg}    $.value1
    ${value1}=    Set variable    ${value1}[0]
    ${value2}=    Get value from json    ${recvdMsg}    $.value2
    ${value2}=    Set variable    ${value2}[0]
    Log to Console    value1:${value1}
    Log to Console    value2:${value2}
    Should Be Equal As Numbers    ${value1}    ${1}   
    Should Be Equal As Numbers    ${value2}    ${dbvalue1} 
    sleep    10s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="252"


MQTT-legacyCommand-withack-noACKtopic

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_noacktopic}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    sleep    20s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="252"

MQTT-legacyCommand-withack-noCorrelationtag

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_nocorrelation}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${Tmessage}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2"
    
MQTT-legacyCommand-withack-wrong-correlation

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_ack}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${WCmessage}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="1"

MQTT-legacyCommand-withack-failure-response

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_ack}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${Fmessage}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="252"

MQTT-groupCommand-withack-failure-response

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${group_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_group_ack}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue1}=    get Tag Value In Config    ${group_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${grpfulljson}
    ${value1}=    Get value from json    ${recvdMsg}    $.value1
    ${value1}=    Set variable    ${value1}[0]
    ${value2}=    Get value from json    ${recvdMsg}    $.value2
    ${value2}=    Set variable    ${value2}[0]
    Log to Console    value1:${value1}
    Log to Console    value2:${value2}
    Should Be Equal As Numbers    ${value1}    ${1}   
    Should Be Equal As Numbers    ${value2}    ${dbvalue1} 
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${Fmessage}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="252"

MQTT-legacyCommand-withack-rule-T-or-T

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_OR}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"method":"set","m_id":12345,"tag_id":0,"service":"demandresponse","response1":65535,"response2":65536}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"

MQTT-legacyCommand-withack-rule-F-or-T

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_OR}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"method":"set","m_id":12345,"tag_id":0,"service":"demandresponse","response1":0,"response2":65536}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"

MQTT-legacyCommand-withack-rule-F-or-F

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_OR}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"method":"set","m_id":12345,"tag_id":0,"service":"demandresponse","response1":0,"response2":0}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="252"

MQTT-legacyCommand-withack-rule-T-or-F

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_OR}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"method":"set","m_id":12345,"tag_id":0,"service":"demandresponse","response1":65535,"response2":0}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"


MQTT-legacyCommand-withack-rule-T-and-T

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_AND}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server 
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"method":"set","m_id":12345,"tag_id":0,"service":"demandresponse","response1":65535,"response2":65536}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"

MQTT-legacyCommand-withack-rule-F-and-T

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_AND}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"method":"set","m_id":12345,"tag_id":0,"service":"demandresponse","response1":0,"response2":65536}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="252"

MQTT-legacyCommand-withack-rule-F-and-F

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_AND}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"method":"set","m_id":12345,"tag_id":0,"service":"demandresponse","response1":0,"response2":0}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="252"

MQTT-legacyCommand-withack-rule-T-and-F

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_AND}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"method":"set","m_id":12345,"tag_id":0,"service":"demandresponse","response1":65535,"response2":0}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="252" 

MQTT-group-legacy-Command

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${group_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_group_legacy}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    
    Wait Until Keyword Succeeds    20x    1s    check received message     ${recvdMsg}   ${2}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"
    
MQTT-group-legacy-Command-ack

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${group_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_group_legacy_ack}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    
    Wait Until Keyword Succeeds    20x    1s    check received message and send ack    ${recvdMsg}   ${2}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"
    

MQTT-legacy-pointspecific-ack
    
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${group_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_gl_ack_point}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    
    Wait Until Keyword Succeeds    20x    1s    check received message and send ack point spec    ${recvdMsg}   ${2}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"
    
    
MQTT-legacyCommand-withack-no-responsetag

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_ack}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"method":"set","m_id":12345,"tag_id":0,"service":"demandresponse"}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="252"

MQTT-legacyCommand-withack-wrong-responsetag

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_ack}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server   
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"method":"set","m_id":12345,"tag_id":0,"service":"demandresponse","respoe":65535}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="252"







    
MQTT-legacyCommand-withack-no-responsecorrelation

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_ack}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"method":"set","tag_id":0,"service":"demandresponse","response":65535}    retain=False    auth=${credentials}
    sleep    10s    # waiting for Command timeout
    Wait Until Keyword Succeeds    20x    1s    Get command response and check status    252

MQTT-legacyCommand-withack-wrong-respcorelation

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_ack}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server   
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"method":"set","mid":12345,"tag_id":0,"service":"demandresponse","respoe":65535}    retain=False    auth=${credentials}
    sleep    10s    # waiting for Command timeout
    Wait Until Keyword Succeeds    20x    1s    Get command response and check status    252



MQTT-legacyCommand-withack-no-success-condition

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_legacy_ack_norule}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Stop_Traff_Monitor
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${Tmessage}    retain=False    auth=${credentials}
    sleep    2s
    ${status}=    get command response from 2030 server
    Log    ${status}
    Should Be True    "${status}"=="2"
    


