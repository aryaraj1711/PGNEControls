*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../MQTT/mqttPeerResource.robot
Resource                ../../GlobalResources/PortForwarder.robot
Resource                Resource.robot
Resource                       ../ScheduleTransfer/Resource.robot

Resource                ../MQTT/Resource.robot
Library                 MQTTLibrary
Library                 String
Library                 Process
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name
...    AND    Download Configuration and apply   ${config_blank}
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

*** Variables ***
#newtestcases
${db_srv_defaultControl}                       ${2030.5_2023_ServerdbDir}/serverConfig_directClient_WithDefault_MaxLimWAbsorb&Inject.xml
${db_srv__dcap10s_defaultControl}                       ${2030.5_2023_ServerdbDir}/serverConfig_directClient_WithDefault_dcap10s_MaxLimWAbsorb&Inject.xml
${db_srv_ScheduleControl_MaxLimW}                     ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control_MaxlimWAbsorb&Inject.xml

${config_2030_time_offline_switch_to_default}                ${2030.5FilesDir}/2030_5_time_offline_switch_to_default_2023.xml
${config_2030_dcap_offline_switch_to_default}                ${2030.5FilesDir}/2030_5_decap_offline_switch_to_default_2023.xml
${config_2030_time_offline_continue_with_schedule}                ${2030.5FilesDir}/2030_5_time_offline_continue_with_schedule_2023.xml
${config_2030_dcap_offline_continue_with_schedule}                ${2030.5FilesDir}/2030_5_decap_offline_continue_with_schedule_2023.xml

${db_srv_ScheduledControls_withDefault}                   ${2030.5CsipAusServerdbDir}/2030_5_srv_Scheduled_Default_Controls_offline.xml
${db_srv_ScheduledControls_withDefault_dcap10s}                   ${2030.5CsipAusServerdbDir}/2030_5_srv_dcap10s_Scheduled_Default_Controls.xml
${serverConfig_csipaus_Scheduled_Controls}              ${2030.5CsipAusServerdbDir}/2030_5_scheduled_control_csip_aus.xml

${config_2030_time_offline_switch_to_default_CSIPAUS}                ${2030.5FilesDir}/2030_5_time_offline_switch_to_default_CSIPAUS.xml
${config_2030_dcap_offline_switch_to_default_CSIPAUS}                ${2030.5FilesDir}/2030_5_decap_offline_switch_to_default_CSIPAUS.xml
${config_2030_time_offline_continue_with_schedule_CSIPAUS}                ${2030.5FilesDir}/2030_5_time_offline_continue_with_schedule_CSIPAUS.xml
${config_2030_dcap_offline_continue_with_schedule_CSIPAUS}                ${2030.5FilesDir}/2030_5_decap_offline_continue_with_schedule_CSIPAUS.xml
#newtestcases

${offlineTimeout}                   ${23}

