*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../IEEE2030.5/Resource.robot
Resource                Resource.robot
Resource                ../../GlobalResources/ScheduleTransferResource.robot
Resource                ../../GlobalResources/ModbusSimulatorResource.robot

Library                 MQTTLibrary
Library                 ../../../Libs/Utils/iputils.py
Library                 BuiltIn
Library                 Collections
Library                 DateTime
Library                 String
Library                 ../../../Libs/Custom_Requests.py
Library 	            JSONLibrary
Library             XML    use_lxml=True


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Setup 2030.5 server
# ...    AND    Setup And Run Mosquitto    secure=${0}
...    AND    Check whether Firmware is running
...    AND    Download Configuration and apply   ${config_blank}
...    AND    Transfer Modbus-scheduleTransfer simulator file to external device
...    AND    Install and License SyncConnect
...    AND    Clear Memory test logs

Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections


*** Variables ***
${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
${simulator_comport}                /dev/${EXT_DEV_COMPORT}
${testdevice_comport}               ${DEV_COMPORT}
#sct configuration

${config_Aplimit_CD_opmodtargetw_opmodfixedw}                      ${scheduleTransferFilesDir}/config_modbus_2030_Activepowerlimit_CD_OpmodtargetW_OpmodfixedW_serial.xml
${config_Aplimit_CD_opmodfixedw_opmodtargetw}                      ${scheduleTransferFilesDir}/config_modbus_2030_Activepowerlimit_CD_OpmodfixedW_OpmodtargetW_serial.xml
${config_Aplimit_CD_LimPctWAbsorb_LimW}                            ${scheduleTransferFilesDir}/config_APLimit_CD_opModMaxLimPctWAbsorb_opModMaxLimW_serial.xml
${config_Aplimit_CD_LimWAbsorb_LimWInject}                         ${scheduleTransferFilesDir}/config_APLimit_CD_opModMaxLimWAbsorb_opModMaxLimWInject_serial.xml

${config_blank}                                                    ${scheduleTransferFilesDir}/config_blank.xml

${APLimit-CD-TargetW-FixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}                   ${FALSE}
${APLimit-CD-FixedW-TargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}                   ${FALSE}
${APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}               ${FALSE}
${APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}            ${FALSE}

#serverconfig
${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}                           ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg.xml
${db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}                           ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos.xml
${db_srv_ScheduledControl}                                                           ${scheduleTransferDbDir}/serverConfig_directClient_WithoutDefault_PlPoll10.xml

${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}                               ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodtargetw_pos_OpmodfixedW_neg.xml
${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}                               ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodtargetw_neg_OpmodfixedW_pos.xml


${db_srv_DefaultCtrl_OpModMaxLimWAbsorb_pos_OpModMaxLimWInject_pos}                  ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodmaxlimwabsorb_pos_Opmodmaxlimwinject_pos.xml
${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}                              ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_LimWAbsorb_LimWInject.xml

${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos}                                     ${scheduleTransferDbDir}/serverConfig_directClient_Default_LimPctwAbsorb_pos_LimW_neg.xml
${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}                                 ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_LimPctWAbsorb_LimW.xml

*** Keywords ***
subscribe to mqtt topics
    ${Schedule_list}=    MQTTLibrary.Subscribe    topic=/1/v1/models/29346/instances/0  qos=${0}  timeout=${0}    limit=${1}
    ${default_list}=    MQTTLibrary.Subscribe     topic=/1/v1/models/29346/instances/1  qos=${0}  timeout=${0}    limit=${1}
    ${active_list}=    MQTTLibrary.Subscribe      topic=/1/v1/models/29346/instances/2  qos=${0}  timeout=${0}    limit=${1}
    set test variable      ${Schedule_list}
    set test variable      ${default_list}
    set test variable      ${active_list}

Download Configuration and apply
    [Arguments]    ${configfilelocation}
    ${bundlelocation}=    Make Config Bundle    ${configfilelocation}
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz
    Apply configuration

****Test Cases****
Ieee2030-ST-Serial-APLimit-CD-TargetW-FixedW-ScheduleCtrl-AddModify-DefaultCtrlAbsent
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial              
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    ${testdevice_comport}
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
   ...    AND    Close all connections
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
   Schedule controls in server db file for start time in epoc and duration    ${ db_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos}    ${currtime}    ${30}     ${ctrl_duration}    
   Set local Variable    ${timeinterval1}    ${controlstarttime}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    12x    1s    Length should be      ${Schedule_list}     ${2}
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
   Wait Until Keyword Succeeds    15x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]   96: ${modified_targetW_value}  97: ${modified_fixedW_value}   90: 1    90: 0
  
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    15x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

   #on ctl start
   Log    Schedule Control Started
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]      96: ${modified_targetW_value}  97: ${modified_fixedW_value}   90: 1       
   Wait Until Keyword Succeeds    25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    15x    1s    Length should be      ${active_list}     ${3}

   #on ctrl end
   Log    Schedule Control Ended
   #111 is expected ctrl value at control base  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       90: 0    #disable will be there in case of default not present and running schedule got ended
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

