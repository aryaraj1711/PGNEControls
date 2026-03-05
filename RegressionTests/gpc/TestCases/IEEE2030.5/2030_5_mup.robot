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
${config_mup_RoleFlags_isMirror}                        ${2030.5FilesDir}/2030_5_RoleFlags_isMirror.xml
${config_2030_5_PostMMR_Quality}                        ${2030.5FilesDir}/2030_5_PostMMR_Quality.xml
${config_sunspec_PostMMR_Quality}                       ${2030.5FilesDir}/dev_map_mmr_quality.xml

${config_2030_5_direct_SingleMup}                       ${2030.5FilesDir}/2030_5_MultipleMup_DirectClient_SingleMup.xml
${config_2030_5_direct_MultipleMup}                     ${2030.5FilesDir}/2030_5_MultipleMup_DirectClient_MultipleMup.xml
${config_2030_5_Aggregator_SingleMup}                   ${2030.5FilesDir}/2030_5_MultipleMup_Aggregator_SingleMup.xml
${config_2030_5_Aggregator_MultipleMup}                 ${2030.5FilesDir}/2030_5_MultipleMup_Aggregator_MultipleMup.xml

${config_2030_5_direct_PostMMR_ValidQuality}            ${2030.5FilesDir}/2030_5_MultipleMup_DirectClient_MultipleMup_ValidQuality.xml
${config_2030_5_direct_PostMMR_AnyQuality}              ${2030.5FilesDir}/2030_5_MultipleMup_DirectClient_MultipleMup_AnyQuality.xml

${db_config_direct_client_mup}                          ${serverdbDir}/2030_5_direct_client_mup.xml
${db_config_Aggregator_client_mup}                      ${serverdbDir}/2030_5_aggregator_client_mup.xml

${config_2030_5_emptymuplist}                           ${2030.5FilesDir}/2030_5_emptymuplist.xml
${xmlbody_emptymuplist}                                 ${serverdbDir}/2030_5_xmlbody_emptymuplist.xml

${sunspecConfig_db_blank}                               ${2030.5FilesDir}/dev_map_700Series.xml

${edev_mRID}    4C884AF7D73CF6540074ADBBB544B14D
${function_mrid}    4B7D35BAEFA28BA6A88E0A94C19F0AC5

${2030_mmrcount_unlimited}      ${2030.5FilesDir}/2030_5_multiple_mmrpost_unlimited.xml
${2030_mmrcount_2}      ${2030.5FilesDir}/2030_5_multiple_mmrpost_2.xml
${2030_mmrcount_3}      ${2030.5FilesDir}/2030_5_multiple_mmrpost_3.xml
${2030_mmrcount_1}      ${2030.5FilesDir}/2030_5_multiple_mmrpost_1.xml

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
    ${readings}=    Resource.get    ${2030.5_server_Base_URL}    /readings    params=${params}    expected_RC=${200}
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
    ${readings}=    Resource.get    ${2030.5_server_Base_URL}    /readings    params=${params}    expected_RC=${200}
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

Ieee2030.5-DirectClient-RoleFlags-isMirror
    [Documentation]    = AT-GPC-2030.5-1 =      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set roleflag in configuration file    ${test_config_file}    1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${roleFlag}=    get mup roleFlag
    should be equal   ${roleFlag}    0001

Ieee2030.5-DirectClient-RoleFlags-isPremisesAggregationPoint
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set roleflag in configuration file    ${test_config_file}    2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${roleFlag}=    get mup roleFlag
    should be equal   ${roleFlag}    0002

Ieee2030.5-DirectClient-RoleFlags-isPEV
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set roleflag in configuration file    ${test_config_file}    4
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${roleFlag}=    get mup roleFlag
    should be equal   ${roleFlag}    0004

Ieee2030.5-DirectClient-RoleFlags-isDER
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set roleflag in configuration file    ${test_config_file}    8
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${roleFlag}=    get mup roleFlag
    should be equal   ${roleFlag}    0008

