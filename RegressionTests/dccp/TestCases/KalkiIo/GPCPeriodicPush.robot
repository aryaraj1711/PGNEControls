
*** Settings ***
Resource            Resource.robot
Suite Setup         Run Keywords    Check whether Firmware is running
...    AND          Pull and tag docker image from repo    ${kiosim_image_name}
...    AND          Define KIO protocol
...    AND          Start Client     InternalResponder
...    AND          Start Client     GPCDataResponder
Suite Teardown      Run Keywords    Stop KIO Simulator
...    AND          Reset Rammbock

Library             JSONLibrary
Library             ../../../Libs/CborHandler.py

Test Timeout        300 seconds

*** Variables ***
${self_chno}             4001
${sim_port}              6666
${sim_port_internal}     6655
${dest_ip_Address}       0x7f000001
${ip_address_string}     127.0.0.1
${dest_port}             11002    # 0x2AFA
${dest_port_internal}    11100    # 0x2BFC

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
    [Return]    ${msg.data.chars}

Delete the confBundleInfo
# Periodic push don't start as long as this file is there.
    Open Connection and Login    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    Execute command in SyncConnect    rm -f /home/kioe/SYNCConnect/lite/confBundleInfo.db
    Execute command in SyncConnect    rm -f /home/root/SYNCConnect/lite/confBundleInfo.db

Check Service Status
    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ${stdout}=    Execute Command    systemctl status dccp    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}    return_stdout=True    return_stderr=True
    Log    ${stdout}

*** Test Cases ***
DataPushing-BasicCommunication
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio
    [Setup]     Run Keywords   Download and Apply Configuration    GPCPeriodicPushKalkiIo.tar.gz
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]      Run Keywords    Close all connections
    ...    AND      Stop kio simulator 

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    FOR    ${index}    IN RANGE    100
        ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
        Log    ${msg.info_hdr.hex}
        ${data}=    Process Data    ${msg}
        Run Keyword If    ${msg.info_hdr}==0x95    Log    Periodic Protocol Data: ${data}
        ...    ELSE IF    ${msg.info_hdr}==0x96    Log    Periodic System Data: ${data}
        ...    ELSE IF    ${msg.info_hdr}==0x97    Log    Event Protocol Data: ${data}
        ...    ELSE IF    ${msg.info_hdr}==0x98    Log    Event System Data: ${data}
        ...    ELSE    Fail    Unknown Data: ${data}
    END
