*** Settings ***
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Library                 String
Library                 ../../../Libs/Custom_Requests.py
*** Variables ***
${TimeSyncFilesDir}       ${TestFilesCommonDir}/TimeSync
${2030.5_docker_tar}         2030.5server.tar.gz
${2030.5_docker}             2030.5server
${2030.5_docker_tag}         V1
${2030.5_docker_path}    /home/${USERNAME}
${2030.5_server_sudo}       true
${2030.5_server_PWD}        ${PASSWORD}
${2030.5_ip}              ${DEV_IP}
${2030.5_port}              5000
${2030.5_server_Base_URL}    http://${2030.5_ip}:${2030.5_port}
${2030.5_device_capability_URL}      /dcap
*** Keywords ***
Initial setup sunspec modbus
    [Arguments]    ${config}=None
    Run Keyword if    '${config}'=='None'    setup sunspec modbus simulator
    ...   ELSE    setup sunspec modbus simulator    ${config}
    #Create configuration and setup sunspec modbus simulator    ${1}    ${101}    ${120}    ${121}    ${122}    ${123}    ${126}    ${131}    ${132}    ${403}    ${102}
    start sunspec simulator
    configure sunspec modbus simulator tcp

Setup 2030.5 server
    Log to console    Setting up 2030.5 server
    stop 2030.5 server
    Remove 2030.5server
    Pull and tag docker image from repo    ${2030.5_docker}:${2030.5_docker_tag}

start 2030.5 server
    [Arguments]    ${dbfile}=${None}    ${https}=${0}
    stop 2030.5 server
    Execute command    rm -rf ${2030.5_docker_path}/tornadoMount    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}
    Execute command    mkdir ${2030.5_docker_path}/tornadoMount    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}
    Execute command    chown ${USERNAME}:${USERNAME} ${2030.5_docker_path}/tornadoMount     sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}
    ${mount_cmd}=    set variable    --mount type=bind,source=${2030.5_docker_path}/tornadoMount,target=/2030.5server/dbs
    Run Keyword if    '${dbfile}'!='${None}'    Put File    ${dbfile}    ${2030.5_docker_path}/tornadoMount
    ${dbfile_name}=    Run Keyword if    '${dbfile}'!='${None}'    Fetch From Right    ${dbfile}    /
    ${dbfile_arg}=    Run Keyword if    '${dbfile}'!='${None}'    Catenate    --dbfile    ${dbfile_name}
    ...    ELSE   set variable    ${SPACE}
    log    ${dbfile_arg}
    ${dockerId}=    Execute command    sh -c 'docker run --rm -d --name ${2030.5_docker} -p ${2030.5_port}:${2030.5_port} ${mount_cmd} ${2030.5_docker}:${2030.5_docker_tag} ${dbfile_arg}'    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    log    ${dockerId}
    should be Equal    ${dockerId}[2]    ${0}


stop 2030.5 server
    ${ret}=    Execute command    sh -c 'docker kill ${2030.5_docker}'    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}    return_stdout=True    return_rc=True    return_stderr=True

Remove 2030.5server
    Execute command    sh -c 'docker rmi -f ${2030.5_docker}:${2030.5_docker_tag}'    sudo=${2030.5_server_sudo}   sudo_password=${2030.5_server_PWD}

get 2030.5server logs
    ${2030_5_logs}=    Execute command    docker logs ${2030.5_docker}    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}    return_stdout=True
    Log    ${2030_5_logs}


fetch log and check Leak
    [Arguments]     ${channel1}=${1}     ${channel2}=${2}
    Run Keyword If Test Failed    get 2030.5server logs
    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    Log_Traff_Monitor_On_Test_Failure    ${channel1}    ${channel2}
    Stop_Traff_Monitor
    Check for Memory Leak

fetch log and check Leak any
    get 2030.5server logs
    Log communication log    ${dev_ip}    5683
    Log_Traff_Monitor    ${1}    ${2}
    Stop_Traff_Monitor
    Check for Memory Leak

