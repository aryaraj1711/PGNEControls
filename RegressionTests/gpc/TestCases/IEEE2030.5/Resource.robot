*** Settings ***
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Library                 String
Library                 Collections
Library                 ../../../Libs/2030_5/serverConfigurator.py
Library                 JSONLibrary
Library                 ../../../Libs/Custom_Requests.py

*** Variables ***
${2030.5FilesDir}                   ${TestFilesCommonDir}/2030.5
${serverdbDir}                      ${2030.5FilesDir}/serverdb
${db_blank}                         ${serverdbDir}/test_blank.db
${2030.5_docker_tar}                2030.5server.tar.gz
${2030.5_docker}                    2030.5server
${2030.5_docker_tag}                V4
# ${2030.5_docker_img}              2030.5server:V2
${2030.5_server_username}           ${EXT_DEV_USERNAME}
${2030.5_docker_path}               /home/${2030.5_server_username}
${2030.5_server_sudo}               true
${2030.5_server_PWD}                ${EXT_DEV_PASSWORD}
${2030.5_xmdns_docker_tar}          2030.5xmdnsserver.tar.gz
${2030.5_xmdns_docker}              2030.5xmdnsserver
${2030.5_xmdns_docker_tag}          V1
${2030.5_xmdns_server_username}     ${EXT_DEV_USERNAME}
${2030.5_xmdns_docker_path}         /home/${2030.5_server_username}
${2030.5_xmdns_server_sudo}         true
${2030.5_xmdns_server_PWD}          ${EXT_DEV_PASSWORD}
${2030.5_ip}                        ${EXT_DEV_IP}
${2030.5_domain}                    maverick.kalki.io
${2030.5_port}                      8081
${2030.5_port_TLS}                  5000
${2030.5_KIO_port_TLS}              2030
${2030.5_port_forwarding}           3333
${2030.5_server_Base_URL}           http://${2030.5_ip}:${2030.5_port}
${2030.5_server_Base_URL_TLS}       https://${2030.5_ip}:${2030.5_port_TLS}
${2030.5_KIOServer_Base_URL_TLS}                https://${2030.5_domain}:${2030.5_KIO_port_TLS}
${2030.5_server_Base_URL_portforwarding}        https://${2030.5_ip}:${2030.5_port_forwarding}
${2030.5_server_DNS}                            20305regression2.servehttp.com
${2030.5_server_DNS_URL}                        https://${2030.5_server_DNS}:${2030.5_port_TLS}
${2030.5_device_capability_URL}                 /dcap
${2030.5_get_device_capability_URL}             /getdcap
${2030.5_get_pollcount_URL}                     /getPollCount
${2030.5_get_pollcount_timestamp_URL}           /getPollCountAndTime
${2030.5_get_Subscription_URL}                  /SubscriptionList
${2030.5_post_event_URL}                        /scheduleEvent
${2030.5_post_resource_URL}                     /updateResource
${2030.5_editcontolbase_URL}                    /EditControlBaseValue
${config_blank}                                 ${2030.5FilesDir}/2030_5_blank.xml
${notification_url}                             https://${dev_ip}:6699/notify
${notification_url_nonhttps_baseURL}            http://${dev_ip}:6699
${notification_url_https_baseURL}               https://${dev_ip}:6699
${notification_url_path}                        /notify
${ready_url_path}                               /ready
${notification_url_nonhttps}                    ${notification_url_nonhttps_baseURL}${notification_url_path}
${2030_5_timezone}                              Asia/Kolkata
${2030_5_passthrough_certs}                     ${2030.5FilesDir}/certificates/passthrough_1
${2030_5_passthrough_rootca}                    sat-root.pem
${2030_5_passthrough_cert}                      DC.pem
${2030_5_passthrough_key}                       key.pem
${DeviceCert}                                   ${2030.5FilesDir}/certificates/DC.pem
${DeviceCert_key}                               ${2030.5FilesDir}/certificates/key.pem
${CA_cert}                                      ${2030.5FilesDir}/certificates/sat-root.pem
${2030_5_dbName}                                csip.db
${current_time_url}                             /currentTime
${2030.5_use_single_tag_close}                  /useSingleTagClose
${2030.5_set_event_status}                      /autoSetEventStatus
${2030.5_hostheader}                            /hostHeader
${2030.5_avoidHref}                             /avoidHref
${2030.5_modifyValue}                           /modifyValue
${2030.5CsipAusFilesDir}                        ${TestFilesCommonDir}/2030.5/CsipAusConfigFiles
${2030.5CsipAusServerdbDir}                     ${2030.5CsipAusFilesDir}/serverdb
${2030.5_post_AddRejectedConnectionPoint_URL}           /addRejectedConnectionPointID
${2030.5_post_RemoveRejectedConnectionPoint_URL}        /removeRejectedConnectionPointID
${2030.5_post_RemoveAllRejConnectionPointID_URL}        /clearAllRejectedConnectionPointID
${2030.5_2023_FilesDir}                         ${TestFilesCommonDir}/2030.5/2023ControlHandling
${2030.5_2023_ServerdbDir}                      ${2030.5_2023_FilesDir}/serverdb

*** Keywords ***
Initial setup sunspec modbus
    [Arguments]    ${config}=None
    Run Keyword if    '${config}'=='None'    setup sunspec modbus simulator
    ...   ELSE    setup sunspec modbus simulator    ${config}
    #Create configuration and setup sunspec modbus simulator    ${1}    ${101}    ${120}    ${121}    ${122}    ${123}    ${126}    ${131}    ${132}    ${403}    ${102}
    start sunspec simulator
    configure sunspec modbus simulator tcp

Reclaim tmp disk space
    Execute Command    docker system prune -f    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}
    Execute Command    rm -rf /tmp/_MEI*    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}

Setup 2030.5 server
    [Arguments]    ${2030.5DockerTag}=V3
    Pull and tag docker image from repo    ${2030.5_docker}:${2030.5DockerTag}
    Execute command    rm -rf ${2030.5_docker_path}/tornadoMount    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}
    Execute command    mkdir ${2030.5_docker_path}/tornadoMount    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}
    Execute command    chown -R ${2030.5_server_username}:${2030.5_server_username} ${2030.5_docker_path}/tornadoMount     sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}

Transfer 2030.5 certs to simulator device
    ${ret1}    ${output1}=    OS.Run And Return Rc And Output    sha256sum ${2030_5_passthrough_certs}/${2030_5_passthrough_cert} | awk '{ print $1 }'
    Open Connection And Log In    ${2030.5_ip}    ${2030.5_server_username}    ${2030.5_server_PWD}   ${alias_external}
    Log to console    Transferring Root CA, Device Certificate and Private Key to the simulator device if needed...
    ${ret2}=    Execute command    sha256sum ${2030.5_docker_path}/${2030_5_passthrough_cert} | awk '{ print $1 }'    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    # Run keyword Unless    ${ret1}==${0} and ${ret2}[2]==${0} and '${output1}'=='${ret2}[0]'    Run keyword        Put File    ${2030_5_passthrough_certs}/${2030_5_passthrough_cert}    ${2030.5_docker_path}/${2030_5_passthrough_cert}
    IF    ${ret1}==${0} and ${ret2}[2]==${0} and '${output1}'=='${ret2}[0]'
        Log To Console    Certificates already up-to-date. Skipping transfer.
    ELSE
        Put File    ${2030_5_passthrough_certs}/${2030_5_passthrough_cert}    ${2030.5_docker_path}/tornadoMount/${2030_5_passthrough_cert}
        Put File    ${2030_5_passthrough_certs}/${2030_5_passthrough_rootca}       ${2030.5_docker_path}/tornadoMount/${2030_5_passthrough_rootca}
        Put File    ${2030_5_passthrough_certs}/${2030_5_passthrough_key}        ${2030.5_docker_path}/tornadoMount/${2030_5_passthrough_key}
    END

