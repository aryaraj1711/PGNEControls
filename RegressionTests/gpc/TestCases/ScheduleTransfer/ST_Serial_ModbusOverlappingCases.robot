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
...    AND    Setup And Run Mosquitto    secure=${0}
...    AND    Check whether Firmware is running
...    AND    Download Configuration and apply   ${config_blank}
...    AND    Transfer Modbus-scheduleTransfer simulator file to external device
...    AND    Install and License SyncConnect
...    AND    Clear Memory test logs

Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections


*** Variables ***

${simulator_comport}                /dev/${EXT_DEV_COMPORT}
${testdevice_comport}               ${DEV_COMPORT}
${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
#sct configuration

${config_AplCharge_opmodfixedw}                             ${scheduleTransferFilesDir}/config_modbus_2030_Activepowerlimit_CD_OpmodfixedW_OpmodtargetW_serial.xml
${config_keepAlive}                                         ${scheduleTransferFilesDir}/config_keepAlive_serial.xml
${config_blank}                                             ${scheduleTransferFilesDir}/config_blank.xml
${config_multiple_function}                                 ${scheduleTransferFilesDir}/config_APLcharge_discharge_absorb_inject_serial.xml

#server config
${db_srv_ScheduleControl_OpModFixedW_1}                     ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_control1_OpModFixedW.xml
${db_srv_ScheduleControl_OpModFixedW_2}                     ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_control2_OpModFixedW.xml
${db_srv_ScheduleControl_OpModFixedW_3}                     ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_control3_OpModFixedW.xml

${db_srv_ScheduleControl_Absorb_inject}                     ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_OpModmaxlimWAbsrob_OpModmaxlimWInject.xml
${db_srv_ScheduleControl_Absorb}                            ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_Control1_OpModmaxlimWAbsrob.xml
${db_srv_ScheduleControl_inject}                            ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_Control2_OpModmaxlimWInject.xml
${db_srv_ScheduledControls}                                 ${scheduleTransferDbDir}/serverConfig_directClient_WithoutDefault_serial.xml
${db_srv_2program_ScheduledControls}                        ${scheduleTransferDbDir}/serverConfig_directClient_WithoutDefault_twoProgram_serial.xml
${db_srv_2program_ScheduledControlDefControl}               ${scheduleTransferDbDir}/serverConfig_directClient_WithDefault_WithSchedule.xml
${db_srv_2program_DefaultControls}                          ${scheduleTransferDbDir}/serverConfig_directClient_WithDefault_twoProgram.xml
${db_srv_2program_WithProximity_DefaultControls}            ${scheduleTransferDbDir}/serverConfig_directClient_WithDefault_twoProgram_withProximity.xml

${db_srv_defaultControl1}                                   ${scheduleTransferDbDir}/serverConfig_directClient_Default_serial.xml

*** Keywords ***
Download Configuration and apply
    [Arguments]    ${configfilelocation}
    ${bundlelocation}=    Make Config Bundle    ${configfilelocation}
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz
    Apply configuration

Set Modbus ip in configuration file
    [Arguments]    ${configfilelocation}    ${Modbus_Displayname}=Node_1
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${Modbus_simulator_ip}    Type    IP    Node    DisplayName     ${Modbus_Displayname}
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Verify Modbus Register Value
    [Arguments]    ${rollover}    ${interval}
    ${register_value}=    Read modbus register value and convert to int    ${9001}   ${1}
    ${expected_value}=    Convert To Integer    0
    ${rollover}=    Convert To Integer    ${rollover}
    FOR    ${index}    IN RANGE    ${rollover}
        Wait Until Keyword Succeeds    10x    1s    Should Be Equal    ${register_value}    ${expected_value}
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

****Test Cases****

Modbus_ST_Serial_ScheduledControlABC_Consecutive_NoOverlapping
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial              
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport}
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_AplCharge_opmodfixedw}      ${testdevice_comport} 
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
    ${currtime}=    Evaluate    int(${currtime})

    #adding controls to the 2030 server . stroing the start and end time in different variable
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${50}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${70}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl_duration}
    
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}

    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 111    90: 1    96: 222     96: 333     90: 0    

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0

    #verification after adding control
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: 111  90: 1       

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_2}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 222  90: 1      

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_3}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[3]    96: 333  90: 1       

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[4]    90: 0       

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}

    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}

    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Verify the start time populated in modbus     ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus          ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlStratTime_1}        ${ctrl_duration} 
    verify the time offset of specific control poulated in modbus nonOverlapping         ${samplejson}        ${2}        ${ctrl_rcv_time}        ${controlStratTime_2}        ${ctrl_duration}    
    verify the time offset of specific control poulated in modbus nonOverlapping     ${samplejson}        ${3}        ${ctrl_rcv_time}        ${controlStratTime_3}        ${ctrl_duration}        
    Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_3}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${21}

    Log    ${Schedule_list}
    Log    ${default_list}
    Log    ${active_list}

