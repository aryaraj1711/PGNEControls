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
${offlineTimeout}                   ${18}      #(taking offline res pollrate:10+ server offline detection timeout :5+3(nominal delay))
${onlineRecoveryOffset}             ${20}      #(10 seconds for retry)
#sct configuration
${config_ApSet_opmodfixedw}                             ${scheduleTransferFilesDir}/config_modbus_2030_ActivePowerSetOpmodFixedW.xml
${config_ApSet_opmodtargetw}                             ${scheduleTransferFilesDir}/config_modbus_2030_ActivePowerSetOpmodTargetW.xml

${config_blank}                                             ${scheduleTransferFilesDir}/config_blank.xml

${ActivePowerSet-OpmodFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}         ${FALSE}
${ActivePowerSet-OpmodTargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}         ${FALSE}

${config_ApSet_opmodfixedw_FD_True_Time}                             ${scheduleTransferFilesDir}/config_modbus_2030_APSetOpmodFixedW_FD_Ena_TimeBased.xml
${config_ApSet_opmodfixedw_FD_True_Dcap}                             ${scheduleTransferFilesDir}/config_modbus_2030_APSetOpmodFixedW_FD_Ena.xml
${config_ApSet_opmodfixedw_FD_False_Dcap}                             ${scheduleTransferFilesDir}/config_modbus_2030_APSetOpmodFixedW_FD_Disable.xml
${config_ApSet_opmodfixedw_FD_False_Time}                             ${scheduleTransferFilesDir}/config_modbus_2030_APSetOpmodFixedW_FD_Disable_TimeBased.xml

${config_ApSet_opmodtargetw_FD_True_Time}                             ${scheduleTransferFilesDir}/config_modbus_2030_APSetOpmodTargetW_FD_Ena_TimeBased.xml
${config_ApSet_opmodtargetw_FD_True_Dcap}                             ${scheduleTransferFilesDir}/config_modbus_2030_APSetOpmodTargetW_FD_Ena.xml
${config_ApSet_opmodtargetw_FD_False_Dcap}                             ${scheduleTransferFilesDir}/config_modbus_2030_APSetOpmodTargetW_FD_Disable.xml
${config_ApSet_opmodtargetw_FD_False_Time}                             ${scheduleTransferFilesDir}/config_modbus_2030_APSetOpmodTargetW_FD_Disable_TimeBased.xml
#serverconfig
${db_srv_ScheduledControl_1}                                 ${scheduleTransferDbDir}/serverConfig_directClient_WithoutDefault_PlPoll10.xml

${db_srv_ScheduleControl_OpModFixedW_1}                      ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_OpModFixedW.xml
${db_srv_ScheduleControl_OpModFixedW_Negative}               ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_OpModFixedW_neg.xml
${db_srv_DefaultCtrl_opmmodfixedw}                           ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodfixedw.xml
${db_srv_DefaultCtrl_opmmodfixedw_negative}                  ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodfixedw_negative.xml

${db_srv_ScheduleControl_OpModTargetW_1}                      ${scheduleTransferDbDir}/ST_2030_5_srv_ScheduleControl_OpModTargetW.xml
${db_srv_ScheduleControl_OpModTargetW_Negative}               ${scheduleTransferDbDir}/ST_2030_5_srv_ScheduleControl_OpModTargetW_neg.xml
${db_srv_DefaultCtrl_opmmodtargetw}                           ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodtargetw.xml
${db_srv_DefaultCtrl_opmmodtargetw_dcap20}                           ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodtargetw_dcap20.xml
${db_srv_DefaultCtrl_opmmodtargetw_negative}                  ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodtargetw_negative.xml

${db_srv_ScheduledControl_1_dcap10}                                 ${scheduleTransferDbDir}/serverConfig_directClient_WithoutDefault_dcap10.xml
${db_srv_DefaultCtrl_opmmodfixedw_dcap10}                           ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodfixedw_dcap10.xml
${db_srv_DefaultCtrl_opmmodtargetw_dcap10}                           ${scheduleTransferDbDir}/serverConfig_directClient_Default_Opmodtargetw_dcap10.xml
*** Keywords ***
subscribe to mqtt topics
    ${Schedule_list}=    MQTTLibrary.Subscribe    topic=/1/v1/models/29346/instances/0  qos=${0}  timeout=${0}    limit=${1}
    ${default_list}=    MQTTLibrary.Subscribe     topic=/1/v1/models/29346/instances/1  qos=${0}  timeout=${0}    limit=${1}
    ${active_list}=    MQTTLibrary.Subscribe      topic=/1/v1/models/29346/instances/2  qos=${0}  timeout=${0}    limit=${1}
    set test variable      ${Schedule_list}
    set test variable      ${default_list}
    set test variable      ${active_list}

Check Length Of Schedule List Is Greater Than Zero
    ${length}=    Get Length    ${Schedule_list}
    Run Keyword If    ${length} <= 0    Fail    Schedule list is still empty
    [Return]    ${length}