start 2030.5 server
    [Arguments]    ${dbfile}=${None}    ${blank}=${None}    ${transferDbfile}=${TRUE}    ${nonPersistant}=${FALSE}    ${compression}=${None}    ${clearMups}=${None}    ${enableChunking}=${None}    ${derdescorder}=${None}    ${EnableCSIPAUS}=${None}    ${rootca}=${None}    ${certs}=${None}    ${2030.5.docker_tag}=V3
    ${nonPersistant_server_value}=    Get Variable Value    ${nonPersistant_server}
    ${nonPersistant}=    Run Keyword if    '${nonPersistant_server_value}'!='${None}'    Set variable    ${nonPersistant_server}
    ...    ELSE    Set variable    ${nonPersistant}
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${2030.5_ip}    ${2030.5_server_username}    ${2030.5_server_PWD}   ${alias_external}   ${EXT_DEV_PORT}
    stop 2030.5 server
    ${mount_cmd}=    set variable    --mount type=bind,source=${2030.5_docker_path}/tornadoMount,target=/2030.5server/dbs
    Run Keyword if    '${dbfile}'!='${None}' and ${transferDbfile}    Put File    ${dbfile}    ${2030.5_docker_path}/tornadoMount
    ${dbfile_name}=    Run Keyword if    '${dbfile}'!='${None}'    Fetch From Right    ${dbfile}    /
    ${dbfile_arg}=    Run Keyword if    '${dbfile}'!='${None}'    Catenate    --dbfile    ${dbfile_name}
    ...    ELSE   set variable    ${SPACE}
    ${nonPersistant_arg}=    Run Keyword if    ${nonPersistant}    set variable    --no_keep_alive
    ...    ELSE   set variable    ${SPACE}
    log    ${dbfile_arg}
    ${blank_arg}=    Run Keyword if    '${blank}'!='${None}'    set variable    --blank
    ...    ELSE   set variable    ${SPACE}
    ${compression_arg}=    Run Keyword if    '${compression}'!='${None}'    set variable    --compressResponse
    ...    ELSE   set variable    ${SPACE}
    ${clearmups_arg}=    Run Keyword if    '${clearMups}'!='${None}'    set variable    --clearallmups
    ...    ELSE   set variable    ${SPACE}
    ${chunking_arg}=    Run Keyword if    '${enableChunking}'!='${None}'    set variable    --enablechunking ${enableChunking}
    ...    ELSE   set variable    ${SPACE}
    ${derdescorder_arg}=    Run Keyword if      '${derdescorder}'!='${None}'    set variable    --dercreationdescendingorder
    ...    ELSE   set variable    ${SPACE} 
    ${enableCsipAus_arg}=    Run Keyword if      '${EnableCSIPAUS}'!='${None}'    set variable    --CSIPAUS
    ...    ELSE   set variable    ${SPACE} 
    ${rootca_arg}=    Run Keyword If    '${rootca}'!='${None}'    Catenate    --rootca    ${rootca}
    ...    ELSE    Set Variable    ${SPACE}
    # ${certs_arg}=    Run Keyword If    '${certs}'!='${None}'    Catenate    --certs    ${certs}
    # ...    ELSE    Set Variable    ${SPACE}
    ${certs_arg}=    Run Keyword If    '${certs}'!='${None}'
    ...    Set Variable    --certs ${certs}
    ...    ELSE    Set Variable    ${SPACE}


    ${dockerId}=    Execute command    sh -c 'docker run -d --rm --name ${2030.5_docker} -p ${2030.5_port}:${2030.5_port} -p ${2030.5_port_TLS}:${2030.5_port_TLS} ${mount_cmd} ${2030.5_docker}:${2030.5.docker_tag} ${dbfile_arg} ${blank_arg} ${nonPersistant_arg} ${compression_arg} ${clearmups_arg} ${chunking_arg} ${derdescorder_arg} ${enableCsipAus_arg} ${rootca_arg} ${certs_arg}'    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    log    ${dockerId}
    should be Equal    ${dockerId}[2]    ${0}
    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${2030.5_port}
    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${2030.5_port_TLS}
    Wait Until Keyword Succeeds    30x    1s    Check if 2030.5 server is ready
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${2030.5_port}    LISTEN    ${2030.5_docker}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${2030.5_port_TLS}    LISTEN    ${2030.5_docker}
    Switch connection with alias    ${curr_conn.alias}

Check if 2030.5 server is ready
    ${isReady}=    Resource.get    ${2030.5_server_Base_URL}    ${ready_url_path}    expected_RC=${200}
    Should be Equal    "${isReady}"    "1"


stop 2030.5 server
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${2030.5_ip}    ${2030.5_server_username}    ${2030.5_server_PWD}   ${alias_external}   ${EXT_DEV_PORT}
    ${ret}=    Execute command    sh -c 'docker kill ${2030.5_docker}'    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    ${ret}=    Execute command    sh -c 'docker container rm ${2030.5_docker}'    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    Switch connection with alias    ${curr_conn.alias}

Remove 2030.5server
    Set Global Variable    ${2030_5_SetupDone}    ${FALSE}
    stop 2030.5 server

get 2030.5server logs
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${2030.5_ip}    ${2030.5_server_username}    ${2030.5_server_PWD}   ${alias_external}   ${EXT_DEV_PORT}
    ${2030_5_logs}=    Execute command    docker logs ${2030.5_docker}    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}    return_stdout=True
    Log    ${2030_5_logs}
    Switch connection with alias    ${curr_conn.alias}

backup 2030.5 dbfile
    [Arguments]    ${filename}=${2030_5_dbName}
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${2030.5_ip}    ${2030.5_server_username}    ${2030.5_server_PWD}   ${alias_external}   ${EXT_DEV_PORT}
    ${ret}=    Execute command    sh -c 'docker cp ${2030.5_docker}:/2030.5server/${2030_5_dbName} ${2030.5_docker_path}/tornadoMount/${filename}'    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    ${ret}=    Execute command    sh -c 'chown -R ${2030.5_server_username}:${2030.5_server_username} ${2030.5_docker_path}/tornadoMount/${filename}'    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    ${ret}=    Execute command    sh -c 'ls -lrt ${2030.5_docker_path}/tornadoMount/'    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    Switch connection with alias    ${curr_conn.alias}

fetch log and check Leak
    [Arguments]     ${channel1}=${1}     ${channel2}=${2}
    Check for Memory Leak
    Run Keyword If Test Failed    get 2030.5server logs
    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    Log_Traff_Monitor_On_Test_Failure    ${channel1}    ${channel2}
    Stop_Traff_Monitor

fetch log and check Leak any
    Check for Memory Leak
    get 2030.5server logs
    Log communication log    ${dev_ip}    5683
    Log_Traff_Monitor    ${1}    ${2}
    Stop_Traff_Monitor

get
    [Arguments]    ${Base_URL}    ${uri}    ${headers}=${None}    ${body}=${None}    ${params}=${None}    ${expected_RC}=${200}
    &{headers}=    Run Keyword If    ${headers} is ${None}    Create Dictionary    Content-Type=application/json
    ${response}=    Get From Url    ${Base_URL}     ${uri}    params=${params}    headers=${headers}    
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${expected_RC}
    [Return]    ${response.content}

get MirrorUsagePointList
    ${mupList}=    Resource.get    ${2030.5_server_Base_URL}    /mup    expected_RC=${200}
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

get mmr lastupdatetime
    [Arguments]    ${mup_href}    ${pointmrid}=${None}
    &{params}=    Create Dictionary    href=${mup_href}
    Run Keyword if    '${pointmrid}'!='${None}'    Set To Dictionary    ${params}    mrid=${pointmrid}
    ${readings}=    Resource.get    ${2030.5_server_Base_URL}    /readings    params=${params}    expected_RC=${200}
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
        Set To Dictionary    ${val_dict}    ${mrid}=${time}
    END
    [Return]    ${val_dict}

get mup reading
    [Arguments]    ${mup_href}    ${pointmrid}=${None}
    &{params}=    Create Dictionary    href=${mup_href}
    Run Keyword if    '${pointmrid}'!='${None}'    Set To Dictionary    ${params}    mrid=${pointmrid}
    ${readings}=    Resource.get    ${2030.5_server_Base_URL}    /readings    params=${params}    expected_RC=${200}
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

