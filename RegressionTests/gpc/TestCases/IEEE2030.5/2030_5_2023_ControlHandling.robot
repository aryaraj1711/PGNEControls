*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Resource                ../MQTT/mqttPeerResource.robot
Library                 ../../../Libs/Utils/iputils.py
Library                 Collections
Library                 DateTime
Library                 String
Library                 ../../../Libs/Custom_Requests.py

Resource                ../MQTT/Resource.robot
Library                 MQTTLibrary
Library                 String
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Check and Install Mosquitto
...    AND    Download Configuration and apply     ${config_blank}
...    AND    Setup 2030.5 server
...    AND    Setup And Run Mosquitto    secure=${0}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Get interface name
...    AND    Set Username And Password    user    kalki123

Suite Teardown    Run Keywords    Setup And Run Mosquitto   secure=${0}
...    AND        Close all connections 


*** Variables ***

${mqtt_sim_path}                               /home/${EXT_DEV_USERNAME}/mqttsim
${config_2030_5_2023_testcase1}                ${2030.5_2023_FilesDir}/2030.5_DirectClient-MultipleScheduledControls-WithoutOverlapping_SingleControl.xml
${config_2030_5_2023_testcase2}                ${2030.5_2023_FilesDir}/2030.5_DirectClient-MultipleScheduledControls-WithoutOverlapping_TwoControl.xml
${config_2030_5_2023_limWabsorb}               ${2030.5_2023_FilesDir}/2030.5_DirectClient-opmodmaxlimWAbsorb-WithOverlapping.xml

${db_srv_ScheduledControls}                    ${2030.5_2023_ServerdbDir}/serverConfig_directClient_WithoutDefault.xml
${db_srv_defaultControl1}                      ${2030.5_2023_ServerdbDir}/serverConfig_directClient_WithDefault.xml
${db_srv_defaultControl_maxlimWabsorb}         ${2030.5_2023_ServerdbDir}/serverConfig_directClient_WithDefault_MaxLimWAbsorb.xml
${db_srv_defaultControl_version}                      ${2030.5_2023_ServerdbDir}/serverConfig_directClient_WithDefaul_version.xml
${srv_defaultControl_version2}                      ${2030.5_2023_ServerdbDir}/server_Default_version.xml


${db_srv_ScheduleControl_OpModFixedW_1}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_OpModFixedW.xml
${db_srv_ScheduleControl_OpModFixedW_2}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control2_OpModFixedW.xml
${db_srv_ScheduleControl_OpModFixedW_3}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control3_OpModFixedW.xml
${db_srv_ScheduleControl_OpModFixedW_4}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control4_OpModFixedW.xml
${db_srv_ScheduleControl_OpModMaxLimW_5}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_OpModMaxLimW.xml


${db_srv_ScheduleControl_MaxLimW_1}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_MaxlimWAbsorb.xml
${db_srv_ScheduleControl_MaxLimW_2}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control2_MaxlimWAbsorb.xml
${db_srv_ScheduleControl_MaxLimW_3}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control3_MaxlimWAbsorb.xml
${db_srv_ScheduleControl_MaxLimW_4}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control4_MaxlimWAbsorb.xml


${config_mqtt_legacy}                          ${TestFilesCommonDir}/MQTT/mqtt_leagacy.xml  

${mqtt_sim}                          ${TestFilesCommonDir}/MQTT
${mqtt_py}                            mqttsim.py                        


${legacy_config_ScheduledControls}            ${serverdbDir}/2030_5_2023_ScheduledControls_test1.xml




${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}

${2030_restport}    ${8081}    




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

dcap count should be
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
    log     ${resp_root}
    Should Be Equal 	${resp_root.tag} 	DERControlResponse
    ${elem} = 	Get Elements 	${resp_root} 	.//Response
    FOR    ${element}    IN    @{elem}
        ${status} = 	Get Element Text 	${element} 	status
    END
    [Return]    ${status}

set Schedule control with start interval and duration
    [Arguments]    ${servcontrol}     ${start_interval}    ${duration}
    ${location}=     Set interval_start and duration in dbconfig    ${servcontrol}    ${start_interval}    ${duration}
    Configure 2030.5 server    ${location}

