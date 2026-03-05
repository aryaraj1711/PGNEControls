*** Settings ***
Library                 JSONLibrary
Resource                ../../GlobalResources/Resource.robot


*** Variables ***
${OPCUAClient_LibsDir}                  ${LibsDir}/OPCUA/OPCUAClient
${OPCUAClient_simulator_ip}             ${EXT_DEV_IP}
${OPCUAClient_simulator_username}       ${EXT_DEV_USERNAME}
${OPCUAClient_Simulator_PWD}            ${EXT_DEV_PASSWORD}
${OPCUAClientSimPath}                   /home/${OPCUAClient_simulator_username}/opcuaClient
${OPCUAClient_simulator}                opcuaClient
${OPCUAClient_Container}                opcuaclient
${OPCUAClient_Container_ins1}           opcuaclient_instance1
${OPCUAClient_Container_ins2}           opcuaclient_instance2
${OPCUAClient_Container_ins3}           opcuaclient_instance3
${OPCUAClient_Tag}                      V1
${OPCUAClient_docker_tar}               opcuaClient.tar.gz
${OPCUAClient_docker_tar_instance1}     opcuaClient_instance1.tar.gz
${OPCUAClient_docker_tar_instance2}     opcuaClient_instance2.tar.gz
${OPCUAClient_docker_tar_instance3}     opcuaClient_instance3.tar.gz
${OPCUAClient_Simulator_sudo}           true
${OPCUAClientClient_Simulator_Dir}      ${OPCUAClient_LibsDir}

${OPCUAClient_simulator_port}                     8090
${OPCUAClient_simulator_port_instance1}           8091
${OPCUAClient_simulator_port_instance2}           8092
${OPCUAClient_simulator_port_instance3}           8093
${OPCUAClient_Base_URL}                 http://${OPCUAClient_simulator_ip}:${OPCUAClient_simulator_port}
${OPCUAClient_Base_URL_ins1}            http://${OPCUAClient_simulator_ip}:${OPCUAClient_simulator_port_instance1}
${OPCUAClient_Base_URL_ins2}            http://${OPCUAClient_simulator_ip}:${OPCUAClient_simulator_port_instance2}
${OPCUAClient_Base_URL_ins3}            http://${OPCUAClient_simulator_ip}:${OPCUAClient_simulator_port_instance3}

