*** Settings ***
Library                 JSONLibrary
Library                 RequestsLibrary
Library                 ../../Libs/Custom_Requests.py
Resource                Resource.robot

*** Variables ***
${ModbusFilesDir}                  ${TestFilesCommonDir}/ModbusTCPMaster
${ModbusRTUFilesDir}               ${TestFilesCommonDir}/ModbusRTUMaster
${Modbus_Simulator_Dir}            ${ModbusFilesDir}/ModbusTCPSim
${Modbus_Simulator_sudo}           true
${Modbus_sim}                      modbus-server-docker:V2
${Modbus_sim_name}                 modbus-server-docker
${Modbus_Simulator_PWD}            ${EXT_DEV_PASSWORD}
${Modbus_simulator}                modbusServer
${Modbus_simulator_ip}             ${EXT_DEV_IP}
${Modbus_simulator_username}       ${EXT_DEV_USERNAME}
${Modbus_simulator_SSHport}           ${EXT_DEV_PORT}
${ModbusSimPath}                   /home/${Modbus_simulator_username}/ModbusServerSimulator
${ModbusSim_configPath}            ${ModbusSimPath}/conf/reg_config.json
${ModbusSim_configfile_global}     ${Modbus_Simulator_Dir}/conf/reg_config.json
${Modbus_logfile}                  ModbusLog.out
${Modbus_logfile_Directory}        /home/${Modbus_simulator_username}/ModbusServerSimulator
${Modbus_logfile_Path}             /home/${Modbus_simulator_username}/ModbusServerSimulator/${Modbus_logfile}

${Modbus_simulator_port}           6000
${Modbus_Base_URL}                         http://${Modbus_simulator_ip}:${Modbus_simulator_port}
${Modbus_config_uri}                /config
${Modbus_write_uri}                /write
${Modbus_read_uri}                /read

${HoldingRegister}                   ${3}


*** Keywords ***

setup modbus simulator
    Log to console    Setting up Modbus simulator...
    Execute command    rm -rf ${Modbus_logfile_Directory}    sudo=${Modbus_Simulator_sudo}    sudo_password=${Modbus_Simulator_PWD}
    Execute command    mkdir -p ${Modbus_logfile_Directory}

stop modbus simulator
    Open Connection And Log In    ${Modbus_simulator_ip}    ${Modbus_simulator_username}    ${Modbus_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a | grep ${Modbus_sim} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    sudo=${Modbus_Simulator_sudo}    sudo_password=${Modbus_Simulator_PWD}
    Execute command    docker container rm ${container_id}     sudo=${Modbus_Simulator_sudo}    sudo_password=${Modbus_Simulator_PWD}


configure modbus simulator
    [Arguments]    ${configuration}=/opt/reg_config.json    ${tcp_port}=1515    ${server_type}=tcp   ${tcp_host}=0.0.0.0   
    ...    ${serial_port}=/dev/ttyS0   ${baudrate}=9600   ${stopbits}=1   ${bytesize}=8   ${timeout}=1000   ${parity}=E
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${config_json}=    Catenate
    ...                {
    ...                    "server_type":"${server_type}",
    ...                    "tcp_host":"${tcp_host}",
    ...                    "tcp_port":"${tcp_port}",
    ...                    "serial_port":"${serial_port}",
    ...                    "baudrate":"${baudrate}",
    ...                    "stopbits":"${stopbits}",
    ...                    "bytesize":"${bytesize}",
    ...                    "timeout":"${timeout}",
    ...                    "parity":"${parity}",
    ...                    "configuration":"${configuration}"
    ...                } 

    ${config_json}=    Convert String to JSON     ${config_json}
    ${response}=       Post To Url    http://${Modbus_simulator_ip}:${Modbus_simulator_port}   /config    json=${config_json}    headers=${headers} 
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}


