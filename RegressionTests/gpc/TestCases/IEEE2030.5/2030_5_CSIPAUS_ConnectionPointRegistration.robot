*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../../../fs/GlobalResources/Resource.robot
Resource                ../../../dccp/GlobalResources/Resource.robot
Resource                Resource.robot
Resource                ../../GlobalResources/PortForwarder.robot
Library                 RequestsLibrary
Library                 Collections
Library                 XML
Library                 ../../../Libs/Utils/sunspec_utils.py
Library                 ../../../Libs/Utils/iputils.py

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections


***Keywords***

get Der capabilities
    [Arguments]    ${capability_href}    ${capability}
    ${DERCapabilities}=    Resource.get    ${2030.5_server_Base_URL}    ${DERCapabilitiesLink_href}    expected_RC=${200}
    Log     ${DERCapabilities}
    ${Dercapabilityelement}=   Get Element    ${DERCapabilities}    ./${capability}
    ${DERvalue}=       Get Element Text        ${Dercapabilityelement}     value     
    [Return]        ${DERvalue}
    

get Der settings
    [Arguments]    ${settings_href}    ${setting}
    ${DERSettings}=    Resource.get    ${2030.5_server_Base_URL}    ${DERSettingsLink_href}    expected_RC=${200}
    Log     ${DERSettings}
    ${DERSettingElement}=    Get Element    ${DERSettings}    ./${setting}
    ${DERvalue}=       Get Element Text         ${DERSettingElement}    value
    [Return]      ${DERvalue}    


get Der statuses
    [Arguments]    ${status_href}     ${status}
    ${DERStatuses}=    Resource.get    ${2030.5_server_Base_URL}    ${DERStatusesLink_href}    expected_RC=${200}
    Log     ${DERStatuses}
    ${DERStatusElement}=        Get Element     ${DERStatuses}     ./${status}
    ${DERvalue}=       Get Element Text          ${DERStatusElement}     value
    [Return]     ${DERvalue}

Wait Until Pollcount Greater Than One
    [Arguments]    ${resource}
    ${pollcount}    Get pollcount of resource    ${resource}
    FOR    ${i}    IN RANGE    7    # Check up to 5 times
        Exit For Loop If    ${pollcount} > 1
        Sleep    2s    # Wait 1 second before checking again
        ${pollcount}    Get pollcount of resource    ${resource}
    END
    Run Keyword If    ${pollcount} <= 1    Fail    Pollcount did not increase


***Variables***
 
##### Configuration Files ######
${config_csipaus_connectionPointRegistration}                           ${2030.5CsipAusFilesDir}/2030_5_CsipAus_connectionPointRegistration.xml
${config_csipaus_connectionPointDisabled}                               ${2030.5CsipAusFilesDir}/2030_5_CsipAus_connectionPointDisabled.xml
${config_csipaus_connectionPointInband}                                 ${2030.5CsipAusFilesDir}/2030_5_CsipAus_connectionPoint_InbandRegistration.xml
${config_csipaus_directEndDev_connectionPoint_Inband}                   ${2030.5CsipAusFilesDir}/2030_5_CsipAus_directEndDevice_InbandRegistration_connectionPoint.xml
${config_csipaus_aggregator_directEndDev_connectionPoint_Inband}        ${2030.5CsipAusFilesDir}/2030_5_CsipAus_aggregator_direct_EndDevice_InbandRegistration_connectionPoint.xml

###   Server Files ###
${serverConfig_csipaus_connectionPointRegistration}     ${2030.5CsipAusServerdbDir}/2030_5server_CsipAus_connectionPointRegistration.xml
${serverConfig_csipaus_connectionPoint_Inband}          ${2030.5CsipAusServerdbDir}/2030_5server_CsipAus_connectionPoint_Inband.xml
${serverConfig_csipaus_Aggregator_ConnectionPoint_Inband}          ${2030.5CsipAusServerdbDir}/2030_5server_CsipAus_Aggregator_connectionPointRegistration.xml

*** Test Cases ***

Ieee2030.5-CsipAus-DirectClient-ConnectionPointRegistration-Success
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${serverConfig_csipaus_connectionPointRegistration}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    Set 2030.5 ip    ${config_csipaus_connectionPointRegistration}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    fetch log and check Leak
    ...    AND    stop 2030.5 server
    sleep    2s
    ${count_Registration}=    Get pollcount of resource    /EndDeviceList/edev1/1/reg
    ${count_Registration}=          Convert To Integer    ${count_Registration}
    Should Be Equal As Integers    ${count_Registration}    ${1}

