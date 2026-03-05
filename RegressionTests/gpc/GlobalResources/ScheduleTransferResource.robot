*** Settings ***
Library                 JSONLibrary
Library                 RequestsLibrary
Resource                Resource.robot
Library                 ../../Libs/Custom_Requests.py


*** Variables ***
${scheduleTransferFilesDir}                           ${TestFilesCommonDir}/ScheduleTransfer
${scheduleTransferDbDir}                              ${scheduleTransferFilesDir}/ServerDb
${scheduleTransfer_Simulator_sudo}                    true
${scheduleTransfer_Simulator_PWD}                     ${EXT_DEV_PASSWORD}
${scheduleTransfer_simulator_dir}                     ${LibsDir}/scheduleTransfer
${scheduleTransfer_simulator_binary}                  scheduletransferdocker.tar.gz
${scheduleTransfer_simulator_tag_name}                sunspecsimulator:V1
${scheduleTransfer_simulator_ip}                      ${EXT_DEV_IP}
${scheduleTransfer_simulator_username}                ${EXT_DEV_USERNAME}
${scheduleTransferSimPath}                            /home/${scheduleTransfer_simulator_username}/scheduleTransferSim
${scheduleTransfer_simulator_rest_port}               8084
${schedule_transfer_base_url}                         http://${scheduleTransfer_simulator_ip}:${scheduleTransfer_simulator_rest_port}


*** Keywords ***
Transfer Modbus-scheduleTransfer simulator file to external device
    Log to console    Setting up scheduleTransfer  simulator.
    Open Connection And Log In    ${scheduleTransfer_simulator_ip}    ${scheduleTransfer_simulator_username}    ${scheduleTransfer_Simulator_PWD}   ${alias_external}
    Pull and tag docker image from repo    ${scheduleTransfer_simulator_tag_name} 

# Remove Modbus-scheduleTransfer simulator file from external device
#     Open Connection And Log In    ${scheduleTransfer_simulator_ip}    ${scheduleTransfer_simulator_username}    ${scheduleTransfer_Simulator_PWD}   ${alias_external}
#     Execute command    rm -r ${scheduleTransferSimPath}    sudo=${scheduleTransfer_Simulator_sudo}    sudo_password=${scheduleTransfer_Simulator_PWD}

