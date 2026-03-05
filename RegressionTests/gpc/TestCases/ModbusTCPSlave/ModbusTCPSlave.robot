*** Settings ***
Resource                Resource.robot
Resource                ../../GlobalResources/ModbusClientSimulator.robot
Resource                ../SunspecModbus/Resource.robot
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Resource                ../../GlobalResources/DNP3_S_SimulatorResource.robot
Resource                ../../GlobalResources/IEC104MasterSimulatorResource.robot
Resource                ../../GlobalResources/ModbusSimulatorResource.robot
Resource                ../../GlobalResources/Resource.robot
Resource                ../MQTT/Resource.robot
Library                 MQTTLibrary

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Pull and tag docker image from repo    ${Modbus_sim}
...    AND        Pull and tag docker image from repo    ${DNP3_SimImageName}
...    AND        Pull and tag docker image from repo    ${IEC104_simulator}
...    AND        Pull and tag docker image from repo    modbusclientsim:V1
...    AND        setup sunspec modbus simulator    ${sunspec_map}

Suite Teardown    Run Keywords    Close all connections

***Variables***
${sunspec_map}                               ${TestFilesCommonDir}/IEC104/dev_map_700Series.xml
${Modbus_M_Config_FilesDir}                  ${TestFilesCommonDir}/ModbusTCPSlave
${config_analog}                             ${Modbus_M_Config_FilesDir}/modbus_slave_AnalogInput_ReadHoldingRegister.xml
${config_modbus_sunspec_mqtt}                ${Modbus_M_Config_FilesDir}/modbus_slave_mqtt_command_sunspec.xml
${config_modbus_sunspec_104}                 ${Modbus_M_Config_FilesDir}/modbus_slave_sunspec_iec104.xml
${config_modbusS_dnp3M}                      ${Modbus_M_Config_FilesDir}/modbus_slave_DNP3_M.xml
${modbusmasterport}                          1506
${104_restport}                              10000
${deviceaddr}                                1
${Analog_i}                                  Analog Input
${sunspec_ip}                                ${EXT_DEV_IP}
${broker_address}                            ${EXT_DEV_IP}
${modbus_configuration_zeros}                ${Modbus_Simulator_Dir}/conf/reg_config_zeros.json

${config_holding_double}                     ${Modbus_M_Config_FilesDir}/modbus_slave_holding_double.xml
${config_holding_float}                      ${Modbus_M_Config_FilesDir}/modbus_slave_holding_float.xml
${config_holding_float_lsw}                  ${Modbus_M_Config_FilesDir}/modbus_slave_holding_float_lswmsw.xml
${config_holding_signed32}                   ${Modbus_M_Config_FilesDir}/modbus_slave_holding_signed32.xml
${config_holding_signed32_mswlsw}            ${Modbus_M_Config_FilesDir}/modbus_slave_holding_signed32_mswlsw.xml
${config_holding_signedsingle}               ${Modbus_M_Config_FilesDir}/modbus_slave_holding_signedsingle.xml
${config_holding_unsigned32}                 ${Modbus_M_Config_FilesDir}/modbus_slave_holding_unsigned32.xml
${config_holding_unsigned32_mswlsw}          ${Modbus_M_Config_FilesDir}/modbus_slave_holding_unsigned32_mswlsw.xml
${config_holding_unsignedsingle}             ${Modbus_M_Config_FilesDir}/modbus_slave_holding_unsignedsingle.xml

${config_reading_reg}                        ${Modbus_M_Config_FilesDir}/modbus_slave_reading_reg.xml
${config_pulse_holding}                      ${Modbus_M_Config_FilesDir}/modbus_slave_pulse_holding.xml
${config_coil}                               ${Modbus_M_Config_FilesDir}/modbus_slave_coil.xml
${config_modbus_writeTest}                   ${Modbus_M_Config_FilesDir}/modbus_slave_Command.xml
${config_modbus_writeTest_signed32}          ${Modbus_M_Config_FilesDir}/modbus_slave_Command_Signed32_Write.xml
${config_modbus_writeTest_binaryPoints}      ${Modbus_M_Config_FilesDir}/modbus_slave_Command_Write_Binary.xml


***Keywords***

