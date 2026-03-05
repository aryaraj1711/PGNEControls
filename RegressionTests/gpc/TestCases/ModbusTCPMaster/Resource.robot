*** Settings ***
Resource                ../../GlobalResources/ModbusSimulatorResource.robot
Library                 ../../../Libs/DNP_master_and_mqtt_subscriber.py
Library                 MQTTLibrary
Resource                ../IEEE2030.5/Resource.robot

*** Variables ***
${broker_address}                           ${EXT_DEV_IP}
${broker_port}                              ${1883}
${DNPport}                                  ${20000} 
${ModbusTestSimDir}                         ${ModbusFilesDir}/ModbusTCPTestSim
${ModbusommandTestSimDir}                   ${ModbusFilesDir}/ModbusTCPCommandTestSim
        
${SimContainer}                             testmodbussim  
${CommandTestSimContainer}                  commandtestmodbussim
        
${TestSimDockImgeNme}                       testmodbusserver:V1
${Modbus_Test_Sim_File}                     testmodbusserver.tar.gz

${CommandTestSimDockImgeNme}                commandtestmodbusserver:V1
${Modbus_Command_Test_Sim_File}             commandtestmodbusserver.tar.gz


*** Keywords ***
Set broker ip and modbus ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${Modbus_simulator_ip}    Type    IP    Node    DisplayName     Node_1
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set modbus ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${Modbus_simulator_ip}    Type    IP    Node    DisplayName     Node_1
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

modbus fetch log and check Leak
    [Arguments]     ${channel1}=${1}     ${channel2}=${2}
    Get Modbus Log
    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    Log_Traff_Monitor_On_Test_Failure    ${channel1}    ${channel2}
    Stop_Traff_Monitor
    Check for Memory Leak

modbus fetch log and check Leak any
    Get Modbus Log
    Log communication log    ${dev_ip}    5683
    Log_Traff_Monitor    ${1}    ${2}
    Stop_Traff_Monitor
    Check for Memory Leak

modbus fetch log and check Leak3
    Get Modbus Log
    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    Log_Traff_Monitor_On_Test_Failure    ${1}    ${3}
    Stop_Traff_Monitor
    Check for Memory Leak

modbus fetch log and check Leak4
    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    Stop_Traff_Monitor
    Check for Memory Leak

Conditionally Round or Truncate
    [Arguments]    ${actualvalue}  ${scale}   ${flag}
    # Evaluate based on flag
    ${result}=    Evaluate    ${actualvalue} * ${scale}
    ${result}=    Run Keyword If    ${flag}    Evaluate    round(${result}, 4)
    ...   ELSE    Evaluate    int(${result})
    [Return]    ${result}
Verify value
    [Arguments]    ${msg}   ${scale}=${1}    ${round}=${1}
    log    ${msg}
    ${data}=    evaluate    json.loads('''${msg}''')    json
    ${regType}=    Get From Dictionary    ${data}    regType
    ${startAddress}=    Get From Dictionary    ${data}    startAddress
    ${recevdvalue}=    Get From Dictionary    ${data}    value
    ${reg_count}=    Run Keyword If    ${regtype}==${3}    Set Variable    ${2}
    ...    ELSE IF    ${regtype}==${4}    Set Variable    ${2}
    ...    ELSE    Set Variable    ${1}
    ${count}=    Evaluate    $data.get("count",${reg_count})
    ${float_double}=    Evaluate    $data.get("float_double",${None})
    ${msw-lsw}=    Evaluate    $data.get("msw-lsw",${True})
    ${signed}=    Evaluate    $data.get("signed",${False})
    ${single_indication}=    Evaluate    $data.get("single_indication",${False})
    ${actualvalue}=    Get value from modbus config    ${regType}    ${startAddress}    ${count}    ${msw-lsw}    ${float_double}    ${signed}    ${single_indication}
    ${recevdvalue}=    Convert To Number    ${recevdvalue}    6
    ${actualvalue}=    Convert To Number    ${actualvalue}    6
    #applying scale
    ${actualvalue}=    Conditionally Round or Truncate   ${actualvalue}    ${scale}   ${round}
    log    ${recevdvalue}
    log    ${actualvalue}
    ${result1}=    Run Keyword If    ${recevdvalue}==${actualvalue}    set variable    passed
    ...    ELSE    set variable    failed
    ${diff_value}=    Evaluate    abs(${actualvalue}-${recevdvalue})
    ${result2}=    Run Keyword If    ${diff_value} < ${.001}      set variable    passed
    ...    ELSE    set variable    failed
    ${result}=    Evaluate    '${result1}'=='failed' and '${result2}'=='failed'
    Run Keyword And Continue On Failure    Run Keyword if    ${result}    Fail    msg=${actualvalue} != ${recevdvalue}

