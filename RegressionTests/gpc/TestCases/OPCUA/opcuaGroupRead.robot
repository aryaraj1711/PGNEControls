*** Settings ***
Resource                 ../../GlobalResources/IEC104MasterSimulatorResource.robot
Resource                Resource.robot
Library                 MQTTLibrary
Library                 Collections
Library                 ../../../Libs/Custom_Requests.py

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Pull and tag docker image from repo    ${OPCUA_simulator}
...    AND        Pull and tag docker image from repo     ${IEC104_simulator}
Suite Teardown    Run Keywords     stop OPCUA simulator
...    AND        Remove 104 simulator file from external device
...    AND        Close all connections

*** Variables ***
${OPCUA_read_bust}                                                 ${OPCUA_SCTConf_DIR}/opcua_group_sinlgebrust.xml
${OPCUA_read_single}                                                 ${OPCUA_SCTConf_DIR}/opcua_read_single.xml
${OPCUA_read_split}                                                 ${OPCUA_SCTConf_DIR}/opcua_singlepoll_split.xml
${OPCUA_read_sever_disconnect}                                     ${OPCUA_SCTConf_DIR}/opcua_singlepoll_split_dis.xml
${OPCUA_read_sever_disconnect2}                                     ${OPCUA_SCTConf_DIR}/opcua_singlepoll_split_dis2.xml
${OPCUA_read_sever_disconnect3}                                     ${OPCUA_SCTConf_DIR}/opcua_singlepoll_split_dis3.xml
${OPCUA_subs_single}                                                 ${OPCUA_SCTConf_DIR}/opcua_subs_single.xml
${OPCUA_subs_single_url}                                                 ${OPCUA_SCTConf_DIR}/opcua_subs_single_url.xml
${OPCUA_subs_burst}                                                 ${OPCUA_SCTConf_DIR}/opcua_subs_burst.xml
${OPCUA_subs_burst_50}                                                 ${OPCUA_SCTConf_DIR}/opcua_subs_burst_50.xml
${OPCUA_subs_burst_split}                                                 ${OPCUA_SCTConf_DIR}/opcua_subs_burst_50_split.xml
${OPCUA_subs_multi}                                                 ${OPCUA_SCTConf_DIR}/opcua_subs_multi.xml
${OPCUA_subreadwrite}                                                              ${OPCUA_SCTConf_DIR}/opcua_combined.xml
${OPCUA_multi_poll}                                                 ${OPCUA_SCTConf_DIR}/opcua_group_multitime.xml


${restport}                             ${10000}
${autoreconnect}                        ${1}
${NConnections}                         ${1}
${alias_subnet_range}                   ${10}

*** Keywords ***

check json value
    [Arguments]    ${rmsg}    ${from}    ${cnt}
    FOR    ${i}    IN RANGE    ${from}    ${cnt}
        ${msg}=    Set variable    ${rmsg}[${i}]
        ${msg}=    Convert string to json    ${msg}
        ${value1}=    Get value from json    ${msg}    $.v${${i}+1}
        Log    ${value1}
        ${value1}=    Set variable    ${value1}[0]
        Should Be Equal As Numbers    ${value1}    ${i}
    END

check json value initial diff
    [Arguments]    ${rmsg}    ${cnt}
    FOR    ${i}    IN RANGE    ${cnt}
        ${msg}=    Set variable    ${rmsg}[${i}]
        ${msg}=    Convert string to json    ${msg}
        ${value1}=    Get value from json    ${msg}    $.v${${i}+1}
        Log    ${value1}
        ${value1}=    Set variable    ${value1}[0]
        IF    ${i} == ${0}
            Should Be Equal As Numbers    ${value1}    ${10.1}
        ELSE
            Should Be Equal As Numbers    ${value1}    ${0}
        END
    END

check json value initial single
    [Arguments]    ${rmsg}    ${cnt}
    FOR    ${i}    IN RANGE    ${cnt}
        ${msg}=    Set variable    ${rmsg}[${i}]
        ${msg}=    Convert string to json    ${msg}
        ${value1}=    Get value from json    ${msg}    $.v1
        Log    ${value1}
        ${value1}=    Set variable    ${value1}[0]
        IF    ${i} == ${0}
            Should Be Equal As Numbers    ${value1}    ${10.1}
        ELSE
            Should Be Equal As Numbers    ${value1}    ${0}
        END
    END




