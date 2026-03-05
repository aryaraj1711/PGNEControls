*** Settings ***
Resource                2030_5_qualityLogic_Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Restart Quality Logic tool
...    AND    Clear all Quality Logic logs
...    AND    setup sunspec modbus simulator    ${qualityLogicSunspecConf}
...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Set quality logic 2030.5 ip and sunspec ip in configuration file    ${conf_CORE_DERClient}
...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${qualityLogicFilesDir}    ConfigWrapper_DERClient.tar.gz
...    AND    Apply configuration
...    AND    get list of enabled testcases    ${testsuitename_Core_DERClient}
# ${qualityLogicConfDir}/dev_map_CORE.xml

test setup    Restart Quality Logic tool

Suite Teardown    Run keywords     stop sunspec simulator
    ...    AND    Close all connections
    # ...    AND    Log QLsuite test report    ${testsuitename_Core_DERClient.upper()}

*** Variables ***
${conf_CORE_DERClient}     ${qualityLogicConfDir}/QL_derClient.xml

${2030_5_channelNo_CORE}    ${1}
${sunspec_channelNo_CORE}    ${4}

${2030_5_channelNo}    ${2030_5_channelNo_CORE}
${sunspec_channelNo}    ${sunspec_channelNo_CORE}


*** Keywords ***

*** Test Cases ***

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
    Run Quality Logic testcase    CORE-003-Client    ${testsuitename_Core_DERClient}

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
    Run Quality Logic testcase    CORE-005-Client    ${testsuitename_Core_DERClient}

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
    Run Quality Logic testcase    CORE-009-Client    ${testsuitename_Core_DERClient}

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
    Run Quality Logic testcase    CORE-010-Client    ${testsuitename_Core_DERClient}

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
    Run Quality Logic testcase    CORE-011-Client    ${testsuitename_Core_DERClient}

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
    Run Quality Logic testcase    CORE-012-Client    ${testsuitename_Core_DERClient}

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
    Run Quality Logic testcase    CORE-013-Client    ${testsuitename_Core_DERClient}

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
    Run Quality Logic testcase    CORE-014-Client    ${testsuitename_Core_DERClient}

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
    Run Quality Logic testcase    CORE-021-Client    ${testsuitename_Core_DERClient}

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
    Run Quality Logic testcase    CORE-022-Client    ${testsuitename_Core_DERClient}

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
    Run Quality Logic testcase    CORE-023-Client    ${testsuitename_Core_DERClient}