Read sunspec value and cheak if equals
    [Arguments]   ${value} 
    ${response_hex} =   get value from simulator address   ${68}   ${1}
    ${response}=    Convert To Integer    ${response_hex}    base=16
    Should Be Equal   ${response}   ${value}

fetch value and check if written
    [Arguments]    ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}
    ${val}=    get value from simulator    ${model}    ${point}    ${block}    ${blockNumber}
    ${val}=    Convert To Integer    ${val}    base=16
    Should Be Equal    ${val}    ${expected_val}

verify command is being written to point
    [Arguments]    ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}    ${first_point}=${TRUE}
    ${wait_for}=    Run keyword if    ${first_point} is ${TRUE}    set variable    10x
    ...    ELSE    set variable    2x
    Wait Until Keyword Succeeds    ${wait_for}    2s    fetch value and check if written    ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}

Read Dnp3 value and cheak if equals
    [Arguments]   ${value}
    ${resp} =   read value from DNP3 simulator    Analog_output_status    1
    ${event_data}=    Convert string to json    ${resp.content}
    ${event_data}=    Get value from json    ${event_data}    $.Point_Details
    ${event_data}=    Get value from json    ${event_data}[0][0]    $.Value
    ${event_data}=    Set variable    ${event_data}[0]
    Should Be Equal   ${event_data}   ${value}
    
Set Broker IP And Download Configuration
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${EXT_DEV_IP}    Type    URL
    ${id}=    Generate Random String    10
    Set Suite Variable    ${clientid1}    ${id}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    CLIENTID    ${clientid1}    Type    CLIENTID
    ${bundlelocation}=    Run Keyword If    ${changed}==True    Make Config Bundle    ${modifiedConfiglocation}
    ...    ELSE    fail    Unable to set broker ip
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz

Read modbus holding reg and check value
    [Arguments]    ${address}     ${type}   ${deviceaddr}   ${val}
    ${resp}=    ModBusMaster read value from holding register    ${address}     ${type}   ${deviceaddr}
    ${event_data}=    Convert string to json    ${resp}
    ${event_data}=    Get value from json    ${event_data}    $.value
    ${event_data}=    Set variable    ${event_data}[0]
    Should Be Equal as Numbers   ${event_data}   ${val}

Read modbus Input reg and check value
    [Arguments]    ${address}     ${type}   ${deviceaddr}   ${val}
    ${resp}=    ModBusMaster read value from Input register    ${address}     ${type}   ${deviceaddr}
    ${event_data}=    Convert string to json    ${resp}
    ${event_data}=    Get value from json    ${event_data}    $.value
    ${event_data}=    Set variable    ${event_data}[0]
    Should Be Equal as Numbers   ${event_data}   ${val}

Read modbus coil reg and check value
    [Arguments]    ${address}     ${type}   ${deviceaddr}   ${val}
    ${resp}=    ModBusMaster read value from ReadCoil register    ${address}     ${type}   ${deviceaddr}
    ${event_data}=    Convert string to json    ${resp}
    ${event_data}=    Get value from json    ${event_data}    $.status
    ${event_data}=    Set variable    ${event_data}[0]
    Should Be Equal as Numbers   ${event_data}    ${val}

Read modbus Discoil reg and check value
    [Arguments]    ${address}    ${type}    ${deviceaddr}    ${val}
    ${resp}=    ModBusMaster read value from DiscreteCoil register    ${address}     ${type}   ${deviceaddr}
    ${event_data}=    Convert string to json    ${resp}
    ${event_data}=    Get value from json    ${event_data}    $.status
    ${event_data}=    Set variable    ${event_data}[0]
    Should Be Equal as Numbers   ${event_data}   ${val}

Set sunspec ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${sunspec_ip}    Type    IP    Channel    Name    SunSpec Modbus Master
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set sunspec ip and broker in configuration file as test variable
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    ${suns_ip}=    Convert to String    ${sunspec_ip}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${suns_ip}    Type    IP    Channel    Name    SunSpec Modbus Master
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

*** Test Cases ***
ModbusTCPSlave-SunSpecModbusMaster-MasterToSlaveMapping-GenPointUpdation-basicCommunication
    [Tags]        protocol_modbussx         
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_analog}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    ModBusMaster write value to holding register    ${1}     uint16    ${1234}    ${deviceaddr}
    Wait Until Keyword Succeeds    10x    1s    Read sunspec value and cheak if equals     ${1234}


