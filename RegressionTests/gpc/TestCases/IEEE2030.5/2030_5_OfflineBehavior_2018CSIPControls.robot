*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../IEEE2030.5/Resource.robot
Resource                       ../ScheduleTransfer/Resource.robot
Resource                Resource.robot
Resource                ../../GlobalResources/PortForwarder.robot

Library                 ../../../Libs/Utils/iputils.py
Library                 MQTTLibrary
Library                 BuiltIn
Library                 Collections
Library                 DateTime
Library                 String
Library                 ../../../Libs/Custom_Requests.py
Library 	               JSONLibrary
Library                 XML    use_lxml=True

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name
...    AND    Download Configuration and apply   ${config_blank}
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections


*** Variables ***

########### Configuration file ############
${config_defaultcontrol}                 ${2030.5FilesDir}/2030_5_ctrl_SwitchToDefault_dcapOffline.xml
${config_schedulecontrol}                 ${2030.5FilesDir}/2030_5_ctrl_ContinueWithSched_tmOffline.xml
${config_2030_offline_Time_FD}                 ${2030.5FilesDir}/2030_5_ctrl_FD_tmOffline.xml
${config_fixedw_time}                     ${2030.5FilesDir}/2030_5_ctrl_opmodfixedw_offline_time.xml

########### Default Control file ############
${db_defaultcontrol1}                                ${serverdbDir}/2030_5_srv_Default_2018Controls_dcap_offline.xml
${db_defaultcontrol2}                                ${serverdbDir}/2030_5_srv_Default_2018Controls_tm_offline.xml
${db_defaultcontrol_NoTimeLink}                                ${serverdbDir}/2030_5_srv_Default_2018Controls_tm_offline_NoTimelink.xml

########### Scheduled Control file ############
${db_srv_ScheduleControl1}             ${TestFilesCommonDir}/ScheduleTransfer/ServerDb/2030_5_srv_ScheduleControl_2018_Controls.xml
${db_srv_ScheduleControl1_canceled_exp}             ${TestFilesCommonDir}/ScheduleTransfer/ServerDb/2030_5_srv_ScheduleControl_2018_Controls_exp_canceled.xml

${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
${mqtt_sim_path}                    /home/${EXT_DEV_USERNAME}/mqttsim
${mqtt_sim}                         ${TestFilesCommonDir}/MQTT
${mqtt_py}                           mqttsim.py
${offlineTimeout}                   ${23}
${recoveryTimeout}                  ${15}

*** Keywords ***
set Schedule control
    [Arguments]    ${servcontrol}
    ${location}=     Set interval_start in dbconfig    ${servcontrol}
    Configure 2030.5 server    ${location}

Get first value from custom template msg List
    [Arguments]    ${json_list}    ${tag}
    ${value_list}=    Create List
    FOR    ${json_string}    IN    @{json_list}
        ${json_object}=    Convert string to json    ${json_string}
        ${jsonpath}=    Set Variable    $.${tag}
        ${temp_value}=    Get value from json    ${json_object}    ${jsonpath}
        Run Keyword If    len(${temp_value}) > 0    Append To List    ${value_list}    ${temp_value}[0]
    END
    Log    Final list after loop: ${value_list}
    Run Keyword If    len(${value_list}) > 0    Return From Keyword    ${value_list}[0]    ELSE    Fail    "Control write not found in received message" 
    [Return]    ${EMPTY}

Download Configuration and apply
    [Arguments]    ${configfilelocation}
    ${bundlelocation}=    Make Config Bundle    ${configfilelocation}
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz
    Apply configuration

Get Second Value For Tag
    [Arguments]    ${json_list}    ${tag}
    ${value_list}=    Create List    # Initialize an empty list to store all values for the tag
    FOR    ${json_string}    IN    @{json_list}
        ${json_object}=    Convert string to json    ${json_string}
        ${jsonpath}=    Set Variable    $.${tag}    # Build JSONPath for the tag
        ${temp_value}=    Get value from json    ${json_object}    ${jsonpath}
        Run Keyword If    '${temp_value}' != 'null' and '${temp_value}' != '' and len(${temp_value}) > 0    Append To List    ${value_list}    ${temp_value}[0]
    END
    Log    Final list after loop: ${value_list}
    ${list_size}=    Get Length    ${value_list}
    Run Keyword If    ${list_size} > 1    Get From List    ${value_list}    1    ELSE    Fail    "Control writes not found in received message"
    [Return]    ${value_list}[1]

get command response and creationtime from 2030 server
   ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}     /rsps/schedule/rsp
   ${resp_root} = 	Parse XML 	${resp.content}
   Should Be Equal 	${resp_root.tag} 	DERControlResponse
   ${elem} = 	Get Elements 	${resp_root} 	.//Response
   &{commandresponse}=   Create Dictionary
   FOR    ${element}    IN    @{elem}
       ${status} = 	Get Element Text 	${element} 	status     
       ${createdDateTime}=     Get Element Text 	${element} 	createdDateTime
       Set To Dictionary     ${commandresponse}    ${status}=${createdDateTime}
   END
   [Return]    ${commandresponse}