Ieee2030.5-DirectClient-RoleFlags-isRevenueQuality
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set roleflag in configuration file    ${test_config_file}    16
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${roleFlag}=    get mup roleFlag
    should be equal   ${roleFlag}    0010

Ieee2030.5-DirectClient-RoleFlags-isDC
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set roleflag in configuration file    ${test_config_file}    32
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${roleFlag}=    get mup roleFlag
    should be equal   ${roleFlag}    0020

Ieee2030.5-DirectClient-RoleFlags-isSubmeter
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set roleflag in configuration file    ${test_config_file}    64
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${roleFlag}=    get mup roleFlag
    should be equal   ${roleFlag}    0040

Ieee2030.5-DirectClient-ServiceCategoryKind-Electricity
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set ServiceCategoryKind in configuration file    ${test_config_file}    0
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ServiceCategoryKind}=    get mup ServiceCategoryKind
    should be equal   ${ServiceCategoryKind}    0

Ieee2030.5-DirectClient-ServiceCategoryKind-Gas
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set ServiceCategoryKind in configuration file    ${test_config_file}    1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ServiceCategoryKind}=    get mup ServiceCategoryKind
    should be equal   ${ServiceCategoryKind}    1

Ieee2030.5-DirectClient-ServiceCategoryKind-Water
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set ServiceCategoryKind in configuration file    ${test_config_file}    2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ServiceCategoryKind}=    get mup ServiceCategoryKind
    should be equal   ${ServiceCategoryKind}    2

Ieee2030.5-DirectClient-ServiceCategoryKind-Time
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set ServiceCategoryKind in configuration file    ${test_config_file}    3
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ServiceCategoryKind}=    get mup ServiceCategoryKind
    should be equal   ${ServiceCategoryKind}    3

Ieee2030.5-DirectClient-ServiceCategoryKind-Pressure
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set ServiceCategoryKind in configuration file    ${test_config_file}    4
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ServiceCategoryKind}=    get mup ServiceCategoryKind
    should be equal   ${ServiceCategoryKind}    4

Ieee2030.5-DirectClient-ServiceCategoryKind-Heat
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set ServiceCategoryKind in configuration file    ${test_config_file}    5
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ServiceCategoryKind}=    get mup ServiceCategoryKind
    should be equal   ${ServiceCategoryKind}    5

Ieee2030.5-DirectClient-ServiceCategoryKind-Cooling
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set ServiceCategoryKind in configuration file    ${test_config_file}    6
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${ServiceCategoryKind}=    get mup ServiceCategoryKind
    should be equal   ${ServiceCategoryKind}    6


Ieee2030.5-DirectClient-Monitor-Commodity-NotApplicable
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    0
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${0}

Ieee2030.5-DirectClient-Monitor-Commodity-ElectricitySecondaryMeteredValue
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${1}

Ieee2030.5-DirectClient-Monitor-Commodity-ElectricityPrimaryMeteredValue
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${2}

Ieee2030.5-DirectClient-Monitor-Commodity-Air
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    4
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${4}

Ieee2030.5-DirectClient-Monitor-Commodity-NaturalGas
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    7
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${7}

Ieee2030.5-DirectClient-Monitor-Commodity-Propane
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    8
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${8}

Ieee2030.5-DirectClient-Monitor-Commodity-PotableWater
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    9
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${9}

Ieee2030.5-DirectClient-Monitor-Commodity-Steam
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    10
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${10}

Ieee2030.5-DirectClient-Monitor-Commodity-WasteWater
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    11
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${11}

Ieee2030.5-DirectClient-Monitor-Commodity-HeatingFluid
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    12
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${12}

Ieee2030.5-DirectClient-Monitor-Commodity-CoolingFluid
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set commodity in configuration file    ${test_config_file}    13
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${commodity}=    get mup commodity    ${function_mrid}
    should be equal    ${commodity}    ${13}

Ieee2030.5-DirectClient-Monitor-Kind-NotApplicable
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set kind in configuration file    ${test_config_file}    0
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${kind}=    get mup kind    ${function_mrid}
    should be equal    ${kind}    ${0}

