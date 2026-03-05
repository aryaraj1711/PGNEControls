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
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto    secure=${0}
...    AND    Transfer Modbus-scheduleTransfer simulator file to external device
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running

Suite Teardown    Run Keywords     Close all connections


*** Variables ***

${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}

#sct configuration
${config_AplSet_opmodtargetw_FDFalse}                            ${scheduleTransferFilesDir}/config_modbs_2030Agg_ActivepowerSet_OpModTargetW_FDEna.xml
${config_AplSet_opmodmaxlimwInject_targetW}                      ${scheduleTransferFilesDir}/config_modbs_2030Agg_Activepowerlimit_OpModMaxLimWInjectTargetW.xml
${config_AplSet_opmodmaxlimwAbsorb_targetW}                      ${scheduleTransferFilesDir}/config_modbs_2030Agg_Activepowerlimit_OpModMaxLimWAbsorbTargetW.xml
${config_AplSet_opmodmaxlimwAbsorb_Inject}                       ${scheduleTransferFilesDir}/config_modbs_2030Agg_Activepowerlimit_OpModMaxLimWInjectAbsorb.xml

${config_blank}                                                  ${scheduleTransferFilesDir}/config_blank.xml

#serverconfig    
${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control2_OpModMaxLimWAbsorb.xml    #value:2000

${db_srv_ScheduleControl_OpModMaxLimWInject_1}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_OpModMaxLimWInject_1.xml    #value:2000
${db_srv_ScheduleControl_OpModMaxLimWInject_2}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control2_OpModMaxLimWInject.xml    #value:3000
${db_srv_ScheduleControl_OpModMaxLimWInject_3}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control3_OpModMaxLimWInject.xml    #value:2000

${db_srv_ScheduleControl_OpModTargetW_1}                           ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_OpModTargetW_1.xml      #value:3000
${db_srv_ScheduleControl_OpModTargetW_2}                           ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control2_OpModTargetW.xml      #value:-3000
${db_srv_ScheduleControl_OpModTargetW_3}                           ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control3_OpModTargetW.xml      #value:0
${db_srv_ScheduleControl_OpModTargetW_4}                           ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control4_OpModTargetW.xml      #value:6000
${db_srv_ScheduleControl_OpModTargetW_5}                           ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control5_OpModTargetW.xml      #value:-6000

#defaultconfig
${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}                                ${scheduleTransferDbDir}/serverConfig_directClient_Default_OpmodmaxlimWAbsorb_1.xml    #value:1000
${db_srv_DefaultCtrl_opmmodmaxlimwinject}                                ${scheduleTransferDbDir}/serverConfig_directClient_Default_OpmodmaxlimWInject.xml      #value:1000
${db_srv_DefaultCtrl_opmmodmaxlimwabsorbinject}                          ${scheduleTransferDbDir}/serverConfig_directClient_Default_OpmodmaxlimWAbsorbInject_tm.xml

${onlineRecoveryOffset}             ${20}      #(10 seconds for retry)
${offline_DetectionOffset}             ${17}      #(10 seconds for retry)#Time for client goes offline after server goes ofline ,: timepollrate-8+offlinetimeout-5+someoffset=17 seconds

*** Keywords ***
Set Modbus ip in configuration file
    [Arguments]    ${configfilelocation}    ${Modbus_Displayname}=Node_2
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${Modbus_simulator_ip}    Type    IP    Node    DisplayName     ${Modbus_Displayname}
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Verify Modbus Register Value
    [Arguments]    ${rollover}    ${interval}
    ${register_value}=    Read modbus register value and convert to int    ${9001}   ${1}
    ${expected_value}=    Convert To Integer    0
    ${rollover}=    Convert To Integer    ${rollover}
    FOR    ${index}    IN RANGE    ${rollover}
        Should Be Equal    ${register_value}    ${expected_value}
        Sleep    ${interval}
        ${register_value}=    Read modbus register value and convert to int      ${9001}   ${1}
        ${expected_value}=    Evaluate    ${expected_value} + 1
    END
    Should Be Equal    ${register_value}    ${rollover}
    Sleep    ${interval}
    ${register_value}=    Read modbus register value and convert to int      ${9001}   ${1}
    Should Be Equal    ${register_value}    ${0}
    Sleep    ${interval}
    ${register_value}=    Read modbus register value and convert to int      ${9001}   ${1}
    Should Be Equal    ${register_value}    ${1}

subscribe to mqtt topics
    ${Schedule_list}=    MQTTLibrary.Subscribe    topic=/1/v1/models/29346/instances/0  qos=${0}  timeout=${0}    limit=${1}
    ${default_list}=    MQTTLibrary.Subscribe     topic=/1/v1/models/29346/instances/1  qos=${0}  timeout=${0}    limit=${1}
    ${active_list}=    MQTTLibrary.Subscribe      topic=/1/v1/models/29346/instances/2  qos=${0}  timeout=${0}    limit=${1}
    set test variable      ${Schedule_list}
    set test variable      ${default_list}
    set test variable      ${active_list}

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

unsubscribe to mqtt topics and disconnect
    [Arguments]    ${registerId}    ${count}
    FOR    ${i}    IN RANGE    0    ${count}
        MQTTLibrary.Unsubscribe    topic=/1/v1/models/${registerId}/instances/${i}
    END
    MQTTLibrary.Disconnect

Check for schedule control response
    [Arguments]    ${mrid_1}    ${status}     
    ${controll_1}=    Get Response and Response Time From MRID    ${mrid_1}
    Check for any of the schedule control status    ${controll_1}    ${status}

Verify Initial List Count In Modbus
    [Arguments]    @{lists}
    [Documentation]    Verifies that each list has length 1, retrying for up to 6 seconds
    FOR    ${list}    IN    @{lists}
        Wait Until Keyword Succeeds    6x    1s    Length should be    ${list}    ${1}
    END

****Test Cases****
PG&E-ST_2030_Modbus-CtrlExecutionTest16
    [Documentation]    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplSet_opmodtargetw_FDFalse}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    unsubscribe to mqtt topics and disconnect    ${29346}    ${3}    
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    Verify Initial List Count In Modbus    ${active_list}    ${Schedule_list}    ${default_list}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]

    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorbinject}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
    ${ctrl1_duration}=       Set Variable            ${15}
    ${ctrl2_duration}=       Set Variable            ${15}
    ${start_offset}=       Set Variable            ${15}

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})

    Sleep    2s

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset} * 2 +${ctrl1_duration}        #45 seconds
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl2_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_2}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${1}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${1} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    105: ${3000}    100: 1    100: 0    105: ${-3000}    100: 1    100: 0
    
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}            #received
    Check for schedule control response     ${mrid_2}     ${1}            #received
    
    #check if control1 started
    Wait Until Keyword Succeeds   18x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    105: ${3000}    100: 1 
    Check for schedule control response     ${mrid_1}     ${2}          #started
    #check if control1 ended
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlEndTime_1}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    #check if active register is disabled
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    100: 0
    #check if control2 started
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStartTime_2}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    105: ${-3000}    100: 1 
    Check for schedule control response     ${mrid_2}     ${2}          #started
    #check if control2 ended
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlEndTime_2} 
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}   
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    #check if active register is disabled
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    100: 0
    