check json value custm
    [Arguments]    ${rmsg}    ${from}   ${cnt}    ${strt}
    FOR    ${i}    IN RANGE    ${from}    ${cnt}
        ${msg}=    Set variable    ${rmsg}[${i}]
        ${msg}=    Convert string to json    ${msg}
        ${value1}=    Get value from json    ${msg}    $.v1
        Log    ${value1}
        ${value1}=    Set variable    ${value1}[0]
        Should Be Equal As Numbers    ${value1}    ${strt}
        ${strt}     Evaluate    ${strt}+${1}
    END


check json value const
    [Arguments]    ${rmsg}    ${from}   ${cnt}   
    FOR    ${i}    IN RANGE    ${from}    ${cnt}
        ${msg}=    Set variable    ${rmsg}[${i}]
        ${msg}=    Convert string to json    ${msg}
        ${value1}=    Get value from json    ${msg}    $.v1
        Log    ${value1}
        ${value1}=    Set variable    ${value1}[0]
        Should Be Equal As Numbers    ${value1}    ${10}
    END
change value in simulator
    [Arguments]    ${cnt}
    FOR    ${i}    IN RANGE    ${cnt} 
        Write value to OPCUA simulator    2    ${${6001}+${i}}    ${i}
    END
 
Set broker ip and OPCUA ip and 104 in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    EPURL    opc.tcp://${OPCUA_simulator_ip}:${OPCUA_simulator_server_port}${OPCUA_server_epurl}
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

setup N IEC104 masters
    ${tmp}=    Set Variable    ${restport}
    FOR    ${i}    IN RANGE    ${NConnections}
        ${tmp1}=    Evaluate    ${tmp} + ${i}
        setup IEC104 master simulator    ${tmp1}    ${autoreconnect}
    END

check json periodic 
    [Arguments]    ${rmsg}
    ${msg}=    Set variable    ${rmsg}[0]
    ${msg}=    Convert string to json    ${msg}
    ${value1}=    Get value from json    ${msg}    $.v1
    Should Be Equal As Numbers    ${value1}[0]    ${0}
    ${value1}=    Get value from json    ${msg}    $.v2
    Should Be Equal As Numbers    ${value1}[0]    ${1}
    ${value1}=    Get value from json    ${msg}    $.v3
    Should Be Equal As Numbers    ${value1}[0]    ${2}
    ${value1}=    Get value from json    ${msg}    $.v4
    Should Be Equal As Numbers    ${value1}[0]    ${3}
    ${value1}=    Get value from json    ${msg}    $.v5
    Should Be Equal As Numbers    ${value1}[0]    ${4}
     
*** Test Cases ***
SingleRead-SinglePollingGrp
    [Tags]    protocol_opcuamx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_single}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/single
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs

    Log to Console    Subscribing..
    
    # ${trial}=    MQTTLibrary.Subscribe    topic=opcua/single  qos=${0}  timeout=${0}    limit=${10}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    Check whether process port established    sgl.hex    4840
    # Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    should not be empty    ${trial}    
    # Log    ${trial}
    # MQTTLibrary.Unsubscribe    topic=opcua/single
    change value in simulator    ${5}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/single  qos=${0}  timeout=${0}    limit=${10}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s    Should not be Empty    ${recvdMsg}
    Log    ${recvdMsg}
    check json periodic    ${recvdMsg}  

GroupRead-SinglePollingCycle-BurstRequest
    [Tags]    protocol_opcuamx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_bust}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/brust
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    # ${trial}=    MQTTLibrary.Subscribe    topic=opcua/brust  qos=${0}  timeout=${0}    limit=${10}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    Check whether process port established    sgl.hex    4840
    # Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    should not be empty    ${trial}  
    # Log    ${trial}
    # MQTTLibrary.Unsubscribe    topic=opcua/brust
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/brust  qos=${0}  timeout=${0}    limit=${1}
    change value in simulator    ${5}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s   Should not be Empty    ${recvdMsg}
    Log    ${recvdMsg}
    # check json value initial single    ${recvdMsg}     ${5}
    # check json value custm    ${recvdMsg}     ${0}     ${5}    ${0}
    check json periodic    ${recvdMsg}     

