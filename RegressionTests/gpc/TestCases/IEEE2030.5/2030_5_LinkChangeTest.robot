*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Resource                ../MQTT/mqttPeerResource.robot
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Resource                ../../../dccp/TestCases/Application_Functions/Resource.robot
Library                 MQTTLibrary
Library                 String
Library                 Collections
Library 	            JSONLibrary

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server    V4
...    AND    setup sunspec modbus simulator
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

*** Variables ***
###  2030.5 Server config files  ####
${2030_5_srv_config_1Aggre_2Device}                        ${serverdbDir}/2030_5_srv_LinkChangeTest.xml
${2030_5_srv_config_1Aggre_2Device_fsaPoll_20sec}          ${serverdbDir}/2030_5_srv_LinkChangeTest_fsapoll_20sec.xml
${2030_5_srv_config_1Aggre_2Device_EndDevicePoll_20sec}    ${serverdbDir}/2030_5_srv_LinkChangeTest_EndDevicepoll_20sec.xml
${2030_5_srv_config_remove_control_list}                   ${serverdbDir}/2030_5_srv_controlist_removal.xml
${2030_5_srv_config_multider_status}                       ${serverdbDir}/2030_5_srv_config_multider_status.xml
${db_config_opmodfixedw_generic}                           ${serverdbDir}/2030_5_srv_opModfixedW_cntrl_generic.xml
${2030_5_srv_DERCtrl_LinkRemovedFromDerPgmList}            ${serverdbDir}/2030_5_DefaultCtrl_LinkRemovedFromDerPgm.xml
${2030_5_srv_DERCtrl_ActPowerRemoved}                      ${serverdbDir}/2030_5_DefaultCtrl_ActPowRemoved.xml
${2030_5_srv_OpModEnergize_DERCtrlRemoved}                 ${serverdbDir}/2030_5_Opmodenergize_DefaultCtrlLinkRemoved.xml
${2030_5_srv_OpModEnergize_SchCtrlPresent_DERCtrlRemoved}  ${serverdbDir}/2030_5_opmodenergize_scheduledctrlPresent_defctrlRemoved.xml
${2030_5_srv_OpModFixedW_SchCtrlPresent_DERCtrlRemoved}    ${serverdbDir}/2030_5_opmodfixedw_scheduledctrlPresent_defctrlRemoved.xml
${2030_5_srv_OpModFixedW_OpModEnergize_DERCtrlRemoved}     ${serverdbDir}/2030_5_opmodfixedw_OpModEnergize_defctrlRemoved.xml
${2030.5-FSA-ProgramListLink-NoProgramList}                ${serverdbDir}/2030.5-FSA-ProgramListLink-NoProgramList.xml
${2030.5-FSA-NoFSAlink}                                    ${serverdbDir}/2030.5-FSA-NoFSAlink.xml

###  2030.5 Server Schedule controls  ###
${2030_5_srv_config_1Aggre_2Device_ScheduleControl1}       ${serverdbDir}/2030_5_srv_LinkChangeTest_ScheduleControl1.xml
${2030_5_srv_config_1Aggre_2Device_ScheduleControl2}       ${serverdbDir}/2030_5_srv_LinkChangeTest_ScheduleControl2.xml
${2030_5_srv_config_ScheduleControl3}       ${serverdbDir}/2030_5_srv_LinkChangeTest_ScheduleControl3.xml
${2030_5_srv_config_ScheduleControl4}       ${serverdbDir}/2030_5_srv_OpModEnergize_scheduledCtrl.xml
${2030_5_srv_config_ScheduleControl5}       ${serverdbDir}/2030_5_srv_OpModFixedW_scheduledCtrl.xml

###  Sunspec Model map  ###
${sunspecConfig_common}                                    ${2030.5FilesDir}/dev_map_DeviceInfo_DirectClient.xml

### 2030.5 configuration xml ###
${config_ListLinkChange_test}                              ${2030.5FilesDir}/2030_5_config_ListLinkChangeTest.xml
${config_controllist_revomal}                              ${2030.5FilesDir}/2030.5_controllistremoval.xml
${config_status_block}                              ${2030.5FilesDir}/2030.5_multider_status.xml
${config_2030_5_controls_fsa503}                ${2030.5FilesDir}/2030_5_ctrl_503_fsa.xml
${config_DefaultCtrlRemoved}                    ${2030.5FilesDir}/2030_5_config_LinkRemoved_DefaultControl.xml
${config_opmodenergise_NoAction_DefCtrlListRemoved}        ${2030.5FilesDir}/2030_5_opmodenergize_noAction_DerCtrlListRemoval.xml
${config_opmodenergise_toggleState_DefCtrlListRemoved}     ${2030.5FilesDir}/2030_5_opmodenergize_toggleState_DerCtrlListRemoval.xml
${config_opmodenergise_schctrlPresent_DefCtrlListRemoved}  ${2030.5FilesDir}/2030_5_opmodenergize_ScheduledPresent_DerCtrlListRemoval.xml
${config_opmodfixedw_schctrlPresent_DefCtrlListRemoved}    ${2030.5FilesDir}/2030_5_OpModFixedW_SchCtrlPresent_DefCtrlRemoved.xml
${config_opmodfixedw_opmodenergize_DefCtrlListRemoved}     ${2030.5FilesDir}/2030_5_OpModFixedW_OpModEnergize.xml
${IEEE2030.5-FSA-ProgramListLink-Deletion-Handling}    ${2030.5FilesDir}/IEEE2030.5-FSA-ProgramListLink-Deletion-Handling.xml
                                                                  
${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
${2030_restport}                        

${ext_url}        http://${EXT_DEV_IP}:${8081}
${sunspecConfig_db_blank}                           ${2030.5FilesDir}/dev_map_700Series.xml



*** Keywords ***
Set 2030.5 ip and broker ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}
get url of derstatus
    [Arguments]    ${device_lfdi}    ${device_derid}
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink    ${device_lfdi}    ${device_derid}
    Set test Variable    ${DERStatusLink_href}
get value of status points
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Log    ${point_vals}    formatter=repr
    Should Not Be Empty    ${point_vals}    
    [return]    ${point_vals}