Modbus_ST_Serial_ScheduledControlABC_NotConsecutive_NoOverlapping
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_AplCharge_opmodfixedw}      ${testdevice_comport}   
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
   ${currtime}=    Evaluate    int(${currtime})

   #adding controls to the 2030 server, storing the start and end time in different variable
   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${30}     ${ctrl_duration}
   Set local Variable    ${controlStratTime_1}    ${controlstarttime}
   ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl_duration}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${50}     ${ctrl_duration}
   Set local Variable    ${controlStratTime_2}    ${controlstarttime}
   ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl_duration}
   Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${80}     ${ctrl_duration}
   Set local Variable    ${controlStratTime_3}    ${controlstarttime}
   ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl_duration}
    
   ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
   ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
   ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    mRID

   ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
   Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
   Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
 
   ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
   Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 111    90: 1    96: 222    90: 0    96: 333   90: 1   90: 0    

   #verification after starting the control
   Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_1}
   Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${2}
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[0]
   Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: 111  90: 1  
   Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_2}
   Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${3}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 222  90: 1 
   Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_2}
   Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${4}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    90: 0 
   Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_3}
   Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${5}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    96: 333  90: 1 
   Wait Until Keyword Succeeds   50x   1s  wait until time reaches    ${controlEndTime_3}
   Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${6}
   Check for value in Modbus Registers for schedule Transfer    ${active_list}[5]    90: 0 

   ${status}=    get command response from 2030 server    
   Log    ${status}
   ${controll_1}=    get response and response time from mrid    ${mrid_1}
   ${controll_2}=    get response and response time from mrid    ${mrid_2}
   ${controll_3}=    get response and response time from mrid    ${mrid_3}

   Log    ${controll_1}
   Log    ${controll_2}
   Log    ${controll_3}

   ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

   Verify the start time populated in modbus     ${samplejson}       ${ctrl_rcv_time}
   verify the time offset of specific control poulated in modbus       ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlStratTime_1}        ${ctrl_duration} 
   verify the time offset of specific control poulated in modbus nonOverlapping     ${samplejson}        ${2}        ${ctrl_rcv_time}        ${controlStratTime_2}        ${ctrl_duration} 
   verify the time offset of specific control poulated in modbus       ${samplejson}        ${4}        ${ctrl_rcv_time}        ${controlStratTime_3}        ${ctrl_duration}    
   Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_3}

   Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${21}
   Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${21}
   Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${21}
   Find Difference And Check Result in Range   ${controll_2}[2][3]     ${controll_3}[1][2]     ${9}   ${11}