****Test Cases****
Ieee2030-ST-ActivePowerSet-OpmodFixedW-ScheduleCtrl-AddModify-DefaultCtrlAbsent
    [Documentation]    Add and Modify ScheduleControl using  OpmodFixedW with  DefaultCtrlAbsent
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_opmodfixedw}    Node_1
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
    ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${0.1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_1}    
    
    #verifying adding of a control
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${25}     ${ctrl_duration}    
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_1}      ${1}  #ctrl received 
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    # Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
    ${length}=    Wait Until Keyword Succeeds    10x    1s    Check Length Of Schedule List Is Greater Than Zero
    ${index_1}=    Evaluate    ${length} - 2
    ${index_2}=    Evaluate    ${length} - 1
    IF    ${length} == 2
        Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[${index_1}]
        Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[${index_2}]    105: ${2030_control_val}    100: 1    100: 0

        ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
        Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
        verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
        Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
        Verify the No Of Points populated in modbus        ${samplejson}      ${3}

    ELSE IF    ${length} == 1
        Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[${index_2}]    105: ${2030_control_val}    100: 1    100: 0

        ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
        Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
        verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
        Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
        Verify the No Of Points populated in modbus        ${samplejson}      ${3}

    END

   # verifying modifying control value
    ${modified_ctrl_value}=     Set Variable    7000
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${modified_ctrl_value}
    ${modified_ctrl_value}=     Evaluate    int(${modified_ctrl_value}*${0.1})
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    ${expected_length}=    Evaluate    ${length} + 1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${expected_length}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[${length}]    105: ${modified_ctrl_value}    100: 1    100: 0

    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${length}

   #ctrl starts
    Log    Schedule Control Started
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[${index_2}]       105: ${modified_ctrl_value}      100: 1          
    Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
    #on ctrl end
    Log    Schedule Control Ended
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${expected_length}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[${length}]       100: 0    
    #disable will be there in case of default not present and running schedule got ended            

    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end


Ieee2030-ST-ActivePowerSet-OpmodFixedW-ScheduleCtrl-NegativeValue
    [Documentation]    This test case is to verify the negative value as control value in schedule control without default
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all              
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_opmodfixedw}    Node_1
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
    ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_Negative}    DERControlBase_opModFixedW
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${0.1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_Negative}    mRID

    Sleep    2s
    #verifying adding of a control
    Schedule controls in server db file for start time in epoc and duration     ${db_srv_ScheduleControl_OpModFixedW_Negative}    ${currtime}    ${60}     ${ctrl_duration}    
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
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]       105: ${2030_control_val}    100: 1    100: 0

Ieee2030-ST-ActivePowerSet-OpmodFixedW-DefaultCtrl-AddModify-Null-NoScheduleCtrlPresent
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_opmodfixedw}    Node_1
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
    ${mrid_def_ctrl}=       Get Element Text      ${db_srv_DefaultCtrl_opmmodfixedw}      ./DefaultDERControl/mRID
    ${expected_ctrl_val}=       Set Variable     ${400}
    Sleep    1s
    FOR    ${i}    IN RANGE     ${2}
        IF    ${i} == ${1}    
            Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModFixedW      7000
            ${expected_ctrl_val}=       Set Variable     ${700}
            ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
            Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
            Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${i+1}
            Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
        END
        Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${i+1}
        Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
        Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i}]    105: ${expected_ctrl_val}
        Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i}]    105: ${expected_ctrl_val}    100: 1
    END

    #null value in control base
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModFixedW      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[2]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    100: 0

Ieee2030-ST-ActivePowerSet-OpmodFixedW-DefaultCtrl-NegativeValue
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw_negative}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_opmodfixedw}    Node_1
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
    
    ${expected_ctrl_val}=       Set Variable     ${-400}
    Wait Until Keyword Succeeds    12x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       105: ${expected_ctrl_val}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${expected_ctrl_val}    100: 1

Ieee2030-ST-ActivePowerSet-OpmodFixedW-DefaultCtrl-ScheduleCtrl
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_opmodfixedw}    Node_1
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
    ${scheduled_opmodfixedw}=        Set Variable     ${111}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    Wait Until Keyword Succeeds    12x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    105: ${def_opmodfixedw}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    105: ${def_opmodfixedw}    100: 1
 #setup schedule control
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}       
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}     ${ctrl_duration}    
 #chck for schedule added    before control start
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    105: ${scheduled_opmodfixedw}    100: 1    100: 0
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
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       105: ${scheduled_opmodfixedw}      100: 1         
    Wait Until Keyword Succeeds   22x   1s  wait until time reaches    ${cumulative_endtime}
 #on ctrl end
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base  
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${def_opmodfixedw}     100: 1 
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end


Ieee2030-ST-ActivePowerSet-OpmodFixedW-ScheduleCtrlOnActive-Canceled
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_opmodfixedw}    Node_1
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

    Sleep  2s
    ${ctrl_duration}=   Set Variable          ${40}
    ${def_opmodfixedw}=        Set Variable     ${400}
    ${scheduled_opmodfixedw}=        Set Variable     ${111}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${currtime}=    get current time from server
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_1} 

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${def_opmodfixedw}     100: 1    
    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${15}     ${ctrl_duration}    
    Wait Until Keyword Succeeds   18x   1s  wait until time reaches    ${controlstarttime}
 #schdl ctrl start
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    #for checking  ctrl received:1
    Check for the schedule control status      ${controll_res}      ${1}
    #ctrl started:2
    Check for the schedule control status      ${controll_res}     ${2}  

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       105: ${scheduled_opmodfixedw}     100: 1

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0] 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]       105: ${scheduled_opmodfixedw}     100: 1     100: 0

    Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Sleep    2s
 
 #check schdl ctrl cancled
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${def_opmodfixedw}     100: 1 
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    #canceled:6
    Check for the schedule control status      ${controll_res}      ${6}
 
 #checking negative scenario by editing a control base of canceled control
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      8000
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Sleep    1s
    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${def_opmodfixedw}     100: 1
    Set Suite Variable      ${ActivePowerSet-OpmodFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}

