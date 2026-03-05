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


${config_mqtt_2030_group_bin_hl}                          ${TestFilesCommonDir}/MQTT/mqtt_2030.5_group_binary_hl.xml
${config_mqtt_2030_group_bin_bol}                          ${TestFilesCommonDir}/MQTT/mqtt_2030.5_group_binary_boolean.xml
${config_mqtt_2030_group_bin_bol_hl}                          ${TestFilesCommonDir}/MQTT/mqtt_2030.5_group_binary_boolean_hl.xml


${config_mqtt_2030_legacy_drm1_bol}                          ${TestFilesCommonDir}/MQTT/mqtt_2030.5_legacy_drm1_bool.xml
${config_mqtt_2030_legacy_drm2_bol}                          ${TestFilesCommonDir}/MQTT/mqtt_2030.5_legacy_drm2_bool.xml
${config_mqtt_2030_legacy_drm3_bol}                          ${TestFilesCommonDir}/MQTT/mqtt_2030.5_legacy_drm3_bool.xml
${config_mqtt_2030_legacy_drm4_bol}                          ${TestFilesCommonDir}/MQTT/mqtt_2030.5_legacy_drm4_bool.xml
${config_mqtt_2030_legacy_drm1_hl}                          ${TestFilesCommonDir}/MQTT/mqtt_2030.5_legacy_drm1_hl.xml
${config_mqtt_2030_legacy_drm2_hl}                          ${TestFilesCommonDir}/MQTT/mqtt_2030.5_legacy_drm2_hl.xml
${config_mqtt_2030_legacy_drm3_hl}                          ${TestFilesCommonDir}/MQTT/mqtt_2030.5_legacy_drm3_hl.xml
${config_mqtt_2030_legacy_drm4_hl}                          ${TestFilesCommonDir}/MQTT/mqtt_2030.5_legacy_drm4_hl.xml

${config_mqtt_nosync_profile}                          ${TestFilesCommonDir}/MQTT/mqtt_no_syncprofile.xml
${config_mqtt_subs_after_pubs}                          ${TestFilesCommonDir}/MQTT/mqtt_publisher_afersubs.xml

${mqtt_sim}                          ${TestFilesCommonDir}/MQTT
${mqtt_py}                            mqttsim.py                        

${db_srv_ScheduledControls}            ${serverdbDir}/2030_5_srv_ScheduledControls.xml
${legacy_config_ScheduledControls}            ${serverdbDir}/2030_5_mqtt_legacy_ScheduledControls.xml
${group_config_ScheduledControls}            ${serverdbDir}/2030_5_mqtt_group_ScheduledControls.xml
${groupNull_config_ScheduledControls}            ${serverdbDir}/2030_5_mqtt_groupnull_ScheduledControls.xml
${legacy_bin_config_ScheduledControls}            ${serverdbDir}/2030_5_mqtt_legacy_bin_ScheduledControls.xml
${drm1_bin_config_ScheduledControls}            ${serverdbDir}/2030_5_mqtt_drm1_ScheduledControls.xml
${drm2_bin_config_ScheduledControls}            ${serverdbDir}/2030_5_mqtt_drm2_ScheduledControls.xml
${drm3_bin_config_ScheduledControls}            ${serverdbDir}/2030_5_mqtt_drm3_ScheduledControls.xml
${drm4_bin_config_ScheduledControls}            ${serverdbDir}/2030_5_mqtt_drm4_ScheduledControls.xml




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

get command response and check status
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
        Should Be Equal As Numbers    ${value}    ${dbvalue2}
    ELSE
        Should Be Equal As Numbers    ${value}    ${dbvalue1}  
    END
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${Tmessage}    retain=False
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
        Should Be Equal As Numbers    ${id}    ${9696}
    ELSE
        Should Be Equal As Numbers    ${value}    ${dbvalue1}  
        Should Be Equal As Numbers    ${id}    ${6969}
    END
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${Tmessage}    retain=False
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
    Should Be Equal As Numbers    ${value1}    ${dbvalue2}   
    Should Be Equal As Numbers    ${value2}    ${dbvalue1}