set Schedule control
    [Arguments]    ${servcontrol}
    ${location}=     Set interval_start in dbconfig    ${servcontrol}
    Configure 2030.5 server    ${location}

Get tag value from custom template msg List
    [Arguments]     ${list}    ${lis_index}    ${tag}
    ${recvd}=    Get From List    ${list}     ${lis_index}
    ${recvd}=    Convert string to json    ${recvd} 
    ${recvd}=    Get value from json    ${recvd}    $.${tag} 
    [Return]    ${recvd}[0]


Set interval_start as epoc and duration in dbconfig
    [Arguments]    ${configfilelocation}    ${epoc_time}=${0}    ${offset}=&{0}    ${duration}=${60}
    ${epoc_time}=    convert to Number     ${epoc_time}
    ${epoc_time}=    evaluate    ${epoc_time}+${offset}
    ${epoc_time}=    convert to Integer    ${epoc_time}
    set test variable    ${controlstarttime}    ${epoc_time}
    ${epoc_time}=    convert to String    ${epoc_time}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    interval_start    ${epoc_time}
    Should be equal    ${changed}    ${TRUE}
    ${duration}=    convert to String    ${duration}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    interval_duration    ${duration}
    Should be equal    ${changed}    ${TRUE}
    set test variable    ${modified_dbConfig_location}    ${modifiedConfiglocation}
    [Return]    ${modifiedConfiglocation}

Schedule controls in server db file for start time in epoc and duration
    [Arguments]    ${fileloc}    ${epoc_time}=${0}    ${offset}=&{0}     ${duration}=${60}
    ${location}=     Set interval_start as epoc and duration in dbconfig    ${fileloc}    ${epoc_time}    ${offset}    ${duration}
    Configure 2030.5 server    ${location}
    Set test variable    ${controloffset}    ${epoc_time}

get status and time from parsed xml

    ${status}=    Get Element Text    ${element}    status 
    # ${status}=    Convert To Integer     ${status}
    ${created_datetime}=    Get Element Text    ${element}    createdDateTime
    &{dict1}=    Create Dictionary    ${status}    ${created_datetime}
    Append to list    ${final_pointlist}    ${dict1}

get response and response time from mrid
    [Arguments]   ${mrid} 
    # ${mrid}=    convert to Number    ${mrid}
    ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}     /rsps/schedule/rsp
    ${resp_root} = 	Parse XML 	${resp.content}
    Should Be Equal 	${resp_root.tag} 	DERControlResponse
    ${elem} = 	Get Elements 	${resp_root} 	.//Response
    @{final_pointlist}=    Create List
    set suite variable    ${final_pointlist}     
    FOR    ${element}    IN    @{elem}
        ${subject}=    Get Element Text    ${element}    subject
        set suite variable    ${element}
        log    ${mrid}
        Run Keyword if  "${mrid}" == "${subject}"    get status and time from parsed xml
        # ...    AND   get status and time from parsed xml
    END
    log     ${final_pointlist}
    [return]     ${final_pointlist}


Subcribe to mqtt topic
    [Arguments]    ${topic}=subs/subs
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${topic}  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}

Poll Count Changed
    [Arguments]     ${initial_poll_count}        ${resource}
    ${current_poll_count}=    Get Pollcount Of Resource    ${resource}
    Run Keyword If    ${initial_poll_count} == ${current_poll_count}    FAIL
    ...    ELSE    Sleep    1s
    Log    PollCOuntChanged

Check for the schedule control status
    [Arguments]    ${list_of_ctrlstatusdict}    ${key}
    ${key_found}=    Set Variable    False
    FOR    ${dict}    IN    @{list_of_ctrlstatusdict}
        Log   ${key}
        ${keys}=     Get Dictionary Keys    ${dict}
        ${key_found}=    Set Variable If    '${key}' in ${keys}       ${True}    ${False} 
        Log   ${key_found}
        Log   ${key}
        Exit For Loop If    ${key_found} == True
    END
    Run Keyword If    not ${key_found}    Fail    Key '${key}' not found in any of the control response.
