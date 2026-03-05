*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

*** Variables ***

${serverdb_positiverandomizestart}                                          ${serverdbDir}/2030_5_srv_positiverandomizestart_schedule.xml
${serverdb_negativerandomizestart}                                          ${serverdbDir}/2030_5_srv_negativerandomizestart_schedule.xml
${serverdb_positiverandomizestart_high}                                          ${serverdbDir}/2030_5_srv_positiverandomizestart_schedule_high.xml
${serverdb_positiverandomizestart_low}                                          ${serverdbDir}/2030_5_srv_positiverandomizestart_schedule_low.xml
${serverdb_positiverandomizestartnegativerandomizeduration}                 ${serverdbDir}/2030_5_srv_positiverandomizestartnegativerandomizeduration_schedule.xml
${serverdb_positiverandomizeduration}                                       ${serverdbDir}/2030_5_srv_positiverandomizeduration_schedule.xml
${serverdb_negativerandomizeduration}                                       ${serverdbDir}/2030_5_srv_negativerandomizeduration_schedule.xml
${db_srv_defaultScheduledControl}                                           ${serverdbDir}/2030_5_srv_defaultScheduled.xml
${db_srv_defaultScheduledControl_listpoll}                                           ${serverdbDir}/2030_5_srv_defaultScheduled_listpoll.xml
${config_positiverandomizestart}                                            ${2030.5FilesDir}/2030_5_positiverandomizestart.xml                  
${sunspecConfig_db_blank}                                                   ${2030.5FilesDir}/dev_map_700Series.xml
${2030_restport}                                                            ${8081}    

#randomized start for successive controls

${config_RandomizeStart_successiveControls}                                 ${2030.5FilesDir}/2030_5_successivectrls_Randomize.xml
${db_srv_successiveCtrls_randomize}                                         ${serverdbDir}/2030_5_srv_successiveCtrlsRandomize.xml
${serverdb_successiveCtrls_positiveRandomizeStart}                          ${serverdbDir}/2030_5_successiveCtrls_positiveRandomize.xml
${serverdb_successiveCtrls_zeroRandomizeStart}                              ${serverdbDir}/2030_5_successiveCtrls_zeroRandomize.xml
${serverdb_successiveCtrls_negativeRandomizeStart}                          ${serverdbDir}/2030_5_successiveCtrls_negativeRandomize.xml
${serverdb_successiveCtrls_positiveRandomizeStart_2}                        ${serverdbDir}/2030_5_successiveCtrls_positiveRandomize_2.xml
${serverdb_successiveCtrls_negativeRandomizeStart_2}                        ${serverdbDir}/2030_5_successiveCtrls_negativeRandomize_2.xml

*** Keywords ***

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

Download Configuration and apply
    [Arguments]    ${configfilelocation}
    ${bundlelocation}=    Make Config Bundle    ${configfilelocation}
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz
    Apply configuration

wait until time reaches
    [Arguments]     ${startTime}
    ${currtime}=    get current time from server
    Run Keyword If   ${currtime} < ${startTime}    FAIL
    ...    ELSE    Sleep    1s  #REVIEW_ change temp

get response and response time from mrid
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
        Run Keyword if  "${mrid}" == "${subject}"    get status and time from parsed xml
        # ...   AND   get status and time from parsed xml
    END
    log     ${final_pointlist}
    [return]     ${final_pointlist}

get status and time from parsed xml
    ${status}=    Get Element Text    ${element}    status 
    # ${status}=    Convert To Integer     ${status}
    ${created_datetime}=    Get Element Text    ${element}    createdDateTime
    &{dict1}=    Create Dictionary    ${status}    ${created_datetime}
    Append to list    ${final_pointlist}    ${dict1}