PG&E-ST_2030_Modbus-CtrlExecutionTest17
    [Documentation]    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplSet_opmodtargetw_FDFalse}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    unsubscribe to mqtt topics and disconnect    ${29346}    ${3}
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    Verify Initial List Count In Modbus    ${active_list}    ${Schedule_list}    ${default_list}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]

    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorbinject}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
    ${ctrl1_duration}=       Set Variable            ${15}
    ${ctrl2_duration}=       Set Variable            ${15}
    ${start_offset}=       Set Variable            ${15}

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_4}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset} * 2 +${ctrl1_duration}        #45 seconds
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_5}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl2_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_4}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_5}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${1}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${1} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    105: ${6000}    100: 1    100: 0    105: ${-6000}    100: 1    100: 0
    
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}            #received
    Check for schedule control response     ${mrid_2}     ${1}            #received
    
    #check if control1 started
    Wait Until Keyword Succeeds   10x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    105: ${6000}    100: 1 
    Check for schedule control response     ${mrid_1}     ${2}          #started
    #check if control1 ended
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlEndTime_1}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    #check if active register is disabled
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    100: 0
    #check if control2 started
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStartTime_2}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    105: ${-6000}    100: 1 
    Check for schedule control response     ${mrid_2}     ${2}          #started
    #check if control2 ended
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlEndTime_2}    
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    #check if active register is disabled
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    100: 0

