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

#sct configuration
${config_Aplimit_CD_opmodtargetw_opmodfixedw}                      ${scheduleTransferFilesDir}/config_modbus_2030_Activepowerlimit_CD_OpmodtargetW_OpmodfixedW.xml
${config_Aplimit_CD_opmodfixedw_opmodtargetw}                      ${scheduleTransferFilesDir}/config_modbus_2030_Activepowerlimit_CD_OpmodfixedW_OpmodtargetW.xml
${config_Aplimit_CD_LimPctWAbsorb_LimW}                            ${scheduleTransferFilesDir}/config_APLimit_CD_opModMaxLimPctWAbsorb_opModMaxLimW.xml
${config_Aplimit_CD_LimPctWAbsorb_LimW_FDEna}                      ${scheduleTransferFilesDir}/config_APLimit_CD_opModMaxLimPctWAbsorb_opModMaxLimW_FDEna.xml
${config_Aplimit_CD_LimPctWAbsorb_LimW_FDEna_OfflineTimeRes}       ${scheduleTransferFilesDir}/config_APLimit_CD_opModMaxLimPctWAbsorb_opModMaxLimW_FDEna_Time.xml
${config_Aplimit_CD_LimPctWAbsorb_LimW_FDDis_OfflineTimeRes}       ${scheduleTransferFilesDir}/config_APLimit_CD_opModMaxLimPctWAbsorb_opModMaxLimW_FDDis_Time.xml

${config_Aplimit_CD_LimWAbsorb_LimWInject}                         ${scheduleTransferFilesDir}/config_APLimit_CD_opModMaxLimWAbsorb_opModMaxLimWInject.xml

${config_blank}                                                    ${scheduleTransferFilesDir}/config_blank.xml
${config_Aplimit_CD_opmodtargetw_opmodfixedw_FDEna}                ${scheduleTransferFilesDir}/config_modbus_2030_Activepowerlimit_CD_OpmodtargetW_OpmodfixedW_FDEna.xml
${config_Aplimit_CD_opmodtargetw_opmodfixedw_FDEnaTimeOffline}     ${scheduleTransferFilesDir}/config_modbus_2030_Activepowerlimit_CD_OpmodtargetW_OpmodfixedW_FDEna_TimeOfflineRes.xml
${config_Aplimit_CD_opmodtargetw_opmodfixedw_FDDisTimeOffline}     ${scheduleTransferFilesDir}/config_modbus_2030_Activepowerlimit_CD_OpmodtargetW_OpmodfixedW_FDDis_TimeOfflineRes.xml


${APLimit-CD-TargetW-FixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}                   ${FALSE}
${APLimit-CD-FixedW-TargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}                   ${FALSE}
${APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}               ${FALSE}
${APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}            ${FALSE}
${offlineTimeout}                   ${18}      #(taking offline res pollrate:10+ server offline detection timeout :5+3(nominal delay))
${onlineRecoveryOffset}             ${20}      #(10 seconds for retry)
#serverconfig
${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}                           ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg.xml
${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}                           ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos.xml
${db_srv_ScheduledControl}                                                           ${scheduleTransferDbDir}/serverConfig_directClient_WithoutDefault_PlPoll10.xml

${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}                               ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodtargetw_pos_OpmodfixedW_neg.xml
${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}                               ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodtargetw_neg_OpmodfixedW_pos.xml
${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos_dcap10}                        ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodtargetw_neg_OpmodfixedW_pos_dcap10.xml


${db_srv_DefaultCtrl_OpModMaxLimWAbsorb_pos_OpModMaxLimWInject_pos}                  ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodmaxlimwabsorb_pos_Opmodmaxlimwinject_pos.xml
${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}                              ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_LimWAbsorb_LimWInject.xml

${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos}                                     ${scheduleTransferDbDir}/serverConfig_directClient_Default_LimPctwAbsorb_pos_LimW_neg.xml
${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos_dcap10}                              ${scheduleTransferDbDir}/serverConfig_directClient_Default_LimPctwAbsorb_pos_LimW_neg_dcap10.xml
${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}                                 ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_LimPctWAbsorb_LimW.xml

#randomized start for successive controls
${config_Aplimit_randomize}                                                          ${scheduleTransferFilesDir}/config_ActivePowerLimit_Randomize.xml
${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}                           ${scheduleTransferDbDir}/2030_5_APLimit_successiveCtrls_randomize.xml
${db_srv_ScheduleControl_positiveRandomizeStart}                                     ${scheduleTransferDbDir}/2030_5_scheduleCtrl_APLimit_positiveRandomizeStart.xml
${db_srv_ScheduleControl_zeroRandomizeStart}                                         ${scheduleTransferDbDir}/2030_5_scheduleCtrl_APLimit_zeroRandomizeStart.xml
${db_srv_ScheduleControl_negativeRandomizeStart}                                     ${scheduleTransferDbDir}/2030_5_scheduleCtrl_APLimit_negativeRandomizeStart.xml
${db_srv_ScheduleControl_positiveRandomizeStart_2}                                   ${scheduleTransferDbDir}/2030_5_scheduleCtrl_APLimit_positiveRandomizeStart_2.xml
${db_srv_ScheduleControl_negativeRandomizeStart_2}                                   ${scheduleTransferDbDir}/2030_5_scheduleCtrl_APLimit_negativeRandomizeStart_2.xml

#Control Mode Scheme

#config xml
${Ieee2030_ST_TCP_APLIMit_ControlModeSchemeTimeout_0ms}                               ${scheduleTransferFilesDir}/Ieee2030_ST_TCP_APLIMit_ControlModeSchemeTimeout_0ms.xml
${Ieee2030_ST_TCP_APLIMit_ControlModeSchemeTimeout_Disable}                           ${scheduleTransferFilesDir}/Ieee2030_ST_TCP_APLIMit_ControlModeSchemeTimeout_Disable.xml
${Ieee2030_ST_TCP_APLimit_ControlModeSchemeTimeout_10s}                               ${scheduleTransferFilesDir}/Ieee2030_ST_TCP_APLimit_ControlModeSchemeTimeout_10s.xml
${Ieee2030_ST_TCP_APLimit_ControlModeSchemeTimeout_2mint}                             ${scheduleTransferFilesDir}/Ieee2030_ST_TCP_APLimit_ControlModeSchemeTimeout_2mint.xml
${Ieee2030_ST_TCP_APLimit_ControlModeScheme_RegisterFeedback}                         ${scheduleTransferFilesDir}/Ieee2030_ST_TCP_APLimit_ControlModeScheme_RegisterFeedback.xml

#IEEE 2030.5 control db file
${db_srv_without_default_Schedule_controls_prgmlst_poll_1sec}                          ${scheduleTransferDbDir}/serverConfig_directClient_WithoutDefault_WithoutSchedule_Controls_PlPoll_1s.xml
${db_srv_with_default_ctrl__OpModMaxLimWAbsorb_OpModMaxLimWInject}                     ${scheduleTransferDbDir}/serverConfig_directClient_WithDefault__OpModMaxLimWAbsorb_OpModMaxLimWInject.xml
${db_srv_OpModMaxLimWAbsorb_OpModMaxLimWInject_default_ctrl}                           ${scheduleTransferDbDir}/serverConfig_directClient_Default_OpModMaxLimWAbsorb_OpModMaxLimWInject.xml
${db_srv_without_default_Schedule_controls_prgmlst_poll_10sec}                         ${scheduleTransferDbDir}/serverConfig_directClient_WithoutDefault_WithoutSchedule_Controls_PlPoll_10s.xml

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

Set Control Mode Register Auto Reset
   [Arguments]    ${mode_value}
   ${post_param}    Create Dictionary    value=${mode_value}
   post    ${schedule_transfer_base_url}    /readregisterenable    params=${post_param}  

Set Schedule Transfer Register Value
   [Arguments]    ${start_address}     ${hex_value}
   &{headers}=    Create Dictionary    Content-Type=application/json
   ${json_body}=    Convert String to JSON    {"functioncode":"06","startAddress":${start_address},"hexstring":"${hex_value}"}
   post    ${schedule_transfer_base_url}    /tester/data    headers=${headers}    json_body=${json_body}    expected_RC=${422} 

Change Tag Value in Control DB file
   [Arguments]    ${srv_db_file_path}    ${tag_name}    ${tag_value}
   ${tag_value}=    Convert To String    ${tag_value}
   ${changed}    ${modified_file_path}=    Change Tag Value In Config    ${srv_db_file_path}    ${tag_name}    ${tag_value}
   Should be equal    ${changed}    ${TRUE}
   [Return]    ${modified_file_path}

****Test Cases****  
Ieee2030-ST-APLimit-CD-TargetW-FixedW-ScheduleCtrl-AddModify-DefaultCtrlAbsent
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all     
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    Node_2
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${ctrl_duration}=       Set Variable            ${20}       
   ${currtime}=    get current time from server
   ${scheduled_targetW_value}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    DERControlBase_opModTargetW_value
   ${scheduled_targetW_value}=    Evaluate    int(${scheduled_targetW_value}*${-1})
    
   ${scheduled_fixedW_value}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    DERControlBase_opModFixedW
   ${scheduled_fixedW_value}=    Evaluate    int(${scheduled_fixedW_value}*${.1})
    
   ${mrid_1}=       get Tag Value In Config    ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    
    
   Sleep    2s
   #verifying adding of a control
   Schedule controls in server db file for start time in epoc and duration    ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    ${currtime}    ${20}     ${ctrl_duration}    
   Set local Variable    ${timeinterval1}    ${controlstarttime}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: ${scheduled_targetW_value}  97: ${scheduled_fixedW_value}   90: 1    90: 0

   ${controll_1}=    get response and response time from mrid    ${mrid_1}
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
   ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
   Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
   ${calc_offset_1}=     Evaluate    ${controlstarttime}-${ctrl_rcv_time}
   Read modbus register value and check if equals     ${45014}     ${2}    ${calc_offset_1}
   verify the time offset of specific control poulated in modbus      ${samplejson}        ${1}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
   Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}



   # verifying modifying control value
   ${modified_targetW_value}=     Set Variable    -7000
   ${modified_fixedW_value}=     Set Variable    3000
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${modified_targetW_value}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${modified_fixedW_value}
   ${modified_targetW_value}=     Evaluate    int(${modified_targetW_value}*${-1})
   ${modified_fixedW_value}=     Evaluate    int(${modified_fixedW_value}*${.1})

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]   96: ${modified_targetW_value}  97: ${modified_fixedW_value}   90: 1    90: 0
  
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

   #on ctl start
   Log    Schedule Control Started
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]      96: ${modified_targetW_value}  97: ${modified_fixedW_value}   90: 1       
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}

   #on ctrl end
   Log    Schedule Control Ended
   #111 is expected ctrl value at control base  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       90: 0    #disable will be there in case of default not present and running schedule got ended
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

   #  ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   #  Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

   #  Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]


Ieee2030-ST-APLimit-CD-TargetW-FixedW-DefaultCtrl-AddModify-Null-NoScheduleCtrlPresent
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all             
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    Node_2
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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
    
   ${mrid_def_ctrl}=       Get Element Text      ${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}      ./DefaultDERControl/mRID
   ${default_targetW_value}=       Set Variable     ${4000}
   ${default_fixedW_value}=       Set Variable     ${800}
    Sleep    2s
   FOR    ${i}    IN RANGE     ${2}
      IF    ${i} == ${1}    
         Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_value      -7000
         Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModFixedW      9000
         ${default_targetW_value}=       Set Variable     ${7000}
         ${default_fixedW_value}=       Set Variable     ${900}
         ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
         Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
      END
      Wait Until Keyword Succeeds    15x    1s    Length should be      ${default_list}     ${i+1}
      Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
      Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i}]    96: ${default_targetW_value}   97: ${default_fixedW_value}
      Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i}]    96: ${default_targetW_value}    97: ${default_fixedW_value}    90: 1
   END

    #null value in control base
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_value      ${EMPTY}
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_multiplier      ${EMPTY}
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModFixedW      ${EMPTY}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${3}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[2]    
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]     90: 0    