SunSpecModbusMaster-MQTTCommandPublisher-ModbusTCPSlave-BasicCommunication
    [Tags]        protocol_modbussx        
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip and broker in configuration file as test variable    ${config_modbus_sunspec_mqtt}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher3
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    ModBusMaster diconnect
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher3  qos=${1}  timeout=${0}    limit=${1}
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    ModBusMaster write value to holding register    ${1}     uint16    ${1234}    ${deviceaddr}
    ModBusMaster write value to holding register    ${3}     uint16    ${4321}    ${deviceaddr}
    Wait Until Keyword Succeeds    10x    1s    Read sunspec value and cheak if equals     ${1234}
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v  
    Should Be Equal As Numbers    ${value}    ${4321}

ModbusTCPSlave-DNPTCPMaster-MasterToSlaveMapping-GenPointUpdation-basicCommunication
    [Tags]        protocol_modbussx          
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    start DNP3 simulator
    ...    AND    sleep    4s
    ...    AND    configure DNP3 simulator    Analog Output Status    ${2} 
    ...    AND    Set dnp3 ip in configuration file    ${config_modbusS_dnp3M}    Node_1
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop dnp3s simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    ModBusMaster write value to holding register    ${1}     uint16    ${1234}    ${deviceaddr}
    Wait Until Keyword Succeeds    10x    1s    Read Dnp3 value and cheak if equals     ${1234}



SunSpecModbusMaster-ModbusTcpSlave-Iec104Slave-MasterToSlaveMapping-BasicCommunication
    [Tags]        protocol_modbussx           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup IEC104 master simulator    ${104_restport}    ${1}
    ...    AND    start ModBusMaster simulator
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_modbus_sunspec_104}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    ModBusMaster diconnect
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}

    connect IEC104 master to slave    ${DEV_IP}    ${104_restport}
    start data transfer on connection    ${104_restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${104_restport}
    Should be equal    ${condetails}    ${True}
    
    ModBusMaster write value to holding register    ${1}     uint16    ${1234}    ${deviceaddr}
    Wait Until Keyword Succeeds    10x    1s    Read sunspec value and cheak if equals     ${1234}


    Send Set measured normalized value command  ${104_restport}    ${4321}    ${1}
    Wait Until Keyword Succeeds    10x    1s    Read sunspec value and cheak if equals     ${4321}

    


ModbusS-Tcp-AnalogInput-ReadHoldingRegister-Double
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_holding_double}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v":11}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus holding reg and check value    ${1}     double    ${deviceaddr}    ${11}
    

ModbusS-Tcp-AnalogInput-ReadHoldingRegister-Float
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_holding_float}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v":11.1}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus holding reg and check value    ${1}     float    ${deviceaddr}    ${11.1}
ModbusS-Tcp-AnalogInput-ReadHoldingRegister-Float(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx            not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_holding_float_lsw}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v":11.1}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus holding reg and check value    ${1}     float[lsw-msw]    ${deviceaddr}    ${11.1}

ModbusS-Tcp-AnalogInput-ReadHoldingRegister-Signed32bit(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx             
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_holding_signed32}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v":-12}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus holding reg and check value    ${1}     int32[lsw-msw]    ${deviceaddr}    ${-12}

ModbusS-Tcp-AnalogInput-ReadHoldingRegister-Signed32bit(msw-lsw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_holding_signed32_mswlsw}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v":-12}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus holding reg and check value    ${1}     int32[msw-lsw]    ${deviceaddr}    ${-12}
ModbusS-Tcp-AnalogInput-ReadHoldingRegister-SignedSingleRegister
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_holding_signedsingle}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v":-1}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus holding reg and check value    ${1}     signedsingle    ${deviceaddr}    ${-1}

