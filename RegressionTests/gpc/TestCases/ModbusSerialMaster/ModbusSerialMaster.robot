*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../MQTT/mqttPeerResource.robot
Resource                ../../GlobalResources/ScheduleTransferResource.robot
Resource                ../../../fs/GlobalResources/Resource.robot
Resource                Resource.robot
Library                 MQTTLibrary
Library                 Collections

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Install App Package in Linux    socat     ${DEV_IP}    ${USERNAME}    ${PASSWORD}     main
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND        Pull and tag docker image from repo    ${Modbus_sim}
...    AND    Set suite variables for serial communication
...    AND    Transfer Modbus-scheduleTransfer simulator file to external device
...    AND    Clear Asan Logs
...    AND    Get interface name
Suite Teardown    Close all connections


*** Variables ***
${sunspec_sim_com}       /dev/ttyVP1
${sudo}     true
${sync_serialport_0}       /dev/ttyVP0
${ModbusFilesDir}                  ${TestFilesCommonDir}/ModbusRTUMaster
${config_serial_read_H_reg}            ${ModbusFilesDir}/modbus_rtu_read_holding_reg_unsigned_single_reg.xml
${broker_address}                   ${EXT_DEV_IP}
*** Keywords ***    
connect and Subscribe to mqtt topic     
    [Arguments]   ${topic}
    MQTTLibrary.Connect    ${broker_address}          clean_session=${true}
    Enable Mosquitto Broker Logging
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    set test variable  ${recvdMsg}

*** Test Cases ***
ModbusRTUMaster-ReadHoldingRegister-UnsignedSingleRegister
    [Documentation]    = TCP-MODBUSS-G1-T1 =
    [Tags]    protocol_modbus_rtu_master    not_ready    
    [setup]    Run Keywords    make virtual com port pairs      ${sync_serialport_0}        ${sunspec_sim_com}
    ...    AND    start Modbus-scheduleTransfer simulator with serial port acess       
    ...    AND    configure Modbus-scheduleTransfer simulator serial        ${sunspec_sim_com}       
    ...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set Broker IP And Download Configuration      ${config_serial_read_H_reg}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}          clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop Modbus-scheduleTransfer simulator 
    ...    AND    MQTTLibrary.UnSubscribe    sunspec/Publisher1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    Destroy virtual com port pairs        ${sync_serialport_0}        ${sunspec_sim_com}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Check for Memory Leak
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Change Value in Simulator with Address    ${72}    ${88}   ${4}  
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${recvdMsg}=    Get value from json    ${recvdMsg}    $.GENPOINT
    ${recvdMsg}=    Get value from json    ${recvdMsg[0][0]}    $.Value
    Should Be Equal      ${recvdMsg}[0]    ${88}    