wait until time reaches
    [Arguments]     ${startTime}
    ${currtime}=    get current time from server
    Run Keyword If   ${currtime} < ${startTime}    FAIL
    ...    ELSE    Sleep    1s

Download Configuration and apply
    [Arguments]    ${configfilelocation}
    ${bundlelocation}=    Make Config Bundle    ${configfilelocation}
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz
    Apply configuration

check poll count should be greater
    [Arguments]    ${href}    ${expcount}
    ${count}=    Get pollcount of resource    ${href}
    ${count}=          Convert To Integer    ${count}
    Should Be True    ${count} > ${expcount}

Change default contol version
    [Arguments]    ${defaultcontrol_href}    ${version}=2    
    &{params}=    Create Dictionary    tablename=DefaultDERControl     column=version    searchColumn=@href    searchvalue=${defaultcontrol_href}    value=${version}
    ${ret}=    Resource.post    ${2030.5_server_Base_URL}    ${2030.5_modifyValue}   params=${params}

get command default response and creationtime from 2030 server
   ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}     /rsps/def/rsp?mode=default
   ${resp_root} = 	Parse XML 	${resp.content}
   Should Be Equal 	${resp_root.tag} 	DefaultDERControlResponse 
   ${elem} = 	Get Elements 	${resp_root} 	.//Response
   &{commandresponse}=   Create Dictionary
   FOR    ${element}    IN    @{elem}
       ${status} = 	Get Element Text 	${element} 	status     
       ${createdDateTime}=     Get Element Text 	${element} 	createdDateTime
       Set To Dictionary     ${commandresponse}    ${status}=${createdDateTime}
   END
   [Return]    ${commandresponse}

Should Contain Client default Response
   [Arguments]    ${response_code}
   ${responsedict}=    get command default response and creationtime from 2030 server
   Dictionary Should Contain Key    ${responsedict}    ${response_code}
   ${value}    Get From Dictionary    ${responsedict}    ${response_code}
   Set Test Variable    ${resptime}    ${value}
****Test Cases****

Ieee2030.5_2023-DirectClient-FixedW-ControlA_B_C_NoDefault-Consecutive-WithoutOverlapping
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_testcase1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions


    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})

    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}      ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${40}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${60}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStartTime_3}+${ctrl_duration}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    
    ${dbvalue_3}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    DERControlBase_opModFixedW
    ${dbvalue_3}=    Evaluate    ${dbvalue_3}*${0.01}
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}  mRID

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStartTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      2      value
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      2      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_3} 
    Should Be Equal As Numbers    ${enable}    ${1}
    
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      3      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}
    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}
    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${22}

Ieee2030.5_2023-DirectClient-FixedW-ControlA_B_C_NoDefault-NoConsecutive-WithoutOverlapping
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_testcase1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${40}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${80}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStartTime_3}+${ctrl_duration}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    
    ${dbvalue_3}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    DERControlBase_opModFixedW
    ${dbvalue_3}=    Evaluate    ${dbvalue_3}*${0.01}
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    mRID
    
    
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      2      Enable 
    Should Be Equal As Numbers    ${enable}    ${0}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_3}
    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      3      value
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      3      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_3} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${5}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      4      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}
    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}
    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[2][3]     ${controll_3}[1][2]     ${19}   ${22}

Ieee2030.5_2023-DirectClient-FixedW-ControlA_B_C_D_NoDefault-NoConsecutive-WithOverlapping
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_testcase1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${40}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${80}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStartTime_3}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_4}    ${currtime}    ${50}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_4}    ${controlstarttime}
    ${controlEndTime_4}=   Evaluate   ${controlStartTime_4}+${ctrl_duration}
   


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    
    ${dbvalue_3}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    DERControlBase_opModFixedW
    ${dbvalue_3}=    Evaluate    ${dbvalue_3}*${0.01}
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    mRID

    ${dbvalue_4}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_4}    DERControlBase_opModFixedW
    ${dbvalue_4}=    Evaluate    ${dbvalue_4}*${0.01}
    ${mrid_4}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_4}    mRID
    
    
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_4}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      2      value
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      2      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_4} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_4}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      3      Enable 
    Should Be Equal As Numbers    ${enable}    ${0}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${5}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      4      value
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      4      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_3} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${6}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      5      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}
    ${controll_4}=    get response and response time from mrid    ${mrid_4}

    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}
    Log    ${controll_4}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][7]     ${9}   ${12}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_4}[1][2]     ${controll_4}[2][3]     ${19}   ${22}
    