GroupRead-SinglePollingCycle-SplittingRequests
    [Tags]    protocol_opcuamx             
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_split}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/singepoll
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
   
    # ${trial}=    MQTTLibrary.Subscribe    topic=opcua/singepoll  qos=${0}  timeout=${0}    limit=${10}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    Check whether process port established    sgl.hex    4840
    # Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should not be empty    ${trial}
    # Log    ${trial}
    # MQTTLibrary.Unsubscribe    topic=opcua/singepoll
    change value in simulator    ${5}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/singepoll  qos=${0}  timeout=${0}    limit=${1}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s    Should not be empty    ${recvdMsg}  
    Log    ${recvdMsg}
    # change value in simulator    ${5}
    # Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s    Length should be    ${recvdMsg}    ${10}
    # Log    ${recvdMsg}
    # check json value initial single    ${recvdMsg}     ${5}
    # check json value custm    ${recvdMsg}     ${0}     ${5}    ${0}
    check json periodic    ${recvdMsg} 
    
GroupRead-SinglePollingCycle-ServerDisconnect
    [Tags]    protocol_opcuamx           
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_sever_disconnect}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/singepolldis
    ...    AND    MQTTLibrary.disconnect
    ...    AND    start OPCUA simulator
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    
    # ${trial}=    MQTTLibrary.Subscribe    topic=opcua/singepolldis  qos=${0}  timeout=${0}    limit=${5}
    change value in simulator    ${5}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    # Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    should not be empty    ${trial} 
    # Log    ${trial}
    # MQTTLibrary.Unsubscribe    topic=opcua/singepolldis
    sleep    15s
    # ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/singepolldis  qos=${0}  timeout=${0}    limit=${5}
    # change value in simulator    ${5}
    # Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s   should not be empty    ${recvdMsg}    
    # Log    ${recvdMsg}
    # check json value custm    ${recvdMsg}     ${0}     ${5}    ${0}
    # MQTTLibrary.Unsubscribe    topic=opcua/singepolldis
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/singepolldis  qos=${0}  timeout=${0}    limit=${5}
    stop OPCUA simulator
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s    Length should be    ${recvdMsg}    ${5}
    Log    ${recvdMsg}
    FOR    ${i}    IN RANGE    ${5}
        ${Msg}=    Set variable    ${recvdMsg}[${i}]
        ${Msg}=    Convert string to json    ${Msg}
        ${value1}=    Get value from json    ${Msg}    $.v1
        ${value1}=    Set variable    ${value1}[0]
        Should Be Equal As Numbers    ${value1}    ${i}
        ${value1}=    Get value from json    ${Msg}    $.qau
        ${value1}=    Set variable    ${value1}[0]
        Should Be Equal As Numbers    ${value1}    ${8320}
    END
  
GroupRead-SinglePollingCycle-ServerReconnect
    [Tags]    protocol_opcuamx               
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_read_sever_disconnect2}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/singepolldis2
    ...    AND    MQTTLibrary.disconnect
    ...    AND    start OPCUA simulator
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    
    
    change value in simulator    ${5}
    # ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/singepolldis2  qos=${0}  timeout=${0}    limit=${5}
    Apply configuration
    Check whether process port established    sgl.hex    1883
    Start_Traff_Monitor    ${1}    ${2}
    # Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s   Length should be    ${recvdMsg}    ${5}
    # Log    ${recvdMsg}

    # # check json value initial single    ${recvdMsg}     ${5}
    # check json value custm    ${recvdMsg}     ${0}     ${5}    ${0}
    # MQTTLibrary.Unsubscribe    topic=opcua/singepolldis2
    sleep   15s
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/singepolldis2  qos=${0}  timeout=${0}    limit=${5}
    stop OPCUA simulator
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s   Length should be    ${recvdMsg}    ${5}
    Log    ${recvdMsg}
    FOR    ${i}    IN RANGE    ${5}
        ${Msg}=    Set variable    ${recvdMsg}[${i}]
        ${Msg}=    Convert string to json    ${Msg}
        ${value1}=    Get value from json    ${Msg}    $.v1
        ${value1}=    Set variable    ${value1}[0]
        Should Be Equal As Numbers    ${value1}    ${i}
        ${value1}=    Get value from json    ${Msg}    $.qau
        ${value1}=    Set variable    ${value1}[0]
        Should Be Equal As Numbers    ${value1}    ${8320}
    END
    MQTTLibrary.Unsubscribe    topic=opcua/singepolldis2
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/singepolldis2  qos=${0}  timeout=${0}    limit=${5}
    start OPCUA simulator
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s    Length should be    ${recvdMsg}    ${5}
    Log    ${recvdMsg}
    FOR    ${i}    IN RANGE    ${5}
        ${Msg}=    Set variable    ${recvdMsg}[${i}]
        ${Msg}=    Convert string to json    ${Msg}
        ${value1}=    Get value from json    ${Msg}    $.qau
        ${value1}=    Set variable    ${value1}[0]
        Should Be Equal As Numbers    ${value1}    ${0}
    END

