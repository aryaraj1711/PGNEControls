*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../MQTT/mqttPeerResource.robot
Resource                ../../GlobalResources/PortForwarder.robot
Resource                Resource.robot

Resource                ../MQTT/Resource.robot
Library                 MQTTLibrary
Library                 String
Library                 Process
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto    secure=${0}
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

*** Variables ***

${db_defaultcontrol_opModfixedW}                    ${serverdbDir}/2030_5_srv_opModfixedW_offlinedefault.xml
${db_defaultcontrol_opModVoltVar}                   ${serverdbDir}/2030_5_srv_opModVoltVar_offlinedefault.xml
${db_defaultcontrol_opModTargetVar}                 ${serverdbDir}/2030_5_srv_opModTargetVar_offlinedefault.xml
${db_defaultcontrol_opModTargetW}                   ${serverdbDir}/2030_5_srv_opModTargetW_offlinedefault.xml
${db_defaultcontrol_opModFreqDroop}                 ${serverdbDir}/2030_5_srv_opModFreqDroop_offlinedefault.xml
${db_defaultcontrol_defaultControls}                ${serverdbDir}/2030_5_srv_defaultControls_offlinedefault.xml
${db_defaultcontrol_opModMaxLimW}                   ${serverdbDir}/2030_5_srv_opModMaxLimW_offlinedefault.xml
${db_defaultcontrol_opModFixedPFInjectW}            ${serverdbDir}/2030_5_srv_opModFixedPFInjectW_offlinedefault.xml
${db_defaultcontrol_rampTms}                        ${serverdbDir}/2030_5_srv_rampTms_offlinedefault.xml
${db_defaultcontrol_opModEnergize}                  ${serverdbDir}/2030_5_srv_opModEnergize_offlinedefault.xml

#newtestcases

${db_srv_ScheduledControls}                         ${serverdbDir}/db_server_ScheduledControls.xml
${db_srv_defaultControl1}                           ${serverdbDir}/serverConfig_directClient_WithDefault.xml

${db_srv_ScheduleControl_OpModFixedW_1}             ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_OpModFixedW.xml
${db_srv_ScheduleControl_OpModFixedW_2}             ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control2_OpModFixedW.xml




${config_defaultcontrol_opModfixedW}                ${2030.5FilesDir}/2030_5_ctrl_opModfixedW_offlineDefault.xml
${config_defaultcontrol_opModVoltVar}               ${2030.5FilesDir}/2030_5_ctrl_opModVoltVar_offlineDefault.xml
${config_defaultcontrol_opModTargetVar}             ${2030.5FilesDir}/2030_5_ctrl_opModTargetVar_offlinedefault.xml
${config_defaultcontrol_opModTargetW}               ${2030.5FilesDir}/2030_5_ctrl_opModTargetW_offlinedefault.xml
${config_defaultcontrol_opModFreqdroop}             ${2030.5FilesDir}/2030_5_ctrl_opModFreqdroop_offlinedefault.xml
${config_defaultcontrol_defaultControls}            ${2030.5FilesDir}/2030_5_ctrl_defaultControls_offlinedefault.xml
${config_defaultcontrol_opModMaxLimW}               ${2030.5FilesDir}/2030_5_ctrl_opModMaxLimW_offlinedefault.xml
${config_defaultcontrol_opModfixedPFInjectW}        ${2030.5FilesDir}/2030_5_ctrl_opModfixedPFInjectW_offlinedefault.xml
${config_defaultcontrol_rampTms}                    ${2030.5FilesDir}/2030_5_ctrl_rampTms_offlinedefault.xml
${config_defaultcontrol_opModEnergize}              ${2030.5FilesDir}/2030_5_ctrl_opModEnergize_offlinedefault.xml

#newtestcases
${config_NoConnectivityToServerAtControlStartTime}     ${2030.5FilesDir}/2030_5_ctrl_NoConnectivityToServerAtControlStartTime.xml
${config_OfflineDefault_opModfixedW}                   ${2030.5FilesDir}/2030_5_ctrl_OfflineDefault_opModfixedW.xml
${config_OfflineDefault_withportforwarder}             ${2030.5FilesDir}/2030_5_ctrl_OfflineDefault_withportforwarder.xml
${config_CommandFailed_NoAck}                          ${2030.5FilesDir}/2030_5_CommandFailed_NoAck.xml


