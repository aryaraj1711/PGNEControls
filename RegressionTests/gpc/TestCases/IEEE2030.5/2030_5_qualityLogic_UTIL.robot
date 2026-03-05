*** Settings ***
Resource                2030_5_qualityLogic_Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Restart Quality Logic tool
...    AND    Clear all Quality Logic logs
...    AND    setup sunspec modbus simulator    ${qualityLogicSunspecConf}
...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Set quality logic 2030.5 ip and sunspec ip in configuration file    ${conf_UTIL}
...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${qualityLogicFilesDir}
...    AND    Apply configuration
...    AND    get list of enabled testcases    ${testsuitename_Util}

test setup    Restart Quality Logic tool

Suite Teardown    Run keywords     stop sunspec simulator
    ...    AND    Close all connections
    # ...    AND    Log QL suite test report    ${testsuitename_Util.upper()}

*** Variables ***

# ${conf_UTIL}     ${qualityLogicConfDir}/UTIL.xml
${conf_UTIL}     ${qualityLogicConfDir}/QL.xml
# ${qualityLogicSunspecConf}    ${qualityLogicConfDir}/dev_map_UTIL.xml

${2030_5_channelNo_UTIL}    ${2}
${sunspec_channelNo_UTIL}    ${3}

${2030_5_channelNo}    ${2030_5_channelNo_UTIL}
${sunspec_channelNo}    ${sunspec_channelNo_UTIL}

*** Keywords ***

*** Test Cases ***
# UTIL
#     [tags]    QL_UTIL    QL
#     [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
#     ...    AND    Set quality logic 2030.5 ip and sunspec ip in configuration file    ${conf_UTIL}
#     ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${qualityLogicFilesDir}
#     ...    AND    Apply configuration

#     get list of enabled testcases    ${testsuitename_Util}

UTIL-001-Client
    [tags]    QL_UTIL    QL 
    [Teardown]    Run keyword If    ${testExecuted}     Run keywords        stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'UTIL-001-Client' not in $enabled_testcasesList    UTIL-001-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    UTIL-001-Client    ${testsuitename_Util}

UTIL-002-Client
    [tags]    QL_UTIL    QL 
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords        stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'UTIL-002-Client' not in $enabled_testcasesList    UTIL-002-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    UTIL-002-Client    ${testsuitename_Util}

UTIL-003-Client
    [tags]    QL_UTIL    QL 
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords        stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'UTIL-003-Client' not in $enabled_testcasesList    UTIL-003-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    UTIL-003-Client    ${testsuitename_Util}

UTIL-004-Client
    [tags]    QL_UTIL    QL 
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords        stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'UTIL-004-Client' not in $enabled_testcasesList    UTIL-004-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    UTIL-004-Client    ${testsuitename_Util}
