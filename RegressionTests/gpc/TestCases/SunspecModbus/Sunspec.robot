*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../../GlobalResources/PortForwarder.robot
Resource                ../../GlobalResources/DNP3_M_SimulatorResource.robot
Resource                ../ScriptEngineMaster/Resource.robot
Resource                Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Install Application    socat
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Pull and tag docker image from repo    ${OPCUA_simulator}
...    AND    Pull and tag docker image from repo    ${DNP3M_SIM_image_name}
...    AND    Pull and tag docker image from repo    ${portForwarder_image_name}
...    AND    setup sunspec modbus simulator
...    AND    Clear Asan Logs
...    AND    Get interface name
Suite Teardown    Close all connections


*** Variables ***
${config_datatype}                  ${sunspecFilesDir}/sunspec_datatype.xml
${config_serial}                    ${sunspecFilesDir}/sunspec_serial.xml
${config_bitfield16}                ${sunspecFilesDir}/sunspec_bitfield16.xml
${config_bitfield32}                ${sunspecFilesDir}/sunspec_bitfield32.xml
${config_bitfield16_serial}         ${sunspecFilesDir}/sunspec_bitfield16_serial.xml
${config_bitfield32_serial}         ${sunspecFilesDir}/sunspec_bitfield32_serial.xml
${config_command}                   ${sunspecFilesDir}/sunspec_cmd.xml
${config_diagnostic}                ${sunspecFilesDir}/sunspec_diagnostic.xml
${config_multidrop}                 ${sunspecFilesDir}/sunspec_multidrop.xml
${config_repeatingBlock}            ${sunspecFilesDir}/sunspec_repeatingBlock.xml
${config_event}                     ${sunspecFilesDir}/sunspec_event.xml
${config_event_false}               ${sunspecFilesDir}/sunspec_event_false.xml
${config_pollcycle}                 ${sunspecFilesDir}/sunspec_pollcycle.xml
${config_disconnection}             ${sunspecFilesDir}/sunspec_disconnection.xml
${config_deadband}                  ${sunspecFilesDir}/sunspec_deadband.xml
${config_deadband_max}              ${sunspecFilesDir}/sunspec_deadband_max.xml
${config_scale_lower}               ${sunspecFilesDir}/sunspec_scaling_lower_limit.xml
${config_scale_higher}              ${sunspecFilesDir}/sunspec_scaling_higher_limit.xml
${config_scale_sunssf_dynamic}      ${sunspecFilesDir}/sunspec_scaling_dynamic.xml
${config_unsupported_value}         ${sunspecFilesDir}/sunspec_unsupported_values.xml
${sub_topic}                        sunspec/Publisher2
${config_genpointUpdation}          ${sunspecFilesDir}/SunSpecModbus_GenPointUpdation.xml
${config_sunspec_dnp3_commandTimeout}                   ${sunspecFilesDir}/sunspec_dnp3_commandTimeout.xml
${config_sunspec_dnp3_commandFailure}                   ${sunspecFilesDir}/sunspec_dnp3_commandFailure.xml

${sunspec_ip}                   ${EXT_DEV_IP}

*** Keywords ***

get average time for each message
    [Arguments]    ${recvdMsg}
    log    ${recvdMsg}
    ${avgTime}=    set Variable    ${0}
    ${timeList}=    Create list
    FOR    ${i}    IN   @{recvdMsg}
        ${data}=    evaluate    json.loads('''${i}''')    json
        ${recevdvalue}=    Get From Dictionary    ${data}    time
        Append To List    ${timeList}    ${recevdvalue}
    END
    ${noOfMsg}=    get length    ${timeList}
    log    ${timeList}
    FOR    ${i}    IN RANGE    ${1}    ${noOfMsg}
        ${date1}=    Convert To Number    ${timeList[${i}]}
        ${date1}=    evaluate    ${date1}/1000
        ${date2}=    Convert To Number    ${timeList[${i}-1]}
        ${date2}=    evaluate    ${date2}/1000
        ${difftime}=    Subtract Date From Date    ${date1}    ${date2}
        ${avgTime}=    evaluate    ${avgTime}+${difftime}
    END
    ${noOfdiff}=   evaluate    ${noOfMsg}-1
    ${avgTime}=    evaluate    ${avgTime}/${noOfdiff}
    [Return]    ${avgTime}