start modbus simulator
    [Arguments]    ${sim_port}=1515   ${comport}=/dev/ttyS0
    stop modbus simulator
    Open Connection And Log In    ${Modbus_simulator_ip}    ${Modbus_simulator_username}    ${Modbus_Simulator_PWD}   ${alias_external}
    setup modbus simulator
    Execute command    docker run -d --rm -v ${Modbus_logfile_Directory}:/opt/modbusServerLog --name ${Modbus_sim_name} -p ${Modbus_simulator_port}:${Modbus_simulator_port} --privileged -v ${comport}:${comport} -p ${sim_port}:${sim_port} ${Modbus_sim}    sudo=${Modbus_Simulator_sudo}    sudo_password=${Modbus_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${Modbus_simulator_port}    LISTEN    ${Modbus_sim_name}

Convert to Integer from double indication
    [Arguments]    ${val}
    Run Keyword IF    '${val}'=='00'    Return from Keyword    ${0}
    ...    ELSE IF    '${val}'=='01'    Return from Keyword    ${2}
    ...    ELSE IF    '${val}'=='10'    Return from Keyword    ${1}
    ...    ELSE IF    '${val}'=='11'    Return from Keyword    ${3}
    ...    ELSE    Return from Keyword    ${0}

Convert to Boolean from double indication
    [Arguments]    ${val}
    Run Keyword IF    '${val}'=='00'    Return from Keyword    ${0}
    ...    ELSE IF    '${val}'=='01'    Return from Keyword    ${1}
    ...    ELSE IF    '${val}'=='10'    Return from Keyword    ${0}
    ...    ELSE IF    '${val}'=='11'    Return from Keyword    ${0}
    ...    ELSE    Return from Keyword    ${0}

Convert to single indication
    [Arguments]    ${val}
    ${val}=    Convert to Integer    ${val}    16
    Run Keyword IF    ${val}==${0}    Return from Keyword    ${0}
    ...    ELSE    Return from Keyword    ${1}

Get value from modbus config
    [Arguments]    ${regtype}    ${startAddress}    ${count}=${1}    ${msw-lsw}=${True}    ${float_double}=${None}    ${signed}=${False}    ${single_indication}=${False}    ${double_type}=boolean
    ${json_config}=    Load JSON From File    ${ModbusSim_configfile_global}
    ${reg_name}=    Run Keyword If    ${regtype}==${1}    Set Variable    co
    ...    ELSE IF    ${regtype}==${2}    Set Variable    di
    ...    ELSE IF    ${regtype}==${3}    Set Variable    hr
    ...    ELSE IF    ${regtype}==${4}    Set Variable    ir
    ...    ELSE    Return From Keyword    ${None}
    ${index}=    Convert To Integer    ${startAddress}
    ${reg}=    Get Value From Json    ${json_config}    ${reg_name}
    ${reg}=    set Variable    ${reg}[0]
    ${val}=    set Variable    ${EMPTY}
    # ${count_1}=    Evaluate    ${count}-${1}
    ${start}=    Run keyword if    '${msw-lsw}'=='${True}'    set Variable    ${0}
    ...    ELSE    Evaluate    ${count}-${1}
    ${end}=    Run keyword if    '${msw-lsw}'=='${True}'    set Variable    ${count}
    ...    ELSE    Evaluate    -1
    ${step}=    Run keyword if    '${msw-lsw}'=='${True}'    set Variable    1
    ...    ELSE    set Variable    -1
    FOR    ${i}    IN RANGE    ${start}    ${end}    ${step}
        ${n}=    Evaluate    ${i}+${index}
        ${val}=    Catenate    SEPARATOR=    ${val}    ${reg}[${n}]
    END
    ${val}=    Run Keyword If    ${regtype}==${1} and ${count}==${1}    Convert to Integer    ${val}    2
    ...    ELSE IF    ${regtype}==${2} and ${count}==${1}    Convert to Integer    ${val}    2
    ...    ELSE IF    ${regtype}==${1} and ${count}==${2} and '${double_type}'=='boolean'    Convert to Boolean from double indication    ${val}
    ...    ELSE IF    ${regtype}==${1} and ${count}==${2} and '${double_type}'=='integer'    Convert to Integer from double indication    ${val}
    ...    ELSE IF    ${regtype}==${2} and ${count}==${2} and '${double_type}'=='boolean'    Convert to Boolean from double indication    ${val}
    ...    ELSE IF    ${regtype}==${2} and ${count}==${2} and '${double_type}'=='integer'    Convert to Integer from double indication    ${val}
    ...    ELSE IF    ${regtype}==${3} and ${count}==${1} and '${single_indication}'!='${False}'    Convert to single indication    ${val}
    ...    ELSE IF    ${regtype}==${4} and ${count}==${1} and '${single_indication}'!='${False}'    Convert to single indication    ${val}
    ...    ELSE IF    '${float_double}'=='f'    Evaluate    struct.unpack('!f', bytes.fromhex("${val}"))[0]    modules=struct
    ...    ELSE IF    '${float_double}'=='d'    Evaluate    struct.unpack('!d', bytes.fromhex("${val}"))[0]    modules=struct
    ...    ELSE IF    '${signed}'=='${True}' and ${count}==${2}    Evaluate    struct.unpack('!l', bytes.fromhex("${val}"))[0]    modules=struct
    ...    ELSE IF    '${signed}'=='${True}' and ${count}==${4}    Evaluate    struct.unpack('!q', bytes.fromhex("${val}"))[0]    modules=struct
    ...    ELSE IF    '${signed}'=='${True}' and ${count}==${1}    Evaluate    struct.unpack('!h', bytes.fromhex("${val}"))[0]    modules=struct
    ...    ELSE    Convert to Integer    ${val}    16
    [Return]    ${val}

Get Modbus Log
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${Modbus_simulator_ip}    ${Modbus_simulator_username}    ${Modbus_Simulator_PWD}   ${alias_external}     ${Modbus_simulator_SSHport}
    SSHLibrary.Get File    ${Modbus_logfile_Path}    ${ModbusFilesDir}/
    OS.Log File    ${ModbusFilesDir}/${Modbus_logfile}
    OS.Remove File    ${ModbusFilesDir}/${Modbus_logfile}
    Switch connection with alias    ${curr_conn.alias}

Write value to Modbus simulator
    [Arguments]    ${regType}    ${startAddress}    ${value}
    ${startAddress}=    Convert To Hex    ${startAddress}
    ${reg_count}=    Run Keyword If    ${regtype}==${1}    Set Variable    ${1}
    ...    ELSE IF    ${regtype}==${2}    Set Variable    ${1}
    ...    ELSE IF    ${regtype}==${3}    Set Variable    ${4}
    ...    ELSE IF    ${regtype}==${4}    Set Variable    ${4}
    @{regs}=    Split String    ${value}
    FOR    ${reg}    IN    @{regs}
        Length should be    ${reg}    ${reg_count}    msg=Value of each register should be separated by space
    END
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${config_json}=    Convert String to JSON    { "regType": ${regType}, "startAddress": "${startAddress}", "hexString": "${value}"}
    ${response}=    Post To Url    ${Modbus_Base_URL}    ${Modbus_write_uri}    json=${config_json}    headers=${headers}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}


