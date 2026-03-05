*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../../../fs/GlobalResources/Resource.robot
Resource                ../../../dccp/GlobalResources/Resource.robot
Resource                Resource.robot
Resource                ../../GlobalResources/PortForwarder.robot
Library                 RequestsLibrary
Library                 Collections
Library                 MQTTLibrary
Library                 XML
Library                 ../../../Libs/Utils/sunspec_utils.py
Library                 ../../../Libs/Utils/iputils.py

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Download Configuration    ${default_config}

Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

***Keywords***
get check capabilities val
    [Arguments]    ${DERCapabilities}    ${capability}    ${val}    ${tag}=${None}
     IF    '${tag}' == '${None}' 
        ${Dercapabilityelement}=   Get Element Text    ${DERCapabilities}    ./${capability}
        Should Be Equal As Numbers    ${Dercapabilityelement}    ${val}   
    ELSE 
        ${Dercapabilityelement}=   Get Element    ${DERCapabilities}    ./${capability}   
        ${DERvalue}=       Get Element Text        ${Dercapabilityelement}     ${tag}     
        Should Be Equal As Numbers    ${DERvalue}    ${val} 
    END

get url of derstatus
    [Arguments]    ${device_lfdi}    ${device_derid}
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink    ${device_lfdi}    ${device_derid}
    Set test Variable    ${DERStatusLink_href}

get value of status points
    [Arguments]    ${NoOfPoints}=${None}
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Log    ${point_vals}    formatter=repr
    Run Keyword if    '${NoOfPoints}'!='${None}'    Length Should Be    ${point_vals}    ${NoOfPoints}
    ...    ELSE   Should Not Be Empty    ${point_vals}
    [return]    ${point_vals}

get Der capabilities dict
    [Arguments]    ${capability_href} 
    ${DERCapabilities}=    Resource.get    ${2030.5_server_Base_URL}    ${capability_href}    expected_RC=${200}
    @{DERCapability}=    Get Elements    ${DERCapabilities}    ./
    Should Not Be Empty    ${DERCapability} 
    [return]     ${DERCapabilities} 
get Der settings dict 
    [Arguments]    ${settings_href} 
    ${DERSettings}=    Resource.get    ${2030.5_server_Base_URL}    ${settings_href}    expected_RC=${200}
    @{DERSettingslst}=    Get Elements    ${DERSettings}    ./
    Should Not Be Empty    ${DERSettingslst} 
    [Return]     ${DERSettings}
Set 2030.5 ip and broker ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    ${sunspec_simulator_ip}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}


Download Configuration
    [Arguments]    ${configfilelocation}
    ${bundlelocation}=    Make Config Bundle    ${configfilelocation}
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz
    Apply configuration

***Variables***

##### Configuration Files ######
 
${2030_5_config_csip_aus_cntrls}                        ${2030.5CsipAusFilesDir}/2030_5_CsipAus_Cntrls.xml
${2030_5_config_csip_aus_userdef_cntrls}                        ${2030.5CsipAusFilesDir}/2030_5_CsipAus_UserDefined_Cntrls.xml
${2030_5_config_csip_aus_enable_cntrls}                        ${2030.5CsipAusFilesDir}/2030_5_CsipAus__enable_Cntrls.xml
${2030_5_config_csip_aus_statussingle}                        ${2030.5CsipAusFilesDir}/2030_5_capability_CSIPAUS_statusSingle.xml
${2030_5_config_csip_aus_statusMulti}                        ${2030.5CsipAusFilesDir}/2030_5_capability_CSIPAUS_statusMulti.xml
${2030_5_config_csip_aus_ramptms_cntrls}                        ${2030.5CsipAusFilesDir}/2030_5_CsipAus_rampms_Cntrls.xml
${2030_5_config_csip_aus_Pollrate1}                        ${2030.5CsipAusFilesDir}/2030_5_CSIPAUS_Pollrate1.xml
${2030_5_config_csip_aus_Pollrate2}                        ${2030.5CsipAusFilesDir}/2030_5_CSIPAUS_Pollrate2.xml

${default_config}                                                ${2030.5CsipAusFilesDir}/test.xml