verify average time for 1sec point
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher6/1  qos=${0}  timeout=${0}    limit=${0}
    create ${10} events every 500ms with value ${7500} for point ${121} WMax fixed ${0}
    Wait Until Keyword Succeeds    2x    1s    Should Not Be Empty    ${recvdMsg}
    ${avgTime}=    get average time for each message    ${recvdMsg}
    Run Keyword And Continue On Failure   Run Keyword If    ${avgTime} > ${1.5} or ${avgTime} < ${0.8}    Fail    expected average time is 1, got ${avgTime}
    [Teardown]    MQTTLibrary.Unsubscribe    sunspec/Publisher6/1

verify average time for 5sec point
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher6/5  qos=${0}  timeout=${0}    limit=${0}
    create ${5} events every 3s with value ${240} for point ${121} VRef fixed ${0}
    Wait Until Keyword Succeeds    2x    1s    Should Not Be Empty    ${recvdMsg}
    ${avgTime}=    get average time for each message    ${recvdMsg}
    Run Keyword And Continue On Failure   Run Keyword If    ${avgTime} > ${5.5} or ${avgTime} < ${4.5}    Fail    expected average time is 5, got ${avgTime}
    [Teardown]    MQTTLibrary.Unsubscribe    sunspec/Publisher6/5

Convert Sunspec Scaling Factor To Multiplier
    [Arguments]    ${sF}
    ${sF}=    Convert to Integer    ${sF}    16 
    IF    ${sF} > 32767  
        ${tmp}=    Evaluate    ${sF} - ${65536}
    ELSE     
        ${tmp}=    ${sF}
    END     
    ${sF}=    Evaluate    ${10} ** ${tmp}
    [Return]    ${sF}    

Get value in hex as uint16 point
    [Arguments]    ${val}
    ${valHex}=    Convert To Hex    ${val}    length=4
    [Return]    ${valHex}  



Download Configuration and apply
    [Arguments]    ${configfilelocation}
    ${bundlelocation}=    Make Config Bundle    ${configfilelocation}
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz
    Apply configuration

Check DNP3 Command Status
    [Arguments]    ${address}    ${status}
    ${resp}=    DNP3M Fetch Command Response    ${address}
    Should Be Equal As Strings    ${resp.content}    ${status}

*** Test Cases ***
Value verification test tcp
    [Documentation]    = AT-GPC-Sunspec-1 =
    [Tags]    protocol_sunspecmx      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_datatype}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.UnSubscribe    sunspec/Publisher1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher1  qos=${0}  timeout=${15}    limit=${0}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    verify values    ${recvdMsg}

Value verification test serial
    [Documentation]    = AT-GPC-Sunspec-2 =
    [Tags]    protocol_sunspecmx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    make virtual port pairs
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator serial
    ...    AND    make bundle and download configuration    ${config_serial}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.UnSubscribe    sunspec/Publisher1
    ...    AND    Destroy virtual port pairs
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher1  qos=${0}  timeout=${15}    limit=${0}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    verify values    ${recvdMsg}

