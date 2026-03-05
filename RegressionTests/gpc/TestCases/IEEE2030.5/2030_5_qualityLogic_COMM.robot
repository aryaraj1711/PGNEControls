*** Settings ***
Resource                2030_5_qualityLogic_Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Restart Quality Logic tool
...    AND    Clear all Quality Logic logs
...    AND    setup sunspec modbus simulator    ${qualityLogicSunspecConf}
...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Set quality logic 2030.5 ip and sunspec ip in configuration file    ${conf_COMM}
...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${qualityLogicFilesDir}
...    AND    Apply configuration
...    AND    get list of enabled testcases    ${testsuitename_Comm}

test setup    Restart Quality Logic tool

Suite Teardown    Run keywords     stop sunspec simulator
    ...    AND    Close all connections
    # ...    AND    Log QL suite test report    ${testsuitename_Comm.upper()}

*** Variables ***
# ${conf_COMM}     ${qualityLogicConfDir}/COMM.xml
${conf_COMM}     ${qualityLogicConfDir}/QL.xml

${2030_5_channelNo_COMM}    ${2}
${sunspec_channelNo_COMM}    ${3}

${2030_5_channelNo}    ${2030_5_channelNo_COMM}
${sunspec_channelNo}    ${sunspec_channelNo_COMM}

*** Keywords ***

*** Test Cases ***
# COMM
#     [tags]    QL_COMM    QL
#     [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
#     ...    AND    Set quality logic 2030.5 ip and sunspec ip in configuration file    ${conf_COMM}
#     ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${qualityLogicFilesDir}
#     ...    AND    Apply configuration

#     get list of enabled testcases    ${testsuitename_Comm}

# COMM-001-Client
#     [tags]    QL_COMM    QL
#     [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
#     ...    AND    check if test passed
#     ...    AND    fetch SyncConnect logs
#     ...    AND    Run Keyword If Test Failed    Log quality logic Logs

#     ${testExecuted}=    set Variable    ${FALSE}
#     Pass Execution If    'COMM-001-Client' not in $enabled_testcasesList    COMM-001-Client not enabled hence skipping
#     ${testExecuted}=    set Variable    ${TRUE}
#     start sunspec simulator
#     configure sunspec modbus simulator tcp
#     Run Quality Logic testcase    COMM-001-Client    ${testsuitename_Comm}

COMM-002-Client
    [tags]    QL_COMM    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'COMM-002-Client' not in $enabled_testcasesList    COMM-002-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    COMM-002-Client    ${testsuitename_Comm}

COMM-003-Client
    [tags]    QL_COMM    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'COMM-003-Client' not in $enabled_testcasesList    COMM-003-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    COMM-003-Client    ${testsuitename_Comm}

COMM-004A-Client
    [tags]    QL_COMM    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'COMM-004A-Client' not in $enabled_testcasesList    COMM-004A-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    COMM-004A-Client    ${testsuitename_Comm}

COMM-004B-Client
    [tags]    QL_COMM    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'COMM-004B-Client' not in $enabled_testcasesList    COMM-004B-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    COMM-004B-Client    ${testsuitename_Comm}

COMM-004C-Client
    [tags]    QL_COMM    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'COMM-004C-Client' not in $enabled_testcasesList    COMM-004C-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    COMM-004C-Client    ${testsuitename_Comm}

COMM-004D-Client
    [tags]    QL_COMM    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'COMM-004D-Client' not in $enabled_testcasesList    COMM-004D-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    COMM-004D-Client    ${testsuitename_Comm}

COMM-004E-Client
    [tags]    QL_COMM    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'COMM-004E-Client' not in $enabled_testcasesList    COMM-004E-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    COMM-004E-Client    ${testsuitename_Comm}

COMM-004F-Client
    [tags]    QL_COMM    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'COMM-004F-Client' not in $enabled_testcasesList    COMM-004F-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    COMM-004F-Client    ${testsuitename_Comm}

COMM-004G-Client
    [tags]    QL_COMM    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'COMM-004G-Client' not in $enabled_testcasesList    COMM-004G-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    COMM-004G-Client    ${testsuitename_Comm}
