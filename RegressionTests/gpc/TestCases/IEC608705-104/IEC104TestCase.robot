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
# ...    AND    Remove all alias ip    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${DEV_PORT}    main    ${sudo_cmd}
# ...    AND    Remove all alias ip    ${iec104_simulator_ip}    ${iec104_simulator_username}    ${iec104_Simulator_PWD}    ${iec104_Simulator_Port}    external    ${sudo_cmd}
Suite Teardown    Run Keywords    Remove 104 simulator file from external device
...    AND    Close all connections 

*** Variables ***
${config_common}                        ${iec104FilesDir}/iec104.xml
${config_event}                         ${iec104FilesDir}/iec104_event.xml
${config_gi}                            ${iec104FilesDir}/iec104_event.xml
${config_CI}                            ${iec104FilesDir}/iec104_cyclicinterval.xml
${sunspec_map}                          ${iec104FilesDir}/dev_map_700Series.xml
${config_readNE}                        ${iec104FilesDir}/test_config_file.xml
${config_readNC10}                      ${iec104FilesDir}/test_config_file_cyclic10s1.xml
${config_readNC20}                      ${iec104FilesDir}/test_config_file_cyclic20s.xml
${config_readEF}                        ${iec104FilesDir}/test_config_file_EF.xml
${config_readES}                        ${iec104FilesDir}/test_config_file_ES.xml
${config_readSI}                        ${iec104FilesDir}/test_config_file_SInd.xml
${config_readDIE}                        ${iec104FilesDir}/test_config_file_DInd.xml
${config_readDIC}                        ${iec104FilesDir}/test_config_file_DIndC.xml
${config_readDIC20}                        ${iec104FilesDir}/test_config_file_DIndC20.xml
${config_readStepPos}                   ${iec104FilesDir}/test_config_file_StepPos.xml
${config_readStepPosCyc10}              ${iec104FilesDir}/test_config_file_StepPosC10.xml
${config_readStepPosCyc20}              ${iec104FilesDir}/test_config_file_StepPosC20.xml
${config_readSICyc10s}                  ${iec104FilesDir}/test_config_file_SIndCyclic10s.xml
${config_readSICyc20s}                  ${iec104FilesDir}/test_config_file_SIndCyclic20s.xml
${config_readESC10}                     ${iec104FilesDir}/test_config_file_ESCyclic.xml
${config_readESC20}                     ${iec104FilesDir}/test_config_file_ESCyclic20.xml
${config_readCF10}                        ${iec104FilesDir}/test_config_file_CF10.xml
${config_readCF20}                        ${iec104FilesDir}/test_config_file_CF20.xml

${config_readNoOfSI1}                    ${iec104FilesDir}/test_config_file_NoOfSInd1.xml
${config_readNoOfSI2}                    ${iec104FilesDir}/test_config_file_NoOfSInd2.xml
${config_readNoOfSI3}                    ${iec104FilesDir}/test_config_file_NoOfSInd3.xml
${config_readNoOfSI4}                    ${iec104FilesDir}/test_config_file_NoOfSInd4.xml

${config_readNoOfDI1}                    ${iec104FilesDir}/test_config_file_NoOfDInd1.xml
${config_readNoOfDI2}                    ${iec104FilesDir}/test_config_file_NoOfDInd2.xml
${config_readNoOfDI3}                    ${iec104FilesDir}/test_config_file_NoOfDInd3.xml
${config_readNoOfDI4}                    ${iec104FilesDir}/test_config_file_NoOfDInd4.xml

${config_readNoOfSP1}                    ${iec104FilesDir}/test_config_file_NoOfSP1.xml
${config_readNoOfSP2}                    ${iec104FilesDir}/test_config_file_NoOfSP2.xml
${config_readNoOfSP3}                    ${iec104FilesDir}/test_config_file_NoOfSP3.xml

${config_readNoOfAF1}                    ${iec104FilesDir}/test_config_file_NoOfAF1.xml
${config_readNoOfAF2}                    ${iec104FilesDir}/test_config_file_NoOfAF2.xml

${config_readNoOfAN1}                    ${iec104FilesDir}/test_config_file_NoOfAN1.xml
${config_readNoOfAN2}                    ${iec104FilesDir}/test_config_file_NoOfAN2.xml

${config_readNoOfAS1}                    ${iec104FilesDir}/test_config_file_NoOfAS1.xml
${config_readNoOfAS2}                    ${iec104FilesDir}/test_config_file_NoOfAS2.xml