ModbusS-Tcp-AnalogInput-ReadHoldingRegister-Unsigned32bit(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_holding_unsigned32}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v":12}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus holding reg and check value    ${1}     uint32[lsw-msw]    ${deviceaddr}    ${12}
ModbusS-Tcp-AnalogInput-ReadHoldingRegister-Unsigned32bit(msw-lsw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_holding_unsigned32_mswlsw}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v":12}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus holding reg and check value    ${1}     uint32[msw-lsw]     ${deviceaddr}    ${12}
ModbusS-Tcp-AnalogInput-ReadHoldingRegister-UnsignedSingleRegister
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_holding_unsignedsingle}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v":3}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus holding reg and check value    ${1}     unsignedsingle    ${deviceaddr}    ${3}
ModbusS-Tcp-AnalogInput-ReadInputRegister-double
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_reading_reg}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"double":9999}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus Input reg and check value    ${1}     double    ${deviceaddr}    ${9999}

ModbusS-Tcp-AnalogInput-ReadInputRegister-Float
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_reading_reg}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"float":11.1}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus Input reg and check value    ${5}     float    ${deviceaddr}    ${11.1}

ModbusS-Tcp-AnalogInput-ReadInputRegister-Float(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx           not_ready 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_reading_reg}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"floatlsw":11.1}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus Input reg and check value    ${7}     float[lsw-msw]    ${deviceaddr}    ${11.1}

ModbusS-Tcp-AnalogInput-ReadInputRegister-Signed32bit(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_reading_reg}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"s32lsw":-12}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus Input reg and check value    ${9}     int32[lsw-msw]    ${deviceaddr}    ${-12}
ModbusS-Tcp-AnalogInput-ReadInputRegister-Signed32bit(msw-lsw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_reading_reg}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"s32msw":-12}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus Input reg and check value    ${11}     int32[msw-lsw]    ${deviceaddr}    ${-12}

ModbusS-Tcp-AnalogInput-ReadInputRegister-SignedSingleRegister
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_reading_reg}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"ssr":-1}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus Input reg and check value    ${13}     signedsingle    ${deviceaddr}    ${-1}

ModbusS-Tcp-AnalogInput-ReadInputRegister-Unsigned32bit(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_reading_reg}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"us32lsw":12}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus Input reg and check value    ${14}     uint32[lsw-msw]    ${deviceaddr}    ${12}
ModbusS-Tcp-AnalogInput-ReadInputRegister-Unsigned32bit(msw-lsw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_reading_reg}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"us32msw":12}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus Input reg and check value    ${16}     uint32[msw-lsw]     ${deviceaddr}    ${12}
ModbusS-Tcp-AnalogInput-ReadInputRegister-UnsignedSingleRegister
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_reading_reg}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"ussr":3}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus Input reg and check value    ${18}     unsignedsingle    ${deviceaddr}    ${3}

ModbusS-Tcp-PulseCounters-ReadHoldingRegister-Signed32bit(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_pulse_holding}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"s32lsw":-12}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus holding reg and check value    ${9}     int32[lsw-msw]    ${deviceaddr}    ${-12}

ModbusS-Tcp-PulseCounters-ReadHoldingRegister-Signed32bit(msw-lsw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_pulse_holding}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"s32msw":-12}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus holding reg and check value    ${11}     int32[msw-lsw]    ${deviceaddr}    ${-12}
ModbusS-Tcp-PulseCounters-ReadHoldingRegister-SignedSingleRegister
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_pulse_holding}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"ssr":-1}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus holding reg and check value    ${13}     signedsingle    ${deviceaddr}    ${-1}

ModbusS-Tcp-PulseCounters-ReadHoldingRegister-Unsigned32bit(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_pulse_holding}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"us32lsw":12}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus holding reg and check value    ${14}     uint32[lsw-msw]    ${deviceaddr}    ${12}
ModbusS-Tcp-PulseCounters-ReadHoldingRegister-Unsigned32bit(msw-lsw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_pulse_holding}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"us32msw":12}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus holding reg and check value    ${16}     uint32[msw-lsw]     ${deviceaddr}    ${12}

ModbusS-Tcp-PulseCounters-ReadHoldingRegister-UnsignedSingleRegister
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_pulse_holding}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"ussr":3}    retain=False
    Wait Until Keyword Succeeds    10x    1s    Read modbus holding reg and check value    ${18}     unsignedsingle    ${deviceaddr}    ${3}

