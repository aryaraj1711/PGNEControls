*** Settings ***
Resource                ../../GlobalResources/IEC104MasterSimulatorResource.robot
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Library                 Collections
Library                 ../../../Libs/Utils/iputils.py
Library                 DateTime


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Pull and tag docker image from repo     ${IEC104_simulator}
...    AND    setup sunspec modbus simulator    ${sunspec_map}
...    AND    Remove all alias ip    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${DEV_PORT}    main    ${sudo_cmd}
...    AND    Remove all alias ip    ${iec104_simulator_ip}    ${iec104_simulator_username}    ${iec104_Simulator_PWD}    ${iec104_Simulator_Port}    external    ${sudo_cmd}
Suite Teardown    Run Keywords    Remove 104 simulator file from external device
...    AND    Close all connections 

*** Variables ***
${config_common}                        ${iec104FilesDir}/iec104.xml
${config_event}                         ${iec104FilesDir}/iec104_event.xml
${config_gi}                            ${iec104FilesDir}/iec104_event.xml
${config_CI}                            ${iec104FilesDir}/iec104_cyclicinterval.xml
${sunspec_map}                          ${iec104FilesDir}/dev_map_iec.xml


${restport}                             ${10000}
${autoreconnect}                        ${1}
${NConnections}                         ${4}
${base_simulator_alias_ip}              192.168.20.50
${base_device_alias_ip}                 192.168.20.40
${alias_subnet_range}                   ${38}
${extra_ip}                             191.168.1.38

*** Keywords ***
setup N IEC104 masters
    ${tmp}=    Set Variable    ${restport}
    FOR    ${i}    IN RANGE    ${NConnections}
        ${tmp1}=    Evaluate    ${tmp} + ${i}
        # Log to console   Port number: ${tmp1}
        setup IEC104 master simulator    ${tmp1}    ${autoreconnect}
    END

connect N IEC104 masters
    [Arguments]    ${alias_ip_list}
    ${tmp}=    Set Variable    ${restport}
    FOR    ${i}    IN RANGE    ${NConnections}
        # Log to console    ${i}
        ${tmp1}=    Evaluate    ${tmp} + ${i}
        sleep    3s
        connect IEC104 master to slave    ${alias_ip_list}[${i}]    ${tmp1}
    END

get connectionstatus details of all
    ${tmp}=    Set Variable    ${restport}
    ${activecount}=    Create list
    FOR    ${i}    IN RANGE    ${NConnections}
        ${tmp1}=    Evaluate    ${tmp} + ${i}
        ${condetails}=    get connection details of a connection    ${tmp1}
        sleep    1s
        ${condetails}=    Convert string to json    ${condetails}
        ${bool}=	Get value from json    ${condetails}    $.connectStatus
        Log    ${bool}	
        Append to list    ${activecount}    ${bool}[0]
    END
    ${count}=    Count Values In List    ${activecount}    ${True}
    [Return]    ${count}

get activestatus details of all
    ${tmp}=    Set Variable    ${restport}
    ${activecount}=    Create list
    FOR    ${i}    IN RANGE    ${NConnections}
        ${tmp1}=    Evaluate    ${tmp} + ${i}
        ${condetails}=    get connection details of a connection    ${tmp1}
        # sleep    3s
        ${condetails}=    Convert string to json    ${condetails}
        ${bool}=	Get value from json    ${condetails}    $.Activated
        Log    ${bool}	
        Append to list    ${activecount}    ${bool}[0]
    END
    ${count}=    Count Values In List    ${activecount}    ${True}
    [Return]    ${count}

