*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../../../fs/GlobalResources/Resource.robot
Resource                ../../../dccp/GlobalResources/Resource.robot
Resource                Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    delete communication logs
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

Test Teardown    Run Keywords     Check for Memory Leak
...    AND    Run Keyword If Test Failed    get 2030.5server logs
...    AND    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
...    AND    Run Keyword If Test Failed    set suite variable    ${stopTrafficMonitor}    ${TRUE}
...    AND    Run Keyword If    ${stopTrafficMonitor} is ${TRUE}   Stop_Traff_Monitor

*** Variables ***

${config_defaultcontrol_opModfixedW_chardischar_unmapped}      ${2030.5FilesDir}/2030_5_ctrl_opModfixedW_discharge_unmapped.xml
${config_defaultcontrol_opModfixedW_chargedischarge}      ${2030.5FilesDir}/2030_5_ctrl_opModfixedW_chargedischa.xml

${db_defaultcontrol_opModfixedW_negative}            ${serverdbDir}/2030_5_srv_opModFixedW_chargedischarge_negative.xml
${db_defaultcontrol_opModfixedW_positive}            ${serverdbDir}/2030_5_srv_opModFixedW_chargedischarge_positive.xml

${sunspecConfig_controls}    ${2030.5FilesDir}/dev_map_controls.xml

*** Test Cases ***

Ieee2030.5-EnableValDischarge-EnableValCharge-AllDatasetsPresent-PositiveVal
    [Documentation]    = AT-GPC-2030.5-enable-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModfixedW_positive}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_opModfixedW_chargedischarge}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure     verify command is being written to point    ${704}      WSetPct       fixed         ${0}     ${25}    ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${704}      WSetEna       fixed         ${0}     ${4}     ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${63001}    int16_11     repeating     ${0}     ${0}     ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${63001}    int16_11     repeating     ${1}     ${25}    ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${704}      WRmp          fixed         ${0}     ${10}    ${TRUE}

Ieee2030.5-EnableValDischarge-EnableValCharge-AllDatasetsPresent-NegativeVal
    [Documentation]    = AT-GPC-2030.5-enable-2 =   
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModfixedW_negative}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_opModfixedW_chargedischarge}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure     verify command is being written to point    ${704}      WSetPct       fixed         ${0}     ${65511}    ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${704}      WSetEna       fixed         ${0}     ${3}     ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${63001}    int16_11     repeating     ${0}     ${25}     ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${63001}    int16_11     repeating     ${1}     ${0}    ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${704}      WRmp          fixed         ${0}     ${10}    ${TRUE}

Ieee2030.5-EnableValDischarge-EnableValCharge-MaxDischargeUmmapped-PositiveVal
    [Documentation]    = AT-GPC-2030.5-enable-3 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModfixedW_positive}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_opModfixedW_chardischar_unmapped}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure     verify command is being written to point    ${704}      WSetPct       fixed         ${0}     ${25}    ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${704}      WSetEna       fixed         ${0}     ${1}     ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${63001}    int16_11     repeating     ${0}     ${0}     ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${63001}    int16_11     repeating     ${1}     ${0}    ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${704}      WRmp          fixed         ${0}     ${10}    ${TRUE}

Ieee2030.5-EnableValDischarge-EnableValCharge-MaxChargeUnmapped-NegativeVal
    [Documentation]    = AT-GPC-2030.5-enable-4 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModfixedW_negative}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_defaultcontrol_opModfixedW_chardischar_unmapped}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure     verify command is being written to point    ${704}      WSetPct       fixed         ${0}     ${65511}    ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${704}      WSetEna       fixed         ${0}     ${1}     ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${63001}    int16_11     repeating     ${0}     ${0}     ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${63001}    int16_11     repeating     ${1}     ${0}    ${TRUE}
    Run Keyword And Continue On Failure     verify command is being written to point    ${704}      WRmp          fixed         ${0}     ${10}    ${TRUE}