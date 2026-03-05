*** Settings ***
Resource            Resource.robot
Suite Setup         Run Keywords    Check whether Firmware is running
...    AND          Pull and tag docker image from repo    ${kiosim_image_name}   
...    AND          Define KIO protocol
...    AND          Start Client
Suite Teardown      Run Keywords    Stop KIO Simulator
...    AND          Reset Rammbock

Test Timeout        300 seconds

*** Variables ***
${sim_port}                 7777
${command_id}               1

*** Test Cases ***
Check Echo
    [Documentation]    = AT-DCCP-CommandID1-1 =
    [Tags]    settings_all    settings_dccp_kalkiio  
    [Setup]    Run Keywords    Download and Apply Configuration    ConfigWrapper_kioEnabled.tar.gz
    ...    AND    Stop Syncconnect
    ...    AND    Restart Simulator
    ...    AND    Configure simulator for Command channels     ${sim_port}    ${command_id}
    ...    AND    Connect to port    ${sim_port}
    ...    AND    Start SyncConnect
    ...    AND    Check whether process port established    dccp    443
    [Teardown]    Close all connections    
    Message for Command ID      ${command_id}
    Client Sends Message    value:Hello World!
    Message for Command ID      ${command_id}
    ${msg}=     Retry Until    Client Receives message
    Log    ${msg.value.chars}
    Should Be Equal As Strings    Hello World!    ${msg.value.chars}
