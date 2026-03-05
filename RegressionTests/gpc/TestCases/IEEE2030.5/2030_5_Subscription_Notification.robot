*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

*** Variables ***
${sunspecConfig_controls}            ${2030.5FilesDir}/dev_map_controls.xml

${config_Enddevice_notification}            ${2030.5FilesDir}/2030_5_Enddevice_notification.xml
${config_Fsa_Insertion_notification}            ${2030.5FilesDir}/2030_5_Fsa_Insertion_notification.xml
${config_derprogram_Insertion_notification}            ${2030.5FilesDir}/2030_5_derprogram_Insertion_notification.xml
${config_dercontrol_Insertion_notification}            ${2030.5FilesDir}/2030_5_dercontrol_Insertion_notification.xml
${config_defaultControl_updation_notification}            ${2030.5FilesDir}/2030_5_defaultControl_updation_notification.xml
${config_SubscriptionRenewalInterval-LowerLimit}            ${2030.5FilesDir}/2030_5_SubscriptionRenewalInterval-LowerLimit.xml
${config_notification_url}            ${2030.5FilesDir}/2030_5_notifi_url.xml
${config_subscription_fsaremoval}            ${2030.5FilesDir}/2030_5_subscripiton_fsaresourceremoval.xml


${db_enddevice}                    ${serverdbDir}/2030_5_srv_Aggregator_Subscribe_EndDeviceList_Insertion.xml
${db_enddevice_addedev1}           ${serverdbDir}/2030_5_srv_Aggregator_Subscribe_EndDeviceList_Insertion_edev1.xml
${db_fsa}                          ${serverdbDir}/2030_5_srv_Aggregator-Subscribe-FunctionSetAssignmentsList-Insertion.xml
${db_DerProgram}                          ${serverdbDir}/2030_5_srv_Aggregator-Subscribe-DerProgramList-Insertion.xml
${db_DerProgram_addprogram}                          ${serverdbDir}/2030_5_srv_Aggregator-Subscribe-DerProgramList-Insertion_program1.xml
${db_enddevice_addfsa1}            ${serverdbDir}/2030_5_srv_Aggregator-Subscribe-FunctionSetAssignmentsList-Insertion_fsa1.xml
${db_DerControl}                 ${serverdbDir}/2030_5_srv_Aggregator-Subscribe-DerControlList-Insertion.xml
${db_DerControl_addcontrol}                 ${serverdbDir}/2030_5_srv_Aggregator-Subscribe-DerControlList-Insertion_control1.xml
${db_defaultControls}                 ${serverdbDir}/2030_5_srv_Aggregator-Subscribe-DefaultDerControls-Updation.xml
${db_enddevice_nonhttps}                 ${serverdbDir}/2030_5_srv_Aggregator_Subscribe_EndDeviceList_Insertion_nonhttps.xml
${db_SubscriptionRenewalInterval}                 ${serverdbDir}/2030_5_srv_Aggregator_SubscriptionRenewalInterval-LowerLimit.xml
${db_subscription_fsaremoval}               ${serverdbDir}/2030_5_srv_subscription_fsaresourceremoval.xml

${not_enddevice_nonhttps}                 ${serverdbDir}/2030_nonhttps_enddevice_notification.xml

${edev_lfdi}    406E4928158415B4C585406E4928158415B4C585
${edev_derID}    1
${edevList_name}    edev1
${fsaList_name}    fsa1
${derprogramList_name}    program1
${dercontrolList_name}    Control1
${defaultcontrol_name}    1
${edev_name}     2
${DERSettingsLink}    /EndDeviceList/${edevList_name}/${edev_name}/der/${edev_derID}/derg
${SubList_name}    sub1
${Sub_end_res}    /EndDeviceList/${edevList_name}
${Sub_fsa_res}    /FunctionSetAssignmentsList/${fsaList_name}
${Sub_derprogram_res}    /DERProgramList/${derprogramList_name}
${Sub_dercontrol_res}    /DERControlList/${dercontrolList_name}
${Sub_defaultcontrol_res}    /DefaultDERControl/${defaultcontrol_name}
${notification_wrong_url_path}    /wrongPath