get Der settings dict 
    [Arguments]    ${settings_href} 
    ${DERSettings}=    Resource.get    ${2030.5_server_Base_URL}    ${settings_href}    expected_RC=${200}
    @{DERSettingslst}=    Get Elements    ${DERSettings}    ./
    Should Not Be Empty    ${DERSettingslst} 
    [Return]     ${DERSettings}
get check Der settings val
    [Arguments]    ${DERSettings}    ${setting}    ${val}    ${tag}=${None}
     IF    '${tag}' == '${None}' 
        ${DERSettingElement}=   Get Element Text    ${DERSettings}    ./${setting}
        Should Be Equal As Numbers    ${DERSettingElement}    ${val}   
    ELSE 
        ${DERSettingElement}=   Get Element    ${DERSettings}    ./${setting}   
        ${DERvalue}=       Get Element Text        ${DERSettingElement}     ${tag}     
        Should Be Equal As Numbers    ${DERvalue}    ${val} 
    END

Get DER Program List
    [Arguments]    ${name}
    ${response}=    Get From Url    ${ext_url}    /DERProgramList/${name}
    Should Not Be Equal    ${response}    ${None}
    [Return]    ${response}


*** Keywords ***

# =============================================================================
# README: Unified Status Flag Setter API Usage
# =============================================================================
# This section triggers a unified POST API to enable or disable specific
# status flags for various resource types. The status code can be user-defined.
#
# The keyword used is:    Post Status API For    ${type}    ${value}    ${status}
#
# PARAMETERS:
# - ${type}   : The resource type string mapped to a global variable.
#              Allowed values (case-insensitive):
#              - ctrlList       → sendStatusgetControlList
#              - defControl     → sendStatusgetDefControl
#              - curveList      → sendStatusgetCurveLst
#              - derList        → sendStatusgetDerlist
#              - endDeviceList  → sendStatusgetEndDeviceList
#              - programList    → sendStatusgetProgramLst
#
# - ${value}  : 
#   - True     → Enables the flag (sets corresponding variable to True)
#   - False    → Disables the flag (sets corresponding variable to False)
#
# - ${status} :
#   - Integer value representing the HTTP status to simulate (e.g., 200, 404, 503)
#
# REQUEST FORMAT:
# POST /sendStatusToLst
# Body: name=${type}&value=${value}&status=${status}
#
# USAGE EXAMPLES:
# Post Status API For   ctrlList       True   404   # → Enables sendStatusgetControlList, sets status to 404
# Post Status API For   defControl     False  503   # → Disables sendStatusgetDefControl, sets status to 503
# Post Status API For   programList    True   200   # → Enables sendStatusgetProgramLst, sets status to 200
#
# NOTES:
# - Invalid 'type', 'value', or non-integer 'status' will result in HTTP 400.
# - Ensure spelling matches expected map keys (case-insensitive).
# - This API provides flexible testing by allowing different simulated status codes.
# =============================================================================
Post Status API For
    [Arguments]    ${type}    ${status}=404
    ${path}=    Set Variable    /sendStatusToLst?name=${type}&status=${status}
    ${response}=    Post To Url    ${EXT_URL}    ${path}
    Should Be Equal As Integers    ${response.status_code}    200


Ensure Polling Is Increasing For
    [Arguments]    ${list}    ${name}    ${poll_interval}
   ${prev_pollcount}=    Set Variable    0

    FOR    ${i}    IN RANGE    ${2}
        ${pollcount}=    Get Pollcount Of Resource    /${list}/${name}
        Should Be True    ${pollcount} > ${prev_pollcount}
        ${prev_pollcount}=    Set Variable    ${pollcount}
        ${sleep_time}=    Evaluate    ${poll_interval} + 2
        Sleep    ${sleep_time}
    END
    Log    Polling is increasing

Pollcount Should Increase By
    [Arguments]    ${resource}    ${increase}    ${seconds}
    ${initial}=    Get Pollcount Of Resource    ${resource}
    FOR    ${i}    IN RANGE    ${seconds}
        ${current}=    Get Pollcount Of Resource    ${resource}
        ${expected}=    Evaluate    ${initial} + ${increase}
        Run Keyword If    '${current}' == '${expected}'    Exit For Loop
        Sleep    1s
    END
    Should Be Equal As Integers    ${current}    ${expected}
    
    
*** Test Cases ***

Ieee2030.5-Aggregator-DefaultDerControl-ChangeDefaultDERControlInDerPorgramList
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_1Aggre_2Device}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ListLinkChange_test}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    sleep    10s
    Get old process id      sgl.hex    
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${5600}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    verify command is being written to point    ${704}    WMaxLimPctEna       fixed      ${0}     ${1}
    verify command is being written to point    ${704}    WMaxLimPct          fixed      ${0}     ${43}
    Log To Console    Default Controls written to sunspec modbus.
    Log To Console    Changing the default control link of device1 to same as of device2.
    Update resource in 2030.5 server    /DERProgramList/dpl1/dp1    DefaultDERControlLink    /DefaultDERControl/dderc2
    sleep    10s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${3900}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}
    
    #Ieee2030-ResourceMismatch-DefaultControlListLink verification
    Update resource in 2030.5 server    /DERProgramList/dpl1/dp1    DefaultDERControlLink    /FunctionSetAssignmentsList/fsal1/fsa1
    Sleep     22s
    ${current_pid}=    Wait until keyword succeeds    3x    2s    Get process pid    sgl.hex
    ${ResourceMismatch-DefaultControlListLink}=    Set Variable If     ${old_pid} == ${current_pid}     ${True}    ${False} 
    Set Suite Variable    ${ResourceMismatch-DefaultControlListLink}  

Ieee2030.5-Aggregator-DefaultDerControl-ChangeDerProgramListLinnFsaList
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_1Aggre_2Device_fsaPoll_20sec}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ListLinkChange_test}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    sleep    10s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${5600}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    verify command is being written to point    ${704}    WMaxLimPctEna       fixed      ${0}     ${1}
    verify command is being written to point    ${704}    WMaxLimPct          fixed      ${0}     ${43}
    Log To Console    Default Controls written to sunspec modbus.
    Log To Console    Changing the der program list link of device1 to same as of device2.
    Update resource in 2030.5 server    /FunctionSetAssignmentsList/fsal1/fsa1    DERProgramListLink    /DERProgramList/dpl2
    sleep    20s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${3900}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