Ieee2030-ST-APLimit-CD-TargetW-FixedW-ScheduleCtrl-ValuesWithWrongSign
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all               
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    Node_2
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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
    
   ${ctrl_duration}=       Set Variable            ${20}       
   ${currtime}=    get current time from server
   ${mrid_1}=       get Tag Value In Config    ${ db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    mRID

   Sleep    2s
   #verifying adding of a control
   Schedule controls in server db file for start time in epoc and duration     ${ db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    ${currtime}    ${20}     ${ctrl_duration}    
   Set local Variable    ${timeinterval1}    ${controlstarttime}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
   ${controll_1}=    get response and response time from mrid    ${mrid_1}
   Wait Until Keyword Succeeds   24x   1s  wait until time reaches    ${controlstarttime}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   Length should be      ${Schedule_list}     ${1}
   Length should be      ${active_list}     ${1}

Ieee2030-ST-APLimit-CD-TargetW-FixedW-DefaultCtrl-ValuesWithWrongSign
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all              
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    Node_2
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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
   Sleep    2s
   Wait Until Keyword Succeeds    12x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]


Ieee2030-ST-APLimit-CD-TargetW-FixedW-ScheduleCtrlOnActive-Canceled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all             
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    Node_2
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${ctrl_duration}=   Set Variable          ${20}
   ${def_opmodtargetw}=        Set Variable     ${4000}
   ${def_opmodfixedw}=        Set Variable     ${800}
   ${scheduled_opmodtargetw}=        Set Variable     ${1111}
   ${scheduled_opmodfixedw}=        Set Variable     ${222}
   ${mrid_1}=       get Tag Value In Config    ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    
    
   Sleep    2s
   Schedule controls in server db file for start time in epoc and duration    ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    ${currtime}    ${20}     ${ctrl_duration}    
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${2}

   #schdl ctrl start
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   #for checking  ctrl received:1
   Check for the schedule control status      ${controll_res}      ${1}
   #ctrl started:2
   Check for the schedule control status      ${controll_res}     ${2}  
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]           96: ${scheduled_opmodtargetw}  97: ${scheduled_opmodfixedw}    90: 1
   Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    2
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${3}
 
   #check schdl ctrl cancled
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[2]      96: ${def_opmodtargetw}  97: ${def_opmodfixedw}    90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   #canceled:6
   Check for the schedule control status      ${controll_res}      ${6}

   #checking negative scenario by editing a control base of canceled control
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      -1234
   Modify the Control Value On Existing Control       ${ctrl_list_name}      ${mrid_1}      opModFixedW       4321
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${3}

   Set Suite Variable      ${APLimit-CD-TargetW-FixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}

Ieee2030-ST-APLimit-CD-TargetW-FixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all        
   Log   ${APLimit-CD-TargetW-FixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}
   Run Keyword If   '${APLimit-CD-TargetW-FixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-APLCharge-opModTargetW-ScheduledCtrl-Cancelled

Ieee2030-ST-APLimit-CD-TargetW-FixedW-DefaultCtrl-ScheduleCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all 
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    Node_2
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   #check default is added in active set
   Sleep  2s
   ${def_opmodtargetw}=        Set Variable     ${4000}
   ${def_opmodfixedw}=        Set Variable     ${800}
   ${scheduled_opmodtargetw}=        Set Variable     ${1111}
   ${scheduled_opmodfixedw}=        Set Variable     ${222}
   ${mrid_1}=       get Tag Value In Config    ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    mRID

   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodtargetw}   97: ${def_opmodfixedw}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodtargetw}    97: ${def_opmodfixedw}    90: 1

   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${20}       
   Schedule controls in server db file for start time in epoc and duration    ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    ${currtime}    ${20}     ${ctrl_duration}    
   
   #check if schedule added    before control start
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]     96: ${scheduled_opmodtargetw}  97: ${scheduled_opmodfixedw}   90: 1    90: 0

   ${controll_1}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_1}      ${1}  #ctrl recvd
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
   ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
   Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
   ${calc_offset_1}=     Evaluate    ${controlstarttime}-${ctrl_rcv_time}
   Read modbus register value and check if equals     ${45014}     ${2}    ${calc_offset_1}
   verify the time offset of specific control poulated in modbus      ${samplejson}        ${1}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
   Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
 

   Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
   
   #on ctl start
   Log    Schedule Control Started
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
   ${expected_value_list}=    Create List     
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${scheduled_opmodtargetw}   97: ${scheduled_opmodfixedw}   90: 1        
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
   
   #on ctrl end
   Log    Schedule Control Ended
   #111 is expected ctrl value at control base  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]        96: ${def_opmodtargetw}   97: ${def_opmodfixedw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

Ieee2030-ST-APLimit-CD-TargetW-FixedW-ScheduleCtrlStartBeforeGpcStart
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all          
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}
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

   ${ctrl_duration}=   Set Variable          ${35}
   ${def_opmodtargetw}=        Set Variable     ${4000}
   ${def_opmodfixedw}=        Set Variable     ${800}
   ${scheduled_opmodtargetw}=        Set Variable     ${1111}
   ${scheduled_opmodfixedw}=        Set Variable     ${222}

   ${mrid_1}=       get Tag Value In Config    ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    
   
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    Node_2
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     3s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodtargetw}  97: ${scheduled_opmodfixedw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_res}[0][1]
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started

   #check scheduled set reg
   ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
   #Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
   ${control_body}=    Get From Dictionary    ${samplejson_sch}    ControlBody
   ${min_final_offset}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 5         #because modbus thread takes 5 seconds to start
   ${max_final_offset}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 4
   ${timeoffset_list_from_ctrlBody}=     Create List    ${control_body[0]['TimeOffset']}      ${control_body[1]['TimeOffset']}       ${control_body[2]['TimeOffset']}    ${control_body[3]['TimeOffset']}
   ${expected_timeoffset_list1}=     Create List    ${0}      ${0}       ${0}       ${min_final_offset}
   ${expected_timeoffset_list2}=     Create List    ${0}      ${0}       ${0}       ${max_final_offset}
   # Should Be Equal    ${timeoffset_list_from_ctrlBody}     ${expected_timeoffset_list}
   Should Be True    ${timeoffset_list_from_ctrlBody} in [${expected_timeoffset_list1}, ${expected_timeoffset_list2}]
   Verify the stop time populated in modbus      ${samplejson_sch}       ${cumulative_endtime}

   #check for default set reg 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]      96: ${scheduled_opmodtargetw}  97: ${scheduled_opmodfixedw}    90: 1

   #wait for control end
   Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${cumulative_endtime}

   #control end check active set 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]       96: ${def_opmodtargetw}    97: ${def_opmodfixedw}    90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${3}  #ctrl ended status =3s
    

Ieee2030-ST-APLimit-CD-TargetW-FixedW-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
   [Tags]     template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    Node_2
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${20} 
   ${default_targetW_value}=       Set Variable     ${4000}
   ${default_fixedW_value}=       Set Variable     ${800}
   ${default_targetW_modified_value}=     Set Variable      ${-5000}
   ${default_fixedW_modified_value}=     Set Variable      ${9000}

   ${scheduled_targetW_value}=    Set Variable      ${1111}
   ${scheduled_fixedW_value}=    Set Variable      ${222}
   ${mrid_1}=       get Tag Value In Config    ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}         
   Sleep    2s
   Schedule controls in server db file for start time in epoc and duration    ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    ${currtime}    ${20}     ${ctrl_duration}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
   
   #on ctl start
   Log    Schedule Control Started
   Sleep   1s
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl received 
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]        96: ${scheduled_targetW_value}  97: ${scheduled_fixedW_value}      90: 1
   
   #null value in control base
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${EMPTY}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_multiplier      ${EMPTY}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${EMPTY}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       96: ${default_targetW_value}   97: ${default_fixedW_value}     90: 1 
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]
   #activating the scheduled control by adding a nonzero value to control base
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${default_targetW_modified_value}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_multiplier      0
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${default_fixedW_modified_value}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${4}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${Schedule_list}     ${4}
    
   ${default_targetW_modified_value}=    Evaluate    int(${default_targetW_modified_value}*${-1})
   ${default_fixedW_modified_value}=    Evaluate    int(${default_fixedW_modified_value}*${.1})
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]      96: ${default_targetW_modified_value}    97: ${default_fixedW_modified_value}     90: 1 
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[3]      96: ${default_targetW_modified_value}    97: ${default_fixedW_modified_value}     90: 1    90: 0

   #on ctrl end
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${5}
   Log    Schedule Control Ended
   #111 is expected ctrl value at control base  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]       96: ${default_targetW_value}   97: ${default_fixedW_value}     90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

#next set starts
Ieee2030-ST-APLimit-CD-FixedW-TargetW-ScheduleCtrl-AddModify-DefaultCtrlAbsent
   [Tags]     template_ieee20305sx_modbusmx    x_schedule_transfer    template_all         
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    Node_2
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${ctrl_duration}=       Set Variable            ${20}       
   ${currtime}=    get current time from server
   ${scheduled_targetW_value}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    DERControlBase_opModTargetW_value
   ${scheduled_targetW_value}=    Evaluate    int(${scheduled_targetW_value}*${1})
    
   ${scheduled_fixedW_value}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    DERControlBase_opModFixedW
   ${scheduled_fixedW_value}=    Evaluate    int(${scheduled_fixedW_value}*${-.1})
    
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    
    
   #verifying adding of a control
   Sleep    2s
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    ${currtime}    ${30}     ${ctrl_duration}    
   Set local Variable    ${timeinterval1}    ${controlstarttime}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    15x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: ${scheduled_fixedW_value}  97: ${scheduled_targetW_value}   90: 1    90: 0

   ${controll_1}=    get response and response time from mrid    ${mrid_1}
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
   ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
   Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
   ${calc_offset_1}=     Evaluate    ${controlstarttime}-${ctrl_rcv_time}
   Read modbus register value and check if equals     ${45014}     ${2}    ${calc_offset_1}
   verify the time offset of specific control poulated in modbus      ${samplejson}        ${1}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
   Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
    


   # verifying modifying control value
   ${modified_targetW_value}=     Set Variable    7000
   ${modified_fixedW_value}=     Set Variable     -3000
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${modified_targetW_value}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${modified_fixedW_value}
   ${modified_targetW_value}=     Evaluate    int(${modified_targetW_value}*${1})
   ${modified_fixedW_value}=     Evaluate    int(${modified_fixedW_value}*${-.1})

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]   96: ${modified_fixedW_value}    97: ${modified_targetW_value}   90: 1    90: 0
   
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

   #on ctl start
   Log    Schedule Control Started
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]     96: ${modified_fixedW_value}    97: ${modified_targetW_value}   90: 1       
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}

   #on ctrl end
   Log    Schedule Control Ended
   #111 is expected ctrl value at control base  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       90: 0    #disable will be there in case of default not present and running schedule got ended
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

   #  ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   #  Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   #  Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]

Ieee2030-ST-APLimit-CD-FixedW-TargetW-DefaultCtrl-AddModify-Null-NoScheduleCtrlPresent
   [Tags]     template_ieee20305sx_modbusmx    x_schedule_transfer    template_all 
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    Node_2
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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
    
   ${mrid_def_ctrl}=       Get Element Text      ${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}      ./DefaultDERControl/mRID
   ${default_targetW_value}=       Set Variable     ${4000}
   ${default_fixedW_value}=       Set Variable     ${800}
   Sleep    2s
   FOR    ${i}    IN RANGE     ${2}
      IF    ${i} == ${1}    
         Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_value      7000
         Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModFixedW      -9000
         ${default_targetW_value}=       Set Variable     ${7000}
         ${default_fixedW_value}=       Set Variable     ${900}
      END
      ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
      Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
      Wait Until Keyword Succeeds    15x    1s    Length should be      ${default_list}     ${i+1}
      Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
      Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i}]    96: ${default_fixedW_value}   97: ${default_targetW_value}
      Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i}]    96: ${default_fixedW_value}    97: ${default_targetW_value}    90: 1
   END

   #null value in control base
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_value      ${EMPTY}
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_multiplier      ${EMPTY}
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModFixedW      ${EMPTY}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${3}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[2]    
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]     90: 0 

Ieee2030-ST-APLimit-CD-FixedW-TargetW-ScheduleCtrl-ValuesWithWrongSign
   [Tags]     template_ieee20305sx_modbusmx    x_schedule_transfer    template_all   
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    Node_2
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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
    
   ${ctrl_duration}=       Set Variable            ${20}       
   ${currtime}=    get current time from server
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    mRID

   #verifying adding of a control
   Schedule controls in server db file for start time in epoc and duration     ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    ${currtime}    ${20}     ${ctrl_duration}    
   Set local Variable    ${timeinterval1}    ${controlstarttime}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 

   ${controll_1}=    get response and response time from mrid    ${mrid_1}
   Wait Until Keyword Succeeds   24x   1s  wait until time reaches    ${controlstarttime}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   Wait Until Keyword Succeeds   10x   1s  Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Wait Until Keyword Succeeds   10x   1s  Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

Ieee2030-ST-APLimit-CD-FixedW-TargetW-DefaultCtrl-ValuesWithWrongSign
   [Tags]     template_ieee20305sx_modbusmx    x_schedule_transfer    template_all  
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    Node_2
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]