get mup parameter
    [Arguments]    ${param_name}    ${mRID}
    ${MirrorUsagePoints}=    get MirrorUsagePoint
    ${mup_href}=    Create List
    ${param_value}=    set variable    ${NONE}
    # should not be empty    ${MirrorUsagePoints}
    FOR    ${MirrorUsagePoint}    IN    @{MirrorUsagePoints}
        ${device_mRID}=    Get Element Text    ${MirrorUsagePoint}    ./mRID
        ${param_value}=    Get Element Text    ${MirrorUsagePoint}    ${param_name}
        Exit For Loop If    '${device_mRID}'.lower() == '${mRID}'.lower()
    END
    should not be equal    ${param_value}    ${NONE}
    [Return]    ${param_value}

get dcap
    [Arguments]    ${lfdi}
    ${params}=    Create Dictionary    lfdi=${lfdi}
    ${dcap}=    Resource.get    ${2030.5_server_Base_URL}    ${2030.5_get_device_capability_URL}    expected_RC=${200}    params=${params}
    Log    ${dcap}
    [Return]    ${dcap}

get EndDeviceListLink
    [Arguments]    ${lfdi}
    ${dcap}=    get dcap    ${lfdi}
    ${dcap_root}=    Parse XML    ${dcap}
    ${EndDeviceListLink}=    Get Element    ${dcap_root}    ./EndDeviceListLink
    ${EndDeviceListLinks_href}=    Get Element Attribute    ${EndDeviceListLink}    href
    Log    ${EndDeviceListLinks_href}
    [Return]    ${EndDeviceListLinks_href}
    
get EndDeviceListLink DER Discovery
    [Arguments]    ${lfdi}
    ${dcap}=    get dcap    090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5
    ${dcap_root}=    Parse XML    ${dcap}
    ${EndDeviceListLink}=    Get Element    ${dcap_root}    ./EndDeviceListLink
    ${EndDeviceListLinks_href}=    Get Element Attribute    ${EndDeviceListLink}    href
    Log    ${EndDeviceListLinks_href}
    [Return]    ${EndDeviceListLinks_href}    

get EndDeviceList
    [Arguments]    ${lfdi}
    ${EndDeviceListLinks_href}=     get EndDeviceListLink    ${lfdi}
    ${EndDeviceList}=    Resource.get    ${2030.5_server_Base_URL}    ${EndDeviceListLinks_href}    expected_RC=${200}
    [Return]    ${EndDeviceList}

get EndDeviceList DER Discovery
    [Arguments]    ${lfdi}
    ${EndDeviceListLinks_href}=     get EndDeviceListLink DER Discovery    ${lfdi}
    ${EndDeviceList}=    Resource.get    ${2030.5_server_Base_URL}    ${EndDeviceListLinks_href}    expected_RC=${200}
    [Return]    ${EndDeviceList}    

get EndDevice
    [Arguments]    ${lfdi}
    ${EndDeviceList}=    get EndDeviceList    ${lfdi}
    ${EndDeviceList_root}=    Parse XML    ${EndDeviceList}
    @{EndDevices}=    Get Elements    ${EndDeviceList_root}    .//EndDevice
    FOR    ${EndDevice}    IN    @{EndDevices}
        ${curr_dev_lFDI}=    Get Element Text    ${EndDevice}    lFDI
        Return From Keyword If    '${curr_dev_lFDI.upper()}'=='${lfdi.upper()}'    ${EndDevice}
    END
    Fail    msg=No end device with lfdi = ${lfdi}


get EndDevice DER Discovery 
    [Arguments]    ${lfdi}
    ${EndDeviceList}=    get EndDeviceList DER Discovery    ${lfdi}
    ${EndDeviceList_root}=    Parse XML    ${EndDeviceList}
    @{EndDevices}=    Get Elements    ${EndDeviceList_root}    .//EndDevice
    FOR    ${EndDevice}    IN    @{EndDevices}
        ${curr_dev_lFDI}=    Get Element Text    ${EndDevice}    lFDI
        Return From Keyword If    '${curr_dev_lFDI.upper()}'=='${lfdi.upper()}'    ${EndDevice}
    END
    Fail    msg=No end device with lfdi = ${lfdi}    

get Aggregator EndDevice
    [Arguments]    ${device_lfdi}    ${aggregator_lfdi}
    ${EndDeviceList}=    get EndDeviceList    ${aggregator_lfdi}
    ${EndDeviceList_root}=    Parse XML    ${EndDeviceList}
    @{EndDevices}=    Get Elements    ${EndDeviceList_root}    .//EndDevice
    FOR    ${EndDevice}    IN    @{EndDevices}
        ${curr_dev_lFDI}=    Get Element Text    ${EndDevice}    lFDI
        Return From Keyword If    '${curr_dev_lFDI.upper()}'=='${device_lfdi.upper()}'    ${EndDevice}
    END
    Fail    msg=No end device with lfdi = ${device_lfdi}

get DERList href
    [Arguments]    ${lfdi}
    ${EndDevice}=    get EndDevice    ${lfdi}
    ${DERListLink}=    Get Element    ${EndDevice}    ./DERListLink
    ${DERList_href}=    Get Element Attribute    ${DERListLink}    href
    Log    ${DERList_href}
    [Return]   ${DERList_href}

get DERList href DER Discovery
    [Arguments]    ${lfdi}
    ${EndDevice}=    get EndDevice DER Discovery    ${lfdi}
    ${DERListLink}=    Get Element    ${EndDevice}    ./DERListLink
    ${DERList_href}=    Get Element Attribute    ${DERListLink}    href
    Log    ${DERList_href}
    [Return]   ${DERList_href}    

get DERList
    [Arguments]    ${lfdi}
    ${DERList_href}=    get DERList href    ${lfdi}
    ${DERList}=    Resource.get    ${2030.5_server_Base_URL}    ${DERList_href}    expected_RC=${200}
    [Return]    ${DERList}

get DERList DER Discovery
    [Arguments]    ${lfdi}
    ${DERList_href}=    get DERList href DER Discovery    ${lfdi}
    ${DERList}=    Resource.get    ${2030.5_server_Base_URL}    ${DERList_href}    expected_RC=${200}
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

get DERStatusLink DER Discovery
    [Arguments]    ${lfdi}    ${derID}
    ${DERList}=    get DERList DER Discovery    ${lfdi}
    ${DERS}=    get Elements    ${DERList}    ./DER
    FOR    ${DER}    IN   @{DERS}
        ${der_href}=    get Element Attribute    ${DER}    href
        ${DERStatusLink}=    get Element    ${DER}    ./DERStatusLink
        ${DERStatusLink_href}=    get Element Attribute    ${DERStatusLink}    href
        # ${curr_derid}=    Split String    ${der_href}    /
        Return From Keyword If    '${der_href}'=='${derID}'    ${DERStatusLink_href}
        Log     ${derID}
        Log     ${der_href}
    END
    Fail    msg=no device with derid = ${derID}

get DERStatus
    [Arguments]    ${DERStatusLink_href}    ${pointsList}
    ${DERStatus}=    Resource.get    ${2030.5_server_Base_URL}    ${DERStatusLink_href}    expected_RC=${200}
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

get DERSettingsLink DER Discovery
    [Arguments]    ${lfdi}    ${derID}
    ${DERList}=    get DERList DER Discovery    ${lfdi}
    ${DERS}=    get Elements    ${DERList}    ./DER
    FOR    ${DER}    IN   @{DERS}
        ${der_href}=    get Element Attribute    ${DER}    href
        ${DERSettingsLink}=    get Element    ${DER}    ./DERSettingsLink
        ${DERSettingsLink_href}=    get Element Attribute    ${DERSettingsLink}    href
        # ${curr_derid}=    Split String    ${der_href}    /
        Log       ${derID}
        Log       ${der_href}
        Return From Keyword If    '${der_href}'=='${derID}'    ${DERSettingsLink_href}
    END
    Fail    msg=no device with derid = ${derID}    

