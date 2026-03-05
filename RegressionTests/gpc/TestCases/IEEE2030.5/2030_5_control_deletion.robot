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
Resource                ../ScheduleTransfer/Resource.robot
Library                 MQTTLibrary
Library                 String
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Check and Install Mosquitto
...    AND    Setup 2030.5 server
...    AND    Setup And Run Mosquitto    secure=${0}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Get interface name
...    AND    Download Configuration and apply   ${config_blank}        
...    AND    Set Username And Password    user    kalki123

Suite Teardown    Run Keywords    Setup And Run Mosquitto   secure=${0}
...    AND        Close all connections


*** Variables ***

${mqtt_sim_path}                               /home/${EXT_DEV_USERNAME}/mqttsim



${config_2030_5_testcase1}                ${2030.5_2023_FilesDir}/2030.5_DirectClient-MultipleScheduledControls-WithoutOverlapping_SingleControl_2018.xml
${config_2030_5_testcase2}                ${2030.5_2023_FilesDir}/2030.5_DirectClient-MultipleScheduledControls-WithoutOverlapping_TwoControl_2018.xml
${db_srv_ScheduledControls}                    ${2030.5_2023_ServerdbDir}/serverConfig_directClient_WithoutDefault.xml
${db_srv_defaultControl1}                      ${2030.5_2023_ServerdbDir}/serverConfig_superseding_WithDefault.xml


${db_srv_SupersedingControl_OpModFixedW_1}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_SupersedingControl_control1_OpModFixedW.xml
${db_srv_SupersedingControl_OpModFixedW_2}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_SupersedingControl_control2_OpModFixedW.xml
${db_srv_ScheduleControl_OpModFixedW_3}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control3_OpModFixedW.xml
${db_srv_ScheduleControl_OpModFixedW_4}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control4_OpModFixedW.xml
${db_srv_ScheduleControl_OpModMaxLimW_5}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_OpModMaxLimW.xml

# 2DERPrograms
${db_srv_SupersedingControls_1}                    ${2030.5_2023_ServerdbDir}/2030_5_supersedingDercontrol_withoutOverlap.xml 
${db_srv_SupersedingControls_2}                    ${2030.5_2023_ServerdbDir}/2030_5_supersedingDercontrol_withOverlap.xml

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
    ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}    /rsps/schedule/rsp     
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
        # ...   AND   get status and time from parsed xml
    END
    log     ${final_pointlist}
    [return]     ${final_pointlist}

Download Configuration and apply
    [Arguments]    ${configfilelocation}
    ${bundlelocation}=    Make Config Bundle    ${configfilelocation}
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz
    Apply configuration

****Test Cases****

IEEE2030.5Client-1DERProgram-1DERControl-NonOverlappingDerControl
    [Tags]    protocol_ieee20305sx               
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    MQTTLibrary.Connect    ${broker_address}       
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl1} 
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ...    AND    Download Configuration and apply   ${config_blank}        

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    ${currtime}=    get current time from server

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_SupersedingControl_OpModFixedW_1}    ${currtime}    ${30}      ${20}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${60}     ${20}
    
    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_testcase1}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    mRID

    ${default_opmodfixedW}=    get Tag Value In Config    ${db_srv_defaultControl1}    DERControlBase_opModFixedW
    ${default_opmodfixedW}=    Evaluate    ${default_opmodfixedW}*${0.01}
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${default_opmodfixedW} 
    Should Be Equal As Numbers    ${enable}    ${1} 
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    40x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 


    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    50x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      2      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      2      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${default_opmodfixedW} 
    Should Be Equal As Numbers    ${enable}    ${1}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length should be      ${recvdMsg}    ${5}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      3      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      3      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    
    Log    ${controll_1}
    Log    ${controll_2}
    
    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}

IEEE2030.5Client-2DERProgram-TwoDERControl-NonOverlappingDerControl
    [Tags]    protocol_ieee20305sx             
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_SupersedingControls_1}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ...    AND    Download Configuration and apply   ${config_blank}        

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    ${currtime}=    get current time from server

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_SupersedingControl_OpModFixedW_1}    ${currtime}    ${30}      ${10}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${50}     ${10}

    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_testcase1}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    mRID

    ${default_opmodfixedW}=    get Tag Value In Config    ${db_srv_SupersedingControls_1}    DERControlBase_opModFixedW
    ${default_opmodfixedW}=    Evaluate    ${default_opmodfixedW}*${0.01}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0     value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Default Control Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${default_opmodfixedW} 
    Should Be Equal As Numbers    ${enable}    ${1}
    
    Wait Until Keyword Succeeds   18x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    2x    1s    Length should be       ${recvdMsg}     ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1     value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1}  
    Should Be Equal As Numbers    ${enable}    ${1} 

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length should be      ${recvdMsg}    ${5}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      2      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      2      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${default_opmodfixedW} 
    Should Be Equal As Numbers    ${enable}    ${1}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      3      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      3      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    
    Log    ${controll_1}
    Log    ${controll_2}
    
    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${9}   ${12}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${9}   ${12}