###   Server Files ###
${db_srv_ScheduledControls}                             ${serverdbDir}/2030_5_srv_ScheduledControls.xml
${db_srv_ScheduledControls_withDeult}                   ${2030.5CsipAusServerdbDir}/2030_5_srv_Scheduled_Default_Controls.xml
${serverConfig_csipaus_Scheduled_Controls}              ${2030.5CsipAusServerdbDir}/2030_5_scheduled_control_csip_aus.xml
${serverConfig_csipaus_Scheduled_Controls_lasting}              ${2030.5CsipAusServerdbDir}/2030_5_scheduled_control_lasting_csip_aus.xml
${serverConfig_csipaus_Default_Cntrls}                  ${2030.5CsipAusServerdbDir}/2030_5server_Csip_Aus_default_cntrl.xml
${db_der_discovery}                                     ${2030.5CsipAusServerdbDir}/2030_5_der_csip_capability.xml
${db_pollrate_test1}                                     ${2030.5CsipAusServerdbDir}/2030_5server_Csip_Aus_pollrate_test1.xml
${db_pollrate_test2}                                     ${2030.5CsipAusServerdbDir}/2030_5server_Csip_Aus_pollrate_test2.xml
${db_pollrate_test3}                                     ${2030.5CsipAusServerdbDir}/2030_5server_Csip_Aus_pollrate_test3.xml


${broker_address}                                               ${EXT_DEV_IP}
${CSIPAUS_Capability_doeModesEnabled}                           ${2030.5FilesDir}/CsipAusConfigFiles/2030_5_capability_CSIPAUS_doeModesEnabled.xml
${CSIPAUS_Capability_DoeModesSupported}                         ${2030.5FilesDir}/CsipAusConfigFiles/2030_5_capability_CSIPAUS_DoeModesSupported.xml
${CSIPAUS_Status_special}                                       ${2030.5FilesDir}/CsipAusConfigFiles/2030_5_CsipAus_Status_special_map.xml
### Sunspec Model Maps ###
${sunspec_blank}                                                ${2030.5FilesDir}/dev_map_700Series.xml



*** Test Cases ***
Ieee2030.5-DirectClient-Capability-DoeModesSupported
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${CSIPAUS_Capability_DoeModesSupported}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ...    AND    fetch address sanitizer logs
    
 
    ${DERCapabilitiesLink_href}=      get DERCapabilities DER Discovery    090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    /EndDeviceList/edev1/1/der/1     
    ${point_valscapability}=    Wait Until Keyword Succeeds    40x    1s    get Der capabilities dict    ${DERCapabilitiesLink_href}
    Log    ${point_valscapability}    formatter=repr
    # Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    doeModesSupported   1a 
    ${Dercapabilityelement}=   Get Element Text    ${point_valscapability}    ./doeModesSupported
    Should Be Equal As Strings    ${Dercapabilityelement}    1a 


Ieee2030.5-DirectClient-Setting-DoeModesEnabled
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${CSIPAUS_Capability_doeModesEnabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    fetch address sanitizer logs


    ${DERSettingsLink_href}=       get DERSettingsLink DER Discovery    090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    /EndDeviceList/edev1/1/der/1     
    ${point_vals}=    Wait Until Keyword Succeeds    10x    1s   get Der settings dict    ${DERSettingsLink_href}
    Log    ${point_vals}    formatter=repr
    ${DERSettingElement}=   Get Element Text    ${point_vals}    ./doeModesEnabled
    Should Be Equal As Strings    ${DERSettingElement}    1a

Ieee2030.5-DirectClient-CSIPAUS-Status-event
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_csip_aus_statussingle}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ...    AND    fetch address sanitizer logs

    get url of derstatus    090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_valsStatus}=    Wait Until Keyword Succeeds    6x    2s    get value of status points    3          #Argument gives the number of tags  present in the DER Status Xml Payload.
    ${V1}=    get from Dictionary    ${point_valsStatus}    stateOfChargeStatus
    Should Be Equal As Numbers    ${V1}    ${2600}
    change value in simulator    ${101}    AphA    fixed    ${0}    00 1b
    sleep   3s
    ${point_valsStatus}=    Wait Until Keyword Succeeds    6x    2s    get value of status points    3          #Argument gives the number of tags  present in the DER Status Xml Payload.
    ${V1}=    get from Dictionary    ${point_valsStatus}    stateOfChargeStatus
    Should Be Equal As Numbers    ${V1}    ${2700}

