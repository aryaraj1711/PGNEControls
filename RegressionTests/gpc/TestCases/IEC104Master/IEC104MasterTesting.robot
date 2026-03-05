*** Settings ***
Library                 Collections
Library                 DateTime
Library                 String
Library                 ../../../Libs/Custom_Requests.py
Library                 MQTTLibrary
Library                 String
Library                 Collections
Library 	            JSONLibrary

Resource                ../../GlobalResources/Resource.robot
Resource                ../MQTT/Resource.robot
Resource                Resource.robot

Library             XML    use_lxml=True
Suite Setup         Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND          Check whether Firmware is running
...    AND          Check and Install Mosquitto
...    AND          Setup And Run Mosquitto
...    AND          Pull and tag docker image from repo    104slavesimulator:latest
...    AND          MQTTLibrary.Connect    ${broker_address}
Suite Teardown      Run Keywords    MQTTLibrary.disconnect
...    AND          Close all connections

*** Variables ***
${conf_read_measured_float}      ${IEC104MFilesDir}/iec104master_measured_input_shortfloat.xml
${conf_read_measured_scaled}      ${IEC104MFilesDir}/iec104master_measured_input_scaled.xml

${broker_address}                   ${EXT_DEV_IP}
${104_simulator_listen_port}        ${2404}
${st_address}                       ${1}
${Short_FLoatPtStrt_Addr}           ${1}
${Short_FLoatPt_No_OfPoints}        ${3}

*** Test cases ***
IEC104Master-Read-MeasuredInputFloat
    [Documentation]    = AT-GPC-IEC104-1 =
    [Tags]         protocol_iec104mx
    [setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     start IEC104S simulator
    ...    AND     configure IEC104S simulator       ${104_simulator_listen_port}
    ...    AND     Add station and Run 104 Slave     ${st_address}         {"Analog Input Measured Short Floating":[${Short_FLoatPtStrt_Addr},${Short_FLoatPt_No_OfPoints}]}
    ...    AND     Set broker ip and 104 slave destination ip in configuration file     ${conf_read_measured_float}
    ...    AND     make bundle and download configuration        ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     MQTTLibrary.Connect    ${broker_address}
    ...    AND     Enable Mosquitto Broker Logging
    ...    AND     Start_Traff_Monitor    ${1}    ${2}
    [Teardown]     Run Keywords      Close all connections
    ...    AND     Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND     Stop_Traff_Monitor
    ...    AND     Check for Memory Leak
    ...    AND     MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND     MQTTLibrary.disconnect
    ...    AND     stop IEC104S simulator

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2     qos=${0}  timeout=${0}    limit=${1}
    Log to Console    Subscribing...
    ${write_Data_slave}=    Set Variable      ${23.4}
    ${fetch_ioadress}=    Set Variable      ${2}
    write value to IEC104S simulator     ${st_address}     ${fetch_ioadress}     ${write_Data_slave}    
    Wait Until Keyword Succeeds    5x    2s    Should Not Be Empty     ${recvdMsg}
    ${read_value}=      Get tag value from default template msg     ${recvdMsg}         0      Value 
    Should Be Equal     ${write_Data_slave}         ${read_value}

IEC104Master-Read-MeasuredInputScaled
    [Documentation]    = AT-GPC-IEC104-1 =
    [Tags]        protocol_iec104mx        
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start IEC104S simulator
    ...    AND    configure IEC104S simulator       ${104_simulator_listen_port}
    ...    AND    Add station and Run 104 Slave     ${st_address}         {"Analog Input Measured Scaled":[${Short_FLoatPtStrt_Addr},${Short_FLoatPt_No_OfPoints}]}
    ...    AND    Set broker ip and 104 slave destination ip in configuration file     ${conf_read_measured_scaled}
    ...    AND    make bundle and download configuration        ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords      Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Check for Memory Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop IEC104S simulator
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2     qos=${0}  timeout=${0}    limit=${1}
    Log to Console    Subscribing...
    ${write_Data_slave}=    Set Variable      ${223}
    ${fetch_ioadress}=    Set Variable      ${2}
    write value to IEC104S simulator     ${st_address}     ${fetch_ioadress}     ${write_Data_slave}    
    Wait Until Keyword Succeeds    5x    2s    Should Not Be Empty     ${recvdMsg}
    ${read_value}=      Get tag value from default template msg     ${recvdMsg}         0      Value 
    Should Be Equal     ${write_Data_slave}         ${read_value}
