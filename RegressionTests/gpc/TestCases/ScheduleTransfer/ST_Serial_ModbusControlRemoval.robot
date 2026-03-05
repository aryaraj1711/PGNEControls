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

${config_SchTransfer_controlRemoval}             ${scheduleTransferFilesDir}/ScheduleTransfer_chargeLimit_ctrlRemoval_serial.xml


###  2030.5 Server config files  ####
${2030_5_controlRemoval}                              ${scheduleTransferDbDir}/2030_5_serverConfig_ctrlRemoval.xml
${2030_5_controlRemoval_noDefault}                    ${scheduleTransferDbDir}/2030_5_serverConfig_OnlyScheduledCtrl.xml

###  2030.5 Server Schedule controls  ###
${2030_5_controlRemoval_scheduledCtrl}                ${scheduleTransferDbDir}/2030_5_scheduledCtrl_ctrlRemoval.xml
${2030_5_controlRemoval_scheduledCtrl_2}                ${scheduleTransferDbDir}/2030_5_scheduledCtrl_ctrlRemoval_2.xml


*** Keywords ***
get response to 2030.5 server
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
        Run Keyword if  "${mrid}" == "${subject}"    get status from response to 2030.5 server
        # ...   AND   get status and time from parsed xml
    END
    log     ${final_pointlist}
    [return]     ${final_pointlist}

get status from response to 2030.5 server
    ${status}=    Get Element Text    ${element}    status 
    Append to list    ${final_pointlist}    ${status}

subscribe to mqtt topics
    ${Schedule_list}=    MQTTLibrary.Subscribe    topic=/1/v1/models/29346/instances/0  qos=${0}  timeout=${0}    limit=${1}
    ${default_list}=    MQTTLibrary.Subscribe     topic=/1/v1/models/29346/instances/1  qos=${0}  timeout=${0}    limit=${1}
    ${active_list}=    MQTTLibrary.Subscribe      topic=/1/v1/models/29346/instances/2  qos=${0}  timeout=${0}    limit=${1}
    set test variable      ${Schedule_list}
    set test variable      ${default_list}
    set test variable      ${active_list}

verify the time offsets when multiple controls are populated in modbus
    [Arguments]    ${json}     ${Ctrl_body_index}        ${ref_time}     ${CtrlStartTime1}         ${CtrlStartTime2}         ${Ctrlduration2}
    ${control_body}=    Get From Dictionary    ${json}    ControlBody
    ${calc_offset_1}=     Evaluate    ${CtrlStartTime1}-${ref_time}
    ${calc_offset_2}=     Evaluate    ${CtrlStartTime2}-${ref_time}
    ${calc_offset_3}=     Evaluate    ${CtrlStartTime2}+${Ctrlduration2}-${ref_time}
    ${expected_time_offset_li}=     Create List    ${calc_offset_1}     ${calc_offset_1}    ${calc_offset_2}    ${calc_offset_3}

    ${timeoffset_list_from_ctrlBody}=     Create List    ${control_body[${Ctrl_body_index}]['TimeOffset']}      ${control_body[${Ctrl_body_index}+1]['TimeOffset']}       ${control_body[${Ctrl_body_index}+2]['TimeOffset']}       ${control_body[${Ctrl_body_index}+3]['TimeOffset']}

    Should be Equal         ${expected_time_offset_li}          ${timeoffset_list_from_ctrlBody}

****Test Cases****
Ieee2030-ST-Serial_ScheduledControlA_RemoveControlFromControlList
    [tags]    template_ieee20305sx_modbusmx            x_schedule_transfer      x_modbus_serial            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_controlRemoval}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport}
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_SchTransfer_controlRemoval}    ${testdevice_comport}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    post teardown actions

    ${ctrl_duration}=       Set Variable            ${60}       
    ${currtime}=    get current time from server
    Sleep    2s
    Schedule controls in server db file for start time in epoc and duration    ${2030_5_controlRemoval_scheduledCtrl}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${mrid_1}=       get Tag Value In Config    ${2030_5_controlRemoval_scheduledCtrl}    mRID
    ${response}=   get response to 2030.5 server    ${mrid_1}
    Should Be Equal         ${response}[0]       1
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]       96: 2000    90: 1    90: 0
    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
    
    delete Element      /DERControlList/Control1     Control1    /DERControlList/Control1/1
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${Schedule_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2] 
    #number of points becomes 0 after deletion

    ${response}=   get response to 2030.5 server    ${mrid_1}
    Should Be Equal         ${response}[1]       6
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[1][6]
 