${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
${mqtt_sim_path}                    /home/${EXT_DEV_USERNAME}/mqttsim
${mqtt_sim}                         ${TestFilesCommonDir}/MQTT
${mqtt_py}                           mqttsim.py    

${schedule_db_defaultcontrol_opModfixedW}                  ${serverdbDir}/schedule_srv_opModfixedW_offlinedefault.xml

*** Keywords ***
Download Configuration and apply
    [Arguments]    ${configfilelocation}
    ${bundlelocation}=    Make Config Bundle    ${configfilelocation}
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz
    Apply configuration
Get Second Value For Tag
    [Arguments]    ${json_list}    ${tag}
    ${value_list}=    Create List    # Initialize an empty list to store all values for the tag
    FOR    ${json_string}    IN    @{json_list}
        ${json_object}=    Convert string to json    ${json_string}
        ${jsonpath}=    Set Variable    $.${tag}    # Build JSONPath for the tag
        ${temp_value}=    Get value from json    ${json_object}    ${jsonpath}
        Run Keyword If    '${temp_value}' != 'null' and '${temp_value}' != '' and len(${temp_value}) > 0    Append To List    ${value_list}    ${temp_value}[0]
    END
    Log    Final list after loop: ${value_list}
    ${list_size}=    Get Length    ${value_list}
    Run Keyword If    ${list_size} > 1    Get From List    ${value_list}    1    ELSE    Return    "Less than two values found for ${tag}"
    [Return]    ${value_list}[1]
Get first value from custom template msg List
    [Arguments]    ${json_list}    ${tag}
    ${value_list}=    Create List
    FOR    ${json_string}    IN    @{json_list}
        ${json_object}=    Convert string to json    ${json_string}
        ${jsonpath}=    Set Variable    $.${tag}
        ${temp_value}=    Get value from json    ${json_object}    ${jsonpath}
        Run Keyword If    len(${temp_value}) > 0    Append To List    ${value_list}    ${temp_value}[0]
    END
    Log    Final list after loop: ${value_list}
    Run Keyword If    len(${value_list}) > 0    Return From Keyword    ${value_list}[0]
    [Return]    ${EMPTY}

*** Test Cases ***
Ieee2030.5-CSIP2023-Offline-Wrt-Time-Switch-To-Defaultcontrol
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl} 
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=off/off
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop portForwarder
    ...    AND    post teardown actions
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply   ${config_blank}

    ${currtime}=    get current time from server
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW}    ${currtime}    ${0}     ${3600}
    Set 2030.5 ip and broker ip in configuration file for portforwarding    ${config_2030_time_offline_switch_to_default}

    
    ${recvdMsg1}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    Set test Variable    ${recvdMsg1} 
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg1}    ${4}
    Log    ${recvdMsg1}
    Set Suite Variable     ${defandSchedControls}    ${recvdMsg1}
    
    Should Contain Client default Response   1
    Should Contain Client default Response   2
    ${olddeftime_start}=    evaluate    int(${resptime})
    Should Contain Client default Response   7
    ${olddeftime_super}=    evaluate    int(${resptime})
    Should Contain Client Schedule Response    1
    Should Contain Client Schedule Response    2
    ${oldschtime_start}=    evaluate    int(${resptime})
    # making Server offline
    stop portForwarder     
    MQTTLibrary.Unsubscribe    topic=off/off
    ${recvdMsg2}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${recvdMsg2}    ${2}
    Log    ${recvdMsg2}
    Set Suite Variable     ${offlineValue}   ${recvdMsg2}

    
    MQTTLibrary.Unsubscribe    topic=off/off
    ${recvdMsg3}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000

    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Contain Client Schedule Response    6
    Should Contain Client default Response   2
    Should Be True    ${olddeftime_start} < ${resptime}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    15x    1s    Length should be      ${recvdMsg3}    ${2}
    Log    ${recvdMsg3}
    Should Contain Client Schedule Response    2
    Should Be True    ${oldschtime_start} < ${resptime}
    Should Contain Client default Response   7
     Should Be True    ${olddeftime_super} < ${resptime}
    Set Suite Variable     ${onlineValue}   ${recvdMsg3}
Ieee2030.5-CSIP2023-Offline-Wrt-Time-Switch-To-Defaultcontrol-opModMaxLimWAbsorb
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModMaxLimWAbsorb  
    Should Be Equal As Numbers    ${value1}    ${5000}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModMaxLimWAbsorb  
    Should Be Equal As Numbers    ${value1}    ${5555}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     opModMaxLimWAbsorb
    Should Be Equal As Numbers    ${value2}    ${5000}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    opModMaxLimWAbsorb  
    Should Be Equal As Numbers    ${value3}    ${5555}
Ieee2030.5-CSIP2023-Offline-Wrt-Time-Switch-To-Defaultcontrol-opModMaxLimWInject
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModMaxLimWInject  
    Should Be Equal As Numbers    ${value1}    ${6000}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModMaxLimWInject  
    Should Be Equal As Numbers    ${value1}    ${6666}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     opModMaxLimWInject
    Should Be Equal As Numbers    ${value2}    ${6000}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    opModMaxLimWInject  
    Should Be Equal As Numbers    ${value3}    ${6666}



