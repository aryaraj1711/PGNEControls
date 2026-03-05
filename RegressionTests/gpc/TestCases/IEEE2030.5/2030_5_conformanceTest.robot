*** Settings ***
Resource                2030_5_qualityLogic_Resource.robot

# Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
# ...    AND    Install and License SyncConnect
# ...    AND    Check whether Firmware is running
# ...    AND    Restart Quality Logic tool
# ...    AND    Clear all Quality Logic logs
# ...    AND    setup sunspec modbus simulator    ${qualityLogicSunspecConf}
# ...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
# ...    AND    Set quality logic 2030.5 ip and sunspec ip in configuration file    ${conf_CORE}
# ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${qualityLogicFilesDir}
# ...    AND    Apply configuration
# ...    AND    get list of enabled testcases    ${testsuitename_Core}
# ${qualityLogicConfDir}/dev_map_CORE.xml

# test setup    Restart Quality Logic tool

Suite Teardown    Run keywords     stop sunspec simulator
    ...    AND    Close all connections
    # ...    AND    Log QL suite test report    ${testsuitename_Core.upper()}

*** Variables ***

# ${conf_CORE}     ${qualityLogicConfDir}/CORE.xml
${conf_agg}     ${qualityLogicConfDir}/QL.xml
${conf_derClient}     ${qualityLogicConfDir}/QL_derClient.xml

${2030_5_channelNo_AGG}    ${2}
${sunspec_channelNo_AGG}    ${3}

${2030_5_channelNo_derClient}    ${1}
${sunspec_channelNo_derClient}    ${4}



*** Keywords ***
fetch SyncConnect logs after Conformance test
    Log communication log    ${dev_ip}    5683
    Get_Traff_Monitor_log    ${2030_5_channelNo}    ${dev_ip}
    Get_Traff_Monitor_log    ${sunspec_channelNo}    ${dev_ip}
    Stop_Traff_Monitor

wait till conformance test finishes
    Wait Until Keyword Succeeds    7200x    5s    Run keywords    restart sunspec simulator if not running
    ...    AND    FAIL

setup derclient test
    Run keyword if     ${initialSetupReq}    Run Keywords    Set quality logic 2030.5 ip and sunspec ip in configuration file    ${conf_derClient}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${qualityLogicFilesDir}    ConfigWrapper_DERClient.tar.gz
    ...    AND    Apply configuration
    Start GPC
    Check whether Firmware is running
    Set test Variable    ${2030_5_channelNo}    ${2030_5_channelNo_derClient}
    Set test Variable    ${sunspec_channelNo}    ${sunspec_channelNo_derClient}
    Wait Until Keyword Succeeds    10x    2s    Start_Traff_Monitor    ${2030_5_channelNo}    ${sunspec_channelNo}

setup aggregator test
    Run keyword if     ${initialSetupReq}    Run Keywords    Set quality logic 2030.5 ip and sunspec ip in configuration file    ${conf_agg}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${qualityLogicFilesDir}
    ...    AND    Apply configuration
    Start GPC
    Check whether Firmware is running
    Set test Variable    ${2030_5_channelNo}    ${2030_5_channelNo_AGG}
    Set test Variable    ${sunspec_channelNo}    ${sunspec_channelNo_AGG}
    Wait Until Keyword Succeeds    10x    2s    Start_Traff_Monitor    ${2030_5_channelNo}    ${sunspec_channelNo}

*** Test Cases ***
Conformance test
    [tags]    con    protocol_ieee20305sx    not_ready
    [Teardown]    Run keywords    stop sunspec simulator
        # ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs after Conformance test
    # ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Stop gpc
    # ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    # ${testExecuted}=    set Variable    ${FALSE}
    # Pass Execution If    'CORE-003-Client' not in $enabled_testcasesList    CORE-003-Client not enabled hence skipping
    # ${testExecuted}=    set Variable    ${TRUE}
    Run keyword if     ${initialSetupReq}    setup sunspec modbus simulator    ${qualityLogicSunspecConf}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    Run Keyword if     ${derClientTest}    setup derclient test
    ...    ELSE    setup aggregator test
    log to console    \nsetup successful
    wait till conformance test finishes