Check for the schedule control status
    [Arguments]    ${list_of_ctrlstatusdict}    ${key}
    ${key_found}=    Set Variable    False
    FOR    ${dict}    IN    @{list_of_ctrlstatusdict}
        Log   ${key}
        ${keys}=     Get Dictionary Keys    ${dict}
        ${key_found}=    Set Variable If    '${key}' in ${keys}       ${True}    ${False} 
        Log   ${key_found}
        Log   ${key}
        Exit For Loop If    ${key_found} == True
    END
    Run Keyword If    not ${key_found}    Fail    Key '${key}' not found in any of the control response.

Poll Count Changed
    [Arguments]     ${initial_poll_count}        ${resource}
    ${current_poll_count}=    Get Pollcount Of Resource    ${resource}
    Run Keyword If    ${initial_poll_count} == ${current_poll_count}    FAIL
    ...    ELSE    Sleep    1s
    Log    PollCOuntChanged   #review _change temporaray

Schedule controls in server db file for start time in epoc and duration
    [Arguments]    ${fileloc}    ${epoc_time}=${0}    ${offset}=&{0}     ${duration}=${60}
    ${location}=     Set interval_start as epoc and duration in dbconfig    ${fileloc}    ${epoc_time}    ${offset}    ${duration}
    Configure 2030.5 server    ${location}
    Set test variable    ${controloffset}    ${epoc_time}

*** Test Cases ***

Ieee2030.5-RandomizeStart-Postive
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    delete communication logs
    ...    AND    Configure 2030.5 server    ${db_srv_defaultScheduledControl}
    ...    AND    Schedule controls in server db file    ${serverdb_positiverandomizestart}    ${30}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_positiverandomizestart}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Log    ${controlstarttime}
    Wait Until Keyword Succeeds    40x    1s     Should Contain Client Schedule Response    2
    verify command is being written to point    ${121}    WMax     fixed       ${0}     ${65}
    ${clientcommandstartupperlimit}=     Evaluate    ${controlstarttime}+${20}
    ${clientcommandstart}=    Get From Dictionary    ${schedulerespdict}    2
    Should Be True     ${clientcommandstart} >= ${controlstarttime} and ${clientcommandstart} <= ${clientcommandstartupperlimit}

Ieee2030.5-RandomizeStart-Negative
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    delete communication logs
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultScheduledControl}
    ...    AND    Schedule controls in server db file    ${serverdb_negativerandomizestart}    ${30}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_positiverandomizestart}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Log    ${controlstarttime}
    Wait Until Keyword Succeeds    40x    1s     Should Contain Client Schedule Response    2
    verify command is being written to point    ${121}    WMax     fixed       ${0}     ${65}
    ${commandresponse}=     get command response and creationtime from 2030 server
    ${clientcommandstartlowerlimit}=     Evaluate    ${controlstarttime}-${20}
    ${clientcommandstart}=    Get From Dictionary    ${commandresponse}    2
    Should Be True     ${clientcommandstart} >= ${clientcommandstartlowerlimit} and ${clientcommandstart} <= ${controlstarttime}

Ieee2030.5-RandomizeStartDuration-Combination
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    delete communication logs
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultScheduledControl}
    ...    AND    Schedule controls in server db file    ${serverdb_positiverandomizestartnegativerandomizeduration}    ${30}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_positiverandomizestart}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Log    ${controlstarttime}
    Wait Until Keyword Succeeds    40x    1s     Should Contain Client Schedule Response    2
    verify command is being written to point    ${121}    WMax     fixed       ${0}     ${65}
    ${clientcommandstartupperlimit}=     Evaluate    ${controlstarttime}+${20}
    ${clientcommandstart}=    Get From Dictionary    ${schedulerespdict}    2
    Should Be True     ${clientcommandstart} >= ${controlstarttime} and ${clientcommandstart} <= ${clientcommandstartupperlimit}
    Wait Until Keyword Succeeds    40x    1s     Should Contain Client Schedule Response    3
    ${clientcommandfinish}=    Get From Dictionary    ${schedulerespdict}    3
    ${clientradomizeduration}=    Evaluate    ${clientcommandfinish}-${clientcommandstart}
    ${rndomizedurationlowerlimit}=    Evaluate    ${30}-${20}
    Should Be True     ${clientradomizeduration} >= ${10} and ${clientradomizeduration} <= ${30}