Modbus_ST_Serial_ScheduledControlAB_Consecutive_B_overlap_A
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_AplCharge_opmodfixedw}      ${testdevice_comport}   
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
    ${currtime}=    Evaluate    int(${currtime})

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${40}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl_duration}
    
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 111   90: 1   96: 222     90: 0    

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: 111  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_2}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: 222  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[3]     90: 0

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    Log    ${controll_1}
    Log    ${controll_2}

    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    ${ctrl_duration_superseded} =  Evaluate   ${controlStratTime_2}-${controlStratTime_1}
    Verify the start time populated in modbus     ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus       ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlStratTime_1}        ${ctrl_duration_superseded} 
    verify the time offset of specific control poulated in modbus nonOverlapping      ${samplejson}        ${2}        ${ctrl_rcv_time}        ${controlStratTime_2}        ${ctrl_duration}         
    Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_2}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][7]     ${9}   ${11}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${21}

Modbus_ST_Serial_ScheduledControlAB_Consecutive_A_overlap_B
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_AplCharge_opmodfixedw}      ${testdevice_comport}   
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
    ${currtime}=    Evaluate    int(${currtime})

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${40}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl_duration}
    
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 222    90: 1    96: 111    90: 0    
    
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: 222  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_1}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: 111  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[3]     90: 0

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    Log    ${controll_1}
    Log    ${controll_2}

    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Verify the start time populated in modbus     ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus       ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlStratTime_1}        ${ctrl_duration} 
    verify the time offset of specific control poulated in modbus nonOverlapping      ${samplejson}        ${2}        ${ctrl_rcv_time}        ${controlEndTime_1}          ${10}           
    Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_2}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_2}[1][7]     ${controll_2}[2][15]    ${9}   ${11}
    Find Difference And Check Result in Range   ${controll_2}[1][7]     ${controll_2}[3][3]     ${19}   ${21}

Modbus_ST_Serial_ScheduledControlAB_Consecutive_B_overlapinbetween_A
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport}     
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_AplCharge_opmodfixedw}      ${testdevice_comport}   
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
    ${currtime}=    Evaluate    int(${currtime})

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${30}     ${40}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${40}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${40}     ${20}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${20}
    
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 111    90: 1    96: 222    96: 111     90: 0   
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[1]     96: 111  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_2}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[2]     96: 222  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[3]     96: 111  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_1}
    Wait Until Keyword Succeeds   5x   1s  Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer   ${active_list}[4]     90: 0

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    Log    ${controll_1}
    Log    ${controll_2}

    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Verify the start time populated in modbus     ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus       ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlStratTime_1}        ${10} 
    verify the time offset of specific control poulated in modbus nonOverlapping      ${samplejson}        ${2}        ${ctrl_rcv_time}        ${controlStratTime_2}        ${ctrl_duration}  
    verify the time offset of specific control poulated in modbus nonOverlapping      ${samplejson}        ${3}        ${ctrl_rcv_time}        ${controlEndTime_2}        ${10}        
    Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_1}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][7]      ${9}   ${11}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]      ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_1}[2][7]     ${controll_1}[3][15]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_1}[3][15]    ${controll_1}[4][3]      ${9}   ${11}

Modbus_ST_Serial_ScheduledControlAB_Consecutive_A_overlap_B_sameDuration
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_AplCharge_opmodfixedw}      ${testdevice_comport}   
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
    ${currtime}=    Evaluate    int(${currtime})
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 222    90: 1    90: 0  

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 222  90: 1 
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    90: 0

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    Log    ${controll_1}
    Log    ${controll_2}

    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Verify the start time populated in modbus     ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlStratTime_2}        ${ctrl_duration}
    Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_2}

    Check for the schedule control status      ${controll_1}      ${7}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${21}

