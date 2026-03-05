*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../IEEE2030.5/Resource.robot
Resource                Resource.robot
Resource                ../../GlobalResources/ScheduleTransferResource.robot
Resource                ../../GlobalResources/ModbusSimulatorResource.robot
Resource                ../../GlobalResources/PortForwarder.robot

Library                 ../../../Libs/Utils/iputils.py
Library                 Collections
Library                 DateTime
Library                 String
Library                 ../../../Libs/Custom_Requests.py
Library 	            JSONLibrary
Library                 MQTTLibrary
Library             XML    use_lxml=True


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

${config_AplDischarge_opmodtargetw}                             ${scheduleTransferFilesDir}/config_modbus_2030_ActivepowerlimitDisCharge_OpmodtargetW.xml
${config_AplDischarge_opModMaxLimW}                             ${scheduleTransferFilesDir}/config_APLdischarge_opModMaxLimW.xml
${config_AplDischarge_opmodfixedw}                              ${scheduleTransferFilesDir}/config_modbus_2030_ActivepowerlimitDisCharge_OpmodfixedW.xml
${config_AplDischarge_opModMaxLimWInject}                       ${scheduleTransferFilesDir}/config_APLdischarge_opModMaxLimWInject.xml
${config_AplDischarge_opmodmaxlimwInject_FDEna}                       ${scheduleTransferFilesDir}/config_modbs_2030_ActivepowerlimitDischarge_OpModMaxLimWInject_FDEna.xml
${config_AplDischarge_opmodmaxlimwInject_FDEnaTimeBased}              ${scheduleTransferFilesDir}/config_modbs_2030_ActivepowerlimitDischarge_OpModMaxLimWInject_FDEnaTime.xml
${config_AplDischarge_opmodmaxlimwInject_FDDisTimeBased}              ${scheduleTransferFilesDir}/config_modbs_2030_ActivepowerlimitDischarge_OpModMaxLimWInject_FDDisTime.xml

${ActivePowerDischargeLimit-OpModMaxLimW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}         ${FALSE}
${ActivePowerLimitDischarge-OpmodFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}         ${FALSE}
${ActivePowerDischarge-OpmodTargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}         ${FALSE}
${ActivePowerDischargeLimit-OpModMaxLimWInject-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}         ${FALSE}

#serverconfig
${db_srv_ScheduledControl_1_without_def}                      ${scheduleTransferDbDir}/serverConfig_directClient_WithoutDefault_PlPoll10.xml
${db_srv_ScheduleControl_OpModTargetW_Negative}               ${scheduleTransferDbDir}/ST_2030_5_srv_ScheduleControl_OpModTargetW_neg.xml
${db_srv_DefaultCtrl_opmmodtargetw_negative}                  ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodtargetw_negative.xml
${db_srv_ScheduleControl_OpModTargetW_1}                      ${scheduleTransferDbDir}/ST_2030_5_srv_ScheduleControl_OpModTargetW.xml
${db_srv_DefaultCtrl_opmmodtargetw}                           ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodtargetw.xml
${db_srv_ScheduleControl_OpModFixedW_neg}                     ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_control_OpModFixedW_neg.xml
${db_srv_defaultControl_opmodfixedW_neg}                      ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodfixedw_negative.xml
${db_srv_ScheduleControl_OpModFixedW_pos}                     ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_control_OpModFixedW_pos.xml
${db_srv_defaultControl_opmodfixedW_pos}                      ${scheduleTransferDbDir}/serverConfig_directClient_Default_opmodfixedW_pos.xml


${2030_5_AplDischarge_opModMaxLimW_defaultCtrlOnly}           ${scheduleTransferDbDir}/2030_5_serverConfig_opModMaxLimW.xml
${2030_5_AplDischarge_opModMaxLimW_scheduledCtrlOnly}         ${scheduleTransferDbDir}/2030_5_APLdischarge_opModMaxLimW_SchedCtrlOnly.xml
${2030_5_AplDischarge_opModMaxLimW_defaultAndScheduledCtrl}   ${scheduleTransferDbDir}/2030_5_opModMaxLimW_defAndSchCtrl.xml
${2030_5_scheduledCtrl_opModMaxLimW_1}                        ${scheduleTransferDbDir}/2030_5_APLdischarge_scheduledCtrl.xml

${2030_5_AplDischarge_opModMaxLimWInject_defaultCtrlOnly}     ${scheduleTransferDbDir}/2030_5_serverConfig_opModMaxLimWInject.xml
${2030_5_AplDischarge_opModMaxLimWInject_schedCtrlOnly}       ${scheduleTransferDbDir}/2030_5_APLdischa_opModMaxLimWInject_SchCtrlOnly.xml
${2030_5_AplDischarge_opModMaxLimWInject_defAndSchCtrl}       ${scheduleTransferDbDir}/2030_5_opModMaxLimWInject_defAndSchCtrl.xml
${2030_5_AplDischarge_opModMaxLimWInject_defAndSchCtrlDcap10}       ${scheduleTransferDbDir}/2030_5_opModMaxLimWInject_defAndSchCtrl_dcap10.xml
${2030_5_scheduledCtrl_opModMaxLimWInject_1}                  ${scheduleTransferDbDir}/2030_5_APLdischarge_maxLimWInject_schCtrl.xml
${db_srv_ScheduledControl_2}                                       ${scheduleTransferDbDir}/serverConfig_directClient_WithoutDefault_2.xml

*** Keywords ***