IEEE2030.5Client-2DERProgram-TwoDERControl-OverlappingDerControl-AstartsFirst-BeforeStartOfsystem
    [Tags]    protocol_ieee20305sx           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_SupersedingControls_1}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ...    AND    Download Configuration and apply   ${config_blank}        

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    ${currtime}=    get current time from server

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_SupersedingControl_OpModFixedW_1}    ${currtime}    ${20}      ${40}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_SupersedingControl_OpModFixedW_2}    ${currtime}    ${40}     ${20}

    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_testcase1}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_2}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_2}    mRID

    ${default_opmodfixedW}=    get Tag Value In Config    ${db_srv_SupersedingControls_1}    DERControlBase_opModFixedW
    ${default_opmodfixedW}=    Evaluate    ${default_opmodfixedW}*${0.01}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${default_opmodfixedW} 
    Should Be Equal As Numbers    ${enable}    ${1}
    
    # Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Length should be      ${recvdMsg}    ${1}
    # Log    ${recvdMsg}
    # ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      value
    # ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    # Log to Console    "Control 1 Value:${value}"   
    # Should Be Equal As Numbers    ${value}     ${default_opmodfixedW} 
    # Should Be Equal As Numbers    ${enable}    ${1} 

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    110x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 2 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    
    Log    ${controll_1}
    Log    ${controll_2}
    
    # Find Difference And Check Result in Range   ${controll_1}[0][1]     ${controll_1}[1][7]     ${5}   ${12}
    Log    ${controll_1}[1]
    ${value}=  Evaluate  ${controll_1}[1][7]
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}
IEEE2030.5Client-2DERProgram-TwoDERControl-OverlappingDerControl-AstartsFirst-CompleteOverlap 
    [Tags]    protocol_ieee20305sx            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_SupersedingControls_1}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ...    AND    Download Configuration and apply   ${config_blank}        

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    ${currtime}=    get current time from server

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_SupersedingControl_OpModFixedW_1}    ${currtime}    ${30}      ${40}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_SupersedingControl_OpModFixedW_2}    ${currtime}    ${30}     ${40}

    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_testcase1}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_2}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_2}    mRID

    ${default_opmodfixedW}=    get Tag Value In Config    ${db_srv_SupersedingControls_1}    DERControlBase_opModFixedW
    ${default_opmodfixedW}=    Evaluate    ${default_opmodfixedW}*${0.01}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${default_opmodfixedW} 
    Should Be Equal As Numbers    ${enable}    ${1}
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}     ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    
    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_1}[1]
    ${value}=  Evaluate  ${controll_1}[1][7]
    # Find Difference And Check Result in Range   ${controll_1}[0][1]     ${controll_1}[1][7]     ${5}   ${13}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${39}   ${42}

IEEE2030.5Client-2DERProgram-TwoDERControl-OverlappingDerControl-BstartsFirst
    [Tags]    protocol_ieee20305sx           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_SupersedingControls_1}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ...    AND    Download Configuration and apply   ${config_blank}        

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    ${currtime}=    get current time from server

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_SupersedingControl_OpModFixedW_1}    ${currtime}    ${30}      ${20}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_SupersedingControl_OpModFixedW_2}    ${currtime}    ${20}     ${20}

    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_testcase1}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_2}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_2}    mRID

    ${default_opmodfixedW}=    get Tag Value In Config    ${db_srv_SupersedingControls_1}    DERControlBase_opModFixedW
    ${default_opmodfixedW}=    Evaluate    ${default_opmodfixedW}*${0.01}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    6x    1s    Should Be True    len(${recvdMsg}) >= 1

    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${default_opmodfixedW} 
    Should Be Equal As Numbers    ${enable}    ${1}
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    40x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}     ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    
    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_1}[1]
    ${value}=  Evaluate  ${controll_1}[1][7]
    # Find Difference And Check Result in Range   ${controll_1}[0][1]     ${controll_1}[1][7]     ${15}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}

IEEE2030.5Client-2DERProgram-TwoDERControl-OverlappingDerControl-AstartsFirst-AfterStartofSystem
    [Tags]    protocol_ieee20305sx                           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_SupersedingControls_2}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs    
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ...    AND    Download Configuration and apply   ${config_blank}        

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    ${currtime}=    get current time from server

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_SupersedingControl_OpModFixedW_1}    ${currtime}    ${30}      ${60}

    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_testcase1}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${default_opmodfixedW}=    get Tag Value In Config    ${db_srv_SupersedingControls_1}    DERControlBase_opModFixedW
    ${default_opmodfixedW}=    Evaluate    ${default_opmodfixedW}*${0.01}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${default_opmodfixedW} 
    Should Be Equal As Numbers    ${enable}    ${1}
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}     ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_SupersedingControl_OpModFixedW_2}    ${currtime}    ${40}     ${30}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_2}    DERControlBase_opModFixedW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_2}    mRID

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    50x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${value}=     Get tag value from custom template msg List      ${recvdMsg}      2      value
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      2      Enable
    Log to Console    "Control 1 Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1}

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    
    Log    ${controll_1}
    Log    ${controll_2}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][7]     ${7}   ${12}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${27}   ${32}

