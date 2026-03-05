*** Settings ***
Library                 JSONLibrary
Library                 RequestsLibrary
Resource                ../../fs/GlobalResources/Resource.robot
Resource                Resource.robot
Library                 ../../Libs/Custom_Requests.py

*** Variables ***
${IEC104S_Simulator_sudo}            true
${IEC104S_Simbinary}                 IEC104SlaveSimulator.tar.gz
${IEC104S_SimDockerName}             104slavesimulator:latest
${IEC104S_Simulator_ip}              ${EXT_DEV_IP}
${IEC104S_Simulator_username}        ${EXT_DEV_USERNAME}
${IEC104S_Simulator_PWD}             ${EXT_DEV_PASSWORD}
${IEC104S_Simulator_Port}            ${EXT_DEV_PORT}
${IEC104S_SimPath}                   /home/${IEC104S_simulator_username}/IEC104S_Simulator
${IEC104S_Simulator_Dir}             ${LibsDir}/IEC104Slave/Docker
${restportIEC104S}                   10000
${Base_URL}                          http://${IEC104S_Simulator_ip}:${restportIEC104S}
*** Keywords ***
start IEC104S simulator
    Open Connection And Log In    ${IEC104S_Simulator_ip}    ${IEC104S_Simulator_username}    ${IEC104S_Simulator_PWD}   ${alias_external}
    stop IEC104S simulator
    Execute command    docker run -d --network host ${IEC104S_SimDockerName}    sudo=${IEC104S_Simulator_sudo}    sudo_password=${IEC104S_Simulator_PWD}
    Wait Until Keyword Succeeds    10x    1s    Check for port in netstat    10000
stop IEC104S simulator
    Open Connection And Log In    ${IEC104S_Simulator_ip}    ${IEC104S_Simulator_username}    ${IEC104S_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps | grep ${IEC104S_SimDockerName} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    sudo=${IEC104S_Simulator_sudo}    sudo_password=${IEC104S_Simulator_PWD}
    Execute command    docker container rm ${container_id}     sudo=${IEC104S_Simulator_sudo}    sudo_password=${IEC104S_Simulator_PWD}


configure IEC104S simulator
    [arguments]    ${Slave_Sim_listen_port}
    Set suite variable      ${slave_Sim_listen_port}
    Open Connection And Log In    ${IEC104S_Simulator_ip}    ${IEC104S_Simulator_username}    ${IEC104S_Simulator_PWD}   ${alias_external}
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${config_json}=    Convert String to JSON    {"ip_addr":"0.0.0.0","port_num":${Slave_Sim_listen_port}}
    ${response}=    Post To Url     ${Base_URL}     /config    headers=${headers}    json=${config_json}       
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    # Check Simulator Status    python    20000    LISTEN

Add station and Run 104 Slave
    [arguments]    ${st_address}     ${pointtype_json}
    Open Connection And Log In    ${IEC104S_Simulator_ip}    ${IEC104S_Simulator_username}    ${IEC104S_Simulator_PWD}   ${alias_external}
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${config_json}=    Convert String to JSON    {"station adress":${st_address},"pointType":${pointtype_json}}
    ${response}=    Post To Url     ${Base_URL}     /addstation    headers=${headers}    json=${config_json}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    ${response}=    Post To Url     ${Base_URL}    /start
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    ${port}=    Convert To String    ${Slave_Sim_listen_port}
    Wait Until Keyword Succeeds    10x    1s    Check for port in netstat    ${port}


write value to IEC104S simulator
	[arguments]    ${StAddr}    ${IoA}    ${Value}
    ${response}=    Post To Url    http://${IEC104S_Simulator_ip}:${restportIEC104S}     /writedata?StationAddr=${StAddr}&IoA=${IoA}&Value=${Value}        
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
# read value from IEC104S simulator
# 	[arguments]    ${pointtype}    ${index}
#     ${response}=    Get From Url    http://${IEC104S_Simulator_ip}:${restportIEC104S}    /api/getData?type=${pointtype}&index=${index}         
# 	[return]    ${response}


# Set IEC104S ip in configuration file
#     [Arguments]    ${configfilelocation}    ${node_number}
#     ${IEC104S_ip}=    Convert to String    ${IEC104S_Simulator_ip}
#     ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${IEC104S_ip}    Type    IP    Node    DisplayName    ${node_number}
#     Should be equal    ${changed}    ${TRUE}
#     Set test variable    ${test_config_file}    ${modifiedConfiglocation}

# Check Simulator Status
#     [Arguments]    ${process_name}    ${port_number}    ${port_state}
#     Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x     ${PROCESS_RETRY_INTL}s    Check for port in netstat   ${port_number}
#     ${process}=     Execute command    netstat -antp | grep ${process_name} | grep ${port_number} | grep ${port_state}    sudo=${IEC104S_Simulator_sudo}    sudo_password=${IEC104S_Simulator_PWD}
#     Should Contain    ${process}    ${process_name}
#     Should Contain    ${process}    ${port_number}
#     Should Contain    ${process}    ${port_state}