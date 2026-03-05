*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 ../../../Libs/Utils/sunspec_utils.py
Library                 MQTTLibrary
Library                 String

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
...    AND    Apply configuration
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    MQTTLibrary.disconnect
...    AND    Close all connections

Default Tags    protocol_ieee20305sx

*** Variables ***
${config_mup_RoleFlags_isMirror}    ${2030.5FilesDir}/2030_5_RoleFlags_isMirror.xml
${config_2030_5_PostMMR_Quality}    ${2030.5FilesDir}/2030_5_PostMMR_Quality.xml
${config_sunspec_PostMMR_Quality}    ${2030.5FilesDir}/dev_map_mmr_quality.xml

${config_serverchunking_concurrentdisabled_incompletepayload}               ${2030.5FilesDir}/2030_5_ServerChunking_Concurrentdisabled_Incompletepayload.xml
${sunspec_blank}                                                            ${2030.5FilesDir}/dev_map_700Series.xml

${db_config_direct_client_mup}    ${serverdbDir}/2030_5_direct_client_mup.xml
# ${db_config_directclient_multiple_enddevice}    ${serverdbDir}/2030_5_direct_client_Multiple_EndDevice.xml
${db_chunkedtransfer_incompletepayload}           ${serverdbDir}/2030_5_srv_opModfixedW.xml

${edev_mRID}    4C884AF7D73CF6540074ADBBB544B14D
${function_mrid}    4B7D35BAEFA28BA6A88E0A94C19F0AC5

${broker_address}    ${EXT_DEV_IP}
${broker_port}    ${1883}

*** Keywords ***
Wait until mup gets posted by 2030.5client
    [Arguments]    ${enddevice_mRID}
    ${mup_href}=    get mup href    ${enddevice_mRID}
    Run Keyword if     '${mup_href}'=='None'    FAIL    msg=Couldn't get the url to the mirror usage point of the end device ${enddevice_mRID}
    [Return]    ${mup_href}

get the url to the Mirror usage point of the end device
    [Arguments]    ${enddevice_mRID}
    ${mup_href}=    Wait Until Keyword Succeeds    15x    5s    Wait until mup gets posted by 2030.5client    ${enddevice_mRID}
    Set Test Variable    ${mup_href}

get mup roleFlag
    ${roleFlag}=   Wait Until Keyword Succeeds    15x    5s    get mup parameter    roleFlags    ${edev_mRID}
    [Return]    ${roleFlag}

get mup ServiceCategoryKind
    ${roleFlag}=   Wait Until Keyword Succeeds    15x    5s    get mup parameter    serviceCategoryKind    ${edev_mRID}
    [Return]    ${roleFlag}

set roleflag in configuration file
    [Arguments]    ${configfilelocation}    ${roleflag_val}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    RoleFlags    ${roleflag_val}    Type    RoleFlags
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

set ServiceCategoryKind in configuration file
    [Arguments]    ${configfilelocation}    ${ServiceCategoryKind_val}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    ServiceCategoryKind    ${ServiceCategoryKind_val}    Type    ServiceCategoryKind
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

set kind in configuration file
    [Arguments]    ${configfilelocation}    ${Kind_val}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Kind    ${Kind_val}
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

set commodity in configuration file
    [Arguments]    ${configfilelocation}    ${commodity_val}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Commodity    ${commodity_val}
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

get mup kind
    [Arguments]    ${pointmrid}
    get the url to the Mirror usage point of the end device    ${edev_mRID}
    &{params}=    Create Dictionary    href=${mup_href}
    Set To Dictionary    ${params}    mrid=${pointmrid}
    ${readings}=    Wait Until Keyword Succeeds    4x    1s
    ...    Resource.get    ${2030.5_server_Base_URL}    /readings
    ...    params=${params}    expected_RC=${200}
    ${readings}=    Convert String To Json    ${readings}
    Log    ${readings}
    ${val_dict}=    Create Dictionary
    FOR    ${reading}    IN    @{readings}
        ${kind}=    Get From Dictionary    ${reading}    kind
        Log    ${kind}
        return from Keyword    ${kind}
    END