Ieee2030-ST-APLimit-CD-FixedW-TargetW-ScheduleCtrlOnActive-Canceled
   [Tags]     template_ieee20305sx_modbusmx    x_schedule_transfer    template_all 
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    Node_2
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${ctrl_duration}=   Set Variable          ${20}
   ${def_opmodtargetw}=        Set Variable     ${4000}
   ${def_opmodfixedw}=        Set Variable     ${800}

   ${scheduled_opmodtargetw}=        Set Variable     ${1111}
   ${scheduled_opmodfixedw}=        Set Variable     ${222}

   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    
    
   Sleep    2s
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    ${currtime}    ${30}     ${ctrl_duration}    
   Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    15x    1s    Length should be      ${activelist}     ${2}
   #schdl ctrl start
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   #for checking  ctrl received:1
   Check for the schedule control status      ${controll_res}      ${1}
   #ctrl started:2
   Check for the schedule control status      ${controll_res}     ${2}  
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]       96: ${scheduled_opmodfixedw}  97: ${scheduled_opmodtargetw}    90: 1
   Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    2
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${3}
 
   #check schdl ctrl cancled
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[2]      96: ${def_opmodfixedw}  97: ${def_opmodtargetw}    90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   #canceled:6
   Check for the schedule control status      ${controll_res}      ${6}

   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      1234
   Modify the Control Value On Existing Control       ${ctrl_list_name}      ${mrid_1}      opModFixedW         -4321
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${3}

   Set Suite Variable      ${APLimit-CD-TargetW-FixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}
   Set Suite Variable      ${APLimit-CD-FixedW-TargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}

Ieee2030-ST-APLimit-CD-FixedW-TargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
    [Tags]     template_ieee20305sx_modbusmx    x_schedule_transfer    template_all 
    Log   ${APLimit-CD-FixedW-TargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}
    Run Keyword If   '${APLimit-CD-FixedW-TargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-APLCharge-opModTargetW-ScheduledCtrl-Cancelled

Ieee2030-ST-APLimit-CD-FixedW-TargetW-DefaultCtrl-ScheduleCtrl
   [Tags]     template_ieee20305sx_modbusmx    x_schedule_transfer    template_all   
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    Node_2
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   #check default is added in active set
   Sleep  2s
   ${def_opmodtargetw}=        Set Variable     ${4000}
   ${def_opmodfixedw}=        Set Variable     ${800}
   ${scheduled_opmodtargetw}=        Set Variable     ${1111}
   ${scheduled_opmodfixedw}=        Set Variable     ${222}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    mRID

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}

   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodfixedw}   97: ${def_opmodtargetw}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodfixedw}    97: ${def_opmodtargetw}    90: 1
   
   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${20}       
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    ${currtime}    ${20}     ${ctrl_duration}    
   
   #chck for schedule added    before control start
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: ${scheduled_opmodfixedw}    97: ${scheduled_opmodtargetw}   90: 1    90: 0

   ${controll_1}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_1}      ${1}  #ctrl recvd
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
   ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
   Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
   ${calc_offset_1}=     Evaluate    ${controlstarttime}-${ctrl_rcv_time}
   Read modbus register value and check if equals     ${45014}     ${2}    ${calc_offset_1}
   verify the time offset of specific control poulated in modbus      ${samplejson}        ${1}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
   Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}


   Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
   
   #on ctl start
   Log    Schedule Control Started
   Sleep   1s
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
   ${expected_value_list}=    Create List     
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${scheduled_opmodfixedw}   97: ${scheduled_opmodtargetw}   90: 1        
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
   
   #on ctrl end
   Sleep   1s
   Log    Schedule Control Ended
   #111 is expected ctrl value at control base  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       96: ${def_opmodfixedw}   97: ${def_opmodtargetw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

Ieee2030-ST-APLimit-CD-FixedW-TargetW-ScheduleCtrlStartBeforeGpcStart
   [Tags]     template_ieee20305sx_modbusmx    x_schedule_transfer    template_all  
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}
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

   ${ctrl_duration}=   Set Variable          ${25}
   ${def_opmodtargetw}=        Set Variable     ${4000}
   ${def_opmodfixedw}=        Set Variable     ${800}
   ${scheduled_opmodtargetw}=        Set Variable     ${1111}
   ${scheduled_opmodfixedw}=        Set Variable     ${222}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    
   
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    Node_2
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     3s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]        96: ${scheduled_opmodfixedw}   97: ${scheduled_opmodtargetw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_res}[0][1]
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started

   #check scheduled set reg
   ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
   #Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
   ${control_body}=    Get From Dictionary    ${samplejson_sch}    ControlBody
   ${min_final_offset}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 5         #because modbus thread takes 5 seconds to start
   ${max_final_offset}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 4
   ${timeoffset_list_from_ctrlBody}=     Create List    ${control_body[0]['TimeOffset']}      ${control_body[1]['TimeOffset']}       ${control_body[2]['TimeOffset']}    ${control_body[3]['TimeOffset']}
   ${expected_timeoffset_list1}=     Create List    ${0}      ${0}       ${0}       ${min_final_offset}
   ${expected_timeoffset_list2}=     Create List    ${0}      ${0}       ${0}       ${max_final_offset}
   # Should Be Equal    ${timeoffset_list_from_ctrlBody}     ${expected_timeoffset_list}
   Should Be True    ${timeoffset_list_from_ctrlBody} in [${expected_timeoffset_list1}, ${expected_timeoffset_list2}]
   Verify the stop time populated in modbus      ${samplejson_sch}       ${cumulative_endtime}

   #check for default set reg 
   ${samplejson_active}=    get model json from Modbus-scheduleTransfer simulator    1
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]      96: ${scheduled_opmodfixedw}  97: ${scheduled_opmodtargetw}    90: 1

   #wait for control end
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${2}

   #control end check active set 
   Sleep   1s
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]       96: ${def_opmodfixedw}    97: ${def_opmodtargetw}    90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${3}  #ctrl ended status =3s

Ieee2030-ST-APLimit-CD-FixedW-TargetW-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
   [Tags]     template_ieee20305sx_modbusmx    x_schedule_transfer    template_all  
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    Node_2
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${20} 
   ${default_targetW_value}=       Set Variable     ${4000}
   ${default_fixedW_value}=       Set Variable     ${800}
   ${default_targetW_modified_value}=     Set Variable      ${5000}
   ${default_fixedW_modified_value}=     Set Variable      ${-9000}

   ${scheduled_targetW_value}=    Set Variable      ${1111}
   ${scheduled_fixedW_value}=    Set Variable      ${222}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}         
   
   Sleep    2s
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    ${currtime}    ${30}     ${ctrl_duration}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    15x    1s    Length should be      ${active_list}     ${2}
   
   #on ctl start
   Log    Schedule Control Started
   Sleep   1s
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl received 
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${scheduled_fixedW_value}    97: ${scheduled_targetW_value}      90: 1
   
   #null value in control base
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${EMPTY}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_multiplier      ${EMPTY}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${EMPTY}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
    
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       96: ${default_fixedW_value}   97: ${default_targetW_value}     90: 1 
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]
   
   #activating the scheduled control by adding a nonzero value to control base
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${default_targetW_modified_value}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_multiplier      0
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${default_fixedW_modified_value}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    
   ${default_targetW_modified_value}=    Evaluate    int(${default_targetW_modified_value}*${1})
   ${default_fixedW_modified_value}=    Evaluate    int(${default_fixedW_modified_value}*${-.1})
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]      96: ${default_fixedW_modified_value}    97: ${default_targetW_modified_value}     90: 1 
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[3]    96: ${default_fixedW_modified_value}    97: ${default_targetW_modified_value}     90: 1    90: 0

   #on ctrl end
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${5}
   Log    Schedule Control Ended
   #111 is expected ctrl value at control base  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]       96: ${default_fixedW_value}   97: ${default_targetW_value}     90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

#next set starts
Ieee2030-ST-APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrl-AddModify-DefaultCtrlAbsent
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all     
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_LimPctWAbsorb_LimW}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${ctrl_duration}=       Set Variable            ${20}       
   ${currtime}=    get current time from server

   ${2030_LimPctW_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}     DERControlBase_opModMaxLimPctWAbsorb
   ${2030_LimPctW_val}=    Evaluate    int(${2030_LimPctW_val}*${0.1})

   ${2030_LimW_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    DERControlBase_opModMaxLimW
   ${2030_LimW_val}=    Evaluate    int(${2030_LimW_val}*${0.1})

   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}     mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}  

   #verifying adding of a control
   Sleep    2s
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}     ${currtime}    ${20}     ${ctrl_duration}
    
   Set local Variable    ${timeinterval1}    ${controlstarttime}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: ${2030_LimPctW_val}  97: ${2030_LimW_val}   90: 1    90: 0

   ${controll_1}=    get response and response time from mrid    ${mrid_1}
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
   ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
   Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
   ${calc_offset_1}=     Evaluate    ${controlstarttime}-${ctrl_rcv_time}
   Read modbus register value and check if equals     ${45014}     ${2}    ${calc_offset_1}
   verify the time offset of specific control poulated in modbus      ${samplejson}        ${1}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
   Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}

   # verifying modifying control value
   ${modified_limpctabsorbW_value}=     Set Variable    9000
   ${modified_limW_value}=     Set Variable    3000
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimPctWAbsorb      ${modified_limpctabsorbW_value}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimW      ${modified_limW_value}
   ${modified_limpctabsorbW_value}=     Evaluate    int(${modified_limpctabsorbW_value}*${0.1})
   ${modified_limW_value}=     Evaluate    int(${modified_limW_value}*${0.1})

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]   96: ${modified_limpctabsorbW_value}  97: ${modified_limW_value}   90: 1    90: 0
   
    
   Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

   #on ctl start
   Log    Schedule Control Started
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]      96: ${modified_limpctabsorbW_value}  97: ${modified_limW_value}   90: 1       
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}

   #on ctrl end
   Log    Schedule Control Ended
   #111 is expected ctrl value at control base  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    90: 0    #disable will be there in case of default not present and running schedule got ended
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

   #  ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   #  Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

   #  Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]

Ieee2030-ST-APLimit-CD-LimPctWAbsorb-LimW-DefaultCtrl-ScheduleCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all 
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_LimPctWAbsorb_LimW}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   #check default is added in active set
   Sleep  2s
   ${def_opmodmaxlimpctwabsorb}=        Set Variable     ${700}
   ${def_opmodmaxlimw}=        Set Variable     ${200}
   ${scheduled_opmodmaxlimpctwabsorb}=        Set Variable     ${777}
   ${scheduled_opmodmaxlimw}=        Set Variable     ${222}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    mRID
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimpctwabsorb}   97: ${def_opmodmaxlimw}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimpctwabsorb}    97: ${def_opmodmaxlimw}    90: 1
 
   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${20}       
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    ${currtime}    ${20}     ${ctrl_duration}    
   
   #chck for schedule added    before control start
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]   96: ${scheduled_opmodmaxlimpctwabsorb}  97: ${scheduled_opmodmaxlimw}   90: 1    90: 0


   ${controll_1}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_1}      ${1}  #ctrl recvd
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

   ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
   Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
   ${calc_offset_1}=     Evaluate    ${controlstarttime}-${ctrl_rcv_time}
   Read modbus register value and check if equals     ${45014}     ${2}    ${calc_offset_1}
   verify the time offset of specific control poulated in modbus      ${samplejson}        ${1}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
   Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}

   Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
   
   #on ctl start
   Log    Schedule Control started
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started    
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${scheduled_opmodmaxlimpctwabsorb}   97: ${scheduled_opmodmaxlimw}   90: 1        
   Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
   
   #on ctrl end
   Log    Schedule Control Ended
   #111 is expected ctrl value at control base  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]         96: ${def_opmodmaxlimpctwabsorb}   97: ${def_opmodmaxlimw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

Ieee2030-ST-APLimit-CD-LimPctWAbsorb-LimW-DefaultCtrl-AddModify-Null-NoScheduleCtrlPresent
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_LimPctWAbsorb_LimW}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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
    
   ${mrid_def_ctrl}=       Get Element Text      ${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos}      ./DefaultDERControl/mRID
   ${default_limabsorb_value}=       Set Variable     ${700}
   ${default_limW_value}=       Set Variable     ${200}
   Sleep    2s
   FOR    ${i}    IN RANGE     ${2}
      IF    ${i} == ${1}    
         Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimPctWAbsorb      9000
         Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimW      6000
         ${default_limabsorb_value}=       Set Variable     ${900}
         ${default_limW_value}=       Set Variable     ${600}
         ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
         Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
      END
      Wait Until Keyword Succeeds    15x    1s    Length should be      ${default_list}     ${i+1}
      Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
      Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i}]    96: ${default_limabsorb_value}   97: ${default_limW_value}
      Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i}]    96: ${default_limabsorb_value}    97: ${default_limW_value}    90: 1
   END

   #null value in control base
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimPctWAbsorb      ${EMPTY}
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimW      ${EMPTY}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${3}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[2]    
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]     90: 0 

