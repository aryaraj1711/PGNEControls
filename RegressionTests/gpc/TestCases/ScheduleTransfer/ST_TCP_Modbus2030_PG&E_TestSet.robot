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
...    AND    Setup 2030.5 server    2030.5DockerTag=V3.1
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
${config_AplCharge_opmodmaxlimwAbsorb}                             ${scheduleTransferFilesDir}/config_modbs_2030Agg_ActivepowerlimitCharge_OpModMaxLimWAbsorb.xml
${config_AplCharge_opmodmaxlimwInject}                             ${scheduleTransferFilesDir}/config_modbs_2030Agg_ActivepowerlimitCharge_OpModMaxLimWInject.xml
${config_AplCharge_opmodmaxlimwInject_FDTrue}                      ${scheduleTransferFilesDir}/config_modbs_2030Agg_ActivepowerlimitCharge_OpModMaxLimWInject_FDEna.xml

${config_blank}                                             ${scheduleTransferFilesDir}/config_blank.xml

#serverconfig
${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_OpModMaxLimWAbsorb_1.xml
${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control2_OpModMaxLimWAbsorb.xml
${db_srv_ScheduleControl_OpModMaxLimWAbsorb_3}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control3_OpModMaxLimWAbsorb.xml
${db_srv_ScheduleControl_OpModMaxLimWAbsorb_4}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control4_OpModMaxLimWAbsorb.xml

${db_srv_ScheduleControl_OpModMaxLimWInject_1}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_OpModMaxLimWInject_1.xml
${db_srv_ScheduleControl_OpModMaxLimWInject_2}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control2_OpModMaxLimWInject.xml
${db_srv_ScheduleControl_OpModMaxLimWInject_3}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control3_OpModMaxLimWInject.xml
${db_srv_ScheduleControl_OpModMaxLimWInject_4}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control4_OpModMaxLimWInject.xml

# ${db_srv_ScheduledControls}                                 ${scheduleTransferDbDir}/serverConfig_directClient_WithoutDefault.xml
# ${db_srv_2program_ScheduledControls}                        ${scheduleTransferDbDir}/serverConfig_directClient_WithoutDefault_twoProgram.xml
# ${db_srv_2program_ScheduledControlDefControl}               ${scheduleTransferDbDir}/serverConfig_directClient_WithDefault_WithSchedule.xml
# ${db_srv_2program_DefaultControls}                          ${scheduleTransferDbDir}/serverConfig_directClient_WithDefault_twoProgram.xml
# ${db_srv_2program_WithProximity_DefaultControls}            ${scheduleTransferDbDir}/serverConfig_directClient_WithDefault_twoProgram_withProximity.xml

${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}                          ${scheduleTransferDbDir}/serverConfig_directClient_Default_OpmodmaxlimWAbsorb_1.xml
${db_srv_DefaultCtrl_opmmodmaxlimwinject}                          ${scheduleTransferDbDir}/serverConfig_directClient_Default_OpmodmaxlimWInject.xml
${db_srv_DefaultCtrl_opmmodmaxlimwinject_1}                          ${scheduleTransferDbDir}/serverConfig_directClient_Default_OpmodmaxlimWInject_plistpoll25.xml

${onlineRecoveryOffset}                         ${20}      #(10 seconds for retry)
${offline_DetectionOffset}                      ${17}      #(10 seconds for retry)#Time for client goes offline after server goes ofline ,: timepollrate-8+offlinetmeout-5+someoffset=20 seconds

${2030.5_docker_path}                           /home/${2030.5_server_username}
${2030_5_rootca}                    /2030.5server/dbs/sat-root.pem
${2030_5_cert}                      /2030.5server/dbs/DC.pem
${2030_5_key}                       /2030.5server/dbs/key.pem

*** Keywords ***
subscribe to mqtt topics
    ${Schedule_list}=    MQTTLibrary.Subscribe    topic=/1/v1/models/29346/instances/0  qos=${0}  timeout=${0}    limit=${1}
    ${default_list}=    MQTTLibrary.Subscribe     topic=/1/v1/models/29346/instances/1  qos=${0}  timeout=${0}    limit=${1}
    ${active_list}=    MQTTLibrary.Subscribe      topic=/1/v1/models/29346/instances/2  qos=${0}  timeout=${0}    limit=${1}
    set test variable      ${Schedule_list}
    set test variable      ${default_list}
    set test variable      ${active_list}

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

PG&E-ST_2030_Modbus-CtrlExecutionTest1
    [Documentation]    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx1    x_schedule_transfer    template_all    pge_testSet_modbus_st      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    Transfer 2030.5 certs to simulator device
    ...    AND    start 2030.5 server     blank=${1}    rootca=${2030_5_rootca}    certs=${2030_5_cert} ${2030_5_key}    2030.5.docker_tag=V3.1
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 domain and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimwAbsorb}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_passthrough.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    MQTTLibrary.Disconnect
    # ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    Verify Initial List Count In Modbus    ${active_list}    ${Schedule_list}    ${default_list}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}
    Sleep    3s

    # ${pl_poll_count}=    Get pollcount of resource from kalki io    /edev/52921364/fsa/152454709/derp
    # Wait Until Keyword Succeeds    15x    1s    Poll Count Changed    ${pl_poll_count}     /edev/52921364/fsa/152454709/derp

    ${ctrl1_duration}=       Set Variable            ${16}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl2_3gap}=      Set variable       ${5}
    ${start_offset}=       Set Variable            ${15}


    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl2_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl2_duration}+${ctrl2_3gap}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_3}    ${currtime}    ${start_offset}    ${ctrl3_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl3_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_3}    mRID

    # ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    # Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    13x    1s    Length should be      ${active_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${2} 

    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 1000  90: 1
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 3000  90: 1  96: 2000    90: 0    96: 3000     90: 1    90: 0 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[1]    96: 1000
    
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Check for schedule control response     ${mrid_3}     ${1}          #received
    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 3000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed1}=    evaluate    int(${resptime})
    Check for schedule control response     ${mrid_1}     ${2}          #started

    Wait Until Keyword Succeeds   18x   1s  wait until time reaches    ${controlStratTime_2}      #${ctrl1_duration} times retry
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: 2000  90: 1 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    Check for schedule control response     ${mrid_2}     ${2}          #started
    
    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_2}   #${ctrl2_duration} =20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    96: 1000  90: 1 
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2}

    Wait Until Keyword Succeeds   6x   1s  wait until time reaches    ${controlStratTime_3}   #${ctrl2_3gap} =20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${6}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[5]    96: 3000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_superseed1} < ${deftime_superseed2}
    Check for schedule control response     ${mrid_3}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_3}       #${ctrl3_duration} with some offsets added
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${7}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[6]    96: 1000   90: 1
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    Should Contain Client default Response     2       #def ctrl started
    Should Be True    ${deftime_start2} < ${resptime}