ModbusM-Tcp-SingleIndication-ReadCoilStatus
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_coil}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v1":1}    retain=False
    sleep    2s
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    Wait Until Keyword Succeeds    10x    1s    Read modbus coil reg and check value     ${1}     single    ${deviceaddr}    ${1}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v1":0}    retain=False
    sleep    2s
    Wait Until Keyword Succeeds    10x    1s    Read modbus coil reg and check value     ${1}     single    ${deviceaddr}    ${0}

ModbusM-Tcp-SingleIndication-ReadDiscreteInput
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_coil}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v2":1}    retain=False
    sleep    2s
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    Wait Until Keyword Succeeds    10x    1s    Read modbus Discoil reg and check value     ${1}     single    ${deviceaddr}    ${1}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v2":0}    retain=False
    sleep    2s
    Wait Until Keyword Succeeds    10x    1s    Read modbus Discoil reg and check value     ${1}     single    ${deviceaddr}    ${0}

ModbusM-Tcp-DoubleIndication-ReadCoilStatus
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_coil}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v3":1}    retain=False
    sleep    3s
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    Wait Until Keyword Succeeds    10x    1s    Read modbus coil reg and check value     ${2}     doublebit    ${deviceaddr}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v3":0}    retain=False
    sleep    3s
    Wait Until Keyword Succeeds    10x    1s    Read modbus coil reg and check value     ${2}     doublebit    ${deviceaddr}    ${1}

ModbusS-Tcp-DoubleIndication-ReadDiscreteInput
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    Set Broker IP And Download Configuration         ${config_coil}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v4":1}    retain=False
    sleep    2s
    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    Wait Until Keyword Succeeds    10x    1s    Read modbus Discoil reg and check value     ${2}     doublebit    ${deviceaddr}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=modbus/p    payload={"v4":0}    retain=False
    sleep    2s
    Wait Until Keyword Succeeds    10x    1s    Read modbus Discoil reg and check value     ${2}     doublebit    ${deviceaddr}    ${1}

ModbusS-Tcp-WriteHoldingRegister-ForceMultipleRegister-Unsigned32Bit-lsw-msw
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_modbus_writeTest}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    Check whether process port established    sgl.hex    1506
    ModBusMaster write value to holding register    ${5}     uint32    ${23}    ${deviceaddr}
    verify command is being written to point    ${63001}    int32_3     fixed       ${0}     ${1507328}    ${TRUE}

ModbusS-Tcp-WriteHoldingRegister-ForceMultipleRegister-Unsigned32Bit-msw-lsw
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_modbus_writeTest}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    Check whether process port established    sgl.hex    1506
    ModBusMaster write value to holding register    ${7}     uint32    ${23}    ${deviceaddr}
    verify command is being written to point    ${63001}    uint32_3     fixed       ${0}     ${23}    ${TRUE}


ModbusS-Tcp-WriteHoldingRegister-ForceMultipleRegister-Float-lsw-msw
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_modbus_writeTest_signed32}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    Check whether process port established    sgl.hex    1506
    ModBusMaster write value to holding register    ${5}     float    ${1}    ${deviceaddr}
    verify command is being written to point    ${63001}    float32     fixed       ${0}     ${16256}    ${TRUE}

ModbusS-Tcp-WriteHoldingRegister-ForceMultipleRegister-Float
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_modbus_writeTest}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    Check whether process port established    sgl.hex    1506
    ModBusMaster write value to holding register    ${11}     float    ${23}    ${deviceaddr}
    verify command is being written to point    ${63001}    float32     fixed       ${0}     ${1102577664}    ${TRUE}

ModbusS-Tcp-WriteHoldingRegister-ForceMultipleRegister-Signed32Bit-lsw-msw
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_modbus_writeTest_signed32}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    Check whether process port established    sgl.hex    1506
    ModBusMaster write value to holding register    ${1}     int32    ${23}    ${deviceaddr}
    verify command is being written to point    ${63001}    int32_3     fixed       ${0}     ${1507328}    ${TRUE}

ModbusS-Tcp-WriteHoldingRegister-ForceMultipleRegister-Signed32Bit-msw-lsw
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_modbus_writeTest_signed32}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    Check whether process port established    sgl.hex    1506
    ModBusMaster write value to holding register    ${3}     int32    ${23}    ${deviceaddr}
    verify command is being written to point    ${63001}    uint32_3     fixed       ${0}     ${23}    ${TRUE}