Ieee2030.5_2023-DirectClient-FixedW-ControlA_B_NoDefault-NoConsecutive-WithOverlapping
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_testcase1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}     ${60}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${60}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${40}     ${20}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${20}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      2      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      2      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_1}
    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      3      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}

    Log    ${controll_1}
    Log    ${controll_2}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][7]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_1}[3][15]     ${controll_1}[4][3]     ${19}   ${22}



Ieee2030.5_2023-DirectClient-FixedW-ControlA_B_NoDefault-NoConsecutive-WithOverlapping-2
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_testcase1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}     ${40}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${40}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${40}     ${40}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${40}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    

        
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   50x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   50x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      2      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}

    Log    ${controll_1}
    Log    ${controll_2}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][7]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${39}   ${42}

Ieee2030.5_2023-DirectClient-FixedW-ControlA_B_NoDefault-NoConsecutive-WithOverlapping-3
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_testcase1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${40}     ${40}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${40}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${20}     ${40}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${40}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    
    
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_1}
    Wait Until Keyword Succeeds    50x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      2      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}

    Log    ${controll_1}
    Log    ${controll_2}

    Find Difference And Check Result in Range   ${controll_1}[2][15]     ${controll_1}[3][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${39}   ${42}

Ieee2030.5_2023-DirectClient-FixedW-ControlA_B_NoDefault-NoConsecutive-WithOverlapping-4
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_testcase1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${20}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl_duration}

    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID


    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      1      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}

    Log    ${controll_1}
    Log    ${controll_2}

    
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}
    Should Be Equal As Strings     ${controll_1}[1][7]      ${controll_2}[1][2] 

Ieee2030.5_2023-DirectClient-FixedW-ControlA_B_WithDefault-NoConsecutive-WithOverlapping
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                  
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl1}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_testcase1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}     ${60}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${60}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${40}     ${20}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl_duration}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID

    ${default_opmodfixedW}=    get Tag Value In Config    ${db_srv_defaultControl1}    DERControlBase_opModFixedW
    ${default_opmodfixedW}=    Evaluate    ${default_opmodfixedW}*${0.01}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${default_opmodfixedW} 
    Should Be Equal As Numbers    ${enable}    ${1} 
    
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      2      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      2      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      3      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      3      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${5}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      4      value
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      4      Enable 
    Should Be Equal As Numbers    ${value}    ${default_opmodfixedW}
    Should Be Equal As Numbers    ${enable}    ${1}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    Log    ${controll_1}
    Log    ${controll_2}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][7]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_1}[3][15]     ${controll_1}[4][3]     ${19}   ${22}


Ieee2030.5_2023-DirectClient-FixedW-MaxlimW-ControlA_B_DifferentControl_NoDefault-NoConsecutive-WithOverlapping
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std          
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_testcase2}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration     ${db_srv_ScheduleControl_OpModFixedW_1}     ${currtime}     ${20}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration     ${db_srv_ScheduleControl_OpModMaxLimW_5}     ${currtime}     ${20}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl_duration}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimW_5}    DERControlBase_opModMaxLimW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimW_5}    mRID
    

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      OpModFixedW 
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      FixedWEnable
    Log to Console    "Control 1 OpModFixedW:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      OpModMaxLimW
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      MaxLimWEnable
    Log to Console    "Control 2 OpModMaxLimW:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1} 
 
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${enable_1}=     Get tag value from custom template msg List      ${recvdMsg}      3      FixedWEnable
    ${enable_2}=     Get tag value from custom template msg List      ${recvdMsg}      2      MaxLimWEnable
    Should Be Equal As Numbers    ${enable_1}    ${0}
    Should Be Equal As Numbers    ${enable_2}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}

    Log    ${controll_1}
    Log    ${controll_2}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}

