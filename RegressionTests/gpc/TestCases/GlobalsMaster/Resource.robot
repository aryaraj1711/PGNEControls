*** Settings ***
Resource           ../../GlobalResources/Resource.robot
Resource           ../MQTT/mqttPeerResource.robot

*** Variables ***

${GlobalsMasterConfDir}            ${TestFilesCommonDir}/GlobalsMaster 
${loopvar}                         ${0}

*** Keywords ***

Verify the event value publish intervals
    [Arguments]    ${count}    ${jsonpublishes}

    Should Not Be Empty    ${jsonpublishes}
    Log    ${jsonpublishes}
    FOR    ${msg_str}    IN    @{jsonpublishes}
        ${publishDict}=    evaluate    json.loads('''${msg_str}''')    json
        ${GENPOINT}=    Get From Dictionary    ${publishDict}    GENPOINT
        ${msg_val}=    Get From Dictionary    ${GENPOINT}[0]    Value
        ${msg_val}=    Convert To Integer    ${msg_val}
        ${msg_time}=    Get From Dictionary    ${GENPOINT}[0]    Time
        ${msg_time}=    Convert To Integer    ${msg_time}
        IF    ${loopvar} != ${0}
            Should Be True    ${msg_val_pre}!=${msg_val}
            ${interval_secs}=    Evaluate    ${${msg_time}/${1000}}-${msg_tim_pre}/${1000}
            ${interval_secs}=    Convert To Number   ${interval_secs}    ${0}
            Should Be Equal As Numbers    ${interval_secs}    ${10}
        END
        ${msg_tim_pre}=    Set Variable    ${msg_time}
        ${msg_val_pre}=    Set Variable    ${msg_val}
        ${loopvar}=    Set Variable    ${loopvar}+${1}
    END

Verify timesync and related event values
    [Arguments]     ${timesync_epochs}    ${eventpublishes}

    ${timesync_epochs}=    Convert To Dictionary    ${timesync_epochs}
    ${initial_timesync}=    Get From Dictionary    ${timesync_epochs}    ${1}
    ${initial_timesync}=    Convert To Integer    ${initial_timesync}
    ${second_timesync}=    Get From Dictionary    ${timesync_epochs}    ${2}
    ${second_timesync}=    Convert To Integer    ${second_timesync}
    Log    ${timesync_epochs}
    FOR    ${msg_str}    IN    @{eventpublishes}
        ${publishDict}=    evaluate    json.loads('''${msg_str}''')    json
        ${GENPOINT}=    Get From Dictionary    ${publishDict}    GENPOINT
        ${msg_val}=    Get From Dictionary    ${GENPOINT}[0]    Value
        ${msg_val}=    Convert To Integer    ${msg_val}
        ${msg_time}=    Get From Dictionary    ${GENPOINT}[0]    Time
        ${msg_time}=    Convert To Integer    ${msg_time}
        IF    ${loopvar} == ${0}
            Should Be Equal    ${msg_val}    ${0}
            ${msg_time}=    Evaluate    ${msg_time}/${1000}   
            ${msg_time}=    Convert To Number    ${msg_time}    ${0}
            Should Be Equal As Numbers    ${msg_time}    ${initial_timesync}
        ELSE IF    ${loopvar} == ${1} 
            Should Be Equal    ${msg_val}    ${3}
            ${msg_time}=    Evaluate    ${msg_time}/${1000}
            ${msg_time}=    Convert To Number    ${msg_time}    ${0}
            ${sync_expirytime}=    Evaluate     ${initial_timesync}+${60}
            Should Be Equal As Numbers    ${msg_time}    ${sync_expirytime}
        ELSE IF    ${loopvar} == ${2}
            Should Be Equal    ${msg_val}    ${0}
            ${msg_time}=    Evaluate    ${msg_time}/${1000}   
            ${msg_time}=    Convert To Number    ${msg_time}    ${0}
            Should Be Equal As Numbers    ${msg_time}    ${second_timesync}
        END 
        ${msg_val}=    Convert To Integer    ${msg_val}
        ${loopvar}=    Set Variable    ${loopvar}+${1}
    END

Wait for TimeSync poll Completion
    [Arguments]    ${exp_count}

    ${poll_count}=    Get pollcount of resource    /tm    
    Should Be Equal As Numbers    ${poll_count}    ${exp_count}

Remove initial unhealthy event
    [Arguments]     ${events}

    FOR    ${event}    IN    @{events}
        ${publishDict}=    evaluate    json.loads('''${event}''')    json
        ${GENPOINT}=    Get From Dictionary    ${publishDict}    GENPOINT
        ${msg_val}=    Get From Dictionary    ${GENPOINT}[0]    Value
        ${msg_val}=    Convert To Integer    ${msg_val}
        IF    ${msg_val}==${1}
            Remove Values From List    ${events}    ${event}
            Exit For Loop
        END
    END
    Log   ${events}
    [Return]    ${events}
    
Wait for Event Publishes
    [Arguments]    ${event_publishes}    ${exp_count}
    ${events}=    Get Length    ${event_publishes}
    Should Be Equal    ${events}    ${exp_count}    