Ieee2030.5-DirectClient-CSIPAUS-multipleStatus-event
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1b
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_csip_aus_statusMulti}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ...    AND    fetch address sanitizer logs

    get url of derstatus    090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_valsStatus}=    Wait Until Keyword Succeeds    6x    2s    get value of status points    4          #Argument gives the number of tags  present in the DER Status Xml Payload.
    ${V1}=    get from Dictionary    ${point_valsStatus}    stateOfChargeStatus
    Should Be Equal As Numbers    ${V1}    ${2600}
    ${V1}=    get from Dictionary    ${point_valsStatus}    storageModeStatus
    Should Be Equal As Numbers    ${V1}    ${27}
    change value in simulator    ${101}    AphA    fixed    ${0}    00 1c
    change value in simulator    ${101}    AphB    fixed    ${0}    00 1d
    sleep   3s
    ${point_valsStatus}=    Wait Until Keyword Succeeds    6x    2s    get value of status points    4          #Argument gives the number of tags  present in the DER Status Xml Payload.
    ${V1}=    get from Dictionary    ${point_valsStatus}    stateOfChargeStatus
    Should Be Equal As Numbers    ${V1}    ${2800}
    ${V1}=    get from Dictionary    ${point_valsStatus}    storageModeStatus
    Should Be Equal As Numbers    ${V1}    ${29}

Ieee2030.5-DirectClient-ScheduledCsipcontrol
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1} 
    # ...    AND    Log to console    Active Control scheduled for 30 seconds.
    ...    AND    Configure 2030.5 server        ${db_srv_ScheduledControls}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    Schedule controls in server db file    ${serverConfig_csipaus_Scheduled_Controls}
    ...    AND    Initial setup sunspec modbus    ${sunspec_blank}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_csip_aus_cntrls}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        Check for Memory Leak
    ...    AND    fetch log and check leak any
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    fetch address sanitizer logs
    
    sleep   3s
    ${val}=    get value from simulator    ${123}           Conn_WinTms         fixed    ${0}
    ${OpModExpLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModExpLimW}
    Set Suite Variable    ${OpModExpLimW}
     ${val}=    get value from simulator    ${123}           Conn_RvrtTms         fixed    ${0}
    ${OpModImpLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModImpLimW}
    Set Suite Variable    ${OpModImpLimW}
    ${val}=    get value from simulator    ${123}           Conn         fixed    ${0}
    ${OpModGenLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModGenLimW}
    Set Suite Variable    ${OpModGenLimW}
    ${val}=    get value from simulator    ${123}           WMaxLimPct         fixed    ${0}
    ${OpModLoadLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModLoadLimW}
    Set Suite Variable    ${OpModLoadLimW}



Ieee2030.5-DirectClient-Scheduled-OpModExpLimW
    [tags]    protocol_ieee20305sx
    Should Be Equal As Numbers    ${OpModExpLimW}    ${100}
Ieee2030.5-DirectClient-Scheduled-OpModImpLimW
    [tags]    protocol_ieee20305sx
    Should Be Equal As Numbers    ${OpModImpLimW}    ${200}
Ieee2030.5-DirectClient-Scheduled-OpModGenLimW
    [tags]    protocol_ieee20305sx
    Should Be Equal As Numbers    ${OpModGenLimW}    ${300}
Ieee2030.5-DirectClient-Scheduled-OpModLoadLimW
    [tags]    protocol_ieee20305sx
    Should Be Equal As Numbers    ${OpModLoadLimW}    ${400}

Ieee2030.5-DirectClient-DefaultNewCsipcontrol
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server        ${serverConfig_csipaus_Default_Cntrls}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    Initial setup sunspec modbus    ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_csip_aus_cntrls}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...    AND    fetch log and check Leak any 
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    fetch address sanitizer logs

    sleep     3s
    ${val}=    get value from simulator    ${123}           Conn_WinTms         fixed    ${0}
    ${OpModExpLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModExpLimW}
    Set Suite Variable    ${OpModExpLimW}
     ${val}=    get value from simulator    ${123}           Conn_RvrtTms         fixed    ${0}
    ${OpModImpLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModImpLimW}
    Set Suite Variable    ${OpModImpLimW}
    ${val}=    get value from simulator    ${123}           Conn         fixed    ${0}
    ${OpModGenLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModGenLimW}
    Set Suite Variable    ${OpModGenLimW}
    ${val}=    get value from simulator    ${123}           WMaxLimPct         fixed    ${0}
    ${OpModLoadLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModLoadLimW}
    Set Suite Variable    ${OpModLoadLimW}

    