${config_readNET3_4}                     ${iec104FilesDir}/test_config_t3_4s.xml
#${config_readNET25}                     ${iec104FilesDir}/test_config_file_NET3_25.xml

${config_cntrl_SetCN}                    ${iec104FilesDir}/test_config_file_SetCN.xml 
${config_cntrl_SetCS}                    ${iec104FilesDir}/test_config_file_SetCS.xml
${config_cntrl_SetCF}                    ${iec104FilesDir}/test_config_file_SetCF.xml
${config_cntrl_SetCB}                    ${iec104FilesDir}/test_config_file_SetCB.xml

${restport}                             ${10000}
${autoreconnect}                        ${1}
${NConnections}                         ${1}
${alias_subnet_range}                   ${10}
@{arr}=    ${15}    ${15}    ${15}    ${15}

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


setting up N alias-ip for device
    ${tmp}=    Set Variable    ${alias_subnet_range}
    ${alias_IPs}=    Create list
    FOR    ${i}    IN RANGE    ${NConnections}
        ${tmp1}=    Evaluate    ${tmp}+${i}
        Append to list    ${alias_IPs}   192.168.${tmp1}.50
        Add alias ip    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${DEV_PORT}    ad104    ${sudo_cmd}    192.168.${tmp1}.50    ${i}
    END
    Set test variable    ${aliasips_device}    ${alias_IPs}

setting up N alias-ip for simulator
    ${tmp}=    Set Variable    ${alias_subnet_range}
    ${alias_IPs}=    Create list
    FOR    ${i}    IN RANGE    ${NConnections}
         ${tmp1}=    Evaluate    ${tmp}+${i}
        Append to list    ${alias_IPs}   192.168.${tmp1}.51
        Add alias ip    ${iec104_simulator_ip}    ${iec104_simulator_username}    ${iec104_Simulator_PWD}    ${iec104_Simulator_Port}    as104    ${sudo_cmd}    192.168.${tmp1}.51    ${i}
    END
    Set test variable    ${aliasips_simulator}    ${alias_IPs}

remove N alias-ip for device
    FOR    ${i}    IN RANGE    ${NConnections}
        Remove alias ip    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${DEV_PORT}    rd104    ${sudo_cmd}    ${i}
    END

remove N alias-ip for simulator
    FOR    ${i}    IN RANGE    ${NConnections}
        Remove alias ip    ${iec104_simulator_ip}    ${iec104_simulator_username}    ${iec104_Simulator_PWD}    ${iec104_Simulator_Port}    rs104    ${sudo_cmd}    ${i}
    END



*** Test Cases ***
IEC104S-Monitor-EventMeasuedNormalizedValue
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNE}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    6s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    create value change in sunspec    ${10}    5856
    sleep    2s
    ${fetchdata}=    get data from connection point    ${restport}    ${34}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    10


IEC104S-Monitor-CyclicMeasuedNormalizedValue10s
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNC10}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor  
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions 
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    create value change in sunspec    ${10}    5856
    sleep    15s
    ${fetchdata}=    get data from connection point    ${restport}    ${9}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    10

IEC104S-Monitor-CyclicMeasuedNormalizedValue20s
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNC20}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor   
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions 
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    create value change in sunspec    ${10}    5856
    sleep    2s
    sleep    20s
    ${fetchdata}=    get data from connection point    ${restport}    ${9}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    10

IEC104S-Monitor-EventMeasuedScaledValue
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readES}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor   
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    create value change in sunspec    ${10}    5856
    sleep    2s
    ${fetchdata}=    get data from connection point    ${restport}    ${35}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    10

IEC104S-Monitor-CyclicMeasuedScaledValue10
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readESC10}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    create value change in sunspec    ${10}    5856
    sleep    12s
    ${fetchdata}=    get data from connection point    ${restport}    ${11}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    10

IEC104S-Monitor-CyclicMeasuedScaledValue20
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readESC20}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    create value change in sunspec    ${10}    5856
    sleep    22s
    ${fetchdata}=    get data from connection point    ${restport}    ${11}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    10

IEC104S-Monitor-EventSingleIndication
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readSI}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor   
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions 
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    #length made as 8
    create value change in sunspec for 32 bit mem    ${1}    110
    sleep    4s
    ${fetchdata}=    get data from connection point    ${restport}    ${30}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    1


IEC104S-Monitor-CyclicSingleIndication10s
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readSICyc10s}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    #length made as 8
    create value change in sunspec for 32 bit mem    ${1}    110
    sleep    14s
    ${fetchdata}=    get data from connection point    ${restport}    ${1}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    1