Command point test
    [Documentation]    = AT-GPC-Sunspec-3 =
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_command}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port listening    sgl.hex    port=20000
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    ${initialvalue_int16}=    get_value_from_config    ${131}    W1    repeating    ${0}
    log    ${initialvalue_int16}
    ${initialvalue_uint16}=    get_value_from_config    ${131}    ActCrv    fixed    ${0}
    log    ${initialvalue_uint16}
    ${initialvalue_bitfield16}=    get_value_from_config    ${131}    ModEna    fixed    ${0}
    log    ${initialvalue_bitfield16}
    ${frame}=    Create List    ${0x05}    ${0x64}    ${0x12}    ${0xC4}    ${0x04}    ${0x00}    ${0x01}    ${0x00}    ${0xFB}    ${0x67}    ${0xC6}    ${0xC4}    ${0x05}    ${0x29}    ${0x02}    ${0x28}    ${0x01}    ${0x00}    ${0x01}    ${0x00}    ${0x64}    ${0x00}    ${0x00}    ${0x22}    ${0x88}
    Send dnp frame to slave and Subscribe    ${frame}    ${100}    ${sub_topic}/int16
    ${frame}=    Create List    ${0x05}    ${0x64}    ${0x12}    ${0xC4}    ${0x04}    ${0x00}    ${0x01}    ${0x00}    ${0xFB}    ${0x67}    ${0xC6}    ${0xC4}    ${0x05}    ${0x29}    ${0x02}    ${0x28}    ${0x01}    ${0x00}    ${0x02}    ${0x00}    ${0x01}    ${0x00}    ${0x00}    ${0x94}    ${0xFE}
    Send dnp frame to slave and Subscribe    ${frame}    ${1}    ${sub_topic}/uint16
    ${frame}=    Create List    ${0x05}    ${0x64}    ${0x12}    ${0xC4}    ${0x04}    ${0x00}    ${0x01}    ${0x00}    ${0xFB}    ${0x67}    ${0xC6}    ${0xC4}    ${0x05}    ${0x29}    ${0x02}    ${0x28}    ${0x01}    ${0x00}    ${0x03}    ${0x00}    ${0x19}   ${0x00}    ${0x00}    ${0xAB}    ${0xC6}
    Send dnp frame to slave and Subscribe    ${frame}    ${25}    ${sub_topic}/bitfield16

Repeating block test
    [Documentation]    = AT-GPC-Sunspec-4 =
    [tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_repeatingBlock}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.UnSubscribe    sunspec/Publisher4
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher4  qos=${0}  timeout=${15}    limit=${0}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    verify values    ${recvdMsg}

Multidrop test serial
    [Documentation]    = AT-GPC-Sunspec-5 =
    [Tags]    protocol_sunspecmx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    make virtual port pairs
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator serial
    ...    AND    make bundle and download configuration    ${config_multidrop}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.UnSubscribe    sunspec/Publisher3
    ...    AND    Destroy virtual port pairs
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher3  qos=${0}  timeout=${15}    limit=${0}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    verify all nodes    ${recvdMsg}
    verify values    ${recvdMsg}

Diagnostic point test
    [Documentation]    = AT-GPC-Sunspec-6 =
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_diagnostic}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    sleep    5s
    verify diagnostic point when simulator disconnected
    verify diagnostic point when simulator connected
    verify diagnostic point when simulator disconnected

Disconnection for long time test
    [Documentation]    = AT-GPC-Sunspec-7 =
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_disconnection}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    sleep    5s
    verify diagnostic point when simulator disconnected
    Run Keyword If    ${SANITIZER}    sleep    ${waitTime}    #waiting to find any Leak
    ...    ELSE IF    ${VALGRIND}    sleep    ${waitTime}

dynamic Event test
    [Documentation]    = AT-GPC-Sunspec-8 =
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_event}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.UnSubscribe    sunspec/Publisher6
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    sleep    5s
    ${val}=    set Variable    ${7500}
    FOR    ${i}    IN RANGE   5
        ${val}=   Evaluate    ${val}+${i}+${1}
        ${valhex}=    Convert To Hex    ${val}    length=4
        ${recvdMsg}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher6  qos=${0}  timeout=${0}    limit=${1}
        change value in simulator    ${121}    WMax    fixed    ${0}    ${valhex}
        Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
        MQTTLibrary.UnSubscribe    sunspec/Publisher6
        verify value    ${recvdMsg}[0]    ${val}    value
    END