get DERSettings
    [Arguments]    ${DERSettingsLink_href}    ${pointsList}=None
    ${DERSettings}=    Resource.get    ${2030.5_server_Base_URL}    ${DERSettingsLink_href}    expected_RC=${200}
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

get DERCapabilities DER Discovery
    [Arguments]    ${lfdi}    ${derid}
    ${DERList}=    get DERList DER Discovery    ${lfdi}
    ${DERS}=    get Elements    ${DERList}    ./DER
    FOR    ${DER}    IN   @{DERS}
        ${der_href}=    get Element Attribute    ${DER}    href
        Log    ${der_href}
        ${DERCapabilityLink}=    get Element    ${DER}    ./DERCapabilityLink
        ${DERCapabilityLink_href}=    get Element Attribute    ${DERCapabilityLink}    href
        Log     ${DERCapabilityLink_href}
        # ${curr_derid}=    Split String From Right    ${der_href}    separator=/    max_split=1
        # Log     '${curr_derid}[0]'
        Log      '${derid}'        
        Return From Keyword If    '${der_href}'=='${derid}'    ${DERCapabilityLink_href}
    END
    Fail    msg=no device with derid = ${der_href}

get DERCapabilities
    [Arguments]    ${DERCapabilitiesLink_href}    ${pointsList}=None
    ${DERCapabilities}=    Resource.get    ${2030.5_server_Base_URL}    ${DERCapabilitiesLink_href}    expected_RC=${200}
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

get DERAvailabilityLink
    [Arguments]    ${lfdi}    ${derID}
    ${DERList}=    get DERList    ${lfdi}
    ${DERS}=    get Elements    ${DERList}    ./DER
    FOR    ${DER}    IN   @{DERS}
        ${der_href}=    get Element Attribute    ${DER}    href
        ${DERAvailabilityLink}=    get Element    ${DER}    ./DERAvailabilityLink
        ${DERAvailabilityLink_href}=    get Element Attribute    ${DERAvailabilityLink}    href
        ${curr_derid}=    Split String    ${der_href}    /
        Return From Keyword If    '${curr_derid}[-1]'=='${derID}'    ${DERAvailabilityLink_href}
    END
    Fail    msg=no device with derid = ${derID}

get DERAvailability
    [Arguments]    ${DERAvailablityLink_href}    ${pointsList}=None
    ${DERAvailablity}=    Resource.get    ${2030.5_server_Base_URL}    ${DERAvailablityLink_href}    expected_RC=${200}
    ${points_vals}=    Create Dictionary
    @{DERAvailablity}=    Get Elements    ${DERAvailablity}    ./
    Log    ${DERAvailablity}
    FOR    ${point}    IN    @{DERAvailablity}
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
    ${LogEvents}=    Resource.get    ${2030.5_server_Base_URL}    ${href}    expected_RC=${200}
    ${logEventCodes}=    Get Elements Texts    ${LogEvents}    .//logEventCode
    Log    ${logEventCodes}
    [Return]    ${logEventCodes}

Configure 2030.5 server
    [Arguments]    ${serverConfig}
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${2030.5_ip}    ${2030.5_server_username}    ${2030.5_server_PWD}   ${alias_external}   ${EXT_DEV_PORT}
    Wait Until Keyword Succeeds    15x    1s    Check for port in netstat    ${2030.5_port}
    ${ret}=    Execute command    sh -c 'docker ps |grep ${2030.5_docker}'    sudo=${2030.5_server_sudo}   sudo_password=${2030.5_server_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    Log    ${ret}
    ${ret}=    Execute command    sh -c 'docker container ps -a|grep ${2030.5_docker}'    sudo=${2030.5_server_sudo}   sudo_password=${2030.5_server_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    Log    ${ret}
    Switch connection with alias    ${curr_conn.alias}
    ${ret}=    configureServer    ${serverConfig}    ${2030.5_server_Base_URL}/addNew
    Log    ${ret}
    Should be Equal    ${ret}[0]    ${1}

Set 2030.5 ip and sunspec ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${sunspec_simulator_ip}    Type    IP
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set 2030.5 DNS and sunspec ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_DNS_URL}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${sunspec_simulator_ip}    Type    IP
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}


Set 2030.5 ip mqtt ip and sunspec ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    ${broker_address}    Type    URL    Channel    Number   2
    Should be equal    ${changed}    ${TRUE}
    ${clientid}=    Generate Random String    10
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    CLIENTID    ${clientid}    Type    CLIENTID    Channel    Number   2
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${sunspec_simulator_ip}    Type    IP
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set post mmr as any quality in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    MMRQLT    1    Type    MMRQLT
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set 2030.5 ip and modbus ip in configuration file
    [Arguments]    ${configfilelocation}    ${Modbus_Displayname}=Node_1
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${Modbus_simulator_ip}    Type    IP    Node    DisplayName     ${Modbus_Displayname}
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set 2030.5 domain and modbus ip in configuration file
    [Arguments]    ${configfilelocation}    ${Modbus_Displayname}=Node_1
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_KIOServer_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${Modbus_simulator_ip}    Type    IP    Node    DisplayName     ${Modbus_Displayname}
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}


Set 2030.5 xmdns ip and sunspec ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    DNSIP    ${2030.5_ip}    Type    DNSIP
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${sunspec_simulator_ip}    Type    IP
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set 2030.5 xmdns multicast and sunspec ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    SDType    1    Type    SDType
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${sunspec_simulator_ip}    Type    IP
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

fetch value and check if written
    [Arguments]    ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}
    ${val}=    get value from simulator    ${model}    ${point}    ${block}    ${blockNumber}
    ${val}=    Convert To Integer    ${val}    base=16
    Should Be Equal    ${val}    ${expected_val}

verify command is being written to point
    [Arguments]    ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}    ${first_point}=${TRUE}
    ${wait_for}=    Run keyword if    ${first_point} is ${TRUE}    set variable    10x
    ...    ELSE    set variable    2x
    Wait Until Keyword Succeeds    ${wait_for}    2s    fetch value and check if written    ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}
    # Wait Until Keyword Succeeds    30x    5s    fetch value and check if written    ${63001}   int16_11     repeating       ${0}     ${1}

post
    [Arguments]    ${Base_URL}    ${uri}    ${headers}=${None}    ${body}=${None}    ${params}=${None}    ${json_body}=${None}    ${expected_RC}=${200}    ${timeout}=${None}
    &{headers}=    Run Keyword If    ${headers} is ${None}    Create Dictionary    Content-Type=application/json
    ${response}=    Post To Url    ${Base_URL}    ${uri}    data=${body}    params=${params}    json=${json_body}    headers=${headers}        
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${expected_RC}
    [Return]    ${response.content}

post with SSL verification
    [Arguments]    ${Base_URL}    ${uri}    ${headers}=${None}    ${body}=${None}    ${params}=${None}    ${json_body}=${None}    ${expected_RC}=${200}    ${timeout}=${None}
    @{client_certs}=    Create List    ${DeviceCert}    ${DeviceCert_key}
    &{headers}=    Run Keyword If    ${headers} is ${None}    Create Dictionary    #Content-Type=application/json
    Create Client Cert Session    post_request    ${Base_URL}    headers=${headers}     timeout=${timeout}     client_certs=@{client_certs}    verify=False        disable_warnings=1
    # ${config_json}=    Convert String to JSON    {"startAddress":${offset},"hexstring":"${newVal}"}
    ${response}=    POST On Session    post_request    ${uri}     data=${body}    params=${params}    json=${json_body}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${expected_RC}
    [Return]    ${response.content}

Schedule Event
    [Arguments]    ${controlList}    ${startsIn}    ${mrid}    ${duration}
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${json_body}=    Convert String to JSON    {"control list":"${controlList}", "start in":${startsIn}, "mrid":"${mrid}", "duration":${duration}}
    Resource.post    ${2030.5_server_Base_URL}    ${2030.5_post_event_URL}    ${headers}    json_body=${json_body}