IEC104S-Monitor-CyclicSingleIndication20s
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readSICyc20s}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    #length made as 8
    create value change in sunspec for 32 bit mem    ${1}    110
    sleep    24s
    ${fetchdata}=    get data from connection point    ${restport}    ${1}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    1

IEC104S-Monitor-EventdoubleIndication
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readDIE}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    #length made as 8
    create value change in sunspec for 32 bit mem    ${1}    110
    sleep    4s
    ${fetchdata}=    get data from connection point    ${restport}    ${31}    ${1}
    Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    2

IEC104S-Monitor-CyclicdoubleIndication10
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readDIC}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    #length made as 8
    create value change in sunspec for 32 bit mem    ${1}    110
    sleep    14s
    ${fetchdata}=    get data from connection point    ${restport}    ${3}    ${1}
    Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    2

IEC104S-Monitor-CyclicdoubleIndication20
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                  
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readDIC20}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    #length made as 8
    create value change in sunspec for 32 bit mem    ${1}    110
    sleep    23s
    ${fetchdata}=    get data from connection point    ${restport}    ${3}    ${1}
    Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    2     

IEC104S-Monitoring-EventStepPositionInformation
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                         
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readStepPos}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    #length made as 8
    create value change in sunspec    ${15}    5856
    sleep    15s
    ${fetchdata}=    get data from connection point    ${restport}    ${32}    ${1}
    Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    15

IEC104S-Monitoring-CyclicStepPositionInformation10
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                         
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readStepPosCyc10}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    #length made as 8
    create value change in sunspec    ${15}    5856
    sleep    15s
    ${fetchdata}=    get data from connection point    ${restport}    ${5}    ${1}
    Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    15

IEC104S-Monitoring-CyclicStepPositionInformation20
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                         
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readStepPosCyc10}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor   
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    #length made as 8
    create value change in sunspec    ${15}    5856
    sleep    25s
    ${fetchdata}=    get data from connection point    ${restport}    ${5}    ${1}
    Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    15


IEC104S-Monitor-EventMeasuedFloatingValue
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readEF}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    #conver needed value 23.6 into float hex value=$41BC CCCD
    create float value change in sunspec    41BC CCCD    228
    #change value in simulator    ${111}        float32       fixed    ${0}    41BC CCCD
    sleep    4s
    ${fetchdata}=    get data from connection point    ${restport}    ${36}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    log    ${fetchdata}    
    Should be equal    ${event_data}[0]    23.6

IEC104S-Monitor-CyclicMeasuedFloatingValue10s
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readCF10}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    #conver needed value 23.6 into float hex value=$41BC CCCD
    create float value change in sunspec    41BC CCCD    228
    #change value in simulator    ${111}        float32       fixed    ${0}    41BC CCCD
    sleep    15s
    ${fetchdata}=    get data from connection point    ${restport}    ${13}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    log    ${fetchdata}    
    Should be equal    ${event_data}[0]    23.6

IEC104S-Monitor-CyclicMeasuedFloatingValue20s
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readCF20}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    #conver needed value 23.6 into float hex value=$41BC CCCD
    create float value change in sunspec    41BC CCCD    228
    #change value in simulator    ${111}        float32       fixed    ${0}    41BC CCCD
    sleep    25s
    ${fetchdata}=    get data from connection point    ${restport}    ${13}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    log    ${fetchdata}    
    Should be equal    ${event_data}[0]    23.6

IEC104S-ChannelParam-IPAddress
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNE}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    create value change in sunspec    ${10}    5856
    sleep    3s
    ${fetchdata}=    get data from connection point    ${restport}    ${34}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should Not Be Empty    ${event_data}[0]  

IEC104S-ChannelParam-PortAddress
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNE}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    create value change in sunspec    ${10}    5856
    sleep    3s
    ${fetchdata}=    get data from connection point    ${restport}    ${34}    ${1}
    # Log to console    ${fetchdata}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should Not Be Empty    ${event_data}[0]  


IEC104S-Monitor-NoOfSinglePointEvents1
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfSI1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    #length made as 8
    create value change in sunspec for 32 bit mem    ${15}    110
    sleep    4s
    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    ${li}=    Create list
    FOR    ${i}    IN RANGE    ${5}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${30}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    1
    Should be equal    ${count}    ${1}    


IEC104S-Monitor-NoOfSinglePointEvents2
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfSI2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor   
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    #length made as 8
    create value change in sunspec for 32 bit mem    ${15}    110
    sleep    4s
    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    ${li}=    Create list
    FOR    ${i}    IN RANGE    ${5}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${30}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    1
    Should be equal    ${count}    ${2}    