${sunspecConfig_controls}    ${2030.5FilesDir}/dev_map_controls.xml

${offlineTimeout}    45

${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
${mqtt_sim_path}                    /home/${EXT_DEV_USERNAME}/mqttsim
${mqtt_sim}                         ${TestFilesCommonDir}/MQTT
${mqtt_py}                           mqttsim.py    

${schedule_db_defaultcontrol_opModfixedW}                  ${serverdbDir}/schedule_srv_opModfixedW_offlinedefault.xml

*** Keywords ***
set Schedule control
    [Arguments]    ${servcontrol}
    ${location}=     Set interval_start in dbconfig    ${servcontrol}
    Configure 2030.5 server    ${location}

Get tag value from custom template msg List
    [Arguments]     ${list}    ${lis_index}    ${tag}
    ${recvd}=    Get From List    ${list}     ${lis_index}
    ${recvd}=    Convert string to json    ${recvd} 
    ${recvd}=    Get value from json    ${recvd}    $.${tag} 
    [Return]    ${recvd}[0]

Transfer and run mqtt simulator file to external device
    Log to console    Setting up Mqtt simulator.
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   ${1}
    Put File    ${mqtt_sim}/${mqtt_py}    ${mqtt_sim_path}/${mqtt_py} 
    # Execute command    "python3 ${mqtt_sim_path}/${mqtt_py} ${broker_address} > sim.txt   sudo=True   sudo_password=${EXT_DEV_PASSWORD}    return_stdout=True
    ${handle}=    Start process    python3    ${mqtt_sim_path}/${mqtt_py}     ${broker_address}   
    Set Suite Variable   ${handle}

wait until time reaches
    [Arguments]     ${startTime}
    ${currtime}=    get current time from server
    Run Keyword If   ${currtime} < ${startTime}    FAIL
    ...    ELSE    Sleep    1s

*** Test Cases ***


Ieee2030.5-DirectClient-offlineDefault-FixedPoint
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModfixedW}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_opModfixedW}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    # ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper

    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int16_4       fixed           ${0}     ${95}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${0}     ${0}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${1}     ${95}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int32_3       fixed           ${0}     ${50}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint32_3      fixed           ${0}     ${5555}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int64         fixed           ${0}     ${6666}
    stop 2030.5 server
    Sleep    ${offlineTimeout}s
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int16_4       fixed           ${0}     ${95}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${0}     ${0}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${1}     ${95}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int32_3       fixed           ${0}     ${50}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint32_3      fixed           ${0}     ${5555}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int64         fixed           ${0}     ${6666}