Ieee2030.5-DirectClient-Default-OpModExpLimW
    [tags]    protocol_ieee20305sx       
    Should Be Equal As Numbers    ${OpModExpLimW}    ${100}
Ieee2030.5-DirectClient-Default-OpModImpLimW
    [tags]    protocol_ieee20305sx       
    Should Be Equal As Numbers    ${OpModImpLimW}    ${200}
Ieee2030.5-DirectClient-Default-OpModGenLimW
    [tags]    protocol_ieee20305sx          
    Should Be Equal As Numbers    ${OpModGenLimW}    ${300}
Ieee2030.5-DirectClient-Default-OpModLoadLimW
    [tags]    protocol_ieee20305sx          
    Should Be Equal As Numbers    ${OpModLoadLimW}    ${400}

Ieee2030.5-DirectClient-UserDefinedNewCsipcontrol
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server        ${serverConfig_csipaus_Default_Cntrls}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    Initial setup sunspec modbus    ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_csip_aus_userdef_cntrls}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...    AND    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    fetch address sanitizer logs

    sleep     3s
    ${val}=    get value from simulator    ${123}           Conn_WinTms         fixed    ${0}
    ${OpModExpLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModExpLimW}
    Set Suite Variable    ${OpModExpLimW}
     ${val}=    get value from simulator    ${123}           Conn_RvrtTms         fixed    ${0}
    ${OpModImpLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModImpLimW}
    Set Suite Variable    ${OpModImpLimW}
    ${val}=    get value from simulator    ${123}           Conn         fixed    ${0}
    ${OpModGenLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModGenLimW}
    Set Suite Variable    ${OpModGenLimW}
    ${val}=    get value from simulator    ${123}           WMaxLimPct         fixed    ${0}
    ${OpModLoadLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModLoadLimW}
    Set Suite Variable    ${OpModLoadLimW}

    
Ieee2030.5-DirectClient-Default-OpModExpLimW-userdefined
    [tags]    protocol_ieee20305sx            
    Should Be Equal As Numbers    ${OpModExpLimW}    ${11}
Ieee2030.5-DirectClient-Default-OpModImpLimW-userdefined
    [tags]    protocol_ieee20305sx            
    Should Be Equal As Numbers    ${OpModImpLimW}    ${22}
Ieee2030.5-DirectClient-Default-OpModGenLimW-userdefined
    [tags]    protocol_ieee20305sx               
    Should Be Equal As Numbers    ${OpModGenLimW}    ${33}
Ieee2030.5-DirectClient-Default-OpModLoadLimW-userdefined
    [tags]    protocol_ieee20305sx               
    Should Be Equal As Numbers    ${OpModLoadLimW}    ${44}