IEC104S-Monitor-NoOfSinglePointEvents3
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                               
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfSI3}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    #length made as 8
    create value change in sunspec for 32 bit mem    ${15}    110
    sleep    4s
    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    ${li}=    Create list
    FOR    ${i}    IN RANGE    ${5}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${30}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    1
    Should be equal    ${count}    ${3}

IEC104S-Monitor-NoOfSinglePointEvents4
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfSI4}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    #length made as 8
    create value change in sunspec for 32 bit mem    ${31}    110
    sleep    4s

    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    
    ${li}=    Create list
    FOR    ${i}    IN RANGE    ${5}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${30}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    1
    Should be equal    ${count}    ${4}    
IEC104S-Monitor-NoOfDoublePointEvents1
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                  
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfDI1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor   
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}

    #length made as 8
    create value change in sunspec for 32 bit mem    ${31}    110
    sleep    4s

    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}

    ${li}=    Create list
    FOR    ${i}    IN RANGE    ${5}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${31}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    2
    Should be equal    ${count}    ${1}
IEC104S-Monitor-NoOfDoublePointEvents2
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfDI2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    #length made as 8
    create value change in sunspec for 32 bit mem    ${31}    110
    sleep    4s

    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    ${li}=    Create list
    FOR    ${i}    IN RANGE    ${5}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${31}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    2
    Should be equal    ${count}    ${2}
IEC104S-Monitor-NoOfDoublePointEvents3
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfDI3}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    #length made as 8
    create value change in sunspec for 32 bit mem    ${31}    110
    sleep    4s

    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    ${li}=    Create list
    FOR    ${i}    IN RANGE    ${5}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${31}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    2
    Should be equal    ${count}    ${3}
IEC104S-Monitor-NoOfDoublePointEvents4
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfDI4}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}

    #length made as 8
    create value change in sunspec for 32 bit mem    ${31}    110
    sleep    4s

    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}    
    ${li}=    Create list
    FOR    ${i}    IN RANGE    ${5}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${31}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    2
    Should be equal    ${count}    ${4}    

IEC104S-Monitoring-NoOfStepPositionEvents1
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfSP1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    #length made as 8
    ${startadress}=    Set variable    ${5857}
    FOR    ${i}    IN    @{arr}
        create value change in sunspec    ${i}    ${startadress}
        ${startadress}=    Evaluate     ${startadress}+${1}       
    END    
    sleep     4s

    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}

    ${li}=    Create list
    FOR    ${i}    IN RANGE    ${4}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${32}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    15
    Should be equal    ${count}    ${1}
IEC104S-Monitoring-NoOfStepPositionEvents2
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfSP2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor   
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions 
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}

    #length made as 8
    ${startadress}=    Set variable    ${5857}
    FOR    ${i}    IN    @{arr}
        create value change in sunspec    ${i}    ${startadress}
        ${startadress}=    Evaluate     ${startadress}+${1}       
    END     
    sleep    4s

    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    ${li}=    Create list
    FOR    ${i}    IN RANGE    ${4}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${32}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    15
    Should be equal    ${count}    ${2}
IEC104S-Monitoring-NoOfStepPositionEvents3
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfSP3}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    #length made as 8
    ${startadress}=    Set variable    ${5857}
    FOR    ${i}    IN    @{arr}
        create value change in sunspec    ${i}    ${startadress}
        ${startadress}=    Evaluate     ${startadress}+${1}       
    END     

    sleep     4s
    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}

    ${li}=    Create list
    FOR    ${i}    IN RANGE    ${4}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${32}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    15
    Should be equal    ${count}    ${3}

IEC104S-Monitoring-NoOfScaledEvents1
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                                 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfAS1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    #length made as 8
    ${startadress}=    Set variable    ${5857}
    FOR    ${i}    IN    @{arr}
        create value change in sunspec    ${i}    ${startadress}
        ${startadress}=    Evaluate     ${startadress}+${1}       
    END  
    sleep    5s

    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}  
    ${li}=    Create list
    FOR    ${i}    IN RANGE    ${4}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${35}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    15
    Should be equal    ${count}    ${1}
IEC104S-Monitoring-NoOfScaledEvents2
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                                   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfAS2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    #length made as 8
    ${startadress}=    Set variable    ${5857}
    FOR    ${i}    IN    @{arr}
        create value change in sunspec    ${i}    ${startadress}
        ${startadress}=    Evaluate     ${startadress}+${1}       
    END 
    sleep    5s
    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}   
    ${li}=    Create list
    FOR    ${i}    IN RANGE    ${4}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${35}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    15
    Should be equal    ${count}    ${2}

