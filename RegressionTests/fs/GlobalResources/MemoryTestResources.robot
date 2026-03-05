*** Settings ***
Resource          Resource.robot
Resource          ../../gpc/GlobalResources/Resource.robot

*** Variables ***
${ASANLOGSPATH}         ${outLocation}/asanlogs
${VALGRINDLOGSPATH}     ${outLocation}/valgrindlogs

*** Keywords ***
# Memory Leak Check
Log AsanLog
    [Arguments]    ${filename}
    ${fixedname}    ${pid}=    Split String    ${filename}    separator=.    max_split=1
    ${filecontents}=    OS.Get File    asanlogs/${filename}
    Log    Process with pid ${pid} crashed.${\n} ${filecontents}    ERROR

Get most recent log file
    [Arguments]    ${filename}
    Get file from SYNCConnect     ${VALGRINDLOGSPATH}/${filename}    valgrindlogs/${filename}
    ${filecontents}=    OS.Get File    valgrindlogs/${filename}
    # TODO: Remove
    Log Many    ${filecontents}

Log ValgrindLog
    [Arguments]    ${filename}
    ${logname}    ${pid}=    Split String    ${filename}    separator=.    max_split=1
    Run Keyword If    "${logname}"=="dccplog"     Get most recent log file    ${filename}
    ${filecontents}=    OS.Get File    valgrindlogs/${filename}
    ${def_lost_lines}=     Get Lines Containing String    ${filecontents}    definitely lost:
    Return From Keyword If    "${def_lost_lines}"=="${EMPTY}"
    ${no_leak_lines}=     Get Lines Containing String    ${def_lost_lines}    0 bytes in 0 blocks
    Run Keyword If    "${no_leak_lines}"=="${EMPTY}"    Run Keywords    FAIL    ${def_lost_lines}
    ...    AND    Log    ${filecontents}    ERROR

Check Address Sanitizer logs
    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}
    Get Directory from SYNCConnect    ${ASANLOGSPATH}    asanlogs
    Clear Asan Logs
    ${count}=    OS.Count Files In Directory    asanlogs
    Run Keyword if    ${count}==${0}    Return from Keyword
    Run Keyword And Continue On Failure    Fail    msg=Memory leak detected
    @{files}=    OS.List Files In Directory    asanlogs
    : FOR    ${file}    IN    @{files}
    \    Log AsanLog    ${file}
    [Teardown]    OS.Remove Directory    asanlogs    recursive=True


Check for Memory Leak
    # Run Keyword If    ${SANITIZER}    Check Address Sanitizer logs
    # ...    ELSE IF    ${VALGRIND}    Get Valgrind log
    # ...    ELSE       Return From Keyword
    ${enabled}=    Get Variable Value    ${MOSQUITO_BROKER_LOG_ENA}    0
    IF   ${enabled}==1
        Fetch Mosquitto Logs If Test Failed
    END
    post teardown actions

Clear Asan Logs
    Return From Keyword If    ${SANITIZER} is False
    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}
    Execute command in SYNCConnect    rm -rf ${ASANLOGSPATH}/*

Clear Valgrind Logs
    Return From Keyword If    ${VALGRIND} is False
    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}
    Execute command in SYNCConnect    rm -rf ${VALGRINDLOGSPATH}/*

Get Valgrind log
    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}
    #Stop GPC so that we can have the valgrind log.
    Stop GPC
    Get Directory from SYNCConnect    ${VALGRINDLOGSPATH}    valgrindlogs
    ${dccp_pid}=    Get process pid    dccp
    Execute command     kill -15 ${dccp_pid}    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    ${count}=    OS.Count Files In Directory    valgrindlogs
    Run Keyword if    ${count}==${0}    Return from Keyword
    Run Keyword And Continue On Failure    Fail    msg=Memory leak detected
    @{files}=    OS.List Files In Directory    valgrindlogs
    : FOR    ${file}    IN    @{files}
    \    Log ValgrindLog    ${file}
    Clear Valgrind Logs
    Execute command     docker restart syncconnectdocker_syncconnect_1
    [Teardown]    OS.Remove Directory    valgrindlogs    recursive=True

Clear Memory test logs
    Clear Asan Logs
    Clear Valgrind Logs
