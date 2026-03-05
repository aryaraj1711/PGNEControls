*** Settings ***
Resource                ../../GlobalResources/IEC104MasterSimulatorResource.robot
Resource                ../../GlobalResources/ModbusSimulatorResource.robot
Library                 Collections
Library                 DateTime
Resource                ../OPCUAServer/Resource.robot
# Library                 ../../../Libs/Utils/iputils.py

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Pull and tag docker image from repo     ${IEC104_simulator}
...    AND    Pull and tag docker image from repo     ${Modbus_sim}
# ...    AND    Remove all alias ip    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${DEV_PORT}    main    ${sudo_cmd}
# ...    AND    Remove all alias ip    ${iec104_simulator_ip}    ${iec104_simulator_username}    ${iec104_Simulator_PWD}    ${iec104_Simulator_Port}    external    ${sudo_cmd}
Suite Teardown    Run Keywords    Remove 104 simulator file from external device
...    AND        Close all Connections

*** Variables ***
${modbus_configuration}                                                                     ${Modbus_Simulator_Dir}/conf/reg_config.json
${config_file_modbusM2104SlaveM2SMapping}                      ${iec104FilesDir}/sct_config_ModbusM2104Slave.xml
${restport_104_master}              ${10000}
*** Keywords ***
*** Test Cases ***
IEC104Slave-ModbusTCPMaster-MasterToSlaveMapping-GenPointUpdation-basicCommunication
    [Documentation]    = TCP-MODBUSM-104SLAVEm2sMapping =
    [Tags]    protocol_iec104sx       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup IEC104 master simulator    ${10000}    ${1}
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config.json    1502
    ...    AND    Set Modbus ip in configuration file    ${config_file_modbusM2104SlaveM2SMapping}    Node_1
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log from simulator    ${restport_104_master}
    ...    AND    Get Modbus Log
    ...    AND    stop modbus simulator
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}     ignore_failure=${1}
    ...    AND    Stop_Traff_Monitor   
    ...    AND    stop all IEC104 master simulators
    ...    AND    Close all connections
    ...    AND    post teardown actions
    connect IEC104 master to slave    ${DEV_IP}    ${restport_104_master}
    # Write Holding Registers value to Modbus simulator       1       000C 0000
    start data transfer on connection    ${restport_104_master}
    sleep    3s
    ${condetails}=    get activation status of a connection    ${restport_104_master}
    Should be equal    ${condetails}    ${True}

    Send Set measured normalized value command    ${restport_104_master}    ${43}    ${1}
    Sleep     4s
    ${fetchdata}=    get data from connection point    ${restport_104_master}    ${34}    ${1}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    Should be equal    ${event_data}[0]    43