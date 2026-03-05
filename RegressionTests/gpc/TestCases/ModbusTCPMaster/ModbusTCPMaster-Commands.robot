*** Settings ***
Resource          ${EXECDIR}/fs/GlobalResources/Resource.robot
Resource          ${EXECDIR}/gpc/GlobalResources/Resource.robot
Resource          ${EXECDIR}/gpc/GlobalResources/PortForwarder.robot
Resource          ${EXECDIR}/gpc/GlobalResources/DNP3_M_SimulatorResource.robot
Resource          Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        stop portForwarder
...    AND        Clear Asan Logs
...    AND        Pull and tag docker image from repo    ${Modbus_sim}
...    AND        Pull and tag docker image from repo    ${DNP3M_SIM_image_name}
...    AND        Pull and tag docker image from repo    ${portForwarder_image_name}

Suite Teardown    Run Keywords  stop modbus simulator
...    AND        stop portForwarder
...    AND        stop DNP3M simulator
...    AND        Close all connections

*** Keywords ***
Check DNP3 Command Status
    [Arguments]    ${address}    ${status}
    ${resp}=    DNP3M Fetch Command Response    ${address}
    Should Be Equal As Strings    ${resp.content}    ${status}

*** Variables ***
# AO  - Analog Output
# FSR - Force Single Register
# SSR - Signed Single Register
 
${AO_FSR_SSR_Config}        ${ModbusFilesDir}/AO_FSR_SSR_Config.xml

*** Test Cases ***
ModbusM-AnalogOutputs-ForceSingleRegister-SignedSingleRegister-Command-Failure
    [Tags]         protocol_modbusmx
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json
    ...    AND     Set broker ip and modbus ip in configuration file    ${AO_FSR_SSR_Config}
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${2}
    ...    AND     Check whether process port established    sgl.hex    1883
    ...    AND     MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND     start DNP3M simulator
    ...    AND     configure DNP3M    ${DEV_IP}    ${20000}

    [Teardown]     Run Keywords    MQTTLibrary.Disconnect
    ...    AND     stop modbus simulator
    ...    AND     stop DNP3M simulator
    ...    AND     fetch log and check Leak
    ...    AND     post teardown actions

    DNP3M connect

    # Execute A Successfull Command
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/command4  qos=${0}  timeout=${0}    limit=${1}
    DNP3M Execute Command    DirectOperate-Analog    ${0}     Int32    ${15}
    Wait Until Keyword Succeeds    10x    1s    Check DNP3 Command Status    ${0}    SUCCESS
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    MQTTLibrary.UnSubscribe    topic=modbus/command4
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    15
    # End

    # Simulate A Command Failure and Verify the Result
    DNP3M Execute Command    DirectOperate-Analog    ${1}     Int32    ${20}
    Wait Until Keyword Succeeds    10x    1s    Check DNP3 Command Status    ${1}    NOT_SUPPORTED
    # End

    # Execute A Successfull Command Again To Verify Further Command Executions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/command4  qos=${0}  timeout=${0}    limit=${1}
    DNP3M Execute Command    DirectOperate-Analog    ${0}     Int32    ${25}
    Wait Until Keyword Succeeds    10x    1s    Check DNP3 Command Status    ${0}    SUCCESS
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    MQTTLibrary.UnSubscribe    topic=modbus/command4
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    25
    # End

ModbusM-AnalogOutputs-ForceSingleRegister-SignedSingleRegister-Command-Timeout
    [Tags]         protocol_modbusmx
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1505}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1505}
    ...    AND     start portForwarder without protocol    1515    ${EXT_DEV_IP}    1505
    ...    AND     Set broker ip and modbus ip in configuration file    ${AO_FSR_SSR_Config}
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${2}
    ...    AND     Check whether process port established    sgl.hex    1883
    ...    AND     MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND     start DNP3M simulator
    ...    AND     configure DNP3M    ${DEV_IP}    ${20000}

    [Teardown]     Run Keywords    MQTTLibrary.Disconnect
    ...    AND     stop portForwarder
    ...    AND     stop modbus simulator
    ...    AND     stop DNP3M simulator
    ...    AND     fetch log and check Leak
    ...    AND     post teardown actions

    DNP3M connect

    # Execute A Successfull Command
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/command4  qos=${0}  timeout=${0}    limit=${1}
    DNP3M Execute Command    DirectOperate-Analog    ${0}     Int32    ${15}
    Wait Until Keyword Succeeds    10x    1s    Check DNP3 Command Status    ${0}    SUCCESS
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    MQTTLibrary.UnSubscribe    topic=modbus/command4
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    15
    # End

    # Simulate A Command Timeout For Second Command And Verify Timeout Status
    pause portForwarder
    DNP3M Execute Command    DirectOperate-Analog    ${0}     Int32    ${20}
    Wait Until Keyword Succeeds    20x    1s    Check DNP3 Command Status    ${0}    TIMEOUT
    resume portForwarder
    Wait Until Keyword Succeeds    20x    1s    Check for port established in netstat    docker    1505    # Waiting For Modbus To Reconnect After Timeout
    # End

    # Execute A Successfull Command Again To Verify Further Command Executions
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/command4  qos=${0}  timeout=${0}    limit=${1}
    DNP3M Execute Command    DirectOperate-Analog    ${0}     Int32    ${25}
    Wait Until Keyword Succeeds    10x    1s    Check DNP3 Command Status    ${0}    SUCCESS
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    MQTTLibrary.UnSubscribe    topic=modbus/command4
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    25
    #End
