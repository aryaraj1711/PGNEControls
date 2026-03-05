*** Settings ***
Library                 JSONLibrary
Library                 RequestsLibrary
Resource                ../../fs/GlobalResources/Resource.robot
Resource                Resource.robot
Library                 ../../Libs/Custom_Requests.py

*** Variables ***
${MODBUS_M_FilesDir}                  ${TestFilesCommonDir}/ModbusTCPSlave
${MODBUS_M_Simulator_sudo}            true
${MODBUS_M_Simbinary}                 modbusclientsim.tar.gz
${MODBUS_M_Simulator_ip}              ${EXT_DEV_IP}
${MODBUS_M_Simulator_username}        ${EXT_DEV_USERNAME}
${MODBUS_M_Simulator_PWD}             ${EXT_DEV_PASSWORD}
${MODBUS_M_Simulator_Port}            ${EXT_DEV_PORT}
${MODBUS_M_SimPath}                   /home/${MODBUS_M_simulator_username}/modbusClientSimulator
${MODBUS_M_Simulator_Dir}             ${LibsDir}/ModBusClient
${resport}                            8888
${MODBUS_M_SIM_name}                  modbusclientsim:V1


*** Keywords ***
stop ModBusMaster simulator
    Open Connection And Log In    ${MODBUS_M_Simulator_ip}    ${MODBUS_M_Simulator_username}    ${MODBUS_M_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a | grep ${MODBUS_M_SIM_name} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    sudo=${MODBUS_M_Simulator_sudo}    sudo_password=${MODBUS_M_Simulator_PWD}
    Execute command    docker container rm ${container_id}     sudo=${MODBUS_M_Simulator_sudo}    sudo_password=${MODBUS_M_Simulator_PWD}

start ModBusMaster simulator
    stop ModBusMaster simulator
    Open Connection And Log In    ${MODBUS_M_Simulator_ip}    ${MODBUS_M_Simulator_username}    ${MODBUS_M_Simulator_PWD}   ${alias_external}
    Execute command    docker run -d --name modbus_master_sim -p ${resport}:${resport} modbusclientsim:V1    sudo=${MODBUS_M_Simulator_sudo}    sudo_password=${MODBUS_M_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Check for port in netstat    ${resport} 

ModBusMaster connect
    [Arguments]    ${host_ip}     ${modbusmasterport}   ${deviceaddr} 
    &{headers}=        Create Dictionary    Content-Type=application/json    
    ${config_json}=    Convert String to JSON    {"host":"${host_ip}","port":${modbusmasterport},"deviceaddr":${deviceaddr}}
    ${response}=       Post To Url    http://${MODBUS_M_Simulator_ip}:${resport}   /connect    json=${config_json}    headers=${headers}
    [return]  ${response}  

ModBusMaster diconnect
    ${response}=       Post To Url    http://${MODBUS_M_Simulator_ip}:${resport}   /disconnect   
    [return]  ${response}


ModBusMaster read value from holding register 
    [Arguments]    ${address}     ${type}   ${deviceaddr}
    &{headers}=        Create Dictionary    Content-Type=application/json    
    ${config_json}=    Convert String to JSON    {"address" : ${address},"type" : "${type}","deviceaddr": ${deviceaddr}}
    ${response}=       Get From Url    http://${MODBUS_M_Simulator_ip}:${resport}   /read_holding_registers     json=${config_json}    headers=${headers}
    [return]  ${response.content}


ModBusMaster write value to holding register 
    [Arguments]    ${address}     ${type}   ${value}  ${deviceaddr}
    &{headers}=        Create Dictionary    Content-Type=application/json    
    ${config_json}=    Convert String to JSON    {"address" : ${address},"type" : "${type}","deviceaddr": ${deviceaddr},"value":${value}}
    ${response}=       Get From Url    http://${MODBUS_M_Simulator_ip}:${resport}   /write_holding_registers      json=${config_json}     headers=${headers}


ModBusMaster read value from Input register 
    [Arguments]    ${address}     ${type}   ${deviceaddr}
    &{headers}=        Create Dictionary    Content-Type=application/json    
    ${config_json}=    Convert String to JSON    {"address" : ${address},"type" : "${type}","deviceaddr": ${deviceaddr}}
    ${response}=       Get From Url    http://${MODBUS_M_Simulator_ip}:${resport}   /read_input_registers     json=${config_json}    headers=${headers}
    [return]  ${response.content}

ModBusMaster read value from DiscreteCoil register 
    [Arguments]    ${address}    ${type}    ${deviceaddr}
    &{headers}=        Create Dictionary    Content-Type=application/json    
    ${config_json}=    Convert String to JSON    {"deviceaddr":${deviceaddr},"address":${address},"type":"${type}"}
    ${response}=       Get From Url    http://${MODBUS_M_Simulator_ip}:${resport}   /read_DiscreteCoil_registers     json=${config_json}    headers=${headers}
    [return]  ${response.content}

ModBusMaster read value from ReadCoil register 
    [Arguments]    ${address}     ${type}   ${deviceaddr}
    &{headers}=        Create Dictionary    Content-Type=application/json    
    ${config_json}=    Convert String to JSON    {"address" : ${address},"type" : "${type}","deviceaddr": ${deviceaddr}}
    ${response}=       Get From Url    http://${MODBUS_M_Simulator_ip}:${resport}   /read_coil     json=${config_json}    headers=${headers}
    [return]  ${response.content}

ModBusMaster write single coil to Force Coil register
    [Arguments]    ${address}    ${value}    ${deviceaddr}
    &{headers}=        Create Dictionary    Content-Type=application/json    
    ${config_json}=    Convert String to JSON    {"address" : ${address},"type" : "single","deviceaddr": ${deviceaddr},"value":${value}}
    ${response}=       Get From Url    http://${MODBUS_M_Simulator_ip}:${resport}   /write_coil      json=${config_json}     headers=${headers}

ModBusMaster write multiple coil to Force Coil register
    [Arguments]    ${address}    ${value}    ${deviceaddr}
    &{headers}=        Create Dictionary    Content-Type=application/json    
    ${value_json}=    Evaluate    json.dumps(${value})    modules=json
    ${config_json}=    Convert String to JSON    {"address" : ${address},"type" : "doublebit","deviceaddr": ${deviceaddr},"value":${value_json}}
    ${response}=       Post To Url    http://${MODBUS_M_Simulator_ip}:${resport}   /write_coil      json=${config_json}     headers=${headers}