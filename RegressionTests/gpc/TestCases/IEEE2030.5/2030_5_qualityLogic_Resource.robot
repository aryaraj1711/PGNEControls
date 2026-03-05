*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 Process
Library                 XML
Library                 String
Library                 ../../../Libs/2030_5/qualityLogic/PyRunCt.py


*** Variables ***
${qualityLogicFilesDir}    ${2030.5FilesDir}/qualityLogic
${qualityLogic_server_IP}    ${QUALITYLOGIC_IP}
${qualityLogic_listener_port}    8444
${qualityLogic_server_port_TLS}    8090
${tester_excutables_dir}    C:\Program Files (x86)\QualityLogic\IEEE 2030.5 Test System
${2030.5_qualityLogic_server_Base_URL_TLS}    https://${qualityLogic_server_IP}:${qualityLogic_server_port_TLS}
${2030.5_qualityLogic_listener_Base_URL_TLS}    https://${qualityLogic_server_IP}:${qualityLogic_listener_port}

#configurations
${qualityLogicConfDir}    ${qualityLogicFilesDir}/configurations
${qualityLogicSuiteConfDir}    ${qualityLogicFilesDir}/Client_Tester
${qualityLogicSunspecConf}    ${qualityLogicConfDir}/dev_map_QL.xml

${ClientTestSuiteAgg}       ${qualityLogicSuiteConfDir}/ClientTestSuiteAgg.cts
${ClientTestSuiteBasic}     ${qualityLogicSuiteConfDir}/ClientTestSuiteBasic.cts
${ClientTestSuiteComm}      ${qualityLogicSuiteConfDir}/ClientTestSuiteComm.cts
${ClientTestSuiteCore}      ${qualityLogicSuiteConfDir}/ClientTestSuiteCore.cts
${ClientTestSuiteErr}       ${qualityLogicSuiteConfDir}/ClientTestSuiteErr.cts
${ClientTestSuiteMaint}     ${qualityLogicSuiteConfDir}/ClientTestSuiteMaint.cts
${ClientTestSuiteUtil}      ${qualityLogicSuiteConfDir}/ClientTestSuiteUtil.cts

${testsuitename_Agg}                    Agg
${testsuitename_Basic}                  Basic
${testsuitename_Basic_DERClient}        Basic_DERClient
${testsuitename_Comm}                   Comm
${testsuitename_Comm_DERClient}         Comm_DERClient
${testsuitename_Core}                   Core
${testsuitename_Core_DERClient}         Core_DERClient
${testsuitename_Err}                    Err
${testsuitename_Err_DERClient}          Err_DERClient
${testsuitename_Maint}                  Maint
${testsuitename_Util}                   Util

${status_error}     ${-1}
${status_idle}     ${1}
${status_running}     ${2}

${2030_5_channelNo}    ${1}
${sunspec_channelNo}    ${2}

${Result_fail}    ${0}
${Result_pass}    ${1}
${Result_abort}    ${2}
${Result_live}    ${3}
${notification_ip}    ${dev_ip}
${QL_notification_URL}    https://${notification_ip}:${notification_port}/ntfy


*** Keywords ***
fetch SyncConnect logs
    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    Log_Traff_Monitor_On_Test_Failure    ${2030_5_channelNo}    ${sunspec_channelNo}
    Stop_Traff_Monitor

Log quality logic Logs

    OS.Log File    ${logfile}

Set quality logic 2030.5 ip and sunspec ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_qualityLogic_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${sunspec_simulator_ip}    Type    IP
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    NotificationUrl    ${QL_notification_URL}    Type    NotificationUrl
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

Setup quality logic server
    [Arguments]    ${testname}    ${testsuitename}
    ${root} =    Parse XML    ${qualityLogicSuiteConfDir}/ClientTestSuite${testsuitename}.cts
    ${enabledtc_list}=    Get Dictionary keys    ${EnabledTests}
    @{TestCases}=    Get Elements    ${root}    .//TestCase
    ${testCaseFound}=    Set variable    ${FALSE}
    FOR    ${tc}   IN    @{TestCases}
        ${tn}=    Get Element Text   ${tc}    ./TestName
        ${tn}=    Split String    ${tn}    ${SPACE}
        Run Keyword Unless    $tn[0] in $enabledtc_list   Continue For Loop
        Run Keyword Unless    '${tn[0]}'=='${testname}'   Continue For Loop
        ${isTestCaseEnabled}=    Get From Dictionary    ${EnabledTests}    ${tn}[0]
        Run keyword If    ${isTestCaseEnabled}    Set Element Text    ${tc}    true    xpath=./TestEnabled
        ${testCaseFound}=    Set variable    ${TRUE}
        Exit For Loop
    END
    Should be true    ${testCaseFound}    msg=Test case not enabled or not found
    Log Element    ${root}
    ${Suite_Config}    Element To String    ${root}
    Set Test variable    ${Suite_Config}
    Set Test variable    ${Suite_testCase}    ${testname}
    ${isSuccess}=    SetupSuite    ${2030.5_qualityLogic_listener_Base_URL_TLS}     ${Suite_testCase}    ${Suite_Config}
    Should be True    ${isSuccess}