Ieee2030.5-Aggregator-DefaultDerControl-ChangeFsaListLinnEndDeviceList
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_1Aggre_2Device_EndDevicePoll_20sec}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ListLinkChange_test}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    Get old process id      sgl.hex    
    sleep    10s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${5600}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    verify command is being written to point    ${704}    WMaxLimPctEna       fixed      ${0}     ${1}
    verify command is being written to point    ${704}    WMaxLimPct          fixed      ${0}     ${43}
    Log To Console    Default Controls written to sunspec modbus.
    Log To Console    Changing the fsa list link in end device of device1 to same as of device2.
    Update resource in 2030.5 server    /EndDeviceList/edev1/SolarDev1    FunctionSetAssignmentsListLink    /FunctionSetAssignmentsList/fsal2
    sleep    20s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${3900}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    #Ieee2030-GetResource-ResourceMismatch verification
    Update resource in 2030.5 server    /EndDeviceList/edev1/SolarDev1    FunctionSetAssignmentsListLink    /DERControlList/dercl1
    Sleep     22s
    ${current_pid}=    Wait until keyword succeeds    3x    2s    Get process pid    sgl.hex
    ${ResourceMsmatch-FsalistLink}=    Set Variable If     ${old_pid} == ${current_pid}     ${True}    ${False} 
    Set Suite Variable    ${ResourceMsmatch-FsalistLink}  

Ieee2030.5-Aggregator-DefaultDerControl-RemoveDefaultDERControlLinkFromDerPorgramList
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change         
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_1Aggre_2Device}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ListLinkChange_test}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    sleep    10s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${5600}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    verify command is being written to point    ${704}    WMaxLimPctEna       fixed      ${0}     ${1}
    verify command is being written to point    ${704}    WMaxLimPct          fixed      ${0}     ${43}
    Log To Console    Default Controls written to sunspec modbus.
    Log To Console    Changing the default control link of device1 to NULL.
    Update resource in 2030.5 server to NULL    /DERProgramList/dpl1/dp1    DefaultDERControlLink
    sleep    10s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${0}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${5600}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

Ieee2030.5-Aggregator-DefaultDerControl-RemoveDerProgramListLinkFromFsaList
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_1Aggre_2Device_fsaPoll_20sec}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ListLinkChange_test}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    sleep    10s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${5600}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    verify command is being written to point    ${704}    WMaxLimPctEna       fixed      ${0}     ${1}
    verify command is being written to point    ${704}    WMaxLimPct          fixed      ${0}     ${43}
    Log To Console    Default Controls written to sunspec modbus.
    Log To Console    Changing the der program list link of device1 to NULL.
    Update resource in 2030.5 server to NULL    /FunctionSetAssignmentsList/fsal1/fsa1    DERProgramListLink
    sleep    20s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${0}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${5600}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

Ieee2030.5-Aggregator-DefaultDerControl-RemoveFsaListLinkFromEndDeviceList
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change         
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_1Aggre_2Device_EndDevicePoll_20sec}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ListLinkChange_test}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    sleep    10s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${5600}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    verify command is being written to point    ${704}    WMaxLimPctEna       fixed      ${0}     ${1}
    verify command is being written to point    ${704}    WMaxLimPct          fixed      ${0}     ${43}
    Log To Console    Default Controls written to sunspec modbus.
    Log To Console    Changing the fsa list link in end device of device1 to NULL.
    Update resource in 2030.5 server to NULL    /EndDeviceList/edev1/SolarDev1    FunctionSetAssignmentsListLink
    sleep    20s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${0}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${5600}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

Ieee2030.5-Aggregator-ScheduledDerControl-RemoveControlListLinkFromDerPorgramList
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_1Aggre_2Device}
    ...    AND    Log to console    2 Active Control scheduled for 500 seconds.
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl1}    ${0}
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl2}    ${0}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ListLinkChange_test}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    sleep    10s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${1100}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    verify command is being written to point    ${704}    WMaxLimPctEna       fixed      ${0}     ${1}
    verify command is being written to point    ${704}    WMaxLimPct          fixed      ${0}     ${44}
    Log To Console    Der Controls written to sunspec modbus.
    Log To Console    Changing the der control link of device1 to NULL.
    Update resource in 2030.5 server to NULL    /DERProgramList/dpl1/dp1    DERControlListLink
    sleep    10s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${5600}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

Ieee2030.5-Aggregator-ScheduledDerControl-RemoveDerProgramListLinkFromFsaList
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_1Aggre_2Device_fsaPoll_20sec}
    ...    AND    Log to console    2 Active Control scheduled for 500 seconds.
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl1}    ${0}
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl2}    ${0}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ListLinkChange_test}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    # sleep    20s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}    ${TRUE}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${1100}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    verify command is being written to point    ${704}    WMaxLimPctEna       fixed      ${0}     ${1}
    verify command is being written to point    ${704}    WMaxLimPct          fixed      ${0}     ${44}
    Log To Console    Default Controls written to sunspec modbus.
    Log To Console    Changing the der program list link of device1 to NULL.
    Update resource in 2030.5 server to NULL    /FunctionSetAssignmentsList/fsal1/fsa1    DERProgramListLink
    sleep    20s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${0}    ${TRUE}

Ieee2030.5-Aggregator-ScheduledDerControl-RemoveFsaListLinkFromEndDeviceList
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_1Aggre_2Device_EndDevicePoll_20sec}
    ...    AND    Log to console    2 Active Control scheduled for 500 seconds.
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl1}    ${0}
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl2}    ${0}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ListLinkChange_test}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    # sleep    20s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}    ${TRUE}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${1100}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    verify command is being written to point    ${704}    WMaxLimPctEna       fixed      ${0}     ${1}
    verify command is being written to point    ${704}    WMaxLimPct          fixed      ${0}     ${44}
    Log To Console    Default Controls written to sunspec modbus.
    Log To Console    Changing the fsa list link in end device of device1 to NULL.
    Update resource in 2030.5 server to NULL    /EndDeviceList/edev1/SolarDev1    FunctionSetAssignmentsListLink
    sleep    25s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${0}    ${TRUE}
    # verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${1100}
    # verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

