*** Settings ***
Library                 JSONLibrary
Library                 ../../Libs/Utils/sunspec_utils.py
Library                 RequestsLibrary
Resource                Resource.robot
Library                 ../../Libs/Custom_Requests.py


*** Variables ***
${sunspecFilesDir}                  ${TestFilesCommonDir}/Sunspec
${sunspec_Simulator_sudo}           true
${sunspec_Simulator_PWD}            ${EXT_DEV_PASSWORD}
${sunspec_simulator_dir}            SunspecSimulator
${sunspec_simulator}                modKsim_new
${sunspec_simulator_ip}             ${EXT_DEV_IP}
${sunspec_simulator_username}       ${EXT_DEV_USERNAME}
${sunspecSimPath}                   /home/${sunspec_simulator_username}/SunspecSimulator
${sunspec_simulator_port}           8844
${sunspec_simulator_serialport}     sunsserial
${syncconnect_serialport}           syncserial
${sunspec_simulator_tag_name}       sunspecsimulator:V2  #changed version to V2
${sunspec_simulator_container_name}         sunspec_sim
${sunspec_base_url}                         http://${sunspec_simulator_ip}:${sunspec_simulator_port}
${sunspec_sim_listen_port}          1502

*** Keywords ***
start sunspec simulator
    [Arguments]    ${sim_port}=${sunspec_sim_listen_port}
    ${Sport}=    Convert To String   ${sunspec_simulator_port}
    Open Connection And Log In    ${sunspec_simulator_ip}    ${sunspec_simulator_username}    ${sunspec_Simulator_PWD}   ${alias_external}
    Pull and tag docker image from repo    ${sunspec_simulator_tag_name}
    Execute command    docker run --rm -d -v ${sunspecSimPath}/conf:/sunspecsimulatordocker/conf --name ${sunspec_simulator_container_name} -p ${sunspec_simulator_port}:${sunspec_simulator_port} -p ${sim_port}:${sim_port} ${sunspec_simulator_tag_name} -p ${sunspec_simulator_port} -d 1    sudo=${sunspec_simulator_username}    sudo_password=${sunspec_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${sunspec_simulator_port}    LISTEN    ${sunspec_simulator_container_name}    sock_type=TCP6

setup sunspec modbus simulator
    [Arguments]    ${sunspecConfig}=${sunspecFilesDir}/SunspecSimulator/conf/dev_map_working.xml
    stop sunspec simulator
    OS.Copy File    ${sunspecConfig}    ${sunspecFilesDir}/SunspecSimulator/conf/dev_map.xml
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${sunspec_simulator_ip}    ${sunspec_simulator_username}    ${sunspec_Simulator_PWD}   ${alias_external}
    Execute command    rm -rf ${sunspecSimPath}    sudo=${sunspec_Simulator_sudo}    sudo_password=${sunspec_Simulator_PWD}
    Put Directory    ${sunspecFilesDir}/SunspecSimulator    ${sunspecSimPath}    recursive=True
    Switch connection with alias    ${curr_conn.alias}

configure sunspec modbus simulator tcp
    [Arguments]    ${sim_port}=${sunspec_sim_listen_port}
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${config_json}=    Convert String to JSON    {"modbusPort":"${sim_port}"}
    ${response}=    Post To Url    ${sunspec_base_url}    /tester    json=${config_json}    headers=${headers}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${201}

configure sunspec modbus simulator serial
    [Arguments]    ${comPort}=/dev/${sunspec_simulator_serialport}    ${baud}=${9600}    ${dataBits}=${8}    ${stopBits}=${1}    ${parity}=N    ${timeout}=${2000}
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${config_json}=    Convert String to JSON    {"comType":1,"serialConf":{"comPort":"${comPort}","baud":${baud},"dataBits":${dataBits},"stopBits":${stopBits},"parity":"${parity}","timeout":${timeout}}}
    ${response}=    Post To Url    ${sunspec_base_url}    /tester    json=${config_json}    headers=${headers}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${201}

change value in simulator
    [Arguments]    ${model}    ${point}    ${block}    ${blockNumber}    ${newVal}
    ${offset}=    get_overall_offset_len    ${model}    ${point}    ${block}    ${blockNumber}
    &{headers}=    Create Dictionary    Content-Type=application/json    
    ${config_json}=    Convert String to JSON    {"startAddress":${offset},"hexstring":"${newVal}"}
    ${response}=    Post To Url    ${sunspec_base_url}    /tester/data    json=${config_json}    headers=${headers}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${201}

change value in simulator with address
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
    # Create Session    post_configuration    ${sunspec_base_url}    headers=${headers}    verify=False        disable_warnings=1
    Log    ${offset}
    Log    ${newVal}    
    ${config_json}=    Convert String to JSON    {"startAddress":${offset},"hexstring":"${valhex}"}
    # ${response}=    POST On Session    post_configuration    /tester/data     json=${config_json}
     ${response}=    Post To Url    ${sunspec_base_url}    /tester/data    json=${config_json}    headers=${headers}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${201}

get value from simulator address
    [Arguments]    ${startAddr}    ${noOfPointsoint}  
    # Create Session    gosim    ${sunspec_base_url}
    # ${resp}=    GET On Session    gosim    url=/tester/readHreg?start=${startAddr}&count=${noOfPointsoint}
    ${resp}=    Get From Url    ${sunspec_base_url}    /tester/readHreg?start=${startAddr}&count=${noOfPointsoint}
    Request Should Be Successful     ${resp}
    Log    ${resp.json()}
    Log    ${resp.json().get("hexstring")}
    [Return]    ${resp.json().get("hexstring")}

get value from simulator
    [Arguments]    ${model}    ${point}    ${block}    ${blockNumber}
    ${startAddr}=    get_overall_offset_len    ${model}    ${point}    ${block}    ${blockNumber}
    ${offset}    ${noOfPoints}    ${datatype}    ${sf}=    get_offset_and_len    ${model}    ${point}    ${block}    ${blockNumber}
    ${resp}=    Get From Url    ${sunspec_base_url}    /tester/readHreg?start=${startAddr}&count=${noOfPoints}
    Request Should Be Successful     ${resp}
    Log    ${resp.json()}
    Log    ${resp.json().get("hexstring")}
    [Return]    ${resp.json().get("hexstring")}

get multiple registers from simulator
    [Arguments]    ${startAddr}    ${noOfPoints}
    ${resp}=    Get From Url    ${sunspec_base_url}    /tester/readHreg?start=${startAddr}&count=${noOfPoints}
    Request Should Be Successful     ${resp}
    Log    ${resp.json()}
    Log    ${resp.json().get("hexstring")}
    [Return]    ${resp.json().get("hexstring")}
    

Write value using pysunspec
    [Arguments]    ${value}
    pysetvalue    ${value}

Read value using pysunspec
    ${value}=    pygetvalue
    Log     Value is ${value}
    [Return]    ${value}

stop sunspec simulator
    Open Connection And Log In    ${sunspec_simulator_ip}    ${sunspec_simulator_username}    ${sunspec_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a | grep -w ${sunspec_simulator_container_name} | awk '{print $1}'    return_stdout=true
    Execute command    docker kill ${container_id}    sudo=${sunspec_simulator_username}    sudo_password=${sunspec_Simulator_PWD}
    Execute command    docker container rm ${container_id}     sudo=${sunspec_simulator_username}    sudo_password=${sunspec_Simulator_PWD}

make virtual port pairs
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${sunspec_simulator_ip}    ${sunspec_simulator_username}    ${sunspec_Simulator_PWD}   ${alias_external}
    start command    socat -d -d pty,raw,echo=0,link=/dev/${syncconnect_serialport} pty,raw,echo=0,link=/dev/${sunspec_simulator_serialport}    sudo=${sunspec_Simulator_sudo}    sudo_password=${sunspec_Simulator_PWD}
    ${sunsport}=    Execute command    ls -la /dev |grep ^l| grep "${sunspec_simulator_serialport}"    sudo=${sunspec_Simulator_sudo}    sudo_password=${sunspec_Simulator_PWD}    return_stdout=True
    ${sunsport}=    Split String    ${sunsport}    ->    max_split=1
    ${sunsport}=    Split String    ${sunsport}[-1]    max_split=1
    ${sunsport}=    Strip String    ${sunsport}[0]    mode=right
    ${syncport}=    Execute command    ls -la /dev |grep ^l| grep "${syncconnect_serialport}"    sudo=${sunspec_Simulator_sudo}    sudo_password=${sunspec_Simulator_PWD}    return_stdout=True
    ${syncport}=    Split String    ${syncport}    ->    max_split=1
    ${syncport}=    Split String    ${syncport}[-1]    max_split=1
    ${syncport}=    Strip String    ${syncport}[0]    mode=right

    ${rc}=    Execute command    chown ${sunspec_simulator_username}:tty ${sunsport} ${syncport}  sudo=${sunspec_Simulator_sudo}    sudo_password=${sunspec_Simulator_PWD}    return_rc=False     return_rc=True
    Should be equal    ${rc}[1]    ${0}

    ${rc}=    Execute command    chmod 777 ${sunsport}    sudo=${sunspec_Simulator_sudo}    sudo_password=${sunspec_Simulator_PWD}    return_rc=False     return_rc=True
    Should be equal    ${rc}[1]    ${0}
    ${rc}=    Execute command    chmod 777 ${syncport}  sudo=${sunspec_Simulator_sudo}    sudo_password=${sunspec_Simulator_PWD}    return_rc=False     return_rc=True
    Should be equal    ${rc}[1]    ${0}

    ${rc}=    Execute command    chown ${sunspec_simulator_username}:${sunspec_simulator_username} /dev/${syncconnect_serialport} /dev/${sunspec_simulator_serialport}  sudo=${sunspec_Simulator_sudo}    sudo_password=${sunspec_Simulator_PWD}    return_rc=False     return_rc=True
    Should be equal    ${rc}[1]    ${0}

    ${rc}=    Execute command    chown ${sunspec_simulator_username}:${sunspec_simulator_username} /dev/${syncconnect_serialport} /dev/${sunspec_simulator_serialport}  sudo=${sunspec_Simulator_sudo}    sudo_password=${sunspec_Simulator_PWD}    return_rc=False     return_rc=True
    Should be equal    ${rc}[1]    ${0}

    Switch connection with alias    ${curr_conn.alias}

Destroy virtual port pairs
    Execute command    killall socat    sudo=${sunspec_Simulator_sudo}    sudo_password=${sunspec_Simulator_PWD}
    Execute command    rm -f /dev/${syncconnect_serialport} /dev/${sunspec_simulator_serialport}   sudo=${sunspec_Simulator_sudo}    sudo_password=${sunspec_Simulator_PWD}

Create configuration and setup sunspec modbus simulator
    [Arguments]    @{Modelids}
    ${sunspecConfig}=    generate_sunspec_simulator_config    ${Modelids}
    setup sunspec modbus simulator    ${sunspecConfig}

Get overall offset of the point
    [Arguments]    ${model}    ${point}    ${block}    ${blockNumber}
    ${startAddr}=    get_overall_offset_len    ${model}    ${point}    ${block}    ${blockNumber}
    [Return]    ${startAddr}