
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
 
${lfdi1}                                              090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5
${lfdi2}                                              5228B8F2DD9FE293DEA6DC952BACB96D8070B6EC
${lfdi3}                                              F209D268CD64A89AD0B14CC299724BEAC6F04C71
${Der1_href}                                          /EndDeviceList/edev1/1/der/1
${Der2_href}                                          /EndDeviceList/edev1/1/der/2
${Der3_href}                                          /EndDeviceList/edev1/1/der/3
${Dev2_Der1_href}                                     /EndDeviceList/edev1/2/der/1
${Dev2_Der2_href}                                     /EndDeviceList/edev1/2/der/2
${Dev2_Der3_href}                                     /EndDeviceList/edev1/2/der/3
${Dev3_Der1_href}                                     /EndDeviceList/edev1/1/der/1
${Dev3_Der2_href}                                     /EndDeviceList/edev1/1/der/2
${Dev3_Der3_href}                                     /EndDeviceList/edev1/1/der/3
${deridobjects_conf}                                  ${2030.5FilesDir}/2030_5_deridobjects_derdiscovery.xml
${aggr_deridobjects_conf}                             ${2030.5FilesDir}/2030_5_aggregator_deridobjects_derdiscovery.xml
${deridobjects_conf2}                                 ${2030.5FilesDir}/2030_5_deridobjects_partialmatch_derdiscovery.xml
${aggr_deridobjects_conf2}                            ${2030.5FilesDir}/2030_5_aggregator_deridobjectshrefs_partialmatch_derdiscovery.xml 
${deridobjects_conf3}                                 ${2030.5FilesDir}/2030_5_deridobjects_mismatch_derdiscovery.xml
${aggr_deridobjects_conf3}                            ${2030.5FilesDir}/2030_5_aggregator_deridobjects_fullmismatch_derdiscovery.xml
${derhrefobjects_conf1}                               ${2030.5FilesDir}/2030_5_deridobjectshrefs_derdiscovery.xml
${aggr_derhrefobjects_conf1}                          ${2030.5FilesDir}/2030_5_aggregator_derhrefobjects_derdiscovery.xml  
${derhrefobjects_conf2}                               ${2030.5FilesDir}/2030_5_deridobjectshrefs_partialmatch_derdiscovery.xml
${aggr_derhrefobjects_conf2}                          ${2030.5FilesDir}/2030_5_aggregator_derhrefobjects_partialmatch_derdiscovery.xml
${derhrefobjects_conf3}                               ${2030.5FilesDir}/2030_5_deridobjectshrefs_mismatch_derdiscovery.xml
${aggr_derhrefobjects_conf3}                          ${2030.5FilesDir}/2030_5_aggregator_deridobjectshrefs_mismatch_derdiscovery.xml  
${emptyderobject_conf}                                ${2030.5FilesDir}/2030_5_emptyderobject_derdiscovery.xml
${aggregator_emptyderobject_conf}                     ${2030.5FilesDir}/2030_5_aggregator_emptyderobject_derdiscovery.xml
${DERIdHref_priority}                                 ${2030.5FilesDir}/2030_5_DerIdHrefPriority_derdiscovery.xml
${aggregator_DERIdHref_priority}                      ${2030.5FilesDir}/2030_5_aggregator_DerIdHrefPriority_derdiscovery.xml
${db_der_discovery}                                   ${serverdbDir}/2030_5_der_capability.xml
${db_null_derlist}                                    ${serverdbDir}/2030_5_null_der.xml
${db_aggregator_linkedlistsort}                       ${serverdbDir}/2030_5_aggregator_linkedlistsorting.xml
${sunspec_blank}                                      ${2030.5FilesDir}/dev_map_700Series.xml
${old_pid}                                            None
${ext_url}        http://${EXT_DEV_IP}:${8081}


${db_null_derlink}                                    ${serverdbDir}/2030_5_null_der_resource_link.xml
${status_conf}                                         ${2030.5FilesDir}/2030_5_status_repost.xml
${db_status_poll}                                    ${serverdbDir}/2030_5_status_poll.xml
*** Test Cases ***