get testframe count details of all                              ##count for received testframe confirms from gpc side
    ${tmp}=    Set Variable    ${restport}
    ${activecount}=    Create list
    FOR    ${i}    IN RANGE    ${NConnections}
        ${tmp1}=    Evaluate    ${tmp} + ${i}
        ${condetails}=    get connection details of a connection    ${tmp1}
        # sleep    3s
        ${condetails}=    Convert string to json    ${condetails}
        ${bool}=	Get value from json    ${condetails}    $.TestFrConfirmCount
        Log    ${bool}	
        Append to list    ${activecount}    ${bool}[0]
    END
    Log to console    ${activecount}
    Log    ${activecount}
    ${count}=    Count Values In List    ${activecount}    ${0}
    [Return]    ${count}

setting up N alias-ip for device
    ${tmp}=    Set Variable    ${alias_subnet_range}
    ${alias_IPs}=    Create list
    FOR    ${i}    IN RANGE    ${NConnections}
        ${tmp1}=    Evaluate    ${tmp}+${i}
        Append to list    ${alias_IPs}   192.168.${tmp1}.50
        Add alias ip    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${DEV_PORT}    main    ${sudo_cmd}    192.168.${tmp1}.50    ${i}
    END
    Set test variable    ${aliasips_device}    ${alias_IPs}

setting up N alias-ip for simulator
    ${tmp}=    Set Variable    ${alias_subnet_range}
    ${alias_IPs}=    Create list
    FOR    ${i}    IN RANGE    ${NConnections}
         ${tmp1}=    Evaluate    ${tmp}+${i}
        Append to list    ${alias_IPs}   192.168.${tmp1}.51
        Add alias ip    ${iec104_simulator_ip}    ${iec104_simulator_username}    ${iec104_Simulator_PWD}    ${iec104_Simulator_Port}    external    ${sudo_cmd}    192.168.${tmp1}.51    ${i}
    END
    Set test variable    ${aliasips_simulator}    ${alias_IPs}

remove N alias-ip for device
    FOR    ${i}    IN RANGE    ${NConnections}
        Remove alias ip    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${DEV_PORT}    main    ${sudo_cmd}    ${i}
    END

remove N alias-ip for simulator
    FOR    ${i}    IN RANGE    ${NConnections}
        Remove alias ip    ${iec104_simulator_ip}    ${iec104_simulator_username}    ${iec104_Simulator_PWD}    ${iec104_Simulator_Port}    external    ${sudo_cmd}    ${i}
    END


*** Test Cases ***
    
IEC104S-Redundancy-NConnections
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    setting up N alias-ip for simulator
    ...    AND    Set redundant connection count N and alias ip in configuration file    ${config_common}    ${NConnections}    ${aliasips_simulator}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    setting up N alias-ip for device
    ...    AND    connect N IEC104 masters    ${aliasips_device}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop all IEC104 master simulators
    ...    AND    remove N alias-ip for device
    ...    AND    remove N alias-ip for simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    Log to Console    Getting Connection details....
    sleep    30s
    ${connectioncount}=    get connectionstatus details of all
    Should be equal    ${connectioncount}    ${NConnections}

IEC104S-Redundancy-N+1Connections
    [Documentation]    = AT-GPC-IEC104-2 =
    [tags]    protocol_iec104sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    setting up N alias-ip for simulator
    ...    AND    Set redundant connection count N and alias ip in configuration file    ${config_common}    ${NConnections}    ${aliasips_simulator}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    setting up N alias-ip for device
    ...    AND    connect N IEC104 masters    ${aliasips_device}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop all IEC104 master simulators
    ...    AND    remove N alias-ip for device
    ...    AND    remove N alias-ip for simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    ${restport_extra}=    Evaluate    ${restport}+${NConnections}
    setup IEC104 master simulator    ${restport_extra}    ${1}
    connect IEC104 master to slave    ${extra_ip}    ${restport_extra}
    sleep    6s
    ${constatus}=    get connection status of a connection    ${restport_extra}
    Should be equal    ${constatus}    ${False}

