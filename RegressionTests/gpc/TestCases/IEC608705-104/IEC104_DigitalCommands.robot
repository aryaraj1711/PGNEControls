*** Settings ***
Resource                ../../GlobalResources/IEC104MasterSimulatorResource.robot
Resource                ../../GlobalResources/ModbusSimulatorResource.robot
Library                 Collections
Library                 DateTime
Resource                ../OPCUAServer/Resource.robot
Library                 ../../../Libs/Utils/iputils.py

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Pull and tag docker image from repo    ${Modbus_sim}
...    AND    Check whether Firmware is running
...    AND    Pull and tag docker image from repo     ${IEC104_simulator}
...    AND    Remove all alias ip    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${DEV_PORT}    main    ${sudo_cmd}
...    AND    Remove all alias ip    ${iec104_simulator_ip}    ${iec104_simulator_username}    ${iec104_Simulator_PWD}    ${iec104_Simulator_Port}    external    ${sudo_cmd}
Suite Teardown    Run Keywords    Remove 104 simulator file from external device
...    AND        Close all Connections

*** Variables ***
${config_common}                        ${iec104FilesDir}/iec104.xml
${modbus_configuration_zeros}           ${Modbus_Simulator_Dir}/conf/reg_config_zeros.json
${config_file_SC}                       ${iec104FilesDir}/test_config_file_SingleCmmnd.xml
${restport}                             ${10000}
${NConnections}                         ${1}
${autoreconnect}                        ${1}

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

Read coil value from modbus simulator and check its one
    [Arguments]    ${startaddr}     ${count}
    ${fetchdata}=     Read coil value from Modbus simulator    ${startaddr}    ${count}
    ${va}=    Hex register 2 actual value    ${fetchdata}    ${1}    ${count}
    Should be equal      ${va}      ${1}
    [Return]    ${va}

*** Test Cases ***
IEC104S-Monitor-SingleCommand
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${config_file_SC}    Node_1
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    fetch log from simulator    ${restport}
    ...    AND    Get Modbus Log
    ...    AND    stop modbus simulator
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor   
    ...    AND    stop all IEC104 master simulators
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    3s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    Send Single Command    ${restport}    ${1}    ${1}
    Wait Until Keyword Succeeds    10x    1s    Read coil value from modbus simulator and check its one     ${1}     ${1}

IEC104S-Monitor-DoubleCommand
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${config_file_SC}    Node_1
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    fetch log from simulator    ${restport}
    ...    AND    Get Modbus Log
    ...    AND    stop modbus simulator
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor 
    ...    AND    stop all IEC104 master simulators
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    Send Double Command    ${restport}    ${10}    ${1}
    Wait Until Keyword Succeeds    10x    1s    Read coil value from modbus simulator and check its one     ${5}     ${2}

IEC104S-Monitor-StepCommand
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set Modbus ip in configuration file    ${config_file_SC}    Node_1
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    fetch log from simulator    ${restport}
    ...    AND    Get Modbus Log
    ...    AND    stop modbus simulator
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    Close all connections
    ...    AND    post teardown actions 
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    Send Step Command    ${restport}    ${10}    ${1}
    Wait Until Keyword Succeeds    10x    1s    Read coil value from modbus simulator and check its one     ${2}     ${1}