Ieee2030.5-DirectClient-Monitor-Kind-Currency
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set kind in configuration file    ${test_config_file}    3
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${kind}=    get mup kind    ${function_mrid}
    should be equal    ${kind}    ${3}

Ieee2030.5-DirectClient-Monitor-Kind-Demand
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set kind in configuration file    ${test_config_file}    8
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${kind}=    get mup kind    ${function_mrid}
    should be equal    ${kind}    ${8}

Ieee2030.5-DirectClient-Monitor-Kind-Energy
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set kind in configuration file    ${test_config_file}    12
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${kind}=    get mup kind    ${function_mrid}
    should be equal    ${kind}    ${12}

Ieee2030.5-DirectClient-Monitor-Kind-Power
    [Documentation]    = AT-GPC-2030.5-1 =
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_RoleFlags_isMirror}
    ...    AND    set kind in configuration file    ${test_config_file}    37
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    ${kind}=    get mup kind    ${function_mrid}
    should be equal    ${kind}    ${37}

Ieee2030.5-Aggregator-PostMmr-WithValidQuality-CommunicationLost
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    change value in simulator    ${1}    DA    fixed    ${0}    00 64
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Set 2030.5 ip mqtt ip and sunspec ip in configuration file    ${config_2030_5_PostMMR_Quality}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Wait Until Keyword Succeeds    5x    2s    wait till quality is 0
    ${href}=    get mup href    ${edev_mRID}
    ${point_val}=    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    10x    1s    Get Monitoring point values    ${href}    ${function_mrid}
    ${lastUpdatetime}=    get mmr lastupdatetime    ${href}    ${function_mrid}
    stop sunspec simulator
    Log    ${point_val}
    ${mrid}=    Convert To Lower Case    ${function_mrid}
    ${2030_5_value}=    Run keyword unless    ${point_val} == 'none'    Get From Dictionary    ${point_val}[1]    ${mrid}
    should be equal    ${100}    ${2030_5_value}       msg=wrong Value received in mqtt expected 100,got ${2030_5_value}

    Wait Until Keyword Succeeds    5x    2s    wait till quality is 8320
    sleep    10s
    ${lastUpdatetime_afterdisconnect}=    get mmr lastupdatetime    ${href}    ${function_mrid}
    should be equal    ${lastUpdatetime}    ${lastUpdatetime_afterdisconnect}

Ieee2030.5-Aggregator-PostMmr-WithValidQuality-ModelNotAvailableInServer
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus    ${config_sunspec_PostMMR_Quality}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Set 2030.5 ip mqtt ip and sunspec ip in configuration file    ${config_2030_5_PostMMR_Quality}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Wait Until Keyword Succeeds    5x    2s    wait till quality is 128
    ${href}=    get mup href    ${edev_mRID}
    ${point_val}=    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    10x    1s    Get Monitoring point values    ${href}    ${function_mrid}
    Log    ${point_val}
    should be equal    ${point_val}[0]    FAIL

Ieee2030.5-Aggregator-PostMmr-WithAnyQuality-CommunicationLost
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    change value in simulator    ${1}    DA    fixed    ${0}    00 64
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Set 2030.5 ip mqtt ip and sunspec ip in configuration file    ${config_2030_5_PostMMR_Quality}
    ...    AND    Set post mmr as any quality in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Wait Until Keyword Succeeds    5x    2s    wait till quality is 0
    ${href}=    get mup href    ${edev_mRID}
    ${point_val}=    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    10x    1s    Get Monitoring point values    ${href}    ${function_mrid}
    ${lastUpdatetime}=    get mmr lastupdatetime    ${href}    ${function_mrid}
    stop sunspec simulator
    Log    ${point_val}
    ${mrid}=    Convert To Lower Case    ${function_mrid}
    ${2030_5_value}=    Run keyword unless    ${point_val} == 'none'    Get From Dictionary    ${point_val}[1]    ${mrid}
    should be equal    ${100}    ${2030_5_value}       msg=wrong Value received in mqtt expected 100,got ${2030_5_value}

    Wait Until Keyword Succeeds    5x    2s    wait till quality is 8320
    sleep    10s
    ${lastUpdatetime_afterdisconnect}=    get mmr lastupdatetime    ${href}    ${function_mrid}
    should not be equal    ${lastUpdatetime}    ${lastUpdatetime_afterdisconnect}