Download Configuration and apply
    [Arguments]    ${configfilelocation}
    ${bundlelocation}=    Make Config Bundle    ${configfilelocation}
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz
    Apply configuration
subscribe to mqtt topics
    ${Schedule_list}=    MQTTLibrary.Subscribe    topic=/1/v1/models/29346/instances/0  qos=${0}  timeout=${0}    limit=${1}
    ${default_list}=    MQTTLibrary.Subscribe     topic=/1/v1/models/29346/instances/1  qos=${0}  timeout=${0}    limit=${1}
    ${active_list}=    MQTTLibrary.Subscribe      topic=/1/v1/models/29346/instances/2  qos=${0}  timeout=${0}    limit=${1}
    set test variable      ${Schedule_list}
    set test variable      ${default_list}
    set test variable      ${active_list}
****Test Cases****
Ieee2030-ST-APLDischarge-OpmodTargetW-DefaultCtrl-AddModify-Null-NoScheduleCtrlPresent
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodtargetw}    Node_1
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
    ${mrid_def_ctrl}=       Get Element Text      ${db_srv_DefaultCtrl_opmmodtargetw}      ./DefaultDERControl/mRID
    ${expected_ctrl_val}=       Set Variable     ${400}
    Sleep    2s
    FOR    ${i}    IN RANGE     ${2}
        IF    ${i} == ${1}    
            Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_value      7000
            ${expected_ctrl_val}=       Set Variable     ${700}
            ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
            Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
        END
        Wait Until Keyword Succeeds    15x    1s    Length should be      ${default_list}     ${i+1}
        Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
        Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i}]   97: ${expected_ctrl_val}
        Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i}]   97: ${expected_ctrl_val}    90: 1
    END

    #null value in control base
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_value      ${EMPTY}
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_multiplier      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[2]    
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]     90: 0 

Ieee2030-ST-APLDischarge-OpmodTargetW-ScheduleCtrlOnActive-Canceled
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all                       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodtargetw}    Node_1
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
    ${def_opmodtargetw}=        Set Variable     ${400}
    ${scheduled_opmodtargetw}=        Set Variable     ${111}
    ${currtime}=    get current time from server
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
   
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}  

    Wait Until Keyword Succeeds    15x    1s    Length should be      ${default_list}     ${1}  
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]   97: ${def_opmodtargetw}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]   97: ${def_opmodtargetw}    90: 1
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${Schedule_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${20}     ${ctrl_duration}   
    Wait Until Keyword Succeeds    20x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]   97: ${scheduled_opmodtargetw}    90: 1    90: 0 
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}

 #schdl ctrl start
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    #for checking  ctrl received:1
    Check for the schedule control status      ${controll_res}      ${1}
    #ctrl started:2
    Check for the schedule control status      ${controll_res}     ${2}  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]   97: ${scheduled_opmodtargetw}    90: 1

    Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}

 #check schdl ctrl cancled
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]     97: ${def_opmodtargetw}    90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    #canceled:6
    Check for the schedule control status      ${controll_res}      ${6}
 
 #checking negative scenario by editing a control base of canceled control
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      -8000
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}

    Set Suite Variable      ${ActivePowerDischarge-OpmodTargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}

Ieee2030-ST-APLDischarge-OpmodTargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all                      
    Log   ${ActivePowerDischarge-OpmodTargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}
    Run Keyword If   '${ActivePowerDischarge-OpmodTargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-ActivePowerSet-OpmodTargetW-ScheduleCtrlOnActive-Canceled

Ieee2030-ST-APLDischarge-OpmodTargetW-ScheduleCtrl-AddModify
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all              
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1_without_def}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodtargetw}    Node_1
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
    ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    DERControlBase_opModTargetW_value
    ${2030_control_val}=    Evaluate    abs(int(${2030_control_val}*${0.1}))

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}    
    
    #verifying adding of a control
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${25}     ${ctrl_duration}    
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    97: ${2030_control_val}   90: 1    90: 0


    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_1}      ${1}  #ctrl received 
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}


 # verifying modifying control value
    ${modified_ctrl_value}=     Set Variable    ${7000}
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${modified_ctrl_value}
    ${modified_ctrl_value}=     Evaluate    abs(int(${modified_ctrl_value}*${0.1}))
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]     97: ${modified_ctrl_value}   90: 1    90: 0


    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
   #ctrl starts
    Log    Schedule Control Started
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    97: ${modified_ctrl_value}   90: 1 
    Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}

  #on ctrl end
    Log    Schedule Control Ended
    #500 is expected ctrl value at control base  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    90: 0    #disable will be there in case of default not present and running schedule got ended
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end
   #  ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1     #this wait is for the removal of control by 2030
   #  Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   #  Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]

