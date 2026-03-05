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
Library 	               JSONLibrary
Library                 XML    use_lxml=True


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Setup And Run Mosquitto    secure=${0}
...    AND    Setup 2030.5 server
...    AND    Transfer Modbus-scheduleTransfer simulator file to external device
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running

Suite Teardown    Run Keywords     Close all connections

*** Variables ***

${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}

${offlineTimeout}                   ${18}      #(taking offline res pollrate:10+ server offline detection timeout :5+3(nominal delay))
${onlineRecoveryOffset}             ${20}      #(10 seconds for retry)
#sct configuration
${config_AplCharge_opmodfixedw}                                    ${scheduleTransferFilesDir}/config_modbus_2030_ActivepowerlimitCharge_OpmodfixedW.xml
${config_AplCharge_opmodtargetw}                                   ${scheduleTransferFilesDir}/config_modbs_2030_ ActivepowerlimitCharge_OpModTargetW.xml
${config_AplCharge_opmodmaxlimwAbsorb}                             ${scheduleTransferFilesDir}/config_modbs_2030_ ActivepowerlimitCharge_OpModMaxLimWAbsorb.xml
${config_AplCharge_opmodmaxlimwAbsorb_FDEna}                       ${scheduleTransferFilesDir}/config_modbs_2030_ActivepowerlimitCharge_OpModMaxLimWAbsorb_FDEna.xml
${config_AplCharge_opmodmaxlimwAbsorb_FDEnaTimeBased}              ${scheduleTransferFilesDir}/config_modbs_2030_ActivepowerlimitCharge_OpModMaxLimWAbsorb_FDEnaTime.xml
${config_AplCharge_opmodmaxlimwAbsorb_FDDisTimeBased}              ${scheduleTransferFilesDir}/config_modbs_2030_ActivepowerlimitCharge_OpModMaxLimWAbsorb_FDDisTime.xml

${config_AplCharge_opmodmaxlimpctwAbsorb}                          ${scheduleTransferFilesDir}/config_modbs_2030_ ActivepowerlimitCharge_OpModMaxLimPctWAbsorb.xml


${config_blank}                                                    ${scheduleTransferFilesDir}/config_blank.xml

${APLCharge-OpModFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}                   ${FALSE}
${APLCharge-OpModTargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}                  ${FALSE}
${APLCharge-OpModMaxLimWAbsorb-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}            ${FALSE}
${APLCharge-OpModMaxLimPctWAbsorb-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}         ${FALSE}
#serverconfig
${db_srv_ScheduleControl_OpModFixedW_1}                            ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_OpModFixedW.xml
${db_srv_ScheduleControl_OpModFixedW_Negative}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_OpModFixedW_neg.xml
${db_srv_ScheduleControl_OpModTargetW_1}                           ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_OpModTargetW.xml
${db_srv_ScheduleControl_OpModTargetW_Negative}                    ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_OpModTargetW_neg.xml
${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_OpModMaxLimWAbsorb.xml
${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1}                  ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_OpModMaxLimPctWAbsorb.xml
${db_srv_ScheduledControl_1}                                       ${scheduleTransferDbDir}/serverConfig_directClient_WithoutDefault_PlPoll10.xml
${db_srv_DefaultCtrl_opmmodfixedw}                                 ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodfixedw.xml
${db_srv_DefaultCtrl_opmmodtargetw}                                ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodtargetw.xml
${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}                          ${scheduleTransferDbDir}/serverConfig_directClient_Default_OpmodmaxlimWAbsorb.xml
${db_srv_DefaultCtrl_opmmodmaxlimwabsorb_dcap10}                   ${scheduleTransferDbDir}/serverConfig_directClient_Default_OpmodmaxlimWAbsorb_dcap10.xml

${db_srv_DefaultCtrl_opmmodmaxlimpctwabsorb}                       ${scheduleTransferDbDir}/serverConfig_directClient_Default_OpmodmaxlimpctWAbsorb.xml
${db_srv_DefaultCtrl_opmmodfixedw_negative}                        ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodfixedw_negative.xml
${db_srv_DefaultCtrl_opmmodtargetw_negative}                       ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodtargetw_negative.xml

*** Keywords ***
subscribe to mqtt topics
    ${Schedule_list}=    MQTTLibrary.Subscribe    topic=/1/v1/models/29346/instances/0  qos=${0}  timeout=${0}    limit=${1}
    ${default_list}=    MQTTLibrary.Subscribe     topic=/1/v1/models/29346/instances/1  qos=${0}  timeout=${0}    limit=${1}
    ${active_list}=    MQTTLibrary.Subscribe      topic=/1/v1/models/29346/instances/2  qos=${0}  timeout=${0}    limit=${1}
    set test variable      ${Schedule_list}
    set test variable      ${default_list}
    set test variable      ${active_list}

****Test Cases****
Ieee2030-ST-APLCharge-opModFixedW-ScheduleCtrl-AddModify-NoDefaultPresent
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1}
   ...    AND    start Modbus-scheduleTransfer simulator
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodfixedw}    Node_2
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
   ${currtime}=    Evaluate    int(${currtime})

   ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_Negative}    DERControlBase_opModFixedW
   ${2030_control_val}=    Evaluate    int(${2030_control_val}*${-0.1})
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_Negative}    mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_Negative}    
   
   #verifying adding of a control
   Sleep    2s
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_Negative}    ${currtime}    ${20}     ${ctrl_duration}    
   Set local Variable    ${timeinterval1}    ${controlstarttime}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}

   ${controll_1}=    get response and response time from mrid    ${mrid_1}
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: ${2030_control_val}    90: 1    90: 0
   ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
   Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
   verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
   Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
 
   # verifying modifying control value
   ${modified_ctrl_value}=     Set Variable    -7000
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${modified_ctrl_value}
   ${modified_ctrl_value}=     Evaluate    int(${modified_ctrl_value}*${-0.1})
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
   ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]    96: ${modified_ctrl_value}    90: 1    90: 0

   Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${2}    

   #ctrl starts
   Log    Schedule Control Started
   Sleep   1s
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${modified_ctrl_value}      90: 1          
   Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}

   #on ctrl end
   Sleep   1s
   Log    Schedule Control Ended
   #111 is expected ctrl value at control base  
        
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end
   #  ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   #  Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   #  Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
   #  Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]  

 