PG&E-ST_2030_Modbus-CtrlExecutionTest2
    [Documentation]    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimwAbsorb}    Node_1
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

    Verify Initial List Count In Modbus    ${active_list}    ${Schedule_list}    ${default_list}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${ctrl1_duration}=       Set Variable            ${16}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl4_duration}=       Set Variable            ${10}

    ${ctrl4Startoffset_afterctrl2}=      Set variable       ${5}
    ${ctrl2_3gap}=      Set variable       ${20}
    ${start_offset}=       Set Variable            ${15}


    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl2_duration}
    ${start_offset_for_ctrl4}=   Evaluate   ${start_offset}+${ctrl4Startoffset_afterctrl2}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl2_duration}+${ctrl2_3gap}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_3}    ${currtime}    ${start_offset}    ${ctrl3_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl3_duration}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_4}    ${currtime}    ${start_offset_for_ctrl4}    ${ctrl4_duration}
    Set local Variable    ${controlStratTime_4}    ${controlstarttime}
    ${controlEndTime_4}=   Evaluate   ${controlStratTime_4}+${ctrl4_duration}
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_3}    mRID
    ${mrid_4}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_4}    mRID

    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${2} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 3000  90: 1  96: 2000    96: 1500    90: 0    96: 3000     90: 1    90: 0 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[1]    96: 1000  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 1000  90: 1
     
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Check for schedule control response     ${mrid_3}     ${1}          #received
    Check for schedule control response     ${mrid_4}     ${1}          #received

    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 3000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed1}=    evaluate    int(${resptime})
    Check for schedule control response     ${mrid_1}     ${2}          #started

    Wait Until Keyword Succeeds   18x   1s  wait until time reaches    ${controlStratTime_2}      #${ctrl1_duration} times retry
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: 2000  90: 1 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    Check for schedule control response     ${mrid_2}     ${2}          #started
    
    Wait Until Keyword Succeeds   6x   1s  wait until time reaches    ${controlStratTime_4}   #${ctrl4Startoffset_afterctrl2} =5x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    96: 1500  90: 1 
    Check for schedule control response     ${mrid_2}     ${7}          #superseeded
    Check for schedule control response     ${mrid_4}     ${2}          #superseeded

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_4}   #${ctrl4_duration} =10x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${6}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[5]    96: 1000  90: 1 
    Check for schedule control response     ${mrid_4}     ${3}          #ended
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2}

    Wait Until Keyword Succeeds   16x   1s  wait until time reaches    ${controlStratTime_3}   #${ctrl2_3gap}-(${ctrl4Startoffset_afterctrl2})=15x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${7}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[6]    96: 3000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_superseed1} < ${deftime_superseed2}
    Check for schedule control response     ${mrid_3}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_3}       #${ctrl3_duration} with some offsets added
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${8}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[7]    96: 1000   90: 1
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    Should Contain Client default Response     2       #def ctrl started
    Should Be True    ${deftime_start2} < ${resptime}

PG&E-ST_2030_Modbus-CtrlExecutionTest3
    [Documentation]    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimwAbsorb}    Node_1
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

    Verify Initial List Count In Modbus    ${active_list}    ${Schedule_list}    ${default_list}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${ctrl1_duration}=       Set Variable            ${25}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl2_3gap}=      Set variable       ${15}
    ${start_offset}=       Set Variable            ${15}     

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl2_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl2_duration}+${ctrl2_3gap}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_3}    ${currtime}    ${start_offset}    ${ctrl3_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl3_duration}


    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_3}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${active_list}     ${2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${default_list}     ${2} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 3000  90: 1  96: 2000    90: 0    96: 3000     90: 1    90: 0 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[1]    96: 1000  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 1000  90: 1

    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Check for schedule control response     ${mrid_3}     ${1}          #received
    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})

    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 3000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseeded1}=    evaluate    int(${resptime})
    Check for schedule control response     ${mrid_1}     ${2}          #started

    #cancelling 2nd control after 1st control start
    Update resource in 2030.5 server    /DERControlList/Control1/2    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Check for schedule control response     ${mrid_2}     ${6}          #cancelled

    Wait Until Keyword Succeeds   26x   1s  wait until time reaches    ${controlEndTime_1}      #${ctrl1_duration} times retry
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: 1000  90: 1 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2}

    Wait Until Keyword Succeeds   26x   1s  wait until time reaches    ${controlStratTime_3}   #${ctrl2_3gap}+${ctrl2_duration} =25x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    96: 3000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseeded2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_superseeded1} < ${deftime_superseeded2}
    Check for schedule control response     ${mrid_3}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_3}       #${ctrl3_duration} with some offsets added
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${6}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[5]    96: 1000   90: 1
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    Should Contain Client default Response     2       #def ctrl started
    Should Be True    ${deftime_start2} < ${resptime}