Ieee2030.5-Aggregator-ScheduledDerControl-ChangeControlListLinnDerPorgramList
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_1Aggre_2Device}
    ...    AND    Log to console    2 Active Control scheduled for 500 seconds.
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl1}    ${0}
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl2}    ${0}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ListLinkChange_test}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    sleep    10s
    Get old process id      sgl.hex
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${1100}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    verify command is being written to point    ${704}    WMaxLimPctEna       fixed      ${0}     ${1}
    verify command is being written to point    ${704}    WMaxLimPct          fixed      ${0}     ${44}
    Log To Console    Der Controls written to sunspec modbus.
    Log To Console    Changing the der control link of device1 to NULL.
    Update resource in 2030.5 server    /DERProgramList/dpl1/dp1    DERControlListLink    /DERControlList/dercl2
    sleep    20s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${3300}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    #IEEE2030Aggregator-ResourceMismatch-DERControlListLink verification
    Update resource in 2030.5 server    /DERProgramList/dpl1/dp1    DERControlListLink    /FunctionSetAssignmentsList/fsal1
    Update resource in 2030.5 server    /DERProgramList/dpl1/dp1    DERCurveListLink    /FunctionSetAssignmentsList/fsal1
    Sleep     22s
    ${current_pid}=    Wait until keyword succeeds    3x    2s    Get process pid    sgl.hex
    ${ResourceMismatch-DERControlListLink}=    Set Variable If     ${old_pid} == ${current_pid}     ${True}    ${False} 
    ${ResourceMismatch-DERCurveListLink}=    Set Variable If     ${old_pid} == ${current_pid}     ${True}    ${False} 
    Set Suite Variable    ${ResourceMismatch-DERCurveListLink}
    Set Suite Variable    ${ResourceMismatch-DERControlListLink}  

Ieee2030.5-Aggregator-ScheduledDerControl-ChangeDerProgramListLinnFsaList
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_1Aggre_2Device_fsaPoll_20sec}
    ...    AND    Log to console    2 Active Control scheduled for 500 seconds.
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl1}    ${0}
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl2}    ${0}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ListLinkChange_test}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    sleep    10s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${1100}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    verify command is being written to point    ${704}    WMaxLimPctEna       fixed      ${0}     ${1}
    verify command is being written to point    ${704}    WMaxLimPct          fixed      ${0}     ${44}
    Log To Console    Der Controls written to sunspec modbus.
    Log To Console    Changing the der control link of device1 to same as of device2.
    Update resource in 2030.5 server    /FunctionSetAssignmentsList/fsal1/fsa1    DERProgramListLink    /DERProgramList/dpl2
    sleep    20s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${3300}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

Ieee2030.5-Aggregator-ScheduledDerControl-ChangeFsaListLinnEndDeviceList
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}   
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_1Aggre_2Device_EndDevicePoll_20sec}
    ...    AND    Log to console    2 Active Control scheduled for 500 seconds.
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl1}    ${0}
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl2}    ${0}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ListLinkChange_test}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    sleep    10s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${1100}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    verify command is being written to point    ${704}    WMaxLimPctEna       fixed      ${0}     ${1}
    verify command is being written to point    ${704}    WMaxLimPct          fixed      ${0}     ${44}
    Log To Console    Der Controls written to sunspec modbus.
    Log To Console    Changing the fsa list link in end device of device1 to same as of device2.
    Update resource in 2030.5 server    /EndDeviceList/edev1/SolarDev1    FunctionSetAssignmentsListLink    /FunctionSetAssignmentsList/fsal2
    sleep    20s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${3300}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

Ieee2030.5-Aggregator-ScheduledDerControl-RemoveControlListLinkFromDerPorgramList-AddSameControlBack
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_1Aggre_2Device}
    ...    AND    Log to console    2 Active Control scheduled for 500 seconds.
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl1}    ${0}
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl2}    ${0}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ListLinkChange_test}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    sleep    10s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${1100}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    verify command is being written to point    ${704}    WMaxLimPctEna       fixed      ${0}     ${1}
    verify command is being written to point    ${704}    WMaxLimPct          fixed      ${0}     ${44}
    Log To Console    Der Controls written to sunspec modbus.
    Log To Console    Changing the der control link of device1 to NULL.
    Update resource in 2030.5 server to NULL    /DERProgramList/dpl1/dp1    DERControlListLink
    sleep    20s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${5600}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}
    Log To Console    Default Der Controls written to sunspec modbus.
    Log To Console    Changing the der control link of device1 to actual link.
    Update resource in 2030.5 server    /DERProgramList/dpl1/dp1    DERControlListLink    /DERControlList/dercl1
    sleep    20s 
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${1100}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

Ieee2030.5-Aggregator-ScheduledDerControl-RemoveDerProgramListLinnFsaList-AddSameProgramListBack
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_1Aggre_2Device_fsaPoll_20sec}
    ...    AND    Log to console    2 Active Control scheduled for 500 seconds.
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl1}    ${0}
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl2}    ${0}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ListLinkChange_test}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    # sleep    10s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}    ${TRUE}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${1100}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    verify command is being written to point    ${704}    WMaxLimPctEna       fixed      ${0}     ${1}
    verify command is being written to point    ${704}    WMaxLimPct          fixed      ${0}     ${44}
    Log To Console    Der Controls written to sunspec modbus.
    Log To Console    Changing the der program list link of device1 to NULL.
    Update resource in 2030.5 server to NULL    /FunctionSetAssignmentsList/fsal1/fsa1    DERProgramListLink
    sleep    20s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${0}    ${TRUE}
    Log To Console    Control Disable written to sunspec modbus.
    Log To Console    Changing the der program list link of device1 to actual link.
    Update resource in 2030.5 server    /FunctionSetAssignmentsList/fsal1/fsa1    DERProgramListLink    /DERProgramList/dpl1
    sleep    20s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}    ${TRUE}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${1100}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