Ieee2030.5-DirectClient-offlineDefault-Curve
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModVoltVar}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_opModVoltVar}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    # ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper


    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    ModEna       fixed        ${0}    ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    ActPt        repeating    ${0}    ${10}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    RmpTms       fixed        ${0}    ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    RmpDecTmm    repeating    ${0}    ${2}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    RmpIncTmm    repeating    ${0}    ${3}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    RmpTms       repeating    ${0}    ${4}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr1         repeating    ${0}    ${100}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V1           repeating    ${0}    ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr2         repeating    ${0}    ${200}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V2           repeating    ${0}    ${2}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr3         repeating    ${0}    ${300}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V3           repeating    ${0}    ${3}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr4         repeating    ${0}    ${400}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V4           repeating    ${0}    ${4}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr5         repeating    ${0}    ${500}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V5           repeating    ${0}    ${5}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr6         repeating    ${0}    ${600}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V6           repeating    ${0}    ${6}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr7         repeating    ${0}    ${700}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V7           repeating    ${0}    ${7}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr8         repeating    ${0}    ${800}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V8           repeating    ${0}    ${8}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr9         repeating    ${0}    ${900}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V9           repeating    ${0}    ${9}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr10        repeating    ${0}    ${1000}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V10          repeating    ${0}    ${10}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    DeptRef      repeating    ${0}    ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    ActCrv       fixed        ${0}    ${1}

    stop 2030.5 server
    Sleep    ${offlineTimeout}s

    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    ModEna       fixed        ${0}    ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    ActPt        repeating    ${0}    ${10}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    RmpTms       fixed        ${0}    ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    RmpDecTmm    repeating    ${0}    ${2}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    RmpIncTmm    repeating    ${0}    ${3}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    RmpTms       repeating    ${0}    ${4}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr1         repeating    ${0}    ${100}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V1           repeating    ${0}    ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr2         repeating    ${0}    ${200}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V2           repeating    ${0}    ${2}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr3         repeating    ${0}    ${300}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V3           repeating    ${0}    ${3}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr4         repeating    ${0}    ${400}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V4           repeating    ${0}    ${4}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr5         repeating    ${0}    ${500}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V5           repeating    ${0}    ${5}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr6         repeating    ${0}    ${600}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V6           repeating    ${0}    ${6}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr7         repeating    ${0}    ${700}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V7           repeating    ${0}    ${7}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr8         repeating    ${0}    ${800}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V8           repeating    ${0}    ${8}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr9         repeating    ${0}    ${900}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V9           repeating    ${0}    ${9}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    VAr10        repeating    ${0}    ${1000}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    V10          repeating    ${0}    ${10}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    DeptRef      repeating    ${0}    ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    ActCrv       fixed        ${0}    ${1}

Ieee2030.5-DirectClient-offlineDefault-opModTargetVar
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModTargetVar}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_opModTargetVar}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${2}     ${2050}
    stop 2030.5 server
    Sleep    ${offlineTimeout}s
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${2}     ${2050}

Ieee2030.5-DirectClient-offlineDefault-opModTargetW
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModTargetW}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_opModTargetW}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${2}     ${1560}
    stop 2030.5 server
    Sleep    ${offlineTimeout}s
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${2}     ${1560}

Ieee2030.5-DirectClient-offlineDefault-opModFreqDroop
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx  
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModFreqDroop}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_opModFreqdroop}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    stop sunspec simulator

    Run Keyword    verify command is being written to point    ${63001}   uint32   repeating        ${1}    ${1}
    Run Keyword    verify command is being written to point    ${63001}   uint32   repeating        ${2}    ${5}
    Run Keyword    verify command is being written to point    ${63001}   uint16_11   repeating     ${1}    ${6}
    Run Keyword    verify command is being written to point    ${63001}   uint16_11   repeating     ${2}    ${7}
    Run Keyword    verify command is being written to point    ${63001}   uint16_11   repeating     ${3}    ${80}
    stop 2030.5 server
    Sleep    ${offlineTimeout}s
    Run Keyword    verify command is being written to point    ${63001}   uint32   repeating        ${1}    ${1}
    Run Keyword    verify command is being written to point    ${63001}   uint32   repeating        ${2}    ${5}
    Run Keyword    verify command is being written to point    ${63001}   uint16_11   repeating     ${1}    ${6}
    Run Keyword    verify command is being written to point    ${63001}   uint16_11   repeating     ${2}    ${7}
    Run Keyword    verify command is being written to point    ${63001}   uint16_11   repeating     ${3}    ${80}

    # start 2030.5 server    blank=${1}
    # Configure 2030.5 server    ${db_defaultcontrol_defaultControls}
    # # Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_defaultControls}
    # # Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    # # Apply configuration

    # sleep    6s