PG&E-ST_2030_Modbus-CtrlExecutionTest4
    [Documentation]    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimwAbsorb}    Node_1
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

    Verify Initial List Count In Modbus    ${active_list}    ${Schedule_list}    ${default_list}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${ctrl1_duration}=       Set Variable            ${16}
    ${ctrl2_duration}=       Set Variable            ${25}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl2_3gap}=      Set variable       ${15}
    ${Canceloffset_afterctrl2start}=      Set variable       ${5}
    ${start_offset}=       Set Variable            ${15}


    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl2_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl2_duration}+${ctrl2_3gap}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_3}    ${currtime}    ${start_offset}    ${ctrl3_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl3_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_3}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${2} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 3000  90: 1  96: 2000    90: 0    96: 3000     90: 1    90: 0 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[1]    96: 1000  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 1000  90: 1
    
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Check for schedule control response     ${mrid_3}     ${1}          #received
    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 3000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed1}=    evaluate    int(${resptime})
    Check for schedule control response     ${mrid_1}     ${2}          #started

    Wait Until Keyword Succeeds   18x   1s  wait until time reaches    ${controlStratTime_2}      #${ctrl1_duration} times retry
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: 2000  90: 1 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    Check for schedule control response     ${mrid_2}     ${2}          #started

    #cancelling 2nd control after 2nd control start
    ${CancelTime}=     Evaluate     ${controlStratTime_2}+${Canceloffset_afterctrl2start}
    Wait Until Keyword Succeeds   6x   1s  wait until time reaches    ${CancelTime}      #${Canceloffset_afterctrl2start}= 5x times retry
    Update resource in 2030.5 server    /DERControlList/Control1/2    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    3x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    96: 1000  90: 1 
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2}
    Check for schedule control response     ${mrid_2}     ${6}          #cancelled
    
    #3RD CTRL START
    Wait Until Keyword Succeeds   36x   1s  wait until time reaches    ${controlStratTime_3}   #${ctrl2_3gap}+${ctrl2_duration}-Canceloffset_afterctrl2start  =20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${6}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[5]    96: 3000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_superseed1} < ${deftime_superseed2}
    Check for schedule control response     ${mrid_3}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_3}       #${ctrl3_duration} with some offsets added
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${7}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[6]    96: 1000   90: 1
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    Should Contain Client default Response     2       #def ctrl started
    Should Be True    ${deftime_start2} < ${resptime}

PG&E-ST_2030_Modbus-CtrlExecutionTest5
    [Documentation]    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf similar env of test2
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimwAbsorb}    Node_1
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

    Verify Initial List Count In Modbus    ${active_list}    ${Schedule_list}    ${default_list}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
    ${ctrl1_duration}=       Set Variable            ${25}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl4_duration}=       Set Variable            ${10}

    ${ctrl4Startoffset_afterctrl2}=      Set variable       ${5}
    ${Cancel4_offset_afterctrl2start}=      Set variable       ${10}
    ${ctrl2_3gap}=      Set variable       ${20}
    ${start_offset}=       Set Variable            ${15}


    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl2_duration}
    ${start_offset_for_ctrl4}=   Evaluate   ${start_offset}+${ctrl4Startoffset_afterctrl2}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl2_duration}+${ctrl2_3gap}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_3}    ${currtime}    ${start_offset}    ${ctrl3_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl3_duration}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_4}    ${currtime}    ${start_offset_for_ctrl4}    ${ctrl4_duration}
    Set local Variable    ${controlStratTime_4}    ${controlstarttime}
    ${controlEndTime_4}=   Evaluate   ${controlStratTime_4}+${ctrl4_duration}
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_3}    mRID
    ${mrid_4}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_4}    mRID

    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${2} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 3000  90: 1  96: 2000    96: 1500    90: 0    96: 3000     90: 1    90: 0 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[1]    96: 1000  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 1000  90: 1
     
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Check for schedule control response     ${mrid_3}     ${1}          #received
    Check for schedule control response     ${mrid_4}     ${1}          #received

    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 3000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed1}=    evaluate    int(${resptime})
    Check for schedule control response     ${mrid_1}     ${2}          #started

    #CANCEL CTRL4 AFTER CTRL1 START
    ${CancelTime}=     Evaluate     ${controlStratTime_1}+${Cancel4_offset_afterctrl2start}
    Wait Until Keyword Succeeds   11x   1s  wait until time reaches    ${CancelTime}      #${Cancel4_offset_afterctrl2start}= 5x times retry
    Update resource in 2030.5 server    /DERControlList/Control1/4    EventStatus_currentStatus    2     
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Check for schedule control response     ${mrid_4}     ${6}          #cancelled

    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStratTime_2}      #${ctrl1_duration} -${Cancel4_offset_afterctrl2start} = 15times retry
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: 2000  90: 1 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    Check for schedule control response     ${mrid_2}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_2}   #${ctrl4_duration} =10x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    96: 1000  90: 1 
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2}

    Wait Until Keyword Succeeds   22x   1s  wait until time reaches    ${controlStratTime_3}   #${ctrl2_3gap}=20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${6}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[5]    96: 3000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_superseed1} < ${deftime_superseed2}
    Check for schedule control response     ${mrid_3}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_3}       #${ctrl3_duration} with some offsets added
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${7}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[6]    96: 1000   90: 1
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    Should Contain Client default Response     2       #def ctrl started
    Should Be True    ${deftime_start2} < ${resptime}