Ieee2030.5-DERObjectswithIDs-ServerDersMatch
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1c
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2c
    ...    AND    change value in simulator    ${101}    PPVphCA    fixed    ${0}    00 2e
    ...    AND    change value in simulator    ${101}    PhVphA    fixed    ${0}    00 3a
    ...    AND    change value in simulator    ${101}    PhVphB    fixed    ${0}    00 3c
    ...    AND    change value in simulator    ${101}    PhVphC    fixed    ${0}    00 3e
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${deridobjects_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi1}      ${Der1_href}     rtgMaxA    ${26} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi1}    ${Der1_href}    setMaxA    ${28}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der1_href}    inverterStatus    ${30}
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi1}      ${Der2_href}     rtgMaxA    ${42} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi1}    ${Der2_href}    setMaxA    ${44}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der2_href}    inverterStatus    ${46}


    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi1}      ${Der3_href}     rtgMaxA    ${58} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi1}    ${Der3_href}    setMaxA    ${60}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der3_href}    inverterStatus    ${62}


Ieee2030.5-Aggregator-DERObjectswithIDs-ServerDersMatch
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]       protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}   
    ...    AND    Configure 2030.5 server    ${db_aggregator_linkedlistsort}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1c
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2c
    ...    AND    change value in simulator    ${101}    PPVphCA    fixed    ${0}    00 2e
    ...    AND    change value in simulator    ${123}    WMaxLimPct    fixed    ${0}    00 3a
    ...    AND    change value in simulator    ${123}    WMaxLimPct_WinTms    fixed    ${0}    00 3c
    ...    AND    change value in simulator    ${123}    WMaxLimPct_RvrtTms    fixed    ${0}    00 3e
    ...    AND    change value in simulator    ${123}    OutPFSet_WinTms    fixed    ${0}    00 4a
    ...    AND    change value in simulator    ${123}    OutPFSet_RvrtTms    fixed    ${0}    00 4c
    ...    AND    change value in simulator    ${123}    OutPFSet_RmpTms    fixed    ${0}    00 4e
    ...    AND    change value in simulator    ${123}    VArWMaxPct    fixed    ${0}    00 5a
    ...    AND    change value in simulator    ${123}    VArMaxPct    fixed    ${0}    00 5c
    ...    AND    change value in simulator    ${123}    VArAvalPct    fixed    ${0}    00 5e
    ...    AND    change value in simulator    ${123}    VArPct_WinTms    fixed    ${0}    00 6a
    ...    AND    change value in simulator    ${123}    VArPct_RvrtTms    fixed    ${0}    00 6c
    ...    AND    change value in simulator    ${123}    VArPct_RmpTms    fixed    ${0}    00 6e
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${aggr_deridobjects_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi2}      ${Dev2_Der1_href}     rtgMaxA    ${26} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi2}    ${Dev2_Der1_href}    setMaxA    ${28}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi2}    ${Dev2_Der1_href}    inverterStatus    ${30}

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi2}      ${Dev2_Der2_href}     rtgMaxA    ${42} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi2}    ${Dev2_Der2_href}    setMaxA    ${44}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi2}    ${Dev2_Der2_href}    inverterStatus    ${46}

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi2}      ${Dev2_Der3_href}     rtgMaxA    ${58} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi2}    ${Dev2_Der3_href}    setMaxA    ${60}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi2}    ${Dev2_Der3_href}    inverterStatus    ${62}

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi3}      ${Dev3_Der1_href}     rtgMaxA    ${74} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi3}    ${Dev3_Der1_href}    setMaxA    ${76}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi3}    ${Dev3_Der1_href}    inverterStatus    ${78}

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi3}      ${Dev3_Der2_href}     rtgMaxA    ${90} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi3}    ${Dev3_Der2_href}    setMaxA    ${92}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi3}    ${Dev3_Der2_href}    inverterStatus    ${94}

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi3}      ${Dev3_Der3_href}     rtgMaxA    ${106} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi3}    ${Dev3_Der3_href}    setMaxA    ${108}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi3}    ${Dev3_Der3_href}    inverterStatus    ${110}

    