Ieee2030-ST-APLDischarge-opModTargetW-DefaultCtrl-ScheduleCtrl
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all                  
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodtargetw}    Node_1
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
    ${def_opmodtargetw}=        Set Variable     ${400}
    ${scheduled_opmodtargetw}=        Set Variable     ${111}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
    
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    97: ${def_opmodtargetw}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]     97: ${def_opmodtargetw}    90: 1
 #setup schedule control
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}       
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${20}     ${ctrl_duration}    
 #chck for schedule added    before control start
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]   97: ${scheduled_opmodtargetw}   90: 1    90: 0

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_1}      ${1}  #ctrl recvd
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    ${calc_offset_1}=     Evaluate    ${controlstarttime}-${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
    Verify the No Of Points populated in modbus        ${samplejson}      ${3}


    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Check for value in ActivePowerSet Registers       97: ${scheduled_opmodtargetw}      90: 1         
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       97: ${scheduled_opmodtargetw}   90: 1        

    Wait Until Keyword Succeeds   22x   1s  wait until time reaches    ${cumulative_endtime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
 #on ctrl end
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       97: ${def_opmodtargetw}   90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end
Ieee2030-ST-APLDischarge-opModTargetW-ScheduleCtrlStartBeforeGpcStart
   [Documentation]    Test case to check the scenario where schedule control starts before GPC start     
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all               
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw}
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
    ${def_opmodtargetw}=        Set Variable     ${400}
    ${scheduled_opmodtargetw}=        Set Variable     ${111}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
    ${currtime}=    get current time from server
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}    
 #setup contd.
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${0}     ${ctrl_duration}    
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    Sleep    2s
    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodtargetw}    Node_1
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Sleep     1s

 #check for active set reg on active
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       97: ${scheduled_opmodtargetw}   90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_res}[0][1]
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started

 #check scheduled set reg-bverifying timeoffset,stop time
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
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    97: ${def_opmodtargetw}
 #wait for control end
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]       97: ${def_opmodtargetw}    90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${3}  #ctrl ended status =3
   
Ieee2030-ST-APLDischarge-opModTargetW-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
   [Documentation]    This test case is to verify the scheduled control on active set register with non zero value after null value being written for apl discharge
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all                      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodtargetw}    Node_1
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
    ${2030_modified_schdl_ctrl_val}=     Set Variable      ${5000}
    ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    DERControlBase_opModTargetW_value
    ${2030_control_val}=    Evaluate    abs(int(${2030_control_val}*${0.1}))
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}         
   
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Sleep    2s
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${20}     ${ctrl_duration}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       97: ${2030_def_ctl}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       97: ${2030_def_ctl}      90: 1
    Wait Until Keyword Succeeds   23x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${1}  #ctrl received 
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]       97: ${2030_control_val}      90: 1      90: 0
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]     97: ${2030_control_val}      90: 1 
  #null value in control base therby activating default
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${EMPTY}
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_multiplier      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
    
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       97: ${2030_def_ctl}      90: 1 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]
    ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the No Of Points populated in modbus        ${samplejson_sch}      ${0}
  #activating the paused scheduled control by adding a nonzero value to control base
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${2030_modified_schdl_ctrl_val}
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_multiplier      0
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${4}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${Schedule_list}     ${4}

    ${2030_modified_schdl_ctrl_val}=    Evaluate    abs(int(${2030_modified_schdl_ctrl_val}*${0.1}))
     Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]        97: ${2030_modified_schdl_ctrl_val}      90: 1 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[3]    97: ${2030_modified_schdl_ctrl_val}    90: 1    90: 0

 #on ctrl end
    Wait Until Keyword Succeeds   37x   1s  wait until time reaches    ${cumulative_endtime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${5}
    Sleep   1s
    Log    Schedule Control Ended
    #500 is expected ctrl value at control base  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]       97: ${2030_def_ctl}     90: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end

Ieee2030-ST-APLDischarge-opModTargetW-DefaultCtrl-negativeValue
   [Documentation]    This test case is to verify the schedule control with positive value in control base for apldischarge 
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all     
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw_negative}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodtargetw}    Node_1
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
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

Ieee2030-ST-APLDischarge-opModTargetW-ScheduleCtrl-NegativeValue
   [Documentation]    This test case is to verify the schedule control with positive value in control base for apldischarge
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1_without_def}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodtargetw}    Node_1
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
   ${2030_control_val}=    Evaluate    int(${2030_control_val}*${0.1})
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_Negative}    mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_Negative} 


   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_Negative}    ${currtime}    ${20}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

   Wait Until Keyword Succeeds   24x   1s  wait until time reaches    ${controlstarttime}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   Length should be      ${Schedule_list}     ${1}
   Length should be      ${active_list}     ${1}
     
#next set