PG&E-ST_2030_Modbus-CtrlExecutionTest6
    [Documentation]    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf   reference from test2
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimwAbsorb}    Node_1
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

    Verify Initial List Count In Modbus    ${active_list}    ${Schedule_list}    ${default_list}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]

    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwabsorb}

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    ${ctrl1_duration}=       Set Variable            ${16}
    ${ctrl2_duration}=       Set Variable            ${30}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl4_duration}=       Set Variable            ${30}

    ${ctrl4Startoffset_afterctrl2}=      Set variable       ${5}
    ${ctrl2_3gap}=      Set variable       ${20}
    ${start_offset}=       Set Variable            ${15}
    ${Canceloffset_afterctrl4start}=      Set variable       ${5}

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl2_duration}
    ${start_offset_for_ctrl4}=   Evaluate   ${start_offset}+${ctrl4Startoffset_afterctrl2}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl2_duration}+${ctrl2_3gap}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_3}    ${currtime}    ${start_offset}    ${ctrl3_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl3_duration}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_4}    ${currtime}    ${start_offset_for_ctrl4}    ${ctrl4_duration}
    Set local Variable    ${controlStratTime_4}    ${controlstarttime}
    ${controlEndTime_4}=   Evaluate   ${controlStratTime_4}+${ctrl4_duration}
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_3}    mRID
    ${mrid_4}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWAbsorb_4}    mRID

    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${2} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    96: 3000  90: 1  96: 2000    96: 1500    90: 0    96: 3000     90: 1    90: 0 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[1]    96: 1000  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    96: 1000  90: 1
     
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Check for schedule control response     ${mrid_3}     ${1}          #received
    Check for schedule control response     ${mrid_4}     ${1}          #received

    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStratTime_1}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    96: 3000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed1}=    evaluate    int(${resptime})
    Check for schedule control response     ${mrid_1}     ${2}          #started

    Wait Until Keyword Succeeds   18x   1s  wait until time reaches    ${controlStratTime_2}      #${ctrl1_duration} times retry
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    96: 2000  90: 1 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    Check for schedule control response     ${mrid_2}     ${2}          #started
    
    Wait Until Keyword Succeeds   6x   1s  wait until time reaches    ${controlStratTime_4}   #${ctrl4Startoffset_afterctrl2} =5x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    96: 1500  90: 1 
    Check for schedule control response     ${mrid_2}     ${7}          #superseeded
    Check for schedule control response     ${mrid_4}     ${2}          #superseeded

    #cancelling 4th control after 4th control start
    ${CancelTime}=     Evaluate     ${controlStratTime_4}+${Canceloffset_afterctrl4start}
    Wait Until Keyword Succeeds   6x   1s  wait until time reaches    ${CancelTime}      #${Canceloffset_afterctrl4start}= 5x times retry
    Update resource in 2030.5 server    /DERControlList/Control1/4    EventStatus_currentStatus    2
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    3x    1s    Length should be      ${active_list}     ${6}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[5]    96: 2000  90: 1 
    Check for schedule control response     ${mrid_4}     ${6}          #cancelled
    Check for schedule control response     ${mrid_2}     ${15}          #resumed

    Wait Until Keyword Succeeds   21x   1s  wait until time reaches    ${controlEndTime_2}   #${ctrl2_duration}-ctrl4Startoffset_afterctrl2-${Canceloffset_afterctrl4start} =10x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${7}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[6]    96: 1000  90: 1 
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2}

    Wait Until Keyword Succeeds   21x   1s  wait until time reaches    ${controlStratTime_3}   #${ctrl2_3gap}=20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${8}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[7]    96: 3000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_superseed1} < ${deftime_superseed2}
    Check for schedule control response     ${mrid_3}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_3}       #${ctrl3_duration} with some offsets added
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${9}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[8]    96: 1000   90: 1
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    Should Contain Client default Response     2       #def ctrl started
    Should Be True    ${deftime_start2} < ${resptime}

########MaxlIMWINJECT TC starts here############
#simialar to tc 7   
PG&E-ST_2030_Modbus-CtrlExecutionTest7
    [Documentation]    This testcase simulates offline by making KIOGateway to external server connection down.Link:https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwinject}
    ...    AND    Set 2030 Server Service Unavailable
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimwInject}    Node_1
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

    ${ctrl1_duration}=       Set Variable            ${15}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl2_3gap}=      Set variable       ${5}
    ${start_offset}=       Set Variable            ${35}
    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl2_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl2_duration}+${ctrl2_3gap}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    ${currtime}    ${start_offset}    ${ctrl3_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl3_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    mRID

    Sleep     5s   #for modbus initial zero writes
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]   
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    
    
    Set 2030 Server Service Available
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    97: 2000  90: 1  97: 3000    90: 0    97: 2000     90: 1    90: 0 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[1]    97: 1000  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    97: 1000  90: 1

    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Check for schedule control response     ${mrid_3}     ${1}          #received
    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStratTime_1}   #initial start_offset
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    97: 2000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed1}=    evaluate    int(${resptime})
    Check for schedule control response     ${mrid_1}     ${2}          #started

    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStratTime_2}      #${ctrl1_duration}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    97: 3000  90: 1 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    Check for schedule control response     ${mrid_2}     ${2}          #started
    
    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_2}   #${ctrl2_duration} =20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    97: 1000  90: 1 
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2}

    Wait Until Keyword Succeeds   6x   1s  wait until time reaches    ${controlStratTime_3}   #${ctrl2_3gap} =20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${6}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[5]    97: 2000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_superseed1} < ${deftime_superseed2}
    Check for schedule control response     ${mrid_3}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_3}       #${ctrl3_duration} with some offsets added
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${7}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[6]    97: 1000   90: 1
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    Should Contain Client default Response     2       #def ctrl started
    Should Be True    ${deftime_start2} < ${resptime}

PG&E-ST_2030_Modbus-CtrlExecutionTest8
    [Documentation]     This testcase simulates offline by making KIOGateway to external server connection down.Link:https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwinject}
    ...    AND    Set 2030 Server Service Unavailable
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimwInject}    Node_1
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

    ${ctrl1_duration}=       Set Variable            ${30}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl2_3gap}=      Set variable       ${5}
    ${start_offset}=       Set Variable            ${15}
    ${online_inducing_OffsetAfterctrl1_start}=       Set Variable            ${5}
    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl2_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl2_duration}+${ctrl2_3gap}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    ${currtime}    ${start_offset}    ${ctrl3_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl3_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    mRID

    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStratTime_1}      # ${start_offset} INITIAL=17X
    Sleep     ${online_inducing_OffsetAfterctrl1_start}
    Set 2030 Server Service Available

    Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${2} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    97: 2000  90: 1  97: 3000    90: 0    97: 2000     90: 1    90: 0 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[1]    97: 1000  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    97: 2000  90: 1
    
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Check for schedule control response     ${mrid_3}     ${1}          #received
    Should Contain Client default Response     1
    Check for schedule control response     ${mrid_1}     ${2}          #started

    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStratTime_2}      #${ctrl1_duration}-${online_inducing_OffsetAfterctrl1_start}  times retry
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    97: 3000  90: 1 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    Check for schedule control response     ${mrid_2}     ${2}          #started
    
    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_2}   #${ctrl2_duration} =20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    97: 1000  90: 1 
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})

    Wait Until Keyword Succeeds   6x   1s  wait until time reaches    ${controlStratTime_3}   #${ctrl2_3gap} =20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    97: 2000  90: 1 
    Should Contain Client default Response     7       #superseeded
    Check for schedule control response     ${mrid_3}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_3}       #${ctrl3_duration} with some offsets added
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${6}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[5]    97: 1000   90: 1
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    Should Contain Client default Response     2       #def ctrl started
    Should Be True    ${deftime_start1} < ${resptime}