Should Contain Client Schedule Response
   [Arguments]    ${response_code}
   ${responsedict}=    get command response and creationtime from 2030 server
   Dictionary Should Contain Key    ${responsedict}    ${response_code}
   Set Test Variable    ${schedulerespdict}    ${responsedict}

*** Test Cases ***
############################# Switch To Default Control using Offline resource Time ###########################
Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent    
    [Documentation]    = This is the base frame for all the SwitchToDefaultControl testcases below
    [tags]         protocol_ieee20305sx     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol1} 
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop portForwarder
    ...    AND    post teardown actions
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply   ${config_blank}
    
    ${currtime}=    get current time from server

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl1}    ${currtime}    ${0}     ${3600}
    Set 2030.5 ip and broker ip in configuration file for portforwarding      ${config_defaultcontrol}
    ${recvdMsg1}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${0}
    Set test Variable    ${recvdMsg1} 
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapperOffline.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg1}    ${50}
    Log    ${recvdMsg1}
    Set Suite Variable     ${defandSchedControls}    ${recvdMsg1}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl1}    mRID
    
    Should Contain Client Schedule Response    2
    # making Server offline
    stop portForwarder     
    
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ${recvdMsg2}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${0}
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${recvdMsg2}    ${25}
    Log    ${recvdMsg2}
    Set Suite Variable     ${offlineValue}   ${recvdMsg2}

    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ${recvdMsg3}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${0}
    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    ${recoveryTimeout}x    1s    Length should be      ${recvdMsg3}    ${25}
    Log    ${recvdMsg3}
    Should Contain Client Schedule Response    6
    Set Suite Variable     ${onlineValue}   ${recvdMsg3}
    
    Should Contain Client Schedule Response    2

Ieee2030.5-OfflineBehaviour-OpModFixedW-SwitchToDefaultControl-DefaultControlPresent
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModFixedW 
    Should Be Equal As Numbers    ${value1}    ${1111}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModFixedW
    Should Be Equal As Numbers    ${value2}    ${3100}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModFixedW  
    Should Be Equal As Numbers    ${value3}    ${1111}

Ieee2030.5-OfflineBehaviour-OpModConnect-SwitchToDefaultControl-DefaultControlPresent
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModConnect  
    Should Be Equal As Numbers    ${value1}    ${1}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModConnect
    Should Be Equal As Numbers    ${value2}    ${0}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModConnect  
    Should Be Equal As Numbers    ${value3}    ${1}

Ieee2030.5-OfflineBehaviour-OpModEnergize-SwitchToDefaultControl-DefaultControlPresent
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModEnergize  
    Should Be Equal As Numbers    ${value1}    ${1}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModEnergize
    Should Be Equal As Numbers    ${value2}    ${0}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModEnergize  
    Should Be Equal As Numbers    ${value3}    ${1}

Ieee2030.5-OfflineBehaviour-OpModFixedPFAbsorbW-SwitchToDefaultControl-DefaultControlPresent
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModFixedPFAbsorbW  
    Should Be Equal As Numbers    ${value1}    ${15}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModFixedPFAbsorbW
    Should Be Equal As Numbers    ${value2}    ${100}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModFixedPFAbsorbW  
    Should Be Equal As Numbers    ${value3}    ${15}

Ieee2030.5-OfflineBehaviour-OpModFixedPFInjectW-SwitchToDefaultControl-DefaultControlPresent
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModFixedPFInjectW  
    Should Be Equal As Numbers    ${value1}    ${15}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModFixedPFInjectW
    Should Be Equal As Numbers    ${value2}    ${100}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModFixedPFInjectW  
    Should Be Equal As Numbers    ${value3}    ${15}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_opModFixedVar
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModFixedVar  
    Should Be Equal As Numbers    ${value1}    ${1111}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModFixedVar
    Should Be Equal As Numbers    ${value2}    ${3100}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModFixedVar  
    Should Be Equal As Numbers    ${value3}    ${1111}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_opModFreqDroop
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModFreqDroop  
    Should Be Equal As Numbers    ${value1}    ${15}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModFreqDroop
    Should Be Equal As Numbers    ${value2}    ${10}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModFreqDroop  
    Should Be Equal As Numbers    ${value3}    ${15}