PG&E-ST_2030_Modbus-CtrlExecutionTest18
    [Documentation]    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to multiple mqtt topics
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplSet_opmodmaxlimwAbsorb_targetW}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    unsubscribe to mqtt topics and disconnect    ${29346}    ${6}
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    Verify Initial List Count In Modbus    ${active_list_1}    ${Schedule_list_1}    ${default_list_1}    ${active_list_2}    ${Schedule_list_2}    ${default_list_2}

    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${ctrl1_duration}=       Set Variable            ${15}
    ${ctrl2_duration}=       Set Variable            ${15}
    ${start_offset}=       Set Variable            ${15}
    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl1_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl2_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list_1}     ${1}    #targetw
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list_1}     ${2}  
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list_1}     ${1} 
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list_2}     ${2}    #absorbw
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list_2}     ${2}  
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list_2}     ${2}     #default
    
    #check if default control write is present
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[1]    96: ${1000}    90: 1
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_2}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_2}[1]    96: ${2000}    90: 1    90: 0
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_1}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_1}[1]    105: ${3000}    100: 1    100: 0    
    
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}            #received
    Check for schedule control response     ${mrid_2}     ${1}            #received
    
    #check if controls started
    Wait Until Keyword Succeeds   10x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_1}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[1]    105: ${3000}    100: 1 
    Check for schedule control response     ${mrid_1}     ${2}          #started      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_2}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[2]    96: ${2000}    90: 1 
    Check for schedule control response     ${mrid_2}     ${2}          #started
    #check if controls ended
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlEndTime_1} 
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_1}     ${3}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_2}     ${4} 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    #check if defcontrol started
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[3]    96: ${1000}    90: 1

PG&E-ST_2030_Modbus-CtrlExecutionTest19
    [Documentation]    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to multiple mqtt topics
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplSet_opmodmaxlimwInject_targetW}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    unsubscribe to mqtt topics and disconnect    ${29346}    ${6}
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    Verify Initial List Count In Modbus    ${active_list_1}    ${Schedule_list_1}    ${default_list_1}    ${active_list_2}    ${Schedule_list_2}    ${default_list_2}

    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwinject}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
    ${ctrl1_duration}=       Set Variable            ${15}
    ${ctrl2_duration}=       Set Variable            ${15}
    ${start_offset}=       Set Variable            ${15}

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl1_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl2_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_2}    mRID
    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list_1}     ${1}    #targetw
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list_1}     ${2}  
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list_1}     ${1} 
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list_2}     ${2}    #injectw
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list_2}     ${2}  
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list_2}     ${2}     #default
    
    #check if default control write is present
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[1]    97: ${1000}    90: 1
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_2}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_2}[1]    97: ${2000}    90: 1    90: 0
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_1}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_1}[1]    105: ${-3000}    100: 1    100: 0    
    
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}            #received
    Check for schedule control response     ${mrid_2}     ${1}            #received
    
    #check if controls started
    Wait Until Keyword Succeeds   10x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_1}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[1]    105: ${-3000}    100: 1 
    Check for schedule control response     ${mrid_1}     ${2}          #started      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_2}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[2]    97: ${2000}    90: 1 
    Check for schedule control response     ${mrid_2}     ${2}          #started
    #check if controls ended
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlEndTime_1} 
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_1}     ${3}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_2}     ${4} 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    #check if defcontrol started
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[3]    97: ${1000}    90: 1