PG&E-ST_2030_Modbus-CtrlExecutionTest9
    [Documentation]    This testcase simulates offline by making KIOAggregator to GAteWay client connection down.Link:https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwinject}
    ...    AND    setup portForwarder
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplCharge_opmodmaxlimwInject}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    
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

    ${ctrl1_duration}=       Set Variable            ${15}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl2_3gap}=      Set variable       ${5}
    ${start_offset}=       Set Variable            ${35}
    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl2_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl2_duration}+${ctrl2_3gap}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    ${currtime}    ${start_offset}    ${ctrl3_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl3_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    mRID

    Sleep     5s   #for modbus initial zero writes
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]   
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    
    
    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000   
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    97: 2000  90: 1  97: 3000    90: 0    97: 2000     90: 1    90: 0 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[1]    97: 1000  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    97: 1000  90: 1

    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Check for schedule control response     ${mrid_3}     ${1}          #received
    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStratTime_1}   #initial start_offset
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    97: 2000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed1}=    evaluate    int(${resptime})
    Check for schedule control response     ${mrid_1}     ${2}          #started

    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStratTime_2}      #${ctrl1_duration}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    97: 3000  90: 1 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    Check for schedule control response     ${mrid_2}     ${2}          #started
    
    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_2}   #${ctrl2_duration} =20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    97: 1000  90: 1 
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2}

    Wait Until Keyword Succeeds   6x   1s  wait until time reaches    ${controlStratTime_3}   #${ctrl2_3gap} =20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${6}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[5]    97: 2000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_superseed1} < ${deftime_superseed2}
    Check for schedule control response     ${mrid_3}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_3}       #${ctrl3_duration} with some offsets added
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${7}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[6]    97: 1000   90: 1
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    Should Contain Client default Response     2       #def ctrl started
    Should Be True    ${deftime_start2} < ${resptime}

PG&E-ST_2030_Modbus-CtrlExecutionTest10
    [Documentation]    This testcase simulates offline by making KIOAggregator to GAteWay client connection down. Link:https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwinject}
    ...    AND    setup portForwarder
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplCharge_opmodmaxlimwInject}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    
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

    ${ctrl1_duration}=       Set Variable            ${30}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl2_3gap}=      Set variable       ${5}
    ${start_offset}=       Set Variable            ${15}
    ${online_inducing_OffsetAfterctrl1_start}=       Set Variable            ${5}
    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl2_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl2_duration}+${ctrl2_3gap}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    ${currtime}    ${start_offset}    ${ctrl3_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl3_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    mRID

    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStratTime_1}      # ${start_offset} INITIAL=17X
    Sleep     ${online_inducing_OffsetAfterctrl1_start}
    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000

    Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${active_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${2} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    97: 2000  90: 1  97: 3000    90: 0    97: 2000     90: 1    90: 0 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[1]    97: 1000  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    97: 2000  90: 1
    
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Check for schedule control response     ${mrid_3}     ${1}          #received
    Should Contain Client default Response     1
    Check for schedule control response     ${mrid_1}     ${2}          #started

    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStratTime_2}      #${ctrl1_duration}-${online_inducing_OffsetAfterctrl1_start}  times retry
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    97: 3000  90: 1 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    Check for schedule control response     ${mrid_2}     ${2}          #started
    
    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_2}   #${ctrl2_duration} =20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    97: 1000  90: 1 
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})

    Wait Until Keyword Succeeds   6x   1s  wait until time reaches    ${controlStratTime_3}   #${ctrl2_3gap} =20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    97: 2000  90: 1 
    Should Contain Client default Response     7       #superseeded
    Check for schedule control response     ${mrid_3}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_3}       #${ctrl3_duration} with some offsets added
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${6}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[5]    97: 1000   90: 1
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    Should Contain Client default Response     2       #def ctrl started
    Should Be True    ${deftime_start1} < ${resptime}

PG&E-ST_2030_Modbus-CtrlExecutionTest11
    [Documentation]    This testcase simulates offline by making KIOAggregator to GAteWay client connection down.Link:https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwinject}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000   
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplCharge_opmodmaxlimwInject_FDTrue}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    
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

    ${ctrl1_duration}=       Set Variable            ${15}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl2_3gap}=      Set variable       ${24}
    ${start_offset}=       Set Variable            ${35}
    ${offline_startoffset_beforeCtrl1}=       Set Variable            ${3}
    ${recoveryoffset_afterctrl2end}=     Set Variable        ${1}    #Time for client goes offline after server goes ofline ,: timepollrate-8+offlinetmeout-5+someoffset=20 seconds
    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl2_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl2_duration}+${ctrl2_3gap}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    ${currtime}    ${start_offset}    ${ctrl3_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl3_duration}

    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    mRID

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${1}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${1} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    97: 2000  90: 1  97: 3000    90: 0    97: 2000     90: 1    90: 0 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    97: 1000  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    97: 1000  90: 1
    
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Check for schedule control response     ${mrid_3}     ${1}          #received
    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})

    Sleep     ${offline_startoffset_beforeCtrl1}
    #making server offline , wait some time, bring back to  online
    stop portForwarder
    Wait Until Keyword Succeeds   36x   1s  wait until time reaches    ${controlStratTime_1}     #initial start_offset
    Length should be      ${active_list}     ${1}

    Wait Until Keyword Succeeds   16x   1s  wait until time reaches    ${controlStratTime_2}      #${ctrl1_duration}
    Length should be      ${active_list}     ${1}
    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_2}   #${ctrl2_duration} =10x
    Length should be      ${active_list}     ${1}
    Sleep     ${recoveryoffset_afterctrl2end}

    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000
    Wait Until Keyword Succeeds   ${onlineRecoveryOffset}x   1s    Check for schedule control response     ${mrid_1}     ${6}          #cancelled
    Sleep     1s
    Check for schedule control response     ${mrid_2}     ${6}          #cancelled

    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStratTime_3}   #${ctrl2_3gap} =24x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    97: 2000  90: 1 
    Check for schedule control response     ${mrid_3}     ${2}          #started
    Should Contain Client default Response     7       #superseeded

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_3}       #${ctrl3_duration} with some offsets added
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    97: 1000   90: 1
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    Should Contain Client default Response     2       #def ctrl started
    Should Be True    ${deftime_start1} < ${resptime}