IEC104S-Monitoring-NoOfNormalizedEvents1
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfAN1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    #length made as 8
    ${startadress}=    Set variable    ${5857}
    FOR    ${i}    IN    @{arr}
        create value change in sunspec    ${i}    ${startadress}
        ${startadress}=    Evaluate     ${startadress}+${1}       
    END    
    ${li}=    Create list
    sleep    5s
    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    FOR    ${i}    IN RANGE    ${4}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${34}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    15
    Should be equal    ${count}    ${1}

IEC104S-Monitoring-NoOfNormalizedEvents2
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                             
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfAN2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    #length made as 8
    ${startadress}=    Set variable    ${5857}
    FOR    ${i}    IN    @{arr}
        create value change in sunspec    ${i}    ${startadress}
        ${startadress}=    Evaluate     ${startadress}+${1}       
    END    
    ${li}=    Create list
    sleep    5s
    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    FOR    ${i}    IN RANGE    ${4}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${34}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    15
    Should be equal    ${count}    ${2}
IEC104S-Monitoring-NoOfFloatEvents1
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                             
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfAF1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor   
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    create float value change in sunspec    41BC CCCD    228
    create float value change in sunspec    41BC CCCD    230
    create float value change in sunspec    41BC CCCD    232
    create float value change in sunspec    41BC CCCD    234    
    ${li}=    Create list
    Sleep     5s
    start data transfer on connection    ${restport}
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    FOR    ${i}    IN RANGE    ${4}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${36}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    23.6
    Should be equal    ${count}    ${1}

IEC104S-Monitoring-NoOfFloatEvents2
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                                              
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNoOfAF2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor   
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions 
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    #length made as 8
    create float value change in sunspec    41BC CCCD    228
    create float value change in sunspec    41BC CCCD    230
    create float value change in sunspec    41BC CCCD    232
    create float value change in sunspec    41BC CCCD    234    
    ${li}=    Create list
    Sleep     5s
    start data transfer on connection    ${restport}
    sleep     2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    FOR    ${i}    IN RANGE    ${4}
        ${t}=    Evaluate    ${i} + ${1}
        ${fetchdata}=    get data from connection point    ${restport}    ${36}    ${t}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data}=    Get value from json    ${fetchdata}    $.value
        Append to list    ${li}    ${event_data}[0]
    END
    ${count}=    Count Values In List    ${li}    23.6
    Should be equal    ${count}    ${2}

IEC104S-ChannelParam-TestFrameInterval-T3-4s
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_readNET3_4}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor   
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    Log to Console    Getting Connection details....And sleep
    sleep    10s
    ${connectioncount}=    get received testframe active count      ${restport}
    Should be equal    ${connectioncount}    ${2}

IEC104S-Control-SetpointCommandNormal
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_cntrl_SetCN}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    Send Set measured normalized value command    ${restport}    ${10}    ${1}
    sleep    6s
    ${event_data2}=    get value from simulator    ${1}    DA    fixed    ${00}
    ${event_data2}=    Convert To Integer    ${event_data2}    base=16
    Log to console    ${event_data2}
    Should be equal    ${event_data2}    ${10}
IEC104S-Control-SetpointCommandScaled
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_cntrl_SetCS}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    Send Set measured scaled value command    ${restport}    ${22}    ${1}
    sleep    6s
    ${event_data2}=    get value from simulator    ${1}    DA    fixed    ${00}
    ${event_data2}=    Convert To Integer    ${event_data2}    base=16
    Log to console    ${event_data2}
    Should be equal    ${event_data2}    ${22}
IEC104S-Control-SetpointCommandFloat
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_cntrl_SetCF}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    Send Set measured float value command    ${restport}    ${22.6}    ${1}
    sleep    4s
    ${event_data2}=    get value from simulator    ${1}    DA    fixed    ${00}
    ${event_data2}=    Convert To Integer    ${event_data2}    base=16
    Log to console    ${event_data2}
    Should be equal    ${event_data2}    ${23}
IEC104S-Control-SetpointCommandBitstring32
    [Documentation]    = AT-GPC-IEC104-1 =
    [tags]    protocol_iec104sx                        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_cntrl_SetCB}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor    
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    Send BitsString32Cmd command    ${restport}    ${65535}    ${1}
    sleep    4s
    ${event_data2}=    get value from simulator    ${1}    DA    fixed    ${00}
    ${event_data2}=    Convert To Integer    ${event_data2}    base=16
    Log to console    ${event_data2}
    Should be equal    ${event_data2}    ${65535}