*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../IEEE2030.5/Resource.robot
Resource                Resource.robot
Resource                ../../GlobalResources/ScheduleTransferResource.robot
Resource                ../../GlobalResources/ModbusSimulatorResource.robot
Resource                ../../GlobalResources/PortForwarder.robot

Library                 ../../../Libs/Utils/iputils.py
Library                 MQTTLibrary
Library                 BuiltIn
Library                 Collections
Library                 DateTime
Library                 String
Library                 ../../../Libs/Custom_Requests.py
Library 	            JSONLibrary
Library             XML    use_lxml=True



Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Setup 2030.5 server
...    AND    Setup And Run Mosquitto    secure=${0}
...    AND    Transfer Modbus-scheduleTransfer simulator file to external device
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running

Suite Teardown    Run Keywords     Close all connections

*** Variables ***

${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}

#randomized start for successive controls
${config_Aplimit_randomize}                                                          ${scheduleTransferFilesDir}/config_ActivePowerLimit_Randomize.xml
${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}                           ${scheduleTransferDbDir}/2030_5_APLimit_successiveCtrls_randomize.xml
${db_srv_ScheduleControl_positiveRandomizeStart}                                     ${scheduleTransferDbDir}/2030_5_scheduleCtrl_APLimit_positiveRandomizeStart.xml
${db_srv_ScheduleControl_zeroRandomizeStart}                                         ${scheduleTransferDbDir}/2030_5_scheduleCtrl_APLimit_zeroRandomizeStart.xml
${db_srv_ScheduleControl_negativeRandomizeStart}                                     ${scheduleTransferDbDir}/2030_5_scheduleCtrl_APLimit_negativeRandomizeStart.xml
${db_srv_ScheduleControl_positiveRandomizeStart_2}                                   ${scheduleTransferDbDir}/2030_5_scheduleCtrl_APLimit_positiveRandomizeStart_2.xml
${db_srv_ScheduleControl_negativeRandomizeStart_2}                                   ${scheduleTransferDbDir}/2030_5_scheduleCtrl_APLimit_negativeRandomizeStart_2.xml

${config_ApSet_randomize}                                                            ${scheduleTransferFilesDir}/config_ActivePowerSet_randomize.xml
${db_srv_randomize_OpModTargetW}                                                     ${scheduleTransferDbDir}/2030_5_APSet_successiveCtrls_randomize.xml
${db_srv_APSet_ScheduleControl_positiveRandomizeStart}                               ${scheduleTransferDbDir}/2030_5_scheduleCtrl_APSet_positiveRandomizeStart.xml
${db_srv_APSet_ScheduleControl_zeroRandomizeStart}                                   ${scheduleTransferDbDir}/2030_5_scheduleCtrl_APSet_zeroRandomizeStart.xml
${db_srv_APSet_ScheduleControl_negativeRandomizeStart}                               ${scheduleTransferDbDir}/2030_5_scheduleCtrl_APSet_negativeRandomizeStart.xml
${db_srv_APSet_ScheduleControl_positiveRandomizeStart_2}                             ${scheduleTransferDbDir}/2030_5_scheduleCtrl_APSet_positiveRandomizeStart_2.xml
${db_srv_APSet_ScheduleControl_negativeRandomizeStart_2}                             ${scheduleTransferDbDir}/2030_5_scheduleCtrl_APSet_negativeRandomizeStart_2.xml

*** Keywords ***
subscribe to mqtt topics
   ${Schedule_list}=    MQTTLibrary.Subscribe    topic=/1/v1/models/29346/instances/0  qos=${0}  timeout=${0}    limit=${0}
   ${default_list}=    MQTTLibrary.Subscribe     topic=/1/v1/models/29346/instances/1  qos=${0}  timeout=${0}    limit=${0}
   ${active_list}=    MQTTLibrary.Subscribe      topic=/1/v1/models/29346/instances/2  qos=${0}  timeout=${0}    limit=${0}
   set test variable      ${Schedule_list}
   set test variable      ${default_list}
   set test variable      ${active_list}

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

