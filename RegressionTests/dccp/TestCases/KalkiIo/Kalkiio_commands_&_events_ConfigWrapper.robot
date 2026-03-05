*** Settings ***
Resource            Resource.robot
Suite Setup         Run Keywords    Check whether Firmware is running
...    AND          Pull and tag docker image from repo    ${kiosim_image_name}
Suite Teardown      Run Keywords    Stop KIO Simulator
...    AND          Reset Rammbock
Library             JSONLibrary
Library             ../../../Libs/CborHandler.py
Library             ${LibsDir}/socks_client.py
Library             Process

Test Timeout        300 seconds

*** Variables ***
${self_chno}             4001
${sim_port}              6666
${sim_port_internal}     6655
${dest_ip_Address}       0x7f000001
${ip_address_string}     127.0.0.1
${dest_port}             11002    # 0x2AFA    GPC Push Port, Commands from kioe come through here
${dest_port_internal}    11100    # 0x2B5C    Info Service Port

***Keywords***
Command Channel
    u8    info_hdr      
    u8    version       0x01
    u8    data_type     
    u32   trans_id
    u16   len
    chars   *    data

Delete the confBundleInfo
# Periodic push don't start as long as this file is there.
    Open Connection and Login    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    Execute command in SyncConnect    rm -f /home/kioe/SYNCConnect/lite/confBundleInfo.db
    Execute command in SyncConnect    rm -f /home/root/SYNCConnect/lite/confBundleInfo.db


*** Test Cases ***
KIO Master Event Outbound ConfigWrapper
    [Documentation]    = AT-DCCP-KIOMASTER_EVENT_OUTBOUND =
    [Tags]    settings_all    settings_dccp_kalkiio    
    [Setup]     Run Keywords    Download and Apply Configuration    CommandChannelEnable.tar.gz
    ...    AND      Restart Simulator
    ${ack_header}=    Send Event To Device From Simulator   ${EXT_DEV_IP}   #Simulator IP
    Log    ${ack_header} 
    Should be Equal    ${153}    ${ack_header}     #(0x99)  ACK frame header
    [Teardown]    Stop kio simulator

KIO Slave Command Outbound ConfigWrapper
    [Documentation]    = AT-DCCP-KIOSLAVE_COMMAND_OUTBOUND =
    [Tags]    settings_all    settings_dccp_kalkiio    
    [Setup]     Run Keywords    Download and Apply Configuration    Command_Outbound.tar.gz
    ...    AND  Define KIO protocol
    ...    AND  Start Client     InternalResponder
    ...    AND  Start Client     GPCDataResponder
    ...    AND  Stop SyncConnect   
    ...    AND  Delete the confBundleInfo
    ...    AND  Restart Simulator  
    ...    AND  Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND  Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${cmd_rsp}    ${cmd_rsp_hdr}=    Send Command To Device From Simulator   ${EXT_DEV_IP}     #Simulator IP
    Should not be Equal    ${cmd_rsp}    ${0}
    Should not be Equal    ${cmd_rsp_hdr}    ${0}
    ${cmd_rsp}=    Convert String To JSON    ${cmd_rsp}
    Dictionary Should Contain Key    ${cmd_rsp}    pointId
    Dictionary Should Contain Key    ${cmd_rsp}    commandType
    Dictionary Should Contain Key    ${cmd_rsp}    status
    Log    ${cmd_rsp_hdr}
    Should be Equal    ${158}    ${cmd_rsp_hdr}        #0x9E (158) COMMAND RESPONSE HEADER
    [Teardown]    Run Keywords    Stop kio simulator
    ...    AND    Reset Rammbock

KIO Master Command Inbound ConfigWrapper
    [Documentation]    = AT-DCCP-KIOMASTER_COMMAND_INBOUND =
    [Tags]    settings_all    settings_dccp_kalkiio     
    [Setup]     Run Keywords    Download and Apply Configuration    CommandChannelEnable.tar.gz
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]      Run Keywords    Stop kio simulator
    ...    AND      Close all connections
    ...    AND      Reset Rammbock 

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    Run Keyword if    "${sender_chno}" == "${EMPTY}"   
    ...    Run Keywords    Log to Console   Channel not opened
    ...    AND    Fail
    ${handle}=    Start process    python3    ${LibsDir}/SCADA.py     ${DEV_IP}
    FOR    ${index}    IN RANGE    20
        ${msg}=    Receive channel data    ${sender_chno}    Command Channel
        Exit for loop If    ${msg.info_hdr}==0x9D
    END
    IF    ${msg.info_hdr}!=0x9D 
          Fail    Command Frame not received from device
    END
    Log   ${msg.data.chars}
    Terminate Process    ${handle} 