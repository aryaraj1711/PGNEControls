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
...    AND    get list of enabled testcases    ${testsuitename_Maint}

test setup    Restart Quality Logic tool

Suite Teardown    Run keywords     stop sunspec simulator
    ...    AND    Close all connections
    # ...    AND    Log QL suite test report    ${testsuitename_Maint.upper()}

*** Variables ***

# ${conf_AGG}     ${qualityLogicConfDir}/AGG.xml
${conf_AGG}     ${qualityLogicConfDir}/QL.xml

${2030_5_channelNo_AGG}    ${2}
${sunspec_channelNo_AGG}    ${3}

${2030_5_channelNo}    ${2030_5_channelNo_AGG}
${sunspec_channelNo}    ${sunspec_channelNo_AGG}

*** Keywords ***

*** Test Cases ***
# MAINT
#     [tags]    QL_MAINT    QL
#     [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
#     ...    AND    Set quality logic 2030.5 ip and sunspec ip in configuration file    ${conf_AGG}
#     ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${qualityLogicFilesDir}
#     ...    AND    Apply configuration

#     get list of enabled testcases    ${testsuitename_Maint}

MAINT-001-Client
    [tags]    QL_MAINT    QL
    [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'MAINT-001-Client' not in $enabled_testcasesList    MAINT-001-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    MAINT-001-Client    ${testsuitename_Maint}

MAINT-003-Client
    [tags]    QL_MAINT    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'MAINT-003-Client' not in $enabled_testcasesList    MAINT-003-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    MAINT-003-Client    ${testsuitename_Maint}

MAINT-004-Client
    [tags]    QL_MAINT    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'MAINT-004-Client' not in $enabled_testcasesList    MAINT-004-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    MAINT-004-Client    ${testsuitename_Maint}

MAINT-005-Client
    [tags]    QL_MAINT    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
    ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'MAINT-005-Client' not in $enabled_testcasesList    MAINT-005-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    MAINT-005-Client    ${testsuitename_Maint}