Ieee2030-ST-APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrlOnActive-Canceled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_LimPctWAbsorb_LimW}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${ctrl_duration}=   Set Variable          ${20}
   ${def_opmodlimpctabsorbw}=        Set Variable     ${700}
   ${def_opmodlimw}=        Set Variable     ${200}
   ${scheduled_opmodlimpctabsorbw}=        Set Variable     ${777}
   ${scheduled_opmodlimw}=        Set Variable     ${222}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    
    
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    ${currtime}    ${20}     ${ctrl_duration}    
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${2}
    
   #schdl ctrl start
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   #for checking  ctrl received:1
   Check for the schedule control status      ${controll_res}      ${1}
   #ctrl started:2
   Check for the schedule control status      ${controll_res}     ${2}  
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]       96: ${scheduled_opmodlimpctabsorbw}  97: ${scheduled_opmodlimw}    90: 1
   Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    2


   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${3}
 
   #check schdl ctrl cancled
   Check for value in ActivePowerSet Registers       96: ${def_opmodlimpctabsorbw}  97: ${def_opmodlimw}    90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   #canceled:6
   Check for the schedule control status      ${controll_res}      ${6}

   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}       opModMaxLimW         1234
   Modify the Control Value On Existing Control       ${ctrl_list_name}      ${mrid_1}      opModMaxLimPctWAbsorb      4321
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${3}


   Set Suite Variable      ${APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}

Ieee2030-ST-APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all     
    Log   ${APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status} 
    Run Keyword If   '${APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrlOnActive-Canceled

Ieee2030-ST-APLimit-CD-LimPctWAbsorb-LimW-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all  
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_LimPctWAbsorb_LimW}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${20} 
   ${default_limpctwabsorb_value}=       Set Variable     ${700}
   ${default_limw_value}=       Set Variable     ${200}
   ${default_limpctwabsorb_modified_value}=     Set Variable      ${5000}
   ${default_limw_modified_value}=     Set Variable      ${9000}

   ${scheduled_limpctwabsorb_value}=    Set Variable      ${777}
   ${scheduled_limW_value}=    Set Variable      ${222}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}         
   Sleep    2s
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    ${currtime}    ${20}     ${ctrl_duration}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
   
   #on ctl start
   Log    Schedule Control Started
   Sleep   1s
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl received 
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]      96: ${scheduled_limpctwabsorb_value}  97: ${scheduled_limW_value}      90: 1
   
   #null value in control base
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimPctWAbsorb      ${EMPTY}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimW      ${EMPTY}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
    
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       96: ${default_limpctwabsorb_value}   97: ${default_limW_value}     90: 1 
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]

   #activating the scheduled control by adding a nonzero value to control base
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimPctWAbsorb      ${default_limpctwabsorb_modified_value}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimW      ${default_limw_modified_value}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${4}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${Schedule_list}     ${4}
    
   ${default_limpctwabsorb_modified_value}=    Evaluate    int(${default_limpctwabsorb_modified_value}*${0.1})
   ${default_limw_modified_value}=    Evaluate    int(${default_limw_modified_value}*${0.1})

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]       96: ${default_limpctwabsorb_modified_value}    97: ${default_limw_modified_value}     90: 1 
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[3]     96: ${default_limpctwabsorb_modified_value}    97: ${default_limw_modified_value}     90: 1    90: 0

   #on ctrl end
   Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${5}
   Log    Schedule Control Ended
   #111 is expected ctrl value at control base  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]     96: ${default_limpctwabsorb_value}   97: ${default_limw_value}     90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

Ieee2030-ST-APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrlStartBeforeGpcStart
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all     
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos}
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

   ${ctrl_duration}=   Set Variable          ${25}
   ${def_opmodlimpctwabsorb}=        Set Variable     ${700}
   ${def_opmodlimw}=        Set Variable     ${200}
   ${scheduled_opmodlimpctwabsorb}=        Set Variable     ${777}
   ${scheduled_opmodlimw}=        Set Variable     ${222}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    
   
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Sleep    2s
   Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_LimPctWAbsorb_LimW}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     3s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodlimpctwabsorb}  97: ${scheduled_opmodlimw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_res}[0][1]
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started

   #check scheduled set reg
   ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
   #Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
   ${control_body}=    Get From Dictionary    ${samplejson_sch}    ControlBody
   ${min_final_offset}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 5         #because modbus thread takes 5 seconds to start
   ${max_final_offset}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 4
   ${timeoffset_list_from_ctrlBody}=     Create List    ${control_body[0]['TimeOffset']}      ${control_body[1]['TimeOffset']}       ${control_body[2]['TimeOffset']}    ${control_body[3]['TimeOffset']}
   ${expected_timeoffset_list1}=     Create List    ${0}      ${0}       ${0}       ${min_final_offset}
   ${expected_timeoffset_list2}=     Create List    ${0}      ${0}       ${0}       ${max_final_offset}
   # Should Be Equal    ${timeoffset_list_from_ctrlBody}     ${expected_timeoffset_list}
   Should Be True    ${timeoffset_list_from_ctrlBody} in [${expected_timeoffset_list1}, ${expected_timeoffset_list2}]
   Verify the stop time populated in modbus      ${samplejson_sch}       ${cumulative_endtime}
   Verify the No Of Points populated in modbus        ${samplejson_sch}      ${4}

   #check for default set reg 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]      96: ${scheduled_opmodlimpctwabsorb}  97: ${scheduled_opmodlimw}    90: 1

   #wait for control end
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]    96: ${def_opmodlimpctwabsorb}    97: ${def_opmodlimw}    90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${3}  #ctrl ended status =3s

#next set starts
Ieee2030-ST-APLimit-CD-LimWAbsorb-LimWInject-DefaultCtrl-AddModify-Null-NoScheduleCtrlPresent
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModMaxLimWAbsorb_pos_OpModMaxLimWInject_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_LimWAbsorb_LimWInject}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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
    
   ${mrid_def_ctrl}=       Get Element Text      ${db_srv_DefaultCtrl_OpModMaxLimWAbsorb_pos_OpModMaxLimWInject_pos}      ./DefaultDERControl/mRID
   ${default_limwabsorb_value}=       Set Variable     ${2000}
   ${default_limwinject_value}=       Set Variable     ${7000}
   FOR    ${i}    IN RANGE     ${2}
      IF    ${i} == ${1}    
         Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimWAbsorb_value      8000
         Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimWInject_value      9000
         ${default_limwabsorb_value}=       Set Variable     ${8000}
         ${default_limwinject_value}=       Set Variable     ${9000}
         ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
         Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
      END
      Wait Until Keyword Succeeds    15x    1s    Length should be      ${default_list}     ${i+1}
      Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
      Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i}]    96: ${default_limwabsorb_value}   97: ${default_limwinject_value}
      Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i}]    96: ${default_limwabsorb_value}    97: ${default_limwinject_value}    90: 1
   END

   #null value in control base
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimWAbsorb_value      ${EMPTY}
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimWAbsorb_multiplier      ${EMPTY} 
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimWInject_value      ${EMPTY}
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimWInject_multiplier      ${EMPTY}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${3}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[2]    
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]     90: 0 

Ieee2030-ST-APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrl-AddModify-DefaultCtrlAbsent
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all 
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_LimWAbsorb_LimWInject}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${ctrl_duration}=       Set Variable            ${20}       
   ${currtime}=    get current time from server

   ${2030_LimWAbsorb_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}     DERControlBase_opModMaxLimWAbsorb_value
   ${2030_LimWAbsorb_val}=    Evaluate    int(${2030_LimWAbsorb_val}*${1})

   ${2030_LimWInject_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    DERControlBase_opModMaxLimWInject_value
   ${2030_LimWInject_val}=    Evaluate    int(${2030_LimWInject_val}*${1})

   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}     mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}  

   #verifying adding of a control
   Sleep    2s
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}     ${currtime}    ${20}     ${ctrl_duration}
    
   Set local Variable    ${timeinterval1}    ${controlstarttime}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: ${2030_LimWAbsorb_val}  97: ${2030_LimWInject_val}   90: 1    90: 0
   
   ${controll_1}=    get response and response time from mrid    ${mrid_1}
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
   ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
   Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
   ${calc_offset_1}=     Evaluate    ${controlstarttime}-${ctrl_rcv_time}
   Read modbus register value and check if equals     ${45014}     ${2}    ${calc_offset_1}
   verify the time offset of specific control poulated in modbus      ${samplejson}        ${1}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
   Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
   Verify the No Of Points populated in modbus        ${samplejson}      ${4}


   # verifying modifying control value
   ${modified_limwabsorb_value}=     Set Variable    9000
   ${modified_limwinject_value}=     Set Variable    3000
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWAbsorb_value      ${modified_limwabsorb_value}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWInject_value      ${modified_limwinject_value}
   ${modified_limwabsorb_value}=     Evaluate    int(${modified_limwabsorb_value}*${1})
   ${modified_limwinject_value}=     Evaluate    int(${modified_limwinject_value}*${1})

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]   96: ${modified_limwabsorb_value}  97: ${modified_limwinject_value}   90: 1    90: 0

    
   Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

   #on ctl start
   Log    Schedule Control Started
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: ${modified_limwabsorb_value}  97: ${modified_limwinject_value}   90: 1             
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}

   #on ctrl end
   Log    Schedule Control Ended
   #111 is expected ctrl value at control base  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    90: 0    #disable will be there in case of default not present and running schedule got ended
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

   #  ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   #  Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

   #  Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]

Ieee2030-ST-APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrlOnActive-Canceled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all  
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModMaxLimWAbsorb_pos_OpModMaxLimWInject_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_LimWAbsorb_LimWInject}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${ctrl_duration}=   Set Variable          ${20}
   ${def_opmodlimwabsorb}=        Set Variable     ${2000}
   ${def_opmodlimwinject}=        Set Variable     ${7000}
   ${scheduled_opmodlimwabsorb}=        Set Variable     ${2222}
   ${scheduled_opmodlimwinject}=        Set Variable     ${7777}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    
    
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    ${currtime}    ${20}     ${ctrl_duration}    
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${2}
   #schdl ctrl start
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   #for checking  ctrl received:1
   Check for the schedule control status      ${controll_res}      ${1}
   #ctrl started:2
   Check for the schedule control status      ${controll_res}     ${2}  
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]    96: ${scheduled_opmodlimwabsorb}  97: ${scheduled_opmodlimwinject}    90: 1
   Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    2

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${3}
 
   #check schdl ctrl cancled
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[2]       96: ${def_opmodlimwabsorb}  97: ${def_opmodlimwinject}    90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   #canceled:6
   Check for the schedule control status      ${controll_res}      ${6}

   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWAbsorb_value      1234
   Modify the Control Value On Existing Control       ${ctrl_list_name}      ${mrid_1}      opModMaxLimWInject_value       4321
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${3}

   Set Suite Variable      ${APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}

Ieee2030-ST-APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all            
   Log   ${APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status} 
   Run Keyword If   '${APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrlOnActive-Canceled

Ieee2030-ST-APLimit-CD-LimWAbsorb-LimWInject-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all     
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModMaxLimWAbsorb_pos_OpModMaxLimWInject_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_LimWAbsorb_LimWInject}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${20} 
   ${default_limwabsorb_value}=       Set Variable     ${2000}
   ${default_limwinject_value}=       Set Variable     ${7000}
   ${default_limwabsorb_modified_value}=     Set Variable      ${5000}
   ${default_limwinject_modified_value}=     Set Variable      ${9000}

   ${scheduled_limwabsorb_value}=    Set Variable      ${2222}
   ${scheduled_limwinject_value}=    Set Variable      ${7777}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}         
   Sleep    2s
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    ${currtime}    ${20}     ${ctrl_duration}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
   
   #on ctl start
   Log    Schedule Control Started
   Sleep   1s
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl received 
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]     96: ${scheduled_limwabsorb_value}  97: ${scheduled_limwinject_value}      90: 1
   
   #null value in control base
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWAbsorb_value      ${EMPTY}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWAbsorb_multiplier      ${EMPTY}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWInject_value      ${EMPTY}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWInject_multiplier      ${EMPTY}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
    
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       96: ${default_limwabsorb_value}   97: ${default_limwinject_value}     90: 1 

   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]
   
   #activating the scheduled control by adding a nonzero value to control base
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWAbsorb_value      ${default_limwabsorb_modified_value}
   Modify the Control Value On Existing Control        ${ctrl_list_name}       ${mrid_1}      opModMaxLimWAbsorb_multiplier      0
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWInject_value      ${default_limwinject_modified_value}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWInject_multiplier      0
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${4}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${Schedule_list}     ${4}
    
    
   ${default_limwabsorb_modified_value}=    Evaluate    int(${default_limwabsorb_modified_value}*${1})
   ${default_limwinject_modified_value}=    Evaluate    int(${default_limwinject_modified_value}*${1})
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]       96: ${default_limwabsorb_modified_value}    97: ${default_limwinject_modified_value}     90: 1 
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[3]     96: ${default_limwabsorb_modified_value}    97: ${default_limwinject_modified_value}     90: 1    90: 0

   #on ctrl end
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${5}
   Sleep   1s
   Log    Schedule Control Ended
   #111 is expected ctrl value at control base  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]      96: ${default_limwabsorb_value}   97: ${default_limwinject_value}     90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