Ieee2030.5-DERObjectswithIDs-ServerDersPartialMatch
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1c
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2c
    ...    AND    change value in simulator    ${101}    PPVphCA    fixed    ${0}    00 2e
    ...    AND    change value in simulator    ${101}    PhVphA    fixed    ${0}    00 3a
    ...    AND    change value in simulator    ${101}    PhVphB    fixed    ${0}    00 3c
    ...    AND    change value in simulator    ${101}    PhVphC    fixed    ${0}    00 3e
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${deridobjects_conf2}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi1}      ${Der3_href}     rtgMaxA    ${26} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi1}    ${Der3_href}    setMaxA    ${28}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der3_href}    inverterStatus    ${30}

Ieee2030.5-Aggregator-DERObjectswithIDs-ServerDersPartialMatch
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    derdescorder=${true}    
    ...    AND    Configure 2030.5 server    ${db_aggregator_linkedlistsort}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1c
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2c
    ...    AND    change value in simulator    ${101}    PPVphCA    fixed    ${0}    00 2e
    ...    AND    change value in simulator    ${123}    WMaxLimPct    fixed    ${0}    00 3a
    ...    AND    change value in simulator    ${123}    WMaxLimPct_WinTms    fixed    ${0}    00 3c
    ...    AND    change value in simulator    ${123}    WMaxLimPct_RvrtTms    fixed    ${0}    00 3e
    ...    AND    change value in simulator    ${123}    OutPFSet_WinTms    fixed    ${0}    00 4a
    ...    AND    change value in simulator    ${123}    OutPFSet_RvrtTms    fixed    ${0}    00 4c
    ...    AND    change value in simulator    ${123}    OutPFSet_RmpTms    fixed    ${0}    00 4e
    ...    AND    change value in simulator    ${123}    VArWMaxPct    fixed    ${0}    00 5a
    ...    AND    change value in simulator    ${123}    VArMaxPct    fixed    ${0}    00 5c
    ...    AND    change value in simulator    ${123}    VArAvalPct    fixed    ${0}    00 5e
    ...    AND    change value in simulator    ${123}    VArPct_WinTms    fixed    ${0}    00 6a
    ...    AND    change value in simulator    ${123}    VArPct_RvrtTms    fixed    ${0}    00 6c
    ...    AND    change value in simulator    ${123}    VArPct_RmpTms    fixed    ${0}    00 6e
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${aggr_deridobjects_conf2}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi2}      ${Dev2_Der3_href}     rtgMaxA    ${26} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi2}    ${Dev2_Der3_href}    setMaxA    ${28}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi2}    ${Dev2_Der3_href}    inverterStatus    ${30}

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi3}      ${Dev3_Der3_href}     rtgMaxA    ${74} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi3}    ${Dev3_Der3_href}    setMaxA    ${76}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi3}    ${Dev3_Der3_href}    inverterStatus    ${78}
    

Ieee2030.5-DERObjectswithIDs-ServerDersFullMismatch
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PhVphA    fixed    ${0}    00 3a
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${deridobjects_conf3}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi1}      ${Der1_href}     rtgMaxA    ${26} 

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi1}    ${Der1_href}    setMaxA    ${42}

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der1_href}    inverterStatus    ${58}


Ieee2030.5-Aggregator-DERObjectswithIDs-ServerDersFullMismatch
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}   
    ...    AND    Configure 2030.5 server    ${db_aggregator_linkedlistsort}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2c
    ...    AND    change value in simulator    ${123}    WMaxLimPct_RvrtTms    fixed    ${0}    00 3e
    ...    AND    change value in simulator    ${123}    OutPFSet_WinTms    fixed    ${0}    00 4a
    ...    AND    change value in simulator    ${123}    VArMaxPct    fixed    ${0}    00 5c
    ...    AND    change value in simulator    ${123}    VArPct_RmpTms    fixed    ${0}    00 6e
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${aggr_deridobjects_conf3}    
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi2}      ${Dev2_Der1_href}     rtgMaxA    ${26} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi2}    ${Dev2_Der1_href}    setMaxA    ${44}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi2}    ${Dev2_Der1_href}    inverterStatus    ${62}

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi3}      ${Dev3_Der1_href}     rtgMaxA    ${74} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi3}    ${Dev3_Der1_href}    setMaxA    ${92}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi3}    ${Dev3_Der1_href}    inverterStatus    ${110}