subscribe to multiple mqtt topics
    ${Schedule_list_1}=    MQTTLibrary.Subscribe    topic=/1/v1/models/29346/instances/0  qos=${0}  timeout=${0}    limit=${1}
    ${default_list_1}=    MQTTLibrary.Subscribe     topic=/1/v1/models/29346/instances/1  qos=${0}  timeout=${0}    limit=${1}
    ${active_list_1}=    MQTTLibrary.Subscribe      topic=/1/v1/models/29346/instances/2  qos=${0}  timeout=${0}    limit=${1}

    ${Schedule_list_2}=    MQTTLibrary.Subscribe    topic=/1/v1/models/29346/instances/3  qos=${0}  timeout=${0}    limit=${1}
    ${default_list_2}=    MQTTLibrary.Subscribe     topic=/1/v1/models/29346/instances/4  qos=${0}  timeout=${0}    limit=${1}
    ${active_list_2}=    MQTTLibrary.Subscribe      topic=/1/v1/models/29346/instances/5  qos=${0}  timeout=${0}    limit=${1}

    set test variable      ${Schedule_list_1}
    set test variable      ${default_list_1}
    set test variable      ${active_list_1}
    set test variable      ${Schedule_list_2}
    set test variable      ${default_list_2}
    set test variable      ${active_list_2}

****Test Cases****

ST_Ieee2030.5-APLimit-SuccessiveControls-RandomizeStart-FirstControlPositive-SecondControlZero
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${def_opmodmaxlimwabsorb}=        Set Variable     ${5000}
   ${def_opmodmaxlimwinject}=        Set Variable     ${6000}
   ${scheduled_opmodmaxlimwabsorb_1}=        Set Variable     ${2000}
   ${scheduled_opmodmaxlimwinject_1}=        Set Variable     ${3000}
   ${scheduled_opmodmaxlimwabsorb_2}=        Set Variable     ${2200}
   ${scheduled_opmodmaxlimwinject_2}=        Set Variable     ${3300}
    
   #setup consecutive schedule controls
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_positiveRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${server_ctrl1_start}    ${controlstarttime}
   Log    ${server_ctrl1_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_zeroRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${server_ctrl2_start}    ${controlstarttime}
   Log    ${server_ctrl2_start}

   Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_randomize}    Node_2
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   #verifying whether default control was written in default register set
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}
   #check if schedule control is added in the schedule register set
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1   96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 0

   #First control started
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_positiveRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2  #checking the response (started) of first control

   ${commandresponse}=     get command response and creationtime from 2030 server
   ${clientcommandstartupperlimit}=     Evaluate    ${server_ctrl1_start}+${20}
   ${control1_actualStart}=    Get From Dictionary    ${schedulerespdict}    2   #real start time considering the randomized start
   #verifying if the first control's start time falls within the configured and randomized start time range.
   Should Be True     ${control1_actualStart} >= ${server_ctrl1_start} and ${control1_actualStart} <= ${clientcommandstartupperlimit}

   ${cumulative_endtime_1}=    Evaluate    ${control1_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${3}      #second control started
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    3    #checking the response (ended) of first control
   ${control1_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at which first control ended
   Find Difference And Check Result in Range   ${control1_actualStart}     ${control1_actualEnd}     ${29}   ${31}    # the ctrl duration may increment or decrement by 1 sec after rounding off. 

   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_zeroRandomizeStart}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received -response check
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   #ideally the end time of first ctrl and start time of second ctrl coincides but after rounding off, there can be a difference of 1 sec.
   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control1_actualEnd}     ${-1}   ${1}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${4}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

ST_Ieee2030.5-APLimit-SuccessiveControls-RandomizeStart-FirstControlNegative-SecondControlZero
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${def_opmodmaxlimwabsorb}=        Set Variable     ${5000}
   ${def_opmodmaxlimwinject}=        Set Variable     ${6000}
   ${scheduled_opmodmaxlimwabsorb_1}=        Set Variable     ${2000}
   ${scheduled_opmodmaxlimwinject_1}=        Set Variable     ${3000}
   ${scheduled_opmodmaxlimwabsorb_2}=        Set Variable     ${2200}
   ${scheduled_opmodmaxlimwinject_2}=        Set Variable     ${3300}

   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_negativeRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${server_ctrl1_start}    ${controlstarttime}
   Log    ${server_ctrl1_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_zeroRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${server_ctrl2_start}    ${controlstarttime}
   Log    ${server_ctrl2_start}

   Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_randomize}    Node_2
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}
   #check if schedule added    before control start
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1   96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_negativeRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${commandresponse}=     get command response and creationtime from 2030 server
   ${clientcommandstartlowerlimit}=     Evaluate    ${server_ctrl1_start}-${20}
   ${control1_actualStart}=    Get From Dictionary    ${commandresponse}    2
   Should Be True     ${control1_actualStart} >= ${clientcommandstartlowerlimit} and ${control1_actualStart} <= ${server_ctrl1_start}

   ${cumulative_endtime_1}=    Evaluate    ${control1_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${3}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    3    # End of the first control
   ${control1_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at which first control ended
   Find Difference And Check Result in Range   ${control1_actualStart}     ${control1_actualEnd}     ${29}   ${31}    # verifying if the ctrl duration is correct 

   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_zeroRandomizeStart}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control1_actualEnd}     ${-1}   ${1}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${4}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