poll cycle test
    [Documentation]    = AT-GPC-Sunspec-9 =
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_pollcycle}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    verify average time for 1sec point
    verify average time for 5sec point

False event test
    [Documentation]    = AT-GPC-Sunspec-10 =
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_event_false}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.unSubscribe    sunspec/Publisher7
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    sleep    5s
    ${val}=    set Variable    ${7500}
    ${valhex}=    Convert To Hex    ${val}    length=4
    FOR    ${i}    IN RANGE   5
        ${recvdMsg}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher7  qos=${0}  timeout=${0}    limit=${1}
        change value in simulator    ${121}    WMax    fixed    ${0}    ${valhex}
        Sleep   2s
        MQTTLibrary.unSubscribe    sunspec/Publisher7
        Should Be Empty    ${recvdMsg}
    END

Deadband - increase in point value
    [Documentation]    = AT-GPC-Sunspec-11 =
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_deadband}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port listening    sgl.hex    port=20000
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    ${sub_topic}/int16
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    ${val}=    set Variable    ${1000}
    ${valhex}=    Convert To Hex    ${val}    length=4
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${sub_topic}/int16  qos=${0}  timeout=${0}    limit=${1}
    change value in simulator    ${131}    W1    repeating    ${0}    ${valhex}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    ${sub_topic}/int16
    verify value    ${recvdMsg}[0]    ${val}    value
    FOR    ${i}    IN RANGE   10
        ${val}=   Evaluate    ${val}+${1}
        verify event is not getting generated     ${sub_topic}/int16     ${131}    W1    repeating    ${0}     ${val}
    END
    ${val}=    set Variable    ${1011}
    ${valhex}=    Convert To Hex    ${val}    length=4
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${sub_topic}/int16  qos=${0}  timeout=${0}    limit=${1}
    change value in simulator    ${131}    W1    repeating    ${0}    ${valhex}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    ${sub_topic}/int16
    verify value    ${recvdMsg}[0]    ${val}    value

Deadband - decrease in point value
    [Documentation]    = AT-GPC-Sunspec-12 =
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_deadband}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port listening    sgl.hex    port=20000
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    ${sub_topic}/int16
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    ${val}=    set Variable    ${1000}
    ${valhex}=    Convert To Hex    ${val}    length=4
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${sub_topic}/int16  qos=${0}  timeout=${0}    limit=${1}
    change value in simulator    ${131}    W1    repeating    ${0}    ${valhex}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    ${sub_topic}/int16
    verify value    ${recvdMsg}[0]    ${val}    value
    FOR    ${i}    IN RANGE   10
        ${val}=   Evaluate    ${val}-${1}
        verify event is not getting generated     ${sub_topic}/int16     ${131}    W1    repeating    ${0}     ${val}
    END
    ${val}=    set Variable    ${989}
    ${valhex}=    Convert To Hex    ${val}    length=4
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${sub_topic}/int16  qos=${0}  timeout=${0}    limit=${1}
    change value in simulator    ${131}    W1    repeating    ${0}    ${valhex}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    ${sub_topic}/int16
    verify value    ${recvdMsg}[0]    ${val}    value

Deadband maximum value
    [Documentation]    = AT-GPC-Sunspec-13 =
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_deadband_max}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port listening    sgl.hex    port=20000
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    ${sub_topic}/bitfield32
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    ${val}=    set Variable    ${2147483649}
    ${valhex}=    Convert To Hex    ${val}    length=8
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${sub_topic}/bitfield32  qos=${0}  timeout=${0}    limit=${1}
    change value in simulator    ${102}    Evt1    fixed    ${0}    ${valhex}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    ${sub_topic}/bitfield32
    verify value    ${recvdMsg}[0]    ${val}    value
    verify event is not getting generated     ${sub_topic}/bitfield32     ${102}    Evt1    fixed    ${0}     ${100}
    ${val}=    set Variable    ${0}
    ${valhex}=    Convert To Hex    ${val}    length=8
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${sub_topic}/bitfield32  qos=${0}  timeout=${0}    limit=${1}
    change value in simulator    ${102}    Evt1    fixed    ${0}    ${valhex}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    ${sub_topic}/bitfield32
    verify value    ${recvdMsg}[0]    ${val}    value