Ieee2030.5_2023-DirectClient-FixedW-MaxlimW-ControlA_B_DifferentControl-WithDefault-NoConsecutive-WithOverlapping
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl1}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_testcase2}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimW_5}    ${currtime}    ${20}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl_duration}

    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimW_5}    DERControlBase_opModMaxLimW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimW_5}    mRID

    ${default_opmodfixedW}=    get Tag Value In Config    ${db_srv_defaultControl1}    DERControlBase_opModFixedW
    ${default_opmodfixedW}=    Evaluate    ${default_opmodfixedW}*${0.01}
    ${default_opmodMaxLimW}=    get Tag Value In Config    ${db_srv_defaultControl1}    DERControlBase_opModMaxLimW
    ${default_opmodMaxLimW}=    Evaluate    ${default_opmodMaxLimW}*${0.01}

    ${pl_poll_count}=    Get Pollcount Of Resource     /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    

    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}

    ${value1}=    Get tag value from custom template msg List      ${recvdMsg}      1      OpModFixedW
    ${enable1}=     Get tag value from custom template msg List      ${recvdMsg}      1      FixedWEnable
    ${value2}=    Get tag value from custom template msg List      ${recvdMsg}      0      OpModMaxLimW
    ${enable2}=     Get tag value from custom template msg List      ${recvdMsg}      0      MaxLimWEnable  
    Should Be Equal As Numbers    ${value1}    ${default_opmodfixedW} 
    Should Be Equal As Numbers    ${enable1}    ${1} 
    Should Be Equal As Numbers    ${value2}    ${default_opmodMaxLimW} 
    Should Be Equal As Numbers    ${enable2}    ${1} 
    
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    20x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      3      OpModFixedW
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      3      FixedWEnable
    Log to Console    "Control 1 OpModFixedW:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      2      OpModMaxLimW
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      2      MaxLimWEnable
    Log to Console    "Control 2 OpModMaxLimW:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}


    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${6}
    Log    ${recvdMsg}

    ${value1}=    Get tag value from custom template msg List      ${recvdMsg}      5      OpModFixedW
    ${enable1}=     Get tag value from custom template msg List      ${recvdMsg}      5      FixedWEnable
    ${value2}=    Get tag value from custom template msg List      ${recvdMsg}      4      OpModMaxLimW
    ${enable2}=     Get tag value from custom template msg List      ${recvdMsg}      4      MaxLimWEnable 
    Should Be Equal As Numbers    ${value1}    ${default_opmodfixedW} 
    Should Be Equal As Numbers    ${enable1}    ${1} 
    Should Be Equal As Numbers    ${value2}    ${default_opmodMaxLimW} 
    Should Be Equal As Numbers    ${enable2}    ${1} 


    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    Log    ${controll_1}
    Log    ${controll_2}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}


Ieee2030.5_2023-DirectClient-FixedW-ControlA_B_C_NoDefault-NonConsecutive-WithoutOverlapping-CancelB
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_testcase1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions


    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})

    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}      ${40}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${40}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${60}     ${20}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${20}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${100}     ${20}
    Set local Variable    ${controlStartTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStartTime_3}+${20}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    
    ${dbvalue_3}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    DERControlBase_opModFixedW
    ${dbvalue_3}=    Evaluate    ${dbvalue_3}*${0.01}
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}  mRID

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Update resource in 2030.5 server    /DERControlList/Control1/2    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds   42x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    
    ${enable_2}=    Get tag value from custom template msg List      ${recvdMsg}      1      Enable 
    Should Be Equal As Numbers    ${enable_2}    ${0}

    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}

    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStartTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      2      value
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      2      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_3} 
    Should Be Equal As Numbers    ${enable}    ${1}
    
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      3      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}
    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}
    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${39}   ${41}
    Find Difference And Check Result in Range   ${controll_1}[2][3]     ${controll_3}[1][2]     ${39}   ${41}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${22}