Ieee2030-ST-APLCharge-opModFixedW-ScheduleCtrl-PositiveValue
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodfixedw}    Node_2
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
    ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}     DERControlBase_opModFixedW
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${0.1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}     mRID

    #verifying adding of a control
    Sleep    2s
    Schedule controls in server db file for start time in epoc and duration     ${db_srv_ScheduleControl_OpModFixedW_1}     ${currtime}    ${60}     ${ctrl_duration}    
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]


Ieee2030-ST-APLCharge-opModFixedW-DefaultCtrl-PositiveValue
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodfixedw}    Node_2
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

    Sleep  5s
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]

Ieee2030-ST-APLCharge-OpModfixedW-DefaultCtrl-AddModify-Null
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw_negative}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodfixedw}    Node_2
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
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}

    ${mrid_def_ctrl}=       Get Element Text      ${db_srv_DefaultCtrl_opmmodfixedw_negative}      ./DefaultDERControl/mRID
    ${expected_ctrl_val}=       Set Variable     ${400}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: ${expected_ctrl_val}    
    Sleep    2s
    FOR    ${i}    IN RANGE     ${2}
        IF    ${i} == ${1}    
            Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModFixedW      -7000
            ${expected_ctrl_val}=       Set Variable     ${700}
            ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
            Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
            Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${i+1}
            Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
        END
        Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i}]    96: ${expected_ctrl_val}
        Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i}]    96: ${expected_ctrl_val}    90: 1
    END
 
    #null value in control base
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModFixedW      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[2]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    90: 0  

Ieee2030-ST-APLCharge-opModFixedW-ScheduledCtrl-Cancelled
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw_negative}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodfixedw}    Node_2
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

    ${ctrl_duration}=   Set Variable          ${40}
    ${def_opmodfixedw}=        Set Variable     ${400}
    ${scheduled_opmodfixedw}=        Set Variable     ${500}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_Negative}    mRID
    ${currtime}=    get current time from server
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_Negative} 
   
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${def_opmodfixedw}        
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${def_opmodfixedw}     90: 1   
    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_Negative}    ${currtime}    ${15}     ${ctrl_duration}    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: ${scheduled_opmodfixedw}    90: 1    90: 0
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Sleep   1s
 #schdl ctrl start
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    #for checking  ctrl received:1
    Check for the schedule control status      ${controll_res}      ${1}
    #ctrl started:2
    Check for the schedule control status      ${controll_res}     ${2}  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: ${scheduled_opmodfixedw}    90: 1 
    Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Sleep    2s
 
 #check schdl ctrl cancled
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       96: ${def_opmodfixedw}     90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    #canceled:6
    Check for the schedule control status      ${controll_res}      ${6}

 #checking negative scenario by editing a control base of canceled control
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      -8000
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
         
    Set Suite Variable      ${APLCharge-OpModFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}

Ieee2030-ST-APLCharge-OpModFixedW-DefaultCtrl-ScheduleCtrl
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw_negative}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodfixedw}    Node_2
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
    ${def_opmodfixedw}=        Set Variable     ${400}
    ${scheduled_opmodfixedw}=        Set Variable     ${500}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_Negative}    mRID
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]   96: ${def_opmodfixedw}    90: 1 

    Length should be      ${Schedule_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   
    
 #setup schedule control
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}       
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_Negative}    ${currtime}    ${20}     ${ctrl_duration}    
 #chck for schedule added    before control start
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]   96: ${scheduled_opmodfixedw}    90: 1   90: 0

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_1}      ${1}  #ctrl recvd
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}

    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
     ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]   96: ${scheduled_opmodfixedw}    90: 1         
    Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
 #on ctrl end
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}    
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]   96: ${def_opmodfixedw}     90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end
    Set Suite Variable      ${APLCharge-OpModFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}
   
Ieee2030-ST-APLCharge-OpModFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
    Log   ${APLCharge-OpModFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}
    Run Keyword If   '${APLCharge-OpModFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-APLCharge-opModFixedW-ScheduledCtrl-Cancelled