Ieee2030.5-OfflineBehaviour-OpModMaxLimW-SwitchToDefaultControl-DefaultControlPresent
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModMaxLimW  
    Should Be Equal As Numbers    ${value1}    ${1111}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModMaxLimW
    Should Be Equal As Numbers    ${value2}    ${3100}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModMaxLimW  
    Should Be Equal As Numbers    ${value3}    ${1111}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_opModTargetVar
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModTargetVar  
    Should Be Equal As Numbers    ${value1}    ${1111}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModTargetVar
    Should Be Equal As Numbers    ${value2}    ${3100}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModTargetVar  
    Should Be Equal As Numbers    ${value3}    ${1111}

Ieee2030.5-OfflineBehaviour-OpModTargetW-SwitchToDefaultControl-DefaultControlPresent
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModTargetW  
    Should Be Equal As Numbers    ${value1}    ${1111}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModTargetW
    Should Be Equal As Numbers    ${value2}    ${3100}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModTargetW  
    Should Be Equal As Numbers    ${value3}    ${1111}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_OpModWattPF
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModWattPF  
    Should Be Equal As Numbers    ${value1}    ${10}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModWattPF
    Should Be Equal As Numbers    ${value2}    ${1}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModWattPF  
    Should Be Equal As Numbers    ${value3}    ${10}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_OpModVoltWatt
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModVoltWatt  
    Should Be Equal As Numbers    ${value1}    ${300}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModVoltWatt
    Should Be Equal As Numbers    ${value2}    ${800}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModVoltWatt  
    Should Be Equal As Numbers    ${value3}    ${300}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_OpModVoltVar
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModVoltVar  
    Should Be Equal As Numbers    ${value1}    ${4}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModVoltVar
    Should Be Equal As Numbers    ${value2}    ${7}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModVoltVar  
    Should Be Equal As Numbers    ${value3}    ${4}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_OpModLVRTMustTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModLVRTMustTrip  
    Should Be Equal As Numbers    ${value1}    ${400}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModLVRTMustTrip
    Should Be Equal As Numbers    ${value2}    ${700}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModLVRTMustTrip  
    Should Be Equal As Numbers    ${value3}    ${400}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_OpModLVRTMomentaryCessation
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModLVRTMomentaryCessation  
    Should Be Equal As Numbers    ${value1}    ${5}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModLVRTMomentaryCessation
    Should Be Equal As Numbers    ${value2}    ${6}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModLVRTMomentaryCessation  
    Should Be Equal As Numbers    ${value3}    ${5}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_OpModLVRTMayTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModLVRTMayTrip  
    Should Be Equal As Numbers    ${value1}    ${500}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModLVRTMayTrip
    Should Be Equal As Numbers    ${value2}    ${600}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModLVRTMayTrip  
    Should Be Equal As Numbers    ${value3}    ${500}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_OpModLFRTMayTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModLFRTMayTrip  
    Should Be Equal As Numbers    ${value1}    ${600}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModLFRTMayTrip
    Should Be Equal As Numbers    ${value2}    ${500}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModLFRTMayTrip  
    Should Be Equal As Numbers    ${value3}    ${600}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_OpModLFRTMustTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModLFRTMustTrip  
    Should Be Equal As Numbers    ${value1}    ${6}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModLFRTMustTrip
    Should Be Equal As Numbers    ${value2}    ${5}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModLFRTMustTrip  
    Should Be Equal As Numbers    ${value3}    ${6}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_OpModHVRTMustTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModHVRTMustTrip  
    Should Be Equal As Numbers    ${value1}    ${7}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModHVRTMustTrip
    Should Be Equal As Numbers    ${value2}    ${4}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModHVRTMustTrip  
    Should Be Equal As Numbers    ${value3}    ${7}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_OpModHVRTMomentaryCessation
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModHVRTMomentaryCessation  
    Should Be Equal As Numbers    ${value1}    ${700}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModHVRTMomentaryCessation
    Should Be Equal As Numbers    ${value2}    ${400}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModHVRTMomentaryCessation  
    Should Be Equal As Numbers    ${value3}    ${700}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_OpModHVRTMayTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModHVRTMayTrip  
    Should Be Equal As Numbers    ${value1}    ${800}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModHVRTMayTrip
    Should Be Equal As Numbers    ${value2}    ${300}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModHVRTMayTrip  
    Should Be Equal As Numbers    ${value3}    ${800}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_OpModHFRTMustTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModHFRTMustTrip  
    Should Be Equal As Numbers    ${value1}    ${800}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModHFRTMustTrip
    Should Be Equal As Numbers    ${value2}    ${300}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModHFRTMustTrip  
    Should Be Equal As Numbers    ${value3}    ${800}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_OpModHFRTMayTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModHFRTMayTrip  
    Should Be Equal As Numbers    ${value1}    ${9}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModHFRTMayTrip
    Should Be Equal As Numbers    ${value2}    ${2}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModHFRTMayTrip  
    Should Be Equal As Numbers    ${value3}    ${9}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_OpModFreqWatt
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModFreqWatt  
    Should Be Equal As Numbers    ${value1}    ${900}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModFreqWatt
    Should Be Equal As Numbers    ${value2}    ${200}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModFreqWatt  
    Should Be Equal As Numbers    ${value3}    ${900}