Ieee2030.5-RandomizeDuration-Positive
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    delete communication logs
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultScheduledControl}
    ...    AND    Schedule controls in server db file    ${serverdb_positiverandomizeduration}    ${30}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_positiverandomizestart}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Log    ${controlstarttime}  
    Wait Until Keyword Succeeds    40x    1s     Should Contain Client Schedule Response    2
    ${clientcommandstart}=    Get From Dictionary    ${schedulerespdict}    2
    verify command is being written to point    ${121}    WMax     fixed       ${0}     ${65}
    Wait Until Keyword Succeeds    40x    1s     Should Contain Client Schedule Response    3
    ${clientcommandfinish}=    Get From Dictionary    ${schedulerespdict}    3
    ${clientrandomizeduration}=    Evaluate    ${clientcommandfinish}-${clientcommandstart}
    ${clientrandomizedurationupperlimit}=    Evaluate    ${30}+${20}
    Should Be True     ${clientrandomizeduration} >= ${30} and ${clientrandomizeduration} <= ${clientrandomizedurationupperlimit}

Ieee2030.5-RandomizeDuration-Negative
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    delete communication logs
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultScheduledControl}
    ...    AND    Schedule controls in server db file    ${serverdb_negativerandomizeduration}    ${30}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_positiverandomizestart}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Log    ${controlstarttime}
    Wait Until Keyword Succeeds    40x    1s     Should Contain Client Schedule Response    2
    ${clientcommandstart}=    Get From Dictionary    ${schedulerespdict}    2
    verify command is being written to point    ${121}    WMax     fixed       ${0}     ${65}
    ${clientrandomizedurationlowerlimit}=     Evaluate    ${30}-${20}
    Wait Until Keyword Succeeds    40x    1s     Should Contain Client Schedule Response    3
    ${clientcommandfinish}=    Get From Dictionary    ${schedulerespdict}    3 
    ${clientrandomizedurariton}=    Evaluate    ${clientcommandfinish}-${clientcommandstart}   
    Should Be True     ${clientrandomizedurariton} >= ${clientrandomizedurationlowerlimit} and ${clientrandomizedurariton} <= ${30}

Ieee2030.5-RandomizeStart-Postive-ControlListPolled
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    delete communication logs
    ...    AND    Configure 2030.5 server    ${db_srv_defaultScheduledControl_listpoll}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Schedule controls in server db file    ${serverdb_positiverandomizestart_high}    ${40}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_positiverandomizestart}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Log    ${controlstarttime}
    Wait Until Keyword Succeeds    200x    1s     Should Contain Client Schedule Response    2
    verify command is being written to point    ${121}    WMax     fixed       ${0}     ${65}
    ${clientcommandstartupperlimit}=     Evaluate    ${controlstarttime}+${50}
    ${clientcommandstart}=    Get From Dictionary    ${schedulerespdict}    2
    Should Be True     ${clientcommandstart} >= ${controlstarttime} and ${clientcommandstart} <= ${clientcommandstartupperlimit}

    Wait Until Keyword Succeeds    80x    1s     Should Contain Client Schedule Response    3
    ${clientcommandfinish}=    Get From Dictionary    ${schedulerespdict}    3
    ${clientduration}=    Evaluate    ${clientcommandfinish}-${clientcommandstart}
    Should Be True     ${clientduration} >= ${29} and ${clientduration} <= ${31}

