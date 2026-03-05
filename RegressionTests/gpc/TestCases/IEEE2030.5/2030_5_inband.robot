*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot

Documentation     Uses 2030.5 server simulator. In-band end-device registration is verified
...    by reading the simulator DB using rest API. Note: device pin config in SyncConnect
...    2030.5 client configuration is not mandatory in case of inband registration.

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

*** Variables ***

${config_xml_aggregator_inband_enabled}     ${2030.5FilesDir}/Config_inband_enabled_aggregator.xml
${config_xml_aggregator_inband_disabled}    ${2030.5FilesDir}/Config_inband_disabled_aggregator.xml
${config_xml_direct_inband_enabled}         ${2030.5FilesDir}/Config_inband_enabled_directclient.xml
${config_xml_direct_inband_disabled}        ${2030.5FilesDir}/Config_inband_disabled_directclient.xml

${db_inband}                    ${serverdbDir}/2030_5_srv_inbandtest.xml

# aggregator (aggregator node lfdi derived from certificate, end-device lfdi is user-configured)
${edev_lfdi}            406E4928158415B4C585406E4928158415B4C585
${aggregator_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5

# direct client (uses lfdi derived from certificate)
${directclient_edev_lfdi}     090b816c1eb1ae89e37be913a0db89e1e17ab3e5


#In Band Registration Test Cases Inputs
#KIOE Configs
${config_xml_Aggregator_inBandReg}                          ${2030.5FilesDir}/2030_5_aggregator_inBandEnabled.xml
${config_xml_Aggregator_inBandReg_2}                        ${2030.5FilesDir}/2030_5_aggregator_inBandEnabled_2.xml
${config_xml_DirectEndDevice_inBandReg}                     ${2030.5FilesDir}/2030_5_directEndDevice_inBandEnabled.xml

#2030.5 Server Configs
${serverConfig_inBandReg_Aggregator_Direct_Present}         ${serverdbDir}/20305_srv_inBandRegistration_AggregatorAndDirectRegistered.xml
${serverConfig_inBandReg_Aggregator_Present}                ${serverdbDir}/20305_srv_inBandRegistration_AggregatorRegistered.xml

*** Keywords ***

*** Test Cases ***
Ieee2030.5-Aggregator-ServiceDiscoveryDisabled-InbandRegistrationEnabled
    [Documentation]    Start 2030.5 server simulator without any devices added to its
    ...    end-device list. (Only dcap and end-device-list are added.). Configure
    ...    SyncConnect with aggregator node and inband registration enabled. Verify that
    ...    the configured end-device is registered by checking end-device list in simulator.
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_inband}
    ...    AND    Set 2030.5 ip in configuration file    ${config_xml_aggregator_inband_enabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop 2030.5 server

    Wait Until Keyword Succeeds    5x    2s
    ...    get Aggregator EndDevice    ${edev_lfdi}     ${aggregator_lfdi}


Ieee2030.5-Aggregator-ServiceDiscoveryDisabled-InbandRegistrationDisabled
    [Documentation]    Start 2030.5 server simulator without any devices added to its
    ...    end-device list. (Only dcap and end-device-list are added.). Configure
    ...    SyncConnect with aggregator node and inband registration disabled. Verify that
    ...    the configured end-device is not registered by checking end-device list in simulator.
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_inband}
    ...    AND    Set 2030.5 ip in configuration file    ${config_xml_aggregator_inband_disabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop 2030.5 server

    Run Keyword And Expect Error     *
    ...    get Aggregator EndDevice    ${edev_lfdi}     ${aggregator_lfdi}
    Sleep    10s
    Run Keyword And Expect Error     *
    ...    get Aggregator EndDevice    ${edev_lfdi}     ${aggregator_lfdi}

Ieee2030.5-DirectClient-ServiceDiscoveryDisabled-InbandRegistrationEnabled
    [Documentation]    Start 2030.5 server simulator without any devices added to its
    ...    end-device list. (Only dcap and end-device-list are added.). Configure
    ...    SyncConnect with direct client node and inband registration enabled. Verify that
    ...    the configured end-device is registered by checking end-device list in simulator.
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_inband}
    ...    AND    Set 2030.5 ip in configuration file    ${config_xml_direct_inband_enabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop 2030.5 server

    Wait Until Keyword Succeeds    5x    2s
    ...    get EndDevice    ${directclient_edev_lfdi}

Ieee2030.5-DirectClient-ServiceDiscoveryDisabled-InbandRegistrationDisabled
    [Documentation]    Start 2030.5 server simulator without any devices added to its
    ...    end-device list. (Only dcap and end-device-list are added.). Configure
    ...    SyncConnect with direct client node and inband registration disabled. Verify that
    ...    the configured end-device is not registered by checking end-device list in simulator.
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_inband}
    ...    AND    Set 2030.5 ip in configuration file    ${config_xml_direct_inband_disabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop 2030.5 server

    Run Keyword And Expect Error     *
    ...    get EndDevice    ${directclient_edev_lfdi}
    Sleep    10s
    Run Keyword And Expect Error     *
    ...    get EndDevice    ${directclient_edev_lfdi}

Ieee2030.5-InbandRegistration-Enabled-DerClientNode-EndDevicePresentInServer
    [Documentation]    Testing IEEE2030.5 Client Inband Registration
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${serverConfig_inBandReg_Aggregator_Direct_Present}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip in configuration file    ${config_xml_DirectEndDevice_inBandReg}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop 2030.5 server

    ${count_endDevice_RegListCount}=    Get pollcount of resource    /EndDeviceList/edevl1/1/reg
    ${count_endDevice_RegListCount}=    Convert To Integer    ${count_endDevice_RegListCount}
    Log    ${count_endDevice_RegListCount}
    Should Be Equal As integers    ${count_endDevice_RegListCount}    ${0}    #Since Inband Enabled, registration won't be done.

    ${count_endDevice_DerListCount}=    Get pollcount of resource    /EndDeviceList/edevl1/1/der
    ${count_endDevice_DerListCount}=    Convert To Integer    ${count_endDevice_DerListCount}
    Log    ${count_endDevice_DerListCount}
    Should Be Equal As integers    ${count_endDevice_DerListCount}    ${1}    #Ensure a sub-resource under end device is polled.

Ieee2030.5-InbandRegistration-Enabled-AggregatorNode-EndDevicePresentInServer
    [Documentation]    Testing IEEE2030.5 Client Inband Registration
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${serverConfig_inBandReg_Aggregator_Direct_Present}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip in configuration file    ${config_xml_Aggregator_inBandReg}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop 2030.5 server

    ${count_endDevice_RegListCount}=    Get pollcount of resource    /EndDeviceList/edevl1/2/reg
    ${count_endDevice_RegListCount}=    Convert To Integer    ${count_endDevice_RegListCount}
    Log    ${count_endDevice_RegListCount}
    Should Be Equal As integers    ${count_endDevice_RegListCount}    ${0}    #Since Inband Enabled, registration won't be done.

    ${count_endDevice_DerListCount}=    Get pollcount of resource    /EndDeviceList/edevl1/2/der
    ${count_endDevice_DerListCount}=    Convert To Integer    ${count_endDevice_DerListCount}
    Log    ${count_endDevice_DerListCount}
    Should Be Equal As integers    ${count_endDevice_DerListCount}    ${1}    #Ensure a sub-resource under end device is polled.

Ieee2030.5-InbandRegistration-Enabled-AggregatorAndDerClientPresent-AggregatorAlreadyRegistered
    [Documentation]    Testing IEEE2030.5 Client Inband Registration
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${serverConfig_inBandReg_Aggregator_Present}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip in configuration file    ${config_xml_Aggregator_inBandReg}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop 2030.5 server

    ${count_endDevice_RegListCount}=    Get pollcount of resource    /EndDeviceList/edev1/2/reg
    ${count_endDevice_RegListCount}=    Convert To Integer    ${count_endDevice_RegListCount}
    Log    ${count_endDevice_RegListCount}
    Should Be Equal As integers    ${count_endDevice_RegListCount}    ${0}    #Since Inband Enabled, registration won't be done.

    ${count_endDevice_DerListCount}=    Get pollcount of resource    /EndDeviceList/edev1/2/der
    ${count_endDevice_DerListCount}=    Convert To Integer    ${count_endDevice_DerListCount}
    Log    ${count_endDevice_DerListCount}
    Should Be Equal As integers    ${count_endDevice_DerListCount}    ${1}    #Ensure a sub-resource under end device is polled.

Ieee2030.5-InbandRegistration-Enabled-AggregatorAndDerClientsPresent-UnmatchingEndDeviceInServer
    [Documentation]    Testing IEEE2030.5 Client Inband Registration
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${serverConfig_inBandReg_Aggregator_Direct_Present}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip in configuration file    ${config_xml_Aggregator_inBandReg_2}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop 2030.5 server

    sleep    3s
    ${count_endDevice_RegListCount}=    Get pollcount of resource    /EndDeviceList/edevl1/edevl1_edev2/reg
    ${count_endDevice_RegListCount}=    Convert To Integer    ${count_endDevice_RegListCount}
    Log    ${count_endDevice_RegListCount}
    Should Be Equal As integers    ${count_endDevice_RegListCount}    ${0}    #Since Inband Enabled, registration won't be done.

    ${count_endDevice_DerListCount}=    Get pollcount of resource    /EndDeviceList/edevl1/edevl1_edev2/der
    ${count_endDevice_DerListCount}=    Convert To Integer    ${count_endDevice_DerListCount}
    Log    ${count_endDevice_DerListCount}
    Should Be Equal As integers    ${count_endDevice_DerListCount}    ${1}    #Ensure a sub-resource under end device is polled.