get
    [Arguments]    ${Base_URL}    ${uri}    ${headers}=${None}    ${body}=${None}    ${params}=${None}    ${expected_RC}=${200}
    &{headers}=    Run Keyword if     ${headers} is None   Create Dictionary   Content-Type=application/json
    ${response}=    Get From Url    ${Base_URL}    ${uri}    data=${body}    params=${params}    headers=${headers}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${expected_RC}
    [Return]    ${response.content}

get MirrorUsagePointList
    ${mupList}=    get    ${2030.5_server_Base_URL}    /mup    expected_RC=${200}
    Log    ${mupList}
    [Return]    ${mupList}

get MirrorUsagePoint
    ${mupList}=    get MirrorUsagePointList
    ${mupList_root}=    Parse XML    ${mupList}
    @{MirrorUsagePoints}=    Get Elements    ${mupList_root}    .//MirrorUsagePoint
    Log    ${MirrorUsagePoints}
    [Return]    ${MirrorUsagePoints}

get mup href
    [Arguments]    ${mRID}
    ${MirrorUsagePoints}=    get MirrorUsagePoint
    ${mup_href}=    Create List
    FOR    ${MirrorUsagePoint}    IN    @{MirrorUsagePoints}
        ${device_mRID}=    Get Element Text    ${MirrorUsagePoint}    ./mRID
        ${href}=    Get Element Attribute    ${MirrorUsagePoint}    href
        Run Keyword if    '${device_mRID}'.lower() == '${mRID}'.lower()    Return From Keyword    ${href}
    END

get mup reading
    [Arguments]    ${mup_href}    ${pointmrid}=${None}
    &{params}=    Create Dictionary    href=${mup_href}
    Run Keyword if    '${pointmrid}'!='${None}'    Set To Dictionary    ${params}    mrid=${pointmrid}
    ${readings}=    get    ${2030.5_server_Base_URL}    /readings    params=${params}    expected_RC=${200}
    ${readings}=    Convert String To Json    ${readings}
    Log    ${readings}
    ${val_dict}=    Create Dictionary
    FOR    ${reading}    IN    @{readings}
        ${value}=    Get From Dictionary    ${reading}    value
        ${pot}=      Get From Dictionary    ${reading}    pot
        ${time}=     Get From Dictionary    ${reading}    time
        ${mrid}=     Get From Dictionary    ${reading}    mrid
        Log    ${value}
        Log    ${pot}
        Log    ${time}
        Log    ${mrid}
        ${pot_val}=      evaluate    10**${pot}
        ${actualVal}=    evaluate    ${value}*${pot_val}
        Log    ${actualVal}
        Set To Dictionary    ${val_dict}    ${mrid}=${actualVal}
    END
    [Return]    ${val_dict}

Get Monitoring point values
    [Arguments]    ${mup_href}     ${pointmrid}=${None}
    ${reading}=    get mup reading    ${mup_href}    ${pointmrid}
    [Return]    ${reading}

get dcap
    ${dcap}=    get    ${2030.5_server_Base_URL}    ${2030.5_device_capability_URL}    expected_RC=${200}
    Log    ${dcap}
    [Return]    ${dcap}

get EndDeviceListLink
    ${dcap}=    get dcap
    ${dcap_root}=    Parse XML    ${dcap}
    ${EndDeviceListLink}=    Get Element    ${dcap_root}    ./EndDeviceListLink
    ${EndDeviceListLinks_href}=    Get Element Attribute    ${EndDeviceListLink}    href
    Log    ${EndDeviceListLinks_href}
    [Return]    ${EndDeviceListLinks_href}

get EndDeviceList
    ${EndDeviceListLinks_href}=     get EndDeviceListLink
    ${EndDeviceList}=    get    ${2030.5_server_Base_URL}    ${EndDeviceListLinks_href}    expected_RC=${200}
    [Return]    ${EndDeviceList}