Ieee2030.5-OfflineBehaviour-SwitchToDefaultControl-DefaultControlPresent_OpModWattVar
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    OpModWattVar  
    Should Be Equal As Numbers    ${value1}    ${1000}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     OpModWattVar
    Should Be Equal As Numbers    ${value2}    ${100}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    OpModWattVar  
    Should Be Equal As Numbers    ${value3}    ${1000}

############################# Continue with Schedule Control using Offline resource Time ###########################
Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent    
    [Documentation]    = This is the base frame for all the ContinueWithScheduledControl testcases below.
    [tags]         protocol_ieee20305sx          
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol2} 
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop portForwarder
    ...    AND    post teardown actions
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply   ${config_blank}
    
    ${currtime}=    get current time from server

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl1}    ${currtime}    ${0}     ${3600}
    Set 2030.5 ip and broker ip in configuration file for portforwarding      ${config_schedulecontrol}
    ${recvdMsg1}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${0}
    Set test Variable    ${recvdMsg1} 
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapperOffline.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg1}    ${50}
    Log    ${recvdMsg1}
    Set Suite Variable     ${defschedValues}    ${recvdMsg1}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl1}    mRID
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Should Contain Client Schedule Response    2
    
    stop portForwarder
    Sleep    ${offlineTimeout}s
    Length should be      ${recvdMsg1}    ${50}

    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000
    Sleep    ${recoveryTimeout}s
    Length should be      ${recvdMsg1}    ${50}
    
    Length should be      ${controll_res}    ${2}
    Should Contain Client Schedule Response    2

Ieee2030.5-OfflineBehaviour-OpModTargetW-ContinueWithScheduledControls-DefaultControlPresent
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModTargetW  
    Should Be Equal As Numbers    ${value1}    ${1111}

Ieee2030.5-OfflineBehaviour-OpModFixedW-ContinueWithScheduledControls-DefaultControlPresent
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModFixedW  
    Should Be Equal As Numbers    ${value1}    ${1111}

Ieee2030.5-OfflineBehaviour-OpModConnect-ContinueWithScheduledControls-DefaultControlPresent
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModConnect  
    Should Be Equal As Numbers    ${value1}    ${1}

Ieee2030.5-OfflineBehaviour-OpModEnergize-ContinueWithScheduledControls-DefaultControlPresent
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModEnergize  
    Should Be Equal As Numbers    ${value1}    ${1}

Ieee2030.5-OfflineBehaviour-OpModFixedPFAbsorbW-ContinueWithScheduledControls-DefaultControlPresent
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModFixedPFAbsorbW  
    Should Be Equal As Numbers    ${value1}    ${15}

Ieee2030.5-OfflineBehaviour-OpModFixedPFInjectW-ContinueWithScheduledControls-DefaultControlPresent
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModFixedPFInjectW  
    Should Be Equal As Numbers    ${value1}    ${15}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_opModFixedVar
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModFixedVar  
    Should Be Equal As Numbers    ${value1}    ${1111}
    
Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_opModFreqDroop
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModFreqDroop  
    Should Be Equal As Numbers    ${value1}    ${15}