Ieee2030.5-Aggregator-ScheduledDerControl-RemoveFsaListLinnEndDeviceList-AddSameFsaListBack
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_1Aggre_2Device_EndDevicePoll_20sec}
    ...    AND    Log to console    2 Active Control scheduled for 500 seconds.
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl1}    ${0}
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_1Aggre_2Device_ScheduleControl2}    ${0}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ListLinkChange_test}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    # sleep    10s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}    ${TRUE}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${1100}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

    verify command is being written to point    ${704}    WMaxLimPctEna       fixed      ${0}     ${1}
    verify command is being written to point    ${704}    WMaxLimPct          fixed      ${0}     ${44}
    Log To Console    Default Controls written to sunspec modbus.
    Log To Console    Changing the fsa list link in end device of device1 to NULL.
    Update resource in 2030.5 server to NULL    /EndDeviceList/edev1/SolarDev1    FunctionSetAssignmentsListLink
    sleep    20s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${0}    ${TRUE}
    Log To Console    Control Disabled written to sunspec modbus.
    Log To Console    Changing the der program list link of device1 to actual link.
    Update resource in 2030.5 server    /EndDeviceList/edev1/SolarDev1    FunctionSetAssignmentsListLink    /FunctionSetAssignmentsList/fsal1
    sleep    20s
    verify command is being written to point    ${704}    PFWAbsEna       fixed          ${0}     ${1}    ${TRUE}
    verify command is being written to point    ${704}    PFWAbs.PF       repeating      ${1}     ${1100}
    verify command is being written to point    ${704}    PFWAbs.Ext      repeating      ${1}     ${1}

Ieee2030.5ClientDeletionOfActiveControl-After-RemovalOfDerControllistlinkFromDerPgm
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}  
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_remove_control_list}
    ...    AND    Log to console    Active Control scheduled for 500 seconds.
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_ScheduleControl3}    ${0}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_controllist_revomal}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions
    sleep    10s
    
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${3}
    Apply configuration
    ${oldid}=    Get process pid    sgl.hex
    Check whether process port established    sgl.hex    1883
    Start_Traff_Monitor    ${1}    ${2}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    length should be     ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${recvdMsg1}=    Set variable    ${recvdMsg}[1]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1}  
    ${value}=    Get value from json    ${recvdMsg1}    $.value
    ${value}=    Set variable    ${value}[0]
    Log    ${value}
    Should Be Equal As Numbers    ${value}    ${9999}  
    Log To Console    Changing the der control link of device1 to NULL.
    Update resource in 2030.5 server to NULL    /DERProgramList/dpl1/dp1    DERControlListLink
    sleep    50s
    delete Element      /DERControlList/dercl1     dercl1    /DERControlList/dercl1/derc1
    # ${recvdMsg1}=    Set variable    ${recvdMsg}[2]
    # ${recvdMsg1}=    Convert string to json    ${recvdMsg1}  
    # ${value}=    Get value from json    ${recvdMsg1}    $.value
    # ${value}=    Set variable    ${value}[0]
    # Log    ${value}
    # Should Be Equal As Numbers    ${value}    ${8888} 
    ${newid}=    Get process pid    sgl.hex
    Should be equal as Numbers    ${oldid}    ${newid}
Ieee2030.5Client-DelayinOfDerResourceResponses
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server    ${2030_5_srv_config_multider_status}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1b
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 00
    ...    AND    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 1d
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${101}    PPVphCA    fixed    ${0}    00 1f
    ...    AND    change value in simulator    ${101}    PhVphA    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PhVphB    fixed    ${0}    00 2b
    ...    AND    change value in simulator    ${101}    PhVphC    fixed    ${0}    00 2c
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_status_block}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration    
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ...    AND    post teardown actions

    
    ${oldid}=    Get process pid    sgl.hex
    Sleep    15s
    ${response}=    Post To Url    ${ext_url}   /respblock?status=block 
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    sleep    20s
    ${newid}=    Get process pid    sgl.hex
    Should be equal as Numbers    ${oldid}    ${newid}

Ieee2030.5Client-FSAList-503Response
    [Documentation]    protocol_ieee20305sx       2030_link_change_test_ASAN_crashes_are_tested
    [Tags]      protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server     ${db_config_opmodfixedw_generic}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_2030_5_controls_fsa503}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    stop 2030.5 server
    ...    AND    MQTTLibrary.Disconnect


    ${response}=    Post To Url    ${ext_url}     /fsaresperror?status=block
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    Sleep    3s
    Apply configuration
    Get old process id      sgl.hex
    Start_Traff_Monitor    ${1}    ${2}
    sleep    20s
    Check whether process pid has not changed      sgl.hex      ${old_pid}

Ieee2030.5-OpModfixedW-DisableControl-DefaultDerControlList-Removed
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server     ${2030_5_srv_DERCtrl_LinkRemovedFromDerPgmList}  
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}  
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_DefaultCtrlRemoved}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    10x        1s    fetch value and check if written    ${63001}      int16_11     repeating     ${0}     ${50}
    fetch value and check if written    ${63001}      int16_11     repeating     ${1}     ${1}
    
    Update resource in 2030.5 server to NULL    /DERProgramList/derpl/1    DefaultDERControlLink

    Wait Until Keyword Succeeds    12x        1s    fetch value and check if written    ${63001}      int16_11     repeating     ${1}     ${0}

Ieee2030.5-OpModfixedW-DisableControl-ActivePower-Removed
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server     ${2030_5_srv_DERCtrl_ActPowerRemoved}  
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}  
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_DefaultCtrlRemoved}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    10x        1s    fetch value and check if written    ${63001}      int16_11     repeating     ${0}     ${50}
    fetch value and check if written    ${63001}      int16_11     repeating     ${1}     ${1}

    Update resource in 2030.5 server    /DERProgramList/derpl/1    DefaultDERControlLink    /DefaultDERControl/2

    Wait Until Keyword Succeeds    12x        1s    fetch value and check if written    ${63001}      int16_11     repeating     ${1}     ${0}