Modbus_ST_Serial_ScheduledControlABC_DefualtControlD_Consecutive_NoOverlapping
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial              
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl1}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_AplCharge_opmodfixedw}      ${testdevice_comport}   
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
    ${currtime}=    Evaluate    int(${currtime})
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${50}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${70}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 111  90: 1  96: 222    96: 333     90: 0  
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: 400  

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    ${samplejson_active}=    get model json from Modbus-scheduleTransfer simulator    1
     
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: 400  90: 1
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 111  90: 1  
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 222  90: 1 
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: 333  90: 1 
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    96: 400   90: 1

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}

    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}

    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Verify the start time populated in modbus     ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus          ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlStratTime_1}        ${ctrl_duration} 
    verify the time offset of specific control poulated in modbus nonOverlapping         ${samplejson}        ${2}        ${ctrl_rcv_time}        ${controlStratTime_2}        ${ctrl_duration}    
    verify the time offset of specific control poulated in modbus nonOverlapping     ${samplejson}        ${3}        ${ctrl_rcv_time}        ${controlStratTime_3}        ${ctrl_duration} 
    Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_3}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${21}


Modbus_ST_Serial_ScheduledControlABC_DefualtControlD_NotConsecutive_NoOverlapping
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial             
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl1}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_AplCharge_opmodfixedw}      ${testdevice_comport}   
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
    ${currtime}=    Evaluate    int(${currtime})
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${50}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${90}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0

    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 111     90: 1    96: 222     90: 0    96: 333    90: 1    90: 0  
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: 400  

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: 400  90: 1
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 111  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 222  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: 400  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    96: 333  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${6}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[5]    96: 400  90: 1  

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}

    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}

    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Verify the start time populated in modbus     ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlStratTime_1}        ${ctrl_duration}    
    verify the time offset of specific control poulated in modbus nonOverlapping      ${samplejson}        ${2}        ${ctrl_rcv_time}        ${controlStratTime_2}        ${ctrl_duration}  
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${4}        ${ctrl_rcv_time}        ${controlStratTime_3}        ${ctrl_duration}
    Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_3}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_2}[2][3]     ${controll_3}[1][2]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${21}

Modbus_ST_Serial_ScheduledControlABC_Consecutive_NoOverlapping_ModifyControlB
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_AplCharge_opmodfixedw}      ${testdevice_comport}   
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
    ${currtime}=    Evaluate    int(${currtime})
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${50}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${70}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl_duration}

    ${mrid_1}=              get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${mrid_2}=              get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_2}    
    ${mrid_3}=              get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    mRID

    #verification after adding the control
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 111  90: 1  96: 222    96: 333     90: 0    

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
    Verify the start time populated in modbus     ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus          ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlStratTime_1}        ${ctrl_duration} 
    verify the time offset of specific control poulated in modbus nonOverlapping         ${samplejson}        ${2}        ${ctrl_rcv_time}        ${controlStratTime_2}        ${ctrl_duration}    
    verify the time offset of specific control poulated in modbus nonOverlapping     ${samplejson}        ${3}        ${ctrl_rcv_time}        ${controlStratTime_3}        ${ctrl_duration} 
    Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_3}

    #modifying the control value and verification
    ${modified_ctrl_value}=     Set Variable    -7000
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_2}      opModFixedW      ${modified_ctrl_value}
    ${modified_ctrl_value}=     Evaluate    int(${modified_ctrl_value}*${-0.1})
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3} 

    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]    96: 111  90: 1  96: ${modified_ctrl_value}    96: 333     90: 0    

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 111  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 700  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: 333  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    90: 0

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}

    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${21}