Ieee2030.5-DirectClient-EnableCsipcontrol
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1} 
    # ...    AND    Log to console    Active Control scheduled for 30 seconds.
    ...    AND    Configure 2030.5 server        ${db_srv_ScheduledControls}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    Schedule controls in server db file    ${serverConfig_csipaus_Scheduled_Controls_lasting}    
    ...    AND    Initial setup sunspec modbus    ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_csip_aus_enable_cntrls}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...    AND    Log_Traff_Monitor    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    fetch address sanitizer logs
    Sleep     3s
    ${val}=    get value from simulator    ${123}           Conn_WinTms         fixed    ${0}
    ${OpModExpLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModExpLimW}
    ${val}=    get value from simulator    ${123}           Conn_RvrtTms         fixed    ${0}
    ${OpModExpLimWEn}=    Convert To Integer          ${val}           16
    Log    ${OpModExpLimWEn}
    Set Suite Variable    ${OpModExpLimW}
    Set Suite Variable    ${OpModExpLimWEn}
    ${val}=    get value from simulator    ${123}           WMaxLimPct         fixed    ${0}
    ${OpModImpLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModImpLimW}
    ${val}=    get value from simulator    ${123}           WMaxLimPct_WinTms         fixed    ${0}
    ${OpModImpLimWEn}=    Convert To Integer          ${val}           16
    Log    ${OpModImpLimWEn}
    Set Suite Variable    ${OpModImpLimW}
    Set Suite Variable    ${OpModImpLimWEn}
    ${val}=    get value from simulator    ${123}           OutPFSet_WinTms         fixed    ${0}
    ${OpModGenLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModGenLimW}
    ${val}=    get value from simulator    ${123}           OutPFSet_RvrtTms         fixed    ${0}
    ${OpModGenLimWEn}=    Convert To Integer          ${val}           16
    Log    ${OpModGenLimWEn}
    Set Suite Variable    ${OpModGenLimW}
    Set Suite Variable    ${OpModGenLimWEn}
    ${val}=    get value from simulator    ${123}           VArPct_WinTms         fixed    ${0}
    ${OpModLoadLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModLoadLimW}
    ${val}=    get value from simulator    ${123}           VArPct_RvrtTms         fixed    ${0}
    ${OpModLoadLimWEn}=    Convert To Integer          ${val}           16
    Log    ${OpModLoadLimWEn}
    Set Suite Variable    ${OpModLoadLimW}
    Set Suite Variable    ${OpModLoadLimWEn}


Ieee2030.5-DirectClient-Default-OpModExpLimW-Enable
    [tags]    protocol_ieee20305sx              
    Should Be Equal As Numbers    ${OpModExpLimW}    ${100}
    Should Be Equal As Numbers    ${OpModExpLimWEn}    ${1}
    
Ieee2030.5-DirectClient-Default-OpModImpLimW-Enable
    [tags]    protocol_ieee20305sx               
    Should Be Equal As Numbers    ${OpModImpLimW}    ${200}
    Should Be Equal As Numbers    ${OpModImpLimWEn}    ${1}

Ieee2030.5-DirectClient-Default-OpModGenLimW-Enable
    [tags]    protocol_ieee20305sx                
    Should Be Equal As Numbers    ${OpModGenLimW}    ${300}
    Should Be Equal As Numbers    ${OpModGenLimWEn}    ${1}
Ieee2030.5-DirectClient-Default-OpModLoadLimW-Enable
    [tags]    protocol_ieee20305sx                 
    Should Be Equal As Numbers    ${OpModLoadLimW}    ${400}
    Should Be Equal As Numbers    ${OpModLoadLimWEn}    ${1}


Ieee2030.5-DirectClient-Schedule-default-Csipcontrol
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx          
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1} 
    # ...    AND    Log to console    Active Control scheduled for 30 seconds.
    ...    AND    Configure 2030.5 server        ${db_srv_ScheduledControls_withDeult}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    Schedule controls in server db file for start time and duration    ${serverConfig_csipaus_Scheduled_Controls}    ${10}   ${10}
    ...    AND    Initial setup sunspec modbus    ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_csip_aus_enable_cntrls}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...    AND    Log_Traff_Monitor    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    fetch address sanitizer logs
    
    Sleep     30s
    ${val}=    get value from simulator    ${123}           Conn_WinTms         fixed    ${0}
    ${OpModExpLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModExpLimW}
    ${val}=    get value from simulator    ${123}           Conn_RvrtTms         fixed    ${0}
    ${OpModExpLimWEn}=    Convert To Integer          ${val}           16
    Log    ${OpModExpLimWEn}
    Set Suite Variable    ${OpModExpLimW}
    Set Suite Variable    ${OpModExpLimWEn}
    ${val}=    get value from simulator    ${123}           WMaxLimPct         fixed    ${0}
    ${OpModImpLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModImpLimW}
    ${val}=    get value from simulator    ${123}           WMaxLimPct_WinTms         fixed    ${0}
    ${OpModImpLimWEn}=    Convert To Integer          ${val}           16
    Log    ${OpModImpLimWEn}
    Set Suite Variable    ${OpModImpLimW}
    Set Suite Variable    ${OpModImpLimWEn}
    ${val}=    get value from simulator    ${123}           OutPFSet_WinTms         fixed    ${0}
    ${OpModGenLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModGenLimW}
    ${val}=    get value from simulator    ${123}           OutPFSet_RvrtTms         fixed    ${0}
    ${OpModGenLimWEn}=    Convert To Integer          ${val}           16
    Log    ${OpModGenLimWEn}
    Set Suite Variable    ${OpModGenLimW}
    Set Suite Variable    ${OpModGenLimWEn}
    ${val}=    get value from simulator    ${123}           VArPct_WinTms         fixed    ${0}
    ${OpModLoadLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModLoadLimW}
    ${val}=    get value from simulator    ${123}           VArPct_RvrtTms         fixed    ${0}
    ${OpModLoadLimWEn}=    Convert To Integer          ${val}           16
    Log    ${OpModLoadLimWEn}
    Set Suite Variable    ${OpModLoadLimW}
    Set Suite Variable    ${OpModLoadLimWEn}