Scaling lower limit
    [Documentation]    = AT-GPC-Sunspec-14 =
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_scale_lower}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port listening    sgl.hex    port=20000
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    ${sub_topic}/bitfield32
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    ${val}=    set Variable    ${2147483649}
    ${valhex}=    Convert To Hex    ${val}    length=8
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${sub_topic}/bitfield32  qos=${0}  timeout=${0}    limit=${1}
    change value in simulator    ${102}    Evt1    fixed    ${0}    ${valhex}
    ${val}=    Evaluate    ${val} * 0.00001
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    ${sub_topic}/bitfield32
    verify value    ${recvdMsg}[0]    ${val}    value

Scaling higher limit
    [Documentation]    = AT-GPC-Sunspec-15 =
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_scale_higher}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port listening    sgl.hex    port=20000
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    ${sub_topic}/bitfield32
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    ${val}=    set Variable    ${45}
    ${valhex}=    Convert To Hex    ${val}    length=8
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${sub_topic}/bitfield32  qos=${0}  timeout=${0}    limit=${1}
    change value in simulator    ${102}    Evt1    fixed    ${0}    ${valhex}
    ${val}=    Evaluate    ${val} * 100000
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    ${sub_topic}/bitfield32
    verify value    ${recvdMsg}[0]    ${val}    value

BitString16 test tcp
    [Documentation]    = AT-GPC-Sunspec-16 =
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_bitfield16}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    ${val}=    set Variable    ${65534}
    ${valhex}=    Convert To Hex    ${val}    length=4
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher1  qos=${0}  timeout=${0}    limit=${17}
    change value in simulator    ${131}    ModEna    fixed    ${0}    ${valhex}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    sunspec/Publisher1
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    verify bitstring values    ${recvdMsg}      ${val}

BitString16 test serial
    [Documentation]    = AT-GPC-Sunspec-17 =
    [Tags]    protocol_sunspecmx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    make virtual port pairs
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator serial
    ...    AND    make bundle and download configuration    ${config_bitfield16_serial}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    sunspec/Publisher1
    ...    AND    Destroy virtual port pairs
    ...    AND    Run Keyword And Ignore Error           MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    ${val}=    set Variable    ${65534}
    ${valhex}=    Convert To Hex    ${val}    length=4
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher1  qos=${0}  timeout=${0}    limit=${17}
    change value in simulator    ${131}    ModEna    fixed    ${0}    ${valhex}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    sunspec/Publisher1
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    verify bitstring values    ${recvdMsg}      ${val}

BitString32 test tcp
    [Documentation]    = AT-GPC-Sunspec-18 =
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_bitfield32}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    sunspec/Publisher1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    ${val}=    set Variable    ${32}
    ${valhex}=    Convert To Hex    ${val}    length=8
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher1  qos=${0}  timeout=${0}    limit=${33}
    change value in simulator    ${101}    Evt1    fixed    ${0}    ${valhex}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    sunspec/Publisher1
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    verify bitstring values    ${recvdMsg}      ${val}