Modbus_ST_Serial_ScheduledControlABC_DefualtControlD_Consecutive_NoOverlapping_ModifyControlB
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl1}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_AplCharge_opmodfixedw}      ${testdevice_comport}   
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
    ${currtime}=    Evaluate    int(${currtime})
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${50}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${70}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl_duration}  

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_2} 
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 111    90: 1   96: 222    96: 333    90: 0  
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: 400  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: 400  90: 1  

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0

    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
    Verify the start time populated in modbus     ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus       ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlStratTime_1}        ${ctrl_duration} 
    verify the time offset of specific control poulated in modbus nonOverlapping      ${samplejson}        ${2}        ${ctrl_rcv_time}        ${controlStratTime_2}        ${ctrl_duration}    
    verify the time offset of specific control poulated in modbus nonOverlapping      ${samplejson}        ${3}        ${ctrl_rcv_time}        ${controlStratTime_3}        ${ctrl_duration}  
    Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_3}

    #modifying the control value and verification
    ${modified_ctrl_value}=     Set Variable    -7000
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_2}      opModFixedW      ${modified_ctrl_value}
    ${modified_ctrl_value}=     Evaluate    int(${modified_ctrl_value}*${-0.1})
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3} 
    
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]    96: 111    90: 1    96: ${modified_ctrl_value}    96: 333    90: 0

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 111  90: 1 
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 700  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: 333  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    96: 400  90: 1

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}

    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${21}

Modbus_ST_Serial_ScheduledControlABC_DefualtControlD_NotConsecutive_NoOverlapping_ModifyControlB
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl1}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_AplCharge_opmodfixedw}      ${testdevice_comport}   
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
    ${currtime}=    Evaluate    int(${currtime})
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${50}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${90}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl_duration}
    
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_2} 
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 111   90: 1    96: 222     90: 0     96: 333   90: 1   90: 0  
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: 400  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: 400  90: 1  

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
    Verify the start time populated in modbus     ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus       ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlStratTime_1}        ${ctrl_duration} 
    verify the time offset of specific control poulated in modbus nonOverlapping      ${samplejson}        ${2}        ${ctrl_rcv_time}        ${controlStratTime_2}        ${ctrl_duration} 
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${4}        ${ctrl_rcv_time}        ${controlStratTime_3}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_3}

    #modifying the control value and verification
    ${modified_ctrl_value}=     Set Variable    -7000
    Modify the Control Value On Existing Control       ${ctrl_list_name}       ${mrid_2}      opModFixedW      ${modified_ctrl_value}
    ${modified_ctrl_value}=     Evaluate    int(${modified_ctrl_value}*${-0.1})
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3} 

    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]     96: 111    90: 1    96: ${modified_ctrl_value}    90: 0    96: 333    90: 1    90: 0

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 111  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 700  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: 400  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    96: 333  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${6}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[5]    96: 400  90: 1

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}

    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_2}[2][3]     ${controll_3}[1][2]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${21}

Modbus_ST_Serial_ScheduledControlABC_Consecutive_NoOverlapping_CancelControlB
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial              
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_AplCharge_opmodfixedw}      ${testdevice_comport}   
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
    ${currtime}=    Evaluate    int(${currtime})
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${50}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${70}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl_duration}
    
    ${mrid_1}=              get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${mrid_2}=              get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_2}    
    ${mrid_3}=              get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    mRID

    #verification after adding the control
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 111  90: 1  96: 222    96: 333     90: 0    

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
    Verify the start time populated in modbus     ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus          ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlStratTime_1}        ${ctrl_duration} 
    verify the time offset of specific control poulated in modbus nonOverlapping         ${samplejson}        ${2}        ${ctrl_rcv_time}        ${controlStratTime_2}        ${ctrl_duration}    
    verify the time offset of specific control poulated in modbus nonOverlapping     ${samplejson}        ${3}        ${ctrl_rcv_time}        ${controlStratTime_3}        ${ctrl_duration} 
    Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_3}

    #cancelling the control value and verification
    Update resource in 2030.5 server    /DERControlList/Control1/2    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3} 
    
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]     96: 111    90: 1    90: 0    96: 333    90: 1   90: 0

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 111  90: 1 
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    90: 0 
    Wait Until Keyword Succeeds   50x   1s  wait until time reaches    ${controlStratTime_3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: 333  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    90: 0

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}

    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}

    Check for the schedule control status      ${controll_2}      ${6}
    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_1}[2][3]     ${controll_3}[1][2]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${21}

