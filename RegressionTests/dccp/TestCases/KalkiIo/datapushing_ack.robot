*** Settings ***
Resource            Resource.robot
Suite Setup         Run Keywords     Check whether Firmware is running
...    AND          Define KIO protocol
...    AND          Setup KalkiIo Tests
...    AND          Start Client     InternalResponder
...    AND          Start Client     GPCDataResponder
Suite Teardown      Reset Rammbock
Library             JSONLibrary

Test Timeout        300 seconds

*** Variables ***
${self_chno}             4001
${sim_port}              6666
${sim_port_internal}     6655
${dest_ip_Address}       0x7f000001
${ip_address_string}     127.0.0.1
${dest_port}             11002    # 0x2AFA
${dest_port_internal}    11100    # 0x2BFC
${ConfigWrapper}         ${KIOConfigPath}/ConfigWrapper
${PeriodicPushConfig}    ${KIOConfigPath}/SCT/PeriodicPush.xml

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
    ${rc}=    Execute Command    rm -f /home/kioe/SYNCConnect/lite/confBundleInfo.db     sudo=${true}      sudo_password=${PASSWORD}     return_rc=True
    Should Be Equal    ${rc}[1]    ${0}

*** Test Cases ***
DataLogging-RetrievalThroughKalkiIO-WithOutDataAck
    [Documentation]    = GPC-PERIODIC-PUSH
    [Tags]      settings_all    settings_dccp_kalkiio      not_ready
    [Setup]     Run Keywords    DCCP-DB-DELETE 
    ...    AND      Put config in Bundle and download configuration    ${PeriodicPushConfig}    ${ConfigWrapper}
    ...    AND      Apply configuration
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]      Run Keywords    fetch logs also check Leak    ${1}    ${252}
    ...    AND      Close all connections   

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    FOR    ${index}    IN RANGE    ${10}
        FOR    ${range}    IN RANGE    ${25}
            ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x95
            Log    ${msg.info_hdr.hex}
            ${data}=    Process Data    ${msg}
            Run Keyword If    ${msg.info_hdr}==0x95    Log    Periodic Protocol Data: ${data}
        END
    END
    FAIL