*** Keywords ***
get url of dersettings
    [Arguments]    ${device_lfdi}    ${device_derid}
    ${DERSettingsLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERSettingsLink From Aggregator    ${device_lfdi}    ${device_derid}
    Set test Variable    ${DERSettingsLink_href}

get value of settings points
    ${point_vals}=    Wait Until Keyword Succeeds    60x    1s    get DERSettings    ${DERSettingsLink_href}    ${settingspoints}
    Log    ${point_vals}    formatter=repr

Verify value of settings points
    [Arguments]    ${point_val}
    Run keyword and continue on failure    Dictionary Should Contain Sub Dictionary    ${recvd_point_vals}    ${point_val}

wait till subscribed
    [Arguments]    ${_SubList_name}    ${subscribedResource}
    Wait Until Keyword Succeeds    60x    1s     check if subscribed    ${_SubList_name}    ${subscribedResource}

check subscribed
    [Arguments]    ${_SubList_name}    ${subscribedResource}
    Wait Until Keyword Succeeds    60x    1s     check if not subscribed    ${_SubList_name}    ${subscribedResource}

post nonhttps notification
    ${noti}=    Parse Xml    ${not_enddevice_nonhttps}
    ${noti}=    Element To String    ${noti}
    &{headers}=    Create Dictionary    Content-Type=application/sep+xml
    Run Keyword And Expect Error    STARTS:ConnectionError    Resource.post    ${notification_url_nonhttps_baseURL}    ${notification_url_path}    ${headers}    ${noti}

post https notification
    ${noti}=    Parse Xml    ${not_enddevice_nonhttps}
    ${noti}=    Element To String    ${noti}
    &{headers}=    Create Dictionary    Content-Type=application/sep+xml
    Run Keyword And Expect Error    STARTS:SSLError: HTTPSConnectionPool    Resource.post    ${notification_url_https_baseURL}    ${notification_url_path}    ${headers}    ${noti}    timeout=10

Get subscription post count
    ${count}=    Get pollcount of resource    ${2030.5_get_Subscription_URL}/${SubList_name}
    [Return]    ${count}

post notification to wrong path
    ${noti}=    Parse Xml    ${not_enddevice_nonhttps}
    ${noti}=    Element To String    ${noti}
    &{headers}=    Create Dictionary    Content-Type=application/sep+xml
    ${msg}=    Run Keyword And Expect Error    *    post with SSL verification    ${notification_url_https_baseURL}    ${notification_wrong_url_path}    ${headers}    ${noti}    timeout=10    expected_RC=${201}
    Should Contain Any    ${msg}    !\= 201.0    Error:    ignore_case=True    msg=post failed to wrong URL

*** Test Cases ***
Ieee2030.5-Aggregator-Subscribe-EndDeviceList-Insertion
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevice}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip sunspec ip and notification url in configuration file    ${config_Enddevice_notification}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    wait till subscribed    ${SubList_name}    ${Sub_end_res}
    Configure 2030.5 server    ${db_enddevice_addedev1}
    Set Test Variable    ${DERSettingsLink_href}    ${DERSettingsLink}
    ${settingspoints}=    Create List    setESDelay
    Set Test Variable    ${settingspoints}
    get value of settings points
    ${point_val}=    Create Dictionary    setESDelay=5
    Verify value of settings points    ${point_val}


# Ieee2030.5-Aggregator-Subscribe-EndDeviceList-Updation
# Ieee2030.5-Aggregator-Subscribe-EndDeviceList-Deletion
​Ieee2030.5-Aggregator-Subscribe-FunctionSetAssignmentsList-Insertion
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_fsa}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip sunspec ip and notification url in configuration file    ${config_Fsa_Insertion_notification}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    wait till subscribed    ${SubList_name}    ${Sub_fsa_res}
    Configure 2030.5 server    ${db_enddevice_addfsa1}
    verify command is being written to point    ${126}    WinTms    fixed    ${0}    ${95}


# ​Ieee2030.5-Aggregator-Subscribe-FunctionSetAssignmentsList-Updation
# ​Ieee2030.5-Aggregator-Subscribe-FunctionSetAssignmentsList-Deletion
Ieee2030.5-Aggregator-Subscribe-DerProgramList-Insertion
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_DerProgram}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip sunspec ip and notification url in configuration file    ${config_derprogram_Insertion_notification}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    wait till subscribed    ${SubList_name}    ${Sub_derprogram_res}
    Configure 2030.5 server    ${db_DerProgram_addprogram}
    verify command is being written to point    ${126}    WinTms    fixed    ${0}    ${95}
