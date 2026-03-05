*** Settings ***
Resource                2030_5_qualityLogic_Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Restart Quality Logic tool
...    AND    Clear all Quality Logic logs
...    AND    setup sunspec modbus simulator    ${qualityLogicSunspecConf}
...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Set quality logic 2030.5 ip and sunspec ip in configuration file    ${conf_ERR_DERClient}
...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${qualityLogicFilesDir}    ConfigWrapper_DERClient.tar.gz
...    AND    Apply configuration
...    AND    get list of enabled testcases    ${testsuitename_Err_DERClient}
# ${qualityLogicConfDir}/dev_map_CORE.xml

test setup    Restart Quality Logic tool

Suite Teardown    Run keywords     stop sunspec simulator
    ...    AND    Close all connections
    # ...    AND    Log QL suite test report    ${testsuitename_Err_DERClient.upper()}

*** Variables ***
${conf_ERR_DERClient}     ${qualityLogicConfDir}/QL_derClient.xml

${2030_5_channelNo_ERR}    ${1}
${sunspec_channelNo_ERR}    ${4}

${2030_5_channelNo}    ${2030_5_channelNo_ERR}
${sunspec_channelNo}    ${sunspec_channelNo_ERR}


*** Keywords ***

*** Test Cases ***

ERR-001-Client
    [tags]    QL
        [Teardown]    Run keyword If    ${testExecuted}     Run keywords    stop sunspec simulator
        ...    AND    check if test passed
    ...    AND    fetch SyncConnect logs
    ...    AND    Run Keyword If Test Failed    Log quality logic Logs

    ${testExecuted}=    set Variable    ${FALSE}
    Pass Execution If    'ERR-001-Client' not in $enabled_testcasesList    ERR-001-Client not enabled hence skipping
    ${testExecuted}=    set Variable    ${TRUE}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Quality Logic testcase    ERR-001-Client    ${testsuitename_Err_DERClient}