Read value from Modbus simulator
    [Arguments]    ${regType}    ${startAddress}    ${count}
    ${startAddress}=    Convert To Hex    ${startAddress}
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${config_json}=    Convert String to JSON    { "regType": ${regType}, "startAddress": "${startAddress}", "count": ${count}}
    ${response}=    Get From Url   ${Modbus_Base_URL}    ${Modbus_read_uri}    json=${config_json}    headers=${headers} 
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    ${value}=     Convert String to JSON    ${response.content}
    ${value}=    Get from Dictionary    ${value}    value
    [Return]    ${value}

Write coil value to Modbus simulator
    [Arguments]    ${startAddress}    ${value}
    Write value to Modbus simulator    ${1}    ${startAddress}    ${value}

Write Discrete Input value to Modbus simulator
    [Arguments]    ${startAddress}    ${value}
    Write value to Modbus simulator    ${2}    ${startAddress}    ${value}

Write Holding Registers value to Modbus simulator
    [Arguments]    ${startAddress}    ${value}
    Write value to Modbus simulator    ${3}    ${startAddress}    ${value}

Write Input Registers value to Modbus simulator
    [Arguments]    ${startAddress}    ${value}
    Write value to Modbus simulator    ${4}    ${startAddress}    ${value}

Read coil value from Modbus simulator
    [Arguments]    ${startAddress}    ${count}
    ${val}=    Read value from Modbus simulator    ${1}    ${startAddress}    ${count}
    [Return]    ${val}

Read Discrete Input value from Modbus simulator
    [Arguments]    ${startAddress}    ${count}
    ${val}=    Read value from Modbus simulator    ${2}    ${startAddress}    ${count}
    [Return]    ${val}

Read Holding Registers value from Modbus simulator
    [Arguments]    ${startAddress}    ${count}
    ${val}=    Read value from Modbus simulator    ${3}    ${startAddress}    ${count}
    [Return]    ${val}