Ieee2030-ST-Serial-APLimit-CD-TargetW-FixedW-DefaultCtrl-AddModify-Null-NoScheduleCtrlPresent
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    ${testdevice_comport}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Close all connections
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
      Wait Until Keyword Succeeds    15x    1s    Length should be      ${active_list}     ${i+1}
      Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i}]    96: ${default_targetW_value}   97: ${default_fixedW_value}
      Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i}]    96: ${default_targetW_value}    97: ${default_fixedW_value}    90: 1
   END

    #null value in control base
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_value      ${EMPTY}
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_multiplier      ${EMPTY}
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModFixedW      ${EMPTY}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    15x    1s    Length should be      ${default_list}     ${3}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[2]    
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]     90: 0    

Ieee2030-ST-Serial-APLimit-CD-TargetW-FixedW-ScheduleCtrl-ValuesWithWrongSign
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                          
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    ${testdevice_comport}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Close all connections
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

Ieee2030-ST-Serial-APLimit-CD-TargetW-FixedW-DefaultCtrl-ValuesWithWrongSign
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                         
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
   ...    AND    post teardown actions

   Sleep    2s
   Wait Until Keyword Succeeds    12x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

Ieee2030-ST-Serial-APLimit-CD-TargetW-FixedW-ScheduleCtrlOnActive-Canceled
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                        
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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

Ieee2030-ST-Serial-APLimit-CD-TargetW-FixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    x_modbus_serial                
   Log   ${APLimit-CD-TargetW-FixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}
   Run Keyword If   '${APLimit-CD-TargetW-FixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-APLCharge-opModTargetW-ScheduledCtrl-Cancelled

Ieee2030-ST-Serial-APLimit-CD-TargetW-FixedW-DefaultCtrl-ScheduleCtrl
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                        
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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

Ieee2030-ST-Serial-APLimit-CD-TargetW-FixedW-ScheduleCtrlStartBeforeGpcStart
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                      
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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
   Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    ${testdevice_comport}
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${3}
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
    

Ieee2030-ST-Serial-APLimit-CD-TargetW-FixedW-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
   [Tags]     template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                         
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodtargetw_opmodfixedw}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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
Ieee2030-ST-Serial-APLimit-CD-FixedW-TargetW-ScheduleCtrl-AddModify-DefaultCtrlAbsent
   [Tags]     template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                       
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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

Ieee2030-ST-Serial-APLimit-CD-FixedW-TargetW-DefaultCtrl-AddModify-Null-NoScheduleCtrlPresent
   [Tags]     template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                        
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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

Ieee2030-ST-Serial-APLimit-CD-FixedW-TargetW-ScheduleCtrl-ValuesWithWrongSign
   [Tags]     template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                         
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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

Ieee2030-ST-Serial-APLimit-CD-FixedW-TargetW-DefaultCtrl-ValuesWithWrongSign
   [Tags]     template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                         
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_neg_OpModFixedW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
   ...    AND    post teardown actions
   
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

Ieee2030-ST-Serial-APLimit-CD-FixedW-TargetW-ScheduleCtrlOnActive-Canceled
   [Tags]     template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                        
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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

Ieee2030-ST-Serial-APLimit-CD-FixedW-TargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
   [Tags]     template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                        
   Log   ${APLimit-CD-FixedW-TargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}
   Run Keyword If   '${APLimit-CD-FixedW-TargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-APLCharge-opModTargetW-ScheduledCtrl-Cancelled