Ieee2030.5-Aggregator-PostMmr-WithAnyQuality-ModelNotAvailableInServer
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus    ${config_sunspec_PostMMR_Quality}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Set 2030.5 ip mqtt ip and sunspec ip in configuration file    ${config_2030_5_PostMMR_Quality}
    ...    AND    Set post mmr as any quality in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Wait Until Keyword Succeeds    5x    2s    wait till quality is 128
    ${href}=    get mup href    ${edev_mRID}
    ${point_val}=    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    10x    1s    Get Monitoring point values    ${href}    ${function_mrid}
    Log    ${point_val}
    should be equal    ${point_val}[0]    PASS
    ${lastUpdatetime}=    get mmr lastupdatetime    ${href}    ${function_mrid}
    should not be empty    ${lastUpdatetime}

Ieee2030.5-DirectClient-SingleMup
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${63001}    int16_1    fixed    ${0}    04 b0
    ...    AND    change value in simulator    ${63001}    int16_2    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${63001}    int16_3    fixed    ${0}    02 38
    ...    AND    change value in simulator    ${63001}    int16_4    fixed    ${0}    08 c7
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_2030_5_direct_SingleMup}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get the url to the Mirror usage point of the end device 700    5A730E38C001AF5651202426000010C7
    ${edev_vals}=    create Dictionary

    set to Dictionary    ${edev_vals}    5a730e38c001001251222d05000010c7    ${1200}
    set to Dictionary    ${edev_vals}    5a730e38c00100135122b79f000010c7    ${30}
    set to Dictionary    ${edev_vals}    5a730e38c00100145122b7ab000010c7    ${568}
    set to Dictionary    ${edev_vals}    5a730e38c00100155122b7b1000010c7    ${2247}

    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${4}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

Ieee2030.5-DirectClient-MultipleMup
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${63001}    int16_1    fixed    ${0}    04 b0
    ...    AND    change value in simulator    ${63001}    int16_2    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${63001}    int16_3    fixed    ${0}    02 38
    ...    AND    change value in simulator    ${63001}    int16_4    fixed    ${0}    08 c7
    ...    AND    change value in simulator    ${63001}    int16_5    fixed    ${0}    00 32
    ...    AND    change value in simulator    ${63001}    uint16_1    fixed    ${0}    08 c4
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_2030_5_direct_MultipleMup}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    # sleep    5s
    get the url to the Mirror usage point of the end device 700    5A730E38C001AF5651202426000010C7
    ${edev_vals}=    create Dictionary
    set to Dictionary    ${edev_vals}    5a730e38c001001251222d05000010c7    ${1200}
    set to Dictionary    ${edev_vals}    5a730e38c00100135122b79f000010c7    ${30}
    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${2}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

    get the url to the Mirror usage point of the end device 700    5A730E38C001C1C851757C41000010C7
    ${edev_vals}=    create Dictionary
    set to Dictionary    ${edev_vals}    5a730e38c00100145175e96d000010c7    ${568}
    set to Dictionary    ${edev_vals}    5a730e38c00100155175e97a000010c7    ${2247}
    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${2}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

    get the url to the Mirror usage point of the end device 700    5A730E38C0012D4151759322000010C7
    ${edev_vals}=    create Dictionary
    set to Dictionary    ${edev_vals}    5a730e38c001001651762c41000010c7    ${50}
    set to Dictionary    ${edev_vals}    5a730e38c001001751aca2a7000010c7    ${2244}
    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${2}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

