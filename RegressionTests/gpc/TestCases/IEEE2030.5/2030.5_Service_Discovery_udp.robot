*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 RequestsLibrary
Library                 Collections
Library                 XML
Library                 ../../../Libs/Utils/sunspec_utils.py

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Setup 2030.5 xmdns server
...    AND    Clear Memory test logs
...    AND    Set Global Variable    ${ethname}    enp0s3
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Remove 2030.5 xmdns server
...    AND    Close all connections

*** Variables ***
${config_mup}    ${2030.5FilesDir}/2030_5_mup_multicastipv4.xml
#${config_mup_status}    ${2030.5FilesDir}/2030_5_status_unicastipv4.xml
${config_mup_status}    ${2030.5FilesDir}/2030_5_service_discovery_unicast.xml
${db_config_direct}     ${2030.5FilesDir}/2030_5_service_discovery_direct.xml

${db_config_direct_client_mup}    ${serverdbDir}/2030_5_direct_client_mup.xml
${listen_port}          5353

*** Keywords ***
Get udp listening port
    [Arguments]    ${listen_port}
    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ${ret}=    Execute command    netstat -anu | awk '$1 == "udp" {print $4}' | grep -w '${listen_port}'    return_stdout=True
    [Return]    ${ret}

*** Test Cases ***
Ieee2030.5-DirectClient-ServiceDiscoveryMulticastMode-UdpServerListen
    [Documentation]    = AT-GPC-2030.5_multicastIPv4-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 xmdns multicast and sunspec ip in configuration file    ${config_mup}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ${s}=    Get udp listening port    ${listen_port}
    Should Contain    "${s}"    ${listen_port}

Ieee2030.5-DirectClient-ServiceDiscoveryUnicastMode-UdpServerNotListening
    [Documentation]    = AT-GPC-2030.5_multicastIPv4-1 =
    [Tags]    protocol_ieee20305sx            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 xmdns ip and sunspec ip in configuration file    ${config_mup_status}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ${s}=    Get udp listening port    ${listen_port}
    Log    ${s}
    Should Not Contain    "${s}"    ${listen_port}
    
Ieee2030.5-DirectClient-ServiceDiscoveryDisabledMode-UdpServerNotListening
    [Documentation]    = AT-GPC-2030.5_multicastIPv4-1 =
    [Tags]    protocol_ieee20305sx            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${db_config_direct}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ${s}=    Get udp listening port    ${listen_port}
    Log    ${s}
    Should Not Contain    "${s}"    ${listen_port}