Ieee2030-ST-ActivePowerSet-OpmodFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all              
    Log   ${ActivePowerSet-OpmodFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}
    Run Keyword If   '${ActivePowerSet-OpmodFixedW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-ActivePowerSet-OpmodFixedW-ScheduleCtrlOnActive-Canceled

Ieee2030-ST-ActivePowerSet-OpmodFixedW-ScheduleCtrlStartBeforeGpcStart
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw}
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
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${currtime}=    get current time from server
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_1}    
 #setup contd.
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${0}     ${ctrl_duration}    
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    Sleep    2s
    Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_opmodfixedw}    Node_1
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Sleep     1s

 #check for active set reg on active
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1  
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_res}[0][1]
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started

 #check scheduled set reg
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
    ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
    #Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    ${control_body}=    Get From Dictionary    ${samplejson_sch}    ControlBody
    ${min_final_offset}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 5         #because modbus thread takes 5 seconds to start
    ${max_final_offset}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 4
    ${timeoffset_list_from_ctrlBody}=     Create List    ${control_body[0]['TimeOffset']}      ${control_body[1]['TimeOffset']}       ${control_body[2]['TimeOffset']}
    ${expected_timeoffset_list1}=     Create List    ${0}      ${0}       ${min_final_offset}
    ${expected_timeoffset_list2}=     Create List    ${0}      ${0}       ${max_final_offset}
   #  Should Be Equal    ${timeoffset_list_from_ctrlBody}     ${expected_timeoffset_list}
    Should Be True    ${timeoffset_list_from_ctrlBody} in [${expected_timeoffset_list1}, ${expected_timeoffset_list2}]
    Verify the stop time populated in modbus      ${samplejson_sch}       ${cumulative_endtime}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodfixedw}     100: 1     100: 0

 #check for default set reg 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       105: ${def_opmodfixedw}

 #wait for control end
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}

 #control end check active set 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       105: ${def_opmodfixedw}     100: 1 
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${3}  #ctrl ended status =3

Ieee2030-ST-ActivePowerSet-OpmodFixedW-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_opmodfixedw}    Node_1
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

    Sleep  2s
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${35} 
    ${2030_def_ctl}=       Set Variable     ${400}
    ${2030_modified_schdl_ctrl_val}=     Set Variable      ${5000}
    ${2030_control_val}=    get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    DERControlBase_opModFixedW
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${0.1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_1}         
   
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}     ${ctrl_duration}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       105: ${2030_def_ctl}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${2030_def_ctl}      100: 1
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlstarttime}
 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${1}  #ctrl received 
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]       105: ${2030_control_val}      100: 1      100: 0
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       105: ${2030_control_val}      100: 1  
  #null value in control base
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${2030_def_ctl}      100: 1  

    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]
  #activating the scheduled control by adding a nonzero value to control base
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModFixedW      ${2030_modified_schdl_ctrl_val}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    
    ${2030_modified_schdl_ctrl_val}=    Evaluate    int(${2030_modified_schdl_ctrl_val}*${0.1})
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[3]       105: ${2030_modified_schdl_ctrl_val}      100: 1      100: 0
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]       105: ${2030_modified_schdl_ctrl_val}      100: 1  
 #on ctrl end
    Wait Until Keyword Succeeds   37x   1s  wait until time reaches    ${cumulative_endtime}
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base  
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]       105: ${2030_def_ctl}     100: 1 
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end
   

Ieee2030-ST-ActivePowerSet-OpmodTargetW-ScheduleCtrl-AddModify-DefaultCtrlAbsent
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all             
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_opmodtargetw}    Node_1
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
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${0.1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}    
    
    Sleep  2s
    #verifying adding of a control
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${25}     ${ctrl_duration}    
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_1}      ${1}  #ctrl received 
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    105: ${2030_control_val}    100: 1    100: 0
    
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
    Verify the No Of Points populated in modbus        ${samplejson}      ${3}

    ${value_list_from_modbus}=      Process JSON Data     ${samplejson}  
    ${expected_value_list}=    Create List    105: ${2030_control_val}    100: 1    100: 0
    Should Be Equal         ${value_list_from_modbus}       ${expected_value_list}


   # verifying modifying control value
    ${modified_ctrl_value}=     Set Variable    7000
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${modified_ctrl_value}
    ${modified_ctrl_value}=     Evaluate    int(${modified_ctrl_value}*${0.1})
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]    105: ${modified_ctrl_value}    100: 1    100: 0

    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

   #ctrl starts
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       105: ${modified_ctrl_value}      100: 1      
    Wait Until Keyword Succeeds   ${ctrl_duration}x   1s  wait until time reaches    ${cumulative_endtime}
  #on ctrl end
    Sleep   1s
    Log    Schedule Control Ended
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       100: 0
    #111 is expected ctrl value at control base  
    Check for value in ActivePowerSet Registers       100: 0    #disable will be there in case of default not present and running schedule got ended
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end
    
   #  ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1     #this wait is for the removal of control by 2030
   #  Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   #  Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
   #  Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]

