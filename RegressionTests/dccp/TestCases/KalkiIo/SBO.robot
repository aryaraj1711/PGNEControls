*** Settings ***
Resource            Resource.robot
Resource            ${CURDIR}../../../../gpc/GlobalResources/DNP3_S_SimulatorResource.robot
Resource            ${CURDIR}../../Application_Functions/Resource.robot
Library             JSONLibrary
Library             ../../../Libs/CborHandler.py
Library             ${LibsDir}/socks_client.py
Library             Process
Library             ../../../Libs/Custom_Requests.py

Suite Setup         Run Keywords    Check whether Firmware is running
...    AND          Pull and tag docker image from repo    ${kiosim_image_name}
...    AND          Pull and tag docker image from repo    ${DNP3_SimImageName}
Suite Teardown      Run Keywords    Stop KIO Simulator
...    AND          stop responder
...    AND          Reset Rammbock

Test Timeout        300 seconds

*** Variables ***
${self_chno}             4001
${sim_port}              6666
${sim_port_internal}     6655
${dest_ip_Address}       0x7f000001
${ip_address_string}     127.0.0.1
${dest_port}             11002    # 0x2AFA    GPC Push Port, Commands from kioe come through here
${dest_port_internal}    11100    # 0x2B5C    Info Service Port
${Analog_o}              Analog Output Status

${config_command}                          ${CURDIR}/../../Files/XML_files/command_kio.xml
${config_command_select}                   ${CURDIR}/../../Files/XML_files/command_select_kio.xml
${config_command_select_timeout}           ${CURDIR}/../../Files/XML_files/command_select_timeout_kio.xml

***Keywords***
Delete the confBundleInfo
    Open Connection and Login    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    Execute command in SyncConnect    rm -f /home/kioe/SYNCConnect/lite/confBundleInfo.db
    Execute command in SyncConnect    rm -f /home/root/SYNCConnect/lite/confBundleInfo.db

check kiostatus
    ${response}=    Post To Url   http://${EXT_DEV_IP}:5555    /kiostatus   
    Should Be Equal As Numbers    ${response}    ${1} 

*** Test Cases ***  
KIO-Command-Direct-Operate
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio
    [Setup]     Run Keywords    Set dnp3 ip in configuration file    ${config_command}    Node_1
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        dnp3command.tar
    ...    AND      Apply configuration
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Dccp-DbDelete  
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    ...    AND      start DNP3 simulator
    ...    AND      sleep    4s
    ...    AND      configure DNP3 simulator    ${Analog_o}    ${1}
    [Teardown]      Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND      Stop_Traff_Monitor
    ...    AND      Reset Rammbock
    ...    AND      Close all connections      
    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${cmd_rsp}    ${cmd_rsp_hdr}=    Send Command To Device From Simulator   ${EXT_DEV_IP}
    ${data}=    Convert string to json    ${cmd_rsp}
    ${data}=    Get value from json    ${data}    $.status
    sleep    5s
    ${resp}=    read value from DNP3 simulator    Analog_output_status    0
    ${event_data1}=    Convert string to json    ${resp.content}
    ${event_data1}=    Get value from json    ${event_data1}    $.Point_Details
    ${event_data1}=    Get value from json    ${event_data1}[0][0]    $.Value    
    ${event_data1}=    Set variable    ${event_data1}[0] 
    Should Be Equal As Numbers    ${event_data1}    ${16}

KIO-Command-Select-operate
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio 
    [Setup]     Run Keywords    Set dnp3 ip in configuration file    ${config_command_select}    Node_1
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        dnp3command.tar
    ...    AND      Apply configuration
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Dccp-DbDelete  
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    ...    AND      start DNP3 simulator
    ...    AND      sleep    4s
    ...    AND      configure DNP3 simulator    ${Analog_o}    ${1}
    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock
    ...    AND    Close all connections 
    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${cmd_rsp}    ${cmd_rsp_hdr}=    Send select To Device From Simulator   ${EXT_DEV_IP}
    ${resp}=    read value from DNP3 simulator    Analog_output_status    0
    ${event_data1}=    Convert string to json    ${resp.content}
    ${event_data1}=    Get value from json    ${event_data1}    $.Point_Details
    ${event_data1}=    Get value from json    ${event_data1}[0][0]    $.Value    
    ${event_data1}=    Set variable    ${event_data1}[0] 
    Should Be Equal As Numbers    ${event_data1}    ${89}

KIO-Command-SelectTimeout-10s
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio      not_ready  
    [Setup]     Run Keywords    Set dnp3 ip in configuration file    ${config_command_select_timeout}    Node_1
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        dnp3command.tar
    ...    AND      Apply configuration
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Dccp-DbDelete  
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    ...    AND      start DNP3 simulator
    ...    AND      sleep    4s
    ...    AND      configure DNP3 simulator    ${Analog_o}    ${1}
    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock
    ...    AND    Close all connections 
    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    Send Select To Device From Simulator   ${EXT_DEV_IP}
    ${error}    Run Keyword And Expect Error    GeneralProxyError: Socket error: Connection closed unexpectedly    Send Select To Device From Simulator   ${EXT_DEV_IP}
    Run Keyword If    "${error}" != "None"    Log    Keyword failed as expected, continuing...
