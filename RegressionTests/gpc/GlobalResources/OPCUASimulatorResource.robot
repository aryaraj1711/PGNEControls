*** Settings ***
Library                 JSONLibrary
Library                 RequestsLibrary
Resource                Resource.robot
Library                 ../../Libs/Custom_Requests.py

*** Variables ***
${OPCUA_LibsDir}                  ${LibsDir}/OPCUA
${OPCUA_simulator_ip}             ${EXT_DEV_IP}
${OPCUA_simulator_username}       ${EXT_DEV_USERNAME}
${OPCUA_Simulator_PWD}            ${EXT_DEV_PASSWORD}
${OPCUASimPath}                   /home/${OPCUA_simulator_username}/opcuaServer
${OPCUA_simulator}                opcua-server-docker:V1
${OPCUA_simulator_name}           opcua-server-docker
${OPCUA_Simulator_sudo}           true
${OPCUA_Simulator_Dir}            ${OPCUA_LibsDir}/OPCUAServer/opcuaServer
${OPCUA_Certificate_Dir}          ${OPCUA_LibsDir}/OPCUAServer/Certs/opcuaServer/

${OPCUA_simulator_rest_port}           8088
${OPCUA_Base_URL}                 http://${OPCUA_simulator_ip}:${OPCUA_simulator_rest_port}
${OPCUA_read_uri}                 /getValue
${OPCUA_write_uri}                /changeValue
${OPCUA_params_uri}               /getConnectionParams
${OPCUA_historiseNode_uri}        /historiseNode
${OPCUA_simulator_server_port}              4840
${OPCUA_server_epurl}             /freeopcua/server/