Ieee2030.5-Aggregator-MultipleEndDevice-SingleMup
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_Aggregator_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${63001}    int16_1    fixed    ${0}    04 b0
    ...    AND    change value in simulator    ${63001}    int16_2    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${63001}    int16_3    fixed    ${0}    02 38
    ...    AND    change value in simulator    ${63001}    int16_4    fixed    ${0}    08 c7
    ...    AND    change value in simulator    ${63001}    int16_5    fixed    ${0}    00 32
    ...    AND    change value in simulator    ${63001}    int16_u    fixed    ${0}    08 c4
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_2030_5_Aggregator_SingleMup}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get the url to the Mirror usage point of the end device 700    5A730E38C001AF5651BB1BFD000010C7
    ${edev_vals}=    create Dictionary
    set to Dictionary    ${edev_vals}    5a730e38c001001251bd7fdd000010c7    ${1200}
    set to Dictionary    ${edev_vals}    5a730e38c001001351bd8006000010c7    ${30}
    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${2}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

    get the url to the Mirror usage point of the end device 700    238C2A9B4002AF5651BBA090000010C7
    ${edev_vals}=    create Dictionary
    set to Dictionary    ${edev_vals}    663dc8289002001451bdff05000010c7    ${568}
    set to Dictionary    ${edev_vals}    663dc8289002001551bdff38000010c7    ${2247}
    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${2}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

    get the url to the Mirror usage point of the end device 700    15F6E6BAA003AF5651BBA68B000010C7
    ${edev_vals}=    create Dictionary
    set to Dictionary    ${edev_vals}    4b2f30e38003001751be8fb6000010c7    ${50}
    set to Dictionary    ${edev_vals}    4b2f30e38003001851be8fe6000010c7    ${2244}
    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${2}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

Ieee2030.5-Aggregator-MultipleEndDevice-MultipleMup
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_Aggregator_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${63001}    int16_1    fixed    ${0}    04 b0
    ...    AND    change value in simulator    ${63001}    int16_2    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${63001}    int16_3    fixed    ${0}    02 38
    ...    AND    change value in simulator    ${63001}    int16_4    fixed    ${0}    08 c7
    ...    AND    change value in simulator    ${63001}    int16_5    fixed    ${0}    00 32
    ...    AND    change value in simulator    ${63001}    int16_u    fixed    ${0}    08 c4

    ...    AND    change value in simulator    ${63001}    uint16_1    fixed    ${0}    00 1d
    ...    AND    change value in simulator    ${63001}    uint16_2    fixed    ${0}    00 25
    ...    AND    change value in simulator    ${63001}    uint16_3    fixed    ${0}    04 0d
    ...    AND    change value in simulator    ${63001}    uint16_4    fixed    ${0}    04 13
    ...    AND    change value in simulator    ${63001}    uint16_5    fixed    ${0}    00 83
    ...    AND    change value in simulator    ${63001}    uint16_u    fixed    ${0}    08 d3
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_2030_5_Aggregator_MultipleMup}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get the url to the Mirror usage point of the end device 700    5A730E38C001AF5651BB1BFD000010C7
    ${edev_vals}=    create Dictionary
    set to Dictionary    ${edev_vals}    5a730e38c001001251bd7fdd000010c7    ${1200}
    set to Dictionary    ${edev_vals}    5a730e38c001001351bd8006000010c7    ${30}
    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${2}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

    get the url to the Mirror usage point of the end device 700    5A730E38C001C1C851CAAC61000010C7
    ${edev_vals}=    create Dictionary
    set to Dictionary    ${edev_vals}    5a730e38c001001651cbd49e000010c7    ${29}
    set to Dictionary    ${edev_vals}    5a730e38c001001951cbd4a3000010c7    ${37}
    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${2}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

    get the url to the Mirror usage point of the end device 700    238C2A9B4002AF5651BBA090000010C7
    ${edev_vals}=    create Dictionary
    set to Dictionary    ${edev_vals}    663dc8289002001451bdff05000010c7    ${568}
    set to Dictionary    ${edev_vals}    663dc8289002001551bdff38000010c7    ${2247}
    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${2}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

    get the url to the Mirror usage point of the end device 700    663DC8289002C1C851CACB19000010C7
    ${edev_vals}=    create Dictionary
    set to Dictionary    ${edev_vals}    663dc8289002001a51cc1c7c000010c7    ${1037}
    set to Dictionary    ${edev_vals}    663dc8289002001b51cc1c8a000010c7    ${1043}
    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${2}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

    get the url to the Mirror usage point of the end device 700    15F6E6BAA003AF5651BBA68B000010C7
    ${edev_vals}=    create Dictionary
    set to Dictionary    ${edev_vals}    4b2f30e38003001751be8fb6000010c7    ${50}
    set to Dictionary    ${edev_vals}    4b2f30e38003001851be8fe6000010c7    ${2244}
    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${2}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

    get the url to the Mirror usage point of the end device 700    4B2F30E38003C1C851CADBB9000010C7
    ${edev_vals}=    create Dictionary
    set to Dictionary    ${edev_vals}    4b2f30e38003001d51cc6266000010c7    ${131}
    set to Dictionary    ${edev_vals}    4b2f30e38003001e51cc6274000010c7    ${2259}
    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${2}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

