*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

*** Variables ***

${db_srv_ScheduledControls}                          ${serverdbDir}/2030_5_srv_ScheduledControls.xml
${config_ScheduledControls}                          ${2030.5FilesDir}/2030_5_ScheduledControls.xml

${db_srv_defaultScheduledControl}                    ${serverdbDir}/2030_5_srv_defaultScheduled.xml
${config_defaultScheduledControl}                    ${2030.5FilesDir}/2030_5_defaultScheduled.xml

${db_srv_EnddeviceDelete_ScheduledControl}           ${serverdbDir}/2030_5_srv_deleteenddevice_scheduleactive.xml
${config_DeleteEnddevice_Activecontrol}              ${2030.5FilesDir}/2030_5_DeleteEnddevice_Activecontrol.xml


${sunspecConfig_ScheduledControls}                  ${2030.5FilesDir}/dev_map_ScheduledControls.xml
${sunspecConfig_db_blank}                           ${2030.5FilesDir}/dev_map_700Series.xml

${db_srv_noConnectivity_defaultControl}             ${serverdbDir}/2030_5_srv_noConnectivity_defaultControl.xml
${db_srv_noConnectivity_scheduledControl}           ${serverdbDir}/2030_5_srv_noconnectivity_scheduleactive.xml
${config_noConnectivity_scheduledControl}           ${2030.5FilesDir}/2030_5_noconnectivity_config.xml

*** Keywords ***
Schedule all controls
    FOR     ${i}    IN RANGE    ${1}    ${27}
        ${fileNo}=    Convert To String    ${i}
        ${location}=     Set interval_start in dbconfig    ${serverdbDir}/2030_5_ScheduledControls_${fileNo}.xml
        Configure 2030.5 server    ${location}
    END

*** Test Cases ***


Ieee2030.5-DirectClient-24ScheduledDerControlEvents
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    Schedule all controls
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_ScheduledControls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ScheduledControls}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_ScheduledControl.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${3}    ${2}
    [Teardown]    Run Keywords        Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${3}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    # ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper

    Run Keyword And Continue On Failure    verify command is being written to point    ${1}      DA         fixed       ${0}     ${1}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    ActCrv     fixed       ${0}     ${100}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    WinTms     fixed       ${0}     ${100}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    RvrtTms    fixed       ${0}     ${1}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    RmpTms     fixed       ${0}     ${11}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${129}    ActCrv     fixed       ${0}     ${100}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${129}    WinTms     fixed       ${0}     ${1}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${129}    RvrtTms    fixed       ${0}     ${100}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${129}    RmpTms     fixed       ${0}     ${1}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${130}    ActCrv     fixed       ${0}     ${100}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${130}    WinTms     fixed       ${0}     ${1}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${130}    RvrtTms    fixed       ${0}     ${100}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${130}    RmpTms     fixed       ${0}     ${1}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${131}    ActCrv     fixed       ${0}     ${100}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${131}    WinTms     fixed       ${0}     ${1}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${131}    RvrtTms    fixed       ${0}     ${100}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${131}    RmpTms     fixed       ${0}     ${12}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${132}    ActCrv     fixed       ${0}     ${13}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${132}    WinTms     fixed       ${0}     ${14}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${132}    RvrtTms    fixed       ${0}     ${15}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${132}    RmpTms     fixed       ${0}     ${16}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${134}    ActCrv     fixed       ${0}     ${17}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${134}    WinTms     fixed       ${0}     ${18}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${134}    RvrtTms    fixed       ${0}     ${1}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${134}    RmpTms     fixed       ${0}     ${20}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${135}    ActCrv     fixed       ${0}     ${1}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${135}    ModEna     fixed       ${0}     ${1}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${135}    WinTms     fixed       ${0}     ${1}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${135}    RvrtTms    fixed       ${0}     ${1}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${135}    RmpTms     fixed       ${0}     ${1}    ${FALSE}


Ieee2030.5-schedulecontrol-delete-defautcontrol
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultScheduledControl}
    ...    AND    Schedule controls in server db file    ${serverdbDir}/2030_5_scheduledCtrl_dfltScheduled.xml    ${0}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultScheduledControl}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    delete communication logs
    ...    AND    Log To console    Config Applied
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    Run Keyword And Continue On Failure    verify command is being written to point    ${123}    Conn_WinTms     fixed       ${0}     ${7878}    ${TRUE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${123}    Conn_RvrtTms    fixed       ${0}     ${9898}    ${FALSE}
    delete Element      /DERControlList/Control1     Control1    /DERControlList/Control1/1
    sleep      12s
    Run Keyword And Continue On Failure    verify command is being written to point    ${123}    Conn_WinTms     fixed       ${0}     ${8500}    ${TRUE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${123}    Conn_RvrtTms    fixed       ${0}     ${9500}    ${FALSE}

Ieee2030.5Client-DeleteEndDeviceFromServer-OnActiveControl
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_EnddeviceDelete_ScheduledControl}
    ...    AND    Schedule controls in server db file    ${serverdbDir}/2030_5_scheduledCtrl_dfltScheduled.xml    ${30}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_DeleteEnddevice_Activecontrol}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${3}    ${2}
    [Teardown]    Run Keywords        Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${3}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    ${old_pid}=     Get process pid    sgl.hex
    Run Keyword And Continue On Failure    verify command is being written to point    ${121}    WMax     fixed       ${0}     ${8500}    ${TRUE}
    Sleep    20s
    Run Keyword And Continue On Failure    verify command is being written to point    ${121}    WMax    fixed       ${0}     ${7878}    ${FALSE}
    delete Element      /EndDeviceList/edev1     edev1    /EndDeviceList/edev1/1
    sleep    20s
    ${new_pid}=     Wait until keyword succeeds     10x    2s    Get process pid    sgl.hex
    Should Be equal as numbers    ${old_pid}    ${new_pid}
    

Ieee2030.5Client-DeleteEndDeviceFromServer-OnBeforeControlStart
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_EnddeviceDelete_ScheduledControl}
    ...    AND    Schedule controls in server db file    ${serverdbDir}/2030_5_scheduledCtrl_dfltScheduled.xml    ${30}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_DeleteEnddevice_Activecontrol}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${3}    ${2}
    [Teardown]    Run Keywords        Check for Memory Leak
    ...    AND    Run Keyword If Test Failed    get 2030.5server logs
    ...    AND    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${3}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    
    ${old_pid}=    Get process pid    sgl.hex
    Run Keyword And Continue On Failure    verify command is being written to point    ${121}    WMax     fixed       ${0}     ${8500}    ${TRUE}
    delete Element      /EndDeviceList/edev1     edev1    /EndDeviceList/edev1/1
    sleep      13s
    ${new_pid}=     Wait until keyword succeeds     10x    2s    Get process pid    sgl.hex
    Should be equal as numbers    ${old_pid}    ${new_pid} 
