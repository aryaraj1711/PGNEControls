*** Settings ***
Resource                2030_5_qualityLogic_Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Restart Quality Logic tool
...    AND    Clear all Quality Logic logs
...    AND    setup sunspec modbus simulator    ${qualityLogicSunspecConf}
...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Set quality logic 2030.5 ip and sunspec ip in configuration file    ${conf_CORE}
...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${qualityLogicFilesDir}
...    AND    Apply configuration
...    AND    get list of enabled testcases    ${testsuitename_Core}
# ${qualityLogicConfDir}/dev_map_CORE.xml

test setup    Restart Quality Logic tool

Suite Teardown    Run keywords     stop sunspec simulator
    ...    AND    Close all connections
    # ...    AND    Log QLsuite test report    ${testsuitename_Core.upper()}

*** Variables ***

# ${conf_CORE}     ${qualityLogicConfDir}/CORE.xml
${conf_CORE}     ${qualityLogicConfDir}/QL.xml

${2030_5_channelNo_CORE}    ${2}
${sunspec_channelNo_CORE}    ${3}

${2030_5_channelNo}    ${2030_5_channelNo_CORE}
${sunspec_channelNo}    ${sunspec_channelNo_CORE}

*** Keywords ***

*** Test Cases ***
# CORE
#     [tags]    QL
#     [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
#     ...    AND    Set quality logic 2030.5 ip and sunspec ip in configuration file    ${conf_CORE}
#     ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${qualityLogicFilesDir}
#     ...    AND    Apply configuration

#     get list of enabled testcases    ${testsuitename_Core}

# CORE-001-Client
#     [tags]    QL
#     [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
#     ...    AND    check if test passed
#     ...    AND    fetch SyncConnect logs
#     ...    AND    Run Keyword If Test Failed    Log quality logic Logs

#     ${testExecuted}=    set Variable    ${FALSE}
#     Pass Execution If    'CORE-001-Client' not in $enabled_testcasesList    CORE-001-Client not enabled hence skipping
#     ${testExecuted}=    set Variable    ${TRUE}
#     start sunspec simulator
#     configure sunspec modbus simulator tcp
#     Run Quality Logic testcase    CORE-001-Client    ${testsuitename_Core}

# CORE-002-Client
#     [tags]    QL
#         [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
#         ...    AND    check if test passed
#     ...    AND    fetch SyncConnect logs
#     ...    AND    Run Keyword If Test Failed    Log quality logic Logs

#     ${testExecuted}=    set Variable    ${FALSE}
#     Pass Execution If    'CORE-002-Client' not in $enabled_testcasesList    CORE-002-Client not enabled hence skipping
#     ${testExecuted}=    set Variable    ${TRUE}
#     start sunspec simulator
#     configure sunspec modbus simulator tcp
#     Run Quality Logic testcase    CORE-002-Client    ${testsuitename_Core}

CORE-003-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'CORE-003-Client' not in $enabled_testcasesList    CORE-003-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    CORE-003-Client    ${testsuitename_Core}

# CORE-004-Client
#     [tags]    QL
#         [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
#         ...    AND    check if test passed
#     ...    AND    fetch SyncConnect logs
#     ...    AND    Run Keyword If Test Failed    Log quality logic Logs

#     ${testExecuted}=    set Variable    ${FALSE}
#     Pass Execution If    'CORE-004-Client' not in $enabled_testcasesList    CORE-004-Client not enabled hence skipping
#     ${testExecuted}=    set Variable    ${TRUE}
#     start sunspec simulator
#     configure sunspec modbus simulator tcp
#     Run Quality Logic testcase    CORE-004-Client    ${testsuitename_Core}

CORE-005-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'CORE-005-Client' not in $enabled_testcasesList    CORE-005-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    CORE-005-Client    ${testsuitename_Core}

CORE-009-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'CORE-009-Client' not in $enabled_testcasesList    CORE-009-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    CORE-009-Client    ${testsuitename_Core}

CORE-010-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'CORE-010-Client' not in $enabled_testcasesList    CORE-010-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    CORE-010-Client    ${testsuitename_Core}

CORE-011-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'CORE-011-Client' not in $enabled_testcasesList    CORE-011-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    CORE-011-Client    ${testsuitename_Core}

CORE-012-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'CORE-012-Client' not in $enabled_testcasesList    CORE-012-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    CORE-012-Client    ${testsuitename_Core}

CORE-013-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'CORE-013-Client' not in $enabled_testcasesList    CORE-013-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    CORE-013-Client    ${testsuitename_Core}

CORE-014-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'CORE-014-Client' not in $enabled_testcasesList    CORE-014-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    # change value in simulator    ${101}    VAr    fixed    ${0}    FFFE
    # change value in simulator    ${101}    VA    fixed    ${0}    FFFE
    # change value in simulator    ${101}    Hz    fixed    ${0}    0064
    # change value in simulator    ${101}    W    fixed    ${0}    0064
    # change value in simulator    ${101}    PhVphB    fixed    ${0}    0064
    # change value in simulator    ${101}    PhVphC    fixed    ${0}    0064

    Run Quality Logic testcase    CORE-014-Client    ${testsuitename_Core}

CORE-018-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'CORE-018-Client' not in $enabled_testcasesList    CORE-018-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    CORE-018-Client    ${testsuitename_Core}

CORE-019-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'CORE-019-Client' not in $enabled_testcasesList    CORE-019-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    CORE-019-Client    ${testsuitename_Core}

CORE-021-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'CORE-021-Client' not in $enabled_testcasesList    CORE-021-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    CORE-021-Client    ${testsuitename_Core}

CORE-022-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'CORE-022-Client' not in $enabled_testcasesList    CORE-022-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    CORE-022-Client    ${testsuitename_Core}

CORE-023-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'CORE-023-Client' not in $enabled_testcasesList    CORE-023-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    CORE-023-Client    ${testsuitename_Core}