Read Input Registers value from Modbus simulator
    [Arguments]    ${startAddress}    ${count}
    ${val}=    Read value from Modbus simulator    ${4}    ${startAddress}    ${count}
    [Return]    ${val}

Hex register 2 actual value
    [Arguments]    ${reg}    ${regtype}    ${count}=${1}    ${msw-lsw}=${True}    ${float_double}=${None}    ${signed}=${False}    ${single_indication}=${False}     ${double_type}=boolean
    ${val}=    set Variable    ${EMPTY}
    # ${count_1}=    Evaluate    ${count}-${1}
    ${start}=    Run keyword if    '${msw-lsw}'=='${True}'    set Variable    ${0}
    ...    ELSE    Evaluate    ${count}-${1}
    ${end}=    Run keyword if    '${msw-lsw}'=='${True}'    set Variable    ${count}
    ...    ELSE    Evaluate    -1
    ${step}=    Run keyword if    '${msw-lsw}'=='${True}'    set Variable    1
    ...    ELSE    set Variable    -1
    FOR    ${i}    IN RANGE    ${start}    ${end}    ${step}
        ${n}=    Evaluate    ${i}+${0}
        ${x}=    Convert To Hex    ${reg}[${n}]
        ${val}=    Catenate    SEPARATOR=    ${val}    ${x}
    END
    ${val}=    Run Keyword If    '${float_double}'=='f'    Convert To Hex    ${val}    length=8    base=16
    ...    ELSE IF    '${float_double}'=='d'    Convert To Hex    ${val}    length=16    base=16
    ...    ELSE    set Variable    ${val}
    ${val}=    Run Keyword If    ${regtype}==${1} and ${count}==${1}    Convert to Integer    ${val}    2
    ...    ELSE IF    ${regtype}==${2} and ${count}==${1}    Convert to Integer    ${val}    2
    ...    ELSE IF    ${regtype}==${1} and ${count}==${2} and '${double_type}'=='boolean'   Convert to Boolean from double indication    ${val}
    ...    ELSE IF    ${regtype}==${1} and ${count}==${2} and '${double_type}'=='integer'   Convert to Integer from double indication    ${val}
    ...    ELSE IF    ${regtype}==${2} and ${count}==${2} and '${double_type}'=='boolean'   Convert to Boolean from double indication    ${val}
    ...    ELSE IF    ${regtype}==${2} and ${count}==${2} and '${double_type}'=='integer'   Convert to Integer from double indication    ${val}
    ...    ELSE IF    ${regtype}==${3} and ${count}==${1} and '${single_indication}'!='${False}'    Convert to single indication    ${val}
    ...    ELSE IF    ${regtype}==${4} and ${count}==${1} and '${single_indication}'!='${False}'    Convert to single indication    ${val}
    ...    ELSE IF    '${float_double}'=='f'    Evaluate    struct.unpack('!f', bytes.fromhex("${val}"))[0]    modules=struct
    ...    ELSE IF    '${float_double}'=='d'    Evaluate    struct.unpack('!d', bytes.fromhex("${val}"))[0]    modules=struct
    ...    ELSE IF    '${signed}'=='${True}' and ${count}==${2}    Evaluate    struct.unpack('!l', bytes.fromhex("${val}"))[0]    modules=struct
    ...    ELSE IF    '${signed}'=='${True}' and ${count}==${4}    Evaluate    struct.unpack('!q', bytes.fromhex("${val}"))[0]    modules=struct
    ...    ELSE IF    '${signed}'=='${True}' and ${count}==${1}    Evaluate    struct.unpack('!h', bytes.fromhex("${val}"))[0]    modules=struct
    ...    ELSE    Convert to Integer    ${val}    16
    [Return]    ${val}

get value from modbus and verify
    [Arguments]    ${regType}    ${startAddress}    ${count}    ${expected_val}
    ${rec_val}=    Read value from Modbus simulator    ${regType}    ${startAddress}    ${count}
    Log    ${rec_val}
    ${rec_val}=    Convert to Number    ${rec_val}[0]
    should be equal    ${rec_val}    ${expected_val}

Wait till command is written to modbus
    [Arguments]    ${regType}    ${startAddress}    ${count}    ${expected_val}
    Wait Until Keyword Succeeds    20x    2s    get value from modbus and verify    ${regType}    ${startAddress}    ${count}    ${expected_val}

