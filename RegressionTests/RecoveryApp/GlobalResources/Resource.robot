*** Settings ***
Resource            ../../gpc/GlobalResources/Resource.robot

*** Variables ***
${gpcfolder}             ${CURDIR}/../../gpc
${libsfolder}           ${CURDIR}/../../Libs
${fsfolder}               ${CURDIR}/../../fs
${DEBfolder}             ${CURDIR}/../../DEB_Output
${dccpfolder}              ${CURDIR}/../../dccp
${cleanupfolder}            ${CURDIR}/../../cleanup
${testfilescommon}            ${CURDIR}/../TestFiles/common


*** Keywords ***
Check Whether Failsafe Settings Enabled
    [Arguments]    ${config_location}    ${stage2}=${False}    ${stage3}=${False}    ${enable_kio_module}=${False}    ${protocol_health_check}=${False}

    # Retrieve all required values once

    ${recovery_enabled_raw}=    Get Tag Value In Config    ${config_location}    ENABLERECOVERY
    ${recovery_enabled}=    Convert To Integer    ${recovery_enabled_raw}

    Should Be Equal As Integers    ${recovery_enabled}    1

    ${device_restart_raw}=    Get Tag Value In Config    ${config_location}    DEVICERESTART
    ${device_restart}=    Convert To Integer    ${device_restart_raw}

    ${switch_to_baseline_raw}=    Get Tag Value In Config    ${config_location}    SWITCHTOBASELINE
    ${switch_to_baseline}=    Convert To Integer    ${switch_to_baseline_raw}

    ${enable_kio_module_raw}=    Get Tag Value In Config    ${config_location}    ENABLEKIOMODULE
    ${enable_kio_module_value}=    Convert To Integer    ${enable_kio_module_raw}

    ${protocol_health_check_raw}=    Get Tag Value In Config    ${config_location}    PROTOCOLHEALTHCHECK
    ${protocol_health_check_value}=    Convert To Integer    ${protocol_health_check_raw}

    # Stage2 (DEVICERESTART) Checks

    Run Keyword If    ${stage2} == ${True}    Should Be Equal As Integers    ${device_restart}    1
    Run Keyword If    ${stage2} == ${False}    Should Be Equal As Integers    ${device_restart}    0

    # Stage3 (SWITCHTOBASELINE) Checks

    Run Keyword If    ${stage3} == ${True}    Should Be Equal As Integers    ${switch_to_baseline}    1
    Run Keyword If    ${stage3} == ${False}    Should Be Equal As Integers    ${switch_to_baseline}    0

    # KIO Check (ENABLEKIOMODULE) Checks

    Run Keyword If    ${enable_kio_module} == ${True}    Should Be Equal As Integers    ${enable_kio_module_value}    1
    Run Keyword If    ${enable_kio_module} == ${False}    Should Be Equal As Integers    ${enable_kio_module_value}    0

    # Protocol Health Check (PROTOCOLHEALTHCHECK) Checks

    Run Keyword If    ${protocol_health_check} == ${True}    Should Be Equal As Integers    ${protocol_health_check_value}    1
    Run Keyword If    ${protocol_health_check} == ${False}    Should Be Equal As Integers    ${protocol_health_check_value}    0
Get Health Check Interval
    [Arguments]    ${config_location}
    ${healthintervalcheck}=    Get Tag Value In Config    ${config_location}    HEALTHCHECKINTERVAL
    [Return]    ${healthintervalcheck}

Get Healthcheck Retry Count
    [Arguments]    ${config_location}
    ${healthcheckretry}=    Get Tag Value In Config    ${config_location}    HEALTHCHECKRETRY
    [Return]    ${healthcheckretry}

Get Recovery Window
    [Arguments]    ${config_location}
    ${recoverywindow}=    Get Tag Value In Config    ${config_location}    RECOVERYWINDOW
    [Return]    ${recoverywindow}

Get Max Recovery Attempts
    [Arguments]    ${config_location}
    ${maxrecoveryattempts}=    Get Tag Value In Config    ${config_location}    MAXRECOVERYATTEMPTS
    [Return]    ${maxrecoveryattempts}