Send dnp frame to slave and Subscribe
    [Arguments]    ${customframe}    ${expectedvalue}    ${s_topic}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${s_topic}  qos=${0}  timeout=${0}    limit=${0}
    ${DNP_error}=    send_DNP_command    ${DEV_IP}    ${DNPport}    custom    ${customframe}
    ${recvdMsg}=    MQTTLibrary.listen    ${s_topic}    timeout=${10}    limit=${1}
    Log    ${recvdMsg}
    Log    ${DNP_error}
    Should Be Equal    ${DNP_error}    ${1}    msg=DNP error
    Length Should Be    ${recvdMsg}    ${1}    msg=message is empty
    ${data}=    evaluate    json.loads('''${recvdMsg}[0]''')    json
    Should be Equal as Numbers    ${expectedvalue}    ${data}[value]    msg=received value ${data}[value] not equal to ${expectedvalue}
    [Teardown]    MQTTLibrary.Unsubscribe    ${s_topic}

Setup Test server
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    Execute Command    rm -rf ${ModbusSimPath}/ModbusTCPTestSim    sudo=${Modbus_Simulator_sudo}    sudo_password=${Modbus_Simulator_PWD}
    Put Directory           ${ModbusTestSimDir}       ${ModbusSimPath}/ModbusTCPTestSim    recursive=True                 

Setup Command Test server
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    Execute Command    rm -rf ${ModbusSimPath}/ModbusTCPCommandTestSim    sudo=${Modbus_Simulator_sudo}    sudo_password=${Modbus_Simulator_PWD}
    Put File           ${ModbusommandTestSimDir}/${Modbus_Command_Test_Sim_File}       ${ModbusSimPath}/ModbusTCPCommandTestSim/    

Start modbus server   
    [Arguments]     ${TestSimPort}     ${TestMode}    ${val}    ${sim_port}=${TestSimPort} 
    Stop test server
    Open Connection And Log In    ${Modbus_simulator_ip}    ${Modbus_simulator_username}    ${Modbus_Simulator_PWD}   ${alias_external}
    Execute Command    sh -c 'docker run -d -e simport=${TestSimPort} -e simmode=${TestMode} -e simval=${val} -p ${TestSimPort}:${TestSimPort} --name ${SimContainer} ${TestSimDockImgeNme}'    sudo=${Modbus_Simulator_sudo}    sudo_password=${Modbus_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${TestSimPort}    LISTEN    ${SimContainer}

Stop test server
    Open Connection And Log In    ${Modbus_simulator_ip}    ${Modbus_simulator_username}    ${Modbus_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a | grep ${TestSimDockImgeNme} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    sudo=${Modbus_Simulator_sudo}    sudo_password=${Modbus_Simulator_PWD}
    Execute command    docker container rm ${container_id}     sudo=${Modbus_Simulator_sudo}    sudo_password=${Modbus_Simulator_PWD}

Get JSON message
    [Arguments]    ${topic}
    ${curr_conn}=    Get Connection
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    externaler
    ${json}=       Execute Command    mosquitto_sub -t ${topic} -C 1
    Log to Console    ${json}
    [Teardown]    Run Keywords     Close all connections
    [Return]       ${json}

Checking Value And Quality
    [Arguments]   ${publishjson}    ${value}    ${quality}
    ${jSON}=                      Convert String to JSON    ${publishjson}
    ${pub_value}=                Get Value From Json    ${JSON}    $.GENPOINT[-1].Value
    Log           ${pub_value}
    Should be equal As Numbers    ${value}    ${pub_value}[0]
    ${pub_quality}=                Get Value From Json    ${JSON}    $.GENPOINT[-1].Quality
    Log           ${pub_quality}
    Should be equal As Numbers    ${quality}    ${pub_quality}[0] 

Start Modbus Command Handling Server
    [Arguments]    ${TestSimPort}    ${testmode}    ${readval}
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${Modbus_simulator_ip}    ${Modbus_simulator_username}    ${Modbus_Simulator_PWD}   ${alias_external}     ${Modbus_simulator_SSHport}
    Stop Modbus Command Test Sever
    Log To Console    Running the Command Test Server
    Run keyword and continue on failure    Execute command    docker run --name ${CommandTestSimContainer} -p ${TestSimPort}:${TestSimPort} -e simport=${TestSimPort} -e simip=${Modbus_simulator_ip} -e simmode=${TestMode} -e simreadval=${readval} ${CommandTestSimDockImgeNme}    sudo=${Modbus_Simulator_sudo}    sudo_password=${Modbus_Simulator_PWD}    timeout=150    return_stdout=True    return_rc=True    return_stderr=True
    ${simrc}=    Execute Command    docker wait ${CommandTestSimContainer}    return_stdout=True    return_stderr=True    return_rc=True
    [Return]    ${simrc}[0]
    
Stop Modbus Command Test Sever
    Log to Console    Stopping Command test server
    Open Connection And Log In    ${Modbus_simulator_ip}    ${Modbus_simulator_username}    ${Modbus_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a | grep ${CommandTestSimDockImgeNme} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    sudo=${Modbus_Simulator_sudo}    sudo_password=${Modbus_Simulator_PWD}
    Execute command    docker container rm ${container_id}     sudo=${Modbus_Simulator_sudo}    sudo_password=${Modbus_Simulator_PWD}
    
    