*** Keywords ***
stop OPCUA simulator
    Open Connection And Log In    ${OPCUA_simulator_ip}    ${OPCUA_simulator_username}    ${OPCUA_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a --filter "name=^${OPCUA_simulator_name}$" --format "{{.ID}}"    return_stdout=true
    Execute command    docker kill ${container_id}    sudo=${OPCUA_Simulator_sudo}    sudo_password=${OPCUA_Simulator_PWD}
    Execute command    docker container rm -f ${container_id}     sudo=${OPCUA_Simulator_sudo}    sudo_password=${OPCUA_Simulator_PWD}

start OPCUA simulator
    stop OPCUA simulator
    Open Connection And Log In    ${OPCUA_simulator_ip}    ${OPCUA_simulator_username}    ${OPCUA_Simulator_PWD}   ${alias_external}
    Execute command    docker run -d --rm --name ${OPCUA_simulator_name} -p ${OPCUA_simulator_rest_port}:${OPCUA_simulator_rest_port} -p ${OPCUA_simulator_server_port}:${OPCUA_simulator_server_port} ${OPCUA_simulator} --rest_port ${OPCUA_simulator_rest_port} --server_port ${OPCUA_simulator_server_port}    sudo=${OPCUA_Simulator_sudo}    sudo_password=${OPCUA_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${OPCUA_simulator_rest_port}    LISTEN    ${OPCUA_simulator_name}

start OPCUA simulator with custom cert
    stop OPCUA simulator
    Open Connection And Log In    ${OPCUA_simulator_ip}    ${OPCUA_simulator_username}    ${OPCUA_Simulator_PWD}   ${alias_external}
    Execute command    rm -rf ${OPCUASimPath}/certs
    Execute command    mkdir -p ${OPCUASimPath}/certs
    PutFile   ${TestFilesCommonDir}/OPCUAServer/certs/server1_cert.der    ${OPCUASimPath}/certs/server1_cert.der
    PutFile   ${TestFilesCommonDir}/OPCUAServer/certs/server1_key.der    ${OPCUASimPath}/certs/server1_key.der
    Execute command    docker run -d --rm --name ${OPCUA_simulator_name} -v ${OPCUASimPath}/certs:/home -p ${OPCUA_simulator_rest_port}:${OPCUA_simulator_rest_port} -p ${OPCUA_simulator_server_port}:${OPCUA_simulator_server_port} ${OPCUA_simulator} --customcert    sudo=${OPCUA_Simulator_sudo}    sudo_password=${OPCUA_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${OPCUA_simulator_rest_port}    LISTEN    ${OPCUA_simulator_name}
    

start OPCUA simulator with custom nodeset
    [Arguments]    ${nodeset_file}
    stop OPCUA simulator
    Open Connection And Log In    ${OPCUA_simulator_ip}    ${OPCUA_simulator_username}    ${OPCUA_Simulator_PWD}   ${alias_external}
    Execute command    rm -rf ${OPCUASimPath}/nodeset
    Execute command    mkdir -p ${OPCUASimPath}/nodeset
    PutFile    ${nodeset_file}    ${OPCUASimPath}/nodeset/demo-model.xml
    Execute command    docker run -d --rm --name ${OPCUA_simulator_name} -v ${OPCUASimPath}/nodeset:/home -p ${OPCUA_simulator_rest_port}:${OPCUA_simulator_rest_port} -p ${OPCUA_simulator_server_port}:${OPCUA_simulator_server_port} ${OPCUA_simulator} --customnodeset    sudo=${OPCUA_Simulator_sudo}    sudo_password=${OPCUA_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${OPCUA_simulator_rest_port}    LISTEN    ${OPCUA_simulator_name}
    
start OPCUA simulator without certificate
    stop OPCUA simulator
    Open Connection And Log In    ${OPCUA_simulator_ip}    ${OPCUA_simulator_username}    ${OPCUA_Simulator_PWD}   ${alias_external}
    Execute command    docker run -d --rm --name ${OPCUA_simulator_name} -p ${OPCUA_simulator_rest_port}:${OPCUA_simulator_rest_port} -p ${OPCUA_simulator_server_port}:${OPCUA_simulator_server_port} ${OPCUA_simulator} --nocert    sudo=${OPCUA_Simulator_sudo}    sudo_password=${OPCUA_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${OPCUA_simulator_rest_port}    LISTEN    ${OPCUA_simulator_name}

Read value from OPCUA simulator
    [Arguments]    ${name_space}    ${nodeId}
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${param_json}=    Convert String to JSON    { "ns": ${name_space}, "id": ${nodeId}}
    ${response}=    Get From Url    ${OPCUA_Base_URL}    ${OPCUA_read_uri}    headers=${headers}    params=${param_json}            
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    ${value}=     Convert String to JSON    ${response.content}
    ${value}=    Get from Dictionary    ${value}    value
    [Return]    ${value}

Write value to OPCUA simulator
    [Arguments]    ${name_space}    ${nodeId}    ${val}
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${param_json}=    Convert String to JSON    { "ns": ${name_space}, "id": ${nodeId}, "value": ${val}}
    ${response}=    Post To Url    ${OPCUA_Base_URL}    ${OPCUA_write_uri}    headers=${headers}    params=${param_json}                
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    ${value}=     Convert String to JSON    ${response.content}
    ${status}=    Get from Dictionary    ${value}    status
    Should be Equal    ${0}    ${status}

Read communication parameters from OPCUA simulator
    [Arguments]       ${connected_devip}
    &{headers}=       Create Dictionary      Content-Type=application/json
    ${param_json}=    Convert String to JSON     { "ip": "${connected_devip}"}
    ${response}=      Get From Url    ${OPCUA_Base_URL}    ${OPCUA_params_uri}    headers=${headers}     params=${param_json}        
    Log     ${response.status_code}
    Log     ${response.content}
    Should Be Equal As Numbers      ${response.status_code}      ${200}
    ${value}=     Convert String to JSON     ${response.content}
    [Return]     ${value}

Historise Node in OPCUA simulator
    [Arguments]    ${name_space}    ${nodeId}
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${param_json}=    Convert String to JSON    { "ns": ${name_space}, "id": ${nodeId}}
    ${response}=    Post To Url    ${OPCUA_Base_URL}    ${OPCUA_historiseNode_uri}    headers=${headers}    params=${param_json}            
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    ${status}=     Convert String to JSON    ${response.content}
    ${status}=    Get from Dictionary    ${status}    status
    Should be Equal    ${0}    ${status}