PG&E-ST_2030_Modbus-CtrlExecutionTest12
    [Documentation]    This testcase simulates offline by making KIOAggregator to GAteWay client connection down.https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf similar env of test2
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwinject}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000 
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplCharge_opmodmaxlimwInject_FDTrue}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    stop portForwarder
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    ${ctrl1_duration}=       Set Variable            ${35}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl4_duration}=       Set Variable            ${10}

    ${ctrl4Startoffset_afterctrl2}=      Set variable       ${5}
    ${Cancel4_offset_afterctrl2start}=      Set variable       ${10}
    ${ctrl2_3gap}=      Set variable       ${20}
    ${start_offset}=       Set Variable            ${30}
    ${recovery_wait_aftr4thctrlcanceltrigger}=    Set Variable     ${3}

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl2_duration}
    ${start_offset_for_ctrl4}=   Evaluate   ${start_offset}+${ctrl4Startoffset_afterctrl2}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl2_duration}+${ctrl2_3gap}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    ${currtime}    ${start_offset}    ${ctrl3_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl3_duration}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_4}    ${currtime}    ${start_offset_for_ctrl4}    ${ctrl4_duration}
    Set local Variable    ${controlStratTime_4}    ${controlstarttime}
    ${controlEndTime_4}=   Evaluate   ${controlStratTime_4}+${ctrl4_duration}
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    mRID
    ${mrid_4}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_4}    mRID

    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${1}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${1} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    97: 2000  90: 1  97: 3000    97: 1500    90: 0    97: 2000     90: 1    90: 0 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    97: 1000  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    97: 1000  90: 1
     
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Check for schedule control response     ${mrid_3}     ${1}          #received
    Check for schedule control response     ${mrid_4}     ${1}          #received

    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})
    stop portForwarder
    Wait Until Keyword Succeeds   31x   1s  wait until time reaches    ${controlStratTime_1}
    Length should be      ${active_list}     ${1}
    
    #CANCEL CTRL4 AFTER CTRL1 START
    ${CancelTime}=     Evaluate     ${controlStratTime_1}+${Cancel4_offset_afterctrl2start}
    Wait Until Keyword Succeeds   11x   1s  wait until time reaches    ${CancelTime}      #${Cancel4_offset_afterctrl2start}= 5x times retry
    Update resource in 2030.5 server    /DERControlList/Control1/4    EventStatus_currentStatus    2
    Sleep     ${recovery_wait_aftr4thctrlcanceltrigger}


    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000 
    Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    97: 2000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed1}=    evaluate    int(${resptime})
    Check for schedule control response     ${mrid_1}     ${2}          #started
    Check for schedule control response     ${mrid_4}     ${6}          #cancelled

    Wait Until Keyword Succeeds   21x   1s  wait until time reaches    ${controlStratTime_2}      #${ctrl1_duration} -${Cancel4_offset_afterctrl2start}-${recovery_wait_aftr4thctrlcanceltrigger} = 20times retry
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    97: 3000  90: 1 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    Check for schedule control response     ${mrid_2}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_2}   #${ctrl4_duration} =10x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    97: 1000  90: 1 
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2}

    Wait Until Keyword Succeeds   22x   1s  wait until time reaches    ${controlStratTime_3}   #${ctrl2_3gap}=20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    97: 2000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_superseed1} < ${deftime_superseed2}
    Check for schedule control response     ${mrid_3}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_3}       #${ctrl3_duration} with some offsets added
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${6}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[5]    97: 1000   90: 1
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    Should Contain Client default Response     2       #def ctrl started
    Should Be True    ${deftime_start2} < ${resptime}

PG&E-ST_2030_Modbus-CtrlExecutionTest13
    [Documentation]    This testcase simulates offline by making KIOAggregator to GAteWay client connection down.
    ...   AND    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf .
    ...   AND    similar env of test2 is followed
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Setting event status as scheduled
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwinject_1}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000 
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file for portforwarding    ${config_AplCharge_opmodmaxlimwInject_FDTrue}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    
    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    ...    AND    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    stop portForwarder
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    ${ctrl1_duration}=       Set Variable            ${25}
    ${ctrl2_duration}=       Set Variable            ${30}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl4_duration}=       Set Variable            ${30}

    ${ctrl4Startoffset_afterctrl2}=      Set variable       ${5}
    ${Cancel4_offset_afterctrl1start}=      Set variable       ${8}
    ${recoveryoffset_afterctrl2start}=     Set Variable        ${6} 
    ${ctrl2_3gap}=      Set variable       ${25}
    ${start_offset}=       Set Variable            ${65}  


    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl2_duration}
    ${start_offset_for_ctrl4}=   Evaluate   ${start_offset}+${ctrl4Startoffset_afterctrl2}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl2_duration}+${ctrl2_3gap}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    ${currtime}    ${start_offset}    ${ctrl3_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl3_duration}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_4}    ${currtime}    ${start_offset_for_ctrl4}    ${ctrl4_duration}
    Set local Variable    ${controlStratTime_4}    ${controlstarttime}
    ${controlEndTime_4}=   Evaluate   ${controlStratTime_4}+${ctrl4_duration}
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    mRID
    ${mrid_4}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_4}    mRID

    Wait Until Keyword Succeeds    27x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${1}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${1} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    97: 2000  90: 1  97: 3000    97: 1500    90: 0    97: 2000     90: 1    90: 0 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    97: 1000  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    97: 1000  90: 1
     
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Check for schedule control response     ${mrid_3}     ${1}          #received
    Check for schedule control response     ${mrid_4}     ${1}          #received
    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})
    Wait Until Keyword Succeeds    27x    1s    Poll Count Changed    ${current_poll_count_after_retry}     /DERProgramList/program1

    #making server offline , wait some time, bring back to  online
    stop portForwarder
    Wait Until Keyword Succeeds   65x   1s  wait until time reaches    ${controlStratTime_1}     #initial start_offset
    Length should be      ${active_list}     ${1}

    #CANCEL CTRL4 AFTER CTRL1 START
    ${CancelTime}=     Evaluate     ${controlStratTime_1}+${Cancel4_offset_afterctrl1start}
    Wait Until Keyword Succeeds   9x   1s  wait until time reaches    ${CancelTime}      #${Cancel4_offset_afterctrl1start}= 8x times retry
    Update resource in 2030.5 server    /DERControlList/Control1/4    EventStatus_currentStatus    2
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStratTime_2}      #${ctrl1_duration} -${Cancel4_offset_afterctrl1start} = 15times retry
    Length should be      ${active_list}     ${1}
    Sleep    ${recoveryoffset_afterctrl2start}
    #bring back server to online
    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000
    Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${2}  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    97: 3000  90: 1 
    Check for schedule control response     ${mrid_1}     ${6}          #cancelled equivalent
    Check for schedule control response     ${mrid_4}     ${6}          #cancelled  
    Check for schedule control response     ${mrid_2}     ${2}         

    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${controlEndTime_2}   #${ctrl2_duration} =30x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    97: 1000  90: 1 
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2}

    Wait Until Keyword Succeeds   26x   1s  wait until time reaches    ${controlStratTime_3}   #${ctrl2_3gap}=20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    97: 2000  90: 1 
    Should Contain Client default Response     7       #superseeded
    Check for schedule control response     ${mrid_3}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_3}       #${ctrl3_duration} with some offsets added
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    97: 1000   90: 1
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    Should Contain Client default Response     2       #def ctrl started
    Should Be True    ${deftime_start2} < ${resptime}