PG&E-ST_2030_Modbus-CtrlExecutionTest20
    [Documentation]    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplSet_opmodtargetw_FDFalse}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}    
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    unsubscribe to mqtt topics and disconnect    ${29346}    ${3}
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    Verify Initial List Count In Modbus    ${active_list}    ${Schedule_list}    ${default_list}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]

    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorbinject}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
    ${ctrl1_duration}=       Set Variable            ${15}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${start_offset}=       Set Variable            ${15}

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset} +${ctrl1_duration}        #25 seconds
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_3}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl2_duration}
    ${start_offset}=   Evaluate   ${start_offset} +${ctrl2_duration}        #35 seconds
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_2}    ${currtime}    ${start_offset}     ${ctrl3_duration}
    Set local Variable    ${controlStartTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStartTime_3}+${ctrl3_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_3}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_2}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list}     ${1}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${1} 
    
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    105: ${3000}    100: 1    105: ${0}    105: ${-3000}    100: 0        
    
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}            #received
    Check for schedule control response     ${mrid_2}     ${1}            #received
    Check for schedule control response     ${mrid_3}     ${1}            #received
    
    #check if control1 started
    Wait Until Keyword Succeeds   10x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    105: ${3000}    100: 1 
    Check for schedule control response     ${mrid_1}     ${2}          #started
    #check if control1 ended
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStartTime_2}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    #check if control2 started
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    105: ${0}    100: 1 
    Check for schedule control response     ${mrid_2}     ${2}          #started
    #check if control2 ended
    Wait Until Keyword Succeeds   13x   1s  wait until time reaches    ${controlStartTime_3} 
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}   
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    #check if control3 started
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    105: ${-3000}    100: 1 
    Check for schedule control response     ${mrid_3}     ${2}          #started
    #check if control3 ended
    Wait Until Keyword Succeeds   13x   1s  wait until time reaches    ${controlEndTime_3} 
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}   
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    #check if active register is disabled
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    100: 0

PG&E-ST_2030_Modbus-CtrlExecutionTest21
    [Documentation]    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to multiple mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplSet_opmodmaxlimwInject_targetW}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    unsubscribe to mqtt topics and disconnect    ${29346}    ${6}
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    Verify Initial List Count In Modbus    ${active_list_1}    ${Schedule_list_1}    ${default_list_1}    ${active_list_2}    ${Schedule_list_2}    ${default_list_2}
    
    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwinject}
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${ctrl1_duration}=       Set Variable            ${15}
    ${ctrl2_duration}=       Set Variable            ${20}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl4_duration}=       Set Variable            ${10}
    ${start_offset}=       Set Variable            ${15}

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset} +${ctrl1_duration}        #30 seconds
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl2_duration}
    ${start_offset}=   Evaluate   ${start_offset} +${ctrl2_duration}        #50 seconds
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    ${currtime}    ${start_offset}     ${ctrl3_duration}
    Set local Variable    ${controlStartTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStartTime_3}+${ctrl3_duration}
    ${start_offset}=   Set Variable            ${33}                        #33 seconds
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_5}    ${currtime}    ${start_offset}     ${ctrl4_duration}
    Set local Variable    ${controlStartTime_4}    ${controlstarttime}
    ${controlEndTime_4}=   Evaluate   ${controlStartTime_4}+${ctrl4_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    mRID
    ${mrid_4}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_5}    mRID

    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list_1}     ${1}    #targetw
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list_1}     ${2}  
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list_1}     ${1} 
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list_2}     ${2}    #injectw
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list_2}     ${2}  
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list_2}     ${2}     #default
    
    #check if default control write is present
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[1]    97: ${1000}    90: 1
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_2}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_2}[1]    97: ${2000}    90: 1    97: ${3000}    97: ${2000}    90: 0    
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_1}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_1}[1]    105: ${-6000}    100: 1    100: 0    
    
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}            #received
    Check for schedule control response     ${mrid_2}     ${1}            #received
    
    #check if control1 started
    Wait Until Keyword Succeeds   10x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_2}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[2]    97: ${2000}    90: 1 
    Check for schedule control response     ${mrid_1}     ${2}          #started
    #check if control1 ended
    Wait Until Keyword Succeeds   15x   1s  wait until time reaches    ${controlStartTime_2}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_2}     ${4}
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    #check if control2 started
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[3]    97: ${3000}    90: 1 
    Check for schedule control response     ${mrid_2}     ${2}          #started
    #check if control4 started
    Wait Until Keyword Succeeds    5x   1s  wait until time reaches    ${controlStartTime_4} 
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_1}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[1]    105: ${-6000}    100: 1
    Check for schedule control response     ${mrid_4}     ${2}          #started
    #check if control4 ended
    Wait Until Keyword Succeeds   15x   1s  wait until time reaches    ${controlEndTime_4}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_1}     ${3}
    Check for schedule control response     ${mrid_4}     ${3}          #ended
    #check if control2 ended
    Wait Until Keyword Succeeds   15x   1s  wait until time reaches    ${controlEndTime_2}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_2}     ${5}
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    #check if control3 started
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[4]    97: ${2000}    90: 1 
    Check for schedule control response     ${mrid_3}     ${2}          #started
    #check if control3 ended
    Wait Until Keyword Succeeds   15x   1s  wait until time reaches    ${controlEndTime_3}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_2}     ${6}
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    #check if defcontrol is started
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[5]    97: ${1000}    90: 1      
    #check if active register is disabled for ActivePowerSet
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[2]    100: 0
  
