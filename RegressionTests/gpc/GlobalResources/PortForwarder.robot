*** Settings ***
Library                 JSONLibrary
Resource                Resource.robot

*** Variables ***
${portForwarder_FilesDir}                 ${TestFilesCommonDir}/PortForwarder
${portForwarder_Simulator_sudo}           true
${portForwarder_Simulator_PWD}            ${EXT_DEV_PASSWORD}
${portForwarder_simulator_dir}            PortForwarder
${portForwarder_simulator}                portFwder
${portForwarder_simulator_ip}             ${EXT_DEV_IP}
${portForwarder_simulator_username}       ${EXT_DEV_USERNAME}
${portForwarder_image_name}               portforwarder_builder:V1
${portForwarder_SimPath}                  /home/${portForwarder_simulator_username}/PortForwarder
${portForwarder_simulator_port}           8082
${portForwarder_Base_URL}                 http://${portForwarder_simulator_ip}:${portForwarder_simulator_port}

*** Keywords ***
start portForwarder
    [Arguments]    ${FromPort}    ${toIP}   ${ToPort}    ${protocol}
    stop portForwarder
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${portForwarder_simulator_ip}    ${portForwarder_simulator_username}    ${portForwarder_Simulator_PWD}   ${alias_external}
    Execute command    docker run -d --rm --name ${portForwarder_simulator} -p ${portForwarder_simulator_port}:${portForwarder_simulator_port} -p ${FromPort}:${FromPort} ${portForwarder_image_name} 0.0.0.0 ${FromPort} ${toIP} ${ToPort} ${protocol}    sudo=${portForwarder_Simulator_sudo}    sudo_password=${portForwarder_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${portForwarder_simulator_port}    LISTEN    ${portForwarder_simulator}   

start portForwarder without protocol
    [Arguments]    ${FromPort}    ${toIP}   ${ToPort}   ${network_mode}=docker
    stop portForwarder    
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${portForwarder_simulator_ip}    ${portForwarder_simulator_username}    ${portForwarder_Simulator_PWD}   ${alias_external}
    IF  '${network_mode}' == 'docker'
        Execute command    docker run -d --rm --name ${portForwarder_simulator} -p ${portForwarder_simulator_port}:${portForwarder_simulator_port} -p ${FromPort}:${FromPort} ${portForwarder_image_name} 0.0.0.0 ${FromPort} ${toIP} ${ToPort}    sudo=${portForwarder_Simulator_sudo}    sudo_password=${portForwarder_Simulator_PWD}  
    ELSE IF  '${network_mode}' == 'host'
        Execute command    docker run -d --rm --name ${portForwarder_simulator} --network host ${portForwarder_image_name} 0.0.0.0 ${FromPort} ${toIP} ${ToPort}    sudo=${portForwarder_Simulator_sudo}    sudo_password=${portForwarder_Simulator_PWD}
    END
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${portForwarder_simulator_port}    LISTEN    ${portForwarder_simulator}   

setup portForwarder
    Pull and tag docker image from repo  ${portForwarder_image_name}

stop portForwarder
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${portForwarder_simulator_ip}    ${portForwarder_simulator_username}    ${portForwarder_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a | grep ${portForwarder_simulator} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    sudo=${portForwarder_Simulator_sudo}    sudo_password=${portForwarder_Simulator_PWD}
    Execute command    docker container rm -f ${container_id}     sudo=${portForwarder_Simulator_sudo}    sudo_password=${portForwarder_Simulator_PWD}

portForwarder Start watching
    ${params}=    Create Dictionary    function=start
    ${respContent}=    Resource.post    ${portForwarder_Base_URL}    /api/startstopwatch    expected_RC=${200}    params=${params}
    Log    ${respContent}

portForwarder Stop watching
    ${params}=    Create Dictionary    function=stop
    ${respContent}=    Resource.post    ${portForwarder_Base_URL}    /api/startstopwatch    expected_RC=${200}    params=${params}
    Log    ${respContent}

portForwarder clear watch data
    ${respContent}=    Resource.post    ${portForwarder_Base_URL}    /api/clearwatchdata    expected_RC=${200}
    Log    ${respContent}

pause portForwarder
    ${params}=    Create Dictionary    function=pause
    ${respContent}=    Resource.post    ${portForwarder_Base_URL}    /api/pauseresume    expected_RC=${200}    params=${params}
    Log    ${respContent}

resume portForwarder
    ${params}=    Create Dictionary    function=resume
    ${respContent}=    Resource.post    ${portForwarder_Base_URL}    /api/pauseresume    expected_RC=${200}    params=${params}
    Log    ${respContent}

portForwarder register address to watch
    [Arguments]    ${command}    ${register}
    ${config_json}=    Convert String to JSON    {"command":${command},"register":${register}}
    ${respContent}=    Resource.post    ${portForwarder_Base_URL}    /api/watchlist    expected_RC=${200}    json_body=${config_json}
    Log    ${respContent}

portForwarder get watchlist
    ${respContent}=    Resource.get    ${portForwarder_Base_URL}    /api/watchlist    expected_RC=${200}
    Log    ${respContent}
    [Return]    ${respContent}

portForwarder register address to watch and pause
    [Arguments]    ${command}    ${register}
    ${config_json}=    Convert String to JSON    {"command":${command},"register":${register},"pause":1}
    ${respContent}=    Resource.post    ${portForwarder_Base_URL}    /api/watchandpause    expected_RC=${200}    json_body=${config_json}
    Log    ${respContent}