Ieee2030-ST-APLCharge-OpModFixedW-ScheduleCtrlStartBeforeGpcStart
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw_negative}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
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
    ${def_opmodfixedw}=        Set Variable     ${400}
    ${scheduled_opmodfixedw}=        Set Variable     ${500}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_Negative}    mRID
    ${currtime}=    get current time from server
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_Negative} 
  
 #setup contd.
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_Negative}    ${currtime}    ${0}     ${ctrl_duration}    
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    Sleep    2s
    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodfixedw}    Node_2
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Sleep     1s

 #check for active set reg on active
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${scheduled_opmodfixedw}     90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_res}[0][1]
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started

 #check scheduled set reg
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
    ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
    #Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    ${control_body}=    Get From Dictionary    ${samplejson_sch}    ControlBody
    ${final_offset_1}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 4
    ${final_offset_2}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 5
    Run Keyword If    ${final_offset_1} == ${control_body[2]['TimeOffset']}    Set Test Variable    ${final_offset}    ${final_offset_1}
    ...    ELSE IF    ${final_offset_2} == ${control_body[2]['TimeOffset']}    Set Test Variable    ${final_offset}    ${final_offset_2}
    ${timeoffset_list_from_ctrlBody}=     Create List    ${control_body[0]['TimeOffset']}      ${control_body[1]['TimeOffset']}       ${control_body[2]['TimeOffset']}
    ${expected_timeoffset_list}=     Create List    ${0}      ${0}       ${final_offset}
    Should Be Equal    ${timeoffset_list_from_ctrlBody}     ${expected_timeoffset_list}
    Verify the stop time populated in modbus      ${samplejson_sch}       ${cumulative_endtime}
    Verify the No Of Points populated in modbus        ${samplejson_sch}      ${3}

 #check for default set reg 
    ${samplejson_active}=    get model json from Modbus-scheduleTransfer simulator    1
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${default_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]      96: ${def_opmodfixedw}      

 #wait for control end
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}

 #control end check active set 
    Sleep   1s
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${def_opmodfixedw}     90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${3}  #ctrl ended status =3

Ieee2030-ST-APLCharge-OpModFixedW-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all          
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw_negative}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodfixedw}    Node_2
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
    ${ctrl_duration}=       Set Variable            ${35} 
    ${2030_def_ctl}=       Set Variable     ${400}
    ${2030_modified_schdl_ctrl_val}=     Set Variable      ${-7000}
    ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_Negative}    DERControlBase_opModFixedW
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${-0.1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_Negative}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_Negative}         
   
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${2030_def_ctl}        
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${2030_def_ctl}     90: 1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_Negative}    ${currtime}    ${20}     ${ctrl_duration}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlstarttime}
 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${1}  #ctrl received 
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]       96: ${2030_control_val}      90: 1      90: 0
    
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]     96: ${2030_control_val}      90: 1  
  #null value in control base
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]     96: ${2030_def_ctl}      90: 1 

    ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the No Of Points populated in modbus        ${samplejson_sch}      ${0}
  #activating the scheduled control by adding a nonzero value to control base
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${2030_modified_schdl_ctrl_val}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${4}
    ${2030_modified_schdl_ctrl_val}=    Evaluate    int(${2030_modified_schdl_ctrl_val}*${-0.1})
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]     96: ${2030_modified_schdl_ctrl_val}      90: 1 

    ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
    ${value_list_from_modbus}=      Process JSON Data     ${samplejson_sch}  
    ${expected_value_list}=    Create List    96: ${2030_modified_schdl_ctrl_val}    90: 1    90: 0
    Should Be Equal         ${value_list_from_modbus}       ${expected_value_list}
    Verify the No Of Points populated in modbus        ${samplejson_sch}      ${3}
 #on ctrl end
   Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base 
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1   
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]     96: ${2030_def_ctl}      90: 1        
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end
   
Ieee2030-ST-APLCharge-opModTargetW-ScheduleCtrl-AddModify-NoDefaultPresent
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodtargetw}    Node_1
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
    ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_Negative}    DERControlBase_opModTargetW_value
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${-1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_Negative}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_Negative}    
    
    #verifying adding of a control
    Sleep  2s
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_Negative}    ${currtime}    ${20}     ${ctrl_duration}    
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]     96: ${2030_control_val}      90: 1     90: 0

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
    Verify the No Of Points populated in modbus        ${samplejson}      ${3}

    ${value_list_from_modbus}=      Process JSON Data     ${samplejson}  
    ${expected_value_list}=    Create List    96: ${2030_control_val}    90: 1    90: 0
    Should Be Equal         ${value_list_from_modbus}       ${expected_value_list}

   # verifying modifying control value
    ${modified_ctrl_value}=     Set Variable    -7000
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${modified_ctrl_value}
    ${modified_ctrl_value}=     Evaluate    int(${modified_ctrl_value}*${-1})
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]     96: ${modified_ctrl_value}      90: 1    90: 0
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0

    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: ${modified_ctrl_value}    90: 1
    #ctrl starts
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started          
    Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
   #on ctrl end
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base  
        
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end
   #  ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   #  Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   #  Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
   #  Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]

Ieee2030-ST-APLCharge-opModTargetW-ScheduleCtrl-PositiveValue
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodtargetw}    Node_1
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
    ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_Negative}    DERControlBase_opModTargetW_value
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_Negative}    mRID

    #verifying adding of a control
    #verifying adding of a control
    Schedule controls in server db file for start time in epoc and duration     ${db_srv_ScheduleControl_OpModTargetW_1}     ${currtime}    ${60}     ${ctrl_duration}    
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]

Ieee2030-ST-APLCharge-opModTargetW-DefaultCtrl-PositiveValue
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodtargetw}    Node_1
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

   # Sleep  5s
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 

   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}  
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

Ieee2030-ST-APLCharge-OpModTargetW-DefaultCtrl-AddModify-Null
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw_negative}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodtargetw}    Node_1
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

    ${mrid_def_ctrl}=       Get Element Text      ${db_srv_DefaultCtrl_opmmodtargetw_negative}      ./DefaultDERControl/mRID
    ${expected_ctrl_val}=       Set Variable     ${4000}
    Sleep    2s
    FOR    ${i}    IN RANGE     ${2}
        IF    ${i} == ${1}    
            Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_value      -7000
            ${expected_ctrl_val}=       Set Variable     ${7000}
            ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
            Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
            Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${i+1}
            Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
        END
        Wait Until Keyword Succeeds    5x    1s    Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i}]    96: ${expected_ctrl_val}
        Wait Until Keyword Succeeds    5x    1s    Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i}]    96: ${expected_ctrl_val}    90: 1
    END
 
    #null value in control base
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_value      ${EMPTY}
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_multiplier      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[2]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    90: 0