Ieee2030.5-OfflineBehaviour-OpModMaxLimW-ContinueWithScheduledControls-DefaultControlPresent
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModMaxLimW  
    Should Be Equal As Numbers    ${value1}    ${1111}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_opModTargetVar
    [tags]         protocol_ieee20305sx        
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModTargetVar  
    Should Be Equal As Numbers    ${value1}    ${1111}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_OpModWattPF
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModWattPF  
    Should Be Equal As Numbers    ${value1}    ${10}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_OpModVoltWatt
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModVoltWatt  
    Should Be Equal As Numbers    ${value1}    ${300}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_OpModVoltVar
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModVoltVar  
    Should Be Equal As Numbers    ${value1}    ${4}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_OpModLVRTMustTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModLVRTMustTrip  
    Should Be Equal As Numbers    ${value1}    ${400}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_OpModLVRTMomentaryCessation
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModLVRTMomentaryCessation  
    Should Be Equal As Numbers    ${value1}    ${5}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_OpModLVRTMayTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModLVRTMayTrip  
    Should Be Equal As Numbers    ${value1}    ${500}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_OpModLFRTMayTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModLFRTMayTrip  
    Should Be Equal As Numbers    ${value1}    ${600}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_OpModLFRTMustTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModLFRTMustTrip  
    Should Be Equal As Numbers    ${value1}    ${6}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_OpModHVRTMustTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModHVRTMustTrip  
    Should Be Equal As Numbers    ${value1}    ${7}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_OpModHVRTMomentaryCessation
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModHVRTMomentaryCessation  
    Should Be Equal As Numbers    ${value1}    ${700}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_OpModHVRTMayTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModHVRTMayTrip  
    Should Be Equal As Numbers    ${value1}    ${800}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_OpModHFRTMustTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModHFRTMustTrip  
    Should Be Equal As Numbers    ${value1}    ${800}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_OpModHFRTMayTrip
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModHFRTMayTrip  
    Should Be Equal As Numbers    ${value1}    ${9}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_OpModFreqWatt
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModFreqWatt  
    Should Be Equal As Numbers    ${value1}    ${900}

Ieee2030.5-OfflineBehaviour-ContinueWithScheduledControl-DefaultControlPresent_OpModWattVar
    [tags]         protocol_ieee20305sx      
    ${value1}=    Get Second Value for Tag      ${defschedValues}    OpModWattVar  
    Should Be Equal As Numbers    ${value1}    ${1000}

Ieee2030.5-OfflineDetectionResource-Time-TimelinkAbsentinDcap
    [Documentation]    = Timelink is absent in 2030 server and offline triggered due to this. Opmod for testing is opmodFixedW. This testcase execution results depend on bug KIOE-647 fix
    [tags]         protocol_ieee20305sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_NoTimeLink} 

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    Close all connections
    
    ${currtime}=    get current time from server

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl1}    ${currtime}    ${0}     ${3600}
    Set 2030.5 Ip And Broker Ip In Configuration File     ${config_2030_offline_Time_FD}
    ${offline_def_ctrl_values}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${0}
    Set test Variable    ${offline_def_ctrl_values} 
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapperOffline.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Length should be      ${offline_def_ctrl_values}    ${10}
    Log    ${offline_def_ctrl_values}
    
    ${responsedict}=    get command response and creationtime from 2030 server
    Dictionary Should Not Contain Key    ${responsedict}    ${response_code}

    ${value2}=    Get first value from custom template msg List      ${offline_def_ctrl_values}     OpModFixedW
    Should Be Equal As Numbers    ${value2}    ${3100}    #the def value from server

Iee2030-Mqtt-DfeaultControlTriggerWIthCancelledAndExpiredControlInServer
    [Documentation]        verify the default value is sending and no dosables are sentout dur to cancleleld conytrol is there
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol2} 
    ...    AND    Configure 2030.5 server     ${db_srv_ScheduleControl1_canceled_exp}

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    Close all connections

    Set 2030.5 Ip And Broker Ip In Configuration File      ${config_fixedw_time}
    ${recvdMsg1}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${0}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapperOffline.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg1}    ${1}
    Log     ${recvdMsg1}
    ${value}=    Get first value from custom template msg List      ${recvdMsg1}     OpModFixedW
    ${Ena}=    Get first value from custom template msg List      ${recvdMsg1}     OpModFixedWEna
    should be equal     ${value}      ${31}
    should be equal     ${Ena}      ${1}
    