Set 2030.5 ip sunspec ip and notification url in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${sunspec_simulator_ip}    Type    IP
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    NotificationUrl    ${notification_url}    Type    NotificationUrl
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}
Set 2030.5 ip
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
     add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set 2030.5 ip and notification url in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    NotificationUrl    ${notification_url}    Type    NotificationUrl
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

get subcription list
    [Arguments]    ${listName}
    ${subList}=    Resource.get    ${2030.5_server_Base_URL}    ${2030.5_get_Subscription_URL}/${listName}    expected_RC=${200}
    Log    ${subList}
    [Return]    ${subList}

check if subscribed
    [Arguments]    ${SubList_name}    ${subscribedResource}
    ${sublist}=    get subcription list    ${SubList_name}
    @{subscribedResources}=    Get Elements Texts    ${sublist}    .//subscribedResource
    List Should Contain Value    ${subscribedResources}    ${subscribedResource}

check if not subscribed
    [Arguments]    ${SubList_name}    ${subscribedResource}
    ${sublist}=    get subcription list    ${SubList_name}
    @{subscribedResources}=    Get Elements Texts    ${sublist}    .//subscribedResource
    List Should Not Contain Value    ${subscribedResources}    ${subscribedResource}

Update resource in 2030.5 server
    [Arguments]    ${href_res}    ${res_key}    ${res_value}
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${params}=    Convert String to JSON    {"href":"${href_res}"}
    ${json_body}=    Convert String to JSON    {"${res_key}":"${res_value}"}
    Resource.post    ${2030.5_server_Base_URL}    ${2030.5_post_resource_URL}    ${headers}    json_body=${json_body}    params=${params}    expected_RC=${204}

Update resource in 2030.5 server to NULL
    [Arguments]    ${href_res}    ${res_key}
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${params}=    Convert String to JSON    {"href":"${href_res}"}
    ${json_body}=    Convert String to JSON    {"${res_key}":""}
    Resource.post    ${2030.5_server_Base_URL}    ${2030.5_post_resource_URL}    ${headers}    json_body=${json_body}    params=${params}    expected_RC=${204}

Get pollcount of resource
    [Arguments]    ${href_res}
    ${params}=    Create Dictionary    href=${href_res}
    ${pollcount_response}=    Resource.get    ${2030.5_server_Base_URL}    ${2030.5_get_pollcount_URL}    expected_RC=${200}    params=${params}
    ${json_response}=    Convert String to JSON    ${pollcount_response}
    Log    ${json_response}
    [Return]    ${json_response}[pollCount]

Get pollcount and timestamp of resource
    [Arguments]     ${href_res}
    ${params}=    Create Dictionary    href=${href_res}
    ${pollcount_response}=    Resource.get    ${2030.5_server_Base_URL}    ${2030.5_get_pollcount_timestamp_URL}    expected_RC=${200}    params=${params}
    ${json_response}=    Convert String to JSON    ${pollcount_response}
    Log    ${json_response}
    [Return]    ${json_response}[pollCountAndTime]

Toggle single tag close
    Resource.post    ${2030.5_server_Base_URL}    ${2030.5_use_single_tag_close}

Post mirror usage point
    ${xml_content}=    OS.Get file    ${serverdbDir}/2030_5_mup_post.xml
    &{headers}=    Create Dictionary    Content-Type=application/xml
    Resource.post    ${2030.5_server_Base_URL}    /mup    ${headers}    body=${xml_content}    expected_RC=${201}

Setting event status as scheduled
    ${output}=    Resource.post    ${2030.5_server_Base_URL}    ${2030.5_set_event_status}
    ${status}=    Convert string to JSON    ${output}
    ${status}=    Get Value From Json    ${status}    $.autoSetEventStatus
    Should Be Equal As Strings    ${status}[0]    ${False}

Set 2030.5 ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

add non Persistant connection tag
    [Arguments]    ${configfilelocation}
    ${parentAttribs}=    Create Dictionary    Name=IEEE 2030.5 Slave
    ${nonPersistant_server_value}=    Get Variable Value    ${nonPersistant_server}
    ${nonPersistant}=    Run Keyword if    '${nonPersistant_server_value}'!='${None}'    Set variable    ${nonPersistant_server}
    ...    ELSE    Set variable    ${FALSE}
    ${changed}    ${modifiedConfiglocation}=    Run keyword if    ${nonPersistant}    add Tag to xml    ${configfilelocation}    CONCURRENTREQ    Channel    ${parentAttribs}    PRM    ${None}    0    ${None}
    ...    ELSE    add Tag to xml    ${configfilelocation}    CONCURRENTREQ    Channel    ${parentAttribs}    PRM    ${None}    1    ${None}
    Should be equal    ${changed}    ${TRUE}
    Log Many      ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set interval_start in dbconfig
    [Arguments]    ${configfilelocation}    ${startsIn}=${0}
    ${currtime}=    get current time from server
    ${currtime}=    convert to Number    ${currtime}
    ${currtime}=    evaluate    ${currtime}+${startsIn}
    ${currtime}=    convert to Integer    ${currtime}
    Set test variable    ${controlstarttime}    ${currtime}
    ${currtime}=    convert to String    ${currtime}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    interval_start    ${currtime}
    Should be equal    ${changed}    ${TRUE}
    set test variable    ${modified_dbConfig_location}    ${modifiedConfiglocation}
    [Return]    ${modifiedConfiglocation}

Set interval_start and duration in dbconfig
    [Arguments]    ${configfilelocation}    ${startsIn}=${0}    ${duration}=${60}
    ${currtime}=    get current time from server
    ${currtime}=    convert to Number    ${currtime}
    ${currtime}=    evaluate    ${currtime}+${startsIn}
    ${currtime}=    convert to Integer    ${currtime}
    Set test variable    ${controlstarttime}    ${currtime}
    ${currtime}=    convert to String    ${currtime}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    interval_start    ${currtime}
    Should be equal    ${changed}    ${TRUE}
    ${duration}=    convert to String    ${duration}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    interval_duration    ${duration}
    Should be equal    ${changed}    ${TRUE}
    set test variable    ${modified_dbConfig_location}    ${modifiedConfiglocation}
    [Return]    ${modifiedConfiglocation}

Find Difference And Check Result in Range
    [Arguments]    ${string_value1}    ${string_value2}      ${Lower_limit}    ${upper_limit}
    ${value1} =    Convert To Integer    ${string_value1}
    ${value2} =    Convert To Integer    ${string_value2}
    ${difference} =    Evaluate    ${value2} - ${value1}
    Run Keyword If    ${difference} >= ${lower_limit} and ${difference} <= ${upper_limit}
    ...    Log    Difference [${difference}] is within the range
    ...    ELSE    Fail    Difference is not within the range: ${difference}


set nonhttps ip for notification
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    NotificationUrl    ${notification_url_nonhttps}    Type    NotificationUrl
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

get mup quality flag
    [Arguments]    ${mup_href}    ${pointmrid}
    &{params}=    Create Dictionary    href=${mup_href}    mrid=${pointmrid}
    ${readings}=    Resource.get    ${2030.5_server_Base_URL}    /readings    params=${params}    expected_RC=${200}
    ${readings}=    Convert String To Json    ${readings}
    Log    ${readings}
    FOR    ${reading}    IN    @{readings}
        ${quality}=    Get From Dictionary    ${reading}    quality
        Return From Keyword    ${quality}
    END

Setup 2030.5 xmdns server
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${2030.5_ip}    ${2030.5_server_username}    ${2030.5_server_PWD}   ${alias_external}   ${EXT_DEV_PORT}
    Log to console    Setting up 2030.5 xmdns server
    stop 2030.5 xmdns server
    # Remove 2030.5 xmdns server
    # Execute command    rm -f ${2030.5_docker_path}/${2030.5_xmdns_docker_tar}    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}
    # Put File    ${2030.5FilesDir}/${2030.5_xmdns__docker_tar}    ${2030.5_docker_path}/${2030.5_xmdns__docker_tar}
    # ${ret}=    Execute command    sh -c 'docker load < ${2030.5_docker_path}/${2030.5_xmdns__docker_tar}'    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    # should be Equal    ${ret}[2]    ${0}
    Pull and tag docker image from repo    ${2030.5_xmdns_docker}:${2030.5_xmdns_docker_tag}
    start 2030.5 xmdns server
    Switch connection with alias    ${curr_conn.alias}