Ieee2030-ST-Serial_ScheduledControlA_RemoveControlListFromDerProgram
    [tags]    template_ieee20305sx_modbusmx            x_schedule_transfer      x_modbus_serial            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_controlRemoval}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport}
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_SchTransfer_controlRemoval}    ${testdevice_comport}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    post teardown actions

    ${ctrl_duration}=       Set Variable            ${60}       
    ${currtime}=    get current time from server
    Sleep    2s
    Schedule controls in server db file for start time in epoc and duration    ${2030_5_controlRemoval_scheduledCtrl}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${mrid_1}=       get Tag Value In Config    ${2030_5_controlRemoval_scheduledCtrl}    mRID
    ${response}=   get response to 2030.5 server    ${mrid_1}
    Should Be Equal         ${response}[0]       1
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]     96: 2000    90: 1    90: 0

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}

    Update resource in 2030.5 server to NULL    /DERProgramList/program1/1    DERControlListLink
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]     #number of points becomes 0 after deletion

    ${response}=   get response to 2030.5 server    ${mrid_1}
    Should Be Equal         ${response}[1]       6
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[1][6]

Ieee2030-ST-Serial_ScheduledControlA_RemoveDerProgramFromDerProgramList
    [tags]    template_ieee20305sx_modbusmx            x_schedule_transfer      x_modbus_serial            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_controlRemoval}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport}
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_SchTransfer_controlRemoval}    ${testdevice_comport}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    post teardown actions

    ${ctrl_duration}=       Set Variable            ${60}       
    ${currtime}=    get current time from server
    Sleep    2s
    Schedule controls in server db file for start time in epoc and duration    ${2030_5_controlRemoval_scheduledCtrl}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${mrid_1}=       get Tag Value In Config    ${2030_5_controlRemoval_scheduledCtrl}    mRID
    ${response}=   get response to 2030.5 server    ${mrid_1}
    Should Be Equal         ${response}[0]       1
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 2000    90: 1    90: 0

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
    
    delete Element      /DERProgramList/program1     program1    /DERProgramList/program1/1

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]         #number of points becomes 0 after deletion
 
    ${response}=   get response to 2030.5 server    ${mrid_1}
    Should Be Equal         ${response}[1]       6
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[1][6]
 
Ieee2030-ST-Serial_ScheduledControlA_RemoveDerProgramListfromFSA
    [tags]    template_ieee20305sx_modbusmx            x_schedule_transfer      x_modbus_serial            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_controlRemoval}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport}
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_SchTransfer_controlRemoval}    ${testdevice_comport}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    post teardown actions

    ${ctrl_duration}=       Set Variable            ${60}       
    ${currtime}=    get current time from server
    Sleep    2s
    Schedule controls in server db file for start time in epoc and duration    ${2030_5_controlRemoval_scheduledCtrl}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${mrid_1}=       get Tag Value In Config    ${2030_5_controlRemoval_scheduledCtrl}    mRID
    ${response}=   get response to 2030.5 server    ${mrid_1}
    Should Be Equal         ${response}[0]       1
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]      96: 2000    90: 1    90: 0

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}

    Update resource in 2030.5 server to NULL    /FunctionSetAssignmentsList/fsa1/1    DERProgramListLink

    ${fsa_poll_count}=    Get Pollcount Of Resource    /FunctionSetAssignmentsList/fsa1
    Wait Until Keyword Succeeds    20x    1s    Poll Count Changed    ${fsa_poll_count}     /FunctionSetAssignmentsList/fsa1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]  

    ${response}=   get response to 2030.5 server    ${mrid_1}
    Should Be Equal         ${response}[1]       6
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[1][6]  
    
Ieee2030-ST-Serial_ScheduledControlA_RemoveControlFromControlList-AfterControlStarted
    [tags]    template_ieee20305sx_modbusmx            x_schedule_transfer      x_modbus_serial            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_controlRemoval}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport}
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_SchTransfer_controlRemoval}    ${testdevice_comport}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    post teardown actions

    ${ctrl_duration}=       Set Variable            ${60}       
    ${currtime}=    get current time from server
    Sleep    2s
    Schedule controls in server db file for start time in epoc and duration    ${2030_5_controlRemoval_scheduledCtrl}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${mrid_1}=       get Tag Value In Config    ${2030_5_controlRemoval_scheduledCtrl}    mRID
    ${response}=   get response to 2030.5 server    ${mrid_1}
    Should Be Equal         ${response}[0]       1
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]      96: 2000    90: 1    90: 0

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
             
    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${timeinterval1}

    ${response}=   get response to 2030.5 server    ${mrid_1}
    Should Be Equal         ${response}[1]       2
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[1][2]

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]      96: 2000    90: 1
     
    delete Element      /DERControlList/Control1     Control1    /DERControlList/Control1/1

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]      96: 6000    90: 1

    ${response}=   get response to 2030.5 server    ${mrid_1}
    Should Be Equal         ${response}[2]       6
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[2][6]