Ieee2030-ST-Serial-APLimit-CD-FixedW-TargetW-DefaultCtrl-ScheduleCtrl
   [Tags]     template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                          
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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

Ieee2030-ST-Serial-APLimit-CD-FixedW-TargetW-ScheduleCtrlStartBeforeGpcStart
   [Tags]     template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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
   Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    ${testdevice_comport}
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${3}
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

Ieee2030-ST-Serial-APLimit-CD-FixedW-TargetW-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
   [Tags]     template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                        
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModTargetW_pos_OpModFixedW_neg}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_opmodfixedw_opmodtargetw}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_pos_OpModFixedW_neg}    ${currtime}    ${20}     ${ctrl_duration}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
   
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
    
   Wait Until Keyword Succeeds    5x    1s    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       96: ${default_fixedW_value}   97: ${default_targetW_value}     90: 1 
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]
   
   #activating the scheduled control by adding a nonzero value to control base
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${default_targetW_modified_value}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_multiplier      0
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${default_fixedW_modified_value}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    
   ${default_targetW_modified_value}=    Evaluate    int(${default_targetW_modified_value}*${1})
   ${default_fixedW_modified_value}=    Evaluate    int(${default_fixedW_modified_value}*${-.1})
   Wait Until Keyword Succeeds    5x    1s    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]      96: ${default_fixedW_modified_value}    97: ${default_targetW_modified_value}     90: 1 
   Wait Until Keyword Succeeds    3x    1s    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[3]    96: ${default_fixedW_modified_value}    97: ${default_targetW_modified_value}     90: 1    90: 0

   #on ctrl end
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    12x    1s    Length should be      ${active_list}     ${5}
   Log    Schedule Control Ended
   #111 is expected ctrl value at control base  
   Wait Until Keyword Succeeds    3x    1s    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]       96: ${default_fixedW_value}   97: ${default_targetW_value}     90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

#next set starts
Ieee2030-ST-Serial-APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrl-AddModify-DefaultCtrlAbsent
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                        
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_LimPctWAbsorb_LimW}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
   ...    AND    post teardown actions

   ${ctrl_duration}=       Set Variable            ${20}       
   ${currtime}=    get current time from server

   ${2030_LimPctW_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}     DERControlBase_opModMaxLimPctWAbsorb
   ${2030_LimPctW_val}=    Evaluate    int(${2030_LimPctW_val}*${0.1})

   ${2030_LimW_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}    DERControlBase_opModMaxLimW
   ${2030_LimW_val}=    Evaluate    int(${2030_LimW_val}*${0.1})

   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}     mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}  

   #verifying adding of a control
   Sleep    2s
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}     ${currtime}    ${20}     ${ctrl_duration}
    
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

Ieee2030-ST-Serial-APLimit-CD-LimPctWAbsorb-LimW-DefaultCtrl-ScheduleCtrl
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_LimPctWAbsorb_LimW}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
   ...    AND    post teardown actions

   #check default is added in active set
   Sleep  2s
   ${def_opmodmaxlimpctwabsorb}=        Set Variable     ${700}
   ${def_opmodmaxlimw}=        Set Variable     ${200}
   ${scheduled_opmodmaxlimpctwabsorb}=        Set Variable     ${777}
   ${scheduled_opmodmaxlimw}=        Set Variable     ${222}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}    mRID
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${def_opmodmaxlimpctwabsorb}   97: ${def_opmodmaxlimw}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: ${def_opmodmaxlimpctwabsorb}    97: ${def_opmodmaxlimw}    90: 1
 
   #setup schedule control
   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${20}       
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}    ${currtime}    ${20}     ${ctrl_duration}    
   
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

Ieee2030-ST-Serial-APLimit-CD-LimPctWAbsorb-LimW-DefaultCtrl-AddModify-Null-NoScheduleCtrlPresent
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                              
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_LimPctWAbsorb_LimW}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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

