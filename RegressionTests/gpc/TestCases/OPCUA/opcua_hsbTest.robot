*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 MQTTLibrary
Library                 Collections

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Check whether Firmware is running    ${STANDBY_IP}    ${STANDBYUSERNAME}    ${STANDBYPASSWORD}     standby
...    AND        Pull and tag docker image from repo    ${OPCUA_simulator}
Suite Teardown    Run Keywords     stop OPCUA simulator
...    AND        Close all connections

*** Variables ***
${DEV_IP}               192.168.100.188
${PORT}                 5683
${USERNAME}             user
${PASSWORD}             kalki
${STANDBYUSERNAME}      ${USERNAME}
${STANDBYPASSWORD}      ${PASSWORD}
${mainip}               ${DEV_IP}
${STANDBY_IP}           192.168.100.32
${standbyip}            ${STANDBY_IP}
${mainaliasip}		    192.168.155.188
${standbyaliasip}       192.168.155.32
${DNPport}              ${20000}
${OPCUA_HSB_conf}       ${OPCUA_SCTConf_DIR}/opcua_HSB.xml
${numberOfPoints}       ${4}

*** Keywords ***
*** Test Cases ***

OpcuaClient-HSB-SwitchOnExternalTrigger
    [Tags]    protocol_opcuamx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Set HSB and OPCUA IP in configuration file    ${OPCUA_HSB_conf}     Standby     ${DEV_IP}    ${standbyip}
    ...    AND    Put config in Bundle and download config With IP     ${DEV_IP}     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration     ${DEV_IP}
    ...    AND    Set HSB and OPCUA IP in configuration file    ${OPCUA_HSB_conf}     Standby     ${DEV_IP}    ${standbyip}
    ...    AND    Put config in Bundle and download config With IP     ${standbyip}     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration     ${DEV_IP}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    topic=opcua/1
    ...    AND    MQTTLibrary.disconnect
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    StartStop GPC With IP   ${mainip}
    StartStop GPC With IP   ${standbyip}    
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=opcua/1  qos=${0}  timeout=${0}    limit=${numberOfPoints}
    Start_Traff_Monitor_on_Main_and_Standby    ${1}     ${2}
    Check whether process port established    sgl.hex    1883
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Length should be    ${recvdMsg}    ${numberOfPoints}
    Set Suite Variable    ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    Should Not Be Empty    ${recvdMsg}
    Force switch over
    ${stdout} =    Get Alias IP of main
    Should Contain    ${stdout}    ${standbyaliasip}
    ${stdout} =    Get Alias IP of standby
    Should Contain    ${stdout}    ${mainaliasip}
    ${value}=      Read communication parameters from OPCUA simulator     ${standbyip}
    Should Not Be Empty      ${value}


OpcuaClient-HSB-SwitchOnNodeFailure
    [Tags]    protocol_opcuamx    not_ready
    ${value}=      Read communication parameters from OPCUA simulator     ${standbyip}
    Run Keyword If      ${value}==${EMPTY}        ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    ...      AND      ${checkIP}=    ${DEV_IP}
    ...      ELSE     ${checkIP}=    ${standbyip}
    Should Not Be Empty      ${value}
    stop OPCUA simulator
    start OPCUA simulator
    ${stdout} =    Get Alias IP of main
    Should Contain    ${stdout}    ${standbyaliasip}
    ${stdout} =    Get Alias IP of standby
    Should Contain    ${stdout}    ${mainaliasip}
    ${value}=      Read communication parameters from OPCUA simulator     ${checkIP}
    Should Not Be Empty      ${value}     


#OpcuaClient-HSB-SwitchOnDeviceFailure

OpcuaClient-HSB-SwitchOnOtherChannelFailure
    [Tags]    protocol_opcuamx    not_ready
    ${value}=      Read communication parameters from OPCUA simulator     ${standbyip}
    Run Keyword If      ${value}==${EMPTY}        ${value}=      Read communication parameters from OPCUA simulator     ${DEV_IP}
    ...      AND      ${checkIP}=    ${DEV_IP}
    ...      ELSE     ${checkIP}=    ${standbyip}
    Should Not Be Empty      ${value}
    close mqtt broker
    start mqtt broker
    ${stdout} =    Get Alias IP of main
    Run Keyword If     ${checkIP}==${standbyip}      Should Contain    ${stdout}    ${mainaliasip}
    ...    ELSE       Should Contain    ${stdout}    ${standbyaliasip}
    ${stdout} =    Get Alias IP of standby
    Run Keyword If     ${checkIP}==${standbyip}    Should Contain    ${stdout}    ${standbyaliasip}
    ...     ELSE    Should Contain    ${stdout}    ${mainaliasip}
    ${value}=      Read communication parameters from OPCUA simulator     ${checkIP}
    Should Not Be Empty      ${value}
    





