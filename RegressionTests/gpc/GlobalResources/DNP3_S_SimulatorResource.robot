*** Settings ***
Library                 JSONLibrary
Library                 RequestsLibrary
Resource                ../../fs/GlobalResources/Resource.robot
Resource                Resource.robot
Library                 ../../Libs/Custom_Requests.py


*** Variables ***
${DNP3FilesDir}                   ${TestFilesCommonDir}/DNP3
${DNP3_Simulator_sudo}            true
${DNP3_SimImageName}              dnp3-slave-docker:V1
${DNP3_SimDockerName}             dnp3-slave-docker
${DNP3_Simulator_ip}              ${EXT_DEV_IP}
${DNP3_Simulator_username}        ${EXT_DEV_USERNAME}
${DNP3_Simulator_PWD}             ${EXT_DEV_PASSWORD}
${DNP3_Simulator_Port}            ${EXT_DEV_PORT}
${DNP3_SimPath}                   /home/${DNP3_simulator_username}/DNP3_Simulator
${DNP3_Simulator_Dir}             ${LibsDir}/DNP3/Outstation/docker
${restportdnp3}                   8899
${dnp3listenport}                 20000

*** Keywords ***    
start DNP3 simulator
    stop DNP3S simulator
    Open Connection And Log In    ${DNP3_Simulator_ip}    ${DNP3_Simulator_username}    ${DNP3_Simulator_PWD}   ${alias_external}
    Execute command    docker run -d --rm --name ${DNP3_SimDockerName} -p ${restportdnp3}:${restportdnp3} -p ${dnp3listenport}:${dnp3listenport} ${DNP3_SimImageName} ${restportdnp3}    sudo=${DNP3_Simulator_sudo}    sudo_password=${DNP3_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${restportdnp3}    LISTEN    ${DNP3_SimDockerName}

stop DNP3S simulator
    Open Connection And Log In    ${DNP3_Simulator_ip}    ${DNP3_Simulator_username}    ${DNP3_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a | grep ${DNP3_SimDockerName} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    sudo=${DNP3_Simulator_sudo}    sudo_password=${DNP3_Simulator_PWD}
    Execute command    docker container rm -f ${container_id}     sudo=${DNP3_Simulator_sudo}    sudo_password=${DNP3_Simulator_PWD}

configure DNP3 simulator
    [arguments]    ${pointtype}    ${num}
    Open Connection And Log In    ${DNP3_Simulator_ip}    ${DNP3_Simulator_username}    ${DNP3_Simulator_PWD}   ${alias_external}
    ${response}=    Post To Url    http://${DNP3_Simulator_ip}:${restportdnp3}    /api/setup?Ipadd=0.0.0.0&Portnum=${dnp3listenport}&Source=4&Destination=1&pointType=${pointtype}&num=${num}        
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${dnp3listenport}    LISTEN    ${DNP3_SimDockerName}

write value to DNP3 simulator
	[arguments]    ${pointtype}    ${value}    ${index}
    ${response}=    Post To Url    http://${DNP3_Simulator_ip}:${restportdnp3}    /api/commands?startaddress=${index}&value=${value}&objType=${pointtype}        

read value from DNP3 simulator
	[arguments]    ${pointtype}    ${index}
    ${response}=    Get From Url    http://${DNP3_Simulator_ip}:${restportdnp3}    /api/getData?type=${pointtype}&index=${index}         
	[return]    ${response}

read selectedReg from DNP3 simulator
    ${response}=    Get From Url    http://${DNP3_Simulator_ip}:${restportdnp3}    /api/getselectreg
	[return]    ${response.content}

Set dnp3 ip in configuration file
    [Arguments]    ${configfilelocation}    ${node_number}
    ${dnp3_ip}=    Convert to String    ${DNP3_Simulator_ip}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${dnp3_ip}    Type    IP    Node    DisplayName    ${node_number}
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

# Check Simulator Status
#     [Arguments]    ${process_name}    ${port_number}    ${port_state}
#     Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x     ${PROCESS_RETRY_INTL}s    Check for port in netstat   ${port_number}
#     ${process}=     Execute command    netstat -antp | grep ${process_name} | grep ${port_number} | grep ${port_state}    sudo=${DNP3_Simulator_sudo}    sudo_password=${DNP3_Simulator_PWD}
#     Should Contain    ${process}    ${process_name}
#     Should Contain    ${process}    ${port_number}
#     Should Contain    ${process}    ${port_state}