ST_Ieee2030.5-APLimit-SuccessiveControls-RandomizeStart-FirstControlZero-SecondControlPositive
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${def_opmodmaxlimwabsorb}=        Set Variable     ${5000}
   ${def_opmodmaxlimwinject}=        Set Variable     ${6000}
   ${scheduled_opmodmaxlimwabsorb_1}=        Set Variable     ${2200}
   ${scheduled_opmodmaxlimwinject_1}=        Set Variable     ${3300}
   ${scheduled_opmodmaxlimwabsorb_2}=        Set Variable     ${2000}
   ${scheduled_opmodmaxlimwinject_2}=        Set Variable     ${3000}
    
   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_zeroRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${server_ctrl1_start}    ${controlstarttime}
   Log    ${server_ctrl1_start}
   ${server_ctrl1_start}=   Convert To String    ${server_ctrl1_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_positiveRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${server_ctrl2_start}    ${controlstarttime}
   Log    ${server_ctrl2_start}
   ${server_ctrl2_start}=   Convert To String    ${server_ctrl2_start}

   Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_randomize}    Node_2
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}

   #check if schedule added    before control start
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1   96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]     96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_zeroRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${control1_actualStart}=    Get From Dictionary    ${schedulerespdict}    2
   Find Difference And Check Result in Range   ${control1_actualStart}     ${server_ctrl1_start}     ${-1}   ${1}
   ${cumulative_endtime_1}=    Evaluate    ${control1_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_zeroRandomizeStart}    mRID
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${3}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    3    # End of the first control
   ${control1_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at which first control ended
   Find Difference And Check Result in Range   ${control1_actualStart}     ${control1_actualEnd}     ${29}   ${31}    # verifying if the ctrl duration is correct 

   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_positiveRandomizeStart}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl2_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control1_actualEnd}     ${-1}   ${1}
   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${server_ctrl2_start}     ${-1}   ${1}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl2_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${4}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

ST_Ieee2030.5-APLimit-SuccessiveControls-RandomizeStart-FirstControlZero-SecondControlNegative
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${def_opmodmaxlimwabsorb}=        Set Variable     ${5000}
   ${def_opmodmaxlimwinject}=        Set Variable     ${6000}
   ${scheduled_opmodmaxlimwabsorb_1}=        Set Variable     ${2200}
   ${scheduled_opmodmaxlimwinject_1}=        Set Variable     ${3300}
   ${scheduled_opmodmaxlimwabsorb_2}=        Set Variable     ${2000}
   ${scheduled_opmodmaxlimwinject_2}=        Set Variable     ${3000}
    
   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_zeroRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${server_ctrl1_start}    ${controlstarttime}
   Log    ${server_ctrl1_start}
   ${server_ctrl1_start}=   Convert To String    ${server_ctrl1_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_negativeRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${server_ctrl2_start}    ${controlstarttime}
   Log    ${server_ctrl2_start}
   ${server_ctrl2_start}=   Convert To String    ${server_ctrl2_start}

   Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_randomize}    Node_2
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}
   #check if schedule added    before control start
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1   96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 0

   #checking active set resgisters for control writes
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_zeroRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${control1_actualStart}=    Get From Dictionary    ${schedulerespdict}    2
   Find Difference And Check Result in Range   ${control1_actualStart}     ${server_ctrl1_start}     ${-1}   ${1}
   ${cumulative_endtime_1}=    Evaluate    ${control1_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_zeroRandomizeStart}    mRID
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${3}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    3    # End of the first control
   ${control1_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at which first control ended
   Find Difference And Check Result in Range   ${control1_actualStart}     ${control1_actualEnd}     ${29}   ${31}    # verifying if the ctrl duration is correct 

   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_negativeRandomizeStart}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control1_actualEnd}     ${-1}   ${1}
   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${server_ctrl2_start}     ${-1}   ${1}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${4}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