Ieee2030.5_2023-DirectClient-FixedW-ControlA_B_C_NoDefault-NonConsecutive-WithoutOverlapping-CancelBAfterstarted
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_testcase1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions


    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})

    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}      ${40}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${40}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${60}     ${20}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${20}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${100}     ${20}
    Set local Variable    ${controlStartTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStartTime_3}+${20}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    
    ${dbvalue_3}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    DERControlBase_opModFixedW
    ${dbvalue_3}=    Evaluate    ${dbvalue_3}*${0.01}
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}  mRID

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 


    Wait Until Keyword Succeeds   42x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    3x    1s    Length should be      ${recvdMsg}    ${2}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable_2}=    Get tag value from custom template msg List      ${recvdMsg}      1      Enable 
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable_2}    ${1}

    Update resource in 2030.5 server    /DERControlList/Control1/2    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}
    ${enable_2}=    Get tag value from custom template msg List      ${recvdMsg}      2      Enable 
    Should Be Equal As Numbers    ${enable_2}    ${0}


    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}

    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStartTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      3      value
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      3      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_3} 
    Should Be Equal As Numbers    ${enable}    ${1}
    
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${5}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      4      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}
    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}
    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${39}   ${41}
    Check for the schedule control status    ${controll_2}     ${6}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${22}



Ieee2030.5_2023-DirectClient-MaxLimWAbsorb-ControlA_B_C_NoDefault-Consecutive-WithoutOverlapping
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_limWabsorb}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions


    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})

    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_1}    ${currtime}    ${20}      ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_2}    ${currtime}    ${40}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_3}    ${currtime}    ${60}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStartTime_3}+${ctrl_duration}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    DERControlBase_opModMaxLimWAbsorb_value
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    mRID
    
    ${dbvalue_3}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_3}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_3}=    Evaluate    ${dbvalue_3}*${0.01}
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_3}  mRID

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStartTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      2      value
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      2      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_3} 
    Should Be Equal As Numbers    ${enable}    ${1}
    
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      3      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}
    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}
    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${22}

Ieee2030.5_2023-DirectClient-MaxLimWAbsorb-ControlA_B_C_NoDefault-NoConsecutive-WithoutOverlapping
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_limWabsorb}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_1}    ${currtime}    ${20}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_2}    ${currtime}    ${40}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_3}    ${currtime}    ${80}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStartTime_3}+${ctrl_duration}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    DERControlBase_opModMaxLimWAbsorb_value
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    mRID
    
    ${dbvalue_3}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_3}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_3}=    Evaluate    ${dbvalue_3}*${0.01}
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_3}    mRID
    
    
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      2      Enable 
    Should Be Equal As Numbers    ${enable}    ${0}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_3}
    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      3      value
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      3      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_3} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${5}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      4      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}
    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}
    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[2][3]     ${controll_3}[1][2]     ${19}   ${22}

Ieee2030.5_2023-DirectClient-MaxLimWAbsorb-ControlA_B_C_D_NoDefault-NoConsecutive-WithOverlapping
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                               
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_limWabsorb}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_1}    ${currtime}    ${20}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_2}    ${currtime}    ${40}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_3}    ${currtime}    ${80}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStartTime_3}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_4}    ${currtime}    ${50}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_4}    ${controlstarttime}
    ${controlEndTime_4}=   Evaluate   ${controlStartTime_4}+${ctrl_duration}
   


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    DERControlBase_opModMaxLimWAbsorb_value
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    mRID
    
    ${dbvalue_3}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_3}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_3}=    Evaluate    ${dbvalue_3}*${0.01}
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_3}    mRID

    ${dbvalue_4}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_4}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_4}=    Evaluate    ${dbvalue_4}*${0.01}
    ${mrid_4}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_4}    mRID
    
    
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_4}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      2      value
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      2      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_4} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_4}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      3      Enable 
    Should Be Equal As Numbers    ${enable}    ${0}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${5}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      4      value
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      4      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_3} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${6}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      5      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}
    ${controll_4}=    get response and response time from mrid    ${mrid_4}

    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}
    Log    ${controll_4}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][7]     ${9}   ${12}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_4}[1][2]     ${controll_4}[2][3]     ${19}   ${22}
    



