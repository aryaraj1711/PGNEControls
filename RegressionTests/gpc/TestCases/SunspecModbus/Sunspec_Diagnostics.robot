*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 MQTTLibrary

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Close all connections

*** Variables ***
${config_channelHealthiness}                ${sunspecFilesDir}/Sunspec_channelHealthiness.xml

${offlineTimeout}    60

*** Keywords ***
verify healthiness
    [Arguments]    ${recvdMsg}    ${recvdMsg_bool}
    FOR    ${msg}    IN    @{recvdMsg}
        log    ${msg}    formatter=repr
        ${data}=    evaluate    json.loads('''${msg}''')    json
        ${recevdvalue}=    Get From Dictionary    ${data}    Value
        ${recevdvalue}=    Convert To Integer    ${recevdvalue}
        log    ${recevdvalue}
        Run Keyword And Continue On Failure    Run Keyword if    ${recevdvalue}!=${healthiness}    Fail    msg=Healthiness should be ${healthiness}
    END
    Log    ${recvdMsg_bool}    formatter=repr
    Should Not Be Empty    ${recvdMsg_bool}
    FOR    ${msg}    IN    @{recvdMsg_bool}
        log    ${msg}    formatter=repr
        ${data}=    evaluate    json.loads('''${msg}''')    json
        ${recevdvalue}=    Get From Dictionary    ${data}    Value
        ${recevdvalue}=    Convert To Boolean    ${recevdvalue}
        log    ${recevdvalue}
        ${healthiness_bool}=    Run keyword if    ${healthiness}==${0}    set variable    ${FALSE}
        ...    ELSE    set variable    ${TRUE}
        Run Keyword And Continue On Failure    Run Keyword if    ${recevdvalue}!=${healthiness_bool}    Fail    msg=Healthiness should be ${healthiness}
    END

*** Test Cases ***
DiagnosticTags-EventUpdation-SunspecModbusMasterCommunicationLoss
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_channelHealthiness}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/value
    ...    AND    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/bool
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop sunspec simulator
    ...    AND    fetch address sanitizer logs

    Log to Console    Subscribing...
    ${recvdMsg_bool}=    MQTTLibrary.Subscribe    topic=SyncConnect/channel/health/bool  qos=${1}  timeout=${0}    limit=${1}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=SyncConnect/channel/health/value  qos=${1}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    15x    2s    Should Not Be Empty    ${recvdMsg}
    Wait Until Keyword Succeeds    15x    2s    Should Not Be Empty    ${recvdMsg_bool}
    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/value
    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/bool
    Set test variable    ${healthiness}    ${0}

    verify healthiness    ${recvdMsg}    ${recvdMsg_bool}

    ${recvdMsg_bool}=    MQTTLibrary.Subscribe    topic=SyncConnect/channel/health/bool  qos=${1}  timeout=${0}    limit=${1}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=SyncConnect/channel/health/value  qos=${1}  timeout=${0}    limit=${1}
    stop sunspec simulator
    Wait Until Keyword Succeeds    15x    2s    Should Not Be Empty    ${recvdMsg}
    Wait Until Keyword Succeeds    15x    2s    Should Not Be Empty    ${recvdMsg_bool}
    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/value
    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/bool
    Set test variable    ${healthiness}    ${3}

    verify healthiness    ${recvdMsg}    ${recvdMsg_bool}

DiagnosticTags-EventUpdation-SunspecModbusMasterCommunicationRestoration
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_channelHealthiness}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/value
    ...    AND    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/bool
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop sunspec simulator
    ...    AND    fetch address sanitizer logs

    Log to Console    Subscribing...
    ${recvdMsg_bool}=    MQTTLibrary.Subscribe    topic=SyncConnect/channel/health/bool  qos=${1}  timeout=${0}    limit=${1}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=SyncConnect/channel/health/value  qos=${1}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    15x    2s    Should Not Be Empty    ${recvdMsg}
    Wait Until Keyword Succeeds    15x    2s    Should Not Be Empty    ${recvdMsg_bool}
    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/value
    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/bool
    Set test variable    ${healthiness}    ${0}

    verify healthiness    ${recvdMsg}    ${recvdMsg_bool}