Ieee2030.5-DirectClient-MultipleMUP-PostMMR-WithValidQuality
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_2030_5_direct_PostMMR_ValidQuality}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration

    get the url to the Mirror usage point of the end device 700    5A730E38C001AF5651202426000010C7
    ${mup_1_href}=    Set Variable    ${mup_href}
    ${count_MMRPost_1}=    Get pollcount of resource    ${mup_1_href}

    get the url to the Mirror usage point of the end device 700    5A730E38C001C1C851757C41000010C7
    ${mup_2_href}=    Set Variable    ${mup_href}
    ${count_MMRPost_2}=    Get pollcount of resource    ${mup_2_href}

    get the url to the Mirror usage point of the end device 700    5A730E38C0012D4151759322000010C7
    ${mup_3_href}=    Set Variable    ${mup_href}
    ${count_MMRPost_3}=    Get pollcount of resource    ${mup_3_href}

    Should Be Equal As Numbers    ${count_MMRPost_1}    ${0}
    Should Be Equal As Numbers    ${count_MMRPost_2}    ${0}
    Should Be Equal As Numbers    ${count_MMRPost_3}    ${0}

    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    sleep    20s

    ${count_MMRPost_1}=    Get pollcount of resource    ${mup_1_href}
    Should Be Equal As Numbers    ${count_MMRPost_1}    ${2}
    ${count_MMRPost_2}=    Get pollcount of resource    ${mup_2_href}
    Should Be Equal As Numbers    ${count_MMRPost_2}    ${2}
    ${count_MMRPost_3}=    Get pollcount of resource    ${mup_3_href}
    Should Be Equal As Numbers    ${count_MMRPost_3}    ${2}

Ieee2030.5-DirectClient-MultipleMUP-PostMMR-WithAnyQuality
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_2030_5_direct_PostMMR_AnyQuality}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration

    get the url to the Mirror usage point of the end device 700    5A730E38C001AF5651202426000010C7
    ${mup_1_href}=    Set Variable    ${mup_href}
    ${count_MMRPost_1}=    Get pollcount of resource    ${mup_1_href}

    get the url to the Mirror usage point of the end device 700    5A730E38C001C1C851757C41000010C7
    ${mup_2_href}=    Set Variable    ${mup_href}
    ${count_MMRPost_2}=    Get pollcount of resource    ${mup_2_href}

    get the url to the Mirror usage point of the end device 700    5A730E38C0012D4151759322000010C7
    ${mup_3_href}=    Set Variable    ${mup_href}
    ${count_MMRPost_3}=    Get pollcount of resource    ${mup_3_href}

    Should Be Equal As Numbers    ${count_MMRPost_1}    ${2}
    Should Be Equal As Numbers    ${count_MMRPost_2}    ${2}
    Should Be Equal As Numbers    ${count_MMRPost_3}    ${2}

    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    sleep    20s

    ${count_MMRPost_1}=    Get pollcount of resource    ${mup_1_href}
    Should Be Equal As Numbers    ${count_MMRPost_1}    ${4}
    ${count_MMRPost_2}=    Get pollcount of resource    ${mup_2_href}
    Should Be Equal As Numbers    ${count_MMRPost_2}    ${4}
    ${count_MMRPost_3}=    Get pollcount of resource    ${mup_3_href}
    Should Be Equal As Numbers    ${count_MMRPost_3}    ${4}