PG&E-ST_2030_Modbus-CtrlExecutionTest22
    [Documentation]    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to multiple mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplSet_opmodmaxlimwInject_targetW}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    unsubscribe to mqtt topics and disconnect    ${29346}    ${6}
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    Verify Initial List Count In Modbus    ${active_list_1}    ${Schedule_list_1}    ${default_list_1}    ${active_list_2}    ${Schedule_list_2}    ${default_list_2}

    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwinject}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${ctrl1_duration}=       Set Variable            ${15}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl4_duration}=       Set Variable            ${20}
    ${start_offset}=       Set Variable            ${20}

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset} +${ctrl1_duration}        #30 seconds
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl2_duration}
    ${start_offset}=   Evaluate   ${start_offset} +${ctrl2_duration}        #40 seconds
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    ${currtime}    ${start_offset}     ${ctrl3_duration}
    Set local Variable    ${controlStartTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStartTime_3}+${ctrl3_duration}
    ${start_offset}=   Set Variable            ${33}                        #33 seconds
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_5}    ${currtime}    ${start_offset}     ${ctrl4_duration}
    Set local Variable    ${controlStartTime_4}    ${controlstarttime}
    ${controlEndTime_4}=   Evaluate   ${controlStartTime_4}+${ctrl4_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    mRID
    ${mrid_4}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_5}    mRID

    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list_1}     ${1}    #targetw
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list_1}     ${2}  
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list_1}     ${1} 
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list_2}     ${2}    #injectw
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list_2}     ${2}  
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list_2}     ${2}     #default
    
    #check if default control write is present
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[1]    97: ${1000}    90: 1
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_2}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_2}[1]    97: ${2000}    90: 1    97: ${3000}    97: ${2000}    90: 0    
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_1}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_1}[1]    105: ${-6000}    100: 1    100: 0    
    
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}            #received
    Check for schedule control response     ${mrid_2}     ${1}            #received
    
    #check if control1 started
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_2}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[2]    97: ${2000}    90: 1 
    Check for schedule control response     ${mrid_1}     ${2}          #started
    #check if control1 ended
    Wait Until Keyword Succeeds   15x   1s  wait until time reaches    ${controlStartTime_2}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_2}     ${4}
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    #check if control2 started
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[3]    97: ${3000}    90: 1 
    Check for schedule control response     ${mrid_2}     ${2}          #started
    #check if control4 started
    Wait Until Keyword Succeeds    5x   1s  wait until time reaches    ${controlStartTime_4} 
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_1}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[1]    105: ${-6000}    100: 1
    Check for schedule control response     ${mrid_4}     ${2}          #started
    #check if control2 ended
    Wait Until Keyword Succeeds   15x   1s  wait until time reaches    ${controlEndTime_2}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_2}     ${5}
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    #check if control3 started
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[4]    97: ${2000}    90: 1 
    Check for schedule control response     ${mrid_3}     ${2}          #started
    #check if control4 ended
    Wait Until Keyword Succeeds   15x   1s  wait until time reaches    ${controlEndTime_4}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_1}     ${3}
    Check for schedule control response     ${mrid_4}     ${3}          #ended
    #check if control3 ended
    Wait Until Keyword Succeeds   15x   1s  wait until time reaches    ${controlEndTime_3}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_2}     ${6}
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    #check if defcontrol is started
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[5]    97: ${1000}    90: 1      
    #check if active register is disabled for ActivePowerSet
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[2]    100: 0

