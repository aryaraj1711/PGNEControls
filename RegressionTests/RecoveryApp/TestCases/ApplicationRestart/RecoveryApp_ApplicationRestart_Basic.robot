*** Settings ***
Resource                ../../../gpc/GlobalResources/Resource.robot
Resource                ../../../gpc/GlobalResources/PortForwarder.robot
Resource                ../../../gpc/TestCases/IEEE2030.5/Resource.robot
Resource                ../../../RecoveryApp/GlobalResources/Resource.robot
Resource                ../../../fs/GlobalResources/Resource.robot
Resource                ../../../dccp/GlobalResources/Resource.robot
Library                 Collections
Library                 XML
Library                 String
Library                 ../../../Libs/Utils/sunspec_utils.py
Library                 ../../../Libs/Custom_Requests.py
Library                 JSONLibrary

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections
*** Variables ***
${stage1}                                                    ${testfilescommon}/stage1
${2030.5_server_DB}                                          ${stage1}/serverdb
${establish_connection_DB}                                   ${2030.5_server_DB}/2030.5_ConnectionEstablishment.xml
${recovery_config_file}                                               ${stage1}/RecoveryApp_ApplicationRestart_Enabled.xml
${blank_config_file}                                         ${stage1}/BlankConfig.xml
${TestFilesGPC}                                              ${gpcfolder}/TestFiles
${TestFilesGPCcommon}                                        ${TestFilesGPC}/common 
${config_wrapper}                                            ${TestFilesGPCcommon}/2030.5/configWrapper
${TestCasesGPC}                                              ${gpcfolder}/TestCases
${good_health}                                               Good
${bad_health}                                                Bad
${portForwarder_image_name_test_device}                      ##add name of portforwarder image
${portFwdSim_dccpPort}                                       9922
${2030.5_Base_URL}                                           http://${device_ip}:${portFwdSim_dccpPort}
${http_url_device_ip}                                        http://${device_ip}
${pwd}                                                       Ase1.1
*** Keywords ***

Check Timestamp DCCP
    log to console    Check Timestamp DCCP  
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    ${output}=    Execute Command    systemctl show dccp.service -p ActiveEnterTimestamp
    log to console    ${output}   
    # Extract the timestamp as a substring from the output string
    ${timestamp}=    Get Substring    ${output}    0    100  # Adjust the substring length if needed
    Log    ${timestamp}    
    [Return]    ${timestamp}


Check For Difference in DCCP Timestamp
    log to console    Compare Timestamps DCCP
    [Arguments]    ${expected_timestamp} 
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    ${output}=    Execute Command    systemctl show dccp.service -p ActiveEnterTimestamp
    log to console    ${output}
    # Extract the timestamp from the output string
    ${current_timestamp}=    Get Substring    ${output}    0    100  # Adjust the length as needed
    Run Keyword If    '${current_timestamp}' == '${expected_timestamp}'    Fail    Timestamp mismatch! Expected: ${expected_timestamp}, Got: ${current_timestamp}
    Log    Timestamps match. Current timestamp: ${current_timestamp}
    [Return]    ${current_timestamp}





*** Test Cases ***
RecoveryApp-Stage1-ApplicationRestart
    [Documentation]    = Application restart is tested
    [tags]                Recovery      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Log    ${CURDIR}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${establish_connection_DB}
    ...    AND    setup portforwarder for dccp server comms
    ...    AND    Set 2030.5 ip    ${recovery_config_file}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${config_wrapper}    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop portForwarder in test device
    ...    AND    Put config in Bundle and download configuration    ${blank_config_file}    ${config_wrapper}    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Dccp-DbDelete

    ${old_pid}=    Wait until keyword succeeds    15x    2s    Get process pid    sgl.hex
    ${expected_timestamp}=    Check Timestamp DCCP
    ${test_window}=    interval between recovery actions
    Check Whether Failsafe Settings Enabled    ${recovery_config_file}    ${False}    ${False}    ${False}    ${True}    
    Wait Until Keyword Succeeds    10x    3s    Check 2030.5 connectivity
    Wait Until Keyword Succeeds    16x    10s    Get Health From DCCP and check whether    ${good_health}
    log to console    good health recieved
    stop 2030.5 server
    log to console    2030.5 server stopped            
    Wait Until Keyword Succeeds    13x    20s    Get Health From DCCP and check whether    ${bad_health}
    log to console    starting timer
    Sleep    ${test_window}
    Check whether process pid has changed    sgl.hex    ${old_pid}
    Check For Difference in DCCP Timestamp    ${expected_timestamp}