Ieee2030-ST-ActivePowerSet-OpmodTargetW-ScheduleCtrl-NegativeValue
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all             
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_opmodtargetw}    Node_1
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

    Sleep  2s
    #verifying adding of a control
    Schedule controls in server db file for start time in epoc and duration     ${db_srv_ScheduleControl_OpModTargetW_Negative}    ${currtime}    ${60}     ${ctrl_duration}    
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}

    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0] 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]       105: ${2030_control_val}    100: 1    100: 0

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
  

Ieee2030-ST-ActivePowerSet-OpmodTargetW-DefaultCtrl-AddModify-Null-NoScheduleCtrlPresent
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_APSet_opmodtargetw}    Node_1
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
            Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${i+1}
            Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
        END
        Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${i+1}
        Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${i+1}
        Check for value in Modbus Registers for schedule Transfer    ${default_list}[${i}]    105: ${expected_ctrl_val}
        Check for value in Modbus Registers for schedule Transfer    ${active_list}[${i}]    105: ${expected_ctrl_val}    100: 1
    END

    #null value in control base
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_value      ${EMPTY}
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_def_ctrl}      opModTargetW_multiplier      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${3}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[2]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    100: 0

Ieee2030-ST-ActivePowerSet-OpmodTargetW-DefaultCtrl-NegativeValue
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw_negative}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_APSet_opmodtargetw}    Node_1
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

    ${expected_ctrl_val}=       Set Variable     ${-400}
    Wait Until Keyword Succeeds    12x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       105: ${expected_ctrl_val}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${expected_ctrl_val}    100: 1
  
Ieee2030-ST-ActivePowerSet-OpmodTargetW-DefaultCtrl-ScheduleCtrl
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all                       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_APSet_opmodtargetw}    Node_1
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
    Wait Until Keyword Succeeds    15x    1s    Length should be      ${default_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    105: ${def_opmodtargetw}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    105: ${def_opmodtargetw}    100: 1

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
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    105: ${scheduled_opmodtargetw}    100: 1    100: 0
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_1}      ${1}  #ctrl recvd
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}

    Wait Until Keyword Succeeds   24x   1s  wait until time reaches    ${controlstarttime}
 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       105: ${scheduled_opmodtargetw}      100: 1         
    Wait Until Keyword Succeeds   22x   1s  wait until time reaches    ${cumulative_endtime}
 #on ctrl end
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base  
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${def_opmodtargetw}     100: 1 
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end


Ieee2030-ST-ActivePowerSet-OpmodTargetW-ScheduleCtrlOnActive-Canceled
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all                       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_APSet_opmodtargetw}    Node_1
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

     Sleep   1s
    ${ctrl_duration}=   Set Variable          ${40}
    ${def_opmodtargetw}=        Set Variable     ${400}
    ${scheduled_opmodtargetw}=        Set Variable     ${111}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
    ${currtime}=    get current time from server
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}    

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${def_opmodtargetw}     100: 1 
    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${15}     ${ctrl_duration}    
    Wait Until Keyword Succeeds   19x   1s  wait until time reaches    ${controlstarttime}
    Sleep   1s
 #schdl ctrl start
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    #for checking  ctrl received:1
    Check for the schedule control status      ${controll_res}      ${1}
    #ctrl started:2
    Check for the schedule control status      ${controll_res}     ${2}  

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       105: ${scheduled_opmodtargetw}     100: 1
  
    Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Sleep    2s
 
 #check schdl ctrl cancled
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${def_opmodtargetw}     100: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    #canceled:6
    Check for the schedule control status      ${controll_res}      ${6}
 
 #checking negative scenario by editing a control base of canceled control
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      8000
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${def_opmodtargetw}     100: 1
    Set Suite Variable      ${ActivePowerSet-OpmodTargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}        ${TRUE}

Ieee2030-ST-ActivePowerSet-OpmodTargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all                       
    Log   ${ActivePowerSet-OpmodTargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}
    Run Keyword If   '${ActivePowerSet-OpmodTargetW-ScheduleCtrl-ChangeControlBaseValue-AfterCancelled-Status}' != '${TRUE}'    Fail     Test Failed Due to Failiure in Ieee2030-ST-ActivePowerSet-OpmodTargetW-ScheduleCtrlOnActive-Canceled

Ieee2030-ST-ActivePowerSet-OpmodTargetW-CanceledScheduleCtrlWithFutureTimeAsStartTime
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

    ${ctrl_duration}=   Set Variable          ${40}
    ${def_opmodtargetw}=        Set Variable     ${400}
    ${scheduled_opmodtargetw}=        Set Variable     ${111}
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
    ${currtime}=    get current time from server
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}
    
    Sleep   2s
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${50}     ${ctrl_duration}    
    Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    2
    
    Set 2030.5 ip and modbus ip in configuration file    ${config_APSet_opmodtargetw}    Node_1
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Wait Until Keyword Succeeds    12x    1s    Length should be      ${default_list}     ${1} 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1} 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       105: ${def_opmodtargetw}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${def_opmodtargetw}     100: 1 

 #check schdl ctrl cancled
 
    Length should be      ${Schedule_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]   
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${6}   #canceled:6

