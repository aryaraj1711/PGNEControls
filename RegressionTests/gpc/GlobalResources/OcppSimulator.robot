*** Settings ***
Library                 JSONLibrary
Library                 RequestsLibrary
Resource                Resource.robot
Library                 ../../Libs/Custom_Requests.py


*** Variables ***
${ocppFilesDir}                  ${TestFilesCommonDir}/OcppMaster
${ocpp_Simulator_sudo}           true
${ocpp_Simulator_PWD}            ${EXT_DEV_PASSWORD}
${ocpp_simulator_dir}            ${LibsDir}/OcppChargePoint
${ocpp_simulator_binary}         chargepointdocker.tar.gz
${ocpp_simulator_docker_image}   chargepointdocker:V3
${ocpp_simulator_ip}             ${EXT_DEV_IP}
${ocpp_simulator_username}       ${EXT_DEV_USERNAME}
${ocppSimPath}                   /home/${ocpp_simulator_username}/OcppChargePoint
${ocpp_simulator_rest_port}      3544

*** Keywords ***
start ocpp simulator
    [Arguments]    ${simulation}=${0}    ${simport}=${3544}     ${dockerimagename}=charge_point_sim
    ${Sport}=    Convert To String   ${simport}
    Open Connection And Log In    ${ocpp_simulator_ip}    ${ocpp_simulator_username}    ${ocpp_Simulator_PWD}   ${alias_external}
    Execute command    docker run -d --name ${dockerimagename} -p ${simport}:${simport} ${ocpp_simulator_docker_image} -s ${simulation} -p ${simport}    sudo=${ocpp_Simulator_sudo}    sudo_password=${ocpp_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${simport}    LISTEN    ${dockerimagename}   TCP6


stop ocpp simulator
    [Arguments]     ${simport}=${3544}     ${dockerimagename}=charge_point_sim
    Open Connection And Log In    ${ocpp_simulator_ip}    ${ocpp_simulator_username}    ${ocpp_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a | grep ${dockerimagename} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    udo=${ocpp_Simulator_sudo}    sudo_password=${ocpp_Simulator_PWD}
    Execute command    docker container rm ${container_id}    sudo=${ocpp_Simulator_sudo}    sudo_password=${ocpp_Simulator_PWD}


Configure Ocpp ChargePoint simulator 
    [Arguments]    ${ClientID}     ${CentralSystemUrl}     ${TlsMode}=0    ${Basicauth}=0    ${Usrname}=user    ${Pass}=password     ${ocpp_simulator_rest_port}=3544
    &{headers}=        Create Dictionary    Content-Type=application/json
    ${config_json}=    Catenate
    ...                {
    ...                    "ClientID":"${ClientID}",
    ...                    "CentralSystemUrl":"${CentralSystemUrl}",
    ...                    "TlsMode":"${TlsMode}",
    ...                    "Basicauth":"${Basicauth}",
    ...                    "Username":"${Usrname}",
    ...                    "Password":"${Pass}"
    ...                } 

    ${config_json}=    Convert String to JSON     ${config_json}
    ${response}=       Post To Url    http://${ocpp_simulator_ip}:${ocpp_simulator_rest_port}   /config    json=${config_json}    headers=${headers}
    # Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    8081    LISTEN    charge_point_sim
    [return]  ${response}

Connect Ocpp ChargePoint simulator
    [Arguments]      ${ocpp_simulator_rest_port}=3544
    ${response}=       Post To Url    http://${ocpp_simulator_ip}:${ocpp_simulator_rest_port}   /connect  
    Log    ${response.status_code}
    Log    ${response.content}
    [return]  ${response}

Disconnect Ocpp ChargePoint simulator
    [Arguments]      ${ocpp_simulator_rest_port}=3544
    ${response}=       Post To Url    http://${ocpp_simulator_ip}:${ocpp_simulator_rest_port}   /disconnect   
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    [return]  ${response}

Send Boot Notification
    [Arguments]    ${model}     ${vendor}    
    &{headers}=        Create Dictionary    Content-Type=application/json  
    ${config_json}=    Catenate
    ...                {
    ...                    "model":"${model}",
    ...                    "vendor":"${vendor}"
    ...                } 

    ${config_json}=    Convert String to JSON     ${config_json}
    ${response}=       Post To Url    http://${ocpp_simulator_ip}:${ocpp_simulator_rest_port}   /bootNotification    json=${config_json}    headers=${headers}
    [return]  ${response}

Authorize charge point 
    [Arguments]    ${idtag}   
    &{headers}=        Create Dictionary    Content-Type=application/json  
    ${config_json}=    Catenate
    ...                {
    ...                    "idtag":"${idtag}"
    ...                } 

    ${config_json}=    Convert String to JSON     ${config_json}
    ${response}=       Post To Url    http://${ocpp_simulator_ip}:${ocpp_simulator_rest_port}   /authorize    json=${config_json}    headers=${headers}
    [return]  ${response}

Send Heart Beat
    ${response}=       Post To Url    http://${ocpp_simulator_ip}:${ocpp_simulator_rest_port}   /heartbeat  
    [return]  ${response}

Get ChargingProfile
    ${response}=       Post To Url    http://${ocpp_simulator_ip}:${ocpp_simulator_rest_port}   /getchargingProfile  
    [return]  ${response.content}

Send status Notification
    [Arguments]    ${connectorid}     ${status}    
    &{headers}=        Create Dictionary    Content-Type=application/json  
    ${config_json}=    Catenate
    ...                {
    ...                    "connectorId":${connectorid},
    ...                    "status":"${status}"
    ...                } 

    ${config_json}=    Convert String to JSON     ${config_json}
    ${response}=       Post To Url    http://${ocpp_simulator_ip}:${ocpp_simulator_rest_port}   /statusNotification    json=${config_json}    headers=${headers}
    [return]  ${response}

Send meter value 
   [Arguments]    ${value}     ${context}=Sample.Periodic     ${format}=Raw    ${measurand}=Energy.Active.Export.Register    ${location}=Outlet    ${unit}=Wh  
    &{headers}=        Create Dictionary    Content-Type=application/json  
    ${config_json}=    Catenate
    ...                {
    ...                    "timestamp": "2023-11-27T04:51:25Z",
    ...                    "sampledValue": [
    ...                     {
    ...                    "value":"${value}",
    ...                    "context":"${context}",
    ...                    "format":"${format}",
    ...                    "measurand":"${measurand}",
    ...                    "location":"${location}",
    ...                    "unit":"${unit}"
    ...                     }]
    ...                } 

    ${config_json}=    Convert String to JSON     ${config_json}
    ${response}=       Post To Url    http://${ocpp_simulator_ip}:${ocpp_simulator_rest_port}   /meterValue    json=${config_json}    headers=${headers}
    [return]  ${response}

Start Transaction
    [Arguments]    ${idTag}     ${connectorId}     ${meterStart}    
    &{headers}=        Create Dictionary    Content-Type=application/json  
    ${config_json}=    Catenate
    ...                {
    ...                    "idTag":"${idTag}",
    ...                    "connectorId":${connectorId},
    ...                    "meterStart":"${meterStart}"
    ...                } 

    ${config_json}=    Convert String to JSON     ${config_json}
    ${response}=       Post To Url    http://${ocpp_simulator_ip}:${ocpp_simulator_rest_port}   /startTransaction    json=${config_json}    headers=${headers}
    [return]  ${response.content}



Stop Transaction
    [Arguments]     ${meterstop}      ${WrongId}=0               # wrongId =1 ; sends wrong transaction id.
    &{headers}=        Create Dictionary    Content-Type=application/json  
    ${config_json}=    Catenate
    ...                {
    ...                    "meterstop":"${meterstop}",
    ...                    "wrongid": "${WrongId}"
    ...                } 

    ${config_json}=    Convert String to JSON     ${config_json}
    ${response}=       Post To Url    http://${ocpp_simulator_ip}:${ocpp_simulator_rest_port}   /stopTransaction    json=${config_json}    headers=${headers}
    [return]  ${response.content}


get response message 
    [Arguments]    ${type}       
    &{headers}=        Create Dictionary    Content-Type=application/json  
    ${config_json}=    Catenate
    ...                {
    ...                    "type":"${type}"
    ...                } 

    ${config_json}=    Convert String to JSON     ${config_json}
    ${response}=       Post To Url    http://${ocpp_simulator_ip}:${ocpp_simulator_rest_port}   /response    json=${config_json}    headers=${headers}
    [return]  ${response.content}

get payload of heartbeat
     ${response.content}=    get response message     HeartBeat
    ${payload_value}=    Evaluate    json.loads('''${response.content}''')['payload']    json
    Set Test Variable    ${payload}    ${payload_value}
    Log    Payload: ${payload}
    [return]  ${payload}

get status of heartbeat
    ${response.content}=    get response message     HeartBeat
    ${status}=    Evaluate    json.loads('''${response.content}''')['status']    json
    ${time}=    Evaluate    json.loads('''${response.content}''')['payload']['currentTime']    json
    Log    Time: ${time}
    Log    Status: ${status}
    [return]  ${status}

get response status of Boot Notification
    ${response.content}=    get response message     BootNotification
    ${status_value}=    Evaluate    json.loads('''${response.content}''')['payload']['status']    json
    Set Test Variable    ${status}    ${status_value}
    Log    Status: ${status}
    [return]  ${status}

get heartbeat interval of Boot Notification
    ${response.content}=    get response message     BootNotification
    ${interval}=    Evaluate    json.loads('''${response.content}''')['payload']['interval']    json
    Log    Intervel: ${interval}
    [return]  ${interval}

get response status of Authorization
    ${response.content}=    get response message     Authorize
    ${status_value}=    Evaluate    json.loads('''${response.content}''')['payload']['idTagInfo']['status']    json
    Set Test Variable    ${status}    ${status_value}
    Log    Status: ${status}
    [return]  ${status}

get response payload of Boot Notification
    ${response.content}=    get response message     BootNotification
    ${payload_value}=    Evaluate    json.loads('''${response.content}''')['payload']    json
    Set Test Variable    ${payload}    ${payload_value}
    Log    Payload: ${payload}
    [return]  ${payload}

get values from SetChargingProfile
    [Arguments]    ${element_path}
    ${json_string}=    GetchargingProfile
    ${json}=    Evaluate    json.loads('''${json_string}''')    json
    ${keys}=    Split String    ${element_path}    .
    ${value}=    Set Variable    ${json}
    FOR    ${key}    IN    @{keys}
        ${value}=    Set Variable    ${value}[${key}]
    END
    [Return]    ${value}

Get Values From limit of SetChargingProfile
   [Arguments]    ${element_path}
    ${json_string}=    OcppSimulator.GetChargingProfile
    ${json}=    Evaluate    json.loads('''${json_string}''')    json
    ${value}=    Set Variable    ${json}
 
    ${first_limit_value}=    Set Variable    ${value}[csChargingProfiles][chargingSchedule][chargingSchedulePeriod][0][limit]
 
    [Return]    ${first_limit_value}

get response status of Stop Transaction
    ${response.content}=    get response message     StopTransaction
    ${status_value}=    Evaluate    json.loads('''${response.content}''')['payload']['idTagInfo']['status']    json
    Set Test Variable    ${status}    ${status_value}
    Log    Status: ${status}
    [return]  ${status}

get FD count
    ${pid_sgl}=    Get system process pid    sgl.hex
    Log     ${pid_sgl}  
    ${FD_count}=    Execute Command    ls -l /proc/${pid_sgl}/fd | wc -l    sudo=${sudo_cmd}    sudo_password=${PASSWORD}     
    [return]  ${FD_count}

get logs from ocpp chargepoint simulator
    Open Connection And Log In    ${ocpp_simulator_ip}    ${ocpp_simulator_username}    ${ocpp_Simulator_PWD}   ${alias_external}
    Execute command    docker logs charge_point_sim > /home/${ocpp_simulator_username}/logs.txt    sudo=${ocpp_Simulator_sudo}    sudo_password=${ocpp_Simulator_PWD}   return_stdout=True
    ${logs}=    Execute command    docker logs central_system_sim    sudo=${ocpp_Simulator_sudo}    sudo_password=${ocpp_Simulator_PWD}   return_stdout=True
    [Return]    ${logs}
    