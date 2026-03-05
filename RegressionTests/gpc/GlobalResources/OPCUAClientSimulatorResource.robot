*** Settings ***
Library                 JSONLibrary
Resource                Resource.robot


*** Variables ***
${OPCUAClient_LibsDir}                  ${LibsDir}/OPCUA/OPCUAClient
${OPCUAClient_simulator_ip}             ${EXT_DEV_IP}
${OPCUAClient_simulator_username}       ${EXT_DEV_USERNAME}
${OPCUAClient_Simulator_PWD}            ${EXT_DEV_PASSWORD}
${OPCUAClient_simulator_name}           opcua-client-docker
${OPCUAClient_image_name}               opcua-client-docker:V1
${OPCUAClient_Simulator_sudo}           true

${OPCUAClient_simulator_port}           8090
${OPCUAClient_Base_URL}                 http://${OPCUAClient_simulator_ip}:${OPCUAClient_simulator_port}
${OPCUAClient_read_uri}                 /read
${OPCUAClient_write_uri}                /write
${OPCUAClient_params_uri}               /getConnectionParams
${OPCUAClient_historiseNode_uri}        /historiseNode
${OPCUAClient_setUser_uri}              /setuser
${OPCUAClient_Connect_uri}              /connect
${OPCUAClient_disconnect_uri}           /disconnect
${OPCUAClient_setSecurity_uri}          /setsecurity
${OPCUAClient_subscribe_uri}            /subscribe
${OPCUAClient_subval_uri}               /subvals
${OPCUAClient_con_status_uri}           /connection_status

*** Keywords ***
Start OPCUA Client simulator
    [Arguments]    ${uri}
    stop OPCUA Client simulator
    Open Connection And Log In    ${OPCUAClient_simulator_ip}    ${OPCUAClient_simulator_username}    ${OPCUAClient_Simulator_PWD}   ${alias_external}
    Execute command    docker run -d --rm --name ${OPCUAClient_simulator_name} -p ${OPCUAClient_simulator_port}:${OPCUAClient_simulator_port} ${OPCUAClient_image_name} --uri ${uri}    sudo=${OPCUAClient_Simulator_sudo}    sudo_password=${OPCUAClient_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${OPCUAClient_simulator_port}    LISTEN    ${OPCUAClient_simulator_name}

stop OPCUA Client simulator
    Open Connection And Log In    ${OPCUAClient_simulator_ip}    ${OPCUAClient_simulator_username}    ${OPCUAClient_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a | grep ${OPCUAClient_simulator_name} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    sudo=${OPCUAClient_Simulator_sudo}    sudo_password=${OPCUAClient_Simulator_PWD}
    Execute command    docker container rm -f ${container_id}     sudo=${OPCUAClient_Simulator_sudo}    sudo_password=${OPCUAClient_Simulator_PWD}

get OPCUA Client simulator logs
    Open Connection And Log In    ${OPCUAClient_simulator_ip}    ${OPCUAClient_simulator_username}    ${OPCUAClient_Simulator_PWD}   ${alias_external}
    ${OPCUAClient_logs}=    Execute command    docker logs ${OPCUAClient_simulator_name}    sudo=${OPCUAClient_Simulator_sudo}    sudo_password=${OPCUAClient_Simulator_PWD}    return_stdout=True
    Log Many    ${OPCUAClient_logs}

OPCUA Client simulator set user
    [Arguments]   ${user}   ${pass}
    ${params}=    Create Dictionary    user=${user}    password=${pass}
    ${respContent}=    post    ${OPCUAClient_Base_URL}    ${OPCUAClient_setUser_uri}    expected_RC=${200}    params=${params}
    Log    ${respContent}

OPCUA Client simulator Connect
    ${respContent}=    post    ${OPCUAClient_Base_URL}    ${OPCUAClient_Connect_uri}    expected_RC=${200}
    Log    ${respContent}

OPCUA Client simulator Disconnect
    ${respContent}=    post    ${OPCUAClient_Base_URL}    ${OPCUAClient_disconnect_uri}    expected_RC=${200}
    Log    ${respContent}

OPCUA Client simulator read
    [Arguments]    ${nodeID}    ${ns}
    ${config_json}=    Convert String to JSON    {"nodeID":${nodeID},"ns":"${ns}"}
    ${respContent}=    post    ${OPCUAClient_Base_URL}    ${OPCUAClient_read_uri}    expected_RC=${200}    json_body=${config_json}
    Log    ${respContent}
    ${msg}=     Decode Bytes To String    ${respContent}    UTF-8
    Log    ${msg}        repr=True
    ${json}=    Convert String to JSON    ${msg}
    [Return]    ${json}

OPCUA Client simulator write
    [Arguments]    ${nodeID}    ${ns}   ${value}
    ${config_json}=    Convert String to JSON    {"nodeID":${nodeID},"ns":"${ns}","value":${value}}
    ${respContent}=    post    ${OPCUAClient_Base_URL}    ${OPCUAClient_write_uri}    expected_RC=${200}    json_body=${config_json}
    Log    ${respContent}

######################################################
#  Session Security Modes and Policies Post Parameters
######################################################
#  Security Modes                 Security Policy
#  Sign           ->1             Basic256Sha256  -> 1
#  SignAndEncrypt ->2             Basic256        -> 2
#                                 Basic128Rsa15   -> 3
######################################################
OPCUA Client set security mode and security policy
    [Arguments]    ${securityMode}    ${securityPolicy}
    ${params}=    Create Dictionary    securitymode=${securityMode}    securitypolicy=${securityPolicy}
    ${respContent}=    post    ${OPCUAClient_Base_URL}    ${OPCUAClient_setSecurity_uri}    expected_RC=${200}    params=${params}
    Log    ${respContent}

OPCUA Client simulator subscribe
    [Arguments]    ${nodeID}    ${ns}
    ${config_json}=    Convert String to JSON    {"nodeID":${nodeID},"ns":"${ns}"}
    ${respContent}=    post    ${OPCUAClient_Base_URL}    ${OPCUAClient_subscribe_uri}    expected_RC=${200}    json_body=${config_json}
    Log    ${respContent}

OPCUA Client simulator get sub point data change list
   ${respContent}=    get    ${OPCUAClient_Base_URL}    ${OPCUAClient_subval_uri}    expected_RC=${200}
   Log    ${respContent}
   [Return]    ${respContent}

Get Connection Status From OPCUAClient Simulator
   ${respContent}=    get    ${OPCUAClient_Base_URL}    ${OPCUAClient_con_status_uri}    expected_RC=${200}
   Log    ${respContent}
   [Return]    ${respContent}