Ieee2030-ST-APLDisharge-opModMaxLimW-DefaultCtrl-AddModify-Null
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all 
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${2030_5_AplDischarge_opModMaxLimW_defaultCtrlOnly}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    Log communication log    ${dev_ip}    5683
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    stop 2030.5 server
   ...    AND    post teardown actions

   Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opModMaxLimW}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}

   ${mrid_def_ctrl}=       Get Element Text      ${2030_5_AplDischarge_opModMaxLimW_defaultCtrlOnly}      ./DefaultDERControl/mRID
   ${expected_ctrl_val}=       Set Variable     ${5000}
   Sleep    2s
   FOR    ${i}    IN RANGE     ${2}
      IF    ${i} == ${1}    
         Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimW      7000
         ${expected_ctrl_val}=       Set Variable     ${7000}
         ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
         Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
      END
       Wait Until Keyword Succeeds    15x    1s    Length should be      ${default_list}     ${i+1}
         Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
         Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i}]    97: ${expected_ctrl_val}
        Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i}]    97: ${expected_ctrl_val}    90: 1
    END

   #null value in control base
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimW      ${EMPTY}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${3}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[2]    
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]     90: 0 
Ieee2030-ST-APLDisharge-opModMaxLimW-ScheduleCtrl-AddModify
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all            
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${2030_5_AplDischarge_opModMaxLimW_scheduledCtrlOnly}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opModMaxLimW}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    Log communication log    ${dev_ip}    5683
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Download Configuration and apply   ${config_blank}
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    post teardown actions

   ${ctrl_duration}=       Set Variable            ${20}       
   ${currtime}=    get current time from server
   ${2030_control_val}=    get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimW_1}    DERControlBase_opModMaxLimW
   ${mrid_1}=       get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimW_1}    mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${2030_5_scheduledCtrl_opModMaxLimW_1}    
    
   #  verifying adding of a control
   Sleep    2s
   Schedule controls in server db file for start time in epoc and duration    ${2030_5_scheduledCtrl_opModMaxLimW_1}    ${currtime}    ${25}     ${ctrl_duration}    
   Set local Variable    ${timeinterval1}    ${controlstarttime}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    97: ${2030_control_val}   90: 1    90: 0

   ${controll_1}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_1}      ${1}  #ctrl received 
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
   ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
   Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
   ${calc_offset_1}=     Evaluate    ${controlstarttime}-${ctrl_rcv_time}
   Read modbus register value and check if equals     ${45014}     ${2}    ${calc_offset_1}
   verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
   Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
   Verify the No Of Points populated in modbus        ${samplejson}      ${3}

   # verifying modifying control value. In CSIP Version 2018, modifying the control base value of a control will not have any effect.
   ${modified_ctrl_value}=     Set Variable    7000
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimW      ${modified_ctrl_value}

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}   #Because control base modification did not have any effect

   Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

   Log    Schedule Control Started
   Sleep   1s
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
   # The initial control base value will be present in the active list, not the modified value.
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    97: ${2030_control_val}      90: 1        
   Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}

   #on ctrl end
   Sleep   1s
   Log    Schedule Control Ended  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    90: 0 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

Ieee2030-ST-APLDischarge-opModMaxLimW-ScheduleCtrl-Canceled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all           
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${2030_5_AplDischarge_opModMaxLimW_defaultAndScheduledCtrl}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opModMaxLimW}    Node_1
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
   ${def_opmodmaxlimw}=        Set Variable     ${5000}
   ${scheduled_opmodmaxlimw}=        Set Variable     ${4000}
   ${mrid_1}=       get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${2030_5_scheduledCtrl_opModMaxLimW_1}    
   
   Schedule controls in server db file for start time in epoc and duration    ${2030_5_scheduledCtrl_opModMaxLimW_1}    ${currtime}    ${15}     ${ctrl_duration}  
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]       97: ${scheduled_opmodmaxlimw}      90: 1      90: 0   
   Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${2}
   Sleep   1s
   #schdl ctrl start
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   #for checking  ctrl received:1
   Check for the schedule control status      ${controll_res}      ${1}
   #ctrl started:2
   Check for the schedule control status      ${controll_res}     ${2}  
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]    97: ${scheduled_opmodmaxlimw}     90: 1 
   Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    2

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${3}

 
   #check schdl ctrl cancled
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[2]       97: ${def_opmodmaxlimw}     90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   #canceled:6
   Check for the schedule control status      ${controll_res}      ${6}
 
   #checking negative scenario by editing a control base of canceled control
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      8000
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${3}
   Set Suite Variable      ${ActivePowerDischargeLimit-OpModMaxLimW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}

Ieee2030-ST-APLDischarge-opModMaxLimW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all           
    Log   ${ActivePowerDischargeLimit-OpModMaxLimW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}
    Run Keyword If   '${ActivePowerDischargeLimit-OpModMaxLimW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-APLDischarge-opModMaxLimW-ScheduleCtrl-Canceled

Ieee2030-ST-APLDischarge-opModMaxLimW-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all 
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${2030_5_AplDischarge_opModMaxLimW_defaultAndScheduledCtrl}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opModMaxLimW}    Node_1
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
   ${2030_def_ctl}=       Set Variable     ${5000}
   ${2030_modified_schdl_ctrl_val}=     Set Variable      ${6000}
   ${2030_control_val}=    get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimW_1}    DERControlBase_opModMaxLimW
   ${mrid_1}=       get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimW_1}    mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${2030_5_scheduledCtrl_opModMaxLimW_1}         
   
   Schedule controls in server db file for start time in epoc and duration    ${2030_5_scheduledCtrl_opModMaxLimW_1}    ${currtime}    ${20}     ${ctrl_duration}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]       97: ${2030_control_val}      90: 1      90: 0 
   Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}

   #on ctl start
   Log    Schedule Control Started
   Sleep   1s
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl received response
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started response
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]     97: ${2030_control_val}      90: 1 

   #null value in control base
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimW      ${EMPTY}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   # verifying modification of control value. In CSIP Version 2018, modifying the control base value of a control will not have any effect.
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}    
   Length should be      ${Schedule_list}     ${2}

   #modifying the scheduled control by adding a nonzero value to control base
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimW      ${2030_modified_schdl_ctrl_val}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   #verifying modification of control value. In CSIP Version 2018, modifying the control base value of a control will not have any effect.
   Sleep   1s
   Length should be      ${active_list}     ${2}    #Because control base modification did not have any effect
   Length should be      ${Schedule_list}     ${2} 

   #on ctrl end
   Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
   Sleep   1s
   Log    Schedule Control Ended
 
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]      97: ${2030_def_ctl}     90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