Ieee2030-ST-Serial_ScheduledControlA_RemoveCtrlFromCtrlList-ControlStarted-NoDefaultPresent
    [tags]    template_ieee20305sx_modbusmx            x_schedule_transfer      x_modbus_serial            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_controlRemoval_noDefault}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport}
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_SchTransfer_controlRemoval}    ${testdevice_comport}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    post teardown actions

    ${ctrl_duration}=       Set Variable            ${60}       
    ${currtime}=    get current time from server
    Sleep    2s
    Schedule controls in server db file for start time in epoc and duration    ${2030_5_controlRemoval_scheduledCtrl}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${mrid_1}=       get Tag Value In Config    ${2030_5_controlRemoval_scheduledCtrl}    mRID
    ${response}=   get response to 2030.5 server    ${mrid_1}
    Should Be Equal         ${response}[0]       1
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]      96: 2000    90: 1    90: 0

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
                  

    Wait Until Keyword Succeeds   30x   1s  wait until time reaches    ${timeinterval1}

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]      96: 2000    90: 1          

    delete Element      /DERControlList/Control1     Control1    /DERControlList/Control1/1

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]      90: 0         #default control is not present

Ieee2030-ST-Serial_ScheduledControlA_RemoveControlFunction-WaitForNextPoll-AddBackControl
    [tags]    template_ieee20305sx_modbusmx            x_schedule_transfer      x_modbus_serial            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_controlRemoval}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport}
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file    ${config_SchTransfer_controlRemoval}    ${testdevice_comport}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    post teardown actions

    ${ctrl_duration}=       Set Variable            ${60}       
    ${currtime}=    get current time from server
    Sleep    2s
    Schedule controls in server db file for start time in epoc and duration    ${2030_5_controlRemoval_scheduledCtrl}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${mrid_1}=       get Tag Value In Config    ${2030_5_controlRemoval_scheduledCtrl}    mRID
    ${response}=   get response to 2030.5 server    ${mrid_1}
    Should Be Equal         ${response}[0]       1
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]      96: 2000    90: 1    90: 0

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}
         
    delete Element      /DERControlList/Control1     Control1    /DERControlList/Control1/1
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]                 #number of points becomes 0 after deletion
    ${response}=   get response to 2030.5 server    ${mrid_1}
    Should Be Equal         ${response}[1]       6
    ${controll_1}=    get response and response time from mrid    ${mrid_1}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[1][6]

    ${ctrl_duration_2}=       Set Variable            ${60}       
    ${currtime_2}=    get current time from server

    Schedule controls in server db file for start time in epoc and duration    ${2030_5_controlRemoval_scheduledCtrl}    ${currtime_2}    ${30}     ${ctrl_duration_2}

    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration_2}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[3]      96: 2000    90: 1    90: 0

    ${mrid_2}=       get Tag Value In Config    ${2030_5_controlRemoval_scheduledCtrl}    mRID
    ${response}=   get response to 2030.5 server    ${mrid_2}
    Should Be Equal         ${response}[2]       1
    ${controll_2}=    get response and response time from mrid    ${mrid_2}
    ${ctrl_rcv_time}=       Convert To Integer   ${controll_2}[2][1]

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offset of specific control poulated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime}        ${ctrl_duration}    
    Verify the stop time populated in modbus      ${samplejson}       ${cumulative_endtime}        

Ieee2030-ST-Serial_DefaultControlD_RemoveDefaultDerControlFromDerProgram
    [tags]    template_ieee20305sx_modbusmx            x_schedule_transfer      x_modbus_serial            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_controlRemoval}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport}
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file       ${config_SchTransfer_controlRemoval}    ${testdevice_comport}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    post teardown actions
    
    ${mrid_def_ctrl}=       Get Element Text      ${2030_5_controlRemoval}      ./DefaultDERControl/mRID
    ${expected_ctrl_val}=       Set Variable     ${6000}

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]      96: ${expected_ctrl_val}   
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]      96: ${expected_ctrl_val}    90: 1    

    Update resource in 2030.5 server to NULL    /DERProgramList/program1/1    DefaultDERControlLink
   
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[1]    

