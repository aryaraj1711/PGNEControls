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

${db_config_alldiff}                 ${serverdbDir}/2030_5_srv_control_flow_alldiff.xml
${db_config_samecontrols}            ${serverdbDir}/2030_5_control_flow_samecontrols.xml
${db_config_sameprogram}             ${serverdbDir}/2030_5_control_flow_sameprogram.xml
${db_config_samefsa}                 ${serverdbDir}/2030_5_control_flow_samefsa.xml

${config_alldiff}                    ${2030.5FilesDir}/2030_5_control_flow_alldiff.xml
${config_samecontrol}                ${2030.5FilesDir}/2030_5_control_flow_samecontrol.xml
${config_sameprogram}                ${2030.5FilesDir}/2030_5_control_flow_sameprogram.xml
${sunspecConfig_controls}            ${2030.5FilesDir}/dev_map_controls.xml
*** Keywords ***

*** Test Cases ***


Ieee2030.5-Aggregator-2 enddevice diff fsa diff program same control
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_samecontrols}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_samecontrol}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Schedule Event    Control1    ${10}    800200005f34310b00000004000010c7    ${60}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    # ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper

    sleep    20s
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    ModEna    fixed    ${0}    ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${136}    ModEna    fixed    ${0}    ${1}

Ieee2030.5-Aggregator-2 device -diffrent FSA diff program diff controls
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_alldiff}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_alldiff}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Schedule Event    Control1    ${10}    800200005f34310b00000004000010c7    ${10}
    ...    AND    Schedule Event    Control2    ${10}    800200005f34352c00000005000010c7    ${10}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    # ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper

    Run Keyword And Continue On Failure    verify command is being written to point    ${136}    ModEna    fixed    ${0}    ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    ModEna    fixed    ${0}    ${1}

Ieee2030.5-Aggregator-2 enddevice diff fsa same program same control
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_sameprogram}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_sameprogram}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Schedule Event    Control1    ${10}    800200005f34310b00000004000010c7    ${60}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    ModEna    fixed    ${0}    ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${136}    ModEna    fixed    ${0}    ${1}

Ieee2030.5-Aggregator-2 enddevice same fsa
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_samefsa}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_sameprogram}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Schedule Event    Control1    ${10}    800200005f34310b00000004000010c7    ${60}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure    verify command is being written to point    ${126}    ModEna    fixed    ${0}    ${1}
    Run Keyword And Continue On Failure    verify command is being written to point    ${136}    ModEna    fixed    ${0}    ${1}