Ieee2030-ST-APLDischarge-opModMaxLimW-ScheduleCtrlStartBeforeGpcStart
   [Documentation]    Test case to check the scenario where schedule control starts before GPC start
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all 
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${2030_5_AplDischarge_opModMaxLimW_defaultAndScheduledCtrl}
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
   ${def_opmodmaxlimw}=        Set Variable     ${5000}
   ${scheduled_opmodmaxlimw}=        Set Variable     ${4000}
   ${mrid_1}=       get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${2030_5_scheduledCtrl_opModMaxLimW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${2030_5_scheduledCtrl_opModMaxLimW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Sleep    2s
   Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opModMaxLimW}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       97: ${scheduled_opmodmaxlimw}     90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_res}[0][1]
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started

   #check scheduled set reg-bverifying timeoffset,stop time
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
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]      97: ${scheduled_opmodmaxlimw}    90: 1
   #wait for control end
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${2}
   #control end check active set 
   Sleep   1s
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]       97: ${def_opmodmaxlimw}     90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${3}  #ctrl ended status =3

Ieee2030-ST—APLDischarge-opModMaxLimW-DefaultCtrl-ScheduleCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all                       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_AplDischarge_opModMaxLimW_defaultAndScheduledCtrl}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opModMaxLimW}    Node_1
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
    ${def_opmodmaxlimw}=        Set Variable     ${5000}
    ${scheduled_opmodmaxlimw}=        Set Variable     ${4000}
    ${mrid_1}=       get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimW_1}    mRID
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    97: ${def_opmodmaxlimw}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]             97: ${def_opmodmaxlimw}    90: 1
 #setup schedule control
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}       
    Schedule controls in server db file for start time in epoc and duration    ${2030_5_scheduledCtrl_opModMaxLimW_1}    ${currtime}    ${20}     ${ctrl_duration}    
 #chck for schedule added    before control start
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0] 
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    97: ${scheduled_opmodmaxlimw}    90: 1    90: 0
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_1}      ${1}  #ctrl recvd
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
    Verify the No Of Points populated in modbus        ${samplejson}      ${3}

    Wait Until Keyword Succeeds   24x   1s  wait until time reaches    ${controlstarttime}    
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       97: ${scheduled_opmodmaxlimw}      90: 1         
    Wait Until Keyword Succeeds   ${cumulative_endtime}x   1s  wait until time reaches    ${cumulative_endtime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}

 #on ctrl end
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       97: ${def_opmodmaxlimw}     90: 1 
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end

#nextset
Ieee2030-ST-APLDischarge-OpmodfixedW-DefaultCtrl-AddModify-Null-NoScheduleCtrlPresent
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl_opmodfixedW_pos}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodfixedw}    Node_1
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
    ${mrid_def_ctrl}=       Get Element Text      ${db_srv_defaultControl_opmodfixedW_pos}      ./DefaultDERControl/mRID
    ${expected_ctrl_val}=       Set Variable     ${400}
    Sleep    2s
    FOR    ${i}    IN RANGE     ${2}
        IF    ${i} == ${1}    
            Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModFixedW      7000
            ${expected_ctrl_val}=       Set Variable     ${700}
            ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
            Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
        END
        Wait Until Keyword Succeeds    15x    1s    Length should be      ${default_list}     ${i+1}
         Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
         Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i}]    97: ${expected_ctrl_val}
        Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i}]    97: ${expected_ctrl_val}    90: 1
    END

    #null value in control base
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModFixedW      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
        Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}   ${3}  
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[2]    
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]     90: 0 

Ieee2030-ST-APLDischarge-OpmodFixedW-ScheduleCtrl-AddModify-DefaultCtrlAbsent
    [Documentation]    Add and Modify ScheduleControl using  OpmodFixedW with  DefaultCtrlAbsent
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1_without_def}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodfixedw}    Node_1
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
    ${2030_control_val}=    Set Variable            ${1111}  
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${0.1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_pos}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_pos}    
    
    #verifying adding of a control
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_pos}    ${currtime}    ${25}     ${ctrl_duration}    
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    97: ${2030_control_val}    90: 1    90: 0    
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_1}      ${1}  #ctrl received 
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
    Verify the No Of Points populated in modbus        ${samplejson}      ${3}

 # verifying modifying control value
    ${modified_ctrl_value}=     Set Variable    7000
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${7000}
    ${modified_ctrl_value}=     Evaluate    int(${modified_ctrl_value}*${0.1})

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]    97: ${modified_ctrl_value}    90: 1    90: 0
    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0] 
   #ctrl starts
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       97: ${modified_ctrl_value}      90: 1          
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}

   #on ctrl end
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       90: 0    #disable will be there in case of default not present and running schedule got ended
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end

   #  ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1     #this wait is for the removal of control by 2030
   #  Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   #  Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]


Ieee2030-ST-APLDischarge-OpmodFixedW-ScheduleCtrlOnActive-Canceled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all           
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_defaultControl_opmodfixedW_pos}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodfixedw}    Node_1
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
   ${scheduled_opmodfixedw}=        Set Variable     ${111}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_pos}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_pos}  

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       97: ${def_opmodfixedw}        
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       97: ${def_opmodfixedw}     90: 1   
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]  
   
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_pos}    ${currtime}    ${15}     ${ctrl_duration}    
   Wait Until Keyword Succeeds   18x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${2}
   #schdl ctrl start
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   #for checking  ctrl received:1
   Check for the schedule control status      ${controll_res}      ${1}
   #ctrl started:2
   Check for the schedule control status      ${controll_res}     ${2}  
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]       97: ${scheduled_opmodfixedw}     90: 1 
   Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    2
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${3}

   #check schdl ctrl cancled
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[2]       97: ${def_opmodfixedw}     90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   #canceled:6
   Check for the schedule control status      ${controll_res}      ${6}
   
   #checking negative scenario by editing a control base of canceled control
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      -8000
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${3}
   Set Suite Variable      ${ActivePowerLimitDischarge-OpmodFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}