Ieee2030.5-RandomizeStart-Negative-ControlListPolled
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    delete communication logs
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultScheduledControl_listpoll}
    ...    AND    Schedule controls in server db file    ${serverdb_positiverandomizestart_low}    ${40}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_positiverandomizestart}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Log    ${controlstarttime}
    Wait Until Keyword Succeeds    200x    1s     Should Contain Client Schedule Response    2
    verify command is being written to point    ${121}    WMax     fixed       ${0}     ${65}
    ${commandresponse}=     get command response and creationtime from 2030 server
    ${clientcommandstartlowerlimit}=     Evaluate    ${controlstarttime}-${20}
    ${clientcommandstart}=    Get From Dictionary    ${commandresponse}    2
    Should Be True     ${clientcommandstart} >= ${clientcommandstartlowerlimit} and ${clientcommandstart} <= ${controlstarttime}

    Wait Until Keyword Succeeds    80x    1s     Should Contain Client Schedule Response    3
    ${clientcommandfinish}=    Get From Dictionary    ${schedulerespdict}    3
    ${clientduration}=    Evaluate    ${clientcommandfinish}-${clientcommandstart}
    Should Be True     ${clientduration} >= ${29} and ${clientduration} <= ${31}

Ieee2030.5-SuccessiveControls-RandomizeStart-FirstControlPositive-SecondControlZero
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    delete communication logs
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Configure 2030.5 server    ${db_srv_successiveCtrls_randomize}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_RandomizeStart_successiveControls}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ctrl_duration}=       Set Variable            ${30}       
    ${currtime}=    get current time from server

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    7x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
    #verifying whether default control was written
    verify command is being written to point    ${704}    WSetEna     fixed       ${0}     ${1}
    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${2000}

    Schedule controls in server db file for start time in epoc and duration    ${serverdb_successiveCtrls_positiveRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    Log    ${controlStartTime_1}
    Schedule controls in server db file for start time in epoc and duration    ${serverdb_successiveCtrls_zeroRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    Log    ${controlStartTime_2}

    #On first control start
    Wait Until Keyword Succeeds    200x    1s     Should Contain Client Schedule Response    2  
    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${5000}
    ${mrid_1}=       get Tag Value In Config    ${serverdb_successiveCtrls_positiveRandomizeStart}    mRID
    ${controll_res}=    get response and response time from mrid    ${mrid_1}

    ${commandresponse}=     get command response and creationtime from 2030 server
    ${clientcommandstartupperlimit}=     Evaluate    ${controlStartTime_1}+${20}
    ${clientcommandstart1}=    Get From Dictionary    ${schedulerespdict}    2   #real start time considering the randomized start
    Should Be True     ${clientcommandstart1} >= ${controlStartTime_1} and ${clientcommandstart1} <= ${clientcommandstartupperlimit}

    ${cumulative_endtime_1}=    Evaluate    ${clientcommandstart1}+${30}
    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${3}      #first control ended

    ${mrid_2}=       get Tag Value In Config    ${serverdb_successiveCtrls_zeroRandomizeStart}    mRID
    ${control2_res}=    get response and response time from mrid    ${mrid_2}
    #second ctrl received
    Check for the schedule control status      ${control2_res}      ${1}   
    #second ctrl started 
    Check for the schedule control status      ${control2_res}      ${2}  
    ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${3000}
    Should Be Equal    ${cumulative_endtime_1}    ${ctrl_start_time}
    ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
    ${control2_res}=    get response and response time from mrid    ${mrid_2}
    Check for any of the schedule control status      ${control2_res}      ${3}    ${6}             #second control has been cancelled or ended. Since the control is kept as started in the server only for the total time calculated.(StartTime+Duration+/-RandomizeStart+/-RandomizeDuration+5 SecondOffset)

    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${2000}

Ieee2030.5-SuccessiveControls-RandomizeStart-FirstControlNegative-SecondControlZero
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    delete communication logs
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Configure 2030.5 server    ${db_srv_successiveCtrls_randomize}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_RandomizeStart_successiveControls}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ctrl_duration}=       Set Variable            ${30}       
    ${currtime}=    get current time from server

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    7x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    verify command is being written to point    ${704}    WSetEna     fixed       ${0}     ${1}
    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${2000}

    Schedule controls in server db file for start time in epoc and duration    ${serverdb_successiveCtrls_negativeRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    Log    ${controlStartTime_1}
    Schedule controls in server db file for start time in epoc and duration    ${serverdb_successiveCtrls_zeroRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    Log    ${controlStartTime_2}

    Wait Until Keyword Succeeds    200x    1s     Should Contain Client Schedule Response    2     #real start time considering the randomized start
    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${5000}
    ${mrid_1}=       get Tag Value In Config    ${serverdb_successiveCtrls_negativeRandomizeStart}    mRID
    ${controll_res}=    get response and response time from mrid    ${mrid_1}

    ${commandresponse}=     get command response and creationtime from 2030 server
    ${clientcommandstartlowerlimit}=     Evaluate    ${controlStartTime_1}-${20}
    ${clientcommandstart1}=    Get From Dictionary    ${commandresponse}    2
    Should Be True     ${clientcommandstart1} >= ${clientcommandstartlowerlimit} and ${clientcommandstart1} <= ${controlStartTime_1}

    ${cumulative_endtime_1}=    Evaluate    ${clientcommandstart1}+${30}
    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${3}      #first control ended

    ${mrid_2}=       get Tag Value In Config    ${serverdb_successiveCtrls_zeroRandomizeStart}    mRID
    ${control2_res}=    get response and response time from mrid    ${mrid_2}
    #second ctrl received
    Check for the schedule control status      ${control2_res}      ${1}   
    #second ctrl started 
    Check for the schedule control status      ${control2_res}      ${2}  
    ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started 

    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${3000}
    Should Be Equal    ${cumulative_endtime_1}    ${ctrl_start_time}
    ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
    ${control2_res}=    get response and response time from mrid    ${mrid_2}
    Check for the schedule control status      ${control2_res}      ${3}      #second control ended

    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${2000}

Ieee2030.5-SuccessiveControls-RandomizeStart-FirstControlZero-SecondControlPositive
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    delete communication logs
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Configure 2030.5 server    ${db_srv_successiveCtrls_randomize}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_RandomizeStart_successiveControls}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ctrl_duration}=       Set Variable            ${30}       
    ${currtime}=    get current time from server

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    7x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
    verify command is being written to point    ${704}    WSetEna     fixed       ${0}     ${1}
    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${2000}

    Schedule controls in server db file for start time in epoc and duration    ${serverdb_successiveCtrls_zeroRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    Log    ${controlStartTime_1}
    Schedule controls in server db file for start time in epoc and duration    ${serverdb_successiveCtrls_positiveRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    Log    ${controlStartTime_2}

    Wait Until Keyword Succeeds    200x    1s     Should Contain Client Schedule Response    2  
    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${3000}

    ${clientcommandstart1}=    Get From Dictionary    ${schedulerespdict}    2
    ${clientcommandstart1}=    Convert To Integer     ${clientcommandstart1}
    Should Be Equal    ${clientcommandstart1}    ${controlStartTime_1}
    ${cumulative_endtime_1}=    Evaluate    ${clientcommandstart1}+${30}
    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
    ${mrid_1}=       get Tag Value In Config    ${serverdb_successiveCtrls_zeroRandomizeStart}    mRID
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${3}      #first control ended
    
    ${mrid_2}=       get Tag Value In Config    ${serverdb_successiveCtrls_positiveRandomizeStart}    mRID
    ${control2_res}=    get response and response time from mrid    ${mrid_2}
    #second ctrl received
    Check for the schedule control status      ${control2_res}      ${1}   
    #second ctrl started 
    Check for the schedule control status      ${control2_res}      ${2}  
    ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${5000}
    Should Be Equal    ${cumulative_endtime_1}    ${ctrl_start_time}
    Should Be Equal    ${ctrl_start_time}    ${controlStartTime_2}
    ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
    ${control2_res}=    get response and response time from mrid    ${mrid_2}
    Check for the schedule control status      ${control2_res}      ${3}      #second control ended

    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${2000}

Ieee2030.5-SuccessiveControls-RandomizeStart-FirstControlZero-SecondControlNegative
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    delete communication logs
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Configure 2030.5 server    ${db_srv_successiveCtrls_randomize}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_RandomizeStart_successiveControls}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ctrl_duration}=       Set Variable            ${30}       
    ${currtime}=    get current time from server

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    7x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
    verify command is being written to point    ${704}    WSetEna     fixed       ${0}     ${1}
    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${2000}

    Schedule controls in server db file for start time in epoc and duration    ${serverdb_successiveCtrls_zeroRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    Log    ${controlStartTime_1}
    Schedule controls in server db file for start time in epoc and duration    ${serverdb_successiveCtrls_negativeRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    Log    ${controlStartTime_2}

    Wait Until Keyword Succeeds    200x    1s     Should Contain Client Schedule Response    2  
    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${3000}
    ${clientcommandstart1}=    Get From Dictionary    ${schedulerespdict}    2
    ${clientcommandstart1}=    Convert To Integer     ${clientcommandstart1}
    Should Be Equal    ${clientcommandstart1}    ${controlStartTime_1}

    ${cumulative_endtime_1}=    Evaluate    ${clientcommandstart1}+${30}
    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
    ${mrid_1}=       get Tag Value In Config    ${serverdb_successiveCtrls_zeroRandomizeStart}    mRID
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${3}      #first control ended

    ${mrid_2}=       get Tag Value In Config    ${serverdb_successiveCtrls_negativeRandomizeStart}    mRID
    ${control2_res}=    get response and response time from mrid    ${mrid_2}
    #second ctrl received
    Check for the schedule control status      ${control2_res}      ${1}   
    #second ctrl started 
    Check for the schedule control status      ${control2_res}      ${2}  
    ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${5000}
    Should Be Equal    ${cumulative_endtime_1}    ${ctrl_start_time}
    Should Be Equal    ${ctrl_start_time}    ${controlStartTime_2}
    ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
    ${control2_res}=    get response and response time from mrid    ${mrid_2}
    Check for the schedule control status      ${control2_res}      ${3}      #second control ended

    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${2000}

Ieee2030.5-ThreeSuccessiveControls-RandomizeStart-Positive-Zero-Negative
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Configure 2030.5 server    ${db_srv_successiveCtrls_randomize}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_RandomizeStart_successiveControls}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ctrl_duration}=       Set Variable            ${30}       
    ${currtime}=    get current time from server

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    7x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
    verify command is being written to point    ${704}    WSetEna     fixed       ${0}     ${1}
    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${2000}

    Schedule controls in server db file for start time in epoc and duration    ${serverdb_successiveCtrls_positiveRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    Log    ${controlStartTime_1}
    Schedule controls in server db file for start time in epoc and duration    ${serverdb_successiveCtrls_zeroRandomizeStart}    ${currtime}    ${60}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    Log    ${controlStartTime_2}
    Schedule controls in server db file for start time in epoc and duration    ${serverdb_successiveCtrls_negativeRandomizeStart}    ${currtime}    ${90}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_3}    ${controlstarttime}
    Log    ${controlStartTime_3}

    Wait Until Keyword Succeeds    200x    1s     Should Contain Client Schedule Response    2  
    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${5000}
    ${commandresponse}=     get command response and creationtime from 2030 server
    ${clientcommandstartupperlimit}=     Evaluate    ${controlStartTime_1}+${20}
    ${clientcommandstart1}=    Get From Dictionary    ${schedulerespdict}    2
    Should Be True     ${clientcommandstart1} >= ${controlStartTime_1} and ${clientcommandstart1} <= ${clientcommandstartupperlimit}

    ${cumulative_endtime_1}=    Evaluate    ${clientcommandstart1}+${30}
    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
    ${mrid_1}=       get Tag Value In Config    ${serverdb_successiveCtrls_positiveRandomizeStart}    mRID
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${3}      #first control ended

    ${mrid_2}=       get Tag Value In Config    ${serverdb_successiveCtrls_zeroRandomizeStart}    mRID
    ${control2_res}=    get response and response time from mrid    ${mrid_2}
    #second ctrl received
    Check for the schedule control status      ${control2_res}      ${1}   
    #second ctrl started 
    Check for the schedule control status      ${control2_res}      ${2}  
    ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started 

    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${3000}
    Should Be Equal    ${cumulative_endtime_1}    ${ctrl_start_time}
    ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
    ${control2_res}=    get response and response time from mrid    ${mrid_2}
    Check for any of the schedule control status      ${control2_res}      ${3}    ${6}             #second control cancelled or ended. Since the control is kept as started in the server only for the total time calculated.(StartTime+Duration+/-RandomizeStart+/-RandomizeDuration+5 SecondOffset)

    ${mrid_3}=       get Tag Value In Config    ${serverdb_successiveCtrls_negativeRandomizeStart}    mRID
    ${control3_res}=    get response and response time from mrid    ${mrid_3}
    #third ctrl received
    Check for the schedule control status      ${control3_res}      ${1}   
    #third ctrl started 
    Check for the schedule control status      ${control3_res}      ${2}  
    ${ctrl_start_time}=       Convert To Integer   ${control3_res}[1][2]     #Time at which third control started

    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${5000}
    Set local Variable    ${clientcommandstart3}    ${cumulative_endtime_2}
    ${cumulative_endtime_3}=    Evaluate    ${clientcommandstart3}+${30}
    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_3}
    ${control3_res}=    get response and response time from mrid    ${mrid_3}
    Check for any of the schedule control status      ${control3_res}      ${3}    ${6}             #third control has been cancelled or ended. Since the control is kept as started in the server only for the total time calculated.(StartTime+Duration+/-RandomizeStart+/-RandomizeDuration+5 SecondOffset)

    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${2000}     #Verify that the default control has been written.