Ieee2030-ST-Serial-APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrlOnActive-Canceled
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                        
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_LimPctWAbsorb_LimW}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
   ...    AND    post teardown actions

   ${ctrl_duration}=   Set Variable          ${20}
   ${def_opmodlimpctabsorbw}=        Set Variable     ${700}
   ${def_opmodlimw}=        Set Variable     ${200}
   ${scheduled_opmodlimpctabsorbw}=        Set Variable     ${777}
   ${scheduled_opmodlimw}=        Set Variable     ${222}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}    
    
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}    ${currtime}    ${20}     ${ctrl_duration}    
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

Ieee2030-ST-Serial-APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                       
   Log   ${APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status} 
   Run Keyword If   '${APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrlOnActive-Canceled

Ieee2030-ST-Serial-APLimit-CD-LimPctWAbsorb-LimW-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                         
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_LimPctWAbsorb_LimW}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
   ...    AND    post teardown actions

   ${currtime}=    get current time from server
   ${ctrl_duration}=       Set Variable            ${20} 
   ${default_limpctwabsorb_value}=       Set Variable     ${700}
   ${default_limw_value}=       Set Variable     ${200}
   ${default_limpctwabsorb_modified_value}=     Set Variable      ${5000}
   ${default_limw_modified_value}=     Set Variable      ${9000}

   ${scheduled_limpctwabsorb_value}=    Set Variable      ${777}
   ${scheduled_limW_value}=    Set Variable      ${222}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}    mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}         
   Sleep    2s
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}    ${currtime}    ${20}     ${ctrl_duration}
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

Ieee2030-ST-Serial-APLimit-CD-LimPctWAbsorb-LimW-ScheduleCtrlStartBeforeGpcStart
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                      
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_LimPctWAbsorb_pos_LimW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
   ...    AND    post teardown actions

   ${ctrl_duration}=   Set Variable          ${25}
   ${def_opmodlimpctwabsorb}=        Set Variable     ${700}
   ${def_opmodlimw}=        Set Variable     ${200}
   ${scheduled_opmodlimpctwabsorb}=        Set Variable     ${777}
   ${scheduled_opmodlimw}=        Set Variable     ${222}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}    
   
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimPctWAbsorb_pos_LimW_neg}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Sleep    2s
   Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_LimPctWAbsorb_LimW}    ${testdevice_comport}
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${3}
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
Ieee2030-ST-Serial-APLimit-CD-LimWAbsorb-LimWInject-DefaultCtrl-AddModify-Null-NoScheduleCtrlPresent
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                             
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModMaxLimWAbsorb_pos_OpModMaxLimWInject_pos}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_LimWAbsorb_LimWInject}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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

Ieee2030-ST-Serial-APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrl-AddModify-DefaultCtrlAbsent
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                        
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_LimWAbsorb_LimWInject}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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

Ieee2030-ST-Serial-APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrlOnActive-Canceled
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                         
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModMaxLimWAbsorb_pos_OpModMaxLimWInject_pos}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_LimWAbsorb_LimWInject}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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

Ieee2030-ST-Serial-APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                       
   Log   ${APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status} 
   Run Keyword If   '${APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrlOnActive-Canceled

Ieee2030-ST-Serial-APLimit-CD-LimWAbsorb-LimWInject-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                            
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModMaxLimWAbsorb_pos_OpModMaxLimWInject_pos}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_LimWAbsorb_LimWInject}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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

Ieee2030-ST-Serial-APLimit-CD-LimWAbsorb-LimWInject-ScheduleCtrlStartBeforeGpcStart
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                        
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModMaxLimWAbsorb_pos_OpModMaxLimWInject_pos}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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
   Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_LimWAbsorb_LimWInject}    ${testdevice_comport}
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${3}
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

Ieee2030-ST-Serial-APLimit-CD-LimWAbsorb-LimWInject-DefaultCtrl-ScheduleCtrl
   [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                            
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_OpModMaxLimWAbsorb_pos_OpModMaxLimWInject_pos}
   ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
   ...    AND    Set 2030.5 ip and comport in configuration file    ${config_Aplimit_CD_LimWAbsorb_LimWInject}    ${testdevice_comport}
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${3}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    Close all connections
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
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_LimWAbsorb_pos_LimWInject_pos}    ${currtime}    ${20}     ${ctrl_duration}    
   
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
   Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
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