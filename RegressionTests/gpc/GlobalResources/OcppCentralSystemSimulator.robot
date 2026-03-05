*** Settings ***
Library                 JSONLibrary
Library                 RequestsLibrary
Resource                Resource.robot
Library                 ../../Libs/Custom_Requests.py


*** Variables ***
${ocppFilesDir}                     ${TestFilesCommonDir}/OcppMaster
${ocpp_cs_Simulator_sudo}           true
${ocpp_cs_Simulator_PWD}            ${EXT_DEV_PASSWORD}
${ocpp_cs_simulator_dir}            ${LibsDir}/OcppCentralSystemSimulator
${ocpp_cs_simulator_binary}         centralsystemdocker.tar.gz
${ocpp_cs_simulator_docker_image}   centralsystemdocker:V1
${ocpp_cs_simulator_name}           central_system_sim
${ocpp_cs_simulator_ip}             ${EXT_DEV_IP}
${ocpp_cs_simulator_username}       ${EXT_DEV_USERNAME}
${ocppCsSimPath}                    /home/${ocpp_cs_simulator_username}/OcppCentralSystemSimulator
${ocpp_cs_simulator_rest_port}      8832

*** Keywords *** 
start ocpp Central System simulator
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${ocpp_cs_simulator_ip}    ${ocpp_cs_simulator_username}    ${ocpp_cs_Simulator_PWD}   ${alias_external}
    Execute command    docker run -d --name ${ocpp_cs_simulator_name} -p ${ocpp_cs_simulator_rest_port}:${ocpp_cs_simulator_rest_port} -p 8887:8887 ${ocpp_cs_simulator_docker_image}    sudo=${ocpp_cs_Simulator_sudo}    sudo_password=${ocpp_cs_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker   ${ocpp_cs_simulator_rest_port}     LISTEN     ${ocpp_cs_simulator_name}     TCP6

stop ocpp Central System simulator
    Open Connection And Log In    ${ocpp_cs_simulator_ip}    ${ocpp_cs_simulator_username}    ${ocpp_cs_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a | grep ${ocpp_cs_simulator_name} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    udo=${ocpp_cs_Simulator_sudo}    sudo_password=${ocpp_cs_Simulator_PWD}
    Execute command    docker container rm ${container_id}     sudo=${ocpp_cs_Simulator_sudo}    sudo_password=${ocpp_cs_Simulator_PWD}


Configure Ocpp Central System simulator 
    [Arguments]    ${ListentingPort}       ${TlsMode}=0    ${Basicauth}=0    ${Usrname}=user    ${Pass}=password  
    &{headers}=        Create Dictionary    Content-Type=application/json
    ${config_json}=    Catenate
    ...                {
    ...                    "port":"${ListentingPort}",
    ...                    "TlsMode":"${TlsMode}",
    ...                    "Basicauth":"${Basicauth}",
    ...                    "Username":"${Usrname}",
    ...                    "Password":"${Pass}"
    ...                } 

    ${config_json}=    Convert String to JSON     ${config_json}
    ${response}=       Post To Url    http://${ocpp_cs_simulator_ip}:${ocpp_cs_simulator_rest_port}   /config    json=${config_json}    headers=${headers} 
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    ${response}=       Post To Url    http://${ocpp_cs_simulator_ip}:${ocpp_cs_simulator_rest_port}   /connect  
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    [return]  ${response}


get logs from ocpp Central System simulator
    Open Connection And Log In    ${ocpp_cs_simulator_ip}    ${ocpp_cs_simulator_username}    ${ocpp_cs_Simulator_PWD}   ${alias_external}
    ${logs}=    Execute command    docker logs ${ocpp_cs_simulator_name}   sudo=${ocpp_cs_Simulator_sudo}    sudo_password=${ocpp_cs_Simulator_PWD}    return_stdout=True
    [Return]    ${logs}