Ieee2030.5-SuccessiveControls-RandomizeStart-BothControlsPositive
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    delete communication logs
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Configure 2030.5 server    ${db_srv_successiveCtrls_randomize}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_RandomizeStart_successiveControls}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ctrl_duration}=       Set Variable            ${30}       
    ${currtime}=    get current time from server

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    7x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1
    
    verify command is being written to point    ${704}    WSetEna     fixed       ${0}     ${1}
    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${2000}

    Schedule controls in server db file for start time in epoc and duration    ${serverdb_successiveCtrls_positiveRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    Log    ${controlStartTime_1}
    Schedule controls in server db file for start time in epoc and duration    ${serverdb_successiveCtrls_positiveRandomizeStart_2}    ${currtime}    ${60}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    Log    ${controlStartTime_2}

    Wait Until Keyword Succeeds    200x    1s     Should Contain Client Schedule Response    2  
    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${5000}

    ${commandresponse}=     get command response and creationtime from 2030 server
    ${clientcommandstartupperlimit}=     Evaluate    ${controlStartTime_1}+${20}
    ${clientcommandstart1}=    Get From Dictionary    ${schedulerespdict}    2
    Should Be True     ${clientcommandstart1} >= ${controlStartTime_1} and ${clientcommandstart1} <= ${clientcommandstartupperlimit}

    ${cumulative_endtime_1}=    Evaluate    ${clientcommandstart1}+${30}
    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
    ${mrid_1}=       get Tag Value In Config    ${serverdb_successiveCtrls_positiveRandomizeStart}    mRID
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${3}      #first control ended

    ${mrid_2}=       get Tag Value In Config    ${serverdb_successiveCtrls_positiveRandomizeStart_2}    mRID
    ${control2_res}=    get response and response time from mrid    ${mrid_2}
    #second ctrl received
    Check for the schedule control status      ${control2_res}      ${1}   
    #second ctrl started 
    Check for the schedule control status      ${control2_res}      ${2}  
    ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started 

    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${3500}
    Should Be Equal    ${cumulative_endtime_1}    ${ctrl_start_time}
    ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
    ${control2_res}=    get response and response time from mrid    ${mrid_2}
    Check for the schedule control status      ${control2_res}      ${3}      #second control ended

    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${2000}

Ieee2030.5-SuccessiveControls-RandomizeStart-BothControlsNegative
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    delete communication logs
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Configure 2030.5 server    ${db_srv_successiveCtrls_randomize}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_RandomizeStart_successiveControls}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ctrl_duration}=       Set Variable            ${30}       
    ${currtime}=    get current time from server

    ${pl_poll_count}=    Get Pollcount Of Resource    /DERProgramList/program1
    Wait Until Keyword Succeeds    7x    1s    Poll Count Changed    ${pl_poll_count}     /DERProgramList/program1

    verify command is being written to point    ${704}    WSetEna     fixed       ${0}     ${1}
    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${2000}

    Schedule controls in server db file for start time in epoc and duration    ${serverdb_successiveCtrls_negativeRandomizeStart}    ${currtime}    ${30}     ${ctrl_duration} 
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    Log    ${controlStartTime_1}
    Schedule controls in server db file for start time in epoc and duration    ${serverdb_successiveCtrls_negativeRandomizeStart_2}    ${currtime}    ${60}     ${ctrl_duration}
    Set local Variable    ${controlStartTime_2}    ${controlstarttime}
    Log    ${controlStartTime_2}

    Wait Until Keyword Succeeds    200x    1s     Should Contain Client Schedule Response    2  
    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${5000}

    ${commandresponse}=     get command response and creationtime from 2030 server
    ${clientcommandstartlowerlimit}=     Evaluate    ${controlStartTime_1}-${20}
    ${clientcommandstart1}=    Get From Dictionary    ${commandresponse}    2
    Should Be True     ${clientcommandstart1} >= ${clientcommandstartlowerlimit} and ${clientcommandstart1} <= ${controlStartTime_1}

    ${cumulative_endtime_1}=    Evaluate    ${clientcommandstart1}+${30}
    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_1}
    ${mrid_1}=       get Tag Value In Config    ${serverdb_successiveCtrls_negativeRandomizeStart}    mRID
    ${controll_res}=    get response and response time from mrid    ${mrid_1}
    Check for the schedule control status      ${controll_res}      ${3}      #first control ended

    ${mrid_2}=       get Tag Value In Config    ${serverdb_successiveCtrls_negativeRandomizeStart_2}    mRID
    ${control2_res}=    get response and response time from mrid    ${mrid_2}
    #second ctrl received
    Check for the schedule control status      ${control2_res}      ${1}   
    #second ctrl started 
    Check for the schedule control status      ${control2_res}      ${2}  
    ${ctrl_start_time}=       Convert To Integer   ${control2_res}[1][2]     #Time at which second control started

    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${3500}
    Should Be Equal    ${cumulative_endtime_1}    ${ctrl_start_time}
    ${cumulative_endtime_2}=    Evaluate    ${ctrl_start_time}+${30}
    Wait Until Keyword Succeeds   32x   1s  wait until time reaches    ${cumulative_endtime_2}
    ${control2_res}=    get response and response time from mrid    ${mrid_2}
    Check for the schedule control status      ${control2_res}      ${3}      #second control ended

    verify command is being written to point    ${704}    WSet     fixed       ${0}     ${2000}