GroupRead-SinglePollingCycle-ResponseTimeout
    [Tags]    protocol_opcuamx               
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start portForwarder without protocol    4841    ${EXT_DEV_IP}    4840
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip and custom port in configuration file    ${OPCUA_read_sever_disconnect3}    4841    
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/singepolldis3
    ...    AND    MQTTLibrary.disconnect
    ...    AND    start OPCUA simulator
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop port forwarder
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    
    change value in simulator    ${5}
    # ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/singepolldis3  qos=${0}  timeout=${0}    limit=${5}
    Apply configuration
    Check whether process port established    sgl.hex    1883
    Check whether process port established    sgl.hex    4841
    Start_Traff_Monitor    ${1}    ${2}
    # Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s   Length should be    ${recvdMsg}    ${5}
    # Log    ${recvdMsg}
    # check json value initial single    ${recvdMsg}     ${5}
    # check json value custm    ${recvdMsg}     ${0}     ${5}    ${0}
    # MQTTLibrary.Unsubscribe    topic=opcua/singepolldis3
    sleep    15s
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/singepolldis3  qos=${0}  timeout=${0}    limit=${5}
    ${response}=      Post To Url    http://${OPCUA_simulator_ip}:8082    /api/pauseresume?function=pause            
    Log to Console    Waiting for TCP Timeout.......
    Sleep    10s
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    100x    1s   Length should be    ${recvdMsg}    ${5}
    Log    ${recvdMsg}
    FOR    ${i}    IN RANGE    ${5}
        ${Msg}=    Set variable    ${recvdMsg}[${i}]
        ${Msg}=    Convert string to json    ${Msg}
        ${value1}=    Get value from json    ${Msg}    $.qau
        ${value1}=    Set variable    ${value1}[0]
        Should Be Equal As Numbers    ${value1}    ${8320}
    END
    MQTTLibrary.Unsubscribe    topic=opcua/singepolldis3
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/singepolldis3  qos=${0}  timeout=${0}    limit=${5}
    ${response}=      Post To Url    http://${OPCUA_simulator_ip}:8082    /api/pauseresume?function=resume
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    100x    1s   Length should be    ${recvdMsg}    ${5}
    Log    ${recvdMsg}
    FOR    ${i}    IN RANGE    ${5}
        ${Msg}=    Set variable    ${recvdMsg}[${i}]
        ${Msg}=    Convert string to json    ${Msg}
        ${value1}=    Get value from json    ${Msg}    $.qau
        ${value1}=    Set variable    ${value1}[0]
        Should Be Equal As Numbers    ${value1}    ${0}
    END


SingleSubscription-Default-MaxMonitoredRequest
    [Tags]    protocol_opcuamx               
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_subs_single}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/subsingle
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    
    
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/subsingle  qos=${0}  timeout=${0}    limit=${10}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ${response}=      Post To Url    http://${OPCUA_simulator_ip}:8088    /blockWrite?ns=2&id-start=6001&id-end=6010&value=10
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s    Length should be    ${recvdMsg}    ${10}
    Log    ${recvdMsg}
    
    check json value initial single    ${recvdMsg}     ${5}
    check json value const    ${recvdMsg}     ${5}     ${10}    

GroupSubscription-Default-WithNameSPaceUrl1
    [Tags]    protocol_opcuamx               
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_subs_single_url}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/subsingleurl
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing..

    
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/subsingleurl  qos=${0}  timeout=${0}    limit=${10}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ${oldpid}=    Get process pid    sgl.hex
    Check whether process is running    sgl.hex
    ${response}=      Post To Url    http://${OPCUA_simulator_ip}:8088    /blockWrite?ns=2&id-start=6001&id-end=6010&value=10        
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s    Length should be    ${recvdMsg}    ${10}
    Log    ${recvdMsg}
    
    check json value initial single    ${recvdMsg}     ${5}
    check json value const    ${recvdMsg}     ${5}     ${10}    
    ${newpid}=    Get process pid    sgl.hex
    Should Be Equal    ${oldpid}    ${newpid}