# Ieee2030.5-Aggregator-Subscribe-DerProgramList-Updation
# Ieee2030.5-Aggregator-Subscribe-DerProgramList-Deletion
Ieee2030.5-Aggregator-Subscribe-DerControlList-Insertion
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_DerControl}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip sunspec ip and notification url in configuration file    ${config_dercontrol_Insertion_notification}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    wait till subscribed    ${SubList_name}    ${Sub_dercontrol_res}
    sleep    10s
    ${db_DerControl_addcontrol_modified}=    Set interval_start in dbconfig    ${db_DerControl_addcontrol}
    Configure 2030.5 server    ${db_DerControl_addcontrol_modified}
    # sleep    10s
    # Schedule Event    Control1    ${0}    800200005f34310b00000004000010c7    ${60}
    verify command is being written to point    ${126}    ModEna    fixed    ${0}    ${1}

# Ieee2030.5-Aggregator-Subscribe-DerControlList-Updation
# Ieee2030.5-Aggregator-Subscribe-DerControlList-Deletion
# Ieee2030.5-Aggregator-Subscribe-DefaultDerControls-Insertion
Ieee2030.5-Aggregator-Subscribe-DefaultDerControls-Updation
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultControls}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip sunspec ip and notification url in configuration file    ${config_defaultControl_updation_notification}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    wait till subscribed    ${SubList_name}    ${Sub_defaultcontrol_res}
    Update resource in 2030.5 server    ${Sub_defaultcontrol_res}    setESDelay    2
    verify command is being written to point    ${63001}    int16_4    fixed    ${0}    ${2}

# Ieee2030.5-Aggregator-Subscribe-DefaultDerControls-Deletion

Ieee2030.5-Aggregator-subscribe-nonhttpsconnection
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevice}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_Enddevice_notification}
    ...    AND    set nonhttps ip for notification    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    wait till subscribed    ${SubList_name}    ${Sub_end_res}
    Configure 2030.5 server    ${db_enddevice_addedev1}
    Set Test Variable    ${DERSettingsLink_href}    ${DERSettingsLink}
    ${settingspoints}=    Create List    setESDelay
    Set Test Variable    ${settingspoints}
    get value of settings points
    ${point_val}=    Create Dictionary    setESDelay=5
    Verify value of settings points    ${point_val}

Ieee2030.5-Aggregator-subscribe-https-attemptnonhttpsconnection
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevice_nonhttps}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip sunspec ip and notification url in configuration file    ${config_Enddevice_notification}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    wait till subscribed    ${SubList_name}    ${Sub_end_res}
    post nonhttps notification
    # Update resource in 2030.5 server    ${2030.5_get_Subscription_URL}/${SubList_name}/0    notificationURI    ${notification_url_nonhttps}
    # # Configure 2030.5 server    ${db_enddevice_addedev1}
    # Set Test Variable    ${DERSettingsLink_href}    ${DERSettingsLink}
    # ${settingspoints}=    Create List    setESDelay
    # Set Test Variable    ${settingspoints}
    # Run Keyword And Expect Error    *    get value of settings points

Ieee2030.5-Aggregator-subscribe-http-attempthttpsconnection
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevice_nonhttps}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_Enddevice_notification}
    ...    AND    set nonhttps ip for notification    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    wait till subscribed    ${SubList_name}    ${Sub_end_res}
    post https notification

Ieee2030.5-Aggregator-subscribe-https-attemptonotifytoanonconfiguredUrl
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevice_nonhttps}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip sunspec ip and notification url in configuration file    ${config_Enddevice_notification}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    wait till subscribed    ${SubList_name}    ${Sub_end_res}
    post notification to wrong path

Ieee2030.5-Aggregator-Subscription-SubscriptionRenewalInterval-LowerLimit
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_SubscriptionRenewalInterval}
    ...    AND    Set 2030.5 ip and notification url in configuration file    ${config_SubscriptionRenewalInterval-LowerLimit}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop 2030.5 server

    Sleep   3 minutes 20 seconds
    ${count}=    Get subscription post count
    ${count}=    Convert To Integer    ${count}
    Should be equal    ${count}    ${4}

Ieee2030.5-Aggregator-avoidsubscription-without-notificationurl
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevice_nonhttps}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip    ${config_notification_url}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

   check subscribed    ${SubList_name}    ${Sub_end_res}
    
Ieee2030.5-SubscriptionRenewal-ResourceRemoval-FSA
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_subscription_fsaremoval}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip    ${config_subscription_fsaremoval}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    ${oldid}=    Get process pid    sgl.hex
    Sleep    40s
    delete Element    /FunctionSetAssignmentsList    FunctionSetAssignmentsList    /FunctionSetAssignmentsList/fsalist    
    Sleep    30s
    ${newid}=    Get process pid    sgl.hex
    Should Be Equal As Numbers    ${oldid}    ${newid}