Ieee2030.5-SortingLinkedList-SingleEnddevice
    [Documentation]    = AT-GPC-2030.5-1 =      Sorting of the contents of a resource, in this case derlist, is not done on the client side in xbinder. Hence making it not_ready.
    [Tags]      protocol_ieee20305sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}    derdescorder=${true}    
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1c
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${emptyderobject_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi1}      ${Der1_href}     rtgMaxA    ${26} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi1}    ${Der1_href}    setMaxA    ${28}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der1_href}    inverterStatus    ${30}


Ieee2030.5-SortingLinkedList-Aggregator
    [Documentation]    = AT-GPC-2030.5-1 =          Sorting of the contents of a resource, in this case derlist, is not done on the client side in xbinder. Hence making it not_ready.
    [Tags]      protocol_ieee20305sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}    derdescorder=${true}    
    ...    AND    Configure 2030.5 server    ${db_aggregator_linkedlistsort}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1c
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2c
    ...    AND    change value in simulator    ${101}    PPVphCA    fixed    ${0}    00 2e
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${aggregator_emptyderobject_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi2}      ${Dev2_Der1_href}     rtgMaxA    ${26} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi2}    ${Dev2_Der1_href}    setMaxA    ${28}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi2}    ${Dev2_Der1_href}    inverterStatus    ${30}
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi3}      ${Dev3_Der1_href}     rtgMaxA    ${42} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi3}    ${Dev3_Der1_href}    setMaxA    ${44}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi3}    ${Dev3_Der1_href}    inverterStatus    ${46}
    

Ieee2030.5-DERObjectsWithFullHrefs-ServerDersMatch
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1c
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2c
    ...    AND    change value in simulator    ${101}    PPVphCA    fixed    ${0}    00 2e
    ...    AND    change value in simulator    ${101}    PhVphA    fixed    ${0}    00 3a
    ...    AND    change value in simulator    ${101}    PhVphB    fixed    ${0}    00 3c
    ...    AND    change value in simulator    ${101}    PhVphC    fixed    ${0}    00 3e
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${derhrefobjects_conf1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi1}      ${Der1_href}     rtgMaxA    ${26} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi1}    ${Der1_href}    setMaxA    ${28}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der1_href}    inverterStatus    ${30}
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi1}      ${Der2_href}     rtgMaxA    ${42} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi1}    ${Der2_href}    setMaxA    ${44}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der2_href}    inverterStatus    ${46}
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi1}      ${Der3_href}     rtgMaxA    ${58} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi1}    ${Der3_href}    setMaxA    ${60}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der3_href}    inverterStatus    ${62}
    

