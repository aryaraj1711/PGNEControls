*** Variables ***
${config_multipleModelInstances}    ${sunspecFilesDir}/sunspec_multipleModelInstances.xml
${Sunspec_multipleModelInstances}    ${sunspecFilesDir}/dev_map_multipleInstance.xml


*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Install Application    socat
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    setup sunspec modbus simulator    ${Sunspec_multipleModelInstances}
...    AND    Clear Asan Logs
...    AND    Get interface name
Suite Teardown    Close all connections


*** Test Cases ***

Multiple Instances of Sunspec model
    [Documentation]    = AT-GPC-Sunspec-1 =
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_multipleModelInstances}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    setup sunspec modbus simulator
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher1  qos=${0}  timeout=${15}    limit=${0}
    MQTTLibrary.UnSubscribe    sunspec/Publisher1
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    verify values    ${recvdMsg}