ST_Ieee2030.5-APLimit-ThreeSuccessiveControls-RandomizeStart-Positive-Zero-Negative
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${def_opmodmaxlimwabsorb}=        Set Variable     ${5000}
   ${def_opmodmaxlimwinject}=        Set Variable     ${6000}
   ${scheduled_opmodmaxlimwabsorb_1}=        Set Variable     ${2000}
   ${scheduled_opmodmaxlimwinject_1}=        Set Variable     ${3000}
   ${scheduled_opmodmaxlimwabsorb_2}=        Set Variable     ${2200}
   ${scheduled_opmodmaxlimwinject_2}=        Set Variable     ${3300}
   ${scheduled_opmodmaxlimwabsorb_3}=        Set Variable     ${2000}
   ${scheduled_opmodmaxlimwinject_3}=        Set Variable     ${3000}

   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_positiveRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${server_ctrl1_start}    ${controlstarttime}
   Log    ${server_ctrl1_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_zeroRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${server_ctrl2_start}    ${controlstarttime}
   Log    ${server_ctrl2_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_negativeRandomizeStart}    ${currtime}    ${90}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_3}    ${controlstarttime}
   Log    ${controlStartTime_3}

   Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_randomize}    Node_2
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}

   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}
   
   #check if schedule added    before control start
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1   96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       96: ${scheduled_opmodmaxlimwabsorb_3}  97: ${scheduled_opmodmaxlimwinject_3}       90: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]     96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]     96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_positiveRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${commandresponse}=     get command response and creationtime from 2030 server
   ${clientcommandstartupperlimit}=     Evaluate    ${server_ctrl1_start}+${20}
   ${control1_actualStart}=    Get From Dictionary    ${schedulerespdict}    2   #real start time considering the randomized start
   Should Be True     ${control1_actualStart} >= ${server_ctrl1_start} and ${control1_actualStart} <= ${clientcommandstartupperlimit}

   ${cumulative_endtime_1}=    Evaluate    ${control1_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${3}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    3    # End of the first control
   ${control1_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at which first control ended
   Find Difference And Check Result in Range   ${control1_actualStart}     ${control1_actualEnd}     ${29}   ${31}    # verifying if the ctrl duration is correct 

   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_zeroRandomizeStart}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${control2_actualStart}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control1_actualEnd}     ${-1}   ${1}
   ${cumulative_endtime_2}=    Evaluate    ${control2_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${4}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended
   Should Contain Client Schedule Response    3    # End of the second control
   ${control2_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at second control ended
   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control2_actualEnd}     ${29}   ${31}    # verifying if the ctrl duration is correct 

   ${result}    Run Keyword And Return Status    Check for value in Modbus Registers for schedule Transfer   ${active_list}[3]     96: ${scheduled_opmodmaxlimwabsorb_3}  97: ${scheduled_opmodmaxlimwinject_3}       90: 1
   Run Keyword If  '${result}' == 'False'  Check for value in Modbus Registers for schedule Transfer   ${active_list}[3]     97: ${scheduled_opmodmaxlimwinject_3}  96: ${scheduled_opmodmaxlimwabsorb_3}       90: 1
   ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_negativeRandomizeStart}    mRID
   ${control3_res}=    get response and response time from mrid    ${mrid_3}
   #third ctrl received
   Check for the schedule control status      ${control3_res}      ${1}   
   #third ctrl started 
   Check for the schedule control status      ${control3_res}      ${2}  
   ${control3_actualStart}=       Convert To Integer   ${control3_res}[1][2]     #Time at which third control started

   Find Difference And Check Result in Range   ${control3_res}[1][2]     ${control2_actualEnd}     ${-1}   ${1}
   ${cumulative_endtime_3}=    Evaluate    ${control3_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_3}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${5}
   ${control3_res}=    get response and response time from mrid    ${mrid_3}
   Check for the schedule control status      ${control3_res}      ${3}      #third control ended

   ${result}    Run Keyword And Return Status    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1
   Run Keyword If  '${result}' == 'False'  Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    97: ${def_opmodmaxlimwinject}    96: ${def_opmodmaxlimwabsorb}    90: 1

ST_Ieee2030.5-APLimit-SuccessiveControls-RandomizeStart-BothControlsPositive
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${def_opmodmaxlimwabsorb}=        Set Variable     ${5000}
   ${def_opmodmaxlimwinject}=        Set Variable     ${6000}
   ${scheduled_opmodmaxlimwabsorb_1}=        Set Variable     ${2000}
   ${scheduled_opmodmaxlimwinject_1}=        Set Variable     ${3000}
   ${scheduled_opmodmaxlimwabsorb_2}=        Set Variable     ${4000}
   ${scheduled_opmodmaxlimwinject_2}=        Set Variable     ${5000}
    
   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_positiveRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${server_ctrl1_start}    ${controlstarttime}
   Log    ${server_ctrl1_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_positiveRandomizeStart_2}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${server_ctrl2_start}    ${controlstarttime}
   Log    ${server_ctrl2_start}

   Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_randomize}    Node_2
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}
   #check if schedule added    before control start
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1   96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_positiveRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${commandresponse}=     get command response and creationtime from 2030 server
   ${clientcommandstartupperlimit}=     Evaluate    ${server_ctrl1_start}+${20}
   ${control1_actualStart}=    Get From Dictionary    ${schedulerespdict}    2   #real start time considering the randomized start
   Should Be True     ${control1_actualStart} >= ${server_ctrl1_start} and ${control1_actualStart} <= ${clientcommandstartupperlimit}

   ${cumulative_endtime_1}=    Evaluate    ${control1_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${3}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    3    # End of the first control
   ${control1_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at which first control ended
   Find Difference And Check Result in Range   ${control1_actualStart}     ${control1_actualEnd}     ${29}   ${31}    # verifying if the ctrl duration is correct 

   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_positiveRandomizeStart_2}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control1_actualEnd}     ${-1}   ${1}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${4}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

