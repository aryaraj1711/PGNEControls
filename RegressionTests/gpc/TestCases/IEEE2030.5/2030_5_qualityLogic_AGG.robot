*** Settings ***
Resource                2030_5_qualityLogic_Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Restart Quality Logic tool
...    AND    Clear all Quality Logic logs
...    AND    setup sunspec modbus simulator    ${qualityLogicSunspecConf}
...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Set quality logic 2030.5 ip and sunspec ip in configuration file    ${conf_AGG}
...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${qualityLogicFilesDir}
...    AND    Apply configuration
...    AND    get list of enabled testcases    ${testsuitename_Agg}

test setup    Restart Quality Logic tool

Suite Teardown    Run keywords     stop sunspec simulator
    ...    AND    Close all connections
    # ...    AND    Log QL suite test report    ${testsuitename_Agg.upper()}

*** Variables ***

# ${conf_AGG}     ${qualityLogicConfDir}/AGG.xml
${conf_AGG}     ${qualityLogicConfDir}/QL.xml

${2030_5_channelNo_AGG}    ${2}
${sunspec_channelNo_AGG}    ${3}

${2030_5_channelNo}    ${2030_5_channelNo_AGG}
${sunspec_channelNo}    ${sunspec_channelNo_AGG}

*** Keywords ***

*** Test Cases ***
# AGG
#     [tags]    QL_AGG    QL
#     [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
#     ...    AND    Set quality logic 2030.5 ip and sunspec ip in configuration file    ${conf_AGG}
#     ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${qualityLogicFilesDir}
#     ...    AND    Apply configuration

#     get list of enabled testcases    ${testsuitename_Agg}

AGG-001-Client
    [tags]    QL_AGG    QL
    [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'AGG-001-Client' not in $enabled_testcasesList    AGG-001-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    AGG-001-Client    ${testsuitename_Agg}

AGG-002-Client
    [tags]    QL_AGG    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'AGG-002-Client' not in $enabled_testcasesList    AGG-002-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    AGG-002-Client    ${testsuitename_Agg}

AGG-003-Client
    [tags]    QL_AGG    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'AGG-003-Client' not in $enabled_testcasesList    AGG-003-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    AGG-003-Client    ${testsuitename_Agg}

AGG-004-Client
    [tags]    QL_AGG    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'AGG-004-Client' not in $enabled_testcasesList    AGG-004-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    AGG-004-Client    ${testsuitename_Agg}

AGG-005-Client
    [tags]    QL_AGG    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'AGG-005-Client' not in $enabled_testcasesList    AGG-005-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    AGG-005-Client    ${testsuitename_Agg}

AGG-006-Client
    [tags]    QL_AGG    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'AGG-006-Client' not in $enabled_testcasesList    AGG-006-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    AGG-006-Client    ${testsuitename_Agg}

AGG-007-Client
    [tags]    QL_AGG    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'AGG-007-Client' not in $enabled_testcasesList    AGG-007-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    AGG-007-Client    ${testsuitename_Agg}

AGG-008-Client
    [tags]    QL_AGG    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'AGG-008-Client' not in $enabled_testcasesList    AGG-008-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    AGG-008-Client    ${testsuitename_Agg}

AGG-009-Client
    [tags]    QL_AGG    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'AGG-009-Client' not in $enabled_testcasesList    AGG-009-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    AGG-009-Client    ${testsuitename_Agg}

AGG-010-Client
    [tags]    QL_AGG    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'AGG-010-Client' not in $enabled_testcasesList    AGG-010-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    AGG-010-Client    ${testsuitename_Agg}

AGG-011-Client
    [tags]    QL_AGG    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'AGG-011-Client' not in $enabled_testcasesList    AGG-011-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    AGG-011-Client    ${testsuitename_Agg}

AGG-012-Client
    [tags]    QL_AGG    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'AGG-012-Client' not in $enabled_testcasesList    AGG-012-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    AGG-012-Client    ${testsuitename_Agg}
