*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 MQTTLibrary

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

*** Variables ***

${db_diagnostics}                                   ${serverdbDir}/2030_5_srv_diagnostics.xml

${config_channelHealthiness}                ${2030.5FilesDir}/2030_5_channelHealthiness.xml

${sunspecConfig_controls}    ${2030.5FilesDir}/dev_map_controls.xml
${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
${offlineTimeout}    60

*** Keywords ***
verify healthiness
    [Arguments]    ${recvdMsg}    ${recvdMsg_bool}
    # ${recvdMsg_bool}=    MQTTLibrary.Subscribe    topic=SyncConnect/channel/health/bool  qos=${1}  timeout=${30}    limit=${1}
    # Log    ${recvdMsg_bool}    formatter=repr
    # MQTTLibrary.Unsubscribe    SyncConnect/channel/health/bool
    # ${recvdMsg}=    MQTTLibrary.Subscribe    topic=SyncConnect/channel/health/value  qos=${1}  timeout=${30}    limit=${1}
    # Log    ${recvdMsg}    formatter=repr
    # MQTTLibrary.Unsubscribe    SyncConnect/channel/health/value
    # Should Not Be Empty    ${recvdMsg}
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

Set 2030.5 ip and broker ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    ${sunspec_simulator_ip}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

*** Test Cases ***


DiagnosticTags-EventUpdation-IEEE2030.5ClientCommunicationLoss
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_diagnostics}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_channelHealthiness}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server
    # ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    Log to Console    Subscribing...
    ${recvdMsg_bool}=    MQTTLibrary.Subscribe    topic=SyncConnect/channel/health/bool  qos=${1}  timeout=${0}    limit=${1}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=SyncConnect/channel/health/value  qos=${1}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    15x    2s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/value
    Wait Until Keyword Succeeds    15x    2s    Should Not Be Empty    ${recvdMsg_bool}
    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/bool
    Set test variable    ${healthiness}    ${0}

    verify healthiness    ${recvdMsg}    ${recvdMsg_bool}

    ${recvdMsg_bool}=    MQTTLibrary.Subscribe    topic=SyncConnect/channel/health/bool  qos=${1}  timeout=${0}    limit=${1}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=SyncConnect/channel/health/value  qos=${1}  timeout=${0}    limit=${1}
    stop 2030.5 server
    Sleep    ${offlineTimeout}s
    Wait Until Keyword Succeeds    15x    2s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/value
    Wait Until Keyword Succeeds    15x    2s    Should Not Be Empty    ${recvdMsg_bool}
    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/bool
    Set test variable    ${healthiness}    ${3}

    verify healthiness    ${recvdMsg}    ${recvdMsg_bool}

DiagnosticTags-EventUpdation-IEEE2030.5ClientCommunicationRestoration
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_diagnostics}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_channelHealthiness}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server
    # ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    Log to Console    Subscribing...
    ${recvdMsg_bool}=    MQTTLibrary.Subscribe    topic=SyncConnect/channel/health/bool  qos=${1}  timeout=${0}    limit=${1}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=SyncConnect/channel/health/value  qos=${1}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    15x    2s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/value
    Wait Until Keyword Succeeds    15x    2s    Should Not Be Empty    ${recvdMsg_bool}
    MQTTLibrary.Unsubscribe    SyncConnect/channel/health/bool
    Set test variable    ${healthiness}    ${0}

    verify healthiness    ${recvdMsg}    ${recvdMsg_bool}