ST_Ieee2030.5-APLimit-SuccessiveControls-RandomizeStart-BothControlsNegative
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${def_opmodmaxlimwabsorb}=        Set Variable     ${5000}
   ${def_opmodmaxlimwinject}=        Set Variable     ${6000}
   ${scheduled_opmodmaxlimwabsorb_1}=        Set Variable     ${2000}
   ${scheduled_opmodmaxlimwinject_1}=        Set Variable     ${3000}
   ${scheduled_opmodmaxlimwabsorb_2}=        Set Variable     ${4000}
   ${scheduled_opmodmaxlimwinject_2}=        Set Variable     ${5000}
   
   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_negativeRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${server_ctrl1_start}    ${controlstarttime}
   Log    ${server_ctrl1_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_negativeRandomizeStart_2}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${server_ctrl2_start}    ${controlstarttime}
   Log    ${server_ctrl2_start}

   Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_randomize}    Node_2
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}
   #check if schedule added    before control start
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1   96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_negativeRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${commandresponse}=     get command response and creationtime from 2030 server
   ${clientcommandstartlowerlimit}=     Evaluate    ${server_ctrl1_start}-${20}
   ${control1_actualStart}=    Get From Dictionary    ${commandresponse}    2
   Should Be True     ${control1_actualStart} >= ${clientcommandstartlowerlimit} and ${control1_actualStart} <= ${server_ctrl1_start}

   ${cumulative_endtime_1}=    Evaluate    ${control1_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${3}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    3    # End of the first control
   ${control1_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at which first control ended
   Find Difference And Check Result in Range   ${control1_actualStart}     ${control1_actualEnd}     ${29}   ${31}    # verifying if the ctrl duration is correct 

   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_negativeRandomizeStart_2}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control1_actualEnd}     ${-1}   ${1}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${4}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

ST_Ieee2030.5-APSet-SuccessiveControls-RandomizeStart-FirstControlPositive-SecondControlZero
   [Documentation]    = AT-GPC-2030.5-1 = 
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModTargetW}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${def_opmodtargetw}=        Set Variable     ${3500}
   ${scheduled_opmodtargetw_1}=        Set Variable     ${2000}
   ${scheduled_opmodtargetw_2}=        Set Variable     ${2500}
    
   #setup consecutive schedule controls
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_APSet_ScheduleControl_positiveRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${server_ctrl1_start}    ${controlstarttime}
   Log    ${server_ctrl1_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_APSet_ScheduleControl_zeroRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${server_ctrl2_start}    ${controlstarttime}
   Log    ${server_ctrl2_start}

   Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_randomize}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    105: ${def_opmodtargetw}
   #check if schedule is added    before control start
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   105: ${scheduled_opmodtargetw_1}  100: 1   105: ${scheduled_opmodtargetw_2}  100: 0

   #On first control start
   Wait Until Keyword Succeeds   25x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    105: ${def_opmodtargetw}    100: 1
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     105: ${scheduled_opmodtargetw_1}  100: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_APSet_ScheduleControl_positiveRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${commandresponse}=     get command response and creationtime from 2030 server
   ${clientcommandstartupperlimit}=     Evaluate    ${server_ctrl1_start}+${20}
   ${control1_actualStart}=    Get From Dictionary    ${schedulerespdict}    2   #real start time considering the randomized start
   Should Be True     ${control1_actualStart} >= ${server_ctrl1_start} and ${control1_actualStart} <= ${clientcommandstartupperlimit}

   ${cumulative_endtime_1}=    Evaluate    ${control1_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${3}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    3    # End of the first control
   ${control1_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at which first control ended
   Find Difference And Check Result in Range   ${control1_actualStart}     ${control1_actualEnd}     ${29}   ${31}    # verifying if the ctrl duration is correct 

   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     105: ${scheduled_opmodtargetw_2}  100: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_APSet_ScheduleControl_zeroRandomizeStart}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control1_actualEnd}     ${-1}   ${1}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${4}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    105: ${def_opmodtargetw}    100: 1