Ieee2030-ST-APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrlStartBeforeGpcStart
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModMaxLimWAbsorb_pos_OpModMaxLimWInject_pos}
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

   ${ctrl_duration}=   Set Variable          ${25}
   ${def_opmodlimwabsorb}=        Set Variable     ${2000}
   ${def_opmodlimwinject}=        Set Variable     ${7000}
   ${scheduled_opmodlimwabsorb}=        Set Variable     ${2222}
   ${scheduled_opmodlimwinject}=        Set Variable     ${7777}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    
   
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_LimWAbsorb_LimWInject}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     3s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodlimwabsorb}  97: ${scheduled_opmodlimwinject}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_res}[0][1]
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started

   #check scheduled set reg
   ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
   #Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
   ${control_body}=    Get From Dictionary    ${samplejson_sch}    ControlBody
   ${min_final_offset}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 5         #because modbus thread takes 5 seconds to start
   ${max_final_offset}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 4
   ${timeoffset_list_from_ctrlBody}=     Create List    ${control_body[0]['TimeOffset']}      ${control_body[1]['TimeOffset']}       ${control_body[2]['TimeOffset']}    ${control_body[3]['TimeOffset']}
   ${expected_timeoffset_list1}=     Create List    ${0}      ${0}       ${0}       ${min_final_offset}
   ${expected_timeoffset_list2}=     Create List    ${0}      ${0}       ${0}       ${max_final_offset}
   # Should Be Equal    ${timeoffset_list_from_ctrlBody}     ${expected_timeoffset_list}
   Should Be True    ${timeoffset_list_from_ctrlBody} in [${expected_timeoffset_list1}, ${expected_timeoffset_list2}]
   Verify the stop time populated in modbus      ${samplejson_sch}       ${cumulative_endtime}

   #check for default set reg 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodlimwabsorb}  97: ${scheduled_opmodlimwinject}    90: 1


   #wait for control end
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]       96: ${def_opmodlimwabsorb}    97: ${def_opmodlimwinject}    90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${3}  #ctrl ended status =3s

Ieee2030-ST-APLimit-CD-LimWAbsorb-LimWInject-DefaultCtrl-ScheduleCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all     
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModMaxLimWAbsorb_pos_OpModMaxLimWInject_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_Aplimit_CD_LimWAbsorb_LimWInject}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   #check default is added in active set
   ${def_opmodmaxlimwabsorb}=        Set Variable     ${2000}
   ${def_opmodmaxlimwinject}=        Set Variable     ${7000}
   ${scheduled_opmodmaxlimwabsorb}=        Set Variable     ${2222}
   ${scheduled_opmodmaxlimwinject}=        Set Variable     ${7777}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    mRID

   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

    
   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${20}     
   Sleep    2s  
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    ${currtime}    ${25}     ${ctrl_duration}    
   
   #chck for schedule added    before control start
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]   96: ${scheduled_opmodmaxlimwabsorb}  97: ${scheduled_opmodmaxlimwinject}   90: 1    90: 0


   ${controll_1}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_1}      ${1}  #ctrl recvd
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

   ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
   Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
   ${calc_offset_1}=     Evaluate    ${controlstarttime}-${ctrl_rcv_time}
   Read modbus register value and check if equals     ${45014}     ${2}    ${calc_offset_1}
   verify the time offset of specific control poulated in modbus      ${samplejson}        ${1}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
   Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
   Verify the No Of Points populated in modbus        ${samplejson}      ${4}
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
    
   #on ctl start
   Log    Schedule Control Started

   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 

   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${scheduled_opmodmaxlimwabsorb}   97: ${scheduled_opmodmaxlimwinject}   90: 1        
   Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}

   #on ctrl end
   Log    Schedule Control Ended
   #111 is expected ctrl value at control base  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

ST_Ieee2030.5-APLimit-SuccessiveControls-RandomizeStart-FirstControlPositive-SecondControlZero
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       not_ready
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_Aplimit_randomize}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    7x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_positiveRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_1}    ${controlstarttime}
   Log    ${controlStartTime_1}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_zeroRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_2}    ${controlstarttime}
   Log    ${controlStartTime_2}

   #check if schedule added    before control start
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]   96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1   96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_positiveRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${commandresponse}=     get command response and creationtime from 2030 server
   ${clientcommandstartupperlimit}=     Evaluate    ${controlStartTime_1}+${20}
   ${clientcommandstart1}=    Get From Dictionary    ${schedulerespdict}    2   #real start time considering the randomized start
   Should Be True     ${clientcommandstart1} >= ${controlStartTime_1} and ${clientcommandstart1} <= ${clientcommandstartupperlimit}

   ${cumulative_endtime_1}=    Evaluate    ${clientcommandstart1}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${3}      #first control ended

   Sleep    1s
   Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_zeroRandomizeStart}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Should Be Equal    ${cumulative_endtime_1}    ${ctrl_start_time}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Length should be      ${active_list}     ${4}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

ST_Ieee2030.5-APLimit-SuccessiveControls-RandomizeStart-FirstControlNegative-SecondControlZero
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       not_ready
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_Aplimit_randomize}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    7x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_negativeRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_1}    ${controlstarttime}
   Log    ${controlStartTime_1}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_zeroRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_2}    ${controlstarttime}
   Log    ${controlStartTime_2}

   #check if schedule added    before control start
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]   96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1   96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_negativeRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${commandresponse}=     get command response and creationtime from 2030 server
   ${clientcommandstartlowerlimit}=     Evaluate    ${controlStartTime_1}-${20}
   ${clientcommandstart1}=    Get From Dictionary    ${commandresponse}    2
   Should Be True     ${clientcommandstart1} >= ${clientcommandstartlowerlimit} and ${clientcommandstart1} <= ${controlStartTime_1}

   ${cumulative_endtime_1}=    Evaluate    ${clientcommandstart1}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${3}      #first control ended

   Sleep    1s
   Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_zeroRandomizeStart}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Should Be Equal    ${cumulative_endtime_1}    ${ctrl_start_time}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Length should be      ${active_list}     ${4}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

ST_Ieee2030.5-APLimit-SuccessiveControls-RandomizeStart-FirstControlZero-SecondControlPositive
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       not_ready
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_Aplimit_randomize}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    7x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_zeroRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_1}    ${controlstarttime}
   Log    ${controlStartTime_1}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_positiveRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_2}    ${controlstarttime}
   Log    ${controlStartTime_2}

   #check if schedule added    before control start
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]   96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1   96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_zeroRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${clientcommandstart1}=    Get From Dictionary    ${schedulerespdict}    2
   ${clientcommandstart1}=    Convert To Integer     ${clientcommandstart1}
   Should Be Equal    ${clientcommandstart1}    ${controlStartTime_1}
   ${cumulative_endtime_1}=    Evaluate    ${clientcommandstart1}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_zeroRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${3}      #first control ended

   Sleep    1s
   Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_positiveRandomizeStart}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Should Be Equal    ${cumulative_endtime_1}    ${ctrl_start_time}
   Should Be Equal    ${ctrl_start_time}    ${controlStartTime_2}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Length should be      ${active_list}     ${4}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

ST_Ieee2030.5-APLimit-SuccessiveControls-RandomizeStart-FirstControlZero-SecondControlNegative
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       not_ready
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_Aplimit_randomize}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    7x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_zeroRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_1}    ${controlstarttime}
   Log    ${controlStartTime_1}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_negativeRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_2}    ${controlstarttime}
   Log    ${controlStartTime_2}

   #check if schedule added    before control start
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]   96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1   96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_zeroRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${clientcommandstart1}=    Get From Dictionary    ${schedulerespdict}    2
   ${clientcommandstart1}=    Convert To Integer     ${clientcommandstart1}
   Should Be Equal    ${clientcommandstart1}    ${controlStartTime_1}
   ${cumulative_endtime_1}=    Evaluate    ${clientcommandstart1}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_zeroRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${3}      #first control ended

   Sleep    1s
   Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_negativeRandomizeStart}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Should Be Equal    ${cumulative_endtime_1}    ${ctrl_start_time}
   Should Be Equal    ${ctrl_start_time}    ${controlStartTime_2}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Length should be      ${active_list}     ${4}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

ST_Ieee2030.5-APLimit-ThreeSuccessiveControls-RandomizeStart-Positive-Zero-Negative
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       not_ready
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_Aplimit_randomize}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    7x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_positiveRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_1}    ${controlstarttime}
   Log    ${controlStartTime_1}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_zeroRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_2}    ${controlstarttime}
   Log    ${controlStartTime_2}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_negativeRandomizeStart}    ${currtime}    ${90}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_3}    ${controlstarttime}
   Log    ${controlStartTime_3}

   #check if schedule added    before control start
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]   96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1   96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       96: ${scheduled_opmodmaxlimwabsorb_3}  97: ${scheduled_opmodmaxlimwinject_3}       90: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_positiveRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${commandresponse}=     get command response and creationtime from 2030 server
   ${clientcommandstartupperlimit}=     Evaluate    ${controlStartTime_1}+${20}
   ${clientcommandstart1}=    Get From Dictionary    ${schedulerespdict}    2   #real start time considering the randomized start
   Should Be True     ${clientcommandstart1} >= ${controlStartTime_1} and ${clientcommandstart1} <= ${clientcommandstartupperlimit}

   ${cumulative_endtime_1}=    Evaluate    ${clientcommandstart1}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${3}      #first control ended

   Sleep    1s
   Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_zeroRandomizeStart}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Should Be Equal    ${cumulative_endtime_1}    ${ctrl_start_time}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Length should be      ${active_list}     ${4}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[3]     96: ${scheduled_opmodmaxlimwabsorb_3}  97: ${scheduled_opmodmaxlimwinject_3}       90: 1
   ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_negativeRandomizeStart}    mRID
   ${control3_res}=    get response and response time from mrid    ${mrid_3}
   #third ctrl received
   Check for the schedule control status      ${control3_res}      ${1}   
   #third ctrl started 
   Check for the schedule control status      ${control3_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control3_res}[1][2]     #Time at which third control started

   Should Be Equal    ${cumulative_endtime_2}    ${ctrl_start_time}
   ${cumulative_endtime_3}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_3}
   ${control3_res}=    get response and response time from mrid    ${mrid_3}
   Check for the schedule control status      ${control3_res}      ${3}      #third control ended

   Length should be      ${active_list}     ${5}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

ST_Ieee2030.5-APLimit-SuccessiveControls-RandomizeStart-BothControlsPositive
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       not_ready
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_Aplimit_randomize}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    7x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_positiveRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_1}    ${controlstarttime}
   Log    ${controlStartTime_1}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_positiveRandomizeStart_2}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_2}    ${controlstarttime}
   Log    ${controlStartTime_2}

   #check if schedule added    before control start
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]   96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1   96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_positiveRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${commandresponse}=     get command response and creationtime from 2030 server
   ${clientcommandstartupperlimit}=     Evaluate    ${controlStartTime_1}+${20}
   ${clientcommandstart1}=    Get From Dictionary    ${schedulerespdict}    2   #real start time considering the randomized start
   Should Be True     ${clientcommandstart1} >= ${controlStartTime_1} and ${clientcommandstart1} <= ${clientcommandstartupperlimit}

   ${cumulative_endtime_1}=    Evaluate    ${clientcommandstart1}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${3}      #first control ended

   Sleep    1s
   Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_positiveRandomizeStart_2}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Should Be Equal    ${cumulative_endtime_1}    ${ctrl_start_time}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Length should be      ${active_list}     ${4}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

ST_Ieee2030.5-APLimit-SuccessiveControls-RandomizeStart-BothControlsNegative
   [Documentation]    = AT-GPC-2030.5-1 =
   [tags]         template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       not_ready
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_randomize_OpModMaxLimWAbsorb_OpModMaxLimWInject_}
   ...    AND    delete communication logs
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
   ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_Aplimit_randomize}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    7x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
   #verifying whether default control was written
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimwabsorb}   97: ${def_opmodmaxlimwinject}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${30}     
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_negativeRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_1}    ${controlstarttime}
   Log    ${controlStartTime_1}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_negativeRandomizeStart_2}    ${currtime}    ${60}     ${ctrl_duration}
   Set local Variable    ${controlStartTime_2}    ${controlstarttime}
   Log    ${controlStartTime_2}

   #check if schedule added    before control start
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]   96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1   96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 0

   #On first control start
   Wait Until Keyword Succeeds   200x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: ${scheduled_opmodmaxlimwabsorb_1}  97: ${scheduled_opmodmaxlimwinject_1}   90: 1
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_negativeRandomizeStart}    mRID
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Should Contain Client Schedule Response    2

   ${commandresponse}=     get command response and creationtime from 2030 server
   ${clientcommandstartlowerlimit}=     Evaluate    ${controlStartTime_1}-${20}
   ${clientcommandstart1}=    Get From Dictionary    ${commandresponse}    2
   Should Be True     ${clientcommandstart1} >= ${clientcommandstartlowerlimit} and ${clientcommandstart1} <= ${controlStartTime_1}

   ${cumulative_endtime_1}=    Evaluate    ${clientcommandstart1}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${3}      #first control ended

   Sleep    1s
   Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: ${scheduled_opmodmaxlimwabsorb_2}  97: ${scheduled_opmodmaxlimwinject_2}       90: 1
   ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_negativeRandomizeStart_2}    mRID
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   #second ctrl received
   Check for the schedule control status      ${control2_res}      ${1}   
   #second ctrl started 
   Check for the schedule control status      ${control2_res}      ${2}  
   ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

   Should Be Equal    ${cumulative_endtime_1}    ${ctrl_start_time}
   ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
   Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
   ${control2_res}=    get response and response time from mrid    ${mrid_2}
   Check for the schedule control status      ${control2_res}      ${3}      #second control ended

   Length should be      ${active_list}     ${4}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: ${def_opmodmaxlimwabsorb}    97: ${def_opmodmaxlimwinject}    90: 1