Modbus_ST_Serial_ScheduledControlABC_DefualtControlD_Consecutive_NoOverlapping_CancelControlB
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl1}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_AplCharge_opmodfixedw}      ${testdevice_comport}   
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
    ${currtime}=    Evaluate    int(${currtime})

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${50}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${70}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_2} 
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 111  90: 1  96: 222    96: 333     90: 0    
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: 400  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: 400  90: 1 

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
    Verify the start time populated in modbus     ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus          ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlStratTime_1}        ${ctrl_duration} 
    verify the time offset of specific control poulated in modbus nonOverlapping         ${samplejson}        ${2}        ${ctrl_rcv_time}        ${controlStratTime_2}        ${ctrl_duration}    
    verify the time offset of specific control poulated in modbus nonOverlapping     ${samplejson}        ${3}        ${ctrl_rcv_time}        ${controlStratTime_3}        ${ctrl_duration}  
    Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_3}

    #cancelling the control value and verification
    Update resource in 2030.5 server    /DERControlList/Control1/2    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3} 

    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]    96: 111    90: 1   90: 0    96: 333    90: 1   90: 0

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 111  90: 1 
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 400  90: 1 
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: 333  90: 1 
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    96: 400  90: 1 

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}

    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}

    Check for the schedule control status      ${controll_2}      ${6}
    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_1}[2][3]     ${controll_3}[1][2]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${21}

Modbus_ST_Serial_ScheduledControlABC_DefualtControlD_NotConsecutive_NoOverlapping_CancelControlB
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl1}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_AplCharge_opmodfixedw}      ${testdevice_comport}   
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
    ${currtime}=    Evaluate    int(${currtime})

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${50}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_3}    ${currtime}    ${90}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl_duration}
    
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_OpModFixedW_2} 
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_3}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 111   90: 1   96: 222   90: 0    96: 333   90: 1   90: 0  
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: 400  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: 400  90: 1 

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
    Verify the start time populated in modbus     ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus       ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlStratTime_1}        ${ctrl_duration} 
    verify the time offset of specific control poulated in modbus nonOverlapping      ${samplejson}        ${2}        ${ctrl_rcv_time}        ${controlStratTime_2}        ${ctrl_duration}    
    verify the time offset of specific control poulated in modbus       ${samplejson}        ${4}        ${ctrl_rcv_time}        ${controlStratTime_3}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_3}

    #cancelling the control value and verification
    Update resource in 2030.5 server    /DERControlList/Control1/2    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3} 

    Check for value in Modbus Registers for schedule Transfer     ${Schedule_list}[2]   96: 111    90: 1   90: 0    96: 333    90: 1    90: 0

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 111  90: 1 
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 400  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 400  90: 1
    Wait Until Keyword Succeeds   60x   1s  wait until time reaches    ${controlStratTime_3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: 333  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlEndTime_3}   
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    96: 400  90: 1

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${controll_3}=    get response and response time from mrid    ${mrid_3}

    Log    ${controll_1}
    Log    ${controll_2}
    Log    ${controll_3}

    Check for the schedule control status      ${controll_2}      ${6}
    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_1}[2][3]     ${controll_3}[1][2]     ${39}   ${41}
    Find Difference And Check Result in Range   ${controll_3}[1][2]     ${controll_3}[2][3]     ${19}   ${21}

Modbus_ST_Serial_ScheduledControlAB_Consecutive_A_overlap_B_sameDuration_cancelControlB_afterStarted 
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport}     
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_AplCharge_opmodfixedw}      ${testdevice_comport}   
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

    ${ctrl_duration}=       Set Variable            ${60}
    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl_duration}   

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_2}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 222    90: 1    90: 0

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 222  90: 1

    ${testtime}=   Evaluate   ${controlStratTime_1}+${20}
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${testtime}
    #cancelling the control value and verification
    Update resource in 2030.5 server    /DERControlList/Control1/2    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 111  90: 1
      
    Wait Until Keyword Succeeds   50x   1s  wait until time reaches    ${controlEndTime_2}    
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${4} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    90: 0
        
    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    Log    ${controll_1}
    Log    ${controll_2}

    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Verify the start time populated in modbus     ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlStratTime_2}        ${ctrl_duration}
    Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_2}

    Check for the schedule control status      ${controll_2}      ${6}
    Check for the schedule control status      ${controll_1}      ${7}
    Check for the schedule control status      ${controll_1}      ${15}