PG&E-ST_2030_Modbus-CtrlExecutionTest23
    [Documentation]    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to multiple mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplSet_opmodmaxlimwAbsorb_Inject}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    unsubscribe to mqtt topics and disconnect    ${29346}    ${6}
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    Verify Initial List Count In Modbus    ${active_list_1}    ${Schedule_list_1}    ${default_list_1}    ${active_list_2}    ${Schedule_list_2}    ${default_list_2}
    
    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorbinject}
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})

    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list_1}     ${2}    #default
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list_1}     ${1}  
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list_1}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list_2}     ${2}    #default
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list_2}     ${1}  
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list_2}     ${2} 

    #check if default control write is present
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[1]    97: ${5000}    90: 1
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[1]    96: ${5000}    90: 1    
 
PG&E-ST_2030_Modbus-CtrlExecutionTest24
    [Documentation]    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplSet_opmodtargetw_FDFalse}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    unsubscribe to mqtt topics and disconnect    ${29346}    ${3}
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    Verify Initial List Count In Modbus    ${active_list}    ${Schedule_list}    ${default_list}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]

    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorbinject}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
    ${ctrl1_duration}=       Set Variable            ${15}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${start_offset}=       Set Variable            ${20}

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl1_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list}     ${1}    #targetw
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${2}  
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${1} 
    
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    105: ${3000}    100: 1    100: 0         
    
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}            #received
    #cancelling control1
    delete Element      /DERControlList/Control1     Control1    /DERControlList/Control1/1
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${Schedule_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]
    Check for schedule control response     ${mrid_1}     ${6}

    #scheduling control2
    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_4}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl2_duration}

    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_4}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list}     ${1}    #targetw
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list}     ${4}  
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${1} 
    
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[3]    105: ${6000}    100: 1    100: 0         
    
    #check the control responses for received
    Check for schedule control response     ${mrid_2}     ${1}            #received
    
    #check if control2 started
    Wait Until Keyword Succeeds   15x   1s  wait until time reaches    ${controlStartTime_2}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    105: ${6000}    100: 1    
    Check for schedule control response     ${mrid_2}     ${2}          #started
    #check if control2 ended
    Wait Until Keyword Succeeds   15x   1s  wait until time reaches    ${controlEndTime_2}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for schedule control response     ${mrid_2}     ${3}          #ended
          
    #check if active register is disabled for ActivePowerSet
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    100: 0

PG&E-ST_2030_Modbus-CtrlExecutionTest25
    [Documentation]    This testcase simulates offline by making KIOGateway to external server connection down.Link:https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorbinject}
    ...    AND    Set 2030 Server Service Unavailable
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplSet_opmodtargetw_FDFalse}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    unsubscribe to mqtt topics and disconnect    ${29346}    ${3}
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions
    
    ${ctrl1_duration}=       Set Variable            ${10}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${start_offset}=       Set Variable            ${30}
    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Sleep    2s
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${ctrl1_duration} * 2 +${start_offset}      #50seconds- 10 seconds gap
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl2_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_2}    mRID

    Sleep     5s   #for modbus initial zero writes
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]   
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    
    
    Set 2030 Server Service Available
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${1}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    105: 3000    100: 1    100: 0    105: -3000    100: 1    100: 0 

    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStartTime_1}   
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    105: 3000  100: 1 
    Check for schedule control response     ${mrid_1}     ${2}          #started

    Wait Until Keyword Succeeds   15x   1s  wait until time reaches    ${controlEndTime_1}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    100: 0 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    
    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlStartTime_2}   
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    105: -3000  100: 1 
    Check for schedule control response     ${mrid_2}     ${2}          #started

    Wait Until Keyword Succeeds   15x   1s  wait until time reaches    ${controlEndTime_2}   
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    100: 0 
    Check for schedule control response     ${mrid_2}     ${3}          #ended

