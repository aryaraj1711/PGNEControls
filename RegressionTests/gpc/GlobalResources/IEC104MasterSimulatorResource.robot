*** Settings ***
Library                 JSONLibrary
Library                 RequestsLibrary
Resource                ../../fs/GlobalResources/Resource.robot
Resource                Resource.robot
Resource                ../TestCases/SunspecModbus/Resource.robot


*** Variables ***
${iec104FilesDir}                   ${TestFilesCommonDir}/IEC104
${iec104_Simulator_sudo}            true
${iec104simbinary}                  iec104Mastersimulator
${iec104_simulator_ip}              ${EXT_DEV_IP}
${iec104_simulator_username}        ${EXT_DEV_USERNAME}
${iec104_Simulator_PWD}             ${EXT_DEV_PASSWORD}
${iec104_Simulator_Port}            ${EXT_DEV_PORT}
${iecsimPath}                       /home/${iec104_simulator_username}/iec104mastersimulator
${iec104_Simulator_Dir}             ${LibsDir}/IEC104Client
${IEC104_simulator_name}            iec104-master-docker
${IEC104_simulator}                 iec104-master-docker:V1


*** Keywords ***
Transfer 104 simulator afile to external device
    Log to console    Setting up IEC-104 simulator.
    Open Connection And Log In    ${iec104_simulator_ip}    ${iec104_simulator_username}    ${iec104_Simulator_PWD}   ${alias_external}
    Put Directory    ${iec104_Simulator_Dir}    ${iecsimPath}    recursive=True

Remove 104 simulator file from external device
    Open Connection And Log In    ${iec104_simulator_ip}    ${iec104_simulator_username}    ${iec104_Simulator_PWD}   ${alias_external}
    Execute command    rm -r ${iecsimPath}    sudo=${iec104_Simulator_sudo}    sudo_password=${iec104_Simulator_PWD}

setup IEC104 master simulator
    [Arguments]    ${restport}    ${autoreconnect}
    Open Connection And Log In    ${iec104_simulator_ip}    ${iec104_simulator_username}    ${iec104_Simulator_PWD}   ${alias_external}
    Execute command    docker run -d --rm --name "${IEC104_simulator_name}_${restport}" -p ${restport}:${restport} ${IEC104_simulator} ${restport} ${autoreconnect}    sudo=${iec104_Simulator_sudo}    sudo_password=${iec104_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${restport}    LISTEN    "${IEC104_simulator_name}_${restport}"   sock_type=TCP6

stop all IEC104 master simulators
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${iec104_simulator_ip}    ${iec104_simulator_username}    ${iec104_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a | grep ${IEC104_simulator} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    sudo=${iec104_Simulator_sudo}    sudo_password=${iec104_Simulator_PWD}
    Execute command    docker container rm ${container_id}     sudo=${iec104_Simulator_sudo}    sudo_password=${iec104_Simulator_PWD}
    
connect IEC104 master to slave
    [Arguments]    ${device_alias_ip}    ${restport}    ${stationadd}=${1}
    ${setup_json}=    Convert String to JSON    {"ipadd":"${device_alias_ip}","portnum":"2404","T0":30,"T1":15,"T2":10,"T3":20,"W":8,"K":12,"StatAddr":${stationadd}}   
    post    http://${iec104_simulator_ip}:${restport}    /api/setup    json_body=${setup_json}
    
get connection details of a connection
    [Arguments]    ${restport}
    ${condetails_json}=    get    http://${iec104_simulator_ip}:${restport}    /api/connectionDetails
    sleep    1s
    Log    ${condetails_json}
    [Return]    ${condetails_json}

get connection status of a connection
    [Arguments]    ${restport}
    ${con_details}=    get connection details of a connection    ${restport}
    ${con_details}=    Convert string to json    ${con_details}
    ${bool}=	Get value from json    ${con_details}    $.connectStatus
    [Return]    ${bool}[0]

get activation status of a connection
    [Arguments]    ${restport}
    ${con_details}=    get connection details of a connection    ${restport}
    ${con_details}=    Convert string to json    ${con_details}
    ${bool}=	Get value from json    ${con_details}    $.Activated
    [Return]    ${bool}[0]

get test frame count of a connection
    [Arguments]    ${restport}
    ${con_details}=    get connection details of a connection    ${restport}
    ${con_details}=    Convert string to json    ${con_details}
    ${count}=	Get value from json    ${con_details}    $.TestFrConfirmCount
    [Return]    ${count}[0]

start data transfer on connection
    [Arguments]    ${restport}
    post    http://${iec104_simulator_ip}:${restport}    /api/masterFunctions    params=function=StartDT

stop data transfer on connection
    [Arguments]    ${restport}
    post    http://${iec104_simulator_ip}:${restport}    /api/masterFunctions    params=function=StartDT

disconnect an Nth connection
    [Arguments]    ${restport}
    post    http://${iec104_simulator_ip}:${restport}    /api/masterFunctions    params=function=Disconnect

connect an Nth connection
    [Arguments]    ${restport}
    post    http://${iec104_simulator_ip}:${restport}    /api/masterFunctions    params=function=Connect

general interrogation from master
    [Arguments]    ${restport}
    post    http://${iec104_simulator_ip}:${restport}    /api/masterFunctions    params=function=GI

get data from connection point
    [Arguments]    ${restport}    ${asdutype}    ${IOA}
    ${condetails_json}=    get    http://${iec104_simulator_ip}:${restport}    /api/getInfoObjData    params=ioType=${asdutype}&ioA=${IOA}
    Log    ${condetails_json}
    [Return]    ${condetails_json}

get IOA data point value from connection point
    [Arguments]    ${restport}    ${asdutype}    ${IOA}    ${value}
    ${fetchdata}=    get data from connection point    ${restport}    ${asdutype}    ${IOA}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data}=    Get value from json    ${fetchdata}    $.value
    ${event_data}=    Set variable    ${event_data}[0]
    Log    value in 104 master ${event_data}
    Log    value from 104 master ${fetchdata}
    Should Be Equal As Numbers    ${event_data}    ${value}

Set redundant connection count N and alias ip in configuration file
    [Arguments]    ${configfilelocation}    ${Nconnections}    ${alias_ip_list}
    ${redcount}=    Set Variable    ${Nconnections-1}
    ${redcount}=    Convert to String    ${redcount}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    REDCONCNT    ${redcount}    Type    REDCONCNT
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${alias_ip_list}[0]    Type    IP    Channel    Type    Slave
    Should be equal    ${changed}    ${TRUE}
    FOR    ${i}    IN RANGE    ${NConnections-1}
        ${tag}=    Set Variable    REDIP${i+1}
        ${tag}=    Convert to String    ${tag}
        # Log to console    ${tag}
        ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    ${tag}    ${alias_ip_list}[${i+1}]    Type    ${tag}
        Should be equal    ${changed}    ${TRUE}
    END
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set sunspec ip in configuration file
    [Arguments]    ${configfilelocation}
    ${sunspec_ip}=    Convert to String    ${iec104_simulator_ip}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${sunspec_ip}    Type    IP    Channel    Name    SunSpec Modbus Master
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}