Ieee2030-ST-ActivePowerSet-OpmodTargetW-ScheduleCtrlStartBeforeGpcStart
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
    Set 2030.5 ip and modbus ip in configuration file    ${config_APSet_opmodtargetw}    Node_1
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Sleep     1s

 #check for active set reg on active
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1 
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${1}  #ctrl recvd
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_res}[0][1]
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started

 #check scheduled set reg
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${1}
    ${samplejson_sch}=    get model json from Modbus-scheduleTransfer simulator    0
    #Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    ${control_body}=    Get From Dictionary    ${samplejson_sch}    ControlBody
    ${min_final_offset}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 5         #because modbus thread takes 5 seconds to start
    ${max_final_offset}=     Evaluate    ${cumulative_endtime}-${ctrl_rcv_time}- 4
    ${timeoffset_list_from_ctrlBody}=     Create List    ${control_body[0]['TimeOffset']}      ${control_body[1]['TimeOffset']}       ${control_body[2]['TimeOffset']}
    ${expected_timeoffset_list1}=     Create List    ${0}      ${0}       ${min_final_offset}
    ${expected_timeoffset_list2}=     Create List    ${0}      ${0}       ${max_final_offset}
   #  Should Be Equal    ${timeoffset_list_from_ctrlBody}     ${expected_timeoffset_list}
    Should Be True    ${timeoffset_list_from_ctrlBody} in [${expected_timeoffset_list1}, ${expected_timeoffset_list2}]
    Verify the stop time populated in modbus      ${samplejson_sch}       ${cumulative_endtime}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodtargetw}     100: 1     100: 0 

 #check for default set reg 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       105: ${def_opmodtargetw}

 #wait for control end
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${cumulative_endtime}

 #control end check active set 
    Sleep   1s
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       105: ${def_opmodtargetw}     100: 1
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${3}  #ctrl ended status =3

Ieee2030-ST-ActivePowerSet-OpmodTargetW-ScheduledCtrl-OnActive-NonZeroValue-AfterNullValue
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all                       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_APSet_opmodtargetw}    Node_1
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
    ${2030_control_val}=    Evaluate    int(${2030_control_val}*${0.1})
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}         
    
    Sleep   2s
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${20}     ${ctrl_duration}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       105: ${2030_def_ctl}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${2030_def_ctl}      100: 1 
    Wait Until Keyword Succeeds   24x   1s  wait until time reaches    ${controlstarttime}
 #on ctl start
    Log    Schedule Control Started
    Sleep   1s
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${1}  #ctrl received 
    Check for the schedule control status      ${controll_res}      ${2}  #ctrl started 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]       105: ${2030_control_val}      100: 1      100: 0
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       105: ${2030_control_val}      100: 1  
  #null value in control base
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${EMPTY}
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_multiplier      ${EMPTY}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${2030_def_ctl}      100: 1  

    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]
  #activating the scheduled control by adding a nonzero value to control base
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_value      ${2030_modified_schdl_ctrl_val}
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_1}      opModTargetW_multiplier      0
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    
    ${2030_modified_schdl_ctrl_val}=    Evaluate    int(${2030_modified_schdl_ctrl_val}*${0.1})
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[3]       105: ${2030_modified_schdl_ctrl_val}      100: 1      100: 0
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]       105: ${2030_modified_schdl_ctrl_val}      100: 1  
   
 #on ctrl end
    Wait Until Keyword Succeeds   37x   1s  wait until time reaches    ${cumulative_endtime}
    Sleep   1s
    Log    Schedule Control Ended
    #111 is expected ctrl value at control base  
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]       105: ${2030_def_ctl}     100: 1 
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}     ${3}    #control end



#-------------------------------------Offline Behaviour Scenarios-------------------------------------
#review def ctrl resp
#--------------------------------------------FixedWSet-------------------------------------------------
Ieee2030-ST-OfflineBehvr-DcapBased-APSet-FixedW-FDEna-WithDefCtrl  
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. (setup same as Ieee2030-ST-ActivePowerSet-OpmodFixedW-ScheduleCtrlStartBeforeGpcStart)
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw_dcap10}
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

   ${ctrl_duration}=   Set Variable          ${300}
   ${def_opmodfixedw}=        Set Variable     ${400}
   ${scheduled_opmodfixedw}=        Set Variable     ${111}
   ${defctlmrid}=       get Tag Value In Config    ${db_srv_DefaultCtrl_opmmodfixedw_dcap10}    mRID
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodfixedw_FD_True_Dcap}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodfixedw}     100: 1     100: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       105: ${def_opmodfixedw}

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       105: ${def_opmodfixedw}     100: 1 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started again
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       105: ${scheduled_opmodfixedw}     100: 1     100: 0