Ieee2030-ST-APLCharge-opModTargetW-ScheduledCtrl-Cancelled
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw_negative}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodtargetw}    Node_1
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

    ${ctrl_duration}=   Set Variable          ${40}
    ${def_opmodtargetw}=        Set Variable     ${4000}
    ${scheduled_opmodtargetw}=        Set Variable     ${5000}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_Negative}    mRID
    ${currtime}=    get current time from server
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_Negative}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${def_opmodtargetw}        
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${def_opmodtargetw}     90: 1    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_Negative}    ${currtime}    ${15}     ${ctrl_duration} 

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]       96: ${scheduled_opmodtargetw}      90: 1      90: 0   
    
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Sleep   1s
 #schdl ctrl start
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    #for checking  ctrl received:1
    Check for the schedule control status      ${controll_res}      ${1}
    #ctrl started:2
    Check for the schedule control status      ${controll_res}     ${2}  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: ${scheduled_opmodtargetw}    90: 1 
    Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Sleep    2s
 
 #check schdl ctrl cancled
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]     96: ${def_opmodtargetw}     90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    #canceled:6
    Check for the schedule control status      ${controll_res}      ${6}

 #checking negative scenario by editing a control base of canceled control
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      8000
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    
    Set Suite Variable      ${APLCharge-OpModTargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}

Ieee2030-ST-APLCharge-OpModTargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all        
    Log   ${APLCharge-OpModTargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}
    Run Keyword If   '${APLCharge-OpModTargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-APLCharge-opModTargetW-ScheduledCtrl-Cancelled

Ieee2030-ST-APLCharge-OpModTargetW-DefaultCtrl-ScheduleCtrl
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw_negative}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodtargetw}    Node_1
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
    ${scheduled_opmodtargetw}=        Set Variable     ${5000}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_Negative}    mRID
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]   96: ${def_opmodtargetw}    90: 1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]   96: ${def_opmodtargetw}
 #setup schedule control
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}       
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_Negative}    ${currtime}    ${20}     ${ctrl_duration}    
 #chck for schedule added    before control start
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
     ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]   96: ${scheduled_opmodtargetw}    90: 1   90: 0 

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_1}      ${1}  #ctrl recvd
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}

    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
     ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]   96: ${scheduled_opmodtargetw}    90: 1         
    Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
 #on ctrl end
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}    
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]   96: ${def_opmodtargetw}     90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end    #control end

Ieee2030-ST-APLCharge-OpModTargetW-ScheduleCtrlStartBeforeGpcStart
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw_negative}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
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
    ${scheduled_opmodtargetw}=        Set Variable     ${5000}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_Negative}    mRID
    ${currtime}=    get current time from server
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_Negative}    
 #setup contd.
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_Negative}    ${currtime}    ${0}     ${ctrl_duration}    
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    Sleep    2s
    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodtargetw}    Node_1
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Sleep     1s

 #check for active set reg on active
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]     96: ${scheduled_opmodtargetw}     90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_res}[0][1]
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started

 #check scheduled set reg
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
    ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
    #Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    ${control_body}=    Get From Dictionary    ${samplejson_sch}    ControlBody
    ${final_offset_1}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 4
    ${final_offset_2}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 5
    Run Keyword If    ${final_offset_1} == ${control_body[2]['TimeOffset']}    Set Test Variable    ${final_offset}    ${final_offset_1}
    ...    ELSE IF    ${final_offset_2} == ${control_body[2]['TimeOffset']}    Set Test Variable    ${final_offset}    ${final_offset_2}
    ${timeoffset_list_from_ctrlBody}=     Create List    ${control_body[0]['TimeOffset']}      ${control_body[1]['TimeOffset']}       ${control_body[2]['TimeOffset']}
    ${expected_timeoffset_list}=     Create List    ${0}      ${0}       ${final_offset}
    Should Be Equal    ${timeoffset_list_from_ctrlBody}     ${expected_timeoffset_list}
    Verify the stop time populated in modbus      ${samplejson_sch}       ${cumulative_endtime}
    Verify the No Of Points populated in modbus        ${samplejson_sch}      ${3}

 #check for default set reg 
    ${samplejson_active}=    get model json from Modbus-scheduleTransfer simulator    1
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${default_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${def_opmodtargetw}     

 #wait for control end
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}

 #control end check active set 
    Sleep   1s
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: ${def_opmodtargetw}     90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${3}  #ctrl ended status =3s