Start Timer And Log Every 10 Seconds
    [Arguments]    ${seconds}
    Log To Console    Starting timer for ${seconds} seconds...
    ${iterations}    Evaluate    int((${seconds} + 9) / 10)  # Calculates how many 10-second intervals
    FOR    ${i}    IN RANGE    1    ${iterations} + 1
        ${elapsed}    Evaluate    ${i} * 10 if ${i} * 10 <= ${seconds} else ${seconds}
        ${remaining}    Evaluate    ${seconds} - ${elapsed}
        Log To Console    Elapsed time: ${elapsed} seconds (Remaining: ${remaining} seconds)
        Sleep    10s
    END
    Log To Console    Timer completed!

Check 2030.5 connectivity
    log to console    Checking 2030.5 connection
    ${count_dcap}=    Get Pollcount Of Resource    /dcap
    ${count_dcap}=    Convert To Integer    ${count_dcap}
    Should Be True    ${count_dcap} > 0

Get Health From DCCP and check whether 
    [Arguments]    ${quality}
    log to console    Get Health From DCCP and check whether
    #${health_string}=    Get From Url    ${http_url_device_ip}:${portFwdSim_dccpPort}    /gethealth
    ${health_string}=    Resource.get    ${2030.5_Base_URL}    /gethealth    expected_RC=${200}
    Log    ${health_string}
    ${health_json}=    Convert String To JSON    ${health_string}
    ${health}=    Get Value From Json    ${health_json}    $..Health
    Log    ${health}
    ${health_str}=    Get From List    ${health}    0
    Should Be Equal As Strings    ${health_str}    ${quality}

setup portforwarder for dccp server comms
    [Arguments]    ${from_port}=9922    ${to_ip}=127.0.0.1    ${to_port}=8080
    log to console    SETTING PORTFORWADING
    setup portForwarder in test device    portforwarder_builder:V1
    start portForwarder without protocol in test device    ${from_port}    ${to_ip}    ${to_port}

stop portForwarder in test device
    log to console    stop portForwarder in test device
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    ${container_id}=   Execute command    docker ps -a | grep ${portForwarder_simulator} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    sudo=${portForwarder_Simulator_sudo}    sudo_password=${portForwarder_Simulator_PWD}
    Execute command    docker container rm -f ${container_id}     sudo=${portForwarder_Simulator_sudo}    sudo_password=${dev_pwd}

Verify Port State in Proc for Docker in test device
    [Arguments]    ${port_number}    ${state}    ${container_name}    ${sock_type}=TCP
    log to console    Verify Port State in Proc for Docker in test device    
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}     ${alias}
    IF    '${state}' == 'LISTEN' and '${sock_type}' == 'TCP'
           ${ret}=    Execute command    docker exec ${container_name} cat /proc/net/tcp | awk '$4 == "0A" {print substr($2, 9)}'    return_stdout=true    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    END
    IF    '${state}' == 'LISTEN' and '${sock_type}' == 'TCP6'
           ${ret}=    Execute command    docker exec ${container_name} cat /proc/net/tcp6 | awk '$4 == "0A" {print substr($2, 9)}'    return_stdout=true    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    END
    ${port_hex}=    Evaluate    hex(${port_number})[2:].upper()
    Should Contain    ${ret}    ${port_hex}

setup portForwarder in test device
    [Arguments]    ${portForwarder_image_name_test_device}
    log to console    setup portForwarder in test device
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}       
    Execute command    docker pull 192.168.100.217:5000/${portForwarder_image_name_test_device}    sudo=True    sudo_password=${dev_pwd}
    Execute command    docker tag 192.168.100.217:5000/${portForwarder_image_name_test_device} ${portForwarder_image_name_test_device}    sudo=True    sudo_password=${dev_pwd}

start portForwarder without protocol in test device
    [Arguments]    ${FromPort}    ${toIP}   ${ToPort}
    log to console    start portForwarder without protocol in test device
    stop portForwarder in test device  
    ${curr_conn}=    Get Connection
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    Execute command    docker run -d --rm --name ${portForwarder_simulator} --network host ${portForwarder_image_name} 0.0.0.0 ${FromPort} ${toIP} ${ToPort}     sudo=${portForwarder_Simulator_sudo}    sudo_password=${dev_pwd}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker in test device    ${portForwarder_simulator_port}    LISTEN    ${portForwarder_simulator}    

interval between recovery actions
    log to console    Test window
    ${retry_count}=    Get Healthcheck Retry Count    ${recovery_config_file}    
    ${health_check_interval}=    Get Health Check Interval    ${recovery_config_file}
    ${result}=    Evaluate    (${retry_count}+1)*${health_check_interval}
    [Return]    ${result}