IEC104S-Redundancy-SingleStartedConnection
    [Documentation]    = AT-GPC-IEC104-3 =
    [tags]    protocol_iec104sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    setting up N alias-ip for simulator
    ...    AND    Set redundant connection count N and alias ip in configuration file    ${config_common}    ${NConnections}    ${aliasips_simulator}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    setting up N alias-ip for device
    ...    AND    connect N IEC104 masters    ${aliasips_device}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop all IEC104 master simulators
    ...    AND    remove N alias-ip for device
    ...    AND    remove N alias-ip for simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions 
    start data transfer on connection    ${restport}
    sleep    2s
    ${connectioncount}=    get activestatus details of all
    Should be equal    ${connectioncount}    ${1}

IEC104S-Redundancy-SuperviseTestframes
    [Documentation]    = AT-GPC-IEC104-4 =
    [tags]    protocol_iec104sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    setting up N alias-ip for simulator
    ...    AND    Set redundant connection count N and alias ip in configuration file    ${config_common}    ${NConnections}    ${aliasips_simulator}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    setting up N alias-ip for device
    ...    AND    connect N IEC104 masters    ${aliasips_device}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop all IEC104 master simulators
    ...    AND    remove N alias-ip for device
    ...    AND    remove N alias-ip for simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    Log to Console    Getting Connection details....
    sleep    15s
    ${connectioncount}=    get testframe count details of all
    Should be equal    ${connectioncount}    ${0}

IEC104S-Redundancy-StopDT
    [Documentation]    = AT-GPC-IEC104-5 =
    [tags]    protocol_iec104sx     not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    setting up N alias-ip for simulator
    ...    AND    Set redundant connection count N and alias ip in configuration file    ${config_common}    ${NConnections}    ${aliasips_simulator}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    setting up N alias-ip for device
    ...    AND    connect N IEC104 masters    ${aliasips_device}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop all IEC104 master simulators
    ...    AND    remove N alias-ip for device
    ...    AND    remove N alias-ip for simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    Log to Console    Getting Connection details....
    ${connectioncount}=    get connectionstatus details of all
    Should be equal    ${connectioncount}    ${NConnections}
    ${restport1}=    Set Variable    ${restport}
    start data transfer on connection    ${restport1}
    sleep    2s
    disconnect an Nth connection    ${restport1}
    ${condetails}=    get connection status of a connection    ${restport1}
    Should be equal    ${condetails}    ${False}
    ${restport2}=    Evaluate    ${restport1}+${1}
    start data transfer on connection    ${restport2}
    sleep    2s
    connect an Nth connection    ${restport1}
    sleep    5s
    ${condetails}=    get connection status of a connection    ${restport1}
    Should be equal    ${condetails}    ${True}
    stop data transfer on connection    ${restport2}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport2}
    Should be equal    ${condetails}    ${False}
    start data transfer on connection    ${restport1}
    sleep    2s
    ${condetails}=    get connection status of a connection    ${restport1}
    Should be equal    ${condetails}    ${True}

IEC104S-Redundancy-ParallelStartDT
    [Documentation]    = AT-GPC-IEC104-6 =
    [tags]    protocol_iec104sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    setting up N alias-ip for simulator
    ...    AND    Set redundant connection count N and alias ip in configuration file    ${config_common}    ${NConnections}    ${aliasips_simulator}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    setting up N alias-ip for device
    ...    AND    connect N IEC104 masters    ${aliasips_device}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop all IEC104 master simulators
    ...    AND    remove N alias-ip for device
    ...    AND    remove N alias-ip for simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions 
    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    ${restport1}=    Evaluate    ${restport}+${1}
    start data transfer on connection    ${restport1}
    sleep    2s
    ${active_detail}=    get activation status of a connection    ${restport}
    Should be equal    ${active_detail}    ${False}
    ${active_detail}=    get activation status of a connection    ${restport1}
    Should be equal    ${active_detail}    ${True}