#----------------------------------------------Offline Behaviour cases ---------------------------------
Ieee2030-ST-APLimit-CD-TargetW-FixedW-OfflineBehvr-DcapBased-FDEna-WithDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos_dcap10}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    setup portForwarder
   ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000   

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop portForwarder
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${ctrl_duration}=   Set Variable          ${300}
   ${def_opmodtargetw}=        Set Variable     ${4000}
   ${def_opmodfixedw}=        Set Variable     ${800}
   ${scheduled_opmodtargetw}=        Set Variable     ${1111}
   ${scheduled_opmodfixedw}=        Set Variable     ${222}

   ${mrid_1}=       get Tag Value In Config    ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    
   
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_Aplimit_CD_opmodtargetw_opmodfixedw_FDEna}    Node_2
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep    2s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodtargetw}  97: ${scheduled_opmodfixedw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodtargetw}   97: ${scheduled_opmodfixedw}       90: 1      90: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${def_opmodtargetw}   97: ${def_opmodfixedw}

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${def_opmodtargetw}   97: ${def_opmodfixedw}     90: 1 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]        96: ${scheduled_opmodtargetw}  97: ${scheduled_opmodfixedw}   90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${4}  #ctrl started again for 2 opmod in same control 
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       96: ${scheduled_opmodtargetw}   97: ${scheduled_opmodfixedw}       90: 1      90: 0

Ieee2030-ST-APLimit-CD-TargetW-FixedW-OfflineBehvr-TimeBased-FDEna-WithDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all          
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    setup portForwarder
   ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000   

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop portForwarder
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${ctrl_duration}=   Set Variable          ${300}
   ${def_opmodtargetw}=        Set Variable     ${4000}
   ${def_opmodfixedw}=        Set Variable     ${800}
   ${scheduled_opmodtargetw}=        Set Variable     ${1111}
   ${scheduled_opmodfixedw}=        Set Variable     ${222}

   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    
   
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_Aplimit_CD_opmodtargetw_opmodfixedw_FDEnaTimeOffline}    Node_2
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep    2s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodtargetw}  97: ${scheduled_opmodfixedw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodtargetw}   97: ${scheduled_opmodfixedw}       90: 1      90: 0
   Log     ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${def_opmodtargetw}   97: ${def_opmodfixedw}

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${def_opmodtargetw}   97: ${def_opmodfixedw}     90: 1 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]        96: ${scheduled_opmodtargetw}  97: ${scheduled_opmodfixedw}   90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${4}  #ctrl started again for 2 opmod in same control 
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       96: ${scheduled_opmodtargetw}   97: ${scheduled_opmodfixedw}       90: 1      90: 0

Ieee2030-ST-APLimit-CD-TargetW-FixedW-OfflineBehvr-TimeBased-FDEna-NoDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    setup portForwarder
   ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000   

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop portForwarder
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${ctrl_duration}=   Set Variable          ${300}
   ${scheduled_opmodtargetw}=        Set Variable     ${1111}
   ${scheduled_opmodfixedw}=        Set Variable     ${222}

   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    
   
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_Aplimit_CD_opmodtargetw_opmodfixedw_FDEnaTimeOffline}    Node_2
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep    2s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodtargetw}  97: ${scheduled_opmodfixedw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodtargetw}   97: ${scheduled_opmodfixedw}       90: 1      90: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]

   #make server offline
   stop portForwarder
   #check for active set reg on active with the disable
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       90: 0 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]        96: ${scheduled_opmodtargetw}  97: ${scheduled_opmodfixedw}   90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${4}  #ctrl started again for 2 opmod in same control 
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       96: ${scheduled_opmodtargetw}   97: ${scheduled_opmodfixedw}       90: 1      90: 0

Ieee2030-ST-APLimit-CD-TargetW-FixedW-OfflineBehvr-TimeBased-FDDisabled-NoDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    setup portForwarder
   ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000   

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop portForwarder
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${ctrl_duration}=   Set Variable          ${300}
   ${scheduled_opmodtargetw}=        Set Variable     ${1111}
   ${scheduled_opmodfixedw}=        Set Variable     ${222}

   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    
   
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_Aplimit_CD_opmodtargetw_opmodfixedw_FDDisTimeOffline}    Node_2
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep    2s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodtargetw}   97: ${scheduled_opmodfixedw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodtargetw}    97: ${scheduled_opmodfixedw}       90: 1      90: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]

   #make server offline
   stop portForwarder
   #check for active set reg on active with the disable
   Sleep      ${offlineTimeout}
   Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${scheduled_opmodtargetw}     97: ${scheduled_opmodfixedw}       90: 1
   Length should be      ${Schedule_list}     ${1}

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]        96: ${scheduled_opmodtargetw}  97: ${scheduled_opmodfixedw}   90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${6}     ${0}  #check canceled response is not coming
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started wil not repeat for 2 opmod in same control 
   Length should be      ${Schedule_list}     ${1}

Ieee2030-ST-APLimit-CD-TargetW-FixedW-OfflineBehvr-TimeBased-FDDisabled-WithDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all          
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    setup portForwarder
   ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000   

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop portForwarder
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${ctrl_duration}=   Set Variable          ${300}
   ${def_opmodtargetw}=        Set Variable     ${4000}
   ${def_opmodfixedw}=        Set Variable     ${800}
   ${scheduled_opmodtargetw}=        Set Variable     ${1111}
   ${scheduled_opmodfixedw}=        Set Variable     ${222}

   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    
   
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_Aplimit_CD_opmodtargetw_opmodfixedw_FDDisTimeOffline}    Node_2
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep    2s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodtargetw}  97: ${scheduled_opmodfixedw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodtargetw}   97: ${scheduled_opmodfixedw}       90: 1      90: 0
   Log     ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${def_opmodtargetw}   97: ${def_opmodfixedw}

   #make server offline
   stop portForwarder
   #check for active set reg on active with the disable
   Sleep      ${offlineTimeout}
   Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${scheduled_opmodtargetw}     97: ${scheduled_opmodfixedw}       90: 1
   Length should be      ${Schedule_list}     ${1}

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]        96: ${scheduled_opmodtargetw}  97: ${scheduled_opmodfixedw}   90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${6}     ${0}  #check canceled response is not coming
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started wil not repeat for 2 opmod in same control 
   Length should be      ${Schedule_list}     ${1}


Ieee2030-ST-APLimit-CD-LimPctWAbsorb-LimW-OfflineBehvr-DcapBased-FDEna-WithDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all     
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos_dcap10}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    setup portForwarder
   ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000   

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop portForwarder
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${ctrl_duration}=   Set Variable          ${300}
   ${def_opmodlimpctwabsorb}=        Set Variable     ${700}
   ${def_opmodlimw}=        Set Variable     ${200}
   ${scheduled_opmodlimpctwabsorb}=        Set Variable     ${777}
   ${scheduled_opmodlimw}=        Set Variable     ${222}

   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    
   
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_Aplimit_CD_LimPctWAbsorb_LimW_FDEna}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep    2s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodlimpctwabsorb}  97: ${scheduled_opmodlimw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodlimpctwabsorb}   97: ${scheduled_opmodlimw}       90: 1      90: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${def_opmodlimpctwabsorb}   97: ${def_opmodlimw}

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${def_opmodlimpctwabsorb}   97: ${def_opmodlimw}     90: 1 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]        96: ${scheduled_opmodlimpctwabsorb}  97: ${scheduled_opmodlimw}   90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${4}  #ctrl started again for 2 opmod in same control 
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       96: ${scheduled_opmodlimpctwabsorb}   97: ${scheduled_opmodlimw}       90: 1      90: 0

Ieee2030-ST-APLimit-CD-LimPctWAbsorb-LimW-OfflineBehvr-TimeBased-FDEna-WithDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    setup portForwarder
   ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000   

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop portForwarder
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${ctrl_duration}=   Set Variable          ${300}
   ${def_opmodlimpctwabsorb}=        Set Variable     ${700}
   ${def_opmodlimw}=        Set Variable     ${200}
   ${scheduled_opmodlimpctwabsorb}=        Set Variable     ${777}
   ${scheduled_opmodlimw}=        Set Variable     ${222}

   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    
   
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_Aplimit_CD_LimPctWAbsorb_LimW_FDEna_OfflineTimeRes}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep    2s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodlimpctwabsorb}  97: ${scheduled_opmodlimw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodlimpctwabsorb}   97: ${scheduled_opmodlimw}       90: 1      90: 0
   Log     ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${def_opmodlimpctwabsorb}   97: ${def_opmodlimw}

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${def_opmodlimpctwabsorb}   97: ${def_opmodlimw}     90: 1 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]        96: ${scheduled_opmodlimpctwabsorb}  97: ${scheduled_opmodlimw}   90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${4}  #ctrl started again for 2 opmod in same control 
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       96: ${scheduled_opmodlimpctwabsorb}   97: ${scheduled_opmodlimw}       90: 1      90: 0

Ieee2030-ST-APLimit-CD-LimPctWAbsorb-LimW-OfflineBehvr-TimeBased-FDEna-NoDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all 
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    setup portForwarder
   ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000   

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop portForwarder
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${ctrl_duration}=   Set Variable          ${300}
   ${scheduled_opmodlimpctwabsorb}=        Set Variable     ${777}
   ${scheduled_opmodlimw}=        Set Variable     ${222}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    
   
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_Aplimit_CD_LimPctWAbsorb_LimW_FDEna_OfflineTimeRes}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep    2s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodlimpctwabsorb}  97: ${scheduled_opmodlimw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodlimpctwabsorb}   97: ${scheduled_opmodlimw}       90: 1      90: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]

   #make server offline
   stop portForwarder
   #check for active set reg on active with the disable
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       90: 0 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]        96: ${scheduled_opmodlimpctwabsorb}  97: ${scheduled_opmodlimw}   90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${4}  #ctrl started again for 2 opmod in same control 
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       96: ${scheduled_opmodlimpctwabsorb}   97: ${scheduled_opmodlimw}       90: 1      90: 0

Ieee2030-ST-APLimit-CD-LimPctWAbsorb-LimW-OfflineBehvr-TimeBased-FDDisabled-NoDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    setup portForwarder
   ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000   

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop portForwarder
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${ctrl_duration}=   Set Variable          ${300}
   ${scheduled_opmodlimpctwabsorb}=        Set Variable     ${777}
   ${scheduled_opmodlimw}=        Set Variable     ${222}

   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    
   
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_Aplimit_CD_LimPctWAbsorb_LimW_FDDis_OfflineTimeRes}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep    2s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodlimpctwabsorb}   97: ${scheduled_opmodlimw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodlimpctwabsorb}    97: ${scheduled_opmodlimw}       90: 1      90: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]

   #make server offline
   stop portForwarder
   #check for active set reg on active with the disable
   Sleep      ${offlineTimeout}
   Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${scheduled_opmodlimpctwabsorb}     97: ${scheduled_opmodlimw}       90: 1
   Length should be      ${Schedule_list}     ${1}

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]        96: ${scheduled_opmodlimpctwabsorb}  97: ${scheduled_opmodlimw}   90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${6}     ${0}  #check canceled response is not coming
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started wil not repeat for 2 opmod in same control 
   Length should be      ${Schedule_list}     ${1}

Ieee2030-ST-APLimit-CD-LimPctWAbsorb-LimW-OfflineBehvr-TimeBased-FDDisabled-WithDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all          
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    setup portForwarder
   ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000   

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop portForwarder
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions

   ${ctrl_duration}=   Set Variable          ${300}
   ${def_opmodlimpctwabsorb}=        Set Variable     ${700}
   ${def_opmodlimw}=        Set Variable     ${200}
   ${scheduled_opmodlimpctwabsorb}=        Set Variable     ${777}
   ${scheduled_opmodlimw}=        Set Variable     ${222}

   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    
   
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_pos}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_Aplimit_CD_LimPctWAbsorb_LimW_FDDis_OfflineTimeRes}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep    2s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodlimpctwabsorb}  97: ${scheduled_opmodlimw}   90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodlimpctwabsorb}   97: ${scheduled_opmodlimw}       90: 1      90: 0
   Log     ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${def_opmodlimpctwabsorb}   97: ${def_opmodlimw}

   #make server offline
   stop portForwarder
   #check for active set reg on active with the disable
   Sleep      ${offlineTimeout}
   Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${scheduled_opmodlimpctwabsorb}     97: ${scheduled_opmodlimw}       90: 1
   Length should be      ${Schedule_list}     ${1}

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]        96: ${scheduled_opmodlimpctwabsorb}  97: ${scheduled_opmodlimw}   90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${6}     ${0}  #check canceled response is not coming
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started wil not repeat for 2 opmod in same control 
   Length should be      ${Schedule_list}     ${1}