Ieee2030-ST-Serial_DefaultControlD_RemoveDerProgramFromDerProgramList
    [tags]    template_ieee20305sx_modbusmx            x_schedule_transfer      x_modbus_serial            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_controlRemoval}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport}
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file       ${config_SchTransfer_controlRemoval}    ${testdevice_comport}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    post teardown actions

    ${expected_ctrl_val}=       Set Variable     ${6000}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]      96: ${expected_ctrl_val}   
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]      96: ${expected_ctrl_val}    90: 1  

    delete Element      /DERProgramList/program1     program1    /DERProgramList/program1/1

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[1] 

Ieee2030-ST-Serial_DefaultControlD_RemoveDerProgramListfromFSA
    [tags]    template_ieee20305sx_modbusmx            x_schedule_transfer      x_modbus_serial            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_controlRemoval}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport}
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file       ${config_SchTransfer_controlRemoval}    ${testdevice_comport}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    post teardown actions

    ${expected_ctrl_val}=       Set Variable     ${6000}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${1}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${1}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]      96: ${expected_ctrl_val}   
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]      96: ${expected_ctrl_val}    90: 1

    Update resource in 2030.5 server to NULL    /FunctionSetAssignmentsList/fsa1/1    DERProgramListLink

    ${fsa_poll_count}=    Get Pollcount Of Resource    /FunctionSetAssignmentsList/fsa1
    Wait Until Keyword Succeeds    20x    1s    Poll Count Changed    ${fsa_poll_count}     /FunctionSetAssignmentsList/fsa1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[1]

Ieee2030-ST-Serial_ScheduledControlAandB_RemoveDerProgramListfromFSA
    [tags]    template_ieee20305sx_modbusmx            x_schedule_transfer      x_modbus_serial            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_controlRemoval}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess    comport=${simulator_comport}
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt       enable_serial=enabled     comPort=${simulator_comport}
    ...    AND    Set 2030.5 ip and comport in configuration file       ${config_SchTransfer_controlRemoval}    ${testdevice_comport}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    post teardown actions

    ${ctrl_duration}=       Set Variable            ${30}       
    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Sleep    2s
    Schedule controls in server db file for start time in epoc and duration    ${2030_5_controlRemoval_scheduledCtrl}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlstarttime1}    ${controlstarttime}
    ${controlEndTime_1}=    Evaluate    ${controlstarttime1}+${ctrl_duration}

    Schedule controls in server db file for start time in epoc and duration    ${2030_5_controlRemoval_scheduledCtrl_2}    ${currtime}    ${60}     ${ctrl_duration}
    Set local Variable    ${controlstarttime2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlstarttime2}+${ctrl_duration}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${mrid_1}=       get Tag Value In Config    ${2030_5_controlRemoval_scheduledCtrl}    mRID
    ${response_1}=   get response to 2030.5 server    ${mrid_1}
    ${controll_1}=    get response and response time from mrid    ${mrid_1}

    ${mrid_2}=       get Tag Value In Config    ${2030_5_controlRemoval_scheduledCtrl_2}    mRID
    ${response_2}=   get response to 2030.5 server    ${mrid_2}
    ${controll_2}=    get response and response time from mrid    ${mrid_1}

    ${ctrl_rcv_time}=       Convert To Integer   ${controll_1}[0][1]

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]     96: 2000    90: 1    96: 7000    90: 0

    ${samplejson}=    get model json from Modbus-scheduleTransfer simulator    0
    Verify the start time populated in modbus      ${samplejson}       ${ctrl_rcv_time}
    verify the time offsets when multiple controls are populated in modbus      ${samplejson}        ${0}        ${ctrl_rcv_time}        ${controlstarttime1}        ${controlstarttime2}        ${ctrl_duration}        
    Verify the stop time populated in modbus      ${samplejson}       ${controlEndTime_2}

    Update resource in 2030.5 server to NULL    /FunctionSetAssignmentsList/fsa1/1    DERProgramListLink

    ${fsa_poll_count}=    Get Pollcount Of Resource    /FunctionSetAssignmentsList/fsa1
    Wait Until Keyword Succeeds    20x    1s    Poll Count Changed    ${fsa_poll_count}     /FunctionSetAssignmentsList/fsa1 
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[2]           #number of points becomes 0 after deletion