Ieee2030-ST-APLDischarge-OpmodFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all            
    Log   ${ActivePowerLimitDischarge-OpmodFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}
    Run Keyword If   '${ActivePowerLimitDischarge-OpmodFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-ActivePowerSet-OpmodFixedW-ScheduleCtrlOnActive-Canceled


Ieee2030-ST-APLDischarge-OpmodFixedW-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all          
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl_opmodfixedW_pos}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodfixedw}    Node_1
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
    ${2030_modified_schdl_ctrl_val}=     Set Variable      ${5000}
    ${2030_control_val}=    Set Variable      ${1111}
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${0.1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_pos}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_pos}         
   
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_pos}    ${currtime}    ${20}     ${ctrl_duration}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${1}  #ctrl received 
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       97: ${2030_control_val}      90: 1  
  #null value in control base
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       97: ${2030_def_ctl}      90: 1  
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]
  #activating the scheduled control by adding a nonzero value to control base
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${5000}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${4}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${Schedule_list}     ${4}
    ${2030_modified_schdl_ctrl_val}=    Evaluate    int(${2030_modified_schdl_ctrl_val}*${0.1})
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]       97: ${2030_modified_schdl_ctrl_val}      90: 1  
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[3]    97: ${2030_modified_schdl_ctrl_val}    90: 1    90: 0
 #on ctrl end
    Wait Until Keyword Succeeds   ${cumulative_endtime}x   1s  wait until time reaches    ${cumulative_endtime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${5}

    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base  
    Check for value in ActivePowerSet Registers       97: ${2030_def_ctl}     90: 1 
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end
   
Ieee2030-ST-APLDischarge-OpmodFixedW-ScheduleCtrlStartBeforeGpcStart
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl_opmodfixedW_pos}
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
    ${scheduled_opmodfixedw}=        Set Variable     ${111}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_pos}    mRID
    ${currtime}=    get current time from server
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_pos}    
 #setup contd.
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_pos}    ${currtime}    ${0}     ${ctrl_duration}    
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    Sleep    2s
    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodfixedw}    Node_1
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Sleep     1s

 #check for active set reg on active
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       97: ${scheduled_opmodfixedw}     90: 1 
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
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       97: ${scheduled_opmodfixedw}    90: 1

 #wait for control end
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${2}
    Sleep   1s
    Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]       97: ${def_opmodfixedw}     90: 1 
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${3}  #ctrl ended status =3

Ieee2030-ST-APLDischarge-OpmodFixedW-DefaultCtrl-NegativeValue
   [Documentation]    This test case is to verify the schedule control with positive value in control base for apldischarge 
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_defaultControl_opmodfixedW_neg}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodfixedw}    Node_1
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
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]  

   
Ieee2030-ST-APLDischarge-OpmodFixedW-ScheduleCtrl-NegativeValue
   [Documentation]    This test case is to verify the schedule control with positive value in control base for apldischarge
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all     
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1_without_def}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodfixedw}    Node_1
   ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   ...    AND    Apply configuration
   ...    AND    Start_Traff_Monitor    ${1}    ${2}

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
  ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
  ...    AND    Apply configuration
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    post teardown actions

   ${ctrl_duration}=       Set Variable            ${20}       
   ${currtime}=    get current time from server
   ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_neg}    DERControlBase_opModFixedW
   ${2030_control_val}=    Evaluate    int(${2030_control_val}*${0.1})
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_neg}    mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_neg}    

   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_neg}    ${currtime}    ${20}     ${ctrl_duration}    
   Wait Until Keyword Succeeds   24x   1s  wait until time reaches    ${controlstarttime}
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Length should be      ${active_list}     ${1}  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]   

Ieee2030-ST-APLDischarge-opModFixedW-DefaultCtrl-ScheduleCtrl
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all                  
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl_opmodfixedW_pos}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opmodfixedw}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    post teardown actions
 #check default is added in active set
    Sleep  2s
    ${def_opmodfixedw}=        Set Variable     ${400}
    ${scheduled_opmodfixedw}=        Set Variable     ${111}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_pos}    mRID
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]     97: ${def_opmodfixedw}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]      97: ${def_opmodfixedw}    90: 1
 #setup schedule control
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}       
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_pos}    ${currtime}    ${20}     ${ctrl_duration}    
 #chck for schedule added    before control start
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]       97: ${scheduled_opmodfixedw}    90: 1    90: 0

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_1}      ${1}  #ctrl recvd
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
    Verify the No Of Points populated in modbus        ${samplejson}      ${3}
    Wait Until Keyword Succeeds   24x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}

 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       97: ${scheduled_opmodfixedw}      90: 1         
    Wait Until Keyword Succeeds   ${cumulative_endtime}x   1s  wait until time reaches    ${cumulative_endtime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}

 #on ctrl end
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       97: ${def_opmodfixedw}     90: 1 
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end