start 2030.5 xmdns server
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${2030.5_ip}    ${2030.5_server_username}    ${2030.5_server_PWD}   ${alias_external}   ${EXT_DEV_PORT}
    stop 2030.5 xmdns server
    ${dockerId}=    Execute command    sh -c 'docker run --rm -d --network host ${2030.5_xmdns_docker}:${2030.5_xmdns_docker_tag} -i ${2030.5_ip}'       sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    log    ${dockerId}
    should be Equal    ${dockerId}[2]    ${0}
    Switch connection with alias    ${curr_conn.alias}


stop 2030.5 xmdns server
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${2030.5_ip}    ${2030.5_server_username}    ${2030.5_server_PWD}   ${alias_external}   ${EXT_DEV_PORT}
    ${ret}=    Execute command    sh -c 'docker ps -q --filter ancestor="${2030.5_xmdns_docker}:${2030.5_xmdns_docker_tag}" | xargs -r docker kill'    sudo=${2030.5_server_sudo}    sudo_password=${2030.5_server_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    Switch connection with alias    ${curr_conn.alias}

Remove 2030.5 xmdns server
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${2030.5_ip}    ${2030.5_server_username}    ${2030.5_server_PWD}   ${alias_external}   ${EXT_DEV_PORT}
    stop 2030.5 xmdns server
    Execute command    sh -c 'docker rmi -f ${2030.5_xmdns_docker}:${2030.5_xmdns_docker_tag}'    sudo=${2030.5_server_sudo}   sudo_password=${2030.5_server_PWD}
    Switch connection with alias    ${curr_conn.alias}

get current time from server
    ${currtime}=    Resource.get    ${2030.5_server_Base_URL}    ${current_time_url}    expected_RC=${200}
    [Return]    ${currtime}

get 400 status code for next alarm
    ${response}=    Post To Url    ${2030.5_server_Base_URL}     /send400alarm
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}

get 400 status code for next capability
    ${response}=    Post To Url    ${2030.5_server_Base_URL}     /send400capability
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}

get 400 status code for next settings
    ${response}=    Post To Url    ${2030.5_server_Base_URL}     /send400settings
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}

get url of derstatus 700
    [Arguments]    ${device_lfdi}    ${device_derid}
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink    ${device_lfdi}    ${device_derid}
    Set test Variable    ${DERStatusLink_href}

get value of status points 700
    ${statuspoints}=    Create List     inverterStatus    operationalModeStatus
    Set Test Variable    ${statuspoints}
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}    ${statuspoints}
    Log    ${point_vals}    formatter=repr
    Set suite Variable    ${recvd_point_vals}    ${point_vals}

get value of status points 713
    ${statuspoints}=    Create List     stateOfChargeStatus
    Set Test Variable    ${statuspoints}
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}    ${statuspoints}
    Log    ${point_vals}    formatter=repr
    Set suite Variable    ${recvd_point_vals}    ${point_vals}

get value of status points 715
    ${statuspoints715}=    Create List     localControlModeStatus
    Set Test Variable    ${statuspoints715}
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}    ${statuspoints715}
    Log    ${point_vals}    formatter=repr
    Set suite Variable    ${recvd_point_vals}    ${point_vals}

Check all alarm points posted 700
    [Arguments]    ${noofalrms}
    ${point_vals}=    get LogEvent    ${LogEventLink_href}
    Length Should Be    ${point_vals}    ${noofalrms}
    [Return]    ${point_vals}

get url of LogEvent 700
    [Arguments]    ${device_lfdi}
    ${LogEventLink_href}=    Wait Until Keyword Succeeds    5x    1s    get LogEventListLink    ${device_lfdi}
    Set test Variable    ${LogEventLink_href}

get value of Alarm point 700
    ${point_vals}=    Wait Until Keyword Succeeds    15x    2s    Check all alarm points posted 700    ${2}
    Log    ${point_vals}    formatter=repr
    Set suite Variable    ${Alarm_point_vals}    ${point_vals}

fetch monitoring points and return fail or pass 700
    ${edev_recv_val}=    Get Monitoring point values    ${mup_href}
    Log    ${edev_recv_val}    formatter=repr
    Length should be    ${edev_recv_val}    ${no_of_mup}
    check if any value in received is none 700    &{edev_recv_val}
    Run keyword and continue on failure    length should be    ${edev_recv_val}    ${no_of_mup}
    ${edev_recv_val_lowerCase}=    Evaluate     {k.lower():v for k,v in ${edev_recv_val}.items()}
    log    ${edev_recv_val_lowerCase}    formatter=repr
    Set suite variable    ${mmr_recvd}    ${edev_recv_val_lowerCase}

check if any value in received is none 700
    [Arguments]    &{recvd_val}
    FOR    ${value}    IN    @{recvd_val.values()}
        should not be equal    ${value}    None
    END

Wait until mup gets posted by 2030.5client 700
    [Arguments]    ${enddevice_mRID}
    ${mup_href}=    get mup href    ${enddevice_mRID}
    Run Keyword if     '${mup_href}'=='None'    FAIL    msg=Couldn't get the url to the mirror usage point of the end device ${enddevice_mRID}
    [Return]    ${mup_href}

get the url to the Mirror usage point of the end device 700
    [Arguments]    ${enddevice_mRID}
    ${mup_href}=    Wait Until Keyword Succeeds    15x    5s    Wait until mup gets posted by 2030.5client    ${enddevice_mRID}
    Set Test Variable    ${mup_href}

get all Monitoring Point values of the end device 700
    Wait Until Keyword Succeeds    22x    5s    fetch monitoring points and return fail or pass 700

get url of dersettings 700
    [Arguments]    ${device_lfdi}    ${device_derid}
    ${DERSettingsLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERSettingsLink    ${device_lfdi}    ${device_derid}
    Set test Variable    ${DERSettingsLink_href}

get all values of settings 700
    ${point_vals}=    Wait Until Keyword Succeeds    5x    1s    get DERSettings    ${DERSettingsLink_href}
    Log    ${point_vals}    formatter=repr

get url of dercapabilities 700
     [Arguments]    ${device_lfdi}    ${device_derid}
    ${DERCapabilitiesLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERCapabilitiesLink    ${device_lfdi}    ${device_derid}
    Set test Variable    ${DERCapabilitiesLink_href}

get all values of capabilities 700
    ${point_vals}=    Wait Until Keyword Succeeds    5x    1s    get DERCapabilities    ${DERCapabilitiesLink_href}
    Log    ${point_vals}    formatter=repr

Set 2030.5 server DNS hostname
    Set public DNS Hostname    ${2030.5_server_DNS}    ${2030.5_ip}

post host header
    &{params}=    Create Dictionary    host=${2030.5_server_DNS}:${2030.5_port_TLS}
    ${ret}=    Resource.post    ${2030.5_server_Base_URL}    ${2030.5_hostheader}   params=${params}
    ${ret}=    Convert String To Json    ${ret}
    ${value}=    Get From Dictionary    ${ret}    RequiredHostname
    should be equal    ${value}    ${2030.5_server_DNS}:${2030.5_port_TLS}

check host header
    ${ret}=    Resource.get    ${2030.5_server_Base_URL}    ${2030.5_hostheader}
    ${ret}=    Convert String To Json    ${ret}
    ${RequiredHostname}=    Get From Dictionary    ${ret}    RequiredHostname
    ${hostNameMissing}=    Get From Dictionary    ${ret}    hostNameMissing
    should be equal    ${RequiredHostname}    ${2030.5_server_DNS}:${2030.5_port_TLS}
    should be equal    ${hostNameMissing}    ${FALSE}

Avoid HREF in DeviceCapability
    &{params}=    Create Dictionary    href=DeviceCapability
    ${ret}=    Resource.post    ${2030.5_server_Base_URL}    ${2030.5_avoidHref}   params=${params}
    ${ret}=    Convert String To Json    ${ret}
    ${value}=    Get From Dictionary    ${ret}    avoidHref
    should be equal    ${value}[0]    DeviceCapability

Set mup href with hostname
    &{params}=    Create Dictionary    tablename=DeviceCapability    column=MirrorUsagePointListLink    searchColumn=@href    searchvalue=/dcap    value=${2030.5_server_DNS_URL}/mup
    ${ret}=    Resource.post    ${2030.5_server_Base_URL}    ${2030.5_modifyValue}   params=${params}

get device information
    [Arguments]    ${uri}
    ${dev_info}=    Resource.get    ${2030.5_server_Base_URL}    ${uri}    expected_RC=${200}
    Log    ${dev_info}
    # Element Text Should Be    ${deviceinfo}    2        ./DRLCCapabilities_averageEnergy_multiplier
    ${element}=    Get Element Text    ${dev_info}    ./mfModel
    Should Not be Equal    ${element}    None
    [Return]    ${dev_info}

Add Schedule controls
    [Arguments]    ${dbconfig}    ${startsIn}=${0}
    ${location}=     Set interval_start in dbconfig    ${dbconfig}    ${startsIn}
    Configure 2030.5 server    ${location}

get 404 status code for next get mup
    ${response}=    Post To Url    ${2030.5_server_Base_URL}     /send404getMUP
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}

get 404 status code for next post mup
    ${response}=    Post To Url    ${2030.5_server_Base_URL}     /send404postMUP
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}