Ieee2030.5-Aggregator-DERObjectsWithFullHrefs-ServerDersMatch
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_aggregator_linkedlistsort}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1c
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2c
    ...    AND    change value in simulator    ${101}    PPVphCA    fixed    ${0}    00 2e
    ...    AND    change value in simulator    ${123}    WMaxLimPct    fixed    ${0}    00 3a
    ...    AND    change value in simulator    ${123}    WMaxLimPct_WinTms    fixed    ${0}    00 3c
    ...    AND    change value in simulator    ${123}    WMaxLimPct_RvrtTms    fixed    ${0}    00 3e
    ...    AND    change value in simulator    ${123}    OutPFSet    fixed    ${0}    00 4a
    ...    AND    change value in simulator    ${123}    OutPFSet_RvrtTms    fixed    ${0}    00 4c
    ...    AND    change value in simulator    ${123}    OutPFSet_RmpTms    fixed    ${0}    00 4e
    ...    AND    change value in simulator    ${123}    VArMaxPct    fixed    ${0}    00 5a
    ...    AND    change value in simulator    ${123}    VArWMaxPct    fixed    ${0}    00 5c
    ...    AND    change value in simulator    ${123}    VArAvalPct    fixed    ${0}    00 5e
    ...    AND    change value in simulator    ${123}    VArPct_WinTms    fixed    ${0}    00 6a
    ...    AND    change value in simulator    ${123}    VArPct_RvrtTms    fixed    ${0}    00 6c
    ...    AND    change value in simulator    ${123}    VArPct_RmpTms    fixed    ${0}    00 6e
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${aggr_derhrefobjects_conf1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi2}      ${Dev2_Der1_href}     rtgMaxA    ${26} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi2}    ${Dev2_Der1_href}    setMaxA    ${28}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi2}    ${Dev2_Der1_href}    inverterStatus    ${30}
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi2}      ${Dev2_Der2_href}     rtgMaxA    ${42} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi2}    ${Dev2_Der2_href}    setMaxA    ${44}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi2}    ${Dev2_Der2_href}    inverterStatus    ${46}
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi2}      ${Dev2_Der3_href}     rtgMaxA    ${58} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi2}    ${Dev2_Der3_href}    setMaxA    ${60}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi2}    ${Dev2_Der3_href}    inverterStatus    ${62}
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi3}      ${Dev3_Der1_href}     rtgMaxA    ${74} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi3}    ${Dev3_Der1_href}    setMaxA    ${76}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi3}    ${Dev3_Der1_href}    inverterStatus    ${78}
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi3}      ${Dev3_Der2_href}     rtgMaxA    ${90} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi3}    ${Dev3_Der2_href}    setMaxA    ${92}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi3}    ${Dev3_Der2_href}    inverterStatus    ${94}
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi3}      ${Dev3_Der3_href}     rtgMaxA    ${106} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi3}    ${Dev3_Der3_href}    setMaxA    ${108}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi3}    ${Dev3_Der3_href}    inverterStatus    ${110}
    

Ieee2030.5-DERObjectswithHrefs-ServerDersPartialMatch
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1c
    ...    AND    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2c
    ...    AND    change value in simulator    ${101}    PPVphCA    fixed    ${0}    00 2e
    ...    AND    change value in simulator    ${101}    PhVphA    fixed    ${0}    00 3a
    ...    AND    change value in simulator    ${101}    PhVphB    fixed    ${0}    00 3c
    ...    AND    change value in simulator    ${101}    PhVphC    fixed    ${0}    00 3e  
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${derhrefobjects_conf2}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration  
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi1}      ${Der3_href}     rtgMaxA    ${26} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi1}    ${Der3_href}    setMaxA    ${28}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der3_href}    inverterStatus    ${30}
        

Ieee2030.5-Aggregator-DERObjectswithHrefs-ServerDersPartialMatch
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_aggregator_linkedlistsort}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1c
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2c
    ...    AND    change value in simulator    ${101}    PPVphCA    fixed    ${0}    00 2e
    ...    AND    change value in simulator    ${123}    WMaxLimPct    fixed    ${0}    00 3a
    ...    AND    change value in simulator    ${123}    WMaxLimPct_WinTms    fixed    ${0}    00 3c
    ...    AND    change value in simulator    ${123}    WMaxLimPct_RvrtTms    fixed    ${0}    00 3e
    ...    AND    change value in simulator    ${123}    OutPFSet    fixed    ${0}    00 4a
    ...    AND    change value in simulator    ${123}    OutPFSet_RvrtTms    fixed    ${0}    00 4c
    ...    AND    change value in simulator    ${123}    OutPFSet_RmpTms    fixed    ${0}    00 4e
    ...    AND    change value in simulator    ${123}    VArWMaxPct    fixed    ${0}    00 5a
    ...    AND    change value in simulator    ${123}    VArMaxPct    fixed    ${0}    00 5c
    ...    AND    change value in simulator    ${123}    VArAvalPct    fixed    ${0}    00 5e
    ...    AND    change value in simulator    ${123}    VArPct_WinTms    fixed    ${0}    00 6a
    ...    AND    change value in simulator    ${123}    VArPct_RvrtTms    fixed    ${0}    00 6c
    ...    AND    change value in simulator    ${123}    VArPct_RmpTms    fixed    ${0}    00 6e
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${aggr_derhrefobjects_conf2}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi2}      ${Dev2_Der3_href}     rtgMaxA    ${26} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi2}    ${Dev2_Der3_href}    setMaxA    ${28}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi2}    ${Dev2_Der3_href}    inverterStatus    ${30}
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi3}      ${Dev3_Der3_href}     rtgMaxA    ${74} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi3}    ${Dev3_Der3_href}    setMaxA    ${76}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi3}    ${Dev3_Der3_href}    inverterStatus    ${78}