#nextset
Ieee2030-ST-APLDisharge-opModMaxLimWInject-DefaultCtrl-AddModify-Null 
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${2030_5_AplDischarge_opModMaxLimWInject_defaultCtrlOnly}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 

   [Teardown]    Run Keywords    fetch log and check Leak
   ...    AND    Log communication log    ${dev_ip}    5683
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
   ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    post teardown actions

   Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opModMaxLimWInject}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}

   ${mrid_def_ctrl}=       Get Element Text      ${2030_5_AplDischarge_opModMaxLimWInject_defaultCtrlOnly}      ./DefaultDERControl/mRID
   ${expected_ctrl_val}=       Set Variable     ${3000}
   Sleep    2s
   FOR    ${i}    IN RANGE     ${2}
      IF    ${i} == ${1}    
         Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimWInject_value      7000
         ${expected_ctrl_val}=       Set Variable     ${7000}
         ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
         Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
      END
      Wait Until Keyword Succeeds    15x    1s    Length should be      ${default_list}     ${i+1}
      Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
      Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i}]     97: ${expected_ctrl_val}
      Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i}]      97: ${expected_ctrl_val}    90: 1
   END

   #null value in control base
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimWInject_value      ${EMPTY}
   Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModMaxLimWInject_multiplier      ${EMPTY}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${3}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[2]    
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]     90: 0 

Ieee2030-ST-APLDisharge-opModMaxLimWInject-ScheduleCtrl-AddModify
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all              
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_AplDischarge_opModMaxLimWInject_schedCtrlOnly}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opModMaxLimWInject}    Node_1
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
    ${2030_control_val}=    get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    DERControlBase_opModMaxLimWInject_value
    ${mrid_1}=       get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    
    
    #verifying adding of a control
    Schedule controls in server db file for start time in epoc and duration    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    ${currtime}    ${25}     ${ctrl_duration}    
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_1}      ${1}  #ctrl received 
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
    Verify the No Of Points populated in modbus        ${samplejson}      ${3}

    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    97: ${2030_control_val}    90: 1    90: 0


 # verifying modifying control value
    ${modified_ctrl_value}=     Set Variable    ${7000}
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWInject_value      ${modified_ctrl_value}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]    97: ${modified_ctrl_value}    90: 1    90: 0


    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}
   #ctrl starts
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       97: ${modified_ctrl_value}      90: 1          
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
  #on ctrl end
    Sleep   1s
    Log    Schedule Control Ended  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       90: 0    #disable will be there in case of default not present and running schedule got ended
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end

   #  ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1     #this wait is for the removal of control by 2030
   #  Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   #  Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]


Ieee2030-ST-APLDischarge-opModMaxLimWInject-ScheduleCtrl-Canceled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${2030_5_AplDischarge_opModMaxLimWInject_defAndSchCtrl}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opModMaxLimWInject}    Node_1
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
   ${def_opmodmaxlimwinject}=        Set Variable     ${5000}
   ${scheduled_opmodmaxlimwinject}=        Set Variable     ${4000}
   ${mrid_1}=       get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    
   
   Schedule controls in server db file for start time in epoc and duration    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    ${currtime}    ${15}     ${ctrl_duration}    
   Wait Until Keyword Succeeds   18x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${2}

   #schdl ctrl start
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   #for checking  ctrl received:1
   Check for the schedule control status      ${controll_res}      ${1}
   #ctrl started:2
   Check for the schedule control status      ${controll_res}     ${2}  
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]       97: ${scheduled_opmodmaxlimwinject}     90: 1 
   Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    2
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${3}
   #check schdl ctrl cancled
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[2]       97: ${def_opmodmaxlimwinject}     90: 1 
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   #canceled:6
   Check for the schedule control status      ${controll_res}      ${6}
   
   #checking negative scenario by editing a control base of canceled control
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWInject_value      8000
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${3}
   Set Suite Variable      ${ActivePowerDischargeLimit-OpModMaxLimWInject-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}

Ieee2030-ST-APLDischarge-opModMaxLimWInject-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all                       
   Log   ${ActivePowerDischargeLimit-OpModMaxLimWInject-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}
   Run Keyword If   '${ActivePowerDischargeLimit-OpModMaxLimWInject-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-APLDischarge-opModMaxLimWInject-ScheduleCtrl-Canceled

Ieee2030-ST-APLDischarge-opModMaxLimWInject-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all                       
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${2030_5_AplDischarge_opModMaxLimWInject_defAndSchCtrl}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
   ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opModMaxLimWInject}    Node_1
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
   ${2030_def_ctl}=       Set Variable     ${5000}
   ${2030_modified_schdl_ctrl_val}=     Set Variable      ${6000}
   ${2030_control_val}=    get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    DERControlBase_opModMaxLimWInject_value
   ${mrid_1}=       get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    mRID
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${2030_5_scheduledCtrl_opModMaxLimWInject_1}         
   
   Schedule controls in server db file for start time in epoc and duration    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    ${currtime}    ${20}     ${ctrl_duration}
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Wait Until Keyword Succeeds   23x   1s  wait until time reaches    ${controlstarttime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${2}

   #on ctl start
   Log    Schedule Control Started
   Sleep   1s
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl received 
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       97: ${2030_control_val}      90: 1 
   #null value in control base therby activating default
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWInject_value      ${EMPTY}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWInject_multiplier      ${EMPTY}
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
   
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       97: ${2030_def_ctl}      90: 1 

   #activating the paused scheduled control by adding a nonzero value to control base
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWInject_value      ${2030_modified_schdl_ctrl_val}
   Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModMaxLimWInject_multiplier      0
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${4}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${Schedule_list}     ${4}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]       97: ${2030_modified_schdl_ctrl_val}      90: 1 
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[3]    97: ${2030_modified_schdl_ctrl_val}    90: 1    90: 0
   #on ctrl end
   Wait Until Keyword Succeeds   ${cumulative_endtime}x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${5}

   Sleep   1s
   Log    Schedule Control Ended  
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]       97: ${2030_def_ctl}     90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}     ${3}    #control end