Ieee2030-ST-APLCharge-OpModTargetW-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all          
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw_negative}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodtargetw}    Node_1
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
    ${ctrl_duration}=       Set Variable            ${35} 
    ${2030_def_ctl}=       Set Variable     ${4000}
    ${2030_modified_schdl_ctrl_val}=     Set Variable      ${-9000}
    ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_Negative}    DERControlBase_opModTargetW_value
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${-1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_Negative}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_Negative} 

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${2030_def_ctl}        
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${2030_def_ctl}     90: 1        
   
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_Negative}    ${currtime}    ${20}     ${ctrl_duration}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlstarttime}
 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${1}  #ctrl received 
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]   96: ${2030_control_val}      90: 1
  #null value in control base
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${EMPTY}
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_multiplier      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: ${2030_def_ctl}      90: 1 

    ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the No Of Points populated in modbus        ${samplejson_sch}      ${0}
  #activating the scheduled control by adding a nonzero value to control base
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${2030_modified_schdl_ctrl_val}
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_multiplier      0
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${4}
    
    ${2030_modified_schdl_ctrl_val}=    Evaluate    int(${2030_modified_schdl_ctrl_val}*${-1})
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]     96: ${2030_modified_schdl_ctrl_val}      90: 1 
    ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
    ${value_list_from_modbus}=      Process JSON Data     ${samplejson_sch}  
    ${expected_value_list}=    Create List    96: ${2030_modified_schdl_ctrl_val}    90: 1    90: 0
    Should Be Equal         ${value_list_from_modbus}       ${expected_value_list}
    Verify the No Of Points populated in modbus        ${samplejson_sch}      ${3}
 #on ctrl end
   Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base 
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1   
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]     96: ${2030_def_ctl}      90: 1        
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end

Ieee2030-ST-APLCharge-opModMaxLimWAbsorb-DefaultCtrl-AddModify-Null
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all         
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimwAbsorb}     Node_1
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
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}

    ${mrid_def_ctrl}=       Get Element Text      ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}       ./DefaultDERControl/mRID
    ${expected_ctrl_val}=       Set Variable     ${1000}
    Sleep    2s
    FOR    ${i}    IN RANGE     ${2}
        IF    ${i} == ${1}    
            Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimWAbsorb_value      7000
            ${expected_ctrl_val}=       Set Variable     ${7000}
            ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
            Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
            Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${i+1}
            Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
        END
        Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i}]    96: ${expected_ctrl_val}
        Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i}]    96: ${expected_ctrl_val}    90: 1
    END
 
    #null value in control base
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimWAbsorb_value      ${EMPTY}
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimWAbsorb_multiplier      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[2]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    90: 0


Ieee2030-ST-APLCharge-opModMaxLimWAbsorb-ScheduleCtrl-AddModify-NoDefaultPresent
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all          
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server     ${db_srv_ScheduledControl_1}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimwAbsorb}     Node_1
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
    ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    DERControlBase_opModMaxLimWAbsorb_value
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    
    
    #verifying adding of a control
    Sleep    2s
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    ${currtime}    ${20}     ${ctrl_duration}    
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2} 

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}

    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: ${2030_control_val}    90: 1    90: 0

    # verifying modifying control value
    ${modified_ctrl_value}=     Set Variable    7000
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWAbsorb_value      ${modified_ctrl_value}
    ${modified_ctrl_value}=     Evaluate    int(${modified_ctrl_value}*${1})
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]    96: ${modified_ctrl_value}    90: 1    90: 0

    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${modified_ctrl_value}      90: 1
    #ctrl starts
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started     
    Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
   #on ctrl end
    Sleep   20s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base  
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end
   #  ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   #  Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   #  Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
   #  Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]  
    

Ieee2030-ST-APLCharge-opModMaxLimWAbsorb-ScheduleCtrl-Canceled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimwAbsorb}     Node_1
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

    ${ctrl_duration}=   Set Variable          ${40}
    ${def_opmodmaxlimwabsorb}=        Set Variable     ${1000}
    ${scheduled_opmodmaxlimwabsorb}=        Set Variable     ${5555}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
    ${currtime}=    get current time from server
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${def_opmodmaxlimwabsorb}        
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${def_opmodmaxlimwabsorb}     90: 1   
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}   ${currtime}    ${15}     ${ctrl_duration}    
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Sleep   1s
 #schdl ctrl start
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    #for checking  ctrl received:1
    Check for the schedule control status      ${controll_res}      ${1}
    #ctrl started:2
    Check for the schedule control status      ${controll_res}     ${2}  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: ${scheduled_opmodmaxlimwabsorb}    90: 1 
    Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Sleep    2s
 
 #check schdl ctrl cancled
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]     96: ${def_opmodmaxlimwabsorb}     90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    #canceled:6
    Check for the schedule control status      ${controll_res}      ${6}

 #checking negative scenario by editing a control base of canceled control
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWAbsorb_value      8000
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Set Suite Variable      ${APLCharge-OpModMaxLimWAbsorb-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}

Ieee2030-ST-APLCharge-opModMaxLimWAbsorb-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all        
    Log   ${APLCharge-OpModMaxLimWAbsorb-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}
    Run Keyword If   '${APLCharge-OpModMaxLimWAbsorb-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-APLCharge-opModMaxLimWAbsorb-ScheduledCtrl-Cancelled