ST_Ieee2030.5-APSet-SuccessiveControls-RandomizeStart-FirstControlNegative-SecondControlZero
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModTargetW}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${def_opmodtargetw}=        Set Variable     ${3500}
   ${scheduled_opmodtargetw_1}=        Set Variable     ${4000}
   ${scheduled_opmodtargetw_2}=        Set Variable     ${2500}

   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_APSet_ScheduleControl_negativeRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${server_ctrl1_start}    ${controlstarttime}
   Log    ${server_ctrl1_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_APSet_ScheduleControl_zeroRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${server_ctrl2_start}    ${controlstarttime}
   Log    ${server_ctrl2_start}

   Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_randomize}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    105: ${def_opmodtargetw}
   #check if schedule added    before control start
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   105: ${scheduled_opmodtargetw_1}  100: 1   105: ${scheduled_opmodtargetw_2}  100: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    105: ${def_opmodtargetw}    100: 1
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    105: ${scheduled_opmodtargetw_1}  100: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_APSet_ScheduleControl_negativeRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${commandresponse}=     get command response and creationtime from 2030 server
   ${clientcommandstartlowerlimit}=     Evaluate    ${server_ctrl1_start}-${20}
   ${control1_actualStart}=    Get From Dictionary    ${commandresponse}    2
   Should Be True     ${control1_actualStart} >= ${clientcommandstartlowerlimit} and ${control1_actualStart} <= ${server_ctrl1_start}

   ${cumulative_endtime_1}=    Evaluate    ${control1_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${3}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    3    # End of the first control
   ${control1_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at which first control ended
   Find Difference And Check Result in Range   ${control1_actualStart}     ${control1_actualEnd}     ${29}   ${31}    # verifying if the ctrl duration is correct 

   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     105: ${scheduled_opmodtargetw_2}  100: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_APSet_ScheduleControl_zeroRandomizeStart}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control1_actualEnd}     ${-1}   ${1}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${4}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    105: ${def_opmodtargetw}    100: 1

ST_Ieee2030.5-APSet-SuccessiveControls-RandomizeStart-BothControlsPositive
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModTargetW}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${def_opmodtargetw}=        Set Variable     ${3500}
   ${scheduled_opmodtargetw_1}=        Set Variable     ${2000}
   ${scheduled_opmodtargetw_2}=        Set Variable     ${4000}
    
   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_APSet_ScheduleControl_positiveRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${server_ctrl1_start}    ${controlstarttime}
   Log    ${server_ctrl1_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_APSet_ScheduleControl_positiveRandomizeStart_2}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${server_ctrl2_start}    ${controlstarttime}
   Log    ${server_ctrl2_start}

   Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_randomize}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    105: ${def_opmodtargetw}
   #check if schedule added    before control start
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   105: ${scheduled_opmodtargetw_1}  100: 1   105: ${scheduled_opmodtargetw_2}  100: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    105: ${def_opmodtargetw}    100: 1
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    105: ${scheduled_opmodtargetw_1}  100: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_APSet_ScheduleControl_positiveRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${commandresponse}=     get command response and creationtime from 2030 server
   ${clientcommandstartupperlimit}=     Evaluate    ${server_ctrl1_start}+${20}
   ${control1_actualStart}=    Get From Dictionary    ${schedulerespdict}    2   #real start time considering the randomized start
   Should Be True     ${control1_actualStart} >= ${server_ctrl1_start} and ${control1_actualStart} <= ${clientcommandstartupperlimit}

   ${cumulative_endtime_1}=    Evaluate    ${control1_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${3}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    3    # End of the first control
   ${control1_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at which first control ended
   Find Difference And Check Result in Range   ${control1_actualStart}     ${control1_actualEnd}     ${29}   ${31}    # verifying if the ctrl duration is correct 

   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     105: ${scheduled_opmodtargetw_2}  100: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_APSet_ScheduleControl_positiveRandomizeStart_2}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control1_actualEnd}     ${-1}   ${1}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${4}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    105: ${def_opmodtargetw}    100: 1