Ieee2030-ST-APLDischarge-opModMaxLimWInject-ScheduleCtrlStartBeforeGpcStart
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all 
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${2030_5_AplDischarge_opModMaxLimWInject_defAndSchCtrl}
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
   ${def_opmodmaxlimwinject}=        Set Variable     ${5000}
   ${scheduled_opmodmaxlimwinject}=        Set Variable     ${4000}
   ${mrid_1}=       get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Sleep    2s
   Set 2030.5 ip and modbus ip in configuration file    ${config_AplDischarge_opModMaxLimWInject}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
   ${ctrl_rcv_time}=       Convert To Integer   ${controll_res}[0][1]
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started

   #check scheduled set reg-bverifying timeoffset,stop time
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
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]      97: ${scheduled_opmodmaxlimwinject}   90: 1
   #wait for control end
   Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${activelist}     ${2}
   Sleep   1s
   Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]      97: ${def_opmodmaxlimwinject}     90: 1
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${3}  #ctrl ended status =3

#-------------------------------Offline Behaviour test scenarios-------------------------------

Ieee2030-ST-APLDischarge-MaxLimWInject-OfflineBhvr-DcapBased-FDEna-WithDef
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${2030_5_AplDischarge_opModMaxLimWInject_defAndSchCtrlDcap10}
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
   ${def_opmodmaxlimwinject}=        Set Variable     ${5000}
   ${scheduled_opmodmaxlimwinject}=        Set Variable     ${4000}
   ${mrid_1}=       get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplDischarge_opmodmaxlimwInject_FDEna}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1     90: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       97: ${def_opmodmaxlimwinject}

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       97: ${def_opmodmaxlimwinject}     90: 1 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       97: ${scheduled_opmodmaxlimwinject}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started again
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       97: ${scheduled_opmodmaxlimwinject}     90: 1     90: 0

Ieee2030-ST-APLDischarge-MaxLimWInject-OfflineBhvr-TimeBased-FDEna-WithDef
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${2030_5_AplDischarge_opModMaxLimWInject_defAndSchCtrl}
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
   ${def_opmodmaxlimwinject}=        Set Variable     ${5000}
   ${scheduled_opmodmaxlimwinject}=        Set Variable     ${4000}
   ${mrid_1}=       get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplDischarge_opmodmaxlimwInject_FDEnaTimeBased}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1     90: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       97: ${def_opmodmaxlimwinject}

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       97: ${def_opmodmaxlimwinject}     90: 1 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       97: ${scheduled_opmodmaxlimwinject}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started again
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       97: ${scheduled_opmodmaxlimwinject}     90: 1     90: 0

Ieee2030-ST-APLDischarge-MaxLimWInject-OfflineBhvr-TimeBased-FDEna-WithoutDef
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_2}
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
   ${scheduled_opmodmaxlimwinject}=        Set Variable     ${4000}
   ${mrid_1}=       get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplDischarge_opmodmaxlimwInject_FDEnaTimeBased}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1     90: 0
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
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       97: ${scheduled_opmodmaxlimwinject}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started again
   # Check for the schedule control status      ${controll_res}      ${2}  #ctrl started again
   # #check def ctrl status 
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       97: ${scheduled_opmodmaxlimwinject}     90: 1     90: 0

Ieee2030-ST-APLDischarge-MaxLimWInject-OfflineBhvr-TimeBased-FDDisabled-WithDef
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${2030_5_AplDischarge_opModMaxLimWInject_defAndSchCtrl}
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
   ${def_opmodmaxlimwinject}=        Set Variable     ${5000}
   ${scheduled_opmodmaxlimwinject}=        Set Variable     ${4000}
   ${mrid_1}=       get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplDischarge_opmodmaxlimwInject_FDDisTimeBased}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s
  #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       97: ${def_opmodmaxlimwinject}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1     90: 0

   #make server offline
   stop portForwarder
   sleep     ${offlineTimeout}
   #check for active set reg on active with the def ctrl
   Length Should be     ${active_list}      1   #verify schedule list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   sleep     ${onlineRecoveryOffset}
   Length Should be     ${active_list}      1   #verify schedule list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${2}     ${1}  # check ctrl started again is not send
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1     90: 0
   Length Should be     ${Schedule_list}      1   #verify schedule list is not changed

Ieee2030-ST-APLDischarge-MaxLimWInject-OfflineBhvr-TimeBased-FDDisabled-WithoutDef
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_2}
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
   ${scheduled_opmodmaxlimwinject}=        Set Variable     ${4000}
   ${mrid_1}=       get Tag Value In Config    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${2030_5_scheduledCtrl_opModMaxLimWInject_1}    ${currtime}    ${0}     ${ctrl_duration}    
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplDischarge_opmodmaxlimwInject_FDDisTimeBased}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1     90: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1     90: 0

   #make server offline
   stop portForwarder
   sleep     ${offlineTimeout}
   #check for active set reg on active with the def ctrl
   Length Should be     ${active_list}      1   #verify schedule list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   sleep     ${onlineRecoveryOffset}
   Length Should be     ${active_list}      1   #verify schedule list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       97: ${scheduled_opmodmaxlimwinject}     90: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${2}     ${1}  # check ctrl started again is not send
   Length Should be     ${Schedule_list}      1   #verify schedule list is not changed