check the drm values highlow 
    [Arguments]    ${recvdMsg}    ${flag}
    ${drm1}=    Get value from json    ${recvdMsg}    $.drm1
    ${drm1}=    Set variable    ${drm1}[0]
    ${drm2}=    Get value from json    ${recvdMsg}    $.drm2
    ${drm2}=    Set variable    ${drm2}[0]
    ${drm3}=    Get value from json    ${recvdMsg}    $.drm3
    ${drm3}=    Set variable    ${drm3}[0]
    ${drm4}=    Get value from json    ${recvdMsg}    $.drm4
    ${drm4}=    Set variable    ${drm4}[0]
    IF    ${flag} == ${1}
        Should Be Equal As Numbers    ${drm1}    ${1}
        Should Be Equal As Numbers    ${drm2}    ${0}
        Should Be Equal As Numbers    ${drm3}    ${0}
        Should Be Equal As Numbers    ${drm4}    ${0}
    ELSE IF    ${flag} == ${2}
        Should Be Equal As Numbers    ${drm1}    ${0}
        Should Be Equal As Numbers    ${drm2}    ${1}
        Should Be Equal As Numbers    ${drm3}    ${0}
        Should Be Equal As Numbers    ${drm4}    ${0}
    ELSE IF    ${flag} == ${3}
        Should Be Equal As Numbers    ${drm1}    ${0}
        Should Be Equal As Numbers    ${drm2}    ${0}
        Should Be Equal As Numbers    ${drm3}    ${1}
        Should Be Equal As Numbers    ${drm4}    ${0}
    ELSE IF    ${flag} == ${4}
        Should Be Equal As Numbers    ${drm1}    ${0}
        Should Be Equal As Numbers    ${drm2}    ${0}
        Should Be Equal As Numbers    ${drm3}    ${0}
        Should Be Equal As Numbers    ${drm4}    ${1}
    END

check the drm values boolean
    [Arguments]    ${recvdMsg}    ${flag}
    ${drm1}=    Get value from json    ${recvdMsg}    $.drm1
    ${drm1}=    Set variable    ${drm1}[0]
    ${drm2}=    Get value from json    ${recvdMsg}    $.drm2
    ${drm2}=    Set variable    ${drm2}[0]
    ${drm3}=    Get value from json    ${recvdMsg}    $.drm3
    ${drm3}=    Set variable    ${drm3}[0]
    ${drm4}=    Get value from json    ${recvdMsg}    $.drm4
    ${drm4}=    Set variable    ${drm4}[0]
    IF    ${flag} == ${1}
        Should Be Equal As Strings    ${drm1}    ${true}
        Should Be Equal As Strings    ${drm2}    ${false}
        Should Be Equal As Strings    ${drm3}    ${false}
        Should Be Equal As Strings    ${drm4}    ${false}
    ELSE IF    ${flag} == ${2}
        Should Be Equal As Strings    ${drm1}    ${false}
        Should Be Equal As Strings    ${drm2}    ${true}
        Should Be Equal As Strings    ${drm3}    ${false}
        Should Be Equal As Strings    ${drm4}    ${false}
    ELSE IF    ${flag} == ${3}
        Should Be Equal As Strings    ${drm1}    ${false}
        Should Be Equal As Strings    ${drm2}    ${false}
        Should Be Equal As Strings    ${drm3}    ${true}
        Should Be Equal As Strings    ${drm4}    ${false}
    ELSE IF    ${flag} == ${4}
        Should Be Equal As Strings    ${drm1}    ${false}
        Should Be Equal As Strings    ${drm2}    ${false}
        Should Be Equal As Strings    ${drm3}    ${false}
        Should Be Equal As Strings    ${drm4}    ${false}
    END

check command status
    ${status}=    get command response and check status
    Log    ${status}
    Should Be True    "${status}"=="2" or "${status}"=="3"

*** test cases ***
Ieee2030.5-Group-command-binary-DRM1-highlow
    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm1_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_group_bin_hl}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check the drm values highlow    ${recvdMsg}    ${1}
    Wait Until Keyword Succeeds     10x    1s    check command status

Ieee2030.5-Group-command-binary-DRM2-highlow
    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm2_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_group_bin_hl}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check the drm values highlow    ${recvdMsg}    ${2}
    Wait Until Keyword Succeeds     10x    1s    check command status


Ieee2030.5-Group-command-binary-DRM3-highlow

    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm3_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_group_bin_hl}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check the drm values highlow    ${recvdMsg}    ${3}
    Wait Until Keyword Succeeds     10x    1s    check command status

Ieee2030.5-Group-command-binary-DRM4-highlow

    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm4_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_group_bin_hl}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check the drm values highlow    ${recvdMsg}    ${4}
    Wait Until Keyword Succeeds     10x    1s    check command status

Ieee2030.5-Group-command-binary-DRM1-boolean

    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm1_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_group_bin_bol}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check the drm values highlow    ${recvdMsg}    ${1}
    Wait Until Keyword Succeeds     10x    1s    check command status
  

Ieee2030.5-Group-command-binary-DRM2-boolean
    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm2_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_group_bin_bol}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check the drm values highlow    ${recvdMsg}    ${2}
    Wait Until Keyword Succeeds     10x    1s    check command status

Ieee2030.5-Group-command-binary-DRM3-boolean

    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm3_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_group_bin_bol}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check the drm values highlow    ${recvdMsg}    ${3}
    Wait Until Keyword Succeeds     10x    1s    check command status

