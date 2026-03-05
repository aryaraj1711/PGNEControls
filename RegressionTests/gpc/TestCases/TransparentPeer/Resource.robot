*** Settings ***
Resource                ../../GlobalResources/Resource.robot

*** Variables ***
${TP_File_DIR}                   ${TestFilesCommonDir}/Transparent_peer
${TP_SCTConf_DIR}                ${TP_File_DIR}/sct_configuration
${TP_conf}                       ${TP_SCTConf_DIR}/transparent_peer.xml
${transparent_sudo}              true


*** Keywords ***
Set ip in Transparent Peer
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${EXT_DEV_IP}    Type    IP    OUTPUT    DisplayName    OUTPUT_2
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

Set ip in Multiple Transparent Peer
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${DEV_IP}    Type    IP    OUTPUT    DisplayName    OUTPUT_2
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${EXT_DEV_IP}    Type    IP    OUTPUT    DisplayName    OUTPUT_4
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

Set timeout in transparent peer input
    [Arguments]      ${configfilelocation}       ${Frag_timeout}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    SELTOUT    ${Frag_timeout}    Type    SELTOUT    INPUT    DisplayName    INPUT_1
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

Set timeout in transparent peer output 
    [Arguments]      ${configfilelocation}       ${Frag_timeout}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    SELTOUT    ${Frag_timeout}    Type    SELTOUT    INPUT    DisplayName    INPUT_1
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}  

Transfer and Start TP SIM
    [Arguments]    ${send_file}
    ${curr_conn}=    Get Connection 
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    Put File      ${LibsDir}/transparent_peer/python_client_server.py   /home/${EXT_DEV_USERNAME}/TP/
    Put File      ${LibsDir}/transparent_peer/${send_file}  /home/${EXT_DEV_USERNAME}/TP/
    ${ret}=    Execute Command     sh -c 'cd /home/${EXT_DEV_USERNAME}/TP/ && python3 python_client_server.py ${send_file} ${DEV_IP} 3000 8810'   return_stdout=${false}    return_rc=${true}
    Log to Console   ${ret}
    Should be equal    ${ret}    ${0}

stop Transparent docker
    [Arguments]                    ${docker_imagename}
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    ${stdout}=         Execute command    docker ps -a | grep ${docker_imagename} | awk '{print $1}'    return_stdout=true
    Log To Console     ${stdout}
    @{transparent_container_IDs}    Split String    ${stdout}    separator=\n    max_split=-1
    Log to Console            ${transparent_container_IDs}          
    FOR    ${transparent_container_id}    IN    @{transparent_container_IDs}
        Execute command           docker kill ${transparent_container_id}    sudo=${transparent_sudo}    sudo_password=${EXT_DEV_PASSWORD}
        Execute command           docker container rm ${transparent_container_id}     sudo=${transparent_sudo}    sudo_password=${EXT_DEV_PASSWORD}             
    END

Verify Successs Logs
    [Arguments]     ${dockercontainername}
    ${dockerlog}=     Execute Command    docker logs ${dockercontainername}    return_stdout=${true}
    Log Many    ${dockerlog}
    Should not be empty    ${dockerlog}
    Should Contain    "${dockerlog}"    Verification successful: Sent and received data match.
    
Transfer and Load Data SIM
    [Arguments]    ${transparent_dockerfilename}
    ${curr_conn}=    Get Connection 
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    Put File    ${LibsDir}/transparent_peer/${transparent_dockerfilename}    /home/${EXT_DEV_USERNAME}/TP/ 
    ${dockereturn}=    Execute command    sh -c 'docker load < /home/${EXT_DEV_USERNAME}/TP/${transparent_dockerfilename}'    return_stdout=${false}    return_rc=${true}
    Log To Console         ${dockereturn}

Initiate the Client Server Simulator
    [Arguments]    ${docker_imagename}    ${dockercontainername}    ${data}    ${inport}    ${outport}
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    stop Transparent docker     ${docker_imagename}
    ${dockererror}=    Execute command    docker run -it --name ${dockercontainername} -d -p ${outport}:${outport} -e inport=${inport} -e outport=${outport} -e data=${data} -e ip=${DEV_IP} ${docker_imagename}    return_stdout=${true}    return_rc=${true}    return_stderr=${true}    sudo=${transparent_sudo}    sudo_password=${EXT_DEV_PASSWORD}          
    Log To Console         ${dockererror}

Setting idle timeout
    [Arguments]      ${configfilelocation}       ${Idle_timeout}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config Without Attr    ${configfilelocation}    IDLETOUT    ${Idle_timeout}    Type    IDLETOUT    PRM    Channel    Type    Peer
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}  
    
Checking idle timeout for transparent peer
    [Arguments]      ${configfilelocation}       ${Idle_timeout}   ${send_file}
    ${curr_conn}=    Get Connection 
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    Put File      ${LibsDir}/transparent_peer/python_server_client_idletime.py   /home/${EXT_DEV_USERNAME}/TP/
    Put File      ${LibsDir}/transparent_peer/${send_file}  /home/${EXT_DEV_USERNAME}/TP/
    ${return1}=      Execute Command    sh -c 'cd /home/${EXT_DEV_USERNAME}/TP/ && python3 python_server_client_idletime.py ${send_file} ${DEV_IP} 3000 8810 True'  return_stdout=${true}   return_rc=${false}
    Log To Console    ${return1}
    Should be equal    ${Idle_timeout}    ${return1}

Remove Transparent Peer Resources
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    Execute command    rm -r /home/${EXT_DEV_USERNAME}/TP/    sudo=${transparent_sudo}    sudo_password=${EXT_DEV_PASSWORD}