Ieee2030.5-DERObjectswithIHrefs-ServerDersFullMismatch
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PhVphC    fixed    ${0}    00 3a
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${derhrefobjects_conf3}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration    
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi1}      ${Der1_href}     rtgMaxA    ${26} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi1}    ${Der1_href}    setMaxA    ${42}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der1_href}    inverterStatus    ${58}

Ieee2030.5-Aggregator-DERObjectswithHrefs-ServerDersFullMismatch
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_aggregator_linkedlistsort}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${aggr_derhrefobjects_conf3}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${123}    WMaxLimPct_RvrtTms    fixed    ${0}    00 3a
    ...    AND    change value in simulator    ${123}    OutPFSet_WinTms    fixed    ${0}    00 4a
    ...    AND    change value in simulator    ${123}    VArMaxPct    fixed    ${0}    00 5c
    ...    AND    change value in simulator    ${123}    VArPct_RmpTms    fixed    ${0}    00 6e
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi2}      ${Dev2_Der1_href}     rtgMaxA    ${26} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi2}    ${Dev2_Der1_href}    setMaxA    ${42}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi2}    ${Dev2_Der1_href}    inverterStatus    ${58}

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi3}      ${Dev3_Der1_href}     rtgMaxA    ${74} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi3}    ${Dev3_Der1_href}    setMaxA    ${92}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi3}    ${Dev3_Der1_href}    inverterStatus    ${110}

Ieee2030.5-DERIdAndDERrHrefObject-ServerDerMatch-Priority
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    derdescorder=${true}    
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1c
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2c
    ...    AND    change value in simulator    ${101}    PPVphCA    fixed    ${0}    00 2e
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${DERIdHref_priority}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi1}      ${Der1_href}     rtgMaxA    ${26} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi1}    ${Der1_href}    setMaxA    ${28}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der1_href}    inverterStatus    ${30}

Ieee2030.5-Aggregator-DERIdAndDERrHrefObject-ServerDerMatch-Priority
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    derdescorder=${true}    
    ...    AND    Configure 2030.5 server    ${db_aggregator_linkedlistsort}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1c
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2c
    ...    AND    change value in simulator    ${101}    PPVphCA    fixed    ${0}    00 2e
    ...    AND    change value in simulator    ${101}    PhVphA    fixed    ${0}    00 3a
    ...    AND    change value in simulator    ${101}    PhVphB    fixed    ${0}    00 3c
    ...    AND    change value in simulator    ${101}    PhVphC    fixed    ${0}    00 3e
    ...    AND    change value in simulator    ${123}    WMaxLimPct    fixed    ${0}    00 4a
    ...    AND    change value in simulator    ${123}    WMaxLimPct_WinTms    fixed    ${0}    00 4c
    ...    AND    change value in simulator    ${123}    WMaxLimPct_RvrtTms    fixed    ${0}    00 4e
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${aggregator_DERIdHref_priority}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi2}      ${Dev2_Der1_href}     rtgMaxA    ${42} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi2}    ${Dev2_Der1_href}    setMaxA    ${44}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi2}    ${Dev2_Der1_href}    inverterStatus    ${46}
  
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Capability    ${lfdi3}      ${Dev3_Der1_href}     rtgMaxA    ${74} 
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Settings    ${lfdi3}    ${Dev3_Der1_href}    setMaxA    ${76}
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi3}    ${Dev3_Der1_href}    inverterStatus    ${78}

