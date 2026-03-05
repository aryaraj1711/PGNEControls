*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 RequestsLibrary
Library                 Collections
Library                 XML
Library                 ../../../Libs/Utils/sunspec_utils.py
Library                 ../../../Libs/DNP_master_and_mqtt_subscriber.py
Library                 DateTime

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Clear Asan Logs
...    AND    Get interface name
Suite Teardown      Close all connections

*** Variables ***
${config_dnp}    ${TimeSyncFilesDir}/TimeSyncFromDnp.xml




*** Keywords ***



*** Test Cases ***
TimeSyncFromDnpEnabled
    [Documentation]
    [tags]    package_debian    package_docker    package_rpm    not_ready    protocol_dnp
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    make bundle and download configuration    ${config_dnp}
    ...    AND    Apply configuration
    #...    AND    Start_Traff_Monitor    ${1}    ${2}
    ${test1}=   Execute command via SSH    apt-get install ntp     TRUE     ${PASSWORD}
    ${test2}=   Execute command via SSH    timedatectl set-ntp 0     TRUE     ${PASSWORD}
    ${response}=   DNPConnectandSend     ${DEV_IP}     ${20000}    timesync
    Should Be Equal    ${response}    ${1}
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Get Data    5
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    Log        ${msg}[DT][SC]
    ${datetime}=     Convert Date    ${msg}[DT][SC]    result_format=datetime
    Should Be Equal     ${datetime.year}    ${2020}
    Should Be Equal     ${datetime.month}    ${06}
    Should Be Equal     ${datetime.day}    ${21}
    Should Be Equal     ${datetime.hour}    ${19}
    Should Be Equal     ${datetime.minute}    ${07}
    ${test3}=   Execute command via SSH    timedatectl set-ntp 1     TRUE     ${PASSWORD}

    [Teardown]    fetch log and check Leak