Ieee2030-ST-OfflineBehvr-TimeBased-APSet-FixedW-FDEna-WithDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. (setup same as Ieee2030-ST-ActivePowerSet-OpmodFixedW-ScheduleCtrlStartBeforeGpcStart)
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw}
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

   ${ctrl_duration}=   Set Variable          ${300}
   ${def_opmodfixedw}=        Set Variable     ${400}
   ${scheduled_opmodfixedw}=        Set Variable     ${111}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodfixedw_FD_True_Time}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodfixedw}     100: 1     100: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       105: ${def_opmodfixedw}

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       105: ${def_opmodfixedw}     100: 1 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started again
   # Check for the schedule control status      ${controll_res}      ${2}  #ctrl started again
   # #check def ctrl status 
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}

Ieee2030-ST-OfflineBehvr-DcapBased-APSet-FixedW-FDEna-NoDefCtrl  
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all         
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. Preconfigured default is write as per expectation
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1_dcap10}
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
   ${ctrl_duration}=   Set Variable          ${300}
   ${scheduled_opmodfixedw}=        Set Variable     ${111}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodfixedw_FD_True_Dcap}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodfixedw}     100: 1     100: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    #empty ctrllist

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]      100: 0       #disable control list  
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started again
   # Check for the schedule control status      ${controll_res}      ${2}  #ctrl started again
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       105: ${scheduled_opmodfixedw}     100: 1     100: 0

Ieee2030-ST-OfflineBehvr-TimeBased-APSet-FixedW-FDEna-NoDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all      
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. (setup same as Ieee2030-ST-ActivePowerSet-OpmodFixedW-ScheduleCtrlStartBeforeGpcStart)
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1}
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

   ${ctrl_duration}=   Set Variable          ${300}
   ${scheduled_opmodfixedw}=        Set Variable     ${111}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodfixedw_FD_True_Time}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodfixedw}     100: 1     100: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    # check empty list

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]      100: 0       #disable control list 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started again
   # Check for the schedule control status      ${controll_res}      ${2}  #ctrl started again
   # #check def ctrl status 
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       105: ${scheduled_opmodfixedw}     100: 1     100: 0

Ieee2030-ST-OfflineBehvr-DcapBased-APSet-FixedW-FDDisable-WithDefCtrl  
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all  
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. (setup same as Ieee2030-ST-ActivePowerSet-OpmodFixedW-ScheduleCtrlStartBeforeGpcStart)
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw_dcap10}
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

   ${ctrl_duration}=   Set Variable          ${300}
   ${def_opmodfixedw}=        Set Variable     ${400}
   ${scheduled_opmodfixedw}=        Set Variable     ${111}
   ${defctlmrid}=       get Tag Value In Config    ${db_srv_DefaultCtrl_opmmodfixedw_dcap10}    mRID
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodfixedw_FD_False_Dcap}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       105: ${def_opmodfixedw}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodfixedw}     100: 1     100: 0

   #make server offline
   stop portForwarder
   sleep     ${offlineTimeout}
   #check for active set reg on active with the def ctrl
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   sleep     ${onlineRecoveryOffset}
   Length Should be     ${active_list}      1   #verify active_list list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${2}     ${1}  # check ctrl started again is not send
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodfixedw}     100: 1     100: 0
   Length Should be     ${Schedule_list}      1   #verify schedule list is not changed

Ieee2030-ST-OfflineBehvr-TimeBased-APSet-FixedW-FDDisable-WithDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all        
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. (setup same as Ieee2030-ST-ActivePowerSet-OpmodFixedW-ScheduleCtrlStartBeforeGpcStart)
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodfixedw}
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

   ${ctrl_duration}=   Set Variable          ${300}
   ${def_opmodfixedw}=        Set Variable     ${400}
   ${scheduled_opmodfixedw}=        Set Variable     ${111}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodfixedw_FD_False_Time}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       105: ${def_opmodfixedw}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodfixedw}     100: 1     100: 0

   #make server offline
   stop portForwarder
   sleep     ${offlineTimeout}
   #check for active set reg on active with the def ctrl
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   sleep     ${onlineRecoveryOffset}
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${2}     ${1}  # check ctrl started again is not send
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodfixedw}     100: 1     100: 0
   Length Should be     ${Schedule_list}      1   #verify schedule list is not changed

Ieee2030-ST-OfflineBehvr-DcapBased-APSet-FixedW-FDDisable-NoDefCtrl  
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all         
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. Preconfigured default is write as per expectation
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1_dcap10}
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
   ${ctrl_duration}=   Set Variable          ${300}
   ${scheduled_opmodfixedw}=        Set Variable     ${111}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodfixedw_FD_False_Dcap}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodfixedw}     100: 1     100: 0

   #make server offline
   stop portForwarder
   sleep     ${offlineTimeout}
   #check for active set reg on active with the def ctrl
   Length Should be     ${active_list}      1   #verify schedule list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   sleep     ${onlineRecoveryOffset}
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${2}     ${1}  # check ctrl started again is not send
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodfixedw}     100: 1     100: 0
   Length Should be     ${Schedule_list}      1   #verify schedule list is not changed