IEC104S-Redundancy-NoUserDataInStoppedConnection
    [Documentation]    = AT-GPC-IEC104-7 =
    [tags]    protocol_iec104sx     not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    setting up N alias-ip for simulator
    ...    AND    Set redundant connection count N and alias ip in configuration file    ${config_gi}    ${NConnections}    ${aliasips_simulator}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    setting up N alias-ip for device
    ...    AND    connect N IEC104 masters    ${aliasips_device}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    remove N alias-ip for device
    ...    AND    remove N alias-ip for simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    start data transfer on connection    ${restport}
    sleep    2s
    ${active_detail}=    get activation status of a connection    ${restport}
    Should be equal    ${active_detail}    ${True}
    ${connectioncount}=    get connectionstatus details of all
    Should be equal    ${connectioncount}    ${NConnections}
    general interrogation from master    ${restport}
    sleep    2s
    ${fetchdata}=    get data from connection point    ${restport}    ${9}    ${1}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${gi_data}=    Get value from json    ${fetchdata}    $.cot
    Should be equal    ${gi_data}[0]    20
    ${gi_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${gi_data}[0]    35
    ${restport1}=    Evaluate    ${restport}+${1}
    general interrogation from master    ${restport1}
    sleep    2s
    ${fetchdata}=    get data from connection point    ${restport1}    ${9}    ${1}
    Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${gi_data}=    Get value from json    ${fetchdata}    $.value
    Should be empty    ${gi_data}[0]

IEC104S-Redundancy-SwitchoverEvent
    [Documentation]    = AT-GPC-IEC104-8 =
    [tags]    protocol_iec104sx   not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    setting up N alias-ip for simulator
    ...    AND    Set redundant connection count N and alias ip in configuration file    ${config_event}    ${NConnections}    ${aliasips_simulator}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    setting up N alias-ip for device
    ...    AND    connect N IEC104 masters    ${aliasips_device}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    remove N alias-ip for device
    ...    AND    remove N alias-ip for simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    create value change in sunspec    ${136}    131
    sleep    2s
    ${fetchdata}=    get data from connection point    ${restport}    ${34}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    136
    ${restport1}=    Evaluate    ${restport}+${1}
    start data transfer on connection    ${restport1}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport1}
    Should be equal    ${condetails}    ${True}
    create value change in sunspec    ${140}    131
    sleep    2s
    ${fetchdata}=    get data from connection point    ${restport1}    ${34}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    140

IEC104S-Redundancy-SwitchoverGI
    [Documentation]    = AT-GPC-IEC104-9 =
    [tags]    protocol_iec104sx   not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    setting up N alias-ip for simulator
    ...    AND    Set redundant connection count N and alias ip in configuration file    ${config_gi}    ${NConnections}    ${aliasips_simulator}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    setting up N alias-ip for device
    ...    AND    connect N IEC104 masters    ${aliasips_device}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    fetch log from simulator    ${restport}
    ...    AND    fetch log from simulator    ${restport + 1}
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    remove N alias-ip for device
    ...    AND    remove N alias-ip for simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    start data transfer on connection    ${restport}
    sleep    2s
    ${active_detail}=    get activation status of a connection    ${restport}
    Should be equal    ${active_detail}    ${True}
    general interrogation from master    ${restport}
    sleep    2s
    ${fetchdata}=    get data from connection point    ${restport}    ${9}    ${1}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${gi_data}=    Get value from json    ${fetchdata}    $.cot
    Should be equal    ${gi_data}[0]    20
    ${gi_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${gi_data}[0]    35
    ${restport1}=    Evaluate    ${restport}+${1}
    start data transfer on connection    ${restport1}
    sleep    2s
    ${active_detail}=    get activation status of a connection    ${restport1}
    Should be equal    ${active_detail}    ${True}
    general interrogation from master    ${restport1}
    sleep    2s
    ${fetchdata}=    get data from connection point    ${restport1}    ${9}    ${1}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${gi_data}=    Get value from json    ${fetchdata}    $.cot
    Should be equal    ${gi_data}[0]    20
    ${gi_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${gi_data}[0]    35