#----------------------------------------Control Mode Scheme------------------------------------------
Ieee2030-ST-TCP-APLIMit-ControlModeSchemeTimeout-0ms
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_without_default_Schedule_controls_prgmlst_poll_1sec}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Set Control Mode Register Auto Reset    ${0}
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${Ieee2030_ST_TCP_APLIMit_ControlModeSchemeTimeout_0ms}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   Wait Until Keyword Succeeds    7x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

   ${mrid_def_ctrl}=       Get Element Text      ${db_srv_OpModMaxLimWAbsorb_OpModMaxLimWInject_default_ctrl}      ./DefaultDERControl/mRID
   ${opModMaxLimWAbsorb_value_dflt}=          Get Element Text      ${db_srv_OpModMaxLimWAbsorb_OpModMaxLimWInject_default_ctrl}      ./DefaultDERControl/DERControlBase_opModMaxLimWAbsorb_value
   ${opModMaxLimWInject_value_dflt}=          Get Element Text      ${db_srv_OpModMaxLimWAbsorb_OpModMaxLimWInject_default_ctrl}      ./DefaultDERControl/DERControlBase_opModMaxLimWInject_value

   #Verify that the Default Control and Active Control Registers are written within two consecutive program list polls (pollrate - 2 seconds) after a value change in the Default Control Base
   FOR    ${i}    IN RANGE     ${5}
      ${modified_opModMaxLimWAbsorb_value_dflt}=    Set Variable    ${opModMaxLimWAbsorb_value_dflt}
      ${modified_opModMaxLimWInject_value_dflt}=    Set Variable    ${opModMaxLimWInject_value_dflt}
      IF    ${i} == ${0} 
         Configure 2030.5 server    ${db_srv_OpModMaxLimWAbsorb_OpModMaxLimWInject_default_ctrl}
      ELSE
         ${modified_opModMaxLimWAbsorb_value_dflt}=    Evaluate    int(${opModMaxLimWAbsorb_value_dflt}+${i}*${10})
         ${modified_opModMaxLimWInject_value_dflt}=    Evaluate    int(${opModMaxLimWInject_value_dflt}+${i}*${10})
         &{res_data}=      Create Dictionary    opModMaxLimWAbsorb_value=${modified_opModMaxLimWAbsorb_value_dflt}    opModMaxLimWInject_value=${modified_opModMaxLimWInject_value_dflt}
         Modify the Multiple Control Values On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      ${res_data}   # Wait for 3 seconds—2 seconds for two polls of the program list and 1 second offset for simulator broker publishing.
         Modify the Multiple Control Values On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      ${res_data}
      END
      # Wait for a poll of program list to get completed
      Wait Until Keyword Succeeds    3x    1s    Length should be    ${default_list}    ${i+2}
      Wait Until Keyword Succeeds    2x    1s    Length should be    ${active_list}    ${i+2}
      Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i+1}]    96: ${modified_opModMaxLimWAbsorb_value_dflt}  97: ${modified_opModMaxLimWInject_value_dflt}
      Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i+1}]    96: ${modified_opModMaxLimWAbsorb_value_dflt}  97: ${modified_opModMaxLimWInject_value_dflt}  90: 1
   END

   ${mrid_sched_ctrl}=     Get Element Text     ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}     ./DERControl/mRID
   ${opModMaxLimWAbsorb_value_sched}=          Get Element Text      ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}      ./DERControl/DERControlBase_opModMaxLimWAbsorb_value
   ${opModMaxLimWInject_value_sched}=          Get Element Text      ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}      ./DERControl/DERControlBase_opModMaxLimWInject_value
   ${currtime}=    get current time from server

   #Verify that the Schedule Control and Active Control Registers are written within two consecutive program list polls (pollrate - 2 seconds) after a value change in the Default Control Base
   FOR    ${i}    IN RANGE    ${5}
      ${modified_opModMaxLimWAbsorb_value_sched}=    Set Variable    ${opModMaxLimWAbsorb_value_sched}
      ${modified_opModMaxLimWInject_value_sched}=    Set Variable    ${opModMaxLimWInject_value_sched}
      IF    ${i} == ${0} 
         Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    ${currtime}    ${0}     ${50}   
      ELSE
         ${modified_opModMaxLimWAbsorb_value_sched}=    Evaluate    int(${opModMaxLimWAbsorb_value_sched}+${i}*${11})
         ${modified_opModMaxLimWInject_value_sched}=    Evaluate    int(${opModMaxLimWInject_value_sched}+${i}*${11})
         &{res_data}=      Create Dictionary    opModMaxLimWAbsorb_value=${modified_opModMaxLimWAbsorb_value_sched}    opModMaxLimWInject_value=${modified_opModMaxLimWInject_value_sched}
         Modify the Multiple Control Values On Existing Control       Control1       ${mrid_sched_ctrl}      ${res_data}    # Wait for 3 seconds—2 seconds for two polls of the program list and 1 second offset for simulator broker publishing.
         Modify the Multiple Control Values On Existing Control       Control1       ${mrid_sched_ctrl}      ${res_data}
      END
      # Wait for a poll of program list to get completed
      Wait Until Keyword Succeeds    3x    1s    Length should be    ${Schedule_list}    ${i+2}
      Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[${i+1}]    96: ${modified_opModMaxLimWAbsorb_value_sched}  97: ${modified_opModMaxLimWInject_value_sched}  90: 1    90: 0
      Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i+6}]    96: ${modified_opModMaxLimWAbsorb_value_sched}  97: ${modified_opModMaxLimWInject_value_sched}  90: 1
      Wait Until Keyword Succeeds    2x    1s    Length should be    ${active_list}    ${i+7}
   END

Ieee2030-ST-TCP-APLIMit-ControlModeScheme-Disable
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_without_default_Schedule_controls_prgmlst_poll_1sec}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Set Control Mode Register Auto Reset    ${0}
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${Ieee2030_ST_TCP_APLIMit_ControlModeSchemeTimeout_Disable}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   Wait Until Keyword Succeeds    7x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

   ${mrid_def_ctrl}=       Get Element Text      ${db_srv_OpModMaxLimWAbsorb_OpModMaxLimWInject_default_ctrl}      ./DefaultDERControl/mRID
   ${opModMaxLimWAbsorb_value_dflt}=          Get Element Text      ${db_srv_OpModMaxLimWAbsorb_OpModMaxLimWInject_default_ctrl}      ./DefaultDERControl/DERControlBase_opModMaxLimWAbsorb_value
   ${opModMaxLimWInject_value_dflt}=          Get Element Text      ${db_srv_OpModMaxLimWAbsorb_OpModMaxLimWInject_default_ctrl}      ./DefaultDERControl/DERControlBase_opModMaxLimWInject_value

   #Verify that the Default Control and Active Control Registers are written within two consecutive program list polls (pollrate - 2 seconds) after a value change in the Default Control Base
   FOR    ${i}    IN RANGE     ${5}
      ${modified_opModMaxLimWAbsorb_value_dflt}=    Set Variable    ${opModMaxLimWAbsorb_value_dflt}
      ${modified_opModMaxLimWInject_value_dflt}=    Set Variable    ${opModMaxLimWInject_value_dflt}
      IF    ${i} == ${0} 
         Configure 2030.5 server    ${db_srv_OpModMaxLimWAbsorb_OpModMaxLimWInject_default_ctrl}
      ELSE
         ${modified_opModMaxLimWAbsorb_value_dflt}=    Evaluate    int(${opModMaxLimWAbsorb_value_dflt}+${i}*${10})
         ${modified_opModMaxLimWInject_value_dflt}=    Evaluate    int(${opModMaxLimWInject_value_dflt}+${i}*${10})
         &{res_data}=      Create Dictionary    opModMaxLimWAbsorb_value=${modified_opModMaxLimWAbsorb_value_dflt}    opModMaxLimWInject_value=${modified_opModMaxLimWInject_value_dflt}
         Modify the Multiple Control Values On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      ${res_data}   # Wait for 3 seconds—2 seconds for two polls of the program list and 1 second offset for simulator broker publishing.
         Modify the Multiple Control Values On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      ${res_data}
      END
      Wait Until Keyword Succeeds    3x    1s    Length should be    ${default_list}    ${i+2}
      Wait Until Keyword Succeeds    2x    1s    Length should be    ${active_list}    ${i+2}
      Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i+1}]    96: ${modified_opModMaxLimWAbsorb_value_dflt}  97: ${modified_opModMaxLimWInject_value_dflt}
      Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i+1}]    96: ${modified_opModMaxLimWAbsorb_value_dflt}  97: ${modified_opModMaxLimWInject_value_dflt}  90: 1
      Log    ${default_list}
      Log    ${active_list}
   END

   ${mrid_sched_ctrl}=     Get Element Text     ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}     ./DERControl/mRID
   ${opModMaxLimWAbsorb_value_sched}=          Get Element Text      ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}      ./DERControl/DERControlBase_opModMaxLimWAbsorb_value
   ${opModMaxLimWInject_value_sched}=          Get Element Text      ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}      ./DERControl/DERControlBase_opModMaxLimWInject_value
   ${currtime}=    get current time from server

   #Verify that the Schedule Control and Active Control Registers are written within two consecutive program list polls (pollrate - 2 seconds) after a value change in the Default Control Base
   FOR    ${i}    IN RANGE    ${5}
      ${modified_opModMaxLimWAbsorb_value_sched}=    Set Variable    ${opModMaxLimWAbsorb_value_sched}
      ${modified_opModMaxLimWInject_value_sched}=    Set Variable    ${opModMaxLimWInject_value_sched}
      IF    ${i} == ${0} 
         Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    ${currtime}    ${0}     ${50}   
      ELSE
         ${modified_opModMaxLimWAbsorb_value_sched}=    Evaluate    int(${opModMaxLimWAbsorb_value_sched}+${i}*${11})
         ${modified_opModMaxLimWInject_value_sched}=    Evaluate    int(${opModMaxLimWInject_value_sched}+${i}*${11})
         &{res_data}=      Create Dictionary    opModMaxLimWAbsorb_value=${modified_opModMaxLimWAbsorb_value_sched}    opModMaxLimWInject_value=${modified_opModMaxLimWInject_value_sched}
         Modify the Multiple Control Values On Existing Control       Control1       ${mrid_sched_ctrl}      ${res_data}    # Wait for 3 seconds—2 seconds for two polls of the program list and 1 second offset for simulator broker publishing.
         Modify the Multiple Control Values On Existing Control       Control1       ${mrid_sched_ctrl}      ${res_data}
      END
      Wait Until Keyword Succeeds    3x    1s    Length should be    ${Schedule_list}    ${i+2}
      Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[${i+1}]    96: ${modified_opModMaxLimWAbsorb_value_sched}  97: ${modified_opModMaxLimWInject_value_sched}  90: 1    90: 0
      Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i+6}]    96: ${modified_opModMaxLimWAbsorb_value_sched}  97: ${modified_opModMaxLimWInject_value_sched}  90: 1
      Wait Until Keyword Succeeds    2x    1s    Length should be    ${active_list}    ${i+7}
   END