Ieee2030.5-DERObjectswithIDs-ServerNullDersMisMatch
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}  
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_null_derlist}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${deridobjects_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    Get old process id    sgl.hex
    Sleep     20s
    Check whether process pid has not changed    sgl.hex    ${old_pid}

Ieee2030.5-Invalid-DerControl-responseURL
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}  
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_null_derlist}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${deridobjects_conf}
    ...    AND    Get old process id    sgl.hex
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    Sleep     5s    
Ieee2030.5-Derlist-Without-Availabilitylink
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}  
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_null_derlink}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${deridobjects_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
   
    ${response}=    Post To Url    ${ext_url}     /removehref?item=ava
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    sleep    20s
    ${count_DERList}=    Get pollcount of resource     /EndDeviceList/edev1/1/der
    ${count_DERList_time}=    Get pollcount and timestamp of resource     /EndDeviceList/edev1/1/der
    ${DERList_cnt}=    Convert To Integer    ${count_DERList}
    Should Be True   ${DerList_cnt} >= 2

Ieee2030.5-Derlist-Without-Settinglink
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}  
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_null_derlink}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${deridobjects_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
   
    ${response}=    Post To Url    ${ext_url}     /removehref?item=set
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    sleep    20s
    ${count_DERList}=    Get pollcount of resource     /EndDeviceList/edev1/1/der
    ${count_DERList_time}=    Get pollcount and timestamp of resource     /EndDeviceList/edev1/1/der
    ${DERList_cnt}=    Convert To Integer    ${count_DERList}
    Should Be True   ${DerList_cnt} >= 2
Ieee2030.5-Derlist-Without-Statuslink
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}  
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_null_derlink}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${deridobjects_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
   
    ${response}=    Post To Url    ${ext_url}     /removehref?item=st
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    sleep    20s
    ${count_DERList}=    Get pollcount of resource     /EndDeviceList/edev1/1/der
    ${count_DERList_time}=    Get pollcount and timestamp of resource     /EndDeviceList/edev1/1/der
    ${DERList_cnt}=    Convert To Integer    ${count_DERList}
    Should Be True   ${DerList_cnt} >= 2
Ieee2030.5-Derlist-Without-Capabilitylink
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}  
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_null_derlink}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${deridobjects_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
   
    ${response}=    Post To Url    ${ext_url}     /removehref?item=cap
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    sleep    20s
    ${count_DERList}=    Get pollcount of resource     /EndDeviceList/edev1/1/der
    ${count_DERList_time}=    Get pollcount and timestamp of resource     /EndDeviceList/edev1/1/der
    ${DERList_cnt}=    Convert To Integer    ${count_DERList}
    Should Be True   ${DerList_cnt} >= 2

Ieee2030.5-Der-status-after-initial-push
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_status_poll}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${status_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator


    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der1_href}    inverterStatus    ${30}
    change value in simulator    ${101}    AphC    fixed    ${0}    00 2e
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der1_href}    inverterStatus    ${30}
    change value in simulator    ${101}    AphC    fixed    ${0}    00 3e
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der1_href}    inverterStatus    ${30}

Ieee2030.5-Der-status-Special-map-csip-aus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${status_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator


    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der1_href}    inverterStatus    ${30}
    change value in simulator    ${101}    AphC    fixed    ${0}    00 2e
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der1_href}    inverterStatus    ${30}
    change value in simulator    ${101}    AphC    fixed    ${0}    00 3e
    Wait Until Keyword Succeeds    15x    1s    Der Discovery Verify Status    ${lfdi1}    ${Der1_href}    inverterStatus    ${30}