start Modbus-scheduleTransfer simulator 
    stop Modbus-scheduleTransfer simulator       
    Open Connection And Log In    ${scheduleTransfer_simulator_ip}    ${scheduleTransfer_simulator_username}    ${scheduleTransfer_Simulator_PWD}   ${alias_external}
    Execute command    docker run -d --name schedule_transfer_sim -p ${scheduleTransfer_simulator_rest_port}:${scheduleTransfer_simulator_rest_port} -p 1508:1508 ${scheduleTransfer_simulator_tag_name} -p ${scheduleTransfer_simulator_rest_port} -st 1    sudo=${scheduleTransfer_Simulator_sudo}    sudo_password=${scheduleTransfer_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${scheduleTransfer_simulator_rest_port}    LISTEN    schedule_transfer_sim    TCP6


start Modbus-scheduleTransfer simulator with serial port acess     
    [Arguments]      ${comport}=/dev/ttyS0
    Open Connection And Log In    ${scheduleTransfer_simulator_ip}    ${scheduleTransfer_simulator_username}    ${scheduleTransfer_Simulator_PWD}   ${alias_external}
    Execute command    docker run -d --name schedule_transfer_sim -p ${scheduleTransfer_simulator_rest_port}:${scheduleTransfer_simulator_rest_port} --privileged -v ${comport}:${comport} ${scheduleTransfer_simulator_tag_name} -p ${scheduleTransfer_simulator_rest_port} -st 1   sudo=${scheduleTransfer_Simulator_sudo}    sudo_password=${scheduleTransfer_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${scheduleTransfer_simulator_rest_port}    LISTEN    schedule_transfer_sim    TCP6


stop Modbus-scheduleTransfer simulator    
    Open Connection And Log In    ${scheduleTransfer_simulator_ip}    ${scheduleTransfer_simulator_username}    ${scheduleTransfer_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a | grep schedule_transfer_sim | awk '{print $1}'    return_stdout=true
    Execute command    docker kill ${container_id}    sudo=${scheduleTransfer_Simulator_sudo}    sudo_password=${scheduleTransfer_Simulator_PWD}
    Execute command    docker container rm ${container_id}     sudo=${scheduleTransfer_Simulator_sudo}    sudo_password=${scheduleTransfer_Simulator_PWD}

configure Modbus-scheduleTransfer simulator tcp
    [Arguments]    ${sim_port}=1508
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${config_json}=    Convert String to JSON    {"modbusPort":"${sim_port}"}
    ${response}=    Post To Url    ${schedule_transfer_base_url}    /tester    json=${config_json}    headers=${headers}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${201}


Configure Modbus-ScheduleTransfer simulator with mqtt
    [Arguments]    ${sim_port}=1508    ${mqttport}=1883    ${mqttenable}=""    ${mqttpubfreq}=30        ${enable_serial}=""   ${comPort}=/dev/ttyS0    ${BaudRate}=${9600}    ${DataBits}=${8}    ${StopBits}=${1}    ${Parity}=N    ${Timeout}=${120000}    ${numInstance}=1
    &{headers}=    Create Dictionary    Accept=text/plain   Content-Type=application/x-www-form-urlencoded
    Log     ${schedule_transfer_base_url}
    &{data}=    Create Dictionary
    ...    numInstances    ${numInstance}
    ...    modport    ${sim_port}
    ...    mqttip    ${EXT_DEV_IP}
    ...    mqttport    ${mqttport}
    ...    mqttenable    ${mqttenable}
    ...    mqttpubfreq    ${mqttpubfreq}
    ...    comType      ${enable_serial}
    ...    Address    ${comPort}
    ...    BaudRate    ${BaudRate}
    ...    DataBits    ${DataBits}
    ...    StopBits    ${StopBits}
    ...    Timeout     ${Timeout}
    ...    Parity     ${Parity}

    ${response}=    Post To Url    ${schedule_transfer_base_url}    /modbus/setdetails     data=${data}    headers=${headers}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${201}

configure Modbus-scheduleTransfer simulator serial
    [Arguments]    ${comPort}    ${baud}=${9600}    ${dataBits}=${8}    ${stopBits}=${1}    ${parity}=N    ${timeout}=${120000}
    &{headers}=    Create Dictionary    Content-Type=application/json
    Log     ${schedule_transfer_base_url} 
    ${config_json}=    Convert String to JSON    {"comType":1,"serialConf":{"comPort":"${comPort}","baud":${baud},"dataBits":${dataBits},"stopBits":${stopBits},"parity":"${parity}","timeout":${timeout}}}
    ${response}=    Post To Url    ${schedule_transfer_base_url}    /tester    json=${config_json}    headers=${headers}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${201}

get value from Modbus-scheduleTransfer simulator address
    [Arguments]    ${startAddr}    ${noOfPointsoint}  
    ${resp}=    Get From Url    ${schedule_transfer_base_url}    /tester/readHreg?start=${startAddr}&count=${noOfPointsoint}
    Request Should Be Successful     ${resp}
    Log    ${resp.json()}
    Log    ${resp.json().get("hexstring")}
    [Return]    ${resp.json().get("hexstring")}

get value from Modbus-scheduleTransfer simulator
    [Arguments]    ${model}    ${point}    ${block}    ${blockNumber}
    ${startAddr}=    get_overall_offset_len    ${model}    ${point}    ${block}    ${blockNumber}
    ${offset}    ${noOfPoints}    ${datatype}    ${sf}=    get_offset_and_len    ${model}    ${point}    ${block}    ${blockNumber}
    ${resp}=    Get From Url    ${schedule_transfer_base_url}    /tester/readHreg?start=${startAddr}&count=${noOfPoints}
    Request Should Be Successful     ${resp}
    Log    ${resp.json()}
    Log    ${resp.json().get("hexstring")}
    [Return]    ${resp.json().get("hexstring")}

get multiple registers from Modbus-scheduleTransfer simulator
    [Arguments]    ${startAddr}    ${noOfPoints}
    ${resp}=    Get From Url    ${schedule_transfer_base_url}    /tester/readHreg?start=${startAddr}&count=${noOfPoints}
    Request Should Be Successful     ${resp}
    Log    ${resp.json()}
    Log    ${resp.json().get("hexstring")}
    [Return]    ${resp.json().get("hexstring")}


get model json from Modbus-scheduleTransfer simulator
    [Arguments]    ${instance}     ${modelid}=${29346}
    ${resp}=    Get From Url    ${schedule_transfer_base_url}    /tester/getModel?modelid=${29346}&instance=${instance}
    Request Should Be Successful     ${resp}
    Log    ${resp.json()}
    Set test variable     ${model_json}    ${resp.json()}
    [Return]    ${resp.json()}

Disable The AutoDisablingWrite In ModeRegister In Modbus-ST Simulator
    Log     ${schedule_transfer_base_url} 
    ${response}=    Post To Url    ${schedule_transfer_base_url}    checkRegisterEnable?value=0
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}

change value in schedule transfer simulator with address
    [Arguments]    ${offset}    ${newVal}    ${typeflg}
    IF    "${typeflg}" == "${8}"
        ${valhex}=    Convert To Hex    ${newVal}    length=8
    ELSE IF    "${typeflg}" == "${4}"
        ${valhex}=    Convert To Hex    ${newVal}    length=4
    ELSE IF    "${typeflg}" == "${16}"
        ${valhex}=    Convert To Hex    ${newVal}    length=16
    ELSE IF    "${typeflg}" == "${0}"
        ${valhex}=    Set Variable    ${newVal}
    END
    &{headers}=    Create Dictionary    Content-Type=application/json
    Log    ${offset}
    Log    ${newVal}    
    ${config_json}=    Convert String to JSON    {"startAddress":${offset},"hexstring":"${valhex}"}
     ${response}=    Post To Url    ${schedule_transfer_base_url}    /tester/data    json=${config_json}    headers=${headers}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${201}