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

# Test Teardown    Run Keywords    get 2030.5server logs
# ...    AND    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
# ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
# ...    AND    Stop_Traff_Monitor
# ...    AND    Check for Memory Leak

*** Variables ***

${db_defaultcontrol_opModMaxLimWAbsorb}                    ${serverdbDir}/2030_5_srv_opModMaxLimWAbsorb_offlinedefault.xml
${db_defaultcontrol_opModMaxLimWInject}                    ${serverdbDir}/2030_5_srv_opModMaxLimWInject_offlinedefault.xml


${config_defaultcontrol_opModMaxLimWAbsorb}                ${2030.5FilesDir}/2030_5_ctrl_opModMaxLimWAbsorb_offlineDefault.xml
${config_defaultcontrol_opModMaxLimWInject}                ${2030.5FilesDir}/2030_5_ctrl_opModMaxLimWInject_offlinedefault.xml

${sunspecConfig_controls}    ${2030.5FilesDir}/dev_map_controls.xml

${offlineTimeout}    45

*** Keywords ***

*** Test Cases ***


Ieee2030.5-DirectClient-offlineDefault-opModMaxLimWAbsorb
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx    not_ready    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModMaxLimWAbsorb}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_opModMaxLimWAbsorb}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int16_4        fixed           ${0}     ${5050}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_4       fixed           ${0}     ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int32_3        fixed           ${0}     ${50}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint32_3       fixed           ${0}     ${2121}
    stop 2030.5 server
    Sleep    ${offlineTimeout}s
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int16_4        fixed           ${0}     ${3233}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_4       fixed           ${0}     ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int32_3        fixed           ${0}     ${45}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint32_3       fixed           ${0}     ${1212}

Ieee2030.5-DirectClient-offlineDefault-opModMaxLimWInject
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModMaxLimWInject}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_opModMaxLimWInject}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int16_4         fixed           ${0}     ${6060}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int32_3         fixed           ${0}     ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint32_3        fixed           ${0}     ${50}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int64           fixed           ${0}     ${7575}
    stop 2030.5 server
    Sleep    ${offlineTimeout}s
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int16_4        fixed           ${0}     ${6767}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int32_3        fixed           ${0}     ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint32_3       fixed           ${0}     ${79}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int64          fixed           ${0}     ${8585}   