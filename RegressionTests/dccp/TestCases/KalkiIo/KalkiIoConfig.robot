*** Settings ***
Resource            Resource.robot
Suite Setup         Run Keywords    Install and License Syncconnect
...                 AND    Check whether Firmware is running
...    AND          Define KIO protocol
...    AND          Setup KalkiIo Tests
...    AND          Start Client
Suite Teardown      Reset Rammbock

Test Timeout        300 seconds

*** Variables ***
${sim_port}                 7777
${command_id}               1


*** Keywords ***


*** Test Cases ***

Enable kalkiIo Connectivity parameter
    [Documentation]    = AT-DCCP-KalkiIoConfig-1 =
    [Tags]    settings_all    settings_dccp_kalkiio      not_ready
    [Setup]    Run Keywords    Stop Syncconnect
    ...    AND    Restart Simulator
    ...    AND    Configure simulator for Command channels     ${sim_port}    ${command_id}
    ...    AND    Connect to port    ${sim_port}
    ...    AND    Start SyncConnect
    ...    AND    Sleep    5s
    Download and Apply Configuration    ConfigWrapper_kioEnabled.tar.gz
    Check whether process port established    dccp    443

Disable kalkiIo Connectivity parameter
    [Documentation]    = AT-DCCP-KalkiIoConfig-2 =
    [Tags]    settings_all    settings_dccp_kalkiio         not_ready
    [Setup]    Run Keywords    Stop Syncconnect
    ...    AND    Restart Simulator
    ...    AND    Configure simulator for Command channels     ${sim_port}    ${command_id}
    ...    AND    Start SyncConnect
    ...    AND    Sleep    5s
    Download and Apply Configuration    ConfigWrapper_kioDisabled.tar.gz
    Check whether process port not established    dccp    
DataLogging-RetrievalThroughKalkiIO-DataPushing-KIOConnectivityModeMode-DoNotConnect
    [Documentation]    = AT-DCCP-KalkiIoConfig-2 =
    [Tags]    settings_all    settings_dccp_kalkiio         not_ready
    [Setup]    Run Keywords    Stop Syncconnect
    ...    AND    Restart Simulator
    ...    AND    Configure simulator for Command channels     ${sim_port}    ${command_id}
    ...    AND    Start SyncConnect
    ...    AND    Sleep    5s
    Download and Apply Configuration    ConfigWrapper_kioDisabled.tar.gz
    Check whether process port not established    dccp 
DataLoggingAndPushing-KIOConnectivity-MonitoringMode 
    [Documentation]    = AT-DCCP-KalkiIoConfig-1 =
    [Tags]    settings_all    settings_dccp_kalkiio      not_ready
    [Setup]    Run Keywords    Stop Syncconnect
    ...    AND    Restart Simulator
    ...    AND    Configure simulator for Command channels     ${sim_port}    ${command_id}
    ...    AND    Connect to port    ${sim_port}
    ...    AND    Start SyncConnect
    ...    AND    Sleep    5s
    Download and Apply Configuration    ConfigWrapper_kioEnabled.tar.gz
    Check whether process port established    dccp    443