*** Keywords ***
Start OPCUA Client simulator Multiple
    [Arguments]    ${uri}
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${OPCUAClient_simulator_ip}    ${OPCUAClient_simulator_username}    ${OPCUAClient_Simulator_PWD}   ${alias_external}
    Stop OPCUA Client Simulator
    ${uri_arg}=    set variable    --uri ${uri}
    ${dockerId}=    Execute command    sh -c 'docker run -d --name ${OPCUAClient_Container} --network host ${OPCUAClient_Container}:${OPCUAClient_Tag} ${uri_arg}'    sudo=${OPCUAClient_Simulator_sudo}    sudo_password=${OPCUAClient_Simulator_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    log    ${dockerId}
    should be Equal    ${dockerId}[2]    ${0}
    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAClient_simulator_port}
    ${dockerId}=    Execute command    sh -c 'docker run -d --name ${OPCUAClient_Container_ins1} --network host ${OPCUAClient_Container_ins1}:${OPCUAClient_Tag} ${uri_arg}'    sudo=${OPCUAClient_Simulator_sudo}    sudo_password=${OPCUAClient_Simulator_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    log    ${dockerId}
    should be Equal    ${dockerId}[2]    ${0}
    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAClient_simulator_port_instance1}
    ${dockerId}=    Execute command    sh -c 'docker run -d --name ${OPCUAClient_Container_ins2} --network host ${OPCUAClient_Container_ins2}:${OPCUAClient_Tag} ${uri_arg}'    sudo=${OPCUAClient_Simulator_sudo}    sudo_password=${OPCUAClient_Simulator_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    log    ${dockerId}
    should be Equal    ${dockerId}[2]    ${0}
    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${OPCUAClient_simulator_port_instance2}
    Switch connection with alias    ${curr_conn.alias}

stop OPCUA Client simulator Multiple
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${OPCUAClient_simulator_ip}    ${OPCUAClient_simulator_username}    ${OPCUAClient_Simulator_PWD}   ${alias_external}
    ${ret}=    Execute command    sh -c 'docker kill ${OPCUAClient_Container}'    sudo=${OPCUAClient_Simulator_sudo}    sudo_password=${OPCUAClient_Simulator_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    ${ret}=    Execute command    sh -c 'docker container rm ${OPCUAClient_Container}'    sudo=${OPCUAClient_Simulator_sudo}    sudo_password=${OPCUAClient_Simulator_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    ${ret}=    Execute command    sh -c 'docker kill ${OPCUAClient_Container_ins1}'    sudo=${OPCUAClient_Simulator_sudo}    sudo_password=${OPCUAClient_Simulator_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    ${ret}=    Execute command    sh -c 'docker container rm ${OPCUAClient_Container_ins1}'    sudo=${OPCUAClient_Simulator_sudo}    sudo_password=${OPCUAClient_Simulator_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    ${ret}=    Execute command    sh -c 'docker kill ${OPCUAClient_Container_ins2}'    sudo=${OPCUAClient_Simulator_sudo}    sudo_password=${OPCUAClient_Simulator_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    ${ret}=    Execute command    sh -c 'docker container rm ${OPCUAClient_Container_ins2}'    sudo=${OPCUAClient_Simulator_sudo}    sudo_password=${OPCUAClient_Simulator_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    Switch connection with alias    ${curr_conn.alias}

OPCUA Client simulator set user Multiple
    [Arguments]   ${user}   ${pass}
    ${params}=    Create Dictionary    user=${user}    password=${pass}
    ${respContent}=    post    ${OPCUAClient_Base_URL}    ${OPCUAClient_setUser_uri}    expected_RC=${200}    params=${params}
    Log    ${respContent}
    ${respContent}=    post    ${OPCUAClient_Base_URL_ins1}    ${OPCUAClient_setUser_uri}    expected_RC=${200}    params=${params}
    Log    ${respContent}
    ${respContent}=    post    ${OPCUAClient_Base_URL_ins2}    ${OPCUAClient_setUser_uri}    expected_RC=${200}    params=${params}
    Log    ${respContent}

OPCUA Client simulator Connect Multiple
    ${respContent}=    post    ${OPCUAClient_Base_URL}    ${OPCUAClient_Connect_uri}    expected_RC=${200}
    Log    ${respContent}
    ${respContent}=    post    ${OPCUAClient_Base_URL_ins1}    ${OPCUAClient_Connect_uri}    expected_RC=${200}
    Log    ${respContent}
    ${respContent}=    post    ${OPCUAClient_Base_URL_ins2}    ${OPCUAClient_Connect_uri}    expected_RC=${200}
    Log    ${respContent}

OPCUA Client simulator Disconnect Multiple
    ${respContent}=    post    ${OPCUAClient_Base_URL}    ${OPCUAClient_disconnect_uri}    expected_RC=${200}
    Log    ${respContent}
    ${respContent}=    post    ${OPCUAClient_Base_URL_ins1}    ${OPCUAClient_disconnect_uri}    expected_RC=${200}
    Log    ${respContent}
    ${respContent}=    post    ${OPCUAClient_Base_URL_ins2}    ${OPCUAClient_disconnect_uri}    expected_RC=${200}
    Log    ${respContent}

OPCUA Client simulator read Multiple
    [Arguments]    ${nodeID}    ${ns}    ${URI_SIM}
    ${config_json}=    Convert String to JSON    {"nodeID":${nodeID},"ns":"${ns}"}
    ${respContent}=    post    ${URI_SIM}    ${OPCUAClient_read_uri}    expected_RC=${200}    json_body=${config_json}
    Log    ${respContent}
    ${msg}=     Decode Bytes To String    ${respContent}    UTF-8
    Log    ${msg}        repr=True
    ${json}=    Convert String to JSON    ${msg}
    [Return]    ${json}

OPCUA Client set security mode and security policy Multiple
    [Arguments]    ${securityMode}    ${securityPolicy}
    ${params}=    Create Dictionary    securitymode=${securityMode}    securitypolicy=${securityPolicy}
    ${respContent}=    post    ${OPCUAClient_Base_URL}    ${OPCUAClient_setSecurity_uri}    expected_RC=${200}    params=${params}
    Log    ${respContent}
    ${respContent}=    post    ${OPCUAClient_Base_URL_ins1}    ${OPCUAClient_setSecurity_uri}    expected_RC=${200}    params=${params}
    Log    ${respContent}
    ${respContent}=    post    ${OPCUAClient_Base_URL_ins2}    ${OPCUAClient_setSecurity_uri}    expected_RC=${200}    params=${params}
    Log    ${respContent}