get list of enabled testcases
    [Arguments]    ${testsuitename}
    ${enabled_testcasesList}=     Create List
    ${root} =    Parse XML    ${qualityLogicSuiteConfDir}/ClientTestSuite${testsuitename}.cts
    ${enabledtc_list}=    Get Dictionary keys    ${EnabledTests}
    @{TestCases}=    Get Elements    ${root}    .//TestCase
    FOR    ${tc}   IN    @{TestCases}
        ${tn}=    Get Element Text   ${tc}    ./TestName
        ${tn}=    Split String    ${tn}    ${SPACE}
        Run Keyword Unless    $tn[0] in $enabledtc_list   Continue For Loop
        ${isTestCaseEnabled}=    Get From Dictionary    ${EnabledTests}    ${tn}[0]
        Run keyword If    ${isTestCaseEnabled}    Append To List    ${enabled_testcasesList}    ${tn}[0]
    END
    Set Suite variable    ${enabled_testcasesList}

Run Quality Logic testcase
    [Arguments]    ${testname}    ${testsuitename}
    Stop SyncConnect
    Setup quality logic server    ${testname}    ${testsuitename}
    Start quality logic server
    Start SyncConnect
    Wait Until Keyword Succeeds    10x    2s    Start_Traff_Monitor    ${2030_5_channelNo}    ${sunspec_channelNo}
    wait till test finishes

Start quality logic server
    ${isSuccess}=    StartSuite    ${2030.5_qualityLogic_listener_Base_URL_TLS}    ${Suite_testCase}
    should be true    ${isSuccess}
    Wait Until Keyword Succeeds    30x    1s     Check if quality logic test started

Check if quality logic test started
    ${statusCode}    ${msg}=    getTestStatus    ${2030.5_qualityLogic_listener_Base_URL_TLS}
    should be equal    ${statusCode}    ${status_running}

Check if quality logic test ended
    ${statusCode}    ${msg}=    getTestStatus    ${2030.5_qualityLogic_listener_Base_URL_TLS}
    should be equal    ${statusCode}    ${status_idle}

restart sunspec simulator if not running
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${sunspec_simulator_ip}    ${sunspec_simulator_username}    ${sunspec_Simulator_PWD}   ${alias_external}
    ${ret}=    Execute command    ps ax |grep ${sunspec_simulator}   sudo=${sunspec_Simulator_sudo}    sudo_password=${sunspec_Simulator_PWD}
    Run keyword If    '${ret}[0]' is '${EMPTY}'    Run keywords        start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    Switch connection with alias    ${curr_conn.alias}

wait till test finishes
    Wait Until Keyword Succeeds    720x    5s    Run keywords    restart sunspec simulator if not running
    ...    AND    Check if quality logic test ended

get Quality Logic Logs for testcase
    ${isSuccess}    ${logfile}=    getQualityLogicTestLogs    ${2030.5_qualityLogic_listener_Base_URL_TLS}    ${Suite_testCase}
    Return From Keyword If    not ${isSuccess}    ${NONE}
    [Return]    ${logfile}
    # OS.Log File    ${logfile}
check if test passed
    ${logfile}=    get Quality Logic Logs for testcase
    Set test variable    ${logfile}
    Run keyword If    '${logfile}' is '${NONE}'    Fail    msg=No log file Quality Logic tool might have crashed
    ${QL_log}=    OS.Grep File    ${logfile}    Test Case Result: PASS
    Run keyword If    '${QL_log}' is '${EMPTY}'    Fail    msg=${Suite_testCase} Failed
    # ${Result}=    get Result from Qulaity logic tool
    # Run keyword If    ${Result}!=${Result_pass}    Fail    TestCase : ${Suite_testCase} Failed

Clear all Quality Logic logs
    get    ${2030.5_qualityLogic_listener_Base_URL_TLS}    /clienttester/clearlogs

Restart Quality Logic tool
    get    ${2030.5_qualityLogic_listener_Base_URL_TLS}    /clienttester/restart

get Result from Qulaity logic tool
    ${Result}=    getTestResult    ${2030.5_qualityLogic_listener_Base_URL_TLS}    ${Suite_testCase}
    Run keyword If    '${Result}'=='FAIL'    Return from keyword    ${Result_fail}
    ...    ELSE if   '${Result}'=='PASS'    Return from keyword    ${Result_pass}
    ...    ELSE if   '${Result}'=='ABORT'    Return from keyword    ${Result_abort}
    ...    ELSE if   '${Result}'=='LIVE'    Return from keyword    ${Result_live}
    ...    ELSE     Return from keyword    ${-1}

Log QL suite test report
    [Arguments]    ${suite}
    ${suiteLog}=    HTTPrequest.get    ${2030.5_qualityLogic_listener_Base_URL_TLS}    /clienttester/svrlog/${suite}_TestSuite_Report.txt
    Log    ${suite}_TestSuite_Report \n========================\n${suiteLog}

