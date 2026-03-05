*** Settings ***
Library                 JSONLibrary
Library                 RequestsLibrary
Library                 ../../Libs/Custom_Requests.py
Resource                Resource.robot

*** Variables ***
${openAdrVtn_Simulator_sudo}           true
${openAdrVtn_sim_name}                 openAdr-Vtn-docker
${openAdrVtn_docker_name}              openadrvtn
${openAdrVtn_docker_tag}               V1
${openAdrVtn_Simulator_PWD}            ${EXT_DEV_PASSWORD}
${openAdrVtn_simulator_ip}             ${EXT_DEV_IP}
${openAdrVtn_simulator_username}       ${EXT_DEV_USERNAME}
${openAdrVtn_simulator_SSHport}        ${EXT_DEV_PORT}
${openAdrVtnSimPath}                   /home/${openAdrVtn_simulator_username}/openAdrVtnServerSimulator

${openAdrVtn_simulato_rest_port}       5522
${openAdrVtn_Base_URL}                 http://${openAdrVtn_simulator_ip}:${openAdrVtn_simulato_rest_port} 

${openAdrVtn_config_uri}                /config

${HoldingRegister}                   ${3}


*** Keywords ***

start openAdrVtn simulator
    [Arguments]    ${openAdrVtn_port}=8080   ${Tlsmode}=False
    stop openAdrVtn simulator
    Open Connection And Log In    ${openAdrVtn_simulator_ip}    ${openAdrVtn_simulator_username}    ${openAdrVtn_Simulator_PWD}   ${alias_external}
    Execute command    docker run -d --rm --name ${openAdrVTN_sim_name} -p ${openAdrVtn_port}:${openAdrVtn_port} -p ${openAdrVtn_simulato_rest_port}:${openAdrVtn_simulato_rest_port} ${openAdrVtn_docker_name}:${openAdrVtn_docker_tag}    sudo=${openAdrVtn_Simulator_sudo}    sudo_password=${openAdrVtn_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${openAdrVtn_simulato_rest_port}    LISTEN    ${openAdrVtn_sim_name}
    config openAdrVtn simulator    ${openAdrVtn_port}   ${Tlsmode}

stop openAdrVtn simulator
    Open Connection And Log In    ${openAdrVtn_simulator_ip}    ${openAdrVtn_simulator_username}    ${openAdrVtn_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a | grep ${openAdrVtn_docker_name}:${openAdrVtn_docker_tag} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    sudo=${openAdrVtn_Simulator_sudo}    sudo_password=${openAdrVtn_Simulator_PWD}
    Execute command    docker container rm ${container_id}     sudo=${openAdrVtn_Simulator_sudo}    sudo_password=${openAdrVtn_Simulator_PWD}

config openAdrVtn simulator
    [Arguments]    ${openAdrVtnPort}=8080    ${Tlsmode}=False
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${config_json}=    Catenate
    ...                {
    ...                    "portNumber":${openAdrVtnPort},
    ...                    "enableTLS": "${Tlsmode}"
    ...                } 

    ${config_json}=    Convert String to JSON     ${config_json}
    ${response}=       Post To Url    ${openAdrVtn_Base_URL}    ${openAdrVtn_config_uri}   json=${config_json}    headers=${headers} 
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}