*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../../GlobalResources/ModbusSimulatorResource.robot
Resource                Resource.robot


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Pull and tag docker image from repo    ${Modbus_sim}
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

*** Variables ***

#IEEE2030.5 Server db config file
${db_defaultcontrol_opModfixedW_DRM1}                                 ${serverdbDir}/2030_5_srv_opModfixedW_DRM1.xml
${db_defaultcontrol_opModfixedW_DRM2}                                 ${serverdbDir}/2030_5_srv_opModfixedW_DRM2.xml
${db_defaultcontrol_opModfixedW_DRM3}                                 ${serverdbDir}/2030_5_srv_opModfixedW_DRM3.xml
${db_defaultcontrol_opModfixedW_DRM4}                                 ${serverdbDir}/2030_5_srv_opModfixedW_DRM4.xml

${opModfixedW_DRM1_ScheduledControls}                                  ${serverdbDir}/opModfixedW_DRM1_ScheduledControls.xml

#IEEE2030.5 Configuration file
${opModfixedW_DRM_config_xml}                                         ${2030.5FilesDir}/2030_5_ctrl_opModfixedW_DRM.xml

${modbus_configuration_zeros}                                         ${Modbus_Simulator_Dir}/conf/reg_config_zeros.json


*** Keywords ***

get value from modbus and verify
    [Arguments]    ${regType}    ${startAddress}    ${count}    ${expected_val}
    ${rec_val}=    Read value from Modbus simulator    ${regType}    ${startAddress}    ${count}
    Log    ${rec_val}
    ${rec_val}=    Convert to Number    ${rec_val}[0]
    should be equal    ${rec_val}    ${expected_val}

Wait till command is written to modbus
    [Arguments]    ${regType}    ${startAddress}    ${count}    ${expected_val}
    Wait Until Keyword Succeeds    25x    2s    get value from modbus and verify    ${regType}    ${startAddress}    ${count}    ${expected_val}

set Schedule control
    [Arguments]    ${servcontrol}
    ${location}=     Set interval_start in dbconfig    ${servcontrol}
    Configure 2030.5 server    ${location}

*** Test Cases ***

Ieee2030.5-DirectClient-opModFixedW-Drm1
    [Documentation]    = AT-GPC-2030.5_controls-DRM1 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModfixedW_DRM1}
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${opModfixedW_DRM_config_xml}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Get Modbus Log
    ...    AND    stop modbus simulator
    ...    AND    stop 2030.5 server
    Wait till command is written to modbus    ${1}    ${0}    ${1}    ${1}            # RegType= Discrete Coil ; Start Addr ; No of points ; Expected value

Ieee2030.5-DirectClient-opModFixedW-Drm2
    [Documentation]    = AT-GPC-2030.5_controls-DRM2 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModfixedW_DRM2}
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${opModfixedW_DRM_config_xml}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Get Modbus Log
    ...    AND    stop modbus simulator
    ...    AND    stop 2030.5 server
    Wait till command is written to modbus    ${1}    ${1}    ${1}    ${1}

Ieee2030.5-DirectClient-opModFixedW-Drm3
    [Documentation]    = AT-GPC-2030.5_controls-DRM3 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModfixedW_DRM3}
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${opModfixedW_DRM_config_xml}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Get Modbus Log
    ...    AND    stop modbus simulator
    ...    AND    stop 2030.5 server
    Wait till command is written to modbus    ${1}    ${2}    ${1}    ${1}

Ieee2030.5-DirectClient-opModFixedW-Drm4
    [Documentation]    = AT-GPC-2030.5_controls-DRM4 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModfixedW_DRM4}
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${opModfixedW_DRM_config_xml}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Get Modbus Log
    ...    AND    stop modbus simulator
    ...    AND    stop 2030.5 server
    Wait till command is written to modbus    ${1}    ${3}    ${1}    ${1}

Ieee2030.5-DirectClient-opModFixedW-Drm-ServerGoesOffline
    [Documentation]    = AT-GPC-2030.5_controls-DRM-ServerOffline =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModfixedW_DRM1}
    ...    AND    start modbus simulator    1502
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json    1502
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${opModfixedW_DRM_config_xml}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Get Modbus Log
    ...    AND    stop modbus simulator
    Wait till command is written to modbus    ${1}    ${0}    ${1}    ${1}
    Wait till command is written to modbus    ${1}    ${1}    ${1}    ${0}
    Wait till command is written to modbus    ${1}    ${2}    ${1}    ${0}
    Wait till command is written to modbus    ${1}    ${3}    ${1}    ${0}
    stop 2030.5 server
    Wait till command is written to modbus    ${1}    ${0}    ${1}    ${1}
    Wait till command is written to modbus    ${1}    ${1}    ${1}    ${0}
    Wait till command is written to modbus    ${1}    ${2}    ${1}    ${0}
    Wait till command is written to modbus    ${1}    ${3}    ${1}    ${0}