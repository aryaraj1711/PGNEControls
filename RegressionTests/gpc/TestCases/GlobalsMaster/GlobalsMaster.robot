*** Settings ***
Resource                Resource.robot
Resource                ../../GlobalResources/DNP3_S_SimulatorResource.robot
Resource                ../IEEE2030.5/Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Setup 2030.5 server
...    AND        Pull and tag docker image from repo    ${DNP3_SimImageName}

Suite Teardown    Run Keywords    Remove 2030.5server    
...    AND        Close all connections


*** Variables ***   

${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}

${conf_scaninterval_framesentcounter}                                  ${GlobalsMasterConfDir}/config_globalsMaster_scanInterval_frameSentCounter.xml
${conf_timesyncValidClockTime_1min}                                    ${GlobalsMasterConfDir}/config_globalsMaster_timesyncValidClockTime_1min.xml
${conf_ieee20305_channelhealthiness}                                   ${GlobalsMasterConfDir}/config_globalsMaster_ieee20305ChannelHealthiness.xml

${ieee20305_db_timesyncValidClockTimeLessThanDcapPollrate}             ${serverdbDir}/2030_5_srv_GlobMaster_TimesyncValidTimeLessThanDcapPollrate.xml
${ieee20305_db_timesyncValidClockTimeGreaterThanDcapPollrate}          ${serverdbDir}/2030_5_srv_GlobMaster_TimesyncValidTimeGreaterThanDcapPollrate.xml
${ieee20305_db_channelHealthinessDcap60sPollRate}                      ${serverdbDir}/2030_5_srv_GlobMaster_ChannelHealthinessDcap60sPollRate.xml

*** Test Cases ***
GlobalMaster-ScanIntervalVerification-FrameSentCounter
    [Tags]        protocol_globalsmx
    [setup]       Run Keywords    start DNP3 simulator    
    ...    AND    Wait Until Keyword Succeeds    7x    1s    configure DNP3 simulator     Analog Input    ${1}  
    ...    AND    Set dnp3 ip in configuration file     ${conf_scaninterval_framesentcounter}    Node_1
    ...    AND    Set Broker IP And Download Configuration     ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop DNP3S simulator
    ...    AND    Close all connections

    ${eventPublishes}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${0}
    Sleep    50s
    ${Events}=    Get Length    ${eventPublishes}
    Should Be True    ${Events}>=5
    Log    ${Events}
    Verify the event value publish intervals    ${5}    ${eventPublishes}

GlobalMaster-IEEE20305ChannelHealthinessEvents-OnlineStartup-SubsequentOffline-BackOnline
    [Tags]        protocol_globalsmx    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and broker ip in configuration file     ${conf_ieee20305_channelhealthiness}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    Close all connections

    ${eventPublishes}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher1  qos=${0}  timeout=${0}    limit=${0}
    start 2030.5 server    blank=${1}
    Configure 2030.5 server    ${ieee20305_db_channelHealthinessDcap60sPollRate}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    5x    1s    Wait for TimeSync poll Completion    ${1}
    Wait Until Keyword Succeeds    11x    1s    Should Not Be Empty    ${eventPublishes}
    ${event_count}=    Get Length    ${eventPublishes}
    Should Be Equal    ${1}    ${event_count}
    ${initial_event}=    Set Variable    ${eventPublishes}[0]
    ${publishDict}=    evaluate    json.loads('''${initial_event}''')    json
    ${GENPOINT}=    Get From Dictionary    ${publishDict}    GENPOINT
    ${msg_val}=    Get From Dictionary    ${GENPOINT}[0]    Value
    ${msg_val}=    Convert To Integer    ${msg_val}
    Should Be Equal    ${msg_val}    ${0}

    Wait Until Keyword Succeeds    32x    2s    Wait for TimeSync poll Completion    ${2}
    stop 2030.5 server 
    Wait Until Keyword Succeeds    42x    2s    Wait for Event Publishes    ${eventPublishes}    ${2}
    ${event_count}=    Get Length    ${eventPublishes}
    Should Be Equal    ${2}    ${event_count}
    ${offline_event}=    Set Variable    ${eventPublishes}[1]
    ${publishDict}=    evaluate    json.loads('''${offline_event}''')    json
    ${GENPOINT}=    Get From Dictionary    ${publishDict}    GENPOINT
    ${msg_val}=    Get From Dictionary    ${GENPOINT}[0]    Value
    ${msg_val}=    Convert To Integer    ${msg_val}
    Should Be Equal    ${msg_val}    ${3}

    start 2030.5 server    blank=${1}
    Configure 2030.5 server    ${ieee20305_db_channelHealthinessDcap60sPollRate}
    Wait Until Keyword Succeeds    11x    1s    Wait for TimeSync poll Completion    ${1}
    Wait Until Keyword Succeeds    11x    1s    Wait for Event Publishes    ${eventPublishes}    ${3}
    ${event_count}=    Get Length    ${eventPublishes}
    Should Be Equal    ${3}    ${event_count}
    ${secondonline_event}=    Set Variable    ${eventPublishes}[2]
    ${publishDict}=    evaluate    json.loads('''${secondonline_event}''')    json
    ${GENPOINT}=    Get From Dictionary    ${publishDict}    GENPOINT
    ${msg_val}=    Get From Dictionary    ${GENPOINT}[0]    Value
    ${msg_val}=    Convert To Integer    ${msg_val}
    Should Be Equal    ${msg_val}    ${0}