ST_Ieee2030.5-APSet-SuccessiveControls-RandomizeStart-BothControlsNegative
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModTargetW}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${def_opmodtargetw}=        Set Variable     ${3500}
   ${scheduled_opmodtargetw_1}=        Set Variable     ${4000}
   ${scheduled_opmodtargetw_2}=        Set Variable     ${5500}
   
   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_APSet_ScheduleControl_negativeRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${server_ctrl1_start}    ${controlstarttime}
   Log    ${server_ctrl1_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_APSet_ScheduleControl_negativeRandomizeStart_2}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${server_ctrl2_start}    ${controlstarttime}
   Log    ${server_ctrl2_start}

   Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_randomize}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    105: ${def_opmodtargetw}
   #check if schedule added    before control start
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   105: ${scheduled_opmodtargetw_1}  100: 1   105: ${scheduled_opmodtargetw_2}  100: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    105: ${def_opmodtargetw}    100: 1
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    105: ${scheduled_opmodtargetw_1}  100: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_APSet_ScheduleControl_negativeRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${commandresponse}=     get command response and creationtime from 2030 server
   ${clientcommandstartlowerlimit}=     Evaluate    ${server_ctrl1_start}-${20}
   ${control1_actualStart}=    Get From Dictionary    ${commandresponse}    2
   Should Be True     ${control1_actualStart} >= ${clientcommandstartlowerlimit} and ${control1_actualStart} <= ${server_ctrl1_start}

   ${cumulative_endtime_1}=    Evaluate    ${control1_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${3}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    3    # End of the first control
   ${control1_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at which first control ended
   Find Difference And Check Result in Range   ${control1_actualStart}     ${control1_actualEnd}     ${29}   ${31}    # verifying if the ctrl duration is correct 

   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     105: ${scheduled_opmodtargetw_2}  100: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_APSet_ScheduleControl_negativeRandomizeStart_2}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control1_actualEnd}     ${-1}   ${1}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${4}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    105: ${def_opmodtargetw}    100: 1

ST_Ieee2030.5-APSet-SuccessiveControls-RandomizeStart-FirstControlZero-SecondControlPositive
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModTargetW}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${def_opmodtargetw}=        Set Variable     ${3500}
   ${scheduled_opmodtargetw_1}=        Set Variable     ${2500}
   ${scheduled_opmodtargetw_2}=        Set Variable     ${2000}
    
   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_APSet_ScheduleControl_zeroRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${server_ctrl1_start}    ${controlstarttime}
   Log    ${server_ctrl1_start}
   ${server_ctrl1_start}=   Convert To String    ${server_ctrl1_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_APSet_ScheduleControl_positiveRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${server_ctrl2_start}    ${controlstarttime}
   Log    ${server_ctrl2_start}
   ${server_ctrl2_start}=   Convert To String    ${server_ctrl2_start}

   Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_randomize}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    105: ${def_opmodtargetw}

   #check if schedule added    before control start
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   105: ${scheduled_opmodtargetw_1}  100: 1   105: ${scheduled_opmodtargetw_2}  100: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    105: ${def_opmodtargetw}    100: 1
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    105: ${scheduled_opmodtargetw_1}  100: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_APSet_ScheduleControl_zeroRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${control1_actualStart}=    Get From Dictionary    ${schedulerespdict}    2
   Find Difference And Check Result in Range   ${control1_actualStart}     ${server_ctrl1_start}     ${-1}   ${1}
   ${cumulative_endtime_1}=    Evaluate    ${control1_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${3}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    3    # End of the first control
   ${control1_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at which first control ended
   Find Difference And Check Result in Range   ${control1_actualStart}     ${control1_actualEnd}     ${29}   ${31}    # verifying if the ctrl duration is correct 

   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     105: ${scheduled_opmodtargetw_2}  100: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_APSet_ScheduleControl_positiveRandomizeStart}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control1_actualEnd}     ${-1}   ${1}
   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${server_ctrl2_start}     ${-1}   ${1}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${4}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    105: ${def_opmodtargetw}    100: 1

ST_Ieee2030.5-APSet-SuccessiveControls-RandomizeStart-FirstControlZero-SecondControlNegative
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModTargetW}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${def_opmodtargetw}=        Set Variable     ${3500}
   ${scheduled_opmodtargetw_1}=        Set Variable     ${2500}
   ${scheduled_opmodtargetw_2}=        Set Variable     ${4000}
    
   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_APSet_ScheduleControl_zeroRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${server_ctrl1_start}    ${controlstarttime}
   Log    ${server_ctrl1_start}
   ${server_ctrl1_start}=   Convert To String    ${server_ctrl1_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_APSet_ScheduleControl_negativeRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${server_ctrl2_start}    ${controlstarttime}
   Log    ${server_ctrl2_start}
   ${server_ctrl2_start}=   Convert To String    ${server_ctrl2_start}

   Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_randomize}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    105: ${def_opmodtargetw}
   #check if schedule added    before control start
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   105: ${scheduled_opmodtargetw_1}  100: 1   105: ${scheduled_opmodtargetw_2}  100: 0

   #checking active set resgisters for control writes
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    105: ${def_opmodtargetw}    100: 1
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    105: ${scheduled_opmodtargetw_1}  100: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_APSet_ScheduleControl_zeroRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${control1_actualStart}=    Get From Dictionary    ${schedulerespdict}    2
   Find Difference And Check Result in Range   ${control1_actualStart}     ${server_ctrl1_start}     ${-1}   ${1}
   ${cumulative_endtime_1}=    Evaluate    ${control1_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${3}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    3    # End of the first control
   ${control1_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at which first control ended
   Find Difference And Check Result in Range   ${control1_actualStart}     ${control1_actualEnd}     ${29}   ${31}    # verifying if the ctrl duration is correct 

   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     105: ${scheduled_opmodtargetw_2}  100: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_APSet_ScheduleControl_negativeRandomizeStart}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control1_actualEnd}     ${-1}   ${1}
   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${server_ctrl2_start}     ${-1}   ${1}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${4}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    105: ${def_opmodtargetw}    100: 1