Ieee2030-ST-APLCharge-opModMaxLimWAbsorb-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all          
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimwAbsorb}     Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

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
    ${ctrl_duration}=       Set Variable            ${35} 
    ${2030_def_ctl}=       Set Variable     ${1000}
    ${2030_modified_schdl_ctrl_val}=     Set Variable      ${5000}
    ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    DERControlBase_opModMaxLimWAbsorb_value
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1} 

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${2030_def_ctl}        
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${2030_def_ctl}     90: 1        
   
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    ${currtime}    ${20}     ${ctrl_duration}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlstarttime}
 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${1}  #ctrl received 
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]     96: ${2030_control_val}      90: 1
  #null value in control base
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWAbsorb_value      ${EMPTY}
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWAbsorb_multiplier      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]     96: ${2030_def_ctl}      90: 1  

    ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the No Of Points populated in modbus        ${samplejson_sch}      ${0}
  #activating the scheduled control by adding a nonzero value to control base
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWAbsorb_value      ${2030_modified_schdl_ctrl_val}
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWAbsorb_multiplier      0
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${4}
    ${2030_modified_schdl_ctrl_val}=    Evaluate    int(${2030_modified_schdl_ctrl_val}*${1})
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]     96: ${2030_modified_schdl_ctrl_val}      90: 1 

    ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
    ${value_list_from_modbus}=      Process JSON Data     ${samplejson_sch}  
    ${expected_value_list}=    Create List    96: ${2030_modified_schdl_ctrl_val}    90: 1    90: 0
    Should Be Equal         ${value_list_from_modbus}       ${expected_value_list}
    Verify the No Of Points populated in modbus        ${samplejson_sch}      ${3}
 #on ctrl end
   Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base  
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1   
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]     96: ${2030_def_ctl}      90: 1        
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end 

Ieee2030-ST-APLCharge-opModMaxLimWAbsorb-ScheduleCtrlStartBeforeGpcStart
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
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
    ${def_opmodmaxlimwabsorb}=        Set Variable     ${1000}
    ${scheduled_opmodmaxlimwabsorb}=        Set Variable     ${5555}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
    ${currtime}=    get current time from server
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    
 #setup contd.
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    ${currtime}    ${0}     ${ctrl_duration}    
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    Sleep    2s
    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimwAbsorb}     Node_1
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Sleep     1s

 #check for active set reg on active
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodmaxlimwabsorb}  90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_res}[0][1]
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started

 #check scheduled set reg
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
    ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
    #Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    ${control_body}=    Get From Dictionary    ${samplejson_sch}    ControlBody
    ${final_offset_1}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 4
    ${final_offset_2}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 5
    Run Keyword If    ${final_offset_1} == ${control_body[2]['TimeOffset']}    Set Test Variable    ${final_offset}    ${final_offset_1}
    ...    ELSE IF    ${final_offset_2} == ${control_body[2]['TimeOffset']}    Set Test Variable    ${final_offset}    ${final_offset_2}
    ${timeoffset_list_from_ctrlBody}=     Create List    ${control_body[0]['TimeOffset']}      ${control_body[1]['TimeOffset']}       ${control_body[2]['TimeOffset']}
    ${expected_timeoffset_list}=     Create List    ${0}      ${0}       ${final_offset}
    Should Be Equal    ${timeoffset_list_from_ctrlBody}     ${expected_timeoffset_list}
    Verify the stop time populated in modbus      ${samplejson_sch}       ${cumulative_endtime}
    Verify the No Of Points populated in modbus        ${samplejson_sch}      ${3}

 #check for default set reg 
    ${samplejson_active}=    get model json from Modbus-scheduleTransfer simulator    1
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${default_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]      96: ${def_opmodmaxlimwabsorb}     

 #wait for control end
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}

 #control end check active set 
    Sleep   1s
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${def_opmodmaxlimwabsorb}     90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${3}  #ctrl ended status =3
    

Ieee2030-ST-APLCharge-OpModMaxLimWAbsorb-DefaultCtrl-ScheduleCtrl
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all         
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimwAbsorb}     Node_1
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
    ${def_opmodmaxlimwabsorb}=        Set Variable     ${1000}
    ${scheduled_opmodmaxlimwabsorb}=        Set Variable     ${5555}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]   96: ${def_opmodmaxlimwabsorb}    90: 1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]   96: ${def_opmodmaxlimwabsorb}

 #setup schedule control
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}       
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    ${currtime}    ${20}     ${ctrl_duration}    
 #chck for schedule added    before control start
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]   96: ${scheduled_opmodmaxlimwabsorb}    90: 1    90: 0

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_1}      ${1}  #ctrl recvd
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
    

    ${value_list_from_modbus}=      Process JSON Data     ${samplejson}  
    ${expected_value_list}=    Create List    96: ${scheduled_opmodmaxlimwabsorb}    90: 1    90: 0
    Should Be Equal         ${value_list_from_modbus}       ${expected_value_list}
    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]   96: ${scheduled_opmodmaxlimwabsorb}    90: 1       
    Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
 #on ctrl end
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base    
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}    
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]   96: ${def_opmodmaxlimwabsorb}     90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end

Ieee2030-ST-APLCharge-opModMaxLimPctWAbsorb-DefaultCtrl-AddModify-Null
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all         
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimpctwabsorb}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimpctwAbsorb}     Node_1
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
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}

    ${mrid_def_ctrl}=       Get Element Text      ${db_srv_DefaultCtrl_opmmodmaxlimpctwabsorb}       ./DefaultDERControl/mRID
    ${expected_ctrl_val}=       Set Variable     ${200}
    Sleep    2s
    FOR    ${i}    IN RANGE     ${2}
        IF    ${i} == ${1}    
            Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimPctWAbsorb      7000
            ${expected_ctrl_val}=       Set Variable     ${700}
            ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
            Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
            Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${i+1}
            Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
        END
        Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i}]    96: ${expected_ctrl_val}
        Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i}]    96: ${expected_ctrl_val}    90: 1
    END

    #null value in control base
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimPctWAbsorb      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[2]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    90: 0

