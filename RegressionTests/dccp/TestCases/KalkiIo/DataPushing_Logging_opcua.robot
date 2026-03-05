
*** Settings ***
Library 	          JSONLibrary
Library               String
Resource              Resource.robot
Library               MQTTLibrary
Library               Collections
Resource              ${CURDIR}../../../../gpc/GlobalResources/IEC104MasterSimulatorResource.robot
Resource              ${CURDIR}../../../../gpc/GlobalResources/SunspecSimulatorResource.robot
Resource              ${CURDIR}../../../../gpc/GlobalResources/Resource.robot
Resource              ${CURDIR}../../../../gpc/TestCases/OPCUA/Resource.robot
Resource              ${CURDIR}../../Application_Functions/Resource.robot
Resource              Resource.robot
Suite Setup           Run Keywords    Install and License Syncconnect
...    AND            Check whether Firmware is running
...    AND            Setup KalkiIo Tests
Suite Teardown        Close all connections

Library               JSONLibrary
Library               ../../../Libs/CborHandler.py
Library               ../../../Libs/Custon_Requests.py

Test Timeout        300 seconds

*** Variables ***
${self_chno}             4001
${sim_port}              6666
${sim_port_internal}     6655
${dest_ip_Address}       0x7f000001
${ip_address_string}     127.0.0.1
${dest_port}             11002    # 0x2AFA
${dest_port_internal}    11100    # 0x2BFC
${config_input}          ${CURDIR}/../../Files/XML_files/Datalogging_Input_SingleGroup.xml
${config_capt_20s}       ${CURDIR}/../../Files/XML_files/Datalogging_Input_Cap20.xml
${OPCUA_timestamp}       ${CURDIR}/../../Files/XML_files/opcua_timestamp.xml
${sunspec_map}           ${iec104FilesDir}/dev_map_700Series.xml


*** Keywords ***
Periodic Push
    u8    info_hdr      
    u8    version       0x01
    u8    source
    u32   trans_id
    u16   data_length
    u8    data_hdr      0x7b
    chars    *    data

Process data
    [Arguments]    ${msg}
    ${pre_data}=    Set Variable    ${msg.data.chars}
    ${data}=    Set Variable    {${pre_data}
    [Return]    ${data}

Delete the confBundleInfo
    Open Connection and Login    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    Execute command in SyncConnect    rm -f /home/kioe/SYNCConnect/lite/confBundleInfo.db
    Execute command in SyncConnect    rm -f /home/root/SYNCConnect/lite/confBundleInfo.db

Decode value from processed data for time    
    [Arguments]    ${data}    ${pos}=0
    ${recvdMsg}=    Convert string to json    ${data}
    ${recvdMsg1}=    Get value from json    ${recvdMsg}    $.GENPOINTDATA
    ${recvdMsg2}=    Get value from json    ${recvdMsg1[0][${pos}]}    $.timeEpoch
    [Return]    ${recvdMsg2}[0]

*** Test Cases ***
OPCUA-GenpointTimefix
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready    
    [Setup]     Run Keywords       Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND      setup OPCUA simulator
    ...    AND      Set broker ip and OPCUA ip in configuration file    ${OPCUA_timestamp}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper    ConfigWrapperOpcUa.tar.gz
    ...    AND      Apply configuration
    ...    AND      Check and Install Mosquitto
    ...    AND      Setup And Run Mosquitto
    ...    AND      MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      start OPCUA simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]      Run Keywords    MQTTLibrary.disconnect
    ...    AND      Stop OPCUA simulator
    ...    AND      fetch opcua and gpc logs also check Leak
    ...    AND      Reset Rammbock
    ...    AND      Close all connections
    
    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=SyncConnect/Publisher2  qos=${0}  timeout=${0}    limit=${20}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    ${response}=    Post To Url    http://${OPCUA_simulator_ip}:8088    /blockWrite?ns=2&id-start=6001&id-end=6009&value=999        
    sleep    40s
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log to Console    ${recvdMsg}
    ${recvdMsgnew}=    Set variable    ${recvdMsg}[-1]
    ${recvdMsgnew}=    Convert string to json    ${recvdMsgnew} 
    ${mqtTtime}=    Get value from json    ${recvdMsgnew}    $.time
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    Log    ${msg.info_hdr.hex}
    ${data}=    Process Data    ${msg}
    Log    ${data}
    ${kiotime} =    Decode value from processed data for time       ${data}      ${0}
    Should Be Equal    ${mqtTtime}[0]    ${kiotime} 
    ${json1}=    Set Variable    {'PointId': 18, 'value': 999, 'flags': 0, 'timeEpoch': ${mqtTtime}[0], 'typeID': 2}
    ${recvdMsg}=    Convert string to json    ${data}
    ${recvdMsg1}=    Get value from json    ${recvdMsg}    $.GENPOINTDATA
    ${recvdMsg}=    Convert To String    ${recvdMsg1[0][0]}
    Should be equal as strings     ${recvdMsg}      ${json1}