ST_Ieee2030.5-APSet-ThreeSuccessiveControls-RandomizeStart-Positive-Zero-Negative
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModTargetW}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${def_opmodtargetw}=        Set Variable     ${3500}
   ${scheduled_opmodtargetw_1}=        Set Variable     ${2000}
   ${scheduled_opmodtargetw_2}=        Set Variable     ${2500}
   ${scheduled_opmodtargetw_3}=        Set Variable     ${4000}

   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_APSet_ScheduleControl_positiveRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${server_ctrl1_start}    ${controlstarttime}
   Log    ${server_ctrl1_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_APSet_ScheduleControl_zeroRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${server_ctrl2_start}    ${controlstarttime}
   Log    ${server_ctrl2_start}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_APSet_ScheduleControl_negativeRandomizeStart}    ${currtime}    ${90}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_3}    ${controlstarttime}
   Log    ${controlStartTime_3}

   Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_randomize}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}

   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    105: ${def_opmodtargetw}
   
   #check if schedule added    before control start
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   105: ${scheduled_opmodtargetw_1}  100: 1   105: ${scheduled_opmodtargetw_2}  105: ${scheduled_opmodtargetw_3}  100: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    105: ${def_opmodtargetw}    100: 1
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    105: ${scheduled_opmodtargetw_1}  100: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_APSet_ScheduleControl_positiveRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${commandresponse}=     get command response and creationtime from 2030 server
   ${clientcommandstartupperlimit}=     Evaluate    ${server_ctrl1_start}+${20}
   ${control1_actualStart}=    Get From Dictionary    ${schedulerespdict}    2   #real start time considering the randomized start
   Should Be True     ${control1_actualStart} >= ${server_ctrl1_start} and ${control1_actualStart} <= ${clientcommandstartupperlimit}

   ${cumulative_endtime_1}=    Evaluate    ${control1_actualStart}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${3}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    3    # End of the first control
   ${control1_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at which first control ended
   Find Difference And Check Result in Range   ${control1_actualStart}     ${control1_actualEnd}     ${29}   ${31}    # verifying if the ctrl duration is correct 

   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     105: ${scheduled_opmodtargetw_2}  100: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_APSet_ScheduleControl_zeroRandomizeStart}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control1_actualEnd}     ${-1}   ${1}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${4}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended
   Should Contain Client Schedule Response    3    # End of the second control
   ${control2_actualEnd}=    Get From Dictionary    ${schedulerespdict}    3    # The time at which second control ended
   Find Difference And Check Result in Range   ${control2_res}[1][2]     ${control2_actualEnd}     ${29}   ${31}    # verifying if the ctrl duration is correct 

   Check for value in Modbus Registers for schedule Transfer   ${active_list}[3]     105: ${scheduled_opmodtargetw_3}  100: 1
   ${mrid_3}=       get Tag Value In Config    ${db_srv_APSet_ScheduleControl_negativeRandomizeStart}    mRID
   ${control3_res}=    get response and response time from mrid    ${mrid_3}
   #third ctrl received
   Check for the schedule control status      ${control3_res}      ${1}   
   #third ctrl started 
   Should Contain Client Schedule Response    2  
   ${ctrl_start_time}=    Get From Dictionary    ${schedulerespdict}    2     #Time at which third control started

   Find Difference And Check Result in Range   ${ctrl_start_time}     ${control2_actualEnd}     ${-1}   ${1}
   ${cumulative_endtime_3}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_3}
   Wait Until Keyword Succeeds   3x   1s  Length should be      ${active_list}     ${5}
   ${control3_res}=    get response and response time from mrid    ${mrid_3}
   Check for the schedule control status      ${control3_res}      ${3}      #third control ended

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    105: ${def_opmodtargetw}    100: 1