get 404 status code for next post mmr
    ${response}=    Post To Url    ${2030.5_server_Base_URL}     /send404postMMR
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}

get 403 status code for next post mup
    ${response}=    Post To Url    ${2030.5_server_Base_URL}     /send403postMUP
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}

get 403 status code for next post mmr
    ${response}=    Post To Url    ${2030.5_server_Base_URL}     /send403postMMR
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}

get 400 status code for next post mup
    ${response}=    Post To Url    ${2030.5_server_Base_URL}     /send400postMUP
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}

get 400 status code for next post mmr
    ${response}=    Post To Url    ${2030.5_server_Base_URL}     /send400postMMR
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}


Schedule controls in server db file
    [Arguments]    ${fileloc}    ${offset}=${0}
    ${location}=     Set interval_start in dbconfig    ${fileloc}    ${offset}
    Configure 2030.5 server    ${location}
    Set test variable    ${controloffset}    ${offset}

Schedule controls in server db file for start time and duration
    [Arguments]    ${fileloc}    ${offset}=${0}    ${duration}=${60}
    ${location}=     Set interval_start and duration in dbconfig    ${fileloc}    ${offset}    ${duration}
    Configure 2030.5 server    ${location}
    Set test variable    ${controloffset}    ${offset}

addResourceException
    [Arguments]    ${partialresources}=None    ${timeoutresources}=None
    ${nn}=    Set variable    None
    IF    "${partialresources}" != "${nn}"
        ${response}=    Post To Url    http://${2030.5_ip}:${2030.5_port}     /addResourceException?partial=${partialresources}
    END
    IF    "${timeoutresources}" != "${nn}"
        ${response}=    Post To Url    http://${2030.5_ip}:${2030.5_port}     /addResourceException?timeout=${timeoutresources}
    END    

removeResourceException
    [Arguments]    ${partialresources}=None    ${timeoutresources}=None
    ${nn}=    Set variable    None
    IF    "${partialresources}" != "${nn}"
        ${response}=    Post To Url    http://${2030.5_ip}:${2030.5_port}     /removeResourceException?partial=${partialresources}
    END
    IF    "${timeoutresources}" != "${nn}"
        ${response}=    Post To Url    http://${2030.5_ip}:${2030.5_port}     /removeResourceException?timeout=${timeoutresources}    
    END   

get http close count
    ${response}=    Get From Url    http://${2030.5_ip}:${2030.5_port}    /getCloseCount  
    Log    ${response.content}  
    ${count}=    Convert To Integer    ${response.content}
    [Return]    ${count}

delete Element 
    [Arguments]      ${get_href}    ${urlname}    ${currenthref}    
    &{params}=    Create Dictionary    href=${get_href}    name=${urlname}    currhref=${currenthref}
    ${response}=   Get From Url    http://${2030.5_ip}:${2030.5_port}    /deleteElement     params=${params}

get post mup href from device lfdi
    [Arguments]      ${lfdi}
    ${response}=    Get From Url    http://${2030.5_ip}:${2030.5_port}    /mup
    Log      ${response.content}
    ${response}=    Parse XML     ${response.content}
    Log     ${response}
    ${mup}=         Get Element     ${response.content}    //MirrorUsagePoint[deviceLFDI=${lfdi}]
    ${muphref}=     Get Element Attribute    ${mup}    href
    [Return]        ${muphref}

Der Discovery Verify Capability
    [Arguments]     ${lfdi}    ${der_href}    ${cap_elem}    ${cap_value}
    ${DERCapabilitiesLink_href}=      get DERCapabilities DER Discovery    ${lfdi}    ${der_href}
    Log         ${DERCapabilitiesLink_href}
    Set test Variable    ${DERCapabilitiesLink_href}
    # Sleep    10s
    ${capabilityvalue}=     get Der capabilities    ${DERCapabilitiesLink_href}    rtgMaxA
    Should Be Equal As Numbers         ${capabilityvalue}     ${cap_value}     

Der Discovery Verify Settings
    [Arguments]     ${lfdi}    ${der_href}    ${stg_elem}    ${stg_value}
    ${DERSettingsLink_href}=       get DERSettingsLink DER Discovery      ${lfdi}     ${der_href}
    Set test Variable    ${DERSettingsLink_href}
    ${settingvalue}=    get Der settings    ${DERSettingsLink_href}    ${stg_elem}   
    Log    ${DERSettingsLink_href}
    Should Be Equal As Numbers      ${settingvalue}    ${stg_value}

Der Discovery Verify Status
    [Arguments]     ${lfdi}    ${der_href}    ${sts_elem}    ${sts_value}
    ${DERStatusesLink_href}=        get DERStatusLink DER Discovery     ${lfdi}    ${der_href}
    Set test Variable    ${DERStatusesLink_href}
    Log      ${DERStatusesLink_href}
    ${statusvalue}=    get Der statuses  ${DERStatusesLink_href}    ${sts_elem} 
    Should Be Equal As Numbers    ${statusvalue}    ${sts_value}

Add Rejected Connection Point Id in CSIPAUS Database
    [Arguments]    ${connectionPointId}
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${params}=    Convert String to JSON    {"ID":"${connectionPointId}"}
    Resource.post    ${2030.5_server_Base_URL}    ${2030.5_post_AddRejectedConnectionPoint_URL}    ${headers}    params=${params}    expected_RC=${200}

Remove Rejected Connection Point Id in CSIPAUS Database
    [Arguments]    ${connectionPointId}
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${params}=    Convert String to JSON    {"ID":"${connectionPointId}"}
    Resource.post    ${2030.5_server_Base_URL}    ${2030.5_post_RemoveRejectedConnectionPoint_URL}    ${headers}    params=${params}    expected_RC=${200}

Remove All Rejected Connection Point Ids from CSIPAUS Database
    &{headers}=    Create Dictionary    Content-Type=application/json
    Resource.post    ${2030.5_server_Base_URL}    ${2030.5_post_RemoveAllRejConnectionPointID_URL}    ${headers}    expected_RC=${200}

Set Response Body For Href
    [Arguments]     ${href}    ${http_method}    ${xml_body}
    ${xml_content}=    OS.Get file    ${xml_body}
    &{headers}=    Create Dictionary    Content-Type=application/xml
    ${params}=    Create Dictionary    method=${http_method}    rc=${200}    href=${href}
    Resource.post    ${2030.5_server_Base_URL}    /setResponseForUrl    ${headers}    body=${xml_content}    params=${params}     expected_RC=${200}