Set sunspec ip and broker in configuration file as test variable
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    ${sunspec_ip}=    Convert to String    ${iec104_simulator_ip}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${sunspec_ip}    Type    IP    Channel    Name    SunSpec Modbus Master
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set sunspec ip and broker in configuration file as suite variable
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    ${sunspec_ip}=    Convert to String    ${iec104_simulator_ip}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${sunspec_ip}    Type    IP    Channel    Name    SunSpec Modbus Master
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

Set cyclic interval in configuration file
    [Arguments]    ${configfilelocation}    ${CI_sec}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    CI    ${CI_sec}    Type    CI    Channel    Name    IEC 104 Slave
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

create value change in sunspec
    [Arguments]    ${value}    ${startaddress}
    ${valhex}=    Convert To Hex    ${value}    length=4
    ${sunspec_json}=    Convert String to JSON    { "startAddress": ${startaddress}, "hexstring": "${valhex}" }   
    post    http://${iec104_simulator_ip}:8844    /tester/data    json_body=${sunspec_json}    expected_RC=${201}

create value change in sunspec for 32 bit mem
    [Arguments]    ${value}    ${startaddress}
    ${valhex}=    Convert To Hex    ${value}    length=8
    ${sunspec_json}=    Convert String to JSON    { "startAddress": ${startaddress}, "hexstring": "${valhex}" }   
    post    http://${iec104_simulator_ip}:8844    /tester/data    json_body=${sunspec_json}    expected_RC=${201}

create float value change in sunspec
    [Arguments]    ${value}    ${startaddress}
    ${sunspec_json}=    Convert String to JSON    { "startAddress": ${startaddress}, "hexstring": "${value}" }   
    post    http://${iec104_simulator_ip}:8844    /tester/data    json_body=${sunspec_json}    expected_RC=${201}

fetch log from simulator
    [Arguments]    ${restport}
    ${logs}=    get    http://${iec104_simulator_ip}:${restport}    /api/refreshlogs
    Log    ${logs}

Send Single Command
    [Arguments]    ${restport}    ${value}    ${IOA}
    post    http://${iec104_simulator_ip}:${restport}    /api/masterFunctions    params=function=SingleCommand&Value=${value}&IoA=${IOA}

Send Double Command
    [Arguments]    ${restport}    ${value}    ${IOA}
    post    http://${iec104_simulator_ip}:${restport}    /api/masterFunctions    params=function=DoubleCommand&Value=${value}&IoA=${IOA}

Send Step Command
    [Arguments]    ${restport}    ${value}    ${IOA}
    post    http://${iec104_simulator_ip}:${restport}    /api/masterFunctions    params=function=StepCommand&Value=${value}&IoA=${IOA}

Send Set measured normalized value command
    [Arguments]    ${restport}    ${value}    ${IOA}
    post    http://${iec104_simulator_ip}:${restport}    /api/masterFunctions    params=function=SetpointCommandNormal&Value=${value}&IoA=${IOA}

Send Set measured scaled value command
    [Arguments]    ${restport}    ${value}    ${IOA}
    post    http://${iec104_simulator_ip}:${restport}    /api/masterFunctions    params=function=SetpointCommandScaled&IoA=${IOA}&Value=${value}

Send Set measured float value command
    [Arguments]    ${restport}    ${value}    ${IOA}
    post    http://${iec104_simulator_ip}:${restport}    /api/masterFunctions    params=function=SetpointCommandFloat&IoA=${IOA}&Value=${value}

Send BitsString32Cmd command
    [Arguments]    ${restport}    ${value}    ${IOA}
    post    http://${iec104_simulator_ip}:${restport}    /api/masterFunctions    params=function=BitsString32Cmd&IoA=${IOA}&Value=${value}

get received testframe active count
    [Arguments]    ${restport}
    ${activecount}=    Create list
    ${condetails}=    get connection details of a connection    ${restport}
    Log    ${condetails}
    ${condetails}=    Convert string to json    ${condetails}
    ${count}=	Get value from json    ${condetails}    $.RxTestFrActiveCount
    [Return]    ${count}[0]