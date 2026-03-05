*** Settings ***
Resource            Resource.robot
Library             DateTime

*** Variables ***
${TRAFFLOG_DIR}         ${CURDIR}/../Files/logs
${LAST_STOP_TIME}       1995-06-12 12:00:00.000
*** Keywords ***
# Traffic Monitor Keywords
Start_Traff_Monitor
    [Arguments]    ${FirstChannel}    ${SecondChannel}=${0}    ${IP_Addr}=${device_ip}
    Return From Keyword If    ${Traff_Monitor}==False
    Log To Console    Starting Traffic Monitor
    ${CURRENT_TIME}=    Get Current Date
    ${TIME_DIFF}=     Subtract Date From Date    ${CURRENT_TIME}    ${LAST_STOP_TIME}
    Run Keyword If    ${TIME_DIFF} < 0.5    Sleep    ${TIME_DIFF}
    Check whether process port listening    sgl.hex    2400
    ${status}=    StartTrafficMonitor    ${IP_Addr}    ${2400}    ${FirstChannel}    ${SecondChannel}
    Should be True    ${status}
    Sleep    3s

Stop_Traff_Monitor
    [Arguments]    ${IP_Addr}=${device_ip}
    Return From Keyword If    ${Traff_Monitor}==False
    Log to console     Stopping Traffic Monitor
    StopTrafficMonitor    ${IP_Addr}
    ${CURRENT_TIME}=    Get Current Date
    Set Suite Variable    ${LAST_STOP_TIME}    ${CURRENT_TIME}
    Log to console     Stopped Traffic Monitor

Get_Traff_Monitor_log
    [Arguments]    ${channel}    ${IP_Addr}=${device_ip}
    Return From Keyword If    ${Traff_Monitor}==False
    Sleep    2s
    ${log}=    RetrieveLog    ${IP_Addr}    ${channel}
    Log Many   Log for Channel ${channel} from Device with IP ${IP_Addr}: ${\n} ${log}
    [Return]    ${log}

# Helper Keywords
Log_Traff_Monitor_On_Test_Failure
    [Arguments]    ${channel1}=${1}    ${channel2}=${0}    ${IP_Addr}=${device_ip}  ${ignore_failure}=${0}
    IF  ${ignore_failure} == ${0}
        Run Keyword If Test Failed    Run Keywords     Get_Traff_Monitor_log    ${channel1}     ${IP_Addr}
        ...    AND    Run Keyword if    ${channel2}!=${0}    Get_Traff_Monitor_log    ${channel2}       ${IP_Addr}
    ELSE
        Run Keywords     Get_Traff_Monitor_log    ${channel1}     ${IP_Addr}
        ...    AND    Run Keyword if    ${channel2}!=${0}    Get_Traff_Monitor_log    ${channel2}       ${IP_Addr}
    END

Log_Traff_Monitor
    [Arguments]    ${channel1}=${1}    ${channel2}=${0}    ${IP_Addr}=${device_ip}
    Get_Traff_Monitor_log    ${channel1}     ${IP_Addr}
    Run Keyword if    ${channel2}!=${0}    Get_Traff_Monitor_log    ${channel2}       ${IP_Addr}

Log_Traff_Monitor_On_Any_Test_Failure
    [Arguments]    ${channel1}=${1}    ${channel2}=${0}    ${IP_Addr}=${device_ip}
    Run Keyword If Any Tests Failed    Run Keywords     Get_Traff_Monitor_log    ${channel1}     ${IP_Addr}
    ...    AND    Run Keyword if    ${channel2}!=${0}    Get_Traff_Monitor_log    ${channel2}       ${IP_Addr}

Start_Traff_Monitor_on_Main_and_Standby
    [Arguments]    ${FirstChannel}    ${SecondChannel}=${0}
    ${old_alias}=    Set Variable    ${alias}
    Run Keyword if    "${alias}"!="main"    Switch to main
    Start_Traff_Monitor    ${FirstChannel}    ${SecondChannel}
    Switch to standby
    Start_Traff_Monitor    ${FirstChannel}    ${SecondChannel}
    Run Keyword if    "${old_alias}"=="main"    Switch to main