Ieee2030-ST-OfflineBehvr-TimeBased-APSet-FixedW-FDDisable-NoDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. (setup same as Ieee2030-ST-ActivePowerSet-OpmodFixedW-ScheduleCtrlStartBeforeGpcStart)
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1}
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

   ${ctrl_duration}=   Set Variable          ${300}
   ${scheduled_opmodfixedw}=        Set Variable     ${111}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodfixedw_FD_False_Time}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Should not be empty     ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodfixedw}     100: 1     100: 0

   #make server offline
   stop portForwarder
   sleep     ${offlineTimeout}
   #check for active set reg on active with the def ctrl
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   sleep     ${onlineRecoveryOffset}
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodfixedw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${2}     ${1}  # check ctrl started again is not send
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodfixedw}     100: 1     100: 0
   Length Should be     ${Schedule_list}      1   #verify schedule list is not changed
   
#--------------------------------------------End Of FixedWSet-------------------------------------------------
#--------------------------------------------TargetWSet-------------------------------------------------------
Ieee2030-ST-OfflineBehvr-DcapBased-APSet-TargetW-FDEna-WithDefCtrl  
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. (setup same as Ieee2030-ST-ActivePowerSet-OpmodTargetW-ScheduleCtrlStartBeforeGpcStart)
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw_dcap10}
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

   ${ctrl_duration}=   Set Variable          ${300}
   ${def_opmodtargetw}=        Set Variable     ${400}
   ${scheduled_opmodtargetw}=        Set Variable     ${111}
   ${defctlmrid}=       get Tag Value In Config    ${db_srv_DefaultCtrl_opmmodtargetw_dcap10}    mRID
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodtargetw_FD_True_Dcap}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodtargetw}     100: 1     100: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       105: ${def_opmodtargetw}

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       105: ${def_opmodtargetw}     100: 1 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started again
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       105: ${scheduled_opmodtargetw}     100: 1     100: 0

Ieee2030-ST-OfflineBehvr-TimeBased-APSet-TargetW-FDEna-WithDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all       
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. (setup same as Ieee2030-ST-ActivePowerSet-OpmodTargetW-ScheduleCtrlStartBeforeGpcStart)
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw}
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

   ${ctrl_duration}=   Set Variable          ${300}
   ${def_opmodtargetw}=        Set Variable     ${400}
   ${scheduled_opmodtargetw}=        Set Variable     ${111}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodtargetw_FD_True_Time}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodtargetw}     100: 1     100: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       105: ${def_opmodtargetw}

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]       105: ${def_opmodtargetw}     100: 1 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started again
   # Check for the schedule control status      ${controll_res}      ${2}  #ctrl started again
   # #check def ctrl status 
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       105: ${scheduled_opmodtargetw}     100: 1     100: 0

Ieee2030-ST-OfflineBehvr-DcapBased-APSet-TargetW-FDEna-NoDefCtrl  
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all        
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. Preconfigured default is write as per expectation
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1_dcap10}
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
   ${ctrl_duration}=   Set Variable          ${300}
   ${scheduled_opmodtargetw}=        Set Variable     ${111}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodtargetw_FD_True_Dcap}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodtargetw}     100: 1     100: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    #empty ctrllist

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]      100: 0       #disable control list  
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started again
   # Check for the schedule control status      ${controll_res}      ${2}  #ctrl started again
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       105: ${scheduled_opmodtargetw}     100: 1     100: 0

Ieee2030-ST-OfflineBehvr-TimeBased-APSet-TargetW-FDEna-NoDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all            
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. (setup same as Ieee2030-ST-ActivePowerSet-OpmodTargetW-ScheduleCtrlStartBeforeGpcStart)
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1}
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

   ${ctrl_duration}=   Set Variable          ${300}
   ${scheduled_opmodtargetw}=        Set Variable     ${111}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodtargetw_FD_True_Time}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodtargetw}     100: 1     100: 0
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    # check empty list

   #make server offline
   stop portForwarder
   #check for active set reg on active with the def ctrl
   Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]      100: 0       #disable control list 
   Check for value in Modbus Registers for schedule Transfer      ${Schedule_list}[1]    #emptyctrl list 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${6}  #ctrl canceled status =6 queued when offline
   check for the response status count       ${controll_res}      ${2}     ${2}  #ctrl started again
   # Check for the schedule control status      ${controll_res}      ${2}  #ctrl started again
   # #check def ctrl status 
   Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]       105: ${scheduled_opmodtargetw}     100: 1     100: 0

Ieee2030-ST-OfflineBehvr-DcapBased-APSet-TargetW-FDDisable-WithDefCtrl  
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all        
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. (setup same as Ieee2030-ST-ActivePowerSet-OpmodTargetW-ScheduleCtrlStartBeforeGpcStart)
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw_dcap10}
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

   ${ctrl_duration}=   Set Variable          ${300}
   ${def_opmodtargetw}=        Set Variable     ${400}
   ${scheduled_opmodtargetw}=        Set Variable     ${111}
   ${defctlmrid}=       get Tag Value In Config    ${db_srv_DefaultCtrl_opmmodtargetw_dcap10}    mRID
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodtargetw_FD_False_Dcap}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Should not be empty     ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       105: ${def_opmodtargetw}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodtargetw}     100: 1     100: 0

   #make server offline
   stop portForwarder
   sleep     ${offlineTimeout}
   #check for active set reg on active with the def ctrl
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   sleep     ${onlineRecoveryOffset}
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${2}     ${1}  # check ctrl started again is not send
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodtargetw}     100: 1     100: 0
   Length Should be     ${Schedule_list}      1   #verify schedule list is not changed