Modbus-ST_Serial-KeepAlive
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial          
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}     
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_keepAlive}      ${testdevice_comport}   
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz    
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Close all connections
    ...    AND    post teardown actions

    Sleep    2s
    ${rollover}=     get Tag Value In Config    ${config_keepAlive}    ROLLOVER
    ${interval}=     get Tag Value In Config    ${config_keepAlive}    INTERVAL
    Verify Modbus Register Value   ${rollover}    ${interval}

Modbus-ST-MultipleFunction-AplCharge&AplDischarge-FromSingleControlTrigger
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to multiple mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess     comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_multiple_function}      ${testdevice_comport}     
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/3
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/4
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/5
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Close all connections
    ...    AND    post teardown actions

    ${ctrl_duration}=       Set Variable            ${20}       
    ${currtime}=    get current time from server
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_Absorb_inject}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_Absorb_inject}    
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    #verifying adding of a control
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_Absorb_inject}    ${currtime}    ${35}     ${ctrl_duration}    
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list_1}     ${2} 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list_2}     ${2} 

    ${controll_1}=    get response and response time from mrid and modesenabled   ${mrid_1}    ${0180}
    Check for the schedule control status      ${controll_1}      ${1}  #ctrl received 
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
    ${samplejson_1}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson_1}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson_1}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson_1}       ${cumulative_endtime}
    Verify the No Of Points populated in modbus        ${samplejson_1}      ${3}

    ${samplejson_2}=    get model json from Modbus-scheduleTransfer simulator    3
    Verify the start time populated in modbus      ${samplejson_2}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson_2}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson_2}       ${cumulative_endtime}
    Verify the No Of Points populated in modbus        ${samplejson_2}      ${3}

    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_1}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_1}[1]    96: 1000    90: 1    90: 0
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_2}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_2}[1]    97: 2000    90: 1    90: 0

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list_1}     ${2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list_2}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[1]   96: 1000    90: 1   
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[1]    97: 2000    90: 1 

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${cumulative_endtime}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list_1}     ${3}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list_2}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[2]   90: 0   
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[2]    90: 0 

    ${controll_1}=    get response and response time from mrid and modesenabled   ${mrid_1}    ${80}
    ${controll_2}=    get response and response time from mrid and modesenabled   ${mrid_1}    ${0100}

    Find Difference And Check Result in Range   ${controll_1}[0][2]     ${controll_1}[1][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_2}[0][2]     ${controll_2}[1][3]     ${19}   ${21}