get EndDevice
    [Arguments]    ${lfdi}
    ${EndDeviceList}=    get EndDeviceList
    ${EndDeviceList_root}=    Parse XML    ${EndDeviceList}
    @{EndDevices}=    Get Elements    ${EndDeviceList_root}    .//EndDevice
    FOR    ${EndDevice}    IN    @{EndDevices}
        ${curr_dev_lFDI}=    Get Element Text    ${EndDevice}    lFDI
        Return From Keyword If    '${curr_dev_lFDI}'=='${lfdi}'    ${EndDevice}
    END
    Fail    msg=No end device with lfdi = ${lfdi}

get DERList href
    [Arguments]    ${lfdi}
    ${EndDevice}=    get EndDevice    ${lfdi}
    ${DERListLink}=    Get Element    ${EndDevice}    ./DERListLink
    ${DERList_href}=    Get Element Attribute    ${DERListLink}    href
    Log    ${DERList_href}
    [Return]   ${DERList_href}

get DERList
    [Arguments]    ${lfdi}
    ${DERList_href}=    get DERList href    ${lfdi}
    ${DERList}=    get    ${2030.5_server_Base_URL}    ${DERList_href}    expected_RC=${200}
    [Return]    ${DERList}

get DERStatusLink
    [Arguments]    ${lfdi}    ${derID}
    ${DERList}=    get DERList    ${lfdi}
    ${DERS}=    get Elements    ${DERList}    ./DER
    FOR    ${DER}    IN   @{DERS}
        ${der_href}=    get Element Attribute    ${DER}    href
        ${DERStatusLink}=    get Element    ${DER}    ./DERStatusLink
        ${DERStatusLink_href}=    get Element Attribute    ${DERStatusLink}    href
        ${curr_derid}=    Split String    ${der_href}    /
        Return From Keyword If    '${curr_derid}[-1]'=='${derID}'    ${DERStatusLink_href}
    END
    Fail    msg=no device with derid = ${derID}

get DERStatus
    [Arguments]    ${DERStatusLink_href}    ${pointsList}
    ${DERStatus}=    get    ${2030.5_server_Base_URL}    ${DERStatusLink_href}    expected_RC=${200}
    ${points_vals}=    Create Dictionary
    @{DERStatus}=    Get Elements    ${DERStatus}    ./
    Log    ${DERStatus}
    FOR    ${point}    IN    @{DERStatus}
        ${val_count}=    Get Element Count    ${point}   ./value
        ${displacement_count}=    Get Element Count    ${point}   ./displacement
        ${val}=    Run keyword if    ${val_count}>0    get Element text    ${point}   ./value
        ...    ELSE IF    ${displacement_count}>0    get Element text    ${point}   ./displacement
        ...    ELSE    set Variable    ${point.text}
        set to Dictionary    ${points_vals}    ${point.tag}    ${val}
    END
    ${point_keys}=    Get Dictionary Keys    ${points_vals}
    Run Keyword if    ${pointsList}!=None    List Should Contain Sub List    ${point_keys}    ${pointsList}
    [Return]    ${points_vals}

get DERSettingsLink
    [Arguments]    ${lfdi}    ${derID}
    ${DERList}=    get DERList    ${lfdi}
    ${DERS}=    get Elements    ${DERList}    ./DER
    FOR    ${DER}    IN   @{DERS}
        ${der_href}=    get Element Attribute    ${DER}    href
        ${DERSettingsLink}=    get Element    ${DER}    ./DERSettingsLink
        ${DERSettingsLink_href}=    get Element Attribute    ${DERSettingsLink}    href
        ${curr_derid}=    Split String    ${der_href}    /
        Return From Keyword If    '${curr_derid}[-1]'=='${derID}'    ${DERSettingsLink_href}
    END
    Fail    msg=no device with derid = ${derID}