Ieee2030.5_2023-DirectClient-MaxLimWAbsorb-ControlA_B_NoDefault-NoConsecutive-WithOverlapping
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                                  
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_limWabsorb}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_1}    ${currtime}    ${20}     ${60}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${60}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_2}    ${currtime}    ${40}     ${20}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${20}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    DERControlBase_opModMaxLimWAbsorb_value
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    mRID
    
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      2      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      2      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_1}
    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      3      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}

    Log    ${controll_1}
    Log    ${controll_2}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][7]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_1}[3][15]     ${controll_1}[4][3]     ${19}   ${22}



Ieee2030.5_2023-DirectClient-MaxLimWAbsorb-ControlA_B_NoDefault-NoConsecutive-WithOverlapping-2
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                                  
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_limWabsorb}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_1}    ${currtime}    ${20}     ${40}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${40}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_2}    ${currtime}    ${40}     ${40}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${40}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    DERControlBase_opModMaxLimWAbsorb_value
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    mRID
    

        
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   50x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   50x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      2      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}

    Log    ${controll_1}
    Log    ${controll_2}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][7]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${39}   ${42}

Ieee2030.5_2023-DirectClient-MaxLimWAbsorb-ControlA_B_NoDefault-NoConsecutive-WithOverlapping-3
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                                  
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_limWabsorb}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_1}    ${currtime}    ${40}     ${40}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${40}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_2}    ${currtime}    ${20}     ${40}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${40}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    DERControlBase_opModMaxLimWAbsorb_value
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    mRID
    
    
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_1}
    Wait Until Keyword Succeeds    50x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      2      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}

    Log    ${controll_1}
    Log    ${controll_2}

    Find Difference And Check Result in Range   ${controll_1}[2][15]     ${controll_1}[3][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${39}   ${42}

Ieee2030.5_2023-DirectClient-MaxLimWAbsorb-ControlA_B_NoDefault-NoConsecutive-WithOverlapping-4
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                          
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_limWabsorb}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_1}    ${currtime}    ${20}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_2}    ${currtime}    ${20}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl_duration}

    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    DERControlBase_opModMaxLimWAbsorb_value
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    mRID


    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      1      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}

    Log    ${controll_1}
    Log    ${controll_2}

    
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_1}[1][7]     ${controll_2}[1][2]     ${-1}   ${1}

Ieee2030.5_2023-DirectClient-MaxLimWAbsorb-ControlA_B_WithDefault-NoConsecutive-WithOverlapping
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                                 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl_maxlimWabsorb}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_limWabsorb}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions

    
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_1}    ${currtime}    ${20}     ${60}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${60}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_2}    ${currtime}    ${40}     ${20}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl_duration}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    DERControlBase_opModMaxLimWAbsorb_value
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    mRID

    ${default_opModMaxLimWAbsorb_value}=    get Tag Value In Config    ${db_srv_defaultControl_maxlimWabsorb}    DERControlBase_opModMaxLimWAbsorb_value
    ${default_opModMaxLimWAbsorb_value}=    Evaluate    ${default_opModMaxLimWAbsorb_value}*${0.01}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${default_opModMaxLimWAbsorb_value} 
    Should Be Equal As Numbers    ${enable}    ${1} 
    
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      2      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      2      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      3      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      3      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${5}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      4      value
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      4      Enable 
    Should Be Equal As Numbers    ${value}    ${default_opModMaxLimWAbsorb_value}
    Should Be Equal As Numbers    ${enable}    ${1}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    Log    ${controll_1}
    Log    ${controll_2}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][7]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_1}[3][15]     ${controll_1}[4][3]     ${19}   ${22}