Ieee2030-ST-APLCharge-opModMaxLimPctWAbsorb-ScheduleCtrl-AddModify-NoDefaultPresent
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all          
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimpctwAbsorb}     Node_1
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
    ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1}    DERControlBase_opModMaxLimPctWAbsorb
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${0.1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1}    
    
    #verifying adding of a control
    Sleep    2s
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1}    ${currtime}    ${20}     ${ctrl_duration}    
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}

    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: ${2030_control_val}    90: 1    90: 0


    # verifying modifying control value
    ${modified_ctrl_value}=     Set Variable    9000
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimPctWAbsorb      ${modified_ctrl_value}
    ${modified_ctrl_value}=     Evaluate    int(${modified_ctrl_value}*${0.1})
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]    96: ${modified_ctrl_value}    90: 1    90: 0

    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    #ctrl starts
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${modified_ctrl_value}      90: 1          
    Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
   #on ctrl end
    Sleep   20s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base  
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end
   #  ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   #  Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   #  Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
   #  Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]

Ieee2030-ST-APLCharge-opModMaxLimPctWAbsorb-ScheduleCtrl-Canceled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimpctwabsorb}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimpctwAbsorb}    Node_1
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

    ${ctrl_duration}=   Set Variable          ${40}
    ${def_opmodmaxlimpctwabsorb}=        Set Variable     ${200}
    ${scheduled_opmodmaxlimpctwabsorb}=        Set Variable     ${777}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1}    mRID
    ${currtime}=    get current time from server
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1} 

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${def_opmodmaxlimpctwabsorb}        
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${def_opmodmaxlimpctwabsorb}     90: 1 
    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1}   ${currtime}    ${15}     ${ctrl_duration}    
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Sleep   1s
 #schdl ctrl start
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    #for checking  ctrl received:1
    Check for the schedule control status      ${controll_res}      ${1}
    #ctrl started:2
    Check for the schedule control status      ${controll_res}     ${2}  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]     96: ${scheduled_opmodmaxlimpctwabsorb}     90: 1
    Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Sleep    2s
 
 #check schdl ctrl cancled
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]      96: ${def_opmodmaxlimpctwabsorb}     90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    #canceled:6
    Check for the schedule control status      ${controll_res}      ${6}

 #checking negative scenario by editing a control base of canceled control
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimPctWAbsorb      8000
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Set Suite Variable      ${APLCharge-OpModMaxLimPctWAbsorb-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}

Ieee2030-ST-APLCharge-opModMaxLimPctWAbsorb-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all        
    Log   ${APLCharge-OpModMaxLimPctWAbsorb-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}
    Run Keyword If   '${APLCharge-OpModMaxLimPctWAbsorb-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-APLCharge-opModMaxLimPctWAbsorb-ScheduledCtrl-Cancelled

Ieee2030-ST-APLCharge-opModMaxLimPctWAbsorb-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all          
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimpctwabsorb}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimpctwAbsorb}    Node_1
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
    ${ctrl_duration}=       Set Variable            ${35} 
    ${2030_def_ctl}=       Set Variable     ${200}
    ${2030_modified_schdl_ctrl_val}=     Set Variable      ${5000}
    ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1}    DERControlBase_opModMaxLimPctWAbsorb
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${0.1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1} 

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${2030_def_ctl}        
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${2030_def_ctl}     90: 1        
   
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1}    ${currtime}    ${20}     ${ctrl_duration}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${1}  #ctrl received 
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]     96: ${2030_control_val}      90: 1
  #null value in control base
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimPctWAbsorb      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]     96: ${2030_def_ctl}      90: 1 

    ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the No Of Points populated in modbus        ${samplejson_sch}      ${0}
  #activating the scheduled control by adding a nonzero value to control base
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimPctWAbsorb      ${2030_modified_schdl_ctrl_val}
     ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${4}
    ${2030_modified_schdl_ctrl_val}=    Evaluate    int(${2030_modified_schdl_ctrl_val}*${0.1})
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]     96: ${2030_modified_schdl_ctrl_val}      90: 1  
    ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
    ${value_list_from_modbus}=      Process JSON Data     ${samplejson_sch}  
    ${expected_value_list}=    Create List    96: ${2030_modified_schdl_ctrl_val}    90: 1    90: 0
    Should Be Equal         ${value_list_from_modbus}       ${expected_value_list}
    Verify the No Of Points populated in modbus        ${samplejson_sch}      ${3}
 #on ctrl end
   Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base  
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1   
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]     96: ${2030_def_ctl}      90: 1        
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end

Ieee2030-ST-APLCharge-opModMaxLimPctWAbsorb-ScheduleCtrlStartBeforeGpcStart
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimpctwabsorb}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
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
   ${def_opmodmaxlimpctwabsorb}=        Set Variable     ${200}
   ${scheduled_opmodmaxlimpctwabsorb}=        Set Variable     ${777}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1}    
#setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Sleep    2s
   Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimpctwAbsorb}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

#check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       96: ${scheduled_opmodmaxlimpctwabsorb}  90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_res}[0][1]
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started

#check scheduled set reg
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
   #Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
   ${control_body}=    Get From Dictionary    ${samplejson_sch}    ControlBody
   ${final_offset_1}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 4
   ${final_offset_2}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 5
   Run Keyword If    ${final_offset_1} == ${control_body[2]['TimeOffset']}    Set Test Variable    ${final_offset}    ${final_offset_1}
   ...    ELSE IF    ${final_offset_2} == ${control_body[2]['TimeOffset']}    Set Test Variable    ${final_offset}    ${final_offset_2}
   ${timeoffset_list_from_ctrlBody}=     Create List    ${control_body[0]['TimeOffset']}      ${control_body[1]['TimeOffset']}       ${control_body[2]['TimeOffset']}
   ${expected_timeoffset_list}=     Create List    ${0}      ${0}       ${final_offset}
   Should Be Equal    ${timeoffset_list_from_ctrlBody}     ${expected_timeoffset_list}
   Verify the stop time populated in modbus      ${samplejson_sch}       ${cumulative_endtime}
   Verify the No Of Points populated in modbus        ${samplejson_sch}      ${3}