PG&E-ST_2030_Modbus-CtrlExecutionTest14
    [Documentation]    This testcase simulates offline by making KIOGAteWay client  to external 2030 server connection down.https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf similar env of test2
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwinject}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_AplCharge_opmodmaxlimwInject_FDTrue}    Node_1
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

    ${ctrl1_duration}=       Set Variable            ${35}
    ${ctrl2_duration}=       Set Variable            ${10}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl4_duration}=       Set Variable            ${10}

    ${ctrl4Startoffset_afterctrl2}=      Set variable       ${5}
    ${Cancel4_offset_afterctrl1start}=      Set variable       ${10}
    ${ctrl2_3gap}=      Set variable       ${20}
    ${start_offset}=       Set Variable            ${30}
    ${recovery_wait_aftr4thctrlcanceltrigger}=    Set Variable     ${3}

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl2_duration}
    ${start_offset_for_ctrl4}=   Evaluate   ${start_offset}+${ctrl4Startoffset_afterctrl2}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl2_duration}+${ctrl2_3gap}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    ${currtime}    ${start_offset}    ${ctrl3_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl3_duration}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_4}    ${currtime}    ${start_offset_for_ctrl4}    ${ctrl4_duration}
    Set local Variable    ${controlStratTime_4}    ${controlstarttime}
    ${controlEndTime_4}=   Evaluate   ${controlStratTime_4}+${ctrl4_duration}
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    mRID
    ${mrid_4}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_4}    mRID

    Wait Until Keyword Succeeds    12x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${1}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${1} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    97: 2000  90: 1  97: 3000    97: 1500    90: 0    97: 2000     90: 1    90: 0 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    97: 1000  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    97: 1000  90: 1
     
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Check for schedule control response     ${mrid_3}     ${1}          #received
    Check for schedule control response     ${mrid_4}     ${1}          #received
    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})
    Set 2030 Server Service Unavailable
    Wait Until Keyword Succeeds   31x   1s  wait until time reaches    ${controlStratTime_1}
    Length should be      ${active_list}     ${1}
    
    #CANCEL CTRL4 AFTER CTRL1 START
    ${CancelTime}=     Evaluate     ${controlStratTime_1}+${Cancel4_offset_afterctrl1start}
    Wait Until Keyword Succeeds   11x   1s  wait until time reaches    ${CancelTime}      #${Cancel4_offset_afterctrl1start}= 10x times retry
    Update resource in 2030.5 server    /DERControlList/Control1/4    EventStatus_currentStatus    2
    Sleep     ${recovery_wait_aftr4thctrlcanceltrigger}

    Set 2030 Server Service Available
    Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    97: 2000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed1}=    evaluate    int(${resptime})
    Check for schedule control response     ${mrid_1}     ${2}          #started
    Check for schedule control response     ${mrid_4}     ${6}          #cancelled

    Wait Until Keyword Succeeds   21x   1s  wait until time reaches    ${controlStratTime_2}      #${ctrl1_duration} -${Cancel4_offset_afterctrl1start}-${recovery_wait_aftr4thctrlcanceltrigger} = 20times retry
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    97: 3000  90: 1 
    Check for schedule control response     ${mrid_1}     ${3}          #ended
    Check for schedule control response     ${mrid_2}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_2}   #${ctrl4_duration} =10x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    97: 1000  90: 1 
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2}

    Wait Until Keyword Succeeds   22x   1s  wait until time reaches    ${controlStratTime_3}   #${ctrl2_3gap}=20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    97: 2000  90: 1 
    Should Contain Client default Response     7       #superseeded
    ${deftime_superseed2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_superseed1} < ${deftime_superseed2}
    Check for schedule control response     ${mrid_3}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_3}       #${ctrl3_duration} with some offsets added
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${6}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[5]    97: 1000   90: 1
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    Should Contain Client default Response     2       #def ctrl started
    Should Be True    ${deftime_start2} < ${resptime}

