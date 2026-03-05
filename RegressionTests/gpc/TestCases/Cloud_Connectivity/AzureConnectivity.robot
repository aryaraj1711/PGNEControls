*** Settings ***
Resource          ../../GlobalResources/Resource.robot
Resource          Resource.robot
Suite Setup       Run Keywords    Install and License Syncconnect
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Check whether Firmware is running
...    AND    Clear Asan Logs
...    AND    Download and Apply Configuration    AzureConfigWrapper.tar.gz
...    AND    Sleep    30s    # The thread starts only after 30s
...    AND    Check whether process port established    sgl.hex    8883
...    AND    Start_Traff_Monitor    ${255}

Test Setup        Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
Test Teardown     Run Keywords     Disconnect
...    AND    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
...    AND    Log_Traff_Monitor_On_Test_Failure    ${255}
...    AND    Check for Memory Leak
Suite Teardown    Run Keywords    Close All Connections
...    AND    Stop_Traff_Monitor
...    AND    Check for Memory Leak

*** Variables ***
${DEV_IP}         192.168.100.52
${PORT}           5683
${MQTT_PORT}      1883
${USERNAME}       user
${PASSWORD}       kalki

*** Test Cases ***

CheckAzureDataPublish
    [Documentation]    = AT-GPC-AzureConnectivity-1 =
    [Tags]    connectivity_azure
    [Setup]    Connect    ${EXT_DEV_IP}    port=1883    client_id=robot    clean_session=True
    @{msg}=    Subscribe    topic=devices/device3/messages/events/    qos=0    timeout=120    limit=1
    Log    Message value is @{msg}
    Length should be    ${msg}    1

ReconnectAttemptTest
    [Documentation]    = AT-GPC-AzureConnectivity-2 =
    [Tags]    connectivity_azure
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    ${alias_external}    ${EXT_DEV_PORT}
    ${msg}=    Execute Command    systemctl stop mosquitto    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}
    Log    mosquitto kill command message ${msg}
    Sleep    5s
    ${rc}=    Execute Command    systemctl start mosquitto    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}    return_stdout=False    return_rc=True
    Run Keyword If    ${rc}==${0}    Log    Mosquitto started successfully.
    ...    ELSE    Fail    Mosquitto broker failed to start
    Check whether process port listening    mosquitto    1883      1
    Connect    ${EXT_DEV_IP}    port=1883    client_id=robot    clean_session=True
    @{msg}=    Subscribe    topic=devices/device3/messages/events/    qos=0    timeout=120    limit=1
    Log    Message value is @{msg}
    Length should be    ${msg}    1