IEEE2030.5-MMRListSupport-MMRsPerPost-Unlimited
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server     ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus      ${sunspecConfig_db_blank}   
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_mmrcount_unlimited}
    ...    AND    change value in simulator    ${101}    A    fixed    ${0}    04 b0
    ...    AND    change value in simulator    ${101}    W    fixed    ${0}    00 1e
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    sleep    5s
    ${mmr_post_count}=     Get pollcount of resource       /mup/0
    Should be Equal     ${mmr_post_count}     ${1}

    get the url to the Mirror usage point of the end device 700    5A730E38C002AF563214347D000010C7
    ${edev_vals}=    create Dictionary

    set to Dictionary    ${edev_vals}    5a730e38c002001452154a29000010c7    ${1200}
    set to Dictionary    ${edev_vals}    5a730e38c0020012521bb00a000010c7    ${30}

    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${10}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

IEEE2030.5-MMRListSupport-MMRsPerPost-SpecifyCount-3
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server     ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus      ${sunspecConfig_db_blank}   
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_mmrcount_3}
    ...    AND    change value in simulator    ${101}    A    fixed    ${0}    04 b0
    ...    AND    change value in simulator    ${101}    W    fixed    ${0}    00 1e
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    sleep    5s
    ${mmr_post_count}=     Get pollcount of resource       /mup/0
    Should be Equal     ${mmr_post_count}     ${4}

    get the url to the Mirror usage point of the end device 700    5A730E38C002AF563214347D000010C7
    ${edev_vals}=    create Dictionary

    set to Dictionary    ${edev_vals}    5a730e38c002001452154a29000010c7    ${1200}
    set to Dictionary    ${edev_vals}    5a730e38c0020012521bb00a000010c7    ${30}

    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${10}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

IEEE2030.5-MMRListSupport-MMRsPerPost-SpecifyCount-2
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server     ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus      ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${101}    A    fixed    ${0}    04 b0
    ...    AND    change value in simulator    ${101}    W    fixed    ${0}    00 1e   
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_mmrcount_2}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    sleep    5s
    ${mmr_post_count}=     Get pollcount of resource       /mup/0
    Should be Equal     ${mmr_post_count}     ${5}

    get the url to the Mirror usage point of the end device 700    5A730E38C002AF563214347D000010C7
    ${edev_vals}=    create Dictionary

    set to Dictionary    ${edev_vals}    5a730e38c002001452154a29000010c7    ${1200}
    set to Dictionary    ${edev_vals}    5a730e38c0020012521bb00a000010c7    ${30}

    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${10}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

IEEE2030.5-MMRListSupport-MMRsPerPost-SpecifyCount-1
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server     ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus      ${sunspecConfig_db_blank}   
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_mmrcount_1}
    ...    AND    change value in simulator    ${101}    A    fixed    ${0}    04 b0
    ...    AND    change value in simulator    ${101}    W    fixed    ${0}    00 1e
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    sleep    5s
    ${mmr_post_count}=     Get pollcount of resource       /mup/0
    Should be Equal     ${mmr_post_count}     ${10}

    get the url to the Mirror usage point of the end device 700    5A730E38C002AF563214347D000010C7
    ${edev_vals}=    create Dictionary

    set to Dictionary    ${edev_vals}    5a730e38c002001452154a29000010c7    ${1200}
    set to Dictionary    ${edev_vals}    5a730e38c0020012521bb00a000010c7    ${30}

    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${10}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

IEEE2030.5-EmptyMUPList
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server     ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus      ${sunspecConfig_db_blank}   
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_2030_5_emptymuplist}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    04 b0
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration

    Set Response Body For Href    /mup    GET    ${xmlbody_emptymuplist}
    Sleep    32s
    ${mmr_post_count}=    Get pollcount of resource  /mup/0
    Should Be True    ${mmr_post_count} >= 3