get mup commodity
    [Arguments]    ${pointmrid}
    get the url to the Mirror usage point of the end device    ${edev_mRID}
    &{params}=    Create Dictionary    href=${mup_href}
    Set To Dictionary    ${params}    mrid=${pointmrid}
    ${readings}=    Wait Until Keyword Succeeds    4x    1s
    ...    Resource.get    ${2030.5_server_Base_URL}    /readings
    ...    params=${params}    expected_RC=${200}
    ${readings}=    Convert String To Json    ${readings}
    Log    ${readings}
    ${val_dict}=    Create Dictionary
    FOR    ${reading}    IN    @{readings}
        ${commodity}=    Get From Dictionary    ${reading}    commodity
        Log    ${commodity}
        return from Keyword    ${commodity}
    END

wait till quality is ${quality}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=pub/monitor  qos=${0}  timeout=${0}    limit=${1}
    Wait Until Keyword Succeeds    10x    2s    Length should be    ${recvdMsg}    ${1}
    MQTTLibrary.UnSubscribe    topic=pub/monitor
    Log    ${recvdMsg}   repr=True
    ${msg}=    evaluate    json.loads('''${recvdMsg}[-1]''')    json
    ${GENPOINT}=    Get From Dictionary    ${msg}    GENPOINT
    ${msg_val}=    Get From Dictionary    ${GENPOINT}[0]    Value
    ${qulty_val}=    Get From Dictionary    ${GENPOINT}[0]    Quality
    ${qulty_val}=    Convert to string    ${qulty_val}
    should be equal    ${quality}    ${qulty_val}


*** Test Cases ***

Ieee2030.5-DirectClient-TransferEncoding-Chunked-ChunkSize-5
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${5}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set roleflag in configuration file    ${test_config_file}    1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${roleFlag}=    get mup roleFlag
    should be equal   ${roleFlag}    0001

Ieee2030.5-DirectClient-TransferEncoding-Chunked-ChunkSize-6
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${6}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set roleflag in configuration file    ${test_config_file}    2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${roleFlag}=    get mup roleFlag
    should be equal   ${roleFlag}    0002

Ieee2030.5-DirectClient-TransferEncoding-Chunked-ChunkSize-7
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${7}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set roleflag in configuration file    ${test_config_file}    4
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${roleFlag}=    get mup roleFlag
    should be equal   ${roleFlag}    0004

Ieee2030.5-DirectClient-TransferEncoding-Chunked-ChunkSize-8
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${8}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set roleflag in configuration file    ${test_config_file}    8
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${roleFlag}=    get mup roleFlag
    should be equal   ${roleFlag}    0008

Ieee2030.5-DirectClient-TransferEncoding-Chunked-ChunkSize-9
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${9}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set roleflag in configuration file    ${test_config_file}    16
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${roleFlag}=    get mup roleFlag
    should be equal   ${roleFlag}    0010

Ieee2030.5-DirectClient-TransferEncoding-Chunked-ChunkSize-10
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${10}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set roleflag in configuration file    ${test_config_file}    32
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${roleFlag}=    get mup roleFlag
    should be equal   ${roleFlag}    0020

Ieee2030.5-DirectClient-TransferEncoding-Chunked-ChunkSize-50
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${50}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set roleflag in configuration file    ${test_config_file}    64
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${roleFlag}=    get mup roleFlag
    should be equal   ${roleFlag}    0040

Ieee2030.5-DirectClient-TransferEncoding-Chunked-ChunkSize-100
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set ServiceCategoryKind in configuration file    ${test_config_file}    0
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ServiceCategoryKind}=    get mup ServiceCategoryKind
    should be equal   ${ServiceCategoryKind}    0

Ieee2030.5-DirectClient-Chunking-ServiceCategoryKind-Gas
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set ServiceCategoryKind in configuration file    ${test_config_file}    1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ServiceCategoryKind}=    get mup ServiceCategoryKind
    should be equal   ${ServiceCategoryKind}    1

Ieee2030.5-DirectClient-Chunking-ServiceCategoryKind-Water
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set ServiceCategoryKind in configuration file    ${test_config_file}    2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ServiceCategoryKind}=    get mup ServiceCategoryKind
    should be equal   ${ServiceCategoryKind}    2