Ieee2030.5-DirectClient-OfflineDefault-OpModExpLimW
    [tags]    protocol_ieee20305sx               
    Should Be Equal As Numbers    ${OpModExpLimW}    ${10}
    Should Be Equal As Numbers    ${OpModExpLimWEn}    ${1}
Ieee2030.5-DirectClient-OfflineDefault-OpModImpLimW
    [tags]    protocol_ieee20305sx             
    Should Be Equal As Numbers    ${OpModImpLimW}    ${20}
    Should Be Equal As Numbers    ${OpModImpLimWEn}    ${1}
Ieee2030.5-DirectClient-OfflineDefault-OpModGenLimW
    [tags]    protocol_ieee20305sx                
    Should Be Equal As Numbers    ${OpModGenLimW}    ${30}
    Should Be Equal As Numbers    ${OpModGenLimWEn}    ${1}
Ieee2030.5-DirectClient-OfflineDefault-OpModLoadLimW
    [tags]    protocol_ieee20305sx                 
    Should Be Equal As Numbers    ${OpModLoadLimW}    ${40}
    Should Be Equal As Numbers    ${OpModLoadLimWEn}    ${1}


Ieee2030.5-CSIPAUS-EndDevice-Postrate
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx         
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1} 
    ...    AND    Configure 2030.5 server        ${db_pollrate_test1}
    ...    AND    Set 2030.5 ip in configuration file    ${2030_5_config_csip_aus_Pollrate1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    # ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    # ...    AND    fetch log and check leak any
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    fetch address sanitizer logs
    ...    AND    Download Configuration    ${default_config}
    
    sleep    25s
    ${count_DERList}=    Get pollcount of resource     /EndDeviceList/edev1/1/der
    ${count_DERList_time}=    Get pollcount and timestamp of resource     /EndDeviceList/edev1/1/der
    ${DERList_cnt}=    Convert To Integer    ${count_DERList}
    Should Be Equal As Integers    ${DerList_cnt}    ${3}

Ieee2030.5-CSIPAUS-EndDevice-Without-Postrate
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx         
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1} 
    ...    AND    Configure 2030.5 server        ${db_pollrate_test2}
    ...    AND    Set 2030.5 ip in configuration file    ${2030_5_config_csip_aus_Pollrate2}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    # ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Log communication log    ${dev_ip}    5683
    # ...    AND    fetch log and check leak any
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    fetch address sanitizer logs
    ...    AND    Download Configuration    ${default_config}
    
    sleep    25s
    ${count_DERList}=    Get pollcount of resource     /EndDeviceList/edev1/1/der
    ${count_DERList_time}=    Get pollcount and timestamp of resource     /EndDeviceList/edev1/1/der
    ${DERList_cnt}=    Convert To Integer    ${count_DERList}
    Should Be Equal As Integers    ${DerList_cnt}    ${3}

Ieee2030.5-CSIPAUS-EndDevice-WithZero-Postrate
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx         
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1} 
    ...    AND    Configure 2030.5 server        ${db_pollrate_test3}
    ...    AND    Set 2030.5 ip in configuration file    ${2030_5_config_csip_aus_Pollrate2}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    # ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Log communication log    ${dev_ip}    5683
    # ...    AND    fetch log and check leak any
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    fetch address sanitizer logs
    ...    AND    Download Configuration    ${default_config}
    
    sleep    25s
    ${count_DERList}=    Get pollcount of resource     /EndDeviceList/edev1/1/der
    ${count_DERList_time}=    Get pollcount and timestamp of resource     /EndDeviceList/edev1/1/der
    ${DERList_cnt}=    Convert To Integer    ${count_DERList}
    Should Be Equal As Integers    ${DerList_cnt}    ${3}