Ieee2030.5-Group-command-binary-DRM4-boolean

    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm4_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_group_bin_bol}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check the drm values highlow    ${recvdMsg}    ${4}
    Wait Until Keyword Succeeds     10x    1s    check command status 



Ieee2030.5-legacy-command-binary-DRM1-highlow

    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm1_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_legacy_drm1_hl}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${drm}=    Get value from json    ${recvdMsg}    $.drm1
    ${drm}=    Set variable    ${drm}[0]
    Should Be Equal As Numbers    ${drm}    ${1}
    Wait Until Keyword Succeeds     10x    1s    check command status

Ieee2030.5-legacy-command-binary-DRM2-highlow
    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm2_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_legacy_drm2_hl}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${drm}=    Get value from json    ${recvdMsg}    $.drm2
    ${drm}=    Set variable    ${drm}[0]
    Should Be Equal As Numbers    ${drm}    ${1}
    Wait Until Keyword Succeeds     10x    1s    check command status


Ieee2030.5-legacy-command-binary-DRM3-highlow

    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm3_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_legacy_drm3_hl}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${drm}=    Get value from json    ${recvdMsg}    $.drm3
    ${drm}=    Set variable    ${drm}[0]
    Should Be Equal As Numbers    ${drm}    ${1}
    Wait Until Keyword Succeeds     10x    1s    check command status
Ieee2030.5-legacy-command-binary-DRM4-highlow

    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm4_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_legacy_drm4_hl}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${drm}=    Get value from json    ${recvdMsg}    $.drm4
    ${drm}=    Set variable    ${drm}[0]
    Should Be Equal As Numbers    ${drm}    ${1}
    Wait Until Keyword Succeeds     10x    1s    check command status

Ieee2030.5-legacy-command-binary-DRM1-boolean

    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm1_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_legacy_drm1_bol}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${drm}=    Get value from json    ${recvdMsg}    $.drm1
    ${drm}=    Set variable    ${drm}[0]
    Should Be Equal As Strings    ${drm}    True
    Wait Until Keyword Succeeds     10x    1s    check command status

Ieee2030.5-legacy-command-binary-DRM2-boolean
    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm2_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_legacy_drm2_bol}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
   ${drm}=    Get value from json    ${recvdMsg}    $.drm2
    ${drm}=    Set variable    ${drm}[0]
    Should Be Equal As Strings    ${drm}    True
    Wait Until Keyword Succeeds     10x    1s    check command status

Ieee2030.5-legacy-command-binary-DRM3-boolean

    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm3_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_legacy_drm3_bol}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${drm}=    Get value from json    ${recvdMsg}    $.drm3
    ${drm}=    Set variable    ${drm}[0]
    Should Be Equal As Strings    ${drm}    True
    Wait Until Keyword Succeeds     10x    1s    check command status

Ieee2030.5-legacy-command-binary-DRM4-boolean

    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm4_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_legacy_drm4_bol}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${drm}=    Get value from json    ${recvdMsg}    $.drm4
    ${drm}=    Set variable    ${drm}[0]
    Should Be Equal As Strings    ${drm}    True
    Wait Until Keyword Succeeds     10x    1s    check command status

Ieee2030.5-Group-command-binary-highlow-boolean

    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm1_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_2030_group_bin_bol_hl}            
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW
   
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${drm1}=    Get value from json    ${recvdMsg}    $.drm1
    ${drm1}=    Set variable    ${drm1}[0]
    ${drm2}=    Get value from json    ${recvdMsg}    $.drm2
    ${drm2}=    Set variable    ${drm2}[0]
    ${drm3}=    Get value from json    ${recvdMsg}    $.drm3
    ${drm3}=    Set variable    ${drm3}[0]
    ${drm4}=    Get value from json    ${recvdMsg}    $.drm4
    ${drm4}=    Set variable    ${drm4}[0]
    Should Be Equal As Strings    ${drm1}    True
    Should Be Equal As Strings    ${drm2}    False
    Should Be Equal As Numbers    ${drm3}    ${0}
    Should Be Equal As Numbers    ${drm4}    ${0}
    Wait Until Keyword Succeeds     10x    1s    check command status

MQTT-publisher-command-without-synccommand-tag
    [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm4_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_nosync_profile}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Log to Console    Subscribing...
    ${dbvalue}=    get Tag Value In Config    ${legacy_config_ScheduledControls}    DERControlBase_opModFixedW 
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}

MQTT-subscriber-addedafter-command-publisher
     [Documentation]    = mqtt-points =
    [Tags]    template_all    template_mqttpx_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm1_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mqtt_subs_after_pubs}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=cmd/pubs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions

    ${recvdMsg2}=    MQTTLibrary.Subscribe    topic=cmd/pubs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg2}
    Log    ${recvdMsg2}
  