Ieee2030.5-DirectClient-Chunking-ServiceCategoryKind-Time
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set ServiceCategoryKind in configuration file    ${test_config_file}    3
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ServiceCategoryKind}=    get mup ServiceCategoryKind
    should be equal   ${ServiceCategoryKind}    3

Ieee2030.5-DirectClient-Chunking-ServiceCategoryKind-Pressure
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set ServiceCategoryKind in configuration file    ${test_config_file}    4
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ServiceCategoryKind}=    get mup ServiceCategoryKind
    should be equal   ${ServiceCategoryKind}    4

Ieee2030.5-DirectClient-Chunking-ServiceCategoryKind-Heat
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set ServiceCategoryKind in configuration file    ${test_config_file}    5
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ServiceCategoryKind}=    get mup ServiceCategoryKind
    should be equal   ${ServiceCategoryKind}    5

Ieee2030.5-DirectClient-Chunking-ServiceCategoryKind-Cooling
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set ServiceCategoryKind in configuration file    ${test_config_file}    6
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ServiceCategoryKind}=    get mup ServiceCategoryKind
    should be equal   ${ServiceCategoryKind}    6


Ieee2030.5-DirectClient-Chunking-Monitor-Commodity-NotApplicable
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    0
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${0}

Ieee2030.5-DirectClient-Chunking-Monitor-Commodity-ElectricitySecondaryMeteredValue
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${1}

Ieee2030.5-DirectClient-Chunking-Monitor-Commodity-ElectricityPrimaryMeteredValue
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${2}

Ieee2030.5-DirectClient-Chunking-Monitor-Commodity-Air
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    4
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${4}

Ieee2030.5-DirectClient-Chunking-Monitor-Commodity-NaturalGas
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    7
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${7}

Ieee2030.5-DirectClient-Chunking-Monitor-Commodity-Propane
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    8
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${8}

Ieee2030.5-DirectClient-Chunking-Monitor-Commodity-PotableWater
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    9
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${9}

Ieee2030.5-DirectClient-Chunking-Monitor-Commodity-Steam
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    10
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${10}

Ieee2030.5-DirectClient-Chunking-Monitor-Commodity-WasteWater
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    11
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${11}

Ieee2030.5-DirectClient-Chunking-Monitor-Commodity-HeatingFluid
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    12
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${12}

Ieee2030.5-DirectClient-Chunking-Monitor-Commodity-CoolingFluid
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    13
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${13}

Ieee2030.5-DirectClient-Chunking-Monitor-Kind-NotApplicable
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set kind in configuration file    ${test_config_file}    0
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${kind}=    get mup kind    ${function_mrid}
    should be equal    ${kind}    ${0}

Ieee2030.5-DirectClient-Chunking-Monitor-Kind-Currency
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set kind in configuration file    ${test_config_file}    3
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${kind}=    get mup kind    ${function_mrid}
    should be equal    ${kind}    ${3}

Ieee2030.5-DirectClient-Chunking-Monitor-Kind-Demand
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set kind in configuration file    ${test_config_file}    8
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${kind}=    get mup kind    ${function_mrid}
    should be equal    ${kind}    ${8}

Ieee2030.5-DirectClient-Chunking-Monitor-Kind-Energy
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set kind in configuration file    ${test_config_file}    12
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${kind}=    get mup kind    ${function_mrid}
    should be equal    ${kind}    ${12}

Ieee2030.5-DirectClient-Chunking-Monitor-Kind-Power
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${100}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set kind in configuration file    ${test_config_file}    37
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${kind}=    get mup kind    ${function_mrid}
    should be equal    ${kind}    ${37}

Ieee2030.5-ConcurrentDisabled-ConnectionClose-ServerChunking-IncompletePayload
   [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    enableChunking=${2}    nonPersistant=${50}
    ...    AND    Configure 2030.5 server    ${db_chunkedtransfer_incompletepayload}
    ...    AND    Initial setup sunspec modbus    ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_serverchunking_concurrentdisabled_incompletepayload}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    
    verify command is being written to point    ${121}    WMax     fixed       ${0}     ${95}
    