Ieee2030-ST-TCP-APLimit-ControlModeSchemeTimeout-10s
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_with_default_ctrl__OpModMaxLimWAbsorb_OpModMaxLimWInject}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Set Control Mode Register Auto Reset    ${0}
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${Ieee2030_ST_TCP_APLimit_ControlModeSchemeTimeout_10s}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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
   
   ${opModMaxLimWAbsorb_value_dflt}=          Get Element Text      ${db_srv_with_default_ctrl__OpModMaxLimWAbsorb_OpModMaxLimWInject}      ./DefaultDERControl/DERControlBase_opModMaxLimWAbsorb_value
   ${opModMaxLimWInject_value_dflt}=          Get Element Text      ${db_srv_with_default_ctrl__OpModMaxLimWAbsorb_OpModMaxLimWInject}      ./DefaultDERControl/DERControlBase_opModMaxLimWInject_value

   Wait Until Keyword Succeeds    7x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${default_list}     ${1}
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${1}

   ${mrid_sched_ctrl}=     Get Element Text     ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}     ./DERControl/mRID

   ${opModMaxLimWAbsorb_value_sched}=          Get Element Text      ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}      ./DERControl/DERControlBase_opModMaxLimWAbsorb_value
   ${opModMaxLimWInject_value_sched}=          Get Element Text      ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}      ./DERControl/DERControlBase_opModMaxLimWInject_value

   #Verify the Control Scheme Timeout(i.e., 10 seconds) to be applicable for Active registers
   ${currtime}=    get current time from server
   #Schedule a control with duration less than the Control scheme timeout to start in 15 seconds
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    ${currtime}    ${15}     ${5}   
   Wait Until Keyword Succeeds    12x    1s    Length should be    ${Schedule_list}    ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[${1}]  96: ${opModMaxLimWAbsorb_value_sched}  97: ${opModMaxLimWInject_value_sched}  90: 1  90: 0    
   
   #Wait for the schedule control to be active (start offset is 15 seconds)
   Wait Until Keyword Succeeds    17x    1s    Length should be    ${active_list}    ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[${1}]  96: ${opModMaxLimWAbsorb_value_sched}  97: ${opModMaxLimWInject_value_sched}  90: 1 

   #Wait for the default control to be written after the schedule control is over (considering the control scheme timeout of 10 seconds)
   Wait Until Keyword Succeeds    12x    1s    Length should be    ${active_list}    ${3}
   ${default_over_schedule_write_time}=    get current time from server
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[${2}]  96: ${opModMaxLimWAbsorb_value_dflt}  97: ${opModMaxLimWInject_value_dflt}  90: 1

   #Verify the active register has the schedule control with the duration of 5 seconds to remain active till the control scheme timeout (i.e., 10 seconds)
   ${actual_schedule_ctrl_active_duration}=    Evaluate    ${default_over_schedule_write_time}-${controlstarttime}
   Should Be True    ${actual_schedule_ctrl_active_duration}>=9 and ${actual_schedule_ctrl_active_duration}<=12

   ${srv_control_data}=    get response and response time from mrid    ${mrid_sched_ctrl}

   #Verify the Control Scheme Timeout(i.e., 10 seconds) to be applicable for Default registers
   ${mrid_def_ctrl}=       Get Element Text      ${db_srv_with_default_ctrl__OpModMaxLimWAbsorb_OpModMaxLimWInject}      ./DefaultDERControl/mRID
   ${modified_opModMaxLimWAbsorb_value_dflt}=    Evaluate    int(${opModMaxLimWAbsorb_value_dflt}+${100})
   ${modified_opModMaxLimWInject_value_dflt}=    Evaluate    int(${opModMaxLimWInject_value_dflt}+${100})
   
   #Modify the existing default control and record the time at which the modify value is being written to default registers
   &{res_data}=      Create Dictionary    opModMaxLimWAbsorb_value=${modified_opModMaxLimWAbsorb_value_dflt}    opModMaxLimWInject_value=${modified_opModMaxLimWInject_value_dflt}
   Modify the Multiple Control Values On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      ${res_data} 
   Wait Until Keyword Succeeds    12x    1s    Length should be    ${default_list}    ${2}
   ${first_default_modify_time}=    get current time from server

   ${modified_opModMaxLimWAbsorb_value_dflt}=    Evaluate    int(${modified_opModMaxLimWAbsorb_value_dflt}+${100})
   ${modified_opModMaxLimWInject_value_dflt}=    Evaluate    int(${modified_opModMaxLimWInject_value_dflt}+${100})
   
   #Modify the existing default control for the second time and record the time at which the modify is being written to default registers
   &{res_data}=      Create Dictionary    opModMaxLimWAbsorb_value=${modified_opModMaxLimWAbsorb_value_dflt}    opModMaxLimWInject_value=${modified_opModMaxLimWInject_value_dflt}
   Modify the Multiple Control Values On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      ${res_data} 
   Wait Until Keyword Succeeds    12x    1s    Length should be    ${default_list}    ${3}
   ${second_default_modify_time}=    get current time from server

   #The difference in write time for consecutive modify should be around the control mode scheme timeout
   ${default_modify_value_write_time_difference}=    Evaluate     ${second_default_modify_time}-${first_default_modify_time}
   Should Be True    ${default_modify_value_write_time_difference}>=9 and ${default_modify_value_write_time_difference}<=12

   #Verify the Control Scheme Timeout(i.e., 10 seconds) to be applicable for Schedule registers
   @{sched_ctrl_mRID_list}=    Create List    800200005f34310e00000005000010c7    8002000067d6d9b3be407450000010c7    	8002000067d85631195cc936000010c7
 
   #Scheudle a control for a write in schedule registers
   ${modified_opModMaxLimWAbsorb_value_sched}=    Evaluate    int(${opModMaxLimWAbsorb_value_dflt}+${100})
   ${modified_opModMaxLimWInject_value_sched}=    Evaluate    int(${opModMaxLimWInject_value_dflt}+${100})
   ${modified_ctrl_file}=    Change Tag Value in Control DB file    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    DERControlBase_opModMaxLimWAbsorb_value    ${modified_opModMaxLimWAbsorb_value_sched}
   ${modified_ctrl_file}=    Change Tag Value in Control DB file    ${modified_ctrl_file}    DERControlBase_opModMaxLimWInject_value    ${modified_opModMaxLimWInject_value_sched}
   ${modified_ctrl_file}=    Change Tag Value in Control DB file    ${modified_ctrl_file}    href    /DERControlList/Control1/2    
   ${modified_ctrl_file}=    Change Tag Value in Control DB file    ${modified_ctrl_file}    _name    2    
   ${modified_ctrl_file}=    Change Tag Value in Control DB file    ${modified_ctrl_file}    mRID    ${sched_ctrl_mRID_list}[1]
   Schedule controls in server db file for start time in epoc and duration    ${modified_ctrl_file}    ${currtime}    ${30}     ${60}  
   Wait Until Keyword Succeeds    12x    1s    Length should be    ${Schedule_list}    ${4}
   ${second_sched_write_time}=     get current time from server
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[3]  96: ${modified_opModMaxLimWAbsorb_value_sched}  97: ${modified_opModMaxLimWInject_value_sched}  90: 1  90: 0

   #Scheudle a control for a consecutive write in the schedule registers
   ${second_modified_opModMaxLimWAbsorb_value_sched}=    Evaluate    int(${modified_opModMaxLimWAbsorb_value_sched}+${100})
   ${second_modified_opModMaxLimWInject_value_sched}=    Evaluate    int(${modified_opModMaxLimWInject_value_sched}+${100})
   ${modified_ctrl_file}=    Change Tag Value in Control DB file    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    DERControlBase_opModMaxLimWAbsorb_value    ${second_modified_opModMaxLimWAbsorb_value_sched}
   ${modified_ctrl_file}=    Change Tag Value in Control DB file    ${modified_ctrl_file}    DERControlBase_opModMaxLimWInject_value    ${second_modified_opModMaxLimWInject_value_sched}
   ${modified_ctrl_file}=    Change Tag Value in Control DB file    ${modified_ctrl_file}    href    /DERControlList/Control1/3
   ${modified_ctrl_file}=    Change Tag Value in Control DB file    ${modified_ctrl_file}    _name    3    
   ${modified_ctrl_file}=    Change Tag Value in Control DB file    ${modified_ctrl_file}    mRID    ${sched_ctrl_mRID_list}[2]
   Schedule controls in server db file for start time in epoc and duration    ${modified_ctrl_file}    ${currtime}    ${30}     ${60}  
   Wait Until Keyword Succeeds    12x    1s    Length should be    ${Schedule_list}    ${5}
   ${third_sched_write_time}=     get current time from server
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[4]  96: ${second_modified_opModMaxLimWAbsorb_value_sched}    97: ${second_modified_opModMaxLimWInject_value_sched}  90: 1  90: 0   # Check for latest control values, as they supersede previous ones
   
   #Differece in writes to schedule registers should be around the control mode scheme timeout (i.e., 10 seconds)
   ${schedule_controls_write_time_difference}=    Evaluate     ${third_sched_write_time}-${second_sched_write_time}
   Should Be True    ${schedule_controls_write_time_difference}>=9 and ${schedule_controls_write_time_difference}<=12

Ieee2030-ST-TCP-APLimit-ControlModeSchemeTimeout-2mint
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_without_default_Schedule_controls_prgmlst_poll_10sec}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Set Control Mode Register Auto Reset    ${0}
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${Ieee2030_ST_TCP_APLimit_ControlModeSchemeTimeout_2mint}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   Wait Until Keyword Succeeds    7x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
   
   ${first_control_write_time}=    get current time from server

   #Add a default control
   Configure 2030.5 server    ${db_srv_OpModMaxLimWAbsorb_OpModMaxLimWInject_default_ctrl}
   
   # Schedule a control that has duration less than 2 mins
   ${currtime}=    get current time from server
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    ${currtime}    ${130}     ${60}   
   
   # Wait for a poll of program list to get completed
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    13x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 

   # Ensure that the write hasn't happened for any of the registers
   Length should be      ${Schedule_list}     ${1}
   Length should be      ${default_list}     ${1}
   Length should be      ${active_list}     ${1}

   # Now schedule a control that exceeds the write timeout
   ${opModMaxLimWAbsorb_value_sched}=          Get Element Text      ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}      ./DERControl/DERControlBase_opModMaxLimWAbsorb_value
   ${opModMaxLimWInject_value_sched}=          Get Element Text      ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}        ./DERControl/DERControlBase_opModMaxLimWInject_value

   ${opModMaxLimWAbsorb_value_dflt}=          Get Element Text      ${db_srv_OpModMaxLimWAbsorb_OpModMaxLimWInject_default_ctrl}      ./DefaultDERControl/DERControlBase_opModMaxLimWAbsorb_value
   ${opModMaxLimWInject_value_dflt}=          Get Element Text      ${db_srv_OpModMaxLimWAbsorb_OpModMaxLimWInject_default_ctrl}      ./DefaultDERControl/DERControlBase_opModMaxLimWInject_value
   
   Wait Until Keyword Succeeds    121x    1s    Length should be      ${active_list}     ${2}
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${2}
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${default_list}     ${2}

   ${second_control_write_time}=    get current time from server

   ${write_time_difference}=        Evaluate    ${second_control_write_time}-${first_control_write_time}
   Should Be True    ${write_time_difference}>=${118} and ${write_time_difference}<=${122}

   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: ${opModMaxLimWAbsorb_value_sched}  97: ${opModMaxLimWInject_value_sched}  90: 1    90: 0
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: ${opModMaxLimWAbsorb_value_dflt}  97: ${opModMaxLimWInject_value_dflt}  90: 1
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[1]    96: ${opModMaxLimWAbsorb_value_dflt}  97: ${opModMaxLimWInject_value_dflt}  
   Log    ${active_list}
   Log    ${Schedule_list}
   Log    ${default_list}

Ieee2030-ST-TCP-APLimit-ControlModeScheme-RegisterFeedback
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_without_default_Schedule_controls_prgmlst_poll_10sec}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Set Control Mode Register Auto Reset    ${0}     # COntrol Mode Register value will not be reset after writes
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${Ieee2030_ST_TCP_APLimit_ControlModeScheme_RegisterFeedback}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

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

   Wait Until Keyword Succeeds    7x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   #Now with this initial write the control mode regosters have set to 1

   #Add a default control
   Configure 2030.5 server    ${db_srv_OpModMaxLimWAbsorb_OpModMaxLimWInject_default_ctrl}
   
   # Add a Schedule control
   ${currtime}=    get current time from server
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    ${currtime}    ${60}     ${60}   

   # Wait for a poll of program list to get completed
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    13x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 

   Sleep    2s

   # Ensure that the write hasn't happened for any of the registers
   Length should be      ${Schedule_list}     ${1}
   Length should be      ${default_list}     ${1}
   Length should be      ${active_list}     ${1}

   # Write the register values of Control Mode Registers to 0
   Set Schedule Transfer Register Value    ${45000}    0000
   Set Schedule Transfer Register Value    ${46000}    0000
   Set Schedule Transfer Register Value    ${47000}    0000

   # With the ControlModeRegister Values set to 0, modbus will write the pending control values
   Wait Until Keyword Succeeds    4x    1s    Length should be      ${active_list}     ${2}
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${2}
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${default_list}     ${2}

   ${opModMaxLimWAbsorb_value_sched}=          Get Element Text      ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}      ./DERControl/DERControlBase_opModMaxLimWAbsorb_value
   ${opModMaxLimWInject_value_sched}=          Get Element Text      ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}        ./DERControl/DERControlBase_opModMaxLimWInject_value
   
   ${opModMaxLimWAbsorb_value_dflt}=          Get Element Text      ${db_srv_OpModMaxLimWAbsorb_OpModMaxLimWInject_default_ctrl}      ./DefaultDERControl/DERControlBase_opModMaxLimWAbsorb_value
   ${opModMaxLimWInject_value_dflt}=          Get Element Text      ${db_srv_OpModMaxLimWAbsorb_OpModMaxLimWInject_default_ctrl}      ./DefaultDERControl/DERControlBase_opModMaxLimWInject_value

   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: ${opModMaxLimWAbsorb_value_sched}  97: ${opModMaxLimWInject_value_sched}  90: 1    90: 0
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: ${opModMaxLimWAbsorb_value_dflt}  97: ${opModMaxLimWInject_value_dflt}  90: 1
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[1]    96: ${opModMaxLimWAbsorb_value_dflt}  97: ${opModMaxLimWInject_value_dflt}  