Ieee2030.5-DirectClient-offlineDefault-defaultControls
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_defaultControls}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_defaultControls}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    stop sunspec simulator

    Run Keyword    verify command is being written to point    ${63001}    int32_3     fixed           ${0}     ${10}
    Run Keyword    verify command is being written to point    ${63001}    uint32      repeating       ${0}     ${20}
    Run Keyword    verify command is being written to point    ${63001}    int16_4     fixed           ${0}     ${30}
    Run Keyword    verify command is being written to point    ${63001}    uint32      repeating       ${2}     ${40}
    Run Keyword    verify command is being written to point    ${63001}    int32       repeating       ${1}     ${50}
    Run Keyword    verify command is being written to point    ${63001}    uint32_3    fixed           ${0}     ${60}
    Run Keyword    verify command is being written to point    ${63001}    int16_11    repeating       ${0}     ${70}
    Run Keyword    verify command is being written to point    ${63001}    int32       repeating       ${2}     ${80}
    Run Keyword    verify command is being written to point    ${63001}    uint16_4    fixed           ${0}     ${90}
    stop 2030.5 server
    Sleep    ${offlineTimeout}s
    Run Keyword    verify command is being written to point    ${63001}    int32_3     fixed           ${0}     ${10}    ${FALSE}
    Run Keyword    verify command is being written to point    ${63001}    uint32      repeating       ${0}     ${20}
    Run Keyword    verify command is being written to point    ${63001}    int16_4     fixed           ${0}     ${30}
    Run Keyword    verify command is being written to point    ${63001}    uint32      repeating       ${2}     ${40}
    Run Keyword    verify command is being written to point    ${63001}    int32       repeating       ${1}     ${50}
    Run Keyword    verify command is being written to point    ${63001}    uint32_3    fixed           ${0}     ${60}
    Run Keyword    verify command is being written to point    ${63001}    int16_11    repeating       ${0}     ${70}
    Run Keyword    verify command is being written to point    ${63001}    int32       repeating       ${2}     ${80}
    Run Keyword    verify command is being written to point    ${63001}    uint16_4    fixed           ${0}     ${90}


Ieee2030.5-DirectClient-offlineDefault-opModMaxLimW
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModMaxLimW}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_opModMaxLimW}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${1}     ${104}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${2}     ${1}

    stop 2030.5 server
    Sleep    ${offlineTimeout}s
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${1}     ${104}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${2}     ${1}


Ieee2030.5-DirectClient-offlineDefault-opModFixedPFInjectW
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModFixedPFInjectW}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_opModfixedPFInjectW}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int16_4     fixed       ${0}     ${850}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int16_11     repeating       ${0}     ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${2}     ${0}

    stop 2030.5 server
    Sleep    ${offlineTimeout}s
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int16_4     fixed       ${0}     ${850}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int16_11     repeating       ${0}     ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${2}     ${0}

Ieee2030.5-DirectClient-offlineDefault-rampTms
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_rampTms}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_rampTms}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${1}     ${20}

    stop 2030.5 server
    Sleep    ${offlineTimeout}s
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11     repeating       ${1}     ${20}
Ieee2030.5-DirectClient-offlineDefault-OpModEnergize
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModEnergize}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_opModEnergize}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator

    Wait Until Keyword Succeeds    ${3}x        1s    verify command is being written to point    ${63001}    int16_11     repeating       ${0}     ${1}
    stop 2030.5 server
    Sleep    ${offlineTimeout}s
    Wait Until Keyword Succeeds    ${3}x        1s    verify command is being written to point    ${63001}    int16_11     repeating       ${0}     ${1}

Ieee2030.5-ScheduledControlPresent-NoConnectivityToServerAtControlStartTime
    [Documentation]      To verify whether  previously scheduled controls are executed on their start time itself even if the connectivity to the server is not available at the start time.
    [Tags]    protocol_ieee20305sx   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000  

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=pub/2030
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=pub/2030  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}


    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}     ${ctrl_duration}
    Set local Variable    ${controlStartTime}    ${controlstarttime}
    ${controlEndTime}=   Evaluate   ${controlStartTime}+${ctrl_duration}
    Set 2030.5 ip and broker ip in configuration file for portforwarding    ${config_NoConnectivityToServerAtControlStartTime}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    # sleep    10s
    stop portForwarder
    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlStartTime} 
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    2x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    # mqtt  json tag :  "v"
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      0      e
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Scheduled DER Control -Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${1111} 
    Should Be Equal As Numbers    ${enable}    ${1} 
    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlEndTime} 
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    # mqtt  json tag :  "v"
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      1      e
    Should Be Equal As Numbers    ${enable}    ${0} 