Ieee2030.5-CSIP2023-Offline-Wrt-Dcap-Switch-To-Defaultcontrol
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv__dcap10s_defaultControl} 
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=off/off
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop portForwarder
    ...    AND    post teardown actions
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply   ${config_blank}

    Set Suite Variable    ${defandSchedControls}    ${EMPTY}
    Set Suite Variable    ${offlineValue}    ${EMPTY}
    Set Suite Variable    ${onlineValue}    ${EMPTY}
    ${currtime}=    get current time from server
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW}    ${currtime}    ${0}     ${3600}
    Set 2030.5 ip and broker ip in configuration file for portforwarding    ${config_2030_dcap_offline_switch_to_default}

    
    ${recvdMsg1}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    Set test Variable    ${recvdMsg1} 
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg1}    ${4}
    Log    ${recvdMsg1}
    Set Suite Variable     ${defandSchedControls}    ${recvdMsg1}
    
    Should Contain Client default Response   1
    Should Contain Client default Response   2
    ${olddeftime_start}=    evaluate    int(${resptime})
    Should Contain Client default Response   7
    ${olddeftime_super}=    evaluate    int(${resptime})
    Should Contain Client Schedule Response    1
    Should Contain Client Schedule Response    2
    ${oldschtime_start}=    evaluate    int(${resptime})
    # making Server offline
    stop portForwarder     
    MQTTLibrary.Unsubscribe    topic=off/off
    ${recvdMsg2}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${recvdMsg2}    ${2}
    Log    ${recvdMsg2}
    Set Suite Variable     ${offlineValue}   ${recvdMsg2}

    
    MQTTLibrary.Unsubscribe    topic=off/off
    ${recvdMsg3}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Contain Client Schedule Response    6
    Should Contain Client default Response   2
    Should Be True    ${olddeftime_start} < ${resptime}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    15x    1s    Length should be      ${recvdMsg3}    ${2}
    Log    ${recvdMsg3}
    Should Contain Client Schedule Response    2
    Should Be True    ${oldschtime_start} < ${resptime}
    Should Contain Client default Response   7
    Should Be True    ${olddeftime_super} < ${resptime}
    Set Suite Variable     ${onlineValue}   ${recvdMsg3}

Ieee2030.5-CSIP2023-Offline-Wrt-Dcap-Switch-To-Defaultcontrol-opModMaxLimWAbsorb
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModMaxLimWAbsorb  
    Should Be Equal As Numbers    ${value1}    ${5000}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModMaxLimWAbsorb  
    Should Be Equal As Numbers    ${value1}    ${5555}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     opModMaxLimWAbsorb
    Should Be Equal As Numbers    ${value2}    ${5000}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    opModMaxLimWAbsorb  
    Should Be Equal As Numbers    ${value3}    ${5555}
Ieee2030.5-CSIP2023-Offline-Wrt-Dcap-Switch-To-Defaultcontrol-opModMaxLimWInject
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModMaxLimWInject  
    Should Be Equal As Numbers    ${value1}    ${6000}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModMaxLimWInject  
    Should Be Equal As Numbers    ${value1}    ${6666}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     opModMaxLimWInject
    Should Be Equal As Numbers    ${value2}    ${6000}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    opModMaxLimWInject  
    Should Be Equal As Numbers    ${value3}    ${6666}

Ieee2030.5-CSIP2023-Offline-Wrt-Time-Continue-with-schedule
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl} 
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=off/off
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop portForwarder
    ...    AND    post teardown actions
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply   ${config_blank}

    Set Suite Variable    ${defandSchedControls}    ${EMPTY}
    Set Suite Variable    ${offlineValue}    ${EMPTY}
    Set Suite Variable    ${onlineValue}    ${EMPTY}
    ${currtime}=    get current time from server
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW}    ${currtime}    ${0}     ${3600}
    Set 2030.5 ip and broker ip in configuration file for portforwarding    ${config_2030_time_offline_continue_with_schedule}

    
    ${recvdMsg1}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    Set test Variable    ${recvdMsg1} 
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg1}    ${4}
    Log    ${recvdMsg1}
    Set Suite Variable     ${defandSchedControls}    ${recvdMsg1}
    
    Should Contain Client default Response   1
    Should Contain Client default Response   2
    Should Contain Client default Response   7
    Should Contain Client Schedule Response    1
    Should Contain Client Schedule Response    2
    # making Server offline
    stop portForwarder     
    sleep    ${offlineTimeout}
    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000
    sleep   10s
    Length should be    ${defandSchedControls}    ${4}
    