Ieee2030.5-DirectClient-RampTms-Csipcontrol
    [Documentation]   to verify if ramptms is written properly
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1} 
    ...    AND    Configure 2030.5 server        ${db_srv_ScheduledControls_withDeult}
    ...    AND    Remove All Rejected Connection Point Ids from CSIPAUS Database
    ...    AND    Initial setup sunspec modbus    ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_csip_aus_ramptms_cntrls}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords       fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ...    AND    post teardown actions
    
    Sleep     30s
    ${val}=    get value from simulator    ${123}           Conn_WinTms         fixed    ${0}
    ${OpModExpLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModExpLimW}
    ${val}=    get value from simulator    ${123}           Conn_RvrtTms         fixed    ${0}
    ${OpModExpLimWRamptms}=    Convert To Integer          ${val}           16
    Log    ${OpModExpLimWRamptms}
    Set Suite Variable    ${OpModExpLimW}
    Set Suite Variable    ${OpModExpLimWRamptms}
    ${val}=    get value from simulator    ${123}           WMaxLimPct         fixed    ${0}
    ${OpModImpLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModImpLimW}
    ${val}=    get value from simulator    ${123}           WMaxLimPct_WinTms         fixed    ${0}
    ${OpModImpLimWRamptms}=    Convert To Integer          ${val}           16
    Log    ${OpModImpLimWRamptms}
    Set Suite Variable    ${OpModImpLimW}
    Set Suite Variable    ${OpModImpLimWRamptms}
    ${val}=    get value from simulator    ${123}           OutPFSet_WinTms         fixed    ${0}
    ${OpModGenLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModGenLimW}
    ${val}=    get value from simulator    ${123}           OutPFSet_RvrtTms         fixed    ${0}
    ${OpModGenLimWRamptms}=    Convert To Integer          ${val}           16
    Log    ${OpModGenLimWRamptms}
    Set Suite Variable    ${OpModGenLimW}
    Set Suite Variable    ${OpModGenLimWRamptms}
    ${val}=    get value from simulator    ${123}           VArPct_WinTms         fixed    ${0}
    ${OpModLoadLimW}=    Convert To Integer          ${val}           16
    Log    ${OpModLoadLimW}
    ${val}=    get value from simulator    ${123}           VArPct_RvrtTms         fixed    ${0}
    ${OpModLoadLimWRamptms}=    Convert To Integer          ${val}           16
    Log    ${OpModLoadLimWRamptms}
    Set Suite Variable    ${OpModLoadLimW}
    Set Suite Variable    ${OpModLoadLimWRamptms}

Ieee2030.5-CSIPAus-GroupCommands-OpModExpLimW-RampTms
    [tags]    protocol_ieee20305sx               
    Should Be Equal As Numbers    ${OpModExpLimW}    ${10}
    Should Be Equal As Numbers    ${OpModExpLimWRamptms}    ${1234}
Ieee2030.5-CSIPAus-GroupCommands-OpModImpLimW-RampTms
    [tags]    protocol_ieee20305sx             
    Should Be Equal As Numbers    ${OpModImpLimW}    ${20}
    Should Be Equal As Numbers    ${OpModImpLimWRamptms}    ${1234}
Ieee2030.5-CSIPAus-GroupCommands-OpModGenLimW-RampTms
    [tags]    protocol_ieee20305sx                
    Should Be Equal As Numbers    ${OpModGenLimW}    ${30}
    Should Be Equal As Numbers    ${OpModGenLimWRamptms}    ${1234}
Ieee2030.5-CSIPAus-GroupCommands-OpModLoadLimW-RampTms
    [tags]    protocol_ieee20305sx                 
    Should Be Equal As Numbers    ${OpModLoadLimW}    ${40}
    Should Be Equal As Numbers    ${OpModLoadLimWRamptms}    ${1234}