Ieee2030.5-ScheduledControlPresent-ControlStarted-ConnectivityLost
    [Documentation]         To verify if the scheduled control executes properly even if the connectivity to the server is lost after the control starts.
    [Tags]    protocol_ieee20305sx  
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000  

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=pub/2030
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=pub/2030  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}     ${ctrl_duration}
    Set local Variable    ${controlStartTime}    ${controlstarttime}
    ${controlEndTime}=   Evaluate   ${controlStartTime}+${ctrl_duration}
    Set 2030.5 ip and broker ip in configuration file for portforwarding   ${config_NoConnectivityToServerAtControlStartTime}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    
    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlStartTime} 
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    2x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Scheduled DER Control -Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${1111} 
    
    stop portForwarder
    sleep   5s
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    2x    1s    Length should be      ${recvdMsg}    ${1}

    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlEndTime} 
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      1      e
    Should Be Equal As Numbers    ${enable}    ${0} 
    

Ieee2030.5-NoDefault-ScheduledControlPresent-ConnectivityToServerLost-AfterControlStarted
    [Documentation]      To verify if offline default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000 

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${20} 

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}     ${ctrl_duration}
    Set local Variable    ${controlStartTime}    ${controlstarttime}
    ${controlEndTime}=   Evaluate   ${controlStartTime}+${ctrl_duration}
    Set 2030.5 ip and broker ip in configuration file for portforwarding    ${config_OfflineDefault_opModfixedW}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    
    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${controlStartTime}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    2x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      0      e
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Scheduled DER Control -Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${1111} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    stop portForwarder

    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlEndTime}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      v
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      1      e
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Offline Default Control -Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${9687}
    Should Be Equal As Numbers    ${enable}    ${1}

Ieee2030.5-NoDefault-ScheduledControlAandB-ConnectivityToServerLost-AfterControlStarted
    [Documentation]   To verify if offline default is send when the server goes offline after the schedule control is started when there are two scheduled controls
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000  

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions
    

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    
    ${currtime}=    get current time from server
    ${ctrl1_duration}=       Set Variable            ${20}
    ${ctrl2_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}     ${ctrl1_duration}
    Set local Variable    ${control1StartTime}    ${controlstarttime}
    ${control1EndTime}=   Evaluate   ${control1StartTime}+${ctrl1_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${60}     ${ctrl2_duration}
    Set local Variable    ${control2StartTime}    ${controlstarttime}
    ${control2EndTime}=   Evaluate   ${control2StartTime}+${ctrl2_duration}
    Set 2030.5 ip and broker ip in configuration file for portforwarding    ${config_OfflineDefault_opModfixedW}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    
    

    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${control1StartTime}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    2x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      0      e
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Scheduled DER Control -Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${1111} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    stop portForwarder
    
    Wait Until Keyword Succeeds   22x   1s  wait until time reaches    ${control1EndTime}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      v
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      1      e
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Offline Default Control -Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${9687}
    Should Be Equal As Numbers    ${enable}    ${1}

    Wait Until Keyword Succeeds   22x   1s  wait until time reaches    ${control2StartTime}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    2x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      2      v
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      2      e
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Scheduled DER Control -Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${2222} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   22x   1s  wait until time reaches    ${control2EndTime}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      3      v
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      3      e
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Offline Default Control -Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${9687}
    Should Be Equal As Numbers    ${enable}    ${1}

Ieee2030.5-NoDefault-ScheduledControlAandB-ConnectivityToServerLost -AfterControlStarted-ConnectedBa
    [Documentation]    To verify if offline default is send when the server goes offline after the schedule control is started 
    [Tags]    protocol_ieee20305sx      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop portForwarder
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    
    ${currtime}=    get current time from server
    ${ctrl1_duration}=       Set Variable            ${20}
    ${ctrl2_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${20}     ${ctrl1_duration}
    Set local Variable    ${control1StartTime}    ${controlstarttime}
    ${control1EndTime}=   Evaluate   ${control1StartTime}+${ctrl1_duration}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_2}    ${currtime}    ${60}     ${ctrl2_duration}
    Set local Variable    ${control2StartTime}    ${controlstarttime}
    ${control2EndTime}=   Evaluate   ${control2StartTime}+${ctrl2_duration}
    Set 2030.5 ip and broker ip in configuration file for portforwarding    ${config_OfflineDefault_withportforwarder}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    Wait Until Keyword Succeeds   20x   1s  wait until time reaches    ${control1StartTime}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    2x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      0      e
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Scheduled DER Control -Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${1111} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    stop portForwarder

    Wait Until Keyword Succeeds   22x   1s  wait until time reaches    ${control1EndTime}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      v
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      1      e
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Offline Default Control -Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${9687}
    Should Be Equal As Numbers    ${enable}    ${1}

    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000    

    Wait Until Keyword Succeeds   42x   1s  wait until time reaches    ${control2StartTime}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    2x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      2      v
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      2      e
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Scheduled DER Control -Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${2222} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    Wait Until Keyword Succeeds   22x   1s  wait until time reaches    ${control2EndTime}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      3      e
    Should Be Equal As Numbers    ${enable}    ${0}


Ieee2030.5-NoDefault-ScheduledControl-CommandFailed -NoAck
    [Documentation]    To verify if offline default is send .The command failure was  due to no ack from mqtt
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000 

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=pub/2030
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=pub/2030  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}

    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${25} 
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${25}     ${ctrl_duration}
    Set local Variable    ${controlStartTime}    ${controlstarttime}
    ${controlEndTime}=   Evaluate   ${controlStartTime}+${ctrl_duration}
    
    Set 2030.5 ip and broker ip in configuration file for portforwarding    ${config_CommandFailed_NoAck}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    stop portForwarder
    
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStartTime}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    2x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      0      e
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Scheduled DER Control -Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${1111} 
    Should Be Equal As Numbers    ${enable}    ${1} 

    # waiting 15 seconds  10(offline-after commad failure)+3(disable timer )+2(offset)
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    15x    1s    Length should be      ${recvdMsg}    ${2}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      v
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      1      e
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Offline Default Control -Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${9876}
    Should Be Equal As Numbers    ${enable}    ${1} 
   