Ieee2030.5-OpModEnergize-DisableControlMode-NoAction-DefaultDerControlList-Removed
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server     ${2030_5_srv_OpModEnergize_DERCtrlRemoved}  
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}  
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_opmodenergise_NoAction_DefCtrlListRemoved}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    10x      1s    fetch value and check if written    ${63001}      int16_11     repeating     ${0}     ${1}
    
    Update resource in 2030.5 server to NULL    /DERProgramList/derpl/1    DefaultDERControlLink

    Wait Until Keyword Succeeds    10x      1s    fetch value and check if written    ${63001}      int16_11     repeating     ${0}     ${1}

Ieee2030.5-OpModEnergize-DisableControlMode-ToggleState-DefaultDerControlList-Removed
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server     ${2030_5_srv_OpModEnergize_DERCtrlRemoved}  
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}  
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_opmodenergise_toggleState_DefCtrlListRemoved}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    10x      1s    fetch value and check if written    ${63001}      int16_11     repeating     ${0}     ${1}
    
    Update resource in 2030.5 server to NULL    /DERProgramList/derpl/1    DefaultDERControlLink

    Wait Until Keyword Succeeds    10x      1s    fetch value and check if written    ${63001}      int16_11     repeating     ${0}     ${0}

Ieee2030.5-OpModEnergize-DisableControl-DefaultDerControlList-Removed-whileScheduleControl-Active
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}   
    ...    AND    Configure 2030.5 server     ${2030_5_srv_OpModEnergize_SchCtrlPresent_DERCtrlRemoved}  
    ...    AND    Log to console    Active Control 1 scheduled for 15 seconds.
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_ScheduleControl4}    ${30}
    ...    AND    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}  
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_opmodenergise_schctrlPresent_DefCtrlListRemoved}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    30x      1s    fetch value and check if written    ${63001}      int16_11     repeating     ${0}     ${1}
    
    Update resource in 2030.5 server to NULL    /DERProgramList/program1/1    DefaultDERControlLink

    Wait Until Keyword Succeeds    22x      1s    fetch value and check if written    ${63001}      int16_11     repeating     ${0}     ${0}

Ieee2030.5-OpModFixedW-DisableControl-DefaultDerControlList-Removed-whileScheduleControl-Active
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    
    ...    AND    Configure 2030.5 server     ${2030_5_srv_OpModFixedW_SchCtrlPresent_DERCtrlRemoved}  
    ...    AND    Log to console    Active Control 1 scheduled for 15 seconds.
    ...    AND    Schedule controls in server db file    ${2030_5_srv_config_ScheduleControl5}    ${30}
    ...    AND    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_opmodfixedw_schctrlPresent_DefCtrlListRemoved} 
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    6x        1s    fetch value and check if written    ${704}       WSetEna       fixed         ${0}     ${1}
    fetch value and check if written    ${704}       WSetPct       fixed         ${0}     ${1111}

    Wait Until Keyword Succeeds    30x       1s    fetch value and check if written    ${704}       WSetPct       fixed         ${0}     ${2222}
    fetch value and check if written    ${704}       WSetEna       fixed         ${0}     ${1}

    Update resource in 2030.5 server to NULL    /DERProgramList/program1/1    DefaultDERControlLink
    
    Wait Until Keyword Succeeds    22x        1s    fetch value and check if written    ${704}       WSetEna       fixed         ${0}     ${0}

Ieee2030.5-OpModfixedW-OpModEnergize-DisableControl-DefaultDerControlList-Removed
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx       x_2030_link_change
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}   
    ...    AND    Configure 2030.5 server     ${2030_5_srv_OpModFixedW_OpModEnergize_DERCtrlRemoved}  
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_common}  
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_opmodfixedw_opmodenergize_DefCtrlListRemoved}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Wait until keyword succeeds    15x    2s    Get process pid    sgl.hex
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    10x        1s    fetch value and check if written    ${704}       WSetPct       fixed         ${0}     ${50}
    fetch value and check if written    ${704}       WSetEna       fixed         ${0}     ${1}
    Wait Until Keyword Succeeds    10x        1s    fetch value and check if written    ${63001}     uint16_11     repeating     ${0}     ${1}
    
    Update resource in 2030.5 server to NULL    /DERProgramList/derpl/1    DefaultDERControlLink

    Wait Until Keyword Succeeds    10x        1s    fetch value and check if written    ${704}      WSetEna       fixed         ${0}     ${0}
    Wait Until Keyword Succeeds    10x        1s    fetch value and check if written    ${63001}     uint16_11     repeating     ${0}     ${1}

Ieee2030-GetResource-ResourceMismatch
    [Documentation]    = Configure a ctrl usecase in sct using 2030 client. In server modify the fsa link as def ctrl link when communication is up. After this check communication .
    [tags]    protocol_ieee20305sx       x_2030_link_change         
    Pass execution If     ${ResourceMsmatch-FsalistLink}     ${True}   #set by tc:Ieee2030.5-Aggregator-DefaultDerControl-ChangeFsaListLinnEndDeviceList
IEEE2030Aggregator-ResourceMismatch-DefaultControlListLink
    [Documentation]    = To verify that changing the DefaultControlListLink to an incorrect reference shows a resource mismatch error and continues to execute
    [tags]    protocol_ieee20305sx       x_2030_link_change       
    Pass execution If     ${ResourceMismatch-DefaultControlListLink}     ${True}   #set by tc:Ieee2030.5-Aggregator-DefaultDerControl-ChangeDefaultDERControlInDerPorgramList
IEEE2030Aggregator-ResourceMismatch-DERControlListLink
    [Documentation]    = To verify that changing the DERControlListLink to an incorrect reference shows a resource mismatch error and continues to execute
    [tags]    protocol_ieee20305sx       x_2030_link_change       
    Pass execution If     ${ResourceMismatch-DERControlListLink}     ${True}   #set by tc:Ieee2030.5-Aggregator-ScheduledDerControl-ChangeControlListLinnDerPorgramList