Ieee2030.5-CsipAus-DirectClient-ConnectionPointRegistration-FailureResponse400
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${serverConfig_csipaus_connectionPointRegistration}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    Add Rejected Connection Point Id in CSIPAUS Database    ${4005100000}         #Adding cpid for rejection, responds with 400
    ...    AND    Set 2030.5 ip    ${config_csipaus_connectionPointRegistration}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    fetch log and check Leak
    ...    AND    stop 2030.5 server
    sleep    2s
    ${count_Registration}=    Get pollcount of resource    /EndDeviceList/edev1/1/reg
    ${count_Registration}=          Convert To Integer    ${count_Registration}
    Should Be Equal As Integers    ${count_Registration}    ${0}

Ieee2030.5-CsipAus-DirectClient-ConnectionPointRegistration-Disabled
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${serverConfig_csipaus_connectionPointRegistration}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    Add Rejected Connection Point Id in CSIPAUS Database    ${4005100000}         #Adding cpid for rejection, responds with 400. If put registration tried, then responds with error 400. Since cpid is blank in configuration, put cpid should not be tried.
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip    ${config_csipaus_connectionPointDisabled}        #Blank connection point tag
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    fetch log and check Leak
    ...    AND    stop 2030.5 server
    sleep    2s
    ${count_Registration}=    Get pollcount of resource    /EndDeviceList/edev1/1/reg
    ${count_Registration}=          Convert To Integer    ${count_Registration}
    Should Be Equal As Integers    ${count_Registration}    ${1}

Ieee2030.5-CsipAus-DirectClient-ConnectionPointRegistration-InBandRegistration
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${serverConfig_csipaus_connectionPoint_Inband}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip    ${config_csipaus_connectionPointInband}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    fetch log and check Leak
    ...    AND    stop 2030.5 server
    sleep    5s

    ${count_MUP}=    Get pollcount of resource    /mup
    ${count_MUP}=          Convert To Integer    ${count_MUP}
    Should Be Equal As Integers    ${count_MUP}    ${1}

Ieee2030.5-CSIPAUS-EndDevice-ConnectionPoint
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${serverConfig_csipaus_connectionPointRegistration}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    Set 2030.5 ip    ${config_csipaus_connectionPointRegistration}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    fetch log and check Leak
    ...    AND    stop 2030.5 server
    sleep    2s
    ${count_Registration}=    Get pollcount of resource    /EndDeviceList/edev1/1/reg
    ${count_Registration}=          Convert To Integer    ${count_Registration}
    Should Be Equal As Integers    ${count_Registration}    ${1}

Ieee2030.5-CSIPAus-InbandRegistration-Enabled-DERClientNodePresent-ConnectionPointRegistrationCheck
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${serverConfig_csipaus_connectionPointRegistration}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip    ${config_csipaus_directEndDev_connectionPoint_Inband}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    fetch log and check Leak
    ...    AND    stop 2030.5 server
    sleep    2s
    ${count_Registration}=    Get pollcount of resource    /EndDeviceList/edev1/1/reg
    ${count_Registration}=    Convert To Integer    ${count_Registration}
    Log    ${count_Registration}
    Should Be Equal As integers    ${count_Registration}    ${0}    #Since Inband Enabled, registration won't be done.

    ${count_get_DerListCount}=    Get pollcount of resource    /EndDeviceList/edev1/1/der
    ${count_get_DerListCount}=    Convert To Integer    ${count_get_DerListCount}
    Log    ${count_get_DerListCount}
    Should Be Equal As integers    ${count_get_DerListCount}    ${1}    #Ensure a sub-resource under end device is polled.

Ieee2030.5-CSIPAus-InbandRegistration-Enabled-AggregatorPresent-ConnectionPointRegistrationCheck
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${serverConfig_csipaus_Aggregator_ConnectionPoint_Inband}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip    ${config_csipaus_aggregator_directEndDev_connectionPoint_Inband}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    Check for Memory Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    fetch log and check Leak
    ...    AND    stop 2030.5 server
    sleep    2s
    ${count_Registration}=    Get pollcount of resource    /EndDeviceList/edev1/edev1_edev1/reg
    ${count_Registration}=    Convert To Integer    ${count_Registration}
    Log    ${count_Registration}
    Should Be Equal As integers    ${count_Registration}    ${0}    #Since Inband Enabled, registration won't be done.

    ${count_get_DerListCount}=    Get pollcount of resource    /EndDeviceList/edev1/edev1_edev1/der
    ${count_get_DerListCount}=    Convert To Integer    ${count_get_DerListCount}
    Log    ${count_get_DerListCount}
    Should Be Equal As integers    ${count_get_DerListCount}    ${1}    #Ensure a sub-resource under end device is polled.