PG&E-ST_2030_Modbus-CtrlExecutionTest26
    [Documentation]    This testcase simulates offline by making KIOGateway to external server connection down.Link:https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplSet_opmodtargetw_FDFalse}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    unsubscribe to mqtt topics and disconnect    ${29346}    ${3}
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions
    
    Verify Initial List Count In Modbus    ${active_list}    ${Schedule_list}    ${default_list}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]   
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorbinject}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${ctrl1_duration}=       Set Variable            ${25}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${start_offset}=       Set Variable            ${25}
    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Sleep    2s
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${ctrl1_duration} * 2 +${ctrl2_duration}    #60seconds- 10 seconds gap
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl2_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_2}    mRID    

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${1}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    105: 3000    100: 1    100: 0    105: -3000    100: 1    100: 0 

    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received

    Set 2030 Server Service Unavailable          #making the server online before control starts
    #wait till control1 starts
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStartTime_1}   
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${2}
    Sleep   5s        #wait till 5s after control1starts

    Set 2030 Server Service Available           #server brought online
    Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    105: 3000  100: 1 
    Check for schedule control response     ${mrid_1}     ${2}          #started

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_1}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    100: 0 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    
    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlStartTime_2}   
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    105: -3000  100: 1 
    Check for schedule control response     ${mrid_2}     ${2}          #started

    Wait Until Keyword Succeeds   15x   1s  wait until time reaches    ${controlEndTime_2}   
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    100: 0 
    Check for schedule control response     ${mrid_2}     ${3}          #ended

PG&E-ST_2030_Modbus-CtrlExecutionTest27
    [Documentation]    This testcase simulates offline by making KIOAggregator to GAteWay client connection down.Link:https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorbinject}
    ...    AND    setup portForwarder
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplSet_opmodtargetw_FDFalse}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    unsubscribe to mqtt topics and disconnect    ${29346}    ${3}
    ...    AND    stop portForwarder
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    ${ctrl1_duration}=       Set Variable            ${20}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${ctrl1_2gap}=      Set variable       ${10}
    ${start_offset}=       Set Variable            ${30}

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Sleep    2s
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}+${ctrl1_2gap}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl2_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_2}    mRID

    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]   
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    
    
    #start the client end after control1 starts
    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000   
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${1}

    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    #check if control1 started
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    105: 3000    100: 1    100: 0    105: -3000     100: 1    100: 0 
    Check for schedule control response     ${mrid_1}     ${2}          #started
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    105: 3000  100: 1
    #check control2 ended
    Wait Until Keyword Succeeds   28x   1s  wait until time reaches    ${controlEndTime_1}   
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    100: 0 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    #check if control2 started
    Wait Until Keyword Succeeds   15x   1s  wait until time reaches    ${controlStartTime_2}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    105: -3000  100: 1 
    Check for schedule control response     ${mrid_2}     ${2}          #started
    #check if control2 ended
    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_2}   
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    100: 0 
    Check for schedule control response     ${mrid_2}     ${3}          #ended