#check for default set reg 
   ${samplejson_active}=    get model json from Modbus-scheduleTransfer simulator    1
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${default_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]      96: ${def_opmodmaxlimpctwabsorb}

#wait for control end
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}

#control end check active set 
   Sleep   1s
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${def_opmodmaxlimpctwabsorb}     90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${3}  #ctrl ended status =3

Ieee2030-ST-APLCharge-OpModMaxLimPctWAbsorb-DefaultCtrl-ScheduleCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all         
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimpctwabsorb}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimpctwAbsorb}    Node_1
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
    ${def_opmodmaxlimpctwabsorb}=        Set Variable     ${200}
    ${scheduled_opmodmaxlimpctwabsorb}=        Set Variable     ${777}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1}    mRID
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]   96: ${def_opmodmaxlimpctwabsorb}    90: 1
 #setup schedule control
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}       
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimPctWAbsorb_1}    ${currtime}    ${20}     ${ctrl_duration}    
 #chck for schedule added    before control start
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]   96: ${scheduled_opmodmaxlimpctwabsorb}    90: 1    90: 0

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_1}      ${1}  #ctrl recvd
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}

    ${value_list_from_modbus}=      Process JSON Data     ${samplejson}  
    ${expected_value_list}=    Create List    96: ${scheduled_opmodmaxlimpctwabsorb}    90: 1    90: 0
    Should Be Equal         ${value_list_from_modbus}       ${expected_value_list}
    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]   96: ${scheduled_opmodmaxlimpctwabsorb}    90: 1       
    Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
 #on ctrl end
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base    
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}    
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]   96: ${def_opmodmaxlimpctwabsorb}     90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end

#-------------------------------Offline Ben=haviour test scenarios-------------------------------

Ieee2030-ST-APLCharge-MaxLimWAbsorb-OfflineBhvr-DcapBased-FDEna-WithDef
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb_dcap10}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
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
   ${def_opmodmaxlimwabsorb}=        Set Variable     ${1000}
   ${scheduled_opmodmaxlimwabsorb}=        Set Variable     ${5555}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModmaxlimwabsorb_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModmaxlimwabsorb_1}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplCharge_opmodmaxlimwAbsorb_FDEna}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1     90: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${def_opmodmaxlimwabsorb}

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${def_opmodmaxlimwabsorb}     90: 1 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started again
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1     90: 0

Ieee2030-ST-APLCharge-MaxLimWAbsorb-OfflineBhvr-TimeBased-FDEna-WithDef
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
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
   ${def_opmodmaxlimwabsorb}=        Set Variable     ${1000}
   ${scheduled_opmodmaxlimwabsorb}=        Set Variable     ${5555}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModmaxlimwabsorb_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModmaxlimwabsorb_1}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplCharge_opmodmaxlimwAbsorb_FDEnaTimeBased}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1     90: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${def_opmodmaxlimwabsorb}

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       96: ${def_opmodmaxlimwabsorb}     90: 1 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started again
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1     90: 0

Ieee2030-ST-APLCharge-MaxLimWAbsorb-OfflineBhvr-TimeBased-FDEna-WithoutDef
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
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
   ${scheduled_opmodmaxlimwabsorb}=        Set Variable     ${5555}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModmaxlimwabsorb_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModmaxlimwabsorb_1}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplCharge_opmodmaxlimwAbsorb_FDEnaTimeBased}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Should not be empty     ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    # check empty list

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]      90: 0       #disable control list 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started again
   # Check for the schedule control status      ${controll_res}      ${2}  #ctrl started again
   # #check def ctrl status 
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1     90: 0

Ieee2030-ST-APLCharge-MaxLimWAbsorb-OfflineBhvr-TimeBased-FDDisabled-WithDef
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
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
   ${def_opmodmaxlimwabsorb}=        Set Variable     ${1000}
   ${scheduled_opmodmaxlimwabsorb}=        Set Variable     ${5555}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModmaxlimwabsorb_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModmaxlimwabsorb_1}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplCharge_opmodmaxlimwAbsorb_FDDisTimeBased}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s
  #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1     90: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       96: ${def_opmodmaxlimwabsorb}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1     90: 0

   #make server offline
   stop portForwarder
   sleep     ${offlineTimeout}
   #check for active set reg on active with the def ctrl
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   sleep     ${onlineRecoveryOffset}
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${2}     ${1}  # check ctrl started again is not send
   Length Should be     ${Schedule_list}      1   #verify schedule list is not changed

Ieee2030-ST-APLCharge-MaxLimWAbsorb-OfflineBhvr-TimeBased-FDDisabled-WithoutDef

   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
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
   ${scheduled_opmodmaxlimwabsorb}=        Set Variable     ${5555}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModmaxlimwabsorb_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModmaxlimwabsorb_1}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplCharge_opmodmaxlimwAbsorb_FDDisTimeBased}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1     90: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1     90: 0

   #make server offline
   stop portForwarder
   sleep     ${offlineTimeout}
   #check for active set reg on active with the def ctrl
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   sleep     ${onlineRecoveryOffset}
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       96: ${scheduled_opmodmaxlimwabsorb}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${2}     ${1}  # check ctrl started again is not send
   Length Should be     ${Schedule_list}      1   #verify schedule list is not changed