Ieee2030.5-WithDefault-ScheduledControl-CommandFailed -NoAck
    [Documentation]    To verify if default control is send .The command failure was  due to no ack from mqtt
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_defaultControl1}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000 

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=pub/2030
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=pub/2030  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${25} 
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModFixedW_1}    ${currtime}    ${30}     ${ctrl_duration}
    Set local Variable    ${controlStartTime}    ${controlstarttime}
    ${controlEndTime}=   Evaluate   ${controlStartTime}+${ctrl_duration}

    Set 2030.5 ip and broker ip in configuration file for portforwarding    ${config_CommandFailed_NoAck}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    

    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      0      e
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Default DER Control -Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${1234}
    Should Be Equal As Numbers    ${enable}    ${1}
    MQTTLibrary.Publish     topic=ack     message={"p" :1}    retain=False

    stop portForwarder
    
    Wait Until Keyword Succeeds   25x   1s  wait until time reaches    ${controlStartTime}
    Wait Until Keyword Succeeds    2x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      v
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      1      e
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Scheduled DER Control -Value:${value}"   
    Should Be Equal As Numbers    ${value}    ${1111}
    Should Be Equal As Numbers    ${enable}    ${1}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 


    # waiting 15 seconds  10(offline-after commad failure)+3(disable timer )+2(offset)
    Wait Until Keyword Succeeds    15x    1s    Length should be      ${recvdMsg}    ${3}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      2      v
    ${enable}=    Get tag value from custom template msg List      ${recvdMsg}      2      e
    Log to Console    "IEEE 2030.5 to MQTT Publisher - Default DER Control -Value:${value}"   
    Should Be Equal As Numbers    ${enable}    ${1}
    Should Be Equal As Numbers    ${value}    ${1234}
    MQTTLibrary.Publish     topic=ack     message={"p" :1}    retain=False