GroupSubscription-Default-MaxMonitoredRequest-10
    [Tags]    protocol_opcuamx               
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_subs_burst}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/burst
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    
    
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/burst  qos=${0}  timeout=${0}    limit=${10}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ${response}=      Post To Url    http://${OPCUA_simulator_ip}:8088    /blockWrite?ns=2&id-start=6001&id-end=6010&value=10        
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s    Length should be    ${recvdMsg}    ${10}
    Log    ${recvdMsg}
    # check json value initial single    ${recvdMsg}     ${10}
    check json value const    ${recvdMsg}     ${0}     ${10}    

GroupSubscription-Default-MaxMonitoredRequest-50
    [Tags]    protocol_opcuamx               
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_subs_burst_50}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/burst50
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    
    
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/burst50  qos=${0}  timeout=${0}    limit=${50}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ${response}=      Post To Url     http://${OPCUA_simulator_ip}:8088    /blockWrite?ns=2&id-start=6001&id-end=6050&value=10       
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s    Length should be    ${recvdMsg}    ${50}
    Log    ${recvdMsg}
    # check json value initial single    ${recvdMsg}     ${50}
    check json value const    ${recvdMsg}    ${0}     ${50}    

###insted of 20000 we used 50 rows with max req 5
# GroupSubscription-Default-AfterExcelImport-20000Points
#     [Tags]    protocol_opcuamx               
#     [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
#     ...    AND    start OPCUA simulator
#     ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_subs_burst_split}
#     ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
#     ...    AND    MQTTLibrary.Connect    ${broker_address}
#     [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/opcua
 #   ...    AND    MQTTLibrary.disconnect
#     ...    AND    fetch opcua and gpc logs also check Leak
#...    AND    fetch address sanitizer logs
#     Log to Console    Subscribing...
    
#     Apply configuration
#     Start_Traff_Monitor    ${1}    ${2}
#     ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/opcua  qos=${0}  timeout=${0}    limit=${50}
#     Check whether process port established    sgl.hex    1883
#     create session    session    http://${OPCUA_simulator_ip}:8088
#     ${response}=      POST on session    session    url=/blockWrite?ns=2&id-start=6001&id-end=6050&value=10    data=None
#     Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s    Should Not Be Empty    ${recvdMsg}
#     Log    ${recvdMsg}
#     check json value const    ${recvdMsg}     ${50}

GroupSubscription MultipleSubLIst
    [Tags]    protocol_opcuamx               
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_subs_multi}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/subsmulti
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    
    
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/subsmulti  qos=${0}  timeout=${0}    limit=${10}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    change value in simulator    ${10}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Length should be    ${recvdMsg}    ${10}
    Log    ${recvdMsg}
    
    # check json value initial single    ${recvdMsg}     ${10}
    check json value custm    ${recvdMsg}     ${0}    ${10}    ${0}
   
Subscription-CurrentValue-Write
    [Tags]    protocol_opcuamx               
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start OPCUA simulator
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_subreadwrite}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/opcua
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop all IEC104 master simulators
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/opcua  qos=${0}  timeout=${0}    limit=${5}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    Send Set measured normalized value command    ${restport}    ${10}    ${1}
    Check whether process port established    sgl.hex    1883
    change value in simulator    ${2}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}
    ${value1}=    Get value from json    ${recvdMsg}    $.v1
    ${value2}=    Get value from json    ${recvdMsg}    $.v2
    Should Be Equal As Numbers     ${value1}[0]    ${0}
    Should Be Equal As Numbers     ${value2}[0]    ${1}    
    ${actualvalue}=    Read value from OPCUA simulator    2    6003
    Should Be Equal As Numbers    ${10}    ${actualvalue}   

MultipleGroupRead-MultiplePollingCycle
    [Tags]    protocol_opcuamx   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start OPCUA simulator
    ...    AND    Set broker ip and OPCUA ip in configuration file    ${OPCUA_multi_poll}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/multipoll
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    fetch address sanitizer logs
    Log to Console    Subscribing...
    
    
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/multipoll  qos=${0}  timeout=${0}    limit=${5}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    change value in simulator    ${6}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    25x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}
    ${v1}=    Get value from json    ${recvdMsg}    $.v1
    ${v2}=    Get value from json    ${recvdMsg}    $.v2
    ${v3}=    Get value from json    ${recvdMsg}    $.v3
    ${v4}=    Get value from json    ${recvdMsg}    $.v4
    Should Be Equal As Numbers    ${0}    ${v1}[0] 
    Should Be Equal As Numbers    ${1}    ${v2}[0] 
    Should Be Equal As Numbers    ${2}    ${v3}[0]  
    Should Be Equal As Numbers    ${3}    ${v4}[0]  