Ieee2030.5_2023-DirectClient-MaxLimWAbsorb-ControlA_B_C_NoDefault-NonConsecutive-WithoutOverlapping-CancelB
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_limWabsorb}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions


    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})

    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_1}    ${currtime}    ${20}      ${40}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${40}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_2}    ${currtime}    ${60}     ${20}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${20}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_3}    ${currtime}    ${100}     ${20}
    Set local Variable    ${controlStartTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStartTime_3}+${20}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    DERControlBase_opModMaxLimWAbsorb_value
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    mRID
    
    ${dbvalue_3}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_3}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_3}=    Evaluate    ${dbvalue_3}*${0.01}
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_3}  mRID

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Update resource in 2030.5 server    /DERControlList/Control1/2    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds   42x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    
    ${enable_2}=    Get tag value from custom template msg List      ${recvdMsg}      1      Enable 
    Should Be Equal As Numbers    ${enable_2}    ${0}

    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}

    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStartTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      2      value
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      2      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_3} 
    Should Be Equal As Numbers    ${enable}    ${1}
    
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      3      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}
    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}
    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${39}   ${41}
    Find Difference And Check Result in Range   ${controll_1}[2][3]     ${controll_3}[1][2]     ${39}   ${41}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${22}

Ieee2030.5_2023-DirectClient-MaxLimWAbsorb-ControlA_B_C_NoDefault-NonConsecutive-WithoutOverlapping-CancelBAfterstarted
    [Documentation]    = 2030-2023-ControlHandling =
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                                      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_limWabsorb}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions


    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})

    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_1}    ${currtime}    ${20}      ${40}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${40}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_2}    ${currtime}    ${60}     ${20}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${20}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW_3}    ${currtime}    ${100}     ${20}
    Set local Variable    ${controlStartTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStartTime_3}+${20}


    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    DERControlBase_opModMaxLimWAbsorb_value
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_2}    mRID
    
    ${dbvalue_3}=    get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_3}    DERControlBase_opModMaxLimWAbsorb_value
    ${dbvalue_3}=    Evaluate    ${dbvalue_3}*${0.01}
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_MaxLimW_3}  mRID

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 


    Wait Until Keyword Succeeds   42x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    3x    1s    Length should be      ${recvdMsg}    ${2}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable_2}=    Get tag value from custom template msg List      ${recvdMsg}      1      Enable 
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable_2}    ${1}

    Update resource in 2030.5 server    /DERControlList/Control1/2    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}
    ${enable_2}=    Get tag value from custom template msg List      ${recvdMsg}      2      Enable 
    Should Be Equal As Numbers    ${enable_2}    ${0}


    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}

    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStartTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      3      value
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      3      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_3} 
    Should Be Equal As Numbers    ${enable}    ${1}
    
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${5}
    Log    ${recvdMsg}
    ${enable_4}=    Get tag value from custom template msg List      ${recvdMsg}      4      Enable 
    Should Be Equal As Numbers    ${enable_4}    ${0}

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}
    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}
    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${39}   ${41}
    Check for the schedule control status    ${controll_2}     ${6}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${22}

Ieee2030.5-2023-DefaultControl-VersionChange
    [Documentation]    To verify received response is send when version change happened
    [Tags]    protocol_ieee20305sx    x_ieee2030_2023std                                      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl_version}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_2023_limWabsorb}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply     ${config_blank}
    ...    AND    post teardown actions
    
    Wait Until Keyword Succeeds   25x   1s   Length should be      ${recvdMsg}    ${1}
    ${count_DefaultDERControl}=    Get pollcount of resource    /DefaultDERControl/1
    ${count_DefaultDERControl}=          Convert To Integer    ${count_DefaultDERControl}
    Log    ${count_DefaultDERControl}
    Should Contain Client default Response   1
    ${oldrecive_time}=    evaluate    int(${resptime})
    Change default contol version    /DefaultDERControl/1    2
    Wait Until Keyword Succeeds    6x    4s    check poll count should be greater     /DefaultDERControl/1    ${count_DefaultDERControl}
    Should Contain Client default Response   1
    ${newtrecive_time}=    evaluate    int(${resptime})
    Should Be True    ${newtrecive_time} > ${oldrecive_time}
    