PG&E-ST_2030_Modbus-CtrlExecutionTest15
    [Documentation]    This testcase simulates offline by making KIOAggregator to GAteWay client connection down.
    ...   AND    https://kalkitech1.sharepoint.com/:b:/r/sites/JIRA/JIRAArtifacts/KIOEdge/2025LoggedJIRAItemsAttachments/KIOE-695/PG%26E%20DERMS-0023-Interoperability%20Testing-2030.5%20Control%201.pdf?csf=1&web=1&e=GtKnHf .
    ...   AND    similar env of test2 is followed
    ...   AND     The programlist pollrate (25) is given in order to avoid  pg poll list after in between  timelink poll (while online) and endevicelist poll followed. Faciliated by avaoiding adding to polling list when offline detected plus 10 seconds gap.
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer    template_all    pge_testSet_modbus_st      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    start 2030.5 server     blank=${1}
    ...    AND    Setting event status as scheduled
    ...    AND    Configure 2030.5 server    ${db_srv_DefaultCtrl_opmmodmaxlimwinject_1}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt 
    ...    AND    Set 2030.5 ip and modbus ip in configuration file   ${config_AplCharge_opmodmaxlimwInject_FDTrue}    Node_1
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

    ${ctrl1_duration}=       Set Variable            ${25}
    ${ctrl2_duration}=       Set Variable            ${30}
    ${ctrl3_duration}=       Set Variable            ${10}
    ${ctrl4_duration}=       Set Variable            ${30}

    ${ctrl4Startoffset_afterctrl2}=      Set variable       ${5}
    ${Cancel4_offset_afterctrl1start}=      Set variable       ${8}
    ${recoveryoffset_afterctrl2start}=     Set Variable        ${6} 
    ${ctrl2_3gap}=      Set variable       ${25}
    ${start_offset}=       Set Variable            ${65}  


    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    ${currtime}    ${start_offset}     ${ctrl1_duration}
    Set local Variable    ${controlStratTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStratTime_1}+${ctrl1_duration}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl1_duration}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    ${currtime}    ${start_offset}     ${ctrl2_duration}
    Set local Variable    ${controlStratTime_2}    ${controlstarttime}
    ${controlEndTime_2}=   Evaluate   ${controlStratTime_2}+${ctrl2_duration}
    ${start_offset_for_ctrl4}=   Evaluate   ${start_offset}+${ctrl4Startoffset_afterctrl2}
    ${start_offset}=   Evaluate   ${start_offset}+${ctrl2_duration}+${ctrl2_3gap}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    ${currtime}    ${start_offset}    ${ctrl3_duration}
    Set local Variable    ${controlStratTime_3}    ${controlstarttime}
    ${controlEndTime_3}=   Evaluate   ${controlStratTime_3}+${ctrl3_duration}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModMaxLimWInject_4}    ${currtime}    ${start_offset_for_ctrl4}    ${ctrl4_duration}
    Set local Variable    ${controlStratTime_4}    ${controlstarttime}
    ${controlEndTime_4}=   Evaluate   ${controlStratTime_4}+${ctrl4_duration}
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    ${mrid_1}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_1}    mRID
    ${mrid_2}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_2}    mRID
    ${mrid_3}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_3}    mRID
    ${mrid_4}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModMaxLimWInject_4}    mRID

    Wait Until Keyword Succeeds    27x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${1}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${Schedule_list}     ${2}
    Wait Until Keyword Succeeds    1x    1s    Length should be      ${default_list}     ${1} 
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[1]    97: 2000  90: 1  97: 3000    97: 1500    90: 0    97: 2000     90: 1    90: 0 
    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    97: 1000  
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[0]    97: 1000  90: 1
     
    #check the control responses for received
    Check for schedule control response     ${mrid_1}     ${1}          #received
    Check for schedule control response     ${mrid_2}     ${1}          #received
    Check for schedule control response     ${mrid_3}     ${1}          #received
    Check for schedule control response     ${mrid_4}     ${1}          #received
    Should Contain Client default Response     1
    Should Contain Client default Response     2
    ${deftime_start1}=    evaluate    int(${resptime})
    Wait Until Keyword Succeeds    27x    1s    Poll Count Changed    ${current_poll_count_after_retry}     /DERProgramList/program1

    #making server offline , wait some time, bring back to  online
    Set 2030 Server Service Unavailable
    Wait Until Keyword Succeeds   65x   1s  wait until time reaches    ${controlStratTime_1}     #initial start_offset
    Length should be      ${active_list}     ${1}

    #CANCEL CTRL4 AFTER CTRL1 START
    ${CancelTime}=     Evaluate     ${controlStratTime_1}+${Cancel4_offset_afterctrl1start}
    Wait Until Keyword Succeeds   9x   1s  wait until time reaches    ${CancelTime}      #${Cancel4_offset_afterctrl1start}= 8x times retry
    Update resource in 2030.5 server    /DERControlList/Control1/4    EventStatus_currentStatus    2
    Wait Until Keyword Succeeds   17x   1s  wait until time reaches    ${controlStratTime_2}      #${ctrl1_duration} -${Cancel4_offset_afterctrl1start} = 15times retry
    Length should be      ${active_list}     ${1}
    Sleep    ${recoveryoffset_afterctrl2start}

    #bring back server to online
    Set 2030 Server Service Available
    Wait Until Keyword Succeeds    ${onlineRecoveryOffset}x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[1]    97: 3000  90: 1 
    Check for schedule control response     ${mrid_1}     ${6}          #cancelled equivalent
    Check for schedule control response     ${mrid_4}     ${6}          #cancelled  
    Check for schedule control response     ${mrid_2}     ${2}          

    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${controlEndTime_2}   #${ctrl2_duration} =30x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[2]    97: 1000  90: 1 
    Check for schedule control response     ${mrid_2}     ${3}          #ended
    Should Contain Client default Response     2
    ${deftime_start2}=    evaluate    int(${resptime})
    Should Be True    ${deftime_start1} < ${deftime_start2}

    Wait Until Keyword Succeeds   26x   1s  wait until time reaches    ${controlStratTime_3}   #${ctrl2_3gap}=20x
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${4}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[3]    97: 2000  90: 1 
    Should Contain Client default Response     7       #superseeded
    Check for schedule control response     ${mrid_3}     ${2}          #started

    Wait Until Keyword Succeeds   12x   1s  wait until time reaches    ${controlEndTime_3}       #${ctrl3_duration} with some offsets added
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${active_list}     ${5}
    Check for value in Modbus Registers for schedule Transfer    ${active_list}[4]    97: 1000   90: 1
    Check for schedule control response     ${mrid_3}     ${3}          #ended
    Should Contain Client default Response     2       #def ctrl started
    Should Be True    ${deftime_start2} < ${resptime}