BitString32testserial
    [Documentation]    = AT-GPC-Sunspec-19 =
    [Tags]    protocol_sunspecmx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    make virtual port pairs
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator serial
    ...    AND    make bundle and download configuration    ${config_bitfield32_serial}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    sunspec/Publisher1
    ...    AND    Destroy virtual port pairs
    ...    AND    Run Keyword And Ignore Error          MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    ${val}=    set Variable    ${32}
    ${valhex}=    Convert To Hex    ${val}    length=8
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher1  qos=${0}  timeout=${0}    limit=${33}
    change value in simulator    ${101}    Evt1    fixed    ${0}    ${valhex}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    sunspec/Publisher1
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    verify bitstring values    ${recvdMsg}      ${val}

Unsupported values
    [Documentation]    = AT-GPC-Sunspec-20 =
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_unsupported_value}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port listening    sgl.hex    port=20000
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    unsupported value check   ${sub_topic}/bitfield32     ${102}    Evt1    fixed    ${0}     ${4294967295}   8
    unsupported value check   ${sub_topic}/int16     ${101}    VA    fixed    ${0}     ${32768}      4
    unsupported value check   ${sub_topic}/uint16     ${101}    AphA    fixed    ${0}     ${65535}      4
    unsupported value check   ${sub_topic}/sunssf     ${101}    A_SF    fixed    ${0}     ${32768}      4

Sunspec Scaling Factor Change Detection - Read Point
    [Documentation]   
    [Tags]    protocol_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_scale_sunssf_dynamic}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port listening    sgl.hex    port=20000
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    ${sub_topic}/sunssf-test
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    ${val_A}=    Set Variable    ${549}
    ${valHex}=    Get value in hex as uint16 point    ${val_A}
    change value in simulator    ${101}    A    fixed    ${0}    ${valHex}
    ${sfHex}=    Get value in hex as uint16 point    ${65534}
    change value in simulator    ${101}    A_SF    fixed    ${0}    ${sfHex}
    ${sF}=    Convert Sunspec Scaling Factor To Multiplier    ${sfHex}
    ${expectedVal}=    Evaluate    ${val_A} * ${sF}
    Sleep   1
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${sub_topic}/sunssf-test  qos=${0}  timeout=${0}    limit=${1}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    ${sub_topic}/sunssf-test
    verify value    ${recvdMsg}[0]    ${expectedVal}    value 
    ${sfHex}=    Get value in hex as uint16 point    ${65533}       
    change value in simulator    ${101}    A_SF    fixed    ${0}    ${sfHex}
    ${sF}=    Convert Sunspec Scaling Factor To Multiplier    ${sfHex}
    ${expectedVal}=    Evaluate    ${val_A} * ${sF}
    Sleep   15   # Wait for poll period for A_SF
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${sub_topic}/sunssf-test  qos=${0}  timeout=${0}    limit=${1}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    ${sub_topic}/sunssf-test
    verify value    ${recvdMsg}[0]    ${expectedVal}    value