Ieee2030.5-CSIP2023-Offline-Wrt-Time-Continue-with-schedule-opModMaxLimWAbsorb
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModMaxLimWAbsorb  
    Should Be Equal As Numbers    ${value1}    ${5000}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModMaxLimWAbsorb  
    Should Be Equal As Numbers    ${value1}    ${5555}
    
Ieee2030.5-CSIP2023-Offline-Wrt-Time-Continue-with-schedule-opModMaxLimWInject
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModMaxLimWInject  
    Should Be Equal As Numbers    ${value1}    ${6000}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModMaxLimWInject  
    Should Be Equal As Numbers    ${value1}    ${6666}
Ieee2030.5-CSIP2023-Offline-Wrt-Dcap-Continue-with-schedule
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv__dcap10s_defaultControl} 
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=off/off
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop portForwarder
    ...    AND    post teardown actions
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply   ${config_blank}

    Set Suite Variable    ${defandSchedControls}    ${EMPTY}
    Set Suite Variable    ${offlineValue}    ${EMPTY}
    Set Suite Variable    ${onlineValue}    ${EMPTY}
    ${currtime}=    get current time from server
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_MaxLimW}    ${currtime}    ${0}     ${3600}
    Set 2030.5 ip and broker ip in configuration file for portforwarding    ${config_2030_dcap_offline_continue_with_schedule}

    
    ${recvdMsg1}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    Set test Variable    ${recvdMsg1} 
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg1}    ${4}
    Log    ${recvdMsg1}
    Set Suite Variable     ${defandSchedControls}    ${recvdMsg1}
    
    Should Contain Client default Response   1
    Should Contain Client default Response   2
    Should Contain Client default Response   7
    Should Contain Client Schedule Response    1
    Should Contain Client Schedule Response    2
    # making Server offline
    stop portForwarder     
    sleep    ${offlineTimeout}
    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000
    sleep    10s
    Length should be    ${defandSchedControls}    ${4}

Ieee2030.5-CSIP2023-Offline-Wrt-Dcap-Continue-with-schedule-opModMaxLimWAbsorb
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModMaxLimWAbsorb  
    Should Be Equal As Numbers    ${value1}    ${5000}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModMaxLimWAbsorb  
    Should Be Equal As Numbers    ${value1}    ${5555}
   
Ieee2030.5-CSIP2023-Offline-Wrt-Dcap-Continue-with-schedule-opModMaxLimWInject
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModMaxLimWInject  
    Should Be Equal As Numbers    ${value1}    ${6000}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModMaxLimWInject  
    Should Be Equal As Numbers    ${value1}    ${6666}

Ieee2030.5-CSIPAUS-Offline-Wrt-Time-Switch-To-Defaultcontrol
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls_withDefault} 
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=off/off
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop portForwarder
    ...    AND    post teardown actions
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply   ${config_blank}

    Set Suite Variable    ${defandSchedControls}    ${EMPTY}
    Set Suite Variable    ${offlineValue}    ${EMPTY}
    Set Suite Variable    ${onlineValue}    ${EMPTY}
    ${currtime}=    get current time from server
    Schedule controls in server db file for start time in epoc and duration    ${serverConfig_csipaus_Scheduled_Controls}    ${currtime}    ${0}     ${3600}
    Set 2030.5 ip and broker ip in configuration file for portforwarding    ${config_2030_time_offline_switch_to_default_CSIPAUS}

    
    ${recvdMsg1}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    Set test Variable    ${recvdMsg1} 
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg1}    ${8}
    Log    ${recvdMsg1}
    Set Suite Variable     ${defandSchedControls}    ${recvdMsg1}

    Should Contain Client Schedule Response    1
    Should Contain Client Schedule Response    2
    # making Server offline
    stop portForwarder     
    MQTTLibrary.Unsubscribe    topic=off/off
    ${recvdMsg2}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${recvdMsg2}    ${4}
    Log    ${recvdMsg2}
    Set Suite Variable     ${offlineValue}   ${recvdMsg2}

    
    MQTTLibrary.Unsubscribe    topic=off/off
    ${recvdMsg3}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Contain Client Schedule Response    6

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    15x    1s    Length should be      ${recvdMsg3}    ${4}
    Log    ${recvdMsg3}
    Set Suite Variable     ${onlineValue}   ${recvdMsg3}