ModbusS-Tcp-WriteHoldingRegister-ForceSingleRegister-UnsignedSingleRegister
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_modbus_writeTest}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    Check whether process port established    sgl.hex    1506
    ModBusMaster write value to holding register    ${1}     uint16    ${23}    ${deviceaddr}
    verify command is being written to point    ${63001}    int16_4     fixed       ${0}     ${23}    ${TRUE}

ModbusS-Tcp-WriteHoldingRegister-ForceSingleRegister-SignedSingleRegister
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_modbus_writeTest}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop sunspec simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    Check whether process port established    sgl.hex    1506
    ModBusMaster write value to holding register    ${2}     int16    ${23}    ${deviceaddr}
    verify command is being written to point    ${63001}    uint16_4     fixed       ${0}     ${23}    ${TRUE}

ModbusS-Tcp-WriteSingleCommand-ForceSingleCoil
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator        #starting modbus slave sim
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    start ModBusMaster simulator  #starting modbus master sim
    ...    AND    Set modbus master ip in configuration file    ${config_modbus_writeTest_binaryPoints}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop modbus simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    Check whether process port established    sgl.hex    1506
    ModBusMaster write single coil to Force Coil register    ${1}    ${1}    ${deviceaddr}
    sleep    2s
    Wait till command is written to modbus    ${1}    ${1}    ${1}    ${1}

    ModBusMaster write single coil to Force Coil register    ${1}    ${0}    ${deviceaddr}
    sleep    2s
    Wait till command is written to modbus    ${1}    ${1}    ${1}    ${0}

ModbusS-Tcp-WriteSingleCommand-ForceSingleRegister
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator        #starting modbus slave sim
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    start ModBusMaster simulator  #starting modbus master sim
    ...    AND    Set modbus master ip in configuration file    ${config_modbus_writeTest_binaryPoints}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop modbus simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    Check whether process port established    sgl.hex    1506
    ModBusMaster write value to holding register     ${1}     uint16    ${1}    ${deviceaddr}
    sleep    2s
    Wait till command is written to modbus    ${3}    ${1}    ${1}    ${1}

    ModBusMaster write value to holding register     ${1}     uint16    ${0}    ${deviceaddr}
    sleep    2s
    Wait till command is written to modbus    ${3}    ${1}    ${1}    ${0}

ModbusS-Tcp-WriteDoubleCommand-ForceMultipleCoil
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbussx       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator        #starting modbus slave sim
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    start ModBusMaster simulator  #starting modbus master sim
    ...    AND    Set modbus master ip in configuration file    ${config_modbus_writeTest_binaryPoints}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop modbus simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${modbusmasterport}   ${deviceaddr}
    Check whether process port established    sgl.hex    1506

    ModBusMaster write multiple coil to Force Coil register    ${5}    [0,1]    ${deviceaddr}
    sleep    3s
    ${register_Value}=    Read value from Modbus simulator    ${1}    ${5}    ${2}
    ${rec_val_1}=    Convert to Integer    ${register_Value}[0]
    ${rec_val_2}=    Convert to Integer    ${register_Value}[1]
    ${evaluated_value}=    Evaluate    (${rec_val_2} << 1) | ${rec_val_1}
    ${evaluated_value}=    Convert to integer    ${evaluated_value}
    Should be equal as Integers    ${evaluated_value}    ${2}

    ModBusMaster write multiple coil to Force Coil register     ${5}    [1,0]    ${deviceaddr}
    sleep    3s
    ${register_Valueii}=    Read value from Modbus simulator    ${1}    ${5}    ${2}
    ${rec_val_1ii}=    Convert to Integer    ${register_Valueii}[0]
    ${rec_val_2ii}=    Convert to Integer    ${register_Valueii}[1]
    ${evaluated_valueii}=    Evaluate    (${rec_val_2ii} << 1) | ${rec_val_1ii}
    ${evaluated_valueii}=    Convert to Integer    ${evaluated_valueii}
    Should be equal as Integers    ${evaluated_valueii}    ${1}
    