Ieee2030-ST-OfflineBehvr-TimeBased-APSet-TargetW-FDDisable-WithDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all              
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. (setup same as Ieee2030-ST-ActivePowerSet-OpmodTargetW-ScheduleCtrlStartBeforeGpcStart)
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw}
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

   ${ctrl_duration}=   Set Variable          ${300}
   ${def_opmodtargetw}=        Set Variable     ${400}
   ${scheduled_opmodtargetw}=        Set Variable     ${111}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodtargetw_FD_False_Time}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Should not be empty     ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]       105: ${def_opmodtargetw}
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodtargetw}     100: 1     100: 0

   #make server offline
   stop portForwarder
   sleep     ${offlineTimeout}
   #check for active set reg on active with the def ctrl
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   sleep     ${onlineRecoveryOffset}
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${2}     ${1}  # check ctrl started again is not send
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodtargetw}     100: 1     100: 0
   Length Should be     ${Schedule_list}      1   #verify schedule list is not changed

Ieee2030-ST-OfflineBehvr-DcapBased-APSet-TargetW-FDDisable-NoDefCtrl  
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all               
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. Preconfigured default is write as per expectation
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1_dcap10}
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
   ${ctrl_duration}=   Set Variable          ${300}
   ${scheduled_opmodtargetw}=        Set Variable     ${111}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodtargetw_FD_False_Dcap}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Should not be empty     ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodtargetw}     100: 1     100: 0

   #make server offline
   stop portForwarder
   sleep     ${offlineTimeout}
   #check for active set reg on active with the def ctrl
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   sleep     ${onlineRecoveryOffset}
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${2}     ${1}  # check ctrl started again is not send
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodtargetw}     100: 1     100: 0
   Length Should be     ${Schedule_list}      1   #verify schedule list is not changed

Ieee2030-ST-OfflineBehvr-TimeBased-APSet-TargetW-FDDisable-NoDefCtrl
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all             
   [Documentation]    This test case is to verify the offline behaviour of the schedule transfer when 200 server offline. (setup same as Ieee2030-ST-ActivePowerSet-OpmodTargetW-ScheduleCtrlStartBeforeGpcStart)
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControl_1}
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

   ${ctrl_duration}=   Set Variable          ${300}
   ${scheduled_opmodtargetw}=        Set Variable     ${111}
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
   ${currtime}=    get current time from server
   ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModTargetW_1}    
   #setup contd.
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${0}     ${ctrl_duration}    
   ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
   Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_ApSet_opmodtargetw_FD_False_Time}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Sleep     1s

   #check for active set reg on active
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   Check for the schedule control status      ${controll_res}      ${2}  #ctrl started
   Wait Until Keyword Succeeds    3x    1s    Length should be      ${Schedule_list}     ${1}
   Should not be empty     ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodtargetw}     100: 1     100: 0

   #make server offline
   stop portForwarder
   sleep     ${offlineTimeout}
   #check for active set reg on active with the def ctrl
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1 

   #make server online
   Sleep    3s
   start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    
   sleep     ${onlineRecoveryOffset}
   Length Should be     ${active_list}      1   #verify active list is not changed
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]       105: ${scheduled_opmodtargetw}     100: 1  
   ${controll_res}=    get response and response time from mrid    ${mrid_1}
   check for the response status count       ${controll_res}      ${2}     ${1}  # check ctrl started again is not send
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]       105: ${scheduled_opmodtargetw}     100: 1     100: 0
   Length Should be     ${Schedule_list}      1   #verify schedule list is not changed

#--------------------------------------------End Of TargetWSet-------------------------------------------------------
#--------------------------------------------End OF Offline Behaviour Scenarios-------------------------------------------------------

Ieee2030.5-ScheduleTransfer-OfflineDetection-Time-dcapAndTimeOverlaps
   [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all
   [Documentation]    To verify whether subsequent gets for time resource happens according to the pollrate after the dcap and time gets polled at the same time.
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
   ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
   ...    AND    subscribe to mqtt topics
   ...    AND    delete communication logs
   ...    AND    start 2030.5 server    blank=${1}
   ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodtargetw_dcap20}
   ...    AND    start Modbus-scheduleTransfer simulator 
   ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 

   [Teardown]    Run Keywords    fetch log and check Leak 
   ...    AND    MQTTLibrary.Disconnect
   ...    AND    stop 2030.5 server
   ...    AND    stop Modbus-scheduleTransfer simulator
   ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
   ...    AND    Apply configuration
   ...    AND    post teardown actions
   ...    AND    Close all connections
   Set 2030.5 ip and modbus ip in configuration file    ${config_ApSet_opmodtargetw_FD_False_Time}    Node_1
   Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
   Apply configuration
   Start_Traff_Monitor    ${1}    ${2}
   Get old process id      sgl.hex   
   Sleep     20s     # at 20th second, the overlap of dcap and time will happen
   Wait Until Keyword Succeeds    13x    1s    resource count should be    /tm     ${4}
   ${current_pid}=    Wait until keyword succeeds    3x    2s    Get process pid    sgl.hex
   Should Be equal     ${old_pid}    ${current_pid}