Ieee2030.5-CSIPAUS-Offline-Wrt-Time-Switch-To-Defaultcontrol-opModExpLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModExpLimW  
    Should Be Equal As Numbers    ${value1}    ${10}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModExpLimW  
    Should Be Equal As Numbers    ${value1}    ${100}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     opModExpLimW
    Should Be Equal As Numbers    ${value2}    ${10}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    opModExpLimW  
    Should Be Equal As Numbers    ${value3}    ${100}
Ieee2030.5-CSIPAUS-Offline-Wrt-Time-Switch-To-Defaultcontrol-opModImpLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModImpLimW  
    Should Be Equal As Numbers    ${value1}    ${20}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModImpLimW  
    Should Be Equal As Numbers    ${value1}    ${200}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     opModImpLimW
    Should Be Equal As Numbers    ${value2}    ${20}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    opModImpLimW  
    Should Be Equal As Numbers    ${value3}    ${200}
Ieee2030.5-CSIPAUS-Offline-Wrt-Time-Switch-To-Defaultcontrol-opModGenLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModGenLimW  
    Should Be Equal As Numbers    ${value1}    ${30}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModGenLimW  
    Should Be Equal As Numbers    ${value1}    ${300}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     opModGenLimW
    Should Be Equal As Numbers    ${value2}    ${30}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    opModGenLimW  
    Should Be Equal As Numbers    ${value3}    ${300}
Ieee2030.5-CSIPAUS-Offline-Wrt-Time-Switch-To-Defaultcontrol-opModLoadLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModLoadLimW  
    Should Be Equal As Numbers    ${value1}    ${40}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModLoadLimW  
    Should Be Equal As Numbers    ${value1}    ${400}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     opModLoadLimW
    Should Be Equal As Numbers    ${value2}    ${40}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    opModLoadLimW  
    Should Be Equal As Numbers    ${value3}    ${400}

Ieee2030.5-CSIPAUS-Offline-Wrt-Dcap-Switch-To-Defaultcontrol
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls_withDefault_dcap10s} 
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=off/off
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop portForwarder
    ...    AND    post teardown actions
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply   ${config_blank}

    Set Suite Variable    ${defandSchedControls}    ${EMPTY}
    Set Suite Variable    ${offlineValue}    ${EMPTY}
    Set Suite Variable    ${onlineValue}    ${EMPTY}
    ${currtime}=    get current time from server
    Schedule controls in server db file for start time in epoc and duration    ${serverConfig_csipaus_Scheduled_Controls}    ${currtime}    ${0}     ${3600}
    Set 2030.5 ip and broker ip in configuration file for portforwarding    ${config_2030_dcap_offline_switch_to_default_CSIPAUS}

    
    ${recvdMsg1}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    Set test Variable    ${recvdMsg1} 
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg1}    ${8}
    Log    ${recvdMsg1}
    Set Suite Variable     ${defandSchedControls}    ${recvdMsg1}

    Should Contain Client Schedule Response    1
    Should Contain Client Schedule Response    2
    # making Server offline
    stop portForwarder     
    MQTTLibrary.Unsubscribe    topic=off/off
    ${recvdMsg2}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    Length should be      ${recvdMsg2}    ${4}
    Log    ${recvdMsg2}
    Set Suite Variable     ${offlineValue}   ${recvdMsg2}

    
    MQTTLibrary.Unsubscribe    topic=off/off
    ${recvdMsg3}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Contain Client Schedule Response    6

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    15x    1s    Length should be      ${recvdMsg3}    ${4}
    Log    ${recvdMsg3}
    Set Suite Variable     ${onlineValue}   ${recvdMsg3}