IEEE2030.5Client-2DERProgram-TwoDERControl-IndependentOverlappingDerControl-AstartsFirst-BeforeStartofSystem
    [Tags]    protocol_ieee20305sx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ...    AND    Download Configuration and apply   ${config_blank}        

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    ${currtime}=    get current time from server

    Schedule controls in server db file for start time in epoc and duration     ${db_srv_SupersedingControl_OpModFixedW_1}     ${currtime}     ${30}     ${40}
    Schedule controls in server db file for start time in epoc and duration     ${db_srv_ScheduleControl_OpModMaxLimW_5}     ${currtime}     ${50}     ${20}
    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_testcase2}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimW_5}    DERControlBase_opModMaxLimW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimW_5}    mRID
  

    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      OpModFixedW
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      FixedWEnable
    Log to Console    "Control 1 OpModFixedW:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      OpModMaxLimW
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      MaxLimWEnable
    Log to Console    "Control 2 OpModMaxLimW:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    35x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${enable_1}=     Get tag value from custom template msg List      ${recvdMsg}      2      FixedWEnable
    ${enable_2}=     Get tag value from custom template msg List      ${recvdMsg}      3      MaxLimWEnable
    Should Be Equal As Numbers    ${enable_1}    ${0}
    Should Be Equal As Numbers    ${enable_2}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}

    Log    ${controll_1}
    Log    ${controll_2}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${39}   ${42}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${22}

IEEE2030.5Client-2DERProgram-TwoDERControl-IndependentOverlappingDerControl-BstartsFirst
    [Tags]    protocol_ieee20305sx              
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ...    AND    Download Configuration and apply   ${config_blank}        

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    ${currtime}=    get current time from server

    Schedule controls in server db file for start time in epoc and duration     ${db_srv_SupersedingControl_OpModFixedW_1}     ${currtime}     ${50}     ${20}
    Schedule controls in server db file for start time in epoc and duration     ${db_srv_ScheduleControl_OpModMaxLimW_5}     ${currtime}     ${30}     ${40}
    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_testcase2}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimW_5}    DERControlBase_opModMaxLimW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimW_5}    mRID

    # sleep   20s

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      OpModMaxLimW
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      MaxLimWEnable
    Log to Console    "Control 1 OpModFixedW:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      OpModFixedW
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      FixedWEnable
    Log to Console    "Control 2 OpModMaxLimW:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 
 
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${enable_1}=     Get tag value from custom template msg List      ${recvdMsg}      2      MaxLimWEnable
    ${enable_2}=     Get tag value from custom template msg List      ${recvdMsg}      3      FixedWEnable
    Should Be Equal As Numbers    ${enable_1}    ${0}
    Should Be Equal As Numbers    ${enable_2}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}

    Log    ${controll_1}
    Log    ${controll_2}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${22}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${39}   ${42}

IEEE2030.5Client-2DERProgram-TwoDERControl-IndependentOverlappingDerControl-AstartsFirst-AfterStartofSystem
    [Tags]    protocol_ieee20305sx           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    ...    AND    Download Configuration and apply   ${config_blank}        

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    ${currtime}=    get current time from server

    Schedule controls in server db file for start time in epoc and duration     ${db_srv_SupersedingControl_OpModFixedW_1}     ${currtime}     ${30}     ${40}
    
    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_testcase2}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    ${dbvalue_1}=    get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${mrid_1}=       get Tag Value In Config    ${db_srv_SupersedingControl_OpModFixedW_1}    mRID
    ${dbvalue_1}=    Evaluate    ${dbvalue_1}*${0.01}

    # sleep   20s

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    40x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      OpModFixedW
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      0      FixedWEnable
    Log to Console    "Control 1 OpModFixedW:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_1} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Schedule controls in server db file for start time in epoc and duration     ${db_srv_ScheduleControl_OpModMaxLimW_5}     ${currtime}     ${50}     ${20}

    ${dbvalue_2}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimW_5}    DERControlBase_opModMaxLimW
    ${dbvalue_2}=    Evaluate    ${dbvalue_2}*${0.01}
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimW_5}    mRID 

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds   25x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}

    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      OpModMaxLimW
    ${enable}=     Get tag value from custom template msg List      ${recvdMsg}      1      MaxLimWEnable
    Log to Console    "Control 2 OpModMaxLimW:${value}"   
    Should Be Equal As Numbers    ${value}    ${dbvalue_2} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${enable_1}=     Get tag value from custom template msg List      ${recvdMsg}      3      MaxLimWEnable
    ${enable_2}=     Get tag value from custom template msg List      ${recvdMsg}      2      FixedWEnable
    Should Be Equal As Numbers    ${enable_1}    ${0}
    Should Be Equal As Numbers    ${enable_2}    ${0}

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}

    Log    ${controll_1}
    Log    ${controll_2}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${39}   ${42}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${9}   ${22}