PG&E-ST_2030_Modbus-CtrlExecutionTest28
    [Documentation]    This testcase simulates offline by making KIOAggregator to GAteWay client connection down.Link:https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplSet_opmodtargetw_FDFalse}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    unsubscribe to mqtt topics and disconnect    ${29346}    ${3}
    ...    AND    stop portForwarder
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    Verify Initial List Count In Modbus    ${active_list}    ${Schedule_list}    ${default_list}
    
    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorbinject}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
    ${ctrl1_duration}=       Set Variable            ${30}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${ctrl1_2gap}=      Set variable       ${10}
    ${start_offset}=       Set Variable            ${30}

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}+${ctrl1_2gap}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl2_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_2}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${1}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${1} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    105: 3000  100: 1  100: 0    105: -3000  100: 1  100: 0
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    
    
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    #making client offline before control1
    stop portForwarder
    Sleep   ${offline_DetectionOffset}s
    Wait Until Keyword Succeeds   28x   1s  wait until time reaches    ${controlStartTime_1}     
    Length should be      ${active_list}     ${2}
    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]   105: ${3000}   100: 1
    
    #start the client end after control1 starts
    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000   
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${1}

    #check if control1 started
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    105: 3000    100: 1    100: 0    105: -3000     100: 1    100: 0 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    105: 3000  100: 1
    Check for schedule control response     ${mrid_1}     ${2}          #started
    #check control1 ended
    Wait Until Keyword Succeeds   28x   1s  wait until time reaches    ${controlEndTime_1}   
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    100: 0   #empty control body in active reg
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    #check if control2 started
    Wait Until Keyword Succeeds   15x   1s  wait until time reaches    ${controlStartTime_2}      
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    105: -3000  100: 1 
    Check for schedule control response     ${mrid_2}     ${2}          #started
    #check if control2 ended
    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_2}   
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    100: 0   #empty control body in active reg
    Check for schedule control response     ${mrid_2}     ${3}          #ended

PG&E-ST_2030_Modbus-CtrlExecutionTest29
    [Documentation]    This testcase simulates offline by making KIOAggregator to GAteWay client connection down.Link:https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to multiple mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplSet_opmodmaxlimwInject_targetW}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    unsubscribe to mqtt topics and disconnect    ${29346}    ${6}
    ...    AND    stop portForwarder
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    Verify Initial List Count In Modbus    ${active_list_1}    ${Schedule_list_1}    ${default_list_1}    ${active_list_2}    ${Schedule_list_2}    ${default_list_2}
    
    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwinject}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${ctrl1_duration}=       Set Variable            ${30}
    ${ctrl2_duration}=       Set Variable            ${30}
    ${start_offset}=       Set Variable            ${35}

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl1_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModTargetW_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStartTime_2}+${ctrl2_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModTargetW_2}    mRID

    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list_1}     ${1}    #targetw
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list_1}     ${2}  
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list_1}     ${1} 
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list_2}     ${2}    #injectw
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${Schedule_list_2}     ${2}  
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list_2}     ${2}     #default
    
    #check if default control write is present
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[1]    97: ${1000}    90: 1
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_2}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_2}[1]    97: ${2000}    90: 1     90: 0    
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_1}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_1}[1]    105: ${-3000}    100: 1    100: 0    
    
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}            #received
    Check for schedule control response     ${mrid_2}     ${1}            #received
    #making client offline before control1
    stop portForwarder
    Sleep   ${offline_DetectionOffset}s
    Wait Until Keyword Succeeds   28x   1s  wait until time reaches    ${controlStartTime_1}             
    Length should be      ${active_list_1}     ${2}
    Length should be      ${active_list_2}     ${2}
    Length should be      ${default_list_2}     ${2}
    Length should be      ${Schedule_list_1}     ${2}              #same count retains
    Length should be      ${Schedule_list_2}     ${3}              #null list gets added
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[1]    97: ${1000}     90: 1
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[1]    105: ${-3000}    100: 1    
    
    #start the client after control1 starts
    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000 
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_1}     ${2}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_2}     ${3}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list_1}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list_2}     ${4}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list_2}     ${2}

    #check if controls started  
    Check for schedule control response     ${mrid_1}     ${2}          #started
    Check for schedule control response     ${mrid_2}     ${2}          #started
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[1]    105: -3000  100: 1
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[2]    97: 2000  90: 1
    #check if controls ended
    Wait Until Keyword Succeeds   31x   1s  wait until time reaches    ${controlEndTime_1}   
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_1}     ${3}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list_2}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[2]    100: 0
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[3]    97: 1000   90: 1 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    #check if defcontrol started
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[3]    97: ${1000}    90: 1
    