IEEE2030Aggregator-ResourceMismatch-DERCurveListLink
    [Documentation]    = To verify that changing the DERCurveListLink to an incorrect reference shows a resource mismatch error and continues to execute
    [tags]    protocol_ieee20305sx       x_2030_link_change       
    Pass execution If     ${ResourceMismatch-DERCurveListLink}     ${True}    #depedent tc:Ieee2030.5-Aggregator-ScheduledDerControl-ChangeControlListLinnDerPorgramList
IEEE2030.5-FSA-ProgramListLink-Deletion-Handling 
    [Documentation]    = Verify that the IEEE 2030.5 Client correctly handles the deletion of an FSA List Link from an End Device before the next FSA List poll and stops polling the removed link. 
    [tags]    protocol_ieee20305sx       x_2030_link_change       
        [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    2030.5.docker_tag=V4
    ...    AND    Configure 2030.5 server     ${2030.5-FSA-ProgramListLink-NoProgramList}  
    ...    AND    Set 2030.5 ip    ${IEEE2030.5-FSA-ProgramListLink-Deletion-Handling}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ${response}=    Get DER Program List    FAKE
    log    ${response.status_code}
    Should Be Equal    ${response.status_code}    ${404}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Pollcount Should Increase By    /FunctionSetAssignmentsList/fsa    1    30
    Update resource in 2030.5 server to NULL    /EndDeviceList/edev1/1    FunctionSetAssignmentsListLink   
    Pollcount Should Increase By    /EndDeviceList/edev1    1    30
    Run Keyword And Expect Error    *    Pollcount Should Increase By    /FunctionSetAssignmentsList/fsa    1    30

IEEE2030.5-FSA-ProgramListLink-Deletion-Readdition-Handling  
    [Documentation]    = Verify that the IEEE 2030.5 Client correctly handles the deletion of an FSA List Link from an End Device before the next FSA List poll and stops polling the removed link. 
    [tags]    protocol_ieee20305sx       x_2030_link_change        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    2030.5.docker_tag=V4
    ...    AND    Configure 2030.5 server     ${2030.5-FSA-ProgramListLink-NoProgramList}  
    ...    AND    Set 2030.5 ip    ${IEEE2030.5-FSA-ProgramListLink-Deletion-Handling}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Stop Firmware
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ${response}=    Get DER Program List    FAKE
    Should Be Equal    ${response.status_code}    ${404}
    start firmware
    # log to console    waiting for you to start firmware manually......
    # sleep    200s
    Start_Traff_Monitor    ${1}    ${2}
    Pollcount Should Increase By    /FunctionSetAssignmentsList/fsa    1    30
    ${response}=    Get DER Program List    FAKE
    Should Be Equal    ${response.status_code}    ${404}
    Update resource in 2030.5 server to NULL    /EndDeviceList/edev1/1    FunctionSetAssignmentsListLink  
    Pollcount Should Increase By    /EndDeviceList/edev1    1    30 
    Run Keyword And Expect Error    *    Pollcount Should Increase By    /FunctionSetAssignmentsList/fsa    1    30  
    Update resource in 2030.5 server    /EndDeviceList/edev1/1    FunctionSetAssignmentsListLink    /FunctionSetAssignmentsList/fsa
    Pollcount Should Increase By    /EndDeviceList/edev1    1    30
    Pollcount Should Increase By    /FunctionSetAssignmentsList/fsa    1    30

IEEE2030.5-ControlResponse-Default404-Handling 
    [Documentation]    = Verify that the IEEE 2030.5 Client correctly handles the deletion of an FSA List Link from an End Device before the next FSA List poll and stops polling the removed link. 
    [tags]    protocol_ieee20305sx       x_2030_link_change                
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    2030.5.docker_tag=V4
    ...    AND    Configure 2030.5 server     ${2030.5-FSA-ProgramListLink-NoProgramList}  
    ...    AND    Set 2030.5 ip    ${IEEE2030.5-FSA-ProgramListLink-Deletion-Handling}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ${old_pid}=    get process pid    sgl.hex
    ${response}=    Get From Url    ${ext_url}    /DefaultDERControl/1
    Should Be Equal    ${response.status_code}    ${200}
    Post Status API For    defControl    404
    ${response}=    Get From Url    ${ext_url}    /DefaultDERControl/1
    Should Be Equal    ${response.status_code}    ${404}
    Pollcount Should Increase By    /EndDeviceList/edev1    2    30
    ${new_pid}=    get process pid    sgl.hex
    Should be equal    ${old_pid}    ${new_pid}
    Post Status API For    defControl    0

IEEE2030.5-ControlList-Response404-Handling  
    [Documentation]    = Verify that the IEEE 2030.5 Client correctly handles the deletion of an FSA List Link from an End Device before the next FSA List poll and stops polling the removed link. 
    [tags]    protocol_ieee20305sx       x_2030_link_change            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    2030.5.docker_tag=V4
    ...    AND    Configure 2030.5 server     ${2030.5-FSA-ProgramListLink-NoProgramList}  
    ...    AND    Set 2030.5 ip    ${IEEE2030.5-FSA-ProgramListLink-Deletion-Handling}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ${old_pid}=    get process pid    sgl.hex
    ${response}=    Get From Url    ${ext_url}    /DERControlList/dercl1
    Should Be Equal    ${response.status_code}    ${200}
    Post Status API For    ctrlList    404
    ${response}=    Get From Url    ${ext_url}    /DERControlList/dercl1
    Should Be Equal    ${response.status_code}    ${404}
    Pollcount Should Increase By    /EndDeviceList/edev1    2    30
    ${new_pid}=    get process pid    sgl.hex
    Should be equal    ${old_pid}    ${new_pid}
    Post Status API For    ctrlList    0

IEEE2030.5-CurveList-Response404-Handling
    [Documentation]    = Verify that the IEEE 2030.5 Client correctly handles the deletion of an FSA List Link from an End Device before the next FSA List poll and stops polling the removed link. 
    [tags]    protocol_ieee20305sx       x_2030_link_change            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    2030.5.docker_tag=V4
    ...    AND    Configure 2030.5 server     ${2030.5-FSA-ProgramListLink-NoProgramList}  
    ...    AND    Set 2030.5 ip    ${IEEE2030.5-FSA-ProgramListLink-Deletion-Handling}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ${old_pid}=    get process pid    sgl.hex
    ${response}=    Get From Url    ${ext_url}    /DERCurveList/curve1
    Should Be Equal    ${response.status_code}    ${200}
    Post Status API For    curveList    404
    ${response}=    Get From Url    ${ext_url}    /DERCurveList/curve1
    Should Be Equal    ${response.status_code}    ${404}
    Pollcount Should Increase By    /EndDeviceList/edev1    2    30
    ${new_pid}=    get process pid    sgl.hex
    Should be equal    ${old_pid}    ${new_pid}
    Post Status API For    curveList    0


IEEE2030.5-DERList-Response404-Handling
    [Documentation]    = Verify that the IEEE 2030.5 Client correctly handles the deletion of an FSA List Link from an End Device before the next FSA List poll and stops polling the removed link. 
    [tags]    protocol_ieee20305sx       x_2030_link_change            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    2030.5.docker_tag=V4
    ...    AND    Configure 2030.5 server     ${2030.5-FSA-ProgramListLink-NoProgramList}  
    ...    AND    Set 2030.5 ip    ${IEEE2030.5-FSA-ProgramListLink-Deletion-Handling}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ${old_pid}=    get process pid    sgl.hex
    ${response}=    Get From Url    ${ext_url}    /EndDeviceList/edev1/1/der
    Should Be Equal    ${response.status_code}    ${200}
    Post Status API For    derList    404
    ${response}=    Get From Url    ${ext_url}    /EndDeviceList/edev1/1/der
    Should Be Equal    ${response.status_code}    ${404}
    Pollcount Should Increase By    /EndDeviceList/edev1    2    30
    ${new_pid}=    get process pid    sgl.hex
    Should be equal    ${old_pid}    ${new_pid}
    Post Status API For    derList    0

IEEE2030.5-EndDeviceList-Response404-Handling
    [Documentation]    = Verify that the IEEE 2030.5 Client correctly handles the deletion of an FSA List Link from an End Device before the next FSA List poll and stops polling the removed link. 
    [tags]    protocol_ieee20305sx       x_2030_link_change            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    2030.5.docker_tag=V4
    ...    AND    Configure 2030.5 server     ${2030.5-FSA-ProgramListLink-NoProgramList}  
    ...    AND    Set 2030.5 ip    ${IEEE2030.5-FSA-ProgramListLink-Deletion-Handling}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ${old_pid}=    get process pid    sgl.hex
    ${response}=    Get From Url    ${ext_url}    /EndDeviceList/edev1
    Should Be Equal    ${response.status_code}    ${200}
    Post Status API For    endDeviceList    404
    ${response}=    Get From Url    ${ext_url}    /EndDeviceList/edev1
    Should Be Equal    ${response.status_code}    ${404}
    Pollcount Should Increase By    /EndDeviceList/edev1    2    30
    ${new_pid}=    get process pid    sgl.hex
    Should be equal    ${old_pid}    ${new_pid}
    Post Status API For    endDeviceList    0

IEEE2030.5-ProgramList-Response404-Handling
    [Documentation]    = Verify that the IEEE 2030.5 Client correctly handles the deletion of an FSA List Link from an End Device before the next FSA List poll and stops polling the removed link. 
    [tags]    protocol_ieee20305sx       x_2030_link_change            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    2030.5.docker_tag=V4
    ...    AND    Configure 2030.5 server     ${2030.5-FSA-ProgramListLink-NoProgramList}  
    ...    AND    Set 2030.5 ip    ${IEEE2030.5-FSA-ProgramListLink-Deletion-Handling}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ${old_pid}=    get process pid    sgl.hex
    ${response}=    Get From Url    ${ext_url}    /DERProgramList/derpl
    Should Be Equal    ${response.status_code}    ${200}
    Post Status API For    programList    404
    ${response}=    Get From Url    ${ext_url}    /DERProgramList/derpl
    Should Be Equal    ${response.status_code}    ${404}
    Pollcount Should Increase By    /EndDeviceList/edev1    2    30
    ${new_pid}=    get process pid    sgl.hex
    Should be equal    ${old_pid}    ${new_pid}
    Post Status API For    programList    0

IEEE2030.5-ProgramList-Response404-TCPReconnection
    [Documentation]    = Verify that the IEEE 2030.5 Client correctly handles the deletion of an FSA List Link from an End Device before the next FSA List poll and stops polling the removed link. 
    [tags]    protocol_ieee20305sx       x_2030_link_change            
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    2030.5.docker_tag=V4
    ...    AND    Configure 2030.5 server     ${2030.5-FSA-ProgramListLink-NoProgramList}  
    ...    AND    Set 2030.5 ip    ${IEEE2030.5-FSA-ProgramListLink-Deletion-Handling}
    ...    AND    delete communication logs
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    ${old_pid}=    get process pid    sgl.hex
    Update resource in 2030.5 server    /FunctionSetAssignmentsList/fsa/1    DERProgramListLink    /DERProgramList/derpl
    ${response}=    Get From Url    ${ext_url}    /DERProgramList/derpl
    Should Be Equal    ${response.status_code}    ${200}
    Post Status API For    programList    404
    ${response}=    Get From Url    ${ext_url}    /DERProgramList/derpl
    Should Be Equal    ${response.status_code}    ${404}
    Update resource in 2030.5 server    /FunctionSetAssignmentsList/fsa/1    DERProgramListLink    /DERProgramList/derpl
    Pollcount Should Increase By    /DERProgramList/derpl    2    40
    stop 2030.5 server
    start 2030.5 server    2030.5.docker_tag=V4
    Configure 2030.5 server     ${2030.5-FSA-ProgramListLink-NoProgramList} 
    Pollcount Should Increase By    /FunctionSetAssignmentsList/fsa    2    30
    ${new_pid}=    get process pid    sgl.hex
    Should be equal    ${old_pid}    ${new_pid}
    Post Status API For    programList    0