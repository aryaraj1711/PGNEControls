*** Settings ***
Resource                2030_5_qualityLogic_Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Restart Quality Logic tool
...    AND    Clear all Quality Logic logs
...    AND    setup sunspec modbus simulator    ${qualityLogicSunspecConf}
...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Set quality logic 2030.5 ip and sunspec ip in configuration file    ${conf_BASIC_DERClient}
...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${qualityLogicFilesDir}    ConfigWrapper_DERClient.tar.gz
...    AND    Apply configuration
...    AND    get list of enabled testcases    ${testsuitename_Basic_DERClient}
# ${qualityLogicConfDir}/dev_map_CORE.xml

test setup    Restart Quality Logic tool

Suite Teardown    Run keywords     stop sunspec simulator
    ...    AND    Close all connections
    # ...    AND    Log QL suite test report    ${testsuitename_Basic_DERClient.upper()}

*** Variables ***
${conf_BASIC_DERClient}     ${qualityLogicConfDir}/QL_derClient.xml

${2030_5_channelNo_Baisc}    ${1}
${sunspec_channelNo_Baisc}    ${4}

${2030_5_channelNo}    ${2030_5_channelNo_Baisc}
${sunspec_channelNo}    ${sunspec_channelNo_Baisc}


*** Keywords ***

*** Test Cases ***

BASIC-001-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-001-Client' not in $enabled_testcasesList    BASIC-001-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-001-Client    ${testsuitename_Basic_DERClient}
BASIC-002-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-002-Client' not in $enabled_testcasesList    BASIC-002-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-002-Client    ${testsuitename_Basic_DERClient}
BASIC-003-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-003-Client' not in $enabled_testcasesList    BASIC-003-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-003-Client    ${testsuitename_Basic_DERClient}
BASIC-004-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-004-Client' not in $enabled_testcasesList    BASIC-004-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-004-Client    ${testsuitename_Basic_DERClient}
BASIC-005-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-005-Client' not in $enabled_testcasesList    BASIC-005-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-005-Client    ${testsuitename_Basic_DERClient}
BASIC-006-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-006-Client' not in $enabled_testcasesList    BASIC-006-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-006-Client    ${testsuitename_Basic_DERClient}
BASIC-007-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-007-Client' not in $enabled_testcasesList    BASIC-007-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-007-Client    ${testsuitename_Basic_DERClient}
BASIC-008-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-008-Client' not in $enabled_testcasesList    BASIC-008-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-008-Client    ${testsuitename_Basic_DERClient}
BASIC-009-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-009-Client' not in $enabled_testcasesList    BASIC-009-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-009-Client    ${testsuitename_Basic_DERClient}
BASIC-010-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-010-Client' not in $enabled_testcasesList    BASIC-010-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-010-Client    ${testsuitename_Basic_DERClient}
BASIC-011-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-011-Client' not in $enabled_testcasesList    BASIC-011-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-011-Client    ${testsuitename_Basic_DERClient}
BASIC-012-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-012-Client' not in $enabled_testcasesList    BASIC-012-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-012-Client    ${testsuitename_Basic_DERClient}
BASIC-015-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-015-Client' not in $enabled_testcasesList    BASIC-015-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-015-Client    ${testsuitename_Basic_DERClient}
BASIC-016-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-016-Client' not in $enabled_testcasesList    BASIC-016-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-016-Client    ${testsuitename_Basic_DERClient}
BASIC-017-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-017-Client' not in $enabled_testcasesList    BASIC-017-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-017-Client    ${testsuitename_Basic_DERClient}
BASIC-018-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-018-Client' not in $enabled_testcasesList    BASIC-018-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-018-Client    ${testsuitename_Basic_DERClient}
BASIC-019-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-019-Client' not in $enabled_testcasesList    BASIC-019-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-019-Client    ${testsuitename_Basic_DERClient}
BASIC-020-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-020-Client' not in $enabled_testcasesList    BASIC-020-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-020-Client    ${testsuitename_Basic_DERClient}
BASIC-021-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-021-Client' not in $enabled_testcasesList    BASIC-021-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-021-Client    ${testsuitename_Basic_DERClient}
BASIC-022-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-022-Client' not in $enabled_testcasesList    BASIC-022-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-022-Client    ${testsuitename_Basic_DERClient}
BASIC-023-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-023-Client' not in $enabled_testcasesList    BASIC-023-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-023-Client    ${testsuitename_Basic_DERClient}
BASIC-024-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-024-Client' not in $enabled_testcasesList    BASIC-024-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-024-Client    ${testsuitename_Basic_DERClient}
BASIC-025-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-025-Client' not in $enabled_testcasesList    BASIC-025-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-025-Client    ${testsuitename_Basic_DERClient}
BASIC-026-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-026-Client' not in $enabled_testcasesList    BASIC-026-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-026-Client    ${testsuitename_Basic_DERClient}
BASIC-027-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-027-Client' not in $enabled_testcasesList    BASIC-027-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-027-Client    ${testsuitename_Basic_DERClient}
BASIC-028-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-028-Client' not in $enabled_testcasesList    BASIC-028-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-028-Client    ${testsuitename_Basic_DERClient}
BASIC-029-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'BASIC-029-Client' not in $enabled_testcasesList    BASIC-029-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    BASIC-029-Client    ${testsuitename_Basic_DERClient}