Sunspec Scaling Factor Change Detection - Read Multiple Points
    [Documentation]   
    [Tags]    protocol_sunspecmx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set broker ip and sunspec ip in configuration file    ${config_scale_sunssf_dynamic}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port listening    sgl.hex    port=20000
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    ${sub_topic}/sunssf-test
    ...    AND    Run Keyword And Ignore Error          MQTTLibrary.disconnect
    ...    AND    fetch log and check Leak
    ...    AND    fetch address sanitizer logs
    ${val_A}=    Set Variable    ${549}
    ${valHex}=    Get value in hex as uint16 point    ${val_A}
    change value in simulator    ${101}    A    fixed    ${0}    ${valHex}
    ${val_A}=    Set Variable    ${649}
    ${valHex}=    Get value in hex as uint16 point    ${val_AphA}
    change value in simulator    ${101}    AphA    fixed    ${0}    ${valHex}
    ${val_A}=    Set Variable    ${749}
    ${valHex}=    Get value in hex as uint16 point    ${val_AphB}
    change value in simulator    ${101}    AphB    fixed    ${0}    ${valHex}
    ${val_A}=    Set Variable    ${849}
    ${valHex}=    Get value in hex as uint16 point    ${val_AphC}
    change value in simulator    ${101}    AphC    fixed    ${0}    ${valHex}   
    # Change sunssf
    ${sfHex}=    Get value in hex as uint16 point    ${65534}
    change value in simulator    ${101}    A_SF    fixed    ${0}    ${sfHex}
    ${sF}=    Convert Sunspec Scaling Factor To Multiplier    ${sfHex}
    ${expectedVal}=    Evaluate    ${val_A} * ${sF}
    Sleep   1
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${sub_topic}/sunssf-test  qos=${0}  timeout=${0}    limit=${1}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    ${sub_topic}/sunssf-test
    verify value    ${recvdMsg}[0]    ${expectedVal}    value 
    # Change sunssf
    ${sfHex}=    Get value in hex as uint16 point    ${65533}       
    change value in simulator    ${101}    A_SF    fixed    ${0}    ${sfHex}
    ${sF}=    Convert Sunspec Scaling Factor To Multiplier    ${sfHex}
    ${expectedVal}=    Evaluate    ${val_A} * ${sF}
    # Check if sunssf change effective in applicable points    
    Sleep   15   # Wait for poll period for A_SF
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${sub_topic}/sunssf-test  qos=${0}  timeout=${0}    limit=${1}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    MQTTLibrary.Unsubscribe    ${sub_topic}/sunssf-test
    verify value    ${recvdMsg}[0]    ${expectedVal}    value   

Sunspec Modbus Master-DNP3slave-Command Timeout
    [Tags]        protocol_sunspecmx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DEV_IP}    ${20000}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol    3333    ${EXT_DEV_IP}    1502    docker 
    ...    AND    Set sunspec ip in configuration file    ${config_sunspec_dnp3_commandTimeout}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
 
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop DNP3M simulator
    ...    AND    stop port forwarder
    ...    AND    stop sunspec simulator
    ...    AND    fetch address sanitizer logs
    ...    AND    Close all connections
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    post teardown actions
 
    DNP3M connect
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${12}
    
    verify command is being written to point    ${1}    DA    fixed    ${0}    ${12} 
    Wait Until Keyword Succeeds    10x    1s    Check DNP3 Command Status    ${1}    SUCCESS
 
    pause portForwarder
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${65}
    Wait Until Keyword Succeeds    20x    1s    Check DNP3 Command Status    ${1}    TIMEOUT

    resume portForwarder
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${89}
    verify command is being written to point    ${1}    DA    fixed    ${0}    ${89}
    Wait Until Keyword Succeeds    20x    1s    Check DNP3 Command Status    ${1}    SUCCESS

Sunspec Modbus Master-DNP3slave-Command Failure
    [Tags]        protocol_sunspecmx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    start DNP3M simulator 
    ...    AND    configure DNP3M    ${DEV_IP}    ${20000}      
    ...    AND    Set sunspec ip in configuration file    ${config_sunspec_dnp3_commandFailure}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak

    ...    AND    stop DNP3M simulator
    ...    AND    stop sunspec simulator
    ...    AND    fetch address sanitizer logs
    ...    AND    Close all connections
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    post teardown actions
 
    DNP3M connect
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${12}
    
    verify command is being written to point    ${1}    DA    fixed    ${0}    ${12} 
    Wait Until Keyword Succeeds    10x    1s    Check DNP3 Command Status    ${1}    SUCCESS
 
    stop sunspec simulator
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${65}
    Wait Until Keyword Succeeds    20x    1s    Check DNP3 Command Status    ${1}    NOT_SUPPORTED
    
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Wait Until Keyword Succeeds    20x    1s    Check for port established in netstat in testDevice    sgl.hex    1502
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${89}
    verify command is being written to point    ${1}    DA    fixed    ${0}    ${89} 
    Wait Until Keyword Succeeds    10x    1s    Check DNP3 Command Status    ${1}    SUCCESS