GlobalMaster-IEEE20305-TimeSyncEvents-HealthyTimeSync-ValidTimeSyncLessthanDcapPollRate   
    [Tags]        protocol_globalsmx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and broker ip in configuration file     ${conf_timesyncValidClockTime_1min}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.disconnect
    ...    AND    Close all connections

    ${eventPublishes}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${0}
    start 2030.5 server    blank=${1}
    Configure 2030.5 server    ${ieee20305_db_timesyncValidClockTimeLessThanDcapPollrate}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    65x    2s    Wait for TimeSync poll Completion    ${2}    #Waiting for 2 dcap polls (pollrate- 120 seconds)
    ${epochs_tsync}=    Get pollcount and timestamp of resource    /tm
    ${count_DeviceCapability}=    Get pollcount and timestamp of resource    /dcap
    Log    ${epochs_tsync}
    Log    ${count_DeviceCapability}
    Log    ${eventPublishes}
    ${eventPublishes}=    Remove initial unhealthy event    ${eventPublishes}
    Verify timesync and related event values     ${epochs_tsync}    ${eventPublishes}
    
GlobalMaster-IEEE20305-TimeSyncEvents-HealthyTimeSync-ValidTimeSyncGreaterthanDcapPollRate
    [Tags]        protocol_globalsmx
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and broker ip in configuration file     ${conf_timesyncValidClockTime_1min}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.disconnect
    ...    AND    Close all connections

    ${eventPublishes}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${0}
    start 2030.5 server    blank=${1}
    Configure 2030.5 server    ${ieee20305_db_timesyncValidClockTimeGreaterThanDcapPollrate}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    32x    2s    Wait for TimeSync poll Completion    ${2}
    ${epochs_tsync}=    Get pollcount and timestamp of resource    /tm
    ${epochs_DeviceCapability}=    Get pollcount and timestamp of resource    /dcap
    Log    ${epochs_tsync}
    Log    ${epochs_DeviceCapability}
    Log    ${eventPublishes}

    ${epochs_tsync_dict}=    Convert To Dictionary    ${epochs_tsync}
    ${timesync_epoch}=    Get From Dictionary    ${epochs_tsync_dict}    ${1}
    ${timesync_epoch}=    Convert To Number    ${timesync_epoch}    ${0}

    ${eventPublishes}=    Remove initial unhealthy event    ${eventPublishes}
    ${timesync_events}=    Get Length    ${eventPublishes}
    Should Be Equal    ${1}    ${timesync_events}

    ${timesync_event}=    Set Variable    ${eventPublishes}[0]
    ${publishDict}=    evaluate    json.loads('''${timesync_event}''')    json
    ${GENPOINT}=    Get From Dictionary    ${publishDict}    GENPOINT
    ${msg_val}=    Get From Dictionary    ${GENPOINT}[0]    Value
    ${msg_val}=    Convert To Integer    ${msg_val}
    Should Be Equal    ${msg_val}    ${0}

    ${msg_time}=    Get From Dictionary    ${GENPOINT}[0]    Time
    ${msg_time}=    Convert To Integer    ${msg_time}
    ${msg_time}=    Evaluate    ${msg_time}/${1000}
    ${msg_time}=    Convert To Number    ${msg_time}    ${0}
    ${tolerance}=    Evaluate    abs(${timesync_epoch}-${msg_time})
    Should Be True    ${tolerance} <= ${1}
