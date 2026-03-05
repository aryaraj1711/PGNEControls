
*** Settings ***
Resource            Resource.robot
Suite Setup         Run Keywords    Check whether Firmware is running
...    AND          Pull and tag docker image from repo    ${kiosim_image_name}
...    AND          Define KIO protocol
...    AND          Start Client
Suite Teardown      Run Keywords    Stop KIO Simulator
...    AND          Reset Rammbock
Library             JSONLibrary
Library             ../../../Libs/CborHandler.py

Test Timeout        300 seconds

*** Variables ***
${self_chno}             4001
${sim_port}              6655
${dest_port}             11100     # 0x2B5C
${dest_ip_Address}       0x7f000001
${ip_address_string}     127.0.0.1

*** Keywords ***
Info Registration
    u8    info_hdr      0x9b
    u8    version       0x01
    u8    source
    u32   trans_id
    u16   data_length
    u8    data_hdr      0x05
    chars    *    data

Optional data
    u8    info_hdr      0x9c
    u8    version       0x01
    u16    op_data    0

Process data
    [Arguments]    ${msg}
    ${json_string}=     cbor2json    ${msg.data.bytes}
    [Return]    ${json_string}

Verify Version Info
    [Arguments]     ${json_string}
    ${json_obj}=    Convert string to json    ${json_string}
    ${version}=     Get Value From Json    ${json_obj}    $.VN
    ${ret_code}=    Get Value From Json    ${json_obj}    $.RC
    ${kern_ver}=    Get Value From Json    ${json_obj}    $.DT.KERNEL
    ${gpc_ver}=     Get Value From Json    ${json_obj}    $.DT.GPC
    ${dccp_ver}=    Get Value From Json    ${json_obj}    $.DT.DCCP
    ${secure}=      Get Value From Json    ${json_obj}    $.DT.SECURE

    Should Be Equal As Numbers    ${version}[0]     ${1}
    Should Be Equal As Numbers    ${ret_code}[0]    ${0}
    Should Be Equal As Strings    ${secure}[0]      ${IS_SECURE}

*** Test Cases ***
Open channel and get Version Info
    [Documentation]    = AT-DCCP-DCCPInfoService-1 =
    [Tags]    settings_all    settings_dccp_kalkiio
    [Setup]    Run Keywords     Download and Apply Configuration    ConfigWrapper_kioEnabled.tar.gz
    ...    AND   Stop SyncConnect
    ...    AND   Restart Simulator
    ...    AND   Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]   Close all connections    
    Connect to port    ${sim_port}
    Start SyncConnect
    ${sender_chno}=    Wait for channel open    address=${dest_ip_Address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Info Registration
    ${data}=    Process data    ${msg}
    Log    ${data}
    Verify Version Info    ${data}
    Close Channel    ${sender_chno}