2030-ST_Serial-MultipleProgram-DifferentScheduleControls
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to multiple mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_2program_ScheduledControls}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_multiple_function}      ${testdevice_comport}   
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/3
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/4
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/5
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Close all connections
    ...    AND    post teardown actions

    ${ctrl_duration}=       Set Variable            ${20}       
    ${currtime}=    get current time from server
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_Absorb}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_Absorb}    

    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_inject}    mRID
    ${ctrl_list_na}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_inject}    
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    #verifying adding of a control
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_Absorb}    ${currtime}    ${35}     ${ctrl_duration}    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_inject}    ${currtime}    ${35}     ${ctrl_duration}    
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list_1}     ${2} 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list_2}     ${2} 

    ${controll_1}=    get response and response time from mrid and modesenabled   ${mrid_1}    ${80}
    ${controll_2}=    get response and response time from mrid and modesenabled   ${mrid_2}    ${0100}

    Check for the schedule control status      ${controll_1}      ${1}  #ctrl received 
    Check for the schedule control status      ${controll_2}      ${1}  #ctrl received 
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]
    
    ${samplejson_1}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson_1}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson_1}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson_1}       ${cumulative_endtime}
    Verify the No Of Points populated in modbus        ${samplejson_1}      ${3}

    ${samplejson_2}=    get model json from Modbus-scheduleTransfer simulator    3
    Verify the start time populated in modbus      ${samplejson_2}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson_2}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson_2}       ${cumulative_endtime}
    Verify the No Of Points populated in modbus        ${samplejson_2}      ${3}

    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_1}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_1}[1]   96: 1000    90: 1    90: 0
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_2}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list_2}[1]    97: 2000    90: 1    90: 0

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list_1}     ${2} 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list_2}     ${2} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[1]   96: 1000    90: 1   
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[1]    97: 2000    90: 1 

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${cumulative_endtime}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list_1}     ${3} 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list_2}     ${3} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[2]     90: 0   
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[2]     90: 0 

    ${controll_1}=    get response and response time from mrid and modesenabled   ${mrid_1}    ${80}
    ${controll_2}=    get response and response time from mrid and modesenabled   ${mrid_2}    ${0100}

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${21}
    Find Difference And Check Result in Range   ${controll_2}[1][2]     ${controll_2}[2][3]     ${19}   ${21}

2030-ST_Serial-MultipleProgram-DifferentDefaultControls-NoOverlapping
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to multiple mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    delete communication logs
    ...    AND    Configure 2030.5 server    ${db_srv_2program_DefaultControls}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_multiple_function}      ${testdevice_comport}   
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
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    22x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list_1}     ${1} 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list_2}     ${1} 

    Check for value in Modbus Registers for schedule Transfer    ${default_list_1}[0]     96: 1000
    Check for value in Modbus Registers for schedule Transfer    ${default_list_2}[0]     97: 2000
    Check for value in Modbus Registers for schedule Transfer    ${active_list_1}[0]      96: 1000     90: 1      
    Check for value in Modbus Registers for schedule Transfer    ${active_list_2}[0]     97: 2000    90: 1

2030-ST_Serial-MultipleProgram-SameDefaultControls-NoOverlapping
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to multiple mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    delete communication logs
    ...    AND    Configure 2030.5 server    ${db_srv_2program_WithProximity_DefaultControls}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_multiple_function}      ${testdevice_comport}   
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
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list_1}     ${1} 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list_2}     ${1} 

    Check for value in Modbus Registers for schedule Transfer    ${default_list_1}[0]     96: 4000    
    Check for value in Modbus Registers for schedule Transfer    ${default_list_2}[0]     97: 2000 

2030-ST_Serial-MultipleProgram-ScheduleDefaultControls-NoOverlapping
    [Tags]    template_ieee20305sx_modbusmx            x_schedule_transfer            x_modbus_serial                
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_2program_ScheduledControlDefControl}   
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess      comport=${simulator_comport} 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport} 
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_multiple_function}      ${testdevice_comport}   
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
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_Absorb}    mRID
    ${ctrl_list_name}=      Get ControlList Name From Server Config     ${db_srv_ScheduleControl_Absorb}
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_Absorb}    ${currtime}    ${25}     ${ctrl_duration}
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2} 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1} 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 1000    90: 1    90: 0
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]      96: 3000 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    96: 3000    90: 1

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    ${value_list}=   Process JSON Data     ${samplejson}  

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${controlstarttime}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 1000  90: 1
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${cumulative_endtime}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3} 
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 3000  90: 1

    ${status}=    get command response from 2030 server    
    Log    ${status}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    Log    ${controll_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Find Difference And Check Result in Range   ${controll_1}[1][2]     ${controll_1}[2][3]     ${19}   ${21}