get DERSettings
    [Arguments]    ${DERSettingsLink_href}    ${pointsList}=None
    ${DERSettings}=    get    ${2030.5_server_Base_URL}    ${DERSettingsLink_href}    expected_RC=${200}
    ${points_vals}=    Create Dictionary
    @{DERSettings}=    Get Elements    ${DERSettings}    ./
    Log    ${DERSettings}
    FOR    ${point}    IN    @{DERSettings}
        ${val_count}=    Get Element Count    ${point}   ./value
        ${displacement_count}=    Get Element Count    ${point}   ./displacement
        ${val}=    Run keyword if    ${val_count}>0    get Element text    ${point}   ./value
        ...    ELSE IF    ${displacement_count}>0    get Element text    ${point}   ./displacement
        ...    ELSE    set Variable    ${point.text}
        # ${val}=    Convert to Number     ${val}    precision=${0}
        set to Dictionary    ${points_vals}    ${point.tag}    ${val}
    END
    Set suite Variable    ${recvd_point_vals}    ${points_vals}
    ${point_keys}=    Get Dictionary Keys    ${points_vals}
    Run Keyword if    ${pointsList}!=None    List Should Contain Sub List    ${point_keys}    ${pointsList}
    [Return]    ${points_vals}

get DERCapabilitiesLink
    [Arguments]    ${lfdi}    ${derID}
    ${DERList}=    get DERList    ${lfdi}
    ${DERS}=    get Elements    ${DERList}    ./DER
    FOR    ${DER}    IN   @{DERS}
        ${der_href}=    get Element Attribute    ${DER}    href
        ${DERCapabilityLink}=    get Element    ${DER}    ./DERCapabilityLink
        ${DERCapabilityLink_href}=    get Element Attribute    ${DERCapabilityLink}    href
        ${curr_derid}=    Split String    ${der_href}    /
        Return From Keyword If    '${curr_derid}[-1]'=='${derID}'    ${DERCapabilityLink_href}
    END
    Fail    msg=no device with derid = ${derID}

get DERCapabilities
    [Arguments]    ${DERCapabilitiesLink_href}    ${pointsList}=None
    ${DERCapabilities}=    get    ${2030.5_server_Base_URL}    ${DERCapabilitiesLink_href}    expected_RC=${200}
    ${points_vals}=    Create Dictionary
    @{DERCapabilities}=    Get Elements    ${DERCapabilities}    ./
    Log    ${DERCapabilities}
    FOR    ${point}    IN    @{DERCapabilities}
        ${val_count}=    Get Element Count    ${point}   ./value
        ${displacement_count}=    Get Element Count    ${point}   ./displacement
        ${val}=    Run keyword if    ${val_count}>0    get Element text    ${point}   ./value
        ...    ELSE IF    ${displacement_count}>0    get Element text    ${point}   ./displacement
        ...    ELSE    set Variable    ${point.text}
        # ${val}=    Convert to Number     ${val}    precision=${0}
        set to Dictionary    ${points_vals}    ${point.tag}    ${val}
    END
    Set suite Variable    ${recvd_point_vals}    ${points_vals}
    ${point_keys}=    Get Dictionary Keys    ${points_vals}
    Run Keyword if    ${pointsList}!=None    List Should Contain Sub List    ${point_keys}    ${pointsList}
    [Return]    ${points_vals}

get LogEventListLink
    [Arguments]    ${lfdi}
    ${EndDevice}=    get EndDevice    ${lfdi}
    ${LogEventListLink}=    Get Element    ${EndDevice}    ./LogEventListLink
    ${LogEventListLink_href}=    Get Element Attribute    ${LogEventListLink}    href
    Log    ${LogEventListLink_href}
    [Return]   ${LogEventListLink_href}

get LogEvent
    [Arguments]    ${href}
    ${LogEvents}=    get    ${2030.5_server_Base_URL}    ${href}    expected_RC=${200}
    ${logEventCodes}=    Get Elements Texts    ${LogEvents}    .//logEventCode
    Log    ${logEventCodes}
    [Return]    ${logEventCodes}