Set 503 response for FSA list in server
    &{headers}=    Create Dictionary    Content-Type=application/xml
    ${params}=    Create Dictionary      status=block
    Resource.post      ${2030.5_server_Base_URL}       /fsaresperror      params=${params}        expected_RC=${200}

Get old process id
    [Arguments]    ${process_test}
    ${old_pid}=     Get process pid     ${process_test}
    Set Test Variable       ${old_pid}

Set Response String For Href
    [Arguments]     ${href}    ${http_method}    ${xml_content}
    &{headers}=    Create Dictionary    Content-Type=application/xml
    ${params}=    Create Dictionary    method=${http_method}    rc=${200}    href=${href}
    Resource.post    ${2030.5_server_Base_URL}    /setResponseForUrl    ${headers}    body=${xml_content}    params=${params}     expected_RC=${200}

Set 2030.5 ip and broker ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    ${sunspec_simulator_ip}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}  

Set 2030.5 ip and broker ip in configuration file for portforwarding
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_portforwarding}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    ${sunspec_simulator_ip}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}  

Set 2030.5 ip and modbus ip in configuration file for portforwarding
    [Arguments]    ${configfilelocation}    ${Modbus_Displayname}=Node_1
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_portforwarding}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${Modbus_simulator_ip}    Type    IP    Node    DisplayName     ${Modbus_Displayname}
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set interval_start as epoc and duration in dbconfig
    [Arguments]    ${configfilelocation}    ${epoc_time}=${0}    ${offset}=&{0}    ${duration}=${60}
    ${epoc_time}=    convert to Number     ${epoc_time}
    ${epoc_time}=    evaluate    ${epoc_time}+${offset}
    ${epoc_time}=    convert to Integer    ${epoc_time}
    set test variable    ${controlstarttime}    ${epoc_time}
    ${epoc_time}=    convert to String    ${epoc_time}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    interval_start    ${epoc_time}
    Should be equal    ${changed}    ${TRUE}
    ${duration}=    convert to String    ${duration}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    interval_duration    ${duration}
    Should be equal    ${changed}    ${TRUE}
    set test variable    ${modified_dbConfig_location}    ${modifiedConfiglocation}
    [Return]    ${modifiedConfiglocation}

Schedule controls in server db file for start time in epoc and duration
    [Arguments]    ${fileloc}    ${epoc_time}=${0}    ${offset}=&{0}     ${duration}=${60}
    ${location}=     Set interval_start as epoc and duration in dbconfig    ${fileloc}    ${epoc_time}    ${offset}    ${duration}
    Configure 2030.5 server    ${location}
    Set test variable    ${controloffset}    ${epoc_time}  

Get ControlList Name From Server Config     
    [Arguments]     ${db_srv_ScheduleControl_OpModFixedW_1}     
    ${input_string}=       get Tag Value In Config    ${db_srv_ScheduleControl_OpModFixedW_1}    href
    ${parts}=     Split String    ${input_string}    /
    ${control_list_Name}=    Set Variable    ${parts[2]}
    [Return]     ${control_list_Name}

Modify the Control Value On Existing Control
    [Arguments]     ${ctrl_list}        ${mrid}     ${res_key}    ${res_value}     
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${params}=    Convert String to JSON    {"controllist":"${ctrl_list}","mrid":"${mrid}"}
    ${json_body}=    Convert String to JSON    {"${res_key}":"${res_value}"}
    Resource.post    ${2030.5_server_Base_URL}    ${2030.5_editcontolbase_URL}    ${headers}    json_body=${json_body}    params=${params}    expected_RC=${204}

Modify the Multiple Control Values On Existing Control
    [Arguments]     ${ctrl_list}        ${mrid}     ${res_data}     
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${params}=    Convert String to JSON    {"controllist":"${ctrl_list}","mrid":"${mrid}"}
    Log    ${res_data}
    # ${json_body}=    Convert to JSON    ${res_data}
    Resource.post    ${2030.5_server_Base_URL}    ${2030.5_editcontolbase_URL}    ${headers}    json_body=${res_data}    params=${params}    expected_RC=${204}


Set responseRequired in dbconfig
    [Arguments]    ${configfilelocation}    ${responseReq}="07"
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    responseRequired    ${responseReq}
    Should be equal    ${changed}    ${TRUE}
    set test variable    ${modified_dbConfig_location}    ${modifiedConfiglocation}
    [Return]    ${modifiedConfiglocation}

change ResponseRequired Tag value for controls in server db file
    [Arguments]    ${fileloc}    ${responseRequiredValue}="07"
    ${location}=     Set responseRequired in dbconfig    ${fileloc}    ${responseRequiredValue}
    [Return]    ${modified_dbConfig_location}
    # Set test variable    ${updatedServerConfigLocation}    ${location}

resource count should be
    [Arguments]    ${resource}    ${numb}
    ${pollCount}=    Get pollcount of resource    ${resource}
    ${pollCount}=          Convert To Integer    ${pollCount}
    Should Be Equal As Integers    ${pollCount}    ${numb}
get command response and creationtime from 2030 server
   ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}     /rsps/schedule/rsp
   ${resp_root} = 	Parse XML 	${resp.content}
   Should Be Equal 	${resp_root.tag} 	DERControlResponse
   ${elem} = 	Get Elements 	${resp_root} 	.//Response
   &{commandresponse}=   Create Dictionary
   FOR    ${element}    IN    @{elem}
       ${status} = 	Get Element Text 	${element} 	status     
       ${createdDateTime}=     Get Element Text 	${element} 	createdDateTime
       Set To Dictionary     ${commandresponse}    ${status}=${createdDateTime}
   END
   [Return]    ${commandresponse}

get command default response and creationtime from 2030 server
   ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}     /rsps/def/rsp?mode=default
   ${resp_root} = 	Parse XML 	${resp.content}
   Should Be Equal 	${resp_root.tag} 	DefaultDERControlResponse 
   ${elem} = 	Get Elements 	${resp_root} 	.//Response
   &{commandresponse}=   Create Dictionary
   FOR    ${element}    IN    @{elem}
       ${status} = 	Get Element Text 	${element} 	status     
       ${createdDateTime}=     Get Element Text 	${element} 	createdDateTime
       Set To Dictionary     ${commandresponse}    ${status}=${createdDateTime}
   END
   [Return]    ${commandresponse}

Check for any of the schedule control status
    [Arguments]    ${list_of_ctrlstatusdict}    @{keys_to_check}
    ${key_found}=    Set Variable    False
    FOR    ${key}    IN    @{keys_to_check}
        FOR    ${dict}    IN    @{list_of_ctrlstatusdict}
            ${keys}=     Get Dictionary Keys    ${dict}
            ${key_found}=    Set Variable If    '${key}' in ${keys}       ${True}    ${key_found}
            Exit For Loop If    ${key_found} == True
        END
        Exit For Loop If    ${key_found} == True
    END
    Run Keyword If    not ${key_found}    Fail    Keys '${keys_to_check}' not found in any of the control response.

Should Contain Client Schedule Response
   [Arguments]    ${response_code}
   ${responsedict}=    get command response and creationtime from 2030 server
   Dictionary Should Contain Key    ${responsedict}    ${response_code}
   Set Test Variable    ${schedulerespdict}    ${responsedict}

Should Contain Client default Response
   [Arguments]    ${response_code}
   ${responsedict}=    get command default response and creationtime from 2030 server
   Dictionary Should Contain Key    ${responsedict}    ${response_code}
   ${value}    Get From Dictionary    ${responsedict}    ${response_code}
   Set Test Variable    ${resptime}    ${value}

#these below keyword is intended to simulate the offline behaviour in KIOPassthrough server when external server goes down by returning 503 
Set 2030 Server Service Unavailable
    ${response}=    Post To Url    ${2030.5_server_Base_URL}     /setServiceMode?available=0
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}       #url sets all further post/get requests other than 8081 will have response code 503

Set 2030 Server Service Available
    ${response}=    Post To Url    ${2030.5_server_Base_URL}     /setServiceMode?available=1
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}