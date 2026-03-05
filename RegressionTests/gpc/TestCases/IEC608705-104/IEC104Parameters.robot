*** Settings ***
Resource                ../../GlobalResources/IEC104MasterSimulatorResource.robot
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Library                 Collections
Library                 DateTime
Library                 ../../../Libs/Utils/iputils.py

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
${config_CI_10}                         ${iec104FilesDir}/iec104_cyclicinterval_10.xml
${sunspec_map}                          ${iec104FilesDir}/dev_map_iec.xml


${restport}                             ${10000}
${autoreconnect}                        ${1}
${NConnections}                         ${1}
${alias_subnet_range}                   ${33}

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

get testframe count details of all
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

IEC104S-EventCreation-MeasuredValue-Normalized
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx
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
    ...    AND    fetch log from simulator    ${restport}
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    remove N alias-ip for device
    ...    AND    remove N alias-ip for simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    Log to Console    Getting Connection details....
    sleep    2s
    ${connectioncount}=    get connectionstatus details of all
    Should be equal    ${connectioncount}    ${NConnections}
    start data transfer on connection    ${restport}
    sleep    5s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    create value change in sunspec    ${136}    131
    sleep    2s
    ${fetchdata}=    get data from connection point    ${restport}    ${34}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    136


IEC104S-GeneralInterrogation
    [Documentation]    = AT-GPC-IEC104-2 =
    [tags]    protocol_iec104sx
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
    sleep    3s
    ${active_detail}=    get activation status of a connection    ${restport}
    Should be equal    ${active_detail}    ${True}
    sleep    2s
    ${connectioncount}=    get connectionstatus details of all
    Should be equal    ${connectioncount}    ${NConnections}
    general interrogation from master    ${restport}
    sleep    5s
    ${fetchdata}=    get data from connection point    ${restport}    ${9}    ${1}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${gi_data}=    Get value from json    ${fetchdata}    $.cot
    Should be equal    ${gi_data}[0]    20
    ${gi_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${gi_data}[0]    35

IEC104S-CyclicInterval-30seconds
    [Documentation]    = AT-GPC-IEC104-3 =
    [tags]    protocol_iec104sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    setting up N alias-ip for simulator
    ...    AND    Set redundant connection count N and alias ip in configuration file    ${config_CI}    ${NConnections}    ${aliasips_simulator}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    setting up N alias-ip for device
    ...    AND    connect N IEC104 masters    ${aliasips_device}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    fetch log from simulator    ${restport}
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
    Log to console    Waiting for 1st cyclic data push....
    sleep    30s
    ${fetchdata}=    get data from connection point    ${restport}    ${9}    ${1}
    Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${cyclic_data}=    Get value from json    ${fetchdata}    $.cot
    Should be equal    ${cyclic_data}[0]    1
    ${cyclic_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${cyclic_data}[0]    35
    ${cyclic_data}=    Get value from json    ${fetchdata}    $.time
    # Log to console    ${cyclic_data}[0]
    ${timelist}=    Split String    ${cyclic_data}[0]    ${SPACE}
    ${time1}=    Set variable    ${timelist}[1]
    # Log to console    Cyclic Polling 1st: ${time1}
    Log to console    Waiting for 2nd cyclic data push....
    sleep    32s
    ${fetchdata}=    get data from connection point    ${restport}    ${9}    ${1}
    Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${cyclic_data}=    Get value from json    ${fetchdata}    $.cot
    Should be equal    ${cyclic_data}[0]    1
    ${cyclic_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${cyclic_data}[0]    35
    ${cyclic_data}=    Get value from json    ${fetchdata}    $.time
    # Log to console    ${cyclic_data}[0]
    ${timelist}=    Split String    ${cyclic_data}[0]    ${SPACE}
    ${time2}=    Set variable    ${timelist}[1]
    # Log to console    Cyclic Polling 2nd: ${time2}
    ${time}=    Subtract time from time    ${time2}    ${time1}    number    True
    # Log to console    ${time}
    # Should be equal As Integers    ${time}    30
    IF    ${time} >= ${28} and ${time} <= ${32}
        Should Be True    1
    ELSE
        Should Be True     0
    END

IEC104S-CyclicInterval-10seconds
    [Documentation]    = AT-GPC-IEC104-3 =
    [tags]    protocol_iec104sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    setting up N alias-ip for simulator
    ...    AND    Set redundant connection count N and alias ip in configuration file    ${config_CI_10}    ${NConnections}    ${aliasips_simulator}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    setting up N alias-ip for device
    ...    AND    connect N IEC104 masters    ${aliasips_device}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    fetch log from simulator    ${restport}
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    remove N alias-ip for device
    ...    AND    remove N alias-ip for simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    start data transfer on connection    ${restport}
    sleep    2s
    ${intervalCount}=     Set Variable     ${3}
    ${active_detail}=    get activation status of a connection    ${restport}
    Should be equal    ${active_detail}    ${True}
    ${CumulativeTime}=    Set Variable      ${0}
    FOR    ${i}    IN RANGE     ${intervalCount}
        sleep    12s
        ${fetchdata}=    get data from connection point    ${restport}    ${9}    ${1}
        Log to console    ${fetchdata}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${cyclic_data}=    Get value from json    ${fetchdata}    $.cot
        Should be equal    ${cyclic_data}[0]    1
        ${cyclic_data}=    Get value from json    ${fetchdata}    $.value
        Should be equal    ${cyclic_data}[0]    35
        ${cyclic_data}=    Get value from json    ${fetchdata}    $.time
        # Log to console    ${cyclic_data}[0]
        ${timelist}=    Split String    ${cyclic_data}[0]    ${SPACE}
        IF   ${i} == 0
            Log to console    Processing for 1st cyclic data push....
            ${time1}=    Set variable    ${timelist}[1]
        ELSE
            ${time2}=    Set variable    ${timelist}[1]
            ${time}=    Subtract time from time    ${time2}    ${time1}    number    True
            ${CumulativeTime}=    Evaluate    ${CumulativeTime} + ${time}
        END
        # Log to console    Cyclic Polling 2nd: ${time2}
        Log to console    Waiting next cyclic data push....
    END
    ${time} =    Evaluate    ${CumulativeTime} / ${intervalCount}
    IF    ${time} >= ${9} and ${time} <= ${11}
        Should Be True    1
    ELSE
        Should Be True     0
    END

IEC104S-CyclicInterval-300seconds
    [Documentation]    = AT-GPC-IEC104-4 =
    [tags]    protocol_iec104sx   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    setting up N alias-ip for simulator
    ...    AND    Set redundant connection count N and alias ip in configuration file    ${config_CI}    ${NConnections}    ${aliasips_simulator}
    ...    AND    Set cyclic interval in configuration file    ${test_config_file}    300
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    setting up N alias-ip for device
    ...    AND    connect N IEC104 masters    ${aliasips_device}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    fetch log from simulator    ${restport}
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
    Log to console    Waiting for 1st cyclic data push....
    sleep    302s
    ${fetchdata}=    get data from connection point    ${restport}    ${9}    ${1}
    Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${cyclic_data}=    Get value from json    ${fetchdata}    $.cot
    Should be equal    ${cyclic_data}[0]    1
    ${cyclic_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${cyclic_data}[0]    35
    ${cyclic_data}=    Get value from json    ${fetchdata}    $.time
    # Log to console    ${cyclic_data}[0]
    ${timelist}=    Split String    ${cyclic_data}[0]    ${SPACE}
    ${time1}=    Set variable    ${timelist}[1]
    # Log to console    Cyclic Polling 1st: ${time1}
    Log to console    Waiting for 2nd cyclic data push....
    sleep    302s
    ${fetchdata}=    get data from connection point    ${restport}    ${9}    ${1}
    Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${cyclic_data}=    Get value from json    ${fetchdata}    $.cot
    Should be equal    ${cyclic_data}[0]    1
    ${cyclic_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${cyclic_data}[0]    35
    ${cyclic_data}=    Get value from json    ${fetchdata}    $.time
    # Log to console    ${cyclic_data}[0]
    ${timelist}=    Split String    ${cyclic_data}[0]    ${SPACE}
    ${time2}=    Set variable    ${timelist}[1]
    # Log to console    Cyclic Polling 2nd: ${time2}
    ${time}=    Subtract time from time    ${time2}    ${time1}    number    True
    Log to console    ${time}
    # Should be equal As Integers    ${time}    300
    @{vallist}=    Create List    ${297.0}    ${298.0}    ${299.0}    ${300.0}    ${301.0}    ${302.0}    ${303.0}      
    Should Contain    ${vallist}    ${time}