Ieee2030.5-CSIPAUS-Offline-Wrt-Dcap-Switch-To-Defaultcontrol-opModExpLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModExpLimW  
    Should Be Equal As Numbers    ${value1}    ${10}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModExpLimW  
    Should Be Equal As Numbers    ${value1}    ${100}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     opModExpLimW
    Should Be Equal As Numbers    ${value2}    ${10}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    opModExpLimW  
    Should Be Equal As Numbers    ${value3}    ${100}
Ieee2030.5-CSIPAUS-Offline-Wrt-Dcap-Switch-To-Defaultcontrol-opModImpLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModImpLimW  
    Should Be Equal As Numbers    ${value1}    ${20}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModImpLimW  
    Should Be Equal As Numbers    ${value1}    ${200}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     opModImpLimW
    Should Be Equal As Numbers    ${value2}    ${20}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    opModImpLimW  
    Should Be Equal As Numbers    ${value3}    ${200}
Ieee2030.5-CSIPAUS-Offline-Wrt-Dcap-Switch-To-Defaultcontrol-opModGenLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModGenLimW  
    Should Be Equal As Numbers    ${value1}    ${30}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModGenLimW  
    Should Be Equal As Numbers    ${value1}    ${300}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     opModGenLimW
    Should Be Equal As Numbers    ${value2}    ${30}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    opModGenLimW  
    Should Be Equal As Numbers    ${value3}    ${300}
Ieee2030.5-CSIPAUS-Offline-Wrt-Dcap-Switch-To-Defaultcontrol-opModLoadLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModLoadLimW  
    Should Be Equal As Numbers    ${value1}    ${40}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModLoadLimW  
    Should Be Equal As Numbers    ${value1}    ${400}

    ${value2}=    Get first value from custom template msg List      ${offlineValue}     opModLoadLimW
    Should Be Equal As Numbers    ${value2}    ${40}

    ${value3}=    Get first value from custom template msg List      ${onlineValue}    opModLoadLimW  
    Should Be Equal As Numbers    ${value3}    ${400}
Ieee2030.5-CSIPAUS-Offline-Wrt-Time-Continue-with-schedule
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls_withDefault} 
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=off/off
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop portForwarder
    ...    AND    post teardown actions
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply   ${config_blank}

    Set Suite Variable    ${defandSchedControls}    ${EMPTY}
    Set Suite Variable    ${offlineValue}    ${EMPTY}
    Set Suite Variable    ${onlineValue}    ${EMPTY}
    ${currtime}=    get current time from server
    Schedule controls in server db file for start time in epoc and duration    ${serverConfig_csipaus_Scheduled_Controls}    ${currtime}    ${0}     ${3600}
    Set 2030.5 ip and broker ip in configuration file for portforwarding    ${config_2030_time_offline_continue_with_schedule_CSIPAUS}

    
    ${recvdMsg1}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    Set test Variable    ${recvdMsg1} 
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg1}    ${8}
    Log    ${recvdMsg1}
    Set Suite Variable     ${defandSchedControls}    ${recvdMsg1}
    Should Contain Client Schedule Response    1
    Should Contain Client Schedule Response    2
    # making Server offline
    stop portForwarder     
    sleep    ${offlineTimeout}
    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000
    sleep   10s
    Length should be    ${defandSchedControls}    ${8}

Ieee2030.5-CSIPAUS-Offline-Wrt-Time-Continue-with-schedule-opModExpLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModExpLimW  
    Should Be Equal As Numbers    ${value1}    ${10}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModExpLimW  
    Should Be Equal As Numbers    ${value1}    ${100}
    
Ieee2030.5-CSIPAUS-Offline-Wrt-Time-Continue-with-schedule-opModImpLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModImpLimW  
    Should Be Equal As Numbers    ${value1}    ${20}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModImpLimW  
    Should Be Equal As Numbers    ${value1}    ${200}

Ieee2030.5-CSIPAUS-Offline-Wrt-Time-Continue-with-schedule-opModGenLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModGenLimW  
    Should Be Equal As Numbers    ${value1}    ${30}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModGenLimW  
    Should Be Equal As Numbers    ${value1}    ${300}

Ieee2030.5-CSIPAUS-Offline-Wrt-Time-Continue-with-schedule-opModLoadLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModLoadLimW  
    Should Be Equal As Numbers    ${value1}    ${40}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModLoadLimW  
    Should Be Equal As Numbers    ${value1}    ${400}


Ieee2030.5-CSIPAUS-Offline-Wrt-Dcap-Continue-with-schedule
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls_withDefault_dcap10s} 
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=off/off
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop portForwarder
    ...    AND    post teardown actions
    ...    AND    stop 2030.5 server
    ...    AND    Download Configuration and apply   ${config_blank}

    Set Suite Variable    ${defandSchedControls}    ${EMPTY}
    Set Suite Variable    ${offlineValue}    ${EMPTY}
    Set Suite Variable    ${onlineValue}    ${EMPTY}
    ${currtime}=    get current time from server
    Schedule controls in server db file for start time in epoc and duration    ${serverConfig_csipaus_Scheduled_Controls}    ${currtime}    ${0}     ${3600}
    Set 2030.5 ip and broker ip in configuration file for portforwarding    ${config_2030_dcap_offline_continue_with_schedule_CSIPAUS}

    
    ${recvdMsg1}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    Set test Variable    ${recvdMsg1} 
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be      ${recvdMsg1}    ${8}
    Log    ${recvdMsg1}
    Set Suite Variable     ${defandSchedControls}    ${recvdMsg1}
    
    Should Contain Client Schedule Response    1
    Should Contain Client Schedule Response    2
    # making Server offline
    stop portForwarder     
    MQTTLibrary.Unsubscribe    topic=off/off
    ${recvdMsg2}=    MQTTLibrary.Subscribe    topic=off/off  qos=${0}  timeout=${0}    limit=${0}
    sleep    ${offlineTimeout}
    Length should be      ${recvdMsg2}    ${0}
    Log    ${recvdMsg2}
    Set Suite Variable     ${offlineValue}   ${recvdMsg2}
    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000
    sleep    10s
    Length should be    ${defandSchedControls}    ${8}

Ieee2030.5-CSIPAUS-Offline-Wrt-Dcap-Continue-with-schedule-opModExpLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModExpLimW  
    Should Be Equal As Numbers    ${value1}    ${10}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModExpLimW  
    Should Be Equal As Numbers    ${value1}    ${100} 

Ieee2030.5-CSIPAUS-Offline-Wrt-Dcap-Continue-with-schedule-opModImpLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModImpLimW  
    Should Be Equal As Numbers    ${value1}    ${20}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModImpLimW  
    Should Be Equal As Numbers    ${value1}    ${200}

Ieee2030.5-CSIPAUS-Offline-Wrt-Dcap-Continue-with-schedule-opModGenLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModGenLimW  
    Should Be Equal As Numbers    ${value1}    ${30}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModGenLimW  
    Should Be Equal As Numbers    ${value1}    ${300}

Ieee2030.5-CSIPAUS-Offline-Wrt-Dcap-Continue-with-schedule-opModLoadLimW
    [Documentation]      To verify if default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    ${value1}=    Get first value from custom template msg List      ${defandSchedControls}    opModLoadLimW  
    Should Be Equal As Numbers    ${value1}    ${40}
    ${value1}=    Get Second Value for Tag      ${defandSchedControls}    opModLoadLimW  
    Should Be Equal As Numbers    ${value1}    ${400}
