
*** Settings ***
Library 	            JSONLibrary
Library                 String
Resource            Resource.robot
Resource          ${CURDIR}../../../../gpc/GlobalResources/IEC104MasterSimulatorResource.robot
Resource          ${CURDIR}../../../../gpc/GlobalResources/SunspecSimulatorResource.robot
Resource          ${CURDIR}../../../../gpc/GlobalResources/Resource.robot
Resource          ${CURDIR}../../Application_Functions/Resource.robot
Suite Setup         Run Keywords    Install and License Syncconnect
...    AND          Setup KalkiIo Tests
...    AND          Check whether Firmware is running
...    AND          setup sunspec modbus simulator    ${sunspec_map}
Suite Teardown      stop sunspec simulator
Library             JSONLibrary
Library             ../../../Libs/CborHandler.py

Test Timeout        300 seconds


*** Variables ***
${self_chno}                            4001
${sim_port}                             6666
${sim_port_internal}                    6655
${dest_ip_Address}                      0x7f000001
${ip_address_string}                    127.0.0.1
${dest_port}                            11002    # 0x2AFA
${dest_port_internal}                   11100    # 0x2BFC
${config_tags}                          ${CURDIR}/../../Files/XML_files/Datalogging_Input_Tags.xml
${config_input}                         ${CURDIR}/../../Files/XML_files/Datalogging_Input_SingleGroup.xml
${config_diag}                          ${CURDIR}/../../Files/XML_files/Datalogging_diagnostic_SingleGroup.xml
${config_capt_20s}                      ${CURDIR}/../../Files/XML_files/Datalogging_Input_Cap20.xml
${config_capt_int_130s}                 ${CURDIR}/../../Files/XML_files/Datalogging_Input_interval_Cap130s.xml
${config_capt_time_ali_20s}             ${CURDIR}/../../Files/XML_files/Datalogging_Input_timealigned_20s.xml
${config_capt_time_ali_20s_diag}        ${CURDIR}/../../Files/XML_files/Datalogging_dignostic_timealigned_20s.xml
${config_multiple}                      ${CURDIR}/../../Files/XML_files/Datalogging_Input_MultipleGroup.xml
${config_multiple_diag}                 ${CURDIR}/../../Files/XML_files/Datalogging_Diagnostic_MultipleGroup.xml
${config_persis}                        ${CURDIR}/../../Files/XML_files/Datalogging_Input_Persistent.xml
${config_persis_cache_zero}             ${CURDIR}/../../Files/XML_files/Datalogging_Input_Persistent_cache_zero.xml
${config_persis_diag}                   ${CURDIR}/../../Files/XML_files/Datalogging_Diag_Persistent.xml
${config_evnt_persis_diag}              ${CURDIR}/../../Files/XML_files/Datalogging_Evnt_Diag_Persistent.xml
${config_evnt_nonpersis_diag}           ${CURDIR}/../../Files/XML_files/Datalogging_Evnt_Diag_NonPersistent.xml 
${config_evnt_persis}                   ${CURDIR}/../../Files/XML_files/Datalogging_Evnt_Input_Persistent.xml
${config_evnt_nonpersis}                ${CURDIR}/../../Files/XML_files/Datalogging_Evnt_Input_NonPersistent.xml
${config_evnt_nonpersis_que}            ${CURDIR}/../../Files/XML_files/Datalogging_Evnt_NonPersistent_QueueSize.xml
${conf_conn}                            ${CURDIR}/../../Files/XML_files/Datalogging_Input_Connectivity.xml
${sunspec_map}                          ${iec104FilesDir}/dev_map_700Series.xml
${conn_less_queue}                      ${CURDIR}/../../Files/XML_files/Datalogging_conn_less_queue.xml
${config_PersQue}                       ${CURDIR}/../../Files/XML_files/Datalogging_Persistent_Queue.xml
${config_NonPersQue}                    ${CURDIR}/../../Files/XML_files/Datalogging_NonPersistent_Queue.xml
${config_PubTime}                       ${CURDIR}/../../Files/XML_files/Datalogging_PublishingTime.xml
${config_DiagPersQue}                   ${CURDIR}/../../Files/XML_files/Datalogging_Diag_Persistent_Queue.xml
${config_DiagNonPersQue}                ${CURDIR}/../../Files/XML_files/Datalogging_Diag_NonPersistent_Queue.xml
${config_DiagPubTime}                   ${CURDIR}/../../Files/XML_files/Datalogging_DiagPublishingTime.xml
@{my_list}
${conn_less_queue}                      ${CURDIR}/../../Files/XML_files/Datalogging_conn_less_queue.xml
${config_evt_prd_nonpersis}             ${CURDIR}/../../Files/XML_files/Datalogging_event_periodic_nonpersis.xml   
${config_evt_prd_persis}                ${CURDIR}/../../Files/XML_files/Datalogging_event_periodic_persis.xml
${config_persis_custom}                 ${CURDIR}/../../Files/XML_files/Datalogging_Diagnostic_Custom.xml
${config_persis_custom_invalid}         ${CURDIR}/../../Files/XML_files/Datalogging_Diagnostic_Custom_invalid.xml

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
    # [Return]    ${msg.data.chars}

Delete the confBundleInfo
# Periodic push don't start as long as this file is there.
    Open Connection and Login    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    Execute command in SyncConnect    rm -f /home/kioe/SYNCConnect/lite/confBundleInfo.db
    Execute command in SyncConnect    rm -f /home/root/SYNCConnect/lite/confBundleInfo.db

Decode value from processed data    
    [Arguments]    ${data}    ${pos}=0   
    ${recvdMsg}=    Convert string to json    ${data}
    ${recvdMsg1}=    Get value from json    ${recvdMsg}    $.GENPOINTDATA
    ${recvdMsg2}=    Get value from json    ${recvdMsg1[0][${pos}]}    $.value
    [Return]    ${recvdMsg2}[0]

Decode value from data for the point ID
    [Arguments]    ${data}      ${pt_id}    ${index}=0
    ${recvdMsg}=    Convert string to json    ${data}
    ${recvdMsg1}=    Get value from json    ${recvdMsg}    $.GENPOINTDATA
    ${cnt}=    Get length     ${recvdMsg1[0]}
    FOR    ${i}    IN RANGE     ${cnt}
        ${pt}=    Get value from json    ${recvdMsg1[${index}][${i}]}    $.PointId
        ${val}=    Get value from json    ${recvdMsg1[${index}][${i}]}    $.value
        IF     ${pt_id} == ${pt[0]}
            Append To List     ${my_list}       ${val[0]}  
        END    
    END
    [Return]        ${my_list}

Restart the KIOSimulator connection
    Reset Rammbock
    Define KIO protocol
    Start Client     InternalResponder
    Start Client     GPCDataResponder
    Start KIO Simulator     0
    Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder

*** Test Cases ***
DataLogging-RetrievalThroughKalkiIO-Input-DataPushing-SingleGroup-Analog
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready     
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_input}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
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
    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock
    ...    AND    Close all connections
    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    create value change in sunspec    ${222}    72
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    # Log    ${msg.info_hdr.hex}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${222}

DataLogging-RetrievalThroughKalkiIO-Diagnostic-DataPushing-SingleGroup
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready     
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_diag}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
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
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    Log    ${data}
    ${t_ram}=    Decode value from processed data    ${data}     ${1}
    ${st_name}=    Decode value from processed data    ${data}     ${2} 
    ${ch_diag}=    Decode value from processed data    ${data}     ${3} 
    Should be equal    ${st_name}      Station1
    Should be equal    ${ch_diag}      ${2}
    ${t_ram}=    Convert to String     ${t_ram}
    Should not be empty     ${t_ram}

DataLogging-RetrievalThroughKalkiIO-Input-DataPushing-SingleGroup-Binary
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready     
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_input}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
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
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    create value change in sunspec for 32 bit mem    ${3}    162
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    ${pt_value1}=    Decode value from processed data    ${data}     ${12} 
    ${pt_value2}=    Decode value from processed data    ${data}     ${13}
    Log     ${data}
    Should be equal    ${pt_value1}      ${2}
    Should be equal    ${pt_value2}      ${2}

DataLogging-RetrievalThroughKalkiIO-Input-PeriodicPush-Interval-CaptureInterval-20s
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready         
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_capt_20s}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock
    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    create value change in sunspec    ${222}    72
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    # Log    ${data}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${222}
    Sleep     22s
    ${dbfile}=      Transfer db from test device        ${PeriodicDb}     ${RamDbLoc}            
    ${cap_time}=    fetch capture time      ${dbfile}    ${pd_index_table}
    ${value_as_string}=    Convert To String    ${cap_time}
    Should be Equal    ${value_as_string}    0:00:20
    
DataLogging-RetrievalThroughKalkiIO-Diagnostic-PeriodicPush-Interval-CaptureInterval-20s
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready     
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_diag}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    Log    ${data}
    ${t_ram}=    Decode value from processed data    ${data}     ${1}
    ${st_name}=    Decode value from processed data    ${data}     ${2} 
    ${ch_diag}=    Decode value from processed data    ${data}     ${3} 
    Should be equal    ${st_name}      Station1
    Should be equal    ${ch_diag}      ${2}
    ${t_ram}=    Convert to String     ${t_ram}
    Should not be empty     ${t_ram}
    ${dbfile}=      Transfer db from test device        ${PeriodicDb}     ${RamDbLoc}            
    ${cap_time}=    fetch capture time      ${dbfile}    ${pd_index_table}
    ${value_as_string}=    Convert To String    ${cap_time}
    Should be Equal    ${value_as_string}    0:00:20

DataLogging-RetrievalThroughKalkiIO-Input-PeriodicPush-Interval-CaptureInterval-130s
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready             
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_capt_int_130s}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    create value change in sunspec    ${222}    72
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    # Log    ${data}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${222}
    Sleep     132s
    ${dbfile}=      Transfer db from test device        ${PeriodicDb}     ${RamDbLoc}         
    ${cap_time}=    fetch capture time      ${dbfile}    ${pd_index_table}
    ${value_as_string}=    Convert To String    ${cap_time}
    Should be Equal    ${value_as_string}    0:02:10

DataLogging-RetrievalThroughKalkiIO-Input-PeriodicPush-TimeAligned-CaptureFrequency-Minutely
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready           
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_capt_time_ali_20s}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Wait Until instant Second of a Minute       ${2}
    Start SyncConnect
    create value change in sunspec    ${222}    72
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${222}
    Log to console      Logging minutely capture data
    Sleep     85s
    ${dbfile}=      Transfer db from test device        ${PeriodicDb}    ${RamDbLoc}          
    ${cap_time}=    fetch capture time      ${dbfile}    ${pd_index_table}
    ${value_as_string}=    Convert To String    ${cap_time}
    Should be Equal    ${value_as_string}    0:01:00

DataLogging-RetrievalThroughKalkiIO-Diagnostic-PeriodicPush-TimeAligned-CaptureFrequency-Minutely
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready     
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_capt_time_ali_20s_diag}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Wait Until instant Second of a Minute       ${2}
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    Log    ${data}
    ${t_ram}=    Decode value from processed data    ${data}     ${1}
    ${st_name}=    Decode value from processed data    ${data}     ${2} 
    ${ch_diag}=    Decode value from processed data    ${data}     ${3} 
    Should be equal    ${st_name}      Station1
    Should be equal    ${ch_diag}      ${2}
    ${t_ram}=    Convert to String     ${t_ram}
    Should not be empty     ${t_ram}
    Log to console      Logging minutely capture data
    Sleep     85s
    ${dbfile}=      Transfer db from test device        ${PeriodicDb}     ${RamDbLoc}            
    ${cap_time}=    fetch capture time      ${dbfile}    ${pd_index_table}
    ${value_as_string}=    Convert To String    ${cap_time}
    Should be Equal    ${value_as_string}    0:01:00

DataLogging-RetrievalThroughKalkiIO-Input-PeriodicPush-PersistentStorage-Disable
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready     
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_capt_20s}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    create value change in sunspec    ${222}    72
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    # Log    ${data}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${222}
    Check ram db exist      ${PeriodicDb}

DataLogging-RetrievalThroughKalkiIO-Diagnostic-PeriodicPush-PersistentStorage-Disable
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready        
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_diag}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    Log    ${data}
    ${t_ram}=    Decode value from processed data    ${data}     ${1}
    ${st_name}=    Decode value from processed data    ${data}     ${2} 
    ${ch_diag}=    Decode value from processed data    ${data}     ${3} 
    Should be equal    ${st_name}      Station1
    Should be equal    ${ch_diag}      ${2}
    ${t_ram}=    Convert to String     ${t_ram}
    Should not be empty     ${t_ram}
    Check ram db exist      ${PeriodicDb}

DataLogging-RetrievalThroughKalkiIO-Input-PeriodicPush-PersistentStorage-Enable
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready     
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_persis}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    create value change in sunspec    ${222}    72
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${222}
    Check rom db exist      ${PeriodicDb}

DataLogging-RetrievalThroughKalkiIO-Input-PeriodicPush-PersistentStorage-Enable-CacheEntryZero
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready     
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_persis_cache_zero}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    create value change in sunspec    ${222}    72
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${222}
    Check rom db exist      ${PeriodicDb}

DataLogging-RetrievalThroughKalkiIO-Diagnostic-PeriodicPush-PersistentStorage-Enable
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready          
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_persis_diag}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete 
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder 
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    Log    ${data}
    ${t_ram}=    Decode value from processed data    ${data}     ${1}
    ${st_name}=    Decode value from processed data    ${data}     ${2} 
    ${ch_diag}=    Decode value from processed data    ${data}     ${3} 
    Should be equal    ${st_name}      Station1
    Should be equal    ${ch_diag}      ${2}
    ${t_ram}=    Convert to String     ${t_ram}
    Should not be empty     ${t_ram}
    Check ram db exist      ${PeriodicDb}
    Check rom db exist      ${PeriodicDb}

DataLogging-RetrievalThroughKalkiIO-Input-PeriodicPush-PersistentStorage-DBCacheEntries
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready     
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_persis}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    create value change in sunspec    ${222}    72
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    Sleep    6s
    ${ram_dbfile}=      Transfer db from test device with specific name        ${PeriodicDb}     ${RamDbLoc}       ram_KioNode2.db         
    ${ra1}=    Check Whether Row exists     ${ram_dbfile}    ${1}    ${pd_index_table}
    Should be true    ${ra1}
    ${ram_dbfile}=      Transfer db from test device with specific name        ${PeriodicDb}     ${RamDbLoc}       ram_KioNode2.db         
    ${ra1}=    Check Whether Row exists     ${ram_dbfile}    ${2}    ${pd_index_table}
    Should be true    ${ra1}
    ${rom_dbfile}=      Transfer db from test device with specific name        ${PeriodicDb}     ${RomDbLoc}       rom_KioNode2.db         
    ${ro1}=    Check Whether Row exists     ${rom_dbfile}    ${1}    ${pd_index_table}
    Should be equal    ${ro1}       ${False}
    ${rom_dbfile}=      Transfer db from test device with specific name        ${PeriodicDb}     ${RomDbLoc}       rom_KioNode2.db         
    ${ro1}=    Check Whether Row exists     ${rom_dbfile}    ${1}    ${pd_index_table}
    Should be equal    ${ro1}       ${False}
    # END

    Sleep    5s
    ${ram_dbfile}=      Transfer db from test device with specific name        ${PeriodicDb}     ${RamDbLoc}       ram_KioNode2.db         
    ${ra1}=    Check Whether Row exists     ${ram_dbfile}    ${3}    ${pd_index_table}
    Should be equal    ${ra1}       ${False}
    ${rom_dbfile}=      Transfer db from test device with specific name        ${PeriodicDb}     ${RomDbLoc}       rom_KioNode2.db         
    ${ro1}=    Check Whether Row exists     ${rom_dbfile}    ${3}    ${pd_index_table}
    Should be True    ${ro1}     
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    Log    ${data}    
    ${pt_value}=    Decode value from processed data    ${data}     ${0}    ${3} 
    Should be equal    ${pt_value}      ${222}

DataLogging-RetrievalThroughKalkiIO-Diagnostic-PeriodicPush-PersistentStorage-DBCacheEntries
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready          
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_persis_diag}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock
    ...    AND    Close all connections

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}

    Sleep    10s
    ${ram_dbfile}=      Transfer db from test device with specific name        ${PeriodicDb}     ${RamDbLoc}       ram_KioNode2.db         
    ${ra1}=    Check Whether Row exists     ${ram_dbfile}    ${1}    ${pd_index_table}
    Should be true    ${ra1}
    ${rom_dbfile}=      Transfer db from test device with specific name        ${PeriodicDb}     ${RomDbLoc}       rom_KioNode2.db         
    ${ro1}=    Check Whether Row exists     ${rom_dbfile}    ${1}    ${pd_index_table}
    Should be equal    ${ro1}       ${False}
    # END
    Sleep    10s
    ${ram_dbfile}=      Transfer db from test device with specific name        ${PeriodicDb}     ${RamDbLoc}       ram_KioNode2.db         
    ${ra1}=    Check Whether Row exists     ${ram_dbfile}    ${2}    ${pd_index_table}
    Should be true    ${ra1}
    ${rom_dbfile}=      Transfer db from test device with specific name        ${PeriodicDb}     ${RomDbLoc}       rom_KioNode2.db         
    ${ro1}=    Check Whether Row exists     ${rom_dbfile}    ${1}    ${pd_index_table}
    Should be equal    ${ro1}       ${False}
    Sleep    10s
    ${ram_dbfile}=      Transfer db from test device with specific name        ${PeriodicDb}     ${RamDbLoc}       ram_KioNode2.db         
    ${ra1}=    Check Whether Row exists     ${ram_dbfile}    ${3}    ${pd_index_table}
    Should be equal    ${ra1}       ${False}
    ${rom_dbfile}=      Transfer db from test device with specific name        ${PeriodicDb}     ${RomDbLoc}       rom_KioNode2.db         
    ${ro1}=    Check Whether Row exists     ${rom_dbfile}    ${3}    ${pd_index_table}
    Should be True    ${ro1}     

    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    Log    ${data}
    ${t_ram}=    Decode value from processed data    ${data}     ${1}
    ${st_name}=    Decode value from processed data    ${data}     ${2} 
    ${ch_diag}=    Decode value from processed data    ${data}     ${3} 
    Should be equal    ${st_name}      Station1
    Should be equal    ${ch_diag}      ${2}
    ${t_ram}=    Convert to String     ${t_ram}
    Should not be empty     ${t_ram}

DataLogging-RetrievalThroughKalkiIO-Input-DataPushing-MultipleGroups
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready              
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_multiple}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder  
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    create value change in sunspec    ${111}    73
    create value change in sunspec    ${222}    72
    create value change in sunspec for 32 bit mem    ${3}    162
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    # FOR    ${index}    IN RANGE    2
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    # Log     ${data}
    ${pt_value1}=    Decode value from processed data    ${data}     ${0}
    ${pt_value2}=    Decode value from processed data    ${data}     ${2}
    ${pt_value3}=    Decode value from processed data    ${data}     ${3}
    Should be equal    ${pt_value1}      ${222}
    Should be equal    ${pt_value2}      ${2}
    Should be equal    ${pt_value3}      ${2}
    # END 
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    Log     ${data}
    ${pt_value}=    Decode value from processed data    ${data}     ${0}
    Should be equal    ${pt_value}      ${111}
    ${dbfile}=      Transfer db from test device        ${PeriodicDb}     ${RamDbLoc}         
    ${cap_time}=    fetch capture time      ${dbfile}    ${pd_index_table}
    ${value_as_string}=    Convert To String    ${cap_time}
    Should be Equal    ${value_as_string}    0:00:10
    ${dbfile}=      Transfer db from test device        Group2_Node3_Periodic.db     ${RamDbLoc}         
    ${cap_time}=    fetch capture time      ${dbfile}   Group2_Node3_periodic_index
    ${value_as_string}=    Convert To String    ${cap_time}
    Should be Equal    ${value_as_string}    0:00:05

DataLogging-RetrievalThroughKalkiIO-Diagnostic-DataPushing-MultipleGroups
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready          
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_multiple_diag}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete 
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder 
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    Log    ${data}
    ${t_ram}=    Decode value from processed data    ${data}     ${0}
    ${t_ram}=    Convert to String     ${t_ram}
    Should not be empty     ${t_ram}
    Sleep    5s
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    Log    ${data}
    ${st_name}=    Decode value from processed data    ${data}     ${0}
    ${ch_diag}=    Decode value from processed data    ${data}     ${1}
    Should be equal    ${st_name}      Station1
    Should be equal    ${ch_diag}      ${2} 
    ${dbfile}=      Transfer db from test device        ${PeriodicDb}     ${RamDbLoc}         
    ${cap_time}=    fetch capture time      ${dbfile}    ${pd_index_table}
    ${value_as_string}=    Convert To String    ${cap_time}
    Should be Equal    ${value_as_string}    0:00:10
    ${dbfile}=      Transfer db from test device     Group2_Node3_Periodic.db     ${RamDbLoc}         
    ${cap_time}=    fetch capture time      ${dbfile}    Group2_Node3_periodic_index
    ${value_as_string}=    Convert To String    ${cap_time}
    Should be Equal    ${value_as_string}    0:00:05

DataLogging-RetrievalThroughKalkiIO-GPCStopStart
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready           
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_input}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    create value change in sunspec    ${222}    72
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    Log    ${msg.info_hdr.hex}
    ${data}=    Process Data    ${msg}
    Run Keyword If    ${msg.info_hdr}==0x95    Log    Periodic Protocol Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x96    Log    Periodic System Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x97    Log    Event Protocol Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x98    Log    Event System Data: ${data}
    ...    ELSE    Fail    Unknown Data: ${data}  
    # Log    ${msg.info_hdr.hex}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${222}
    Stop Firmware
    create value change in sunspec    ${111}    72
    Dccp-DbDelete  
    start firmware
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    Run Keyword If    ${msg.info_hdr}==0x95    Log    Periodic Protocol Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x96    Log    Periodic System Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x97    Log    Event Protocol Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x98    Log    Event System Data: ${data}
    ...    ELSE    Fail    Unknown Data: ${data}  
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${111}

DataLogging-RetrievalThroughKalkiIO-ConnectivityLoss-20s
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready          
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${conf_conn}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock
    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    create value change in sunspec    ${222}    72
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${222}
    Stop KIO Simulator
    create value change in sunspec    ${333}    72
    Sleep     10s
    create value change in sunspec    ${444}    72
    Sleep     10s
    Restart the KIOSimulator connection
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    FOR    ${index}    IN RANGE    2
        ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
        ${data}=    Process Data    ${msg}
        log    ${data}
        ${s}=   Decode value from data for the point ID     ${data}     ${18}
        ${list1}=   Create List   ${222}    ${222}    ${222}    ${222}    ${333}    ${333}    ${444}    ${444}    ${444}    ${444}    ${444}
        List Should Contain Sub List    ${s}    ${list1}     msg=List1 should be a sub-list of s
    END

DataLogging And Pushing-ConnectivityLoss-LessQueueSize
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready           
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${conn_less_queue}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock
    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    
    Start SyncConnect
    create value change in sunspec    ${222}    72
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${222}
    Stop KIO Simulator
    Sleep     20s
    create value change in sunspec    ${444}    72
    Restart the KIOSimulator connection
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    FOR    ${index}    IN RANGE    2
        ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
        ${data}=    Process Data    ${msg}
        log    ${data}
        ${pt_value}=    Decode value from processed data    ${data}     ${0}
        Should be equal     ${pt_value}         ${444}
    END

Datalogging-PeriodicPush-QueueSize-PersistentStorage
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready     
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_PersQue}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder  
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    # create value change in sunspec    ${222}    72
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    Sleep    5s
    ${ram_dbfile}=    Transfer db from test device with specific name    ${PeriodicDb}    ${RamDbLoc}    ram_KioNode2.db
    ${ra1}=    Check Whether Row exists    ${ram_dbfile}    ${1}    ${pd_index_table}
    Should be True    ${ra1}
    Sleep    5s
    ${ram_dbfile}=    Transfer db from test device with specific name    ${PeriodicDb}    ${RamDbLoc}    ram_KioNode2.db
    ${ra1}=    Check Whether Row exists    ${ram_dbfile}    ${2}    ${pd_index_table}
    Should be True    ${ra1}
    Sleep    3s
    ${ram_dbfile}=    Transfer db from test device with specific name    ${PeriodicDb}    ${RamDbLoc}    ram_KioNode2.db
    ${ra1}=    Check Whether Row exists    ${ram_dbfile}    ${3}    ${pd_index_table}
    Should be True    ${ra1}
    sleep    5s
    ${rom_dbfile}=    Transfer db from test device with specific name    ${PeriodicDb}    ${RomDbLoc}    rom_KioNode2.db
    ${ra1}=    Check Whether Row exists    ${rom_dbfile}    ${4}    ${pd_index_table}
    Should be true    ${ra1}

Datalogging-PeriodicPush-QueueSize-NonPersistentStorage
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready       
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_NonPersQue}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder  
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    # create value change in sunspec    ${222}    72
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    FOR    ${i}    IN RANGE    ${3}
        Sleep    4s
        ${ram_dbfile}=    Transfer db from test device with specific name    ${PeriodicDb}    ${RamDbLoc}    ram_KioNode2.db
        ${ra1}=    Check Whether Row exists    ${ram_dbfile}    ${i+1}    ${pd_index_table}
        Should be true    ${ra1}
    END

Datalogging-PeriodicPush-Input-PublishingTime
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]     settings_all    settings_dccp_kalkiio    not_ready       
    [Setup]     Run Keywords    Set sunspec ip in configuration file    ${config_PubTime}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${FirstPub}    Get Time
    ${FirstPub}    Convert Date    ${FirstPub}    epoch    
    create value change in sunspec    ${222}    72
    Log    ${msg.info_hdr.hex}
    ${data}=    Process Data    ${msg}
    Run Keyword If    ${msg.info_hdr}==0x95    Log    Periodic Protocol Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x96    Log    Periodic System Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x97    Log    Event Protocol Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x98    Log    Event System Data: ${data}
    ...    ELSE    Fail    Unknown Data: ${data}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98    
    Log    ${msg.info_hdr.hex}
    ${data}=    Process Data    ${msg}
    Run Keyword If    ${msg.info_hdr}==0x95    Log    Periodic Protocol Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x96    Log    Periodic System Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x97    Log    Event Protocol Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x98    Log    Event System Data: ${data}
    ...    ELSE    Fail    Unknown Data: ${data}
    ${SecondPub}    Get Time
    ${SecondPub}    Convert Date    ${SecondPub}    epoch
    ${Interval}     Evaluate    ${SecondPub}-${FirstPub}
    Log    ${Interval}
    Should be equal    ${Interval}    ${10}    

Datalogging-PeriodicPush-Diag-QueueSize-PersistentStorage
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready     
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_DiagPersQue}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder  
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    # create value change in sunspec    ${222}    72
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    FOR    ${i}    IN RANGE    ${3}
        Sleep    20s
        ${rom_dbfile}=    Transfer db from test device with specific name    ${PeriodicDb}    ${RomDbLoc}    rom_KioNode2.db
        ${ra1}=    Check Whether Row exists    ${rom_dbfile}    ${i+1}    ${pd_index_table}
        Should be True    ${ra1}
    END
    Sleep    10s
    ${rom_dbfile}=    Transfer db from test device with specific name    ${PeriodicDb}    ${RomDbLoc}    rom_KioNode2.db
    ${ra1}=    Check Whether Row exists    ${rom_dbfile}    ${i+2}    ${pd_index_table}
    Should not be true    ${ra1}

Datalogging-PeriodicPush-Diag-QueueSize-NonPersistentStorage
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready       
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_DiagNonPersQue}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder  
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    FOR    ${i}    IN RANGE    ${3}
        Sleep    10s
        ${ram_dbfile}=    Transfer db from test device with specific name    ${PeriodicDb}    ${RamDbLoc}    ram_KioNode2.db
        ${ra1}=    Check Whether Row exists    ${ram_dbfile}    ${i+1}    ${pd_index_table}
        Should be true    ${ra1}
    END
    Sleep    10s
    ${rom_dbfile}=    Transfer db from test device with specific name    ${PeriodicDb}    ${RamDbLoc}    rom_KioNode2.db
    ${ra1}=    Check Whether Row exists    ${rom_dbfile}    ${i+2}    ${pd_index_table}
    Should not be true    ${ra1}

Datalogging-PeriodicPush-Diag-PublishingTime
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready      
    [Setup]     Run Keywords    Set sunspec ip in configuration file    ${config_PubTime}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${FirstPub}    Get Time
    ${FirstPub}    Convert Date    ${FirstPub}    epoch    
    create value change in sunspec    ${222}    72
    Log    ${msg.info_hdr.hex}
    ${data}=    Process Data    ${msg}
    Run Keyword If    ${msg.info_hdr}==0x95    Log    Periodic Protocol Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x96    Log    Periodic System Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x97    Log    Event Protocol Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x98    Log    Event System Data: ${data}
    ...    ELSE    Fail    Unknown Data: ${data}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98    
    Log    ${msg.info_hdr.hex}
    ${data}=    Process Data    ${msg}
    Run Keyword If    ${msg.info_hdr}==0x95    Log    Periodic Protocol Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x96    Log    Periodic System Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x97    Log    Event Protocol Data: ${data}
    ...    ELSE IF    ${msg.info_hdr}==0x98    Log    Event System Data: ${data}
    ...    ELSE    Fail    Unknown Data: ${data}
    ${SecondPub}    Get Time
    ${SecondPub}    Convert Date    ${SecondPub}    epoch
    ${Interval}     Evaluate    ${SecondPub}-${FirstPub}
    Log    ${Interval}
    Should be equal    ${Interval}    ${10}        

DataLogging-RetrievalThroughKalkiIO-Input-EventPush-PersistentStorage-Enable
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready          
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_evnt_persis}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    create value change in sunspec    ${222}    72
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}

    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${222}
    Check rom db exist      ${EventDb}

DataLogging-RetrievalThroughKalkiIO-Input-EventPush-PersistentStorage-Disable
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready     
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_evnt_nonpersis}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    create value change in sunspec    ${222}    72
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    # Log    ${data}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${222}
    Check ram db exist      ${EventDb} 

DataLogging-RetrievalThroughKalkiIO-Input-EventPush-PersistentStorage-QueueSize
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready     
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_evnt_persis}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder  
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    create value change in sunspec    ${223}    72
    sleep   5s
    create value change in sunspec    ${224}    72
    sleep   5s
    ${ram_dbfile}=    Transfer db from test device with specific name    ${EventDb}    ${RamDbLoc}    ram_KioNode2.db
    ${ra1}=    Check Whether Row exists    ${ram_dbfile}    ${1}    ${ev_index_table}
    Should be True    ${ra1}
    ${ram_dbfile}=    Transfer db from test device with specific name    ${EventDb}    ${RamDbLoc}    ram_KioNode2.db
    ${ra1}=    Check Whether Row exists    ${ram_dbfile}    ${2}    ${ev_index_table}
    Should be True    ${ra1}

    create value change in sunspec    ${225}    72
    sleep    5s
    ${rom_dbfile}=    Transfer db from test device with specific name    ${EventDb}    ${RomDbLoc}    rom_KioNode2.db
    ${ra1}=    Check Whether Row exists    ${rom_dbfile}    ${1}    ${ev_index_table}
    Should be true    ${ra1}
    ${rom_dbfile}=    Transfer db from test device with specific name    ${EventDb}    ${RomDbLoc}    rom_KioNode2.db
    ${ra1}=    Check Whether Row exists    ${rom_dbfile}    ${2}    ${ev_index_table}
    Should be true    ${ra1}
    ${rom_dbfile}=    Transfer db from test device with specific name    ${EventDb}    ${RomDbLoc}    rom_KioNode2.db
    ${ra1}=    Check Whether Row exists    ${rom_dbfile}    ${3}    ${ev_index_table}
    Should be true    ${ra1}

DataLogging-RetrievalThroughKalkiIO-Input-EventPush-NonPersistent-QueueSize
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready      
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_evnt_nonpersis_que}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder  
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    create value change in sunspec    ${100}    72
    create value change in sunspec    ${222}    72
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    FOR    ${i}    IN RANGE    ${3}
        create value change in sunspec    ${i+223}    72
        Sleep    5s
        ${ram_dbfile}=    Transfer db from test device with specific name    ${Db}    ${RamDbLoc}    ram_KioNode2.db
        ${ra1}=    Check Whether Row exists    ${ram_dbfile}    ${i+1}    ${pd_index_table}
        Should be true    ${ra1}
    END
    Sleep    2s
    create value change in sunspec    ${224}    72
    ${rom_dbfile}=    Transfer db from test device with specific name    ${PeriodicDb}    ${RamDbLoc}    rom_KioNode2.db
    ${ra1}=    Check Whether Row exists    ${rom_dbfile}    ${i+2}    ${pd_index_table}
    Should not be true    ${ra1}    

DataLogging-RetrievalThroughKalkiIO-Input-PeriodicPush-Without-DBdelete 
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready       
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_input}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder  
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    create value change in sunspec for 32 bit mem    ${3}    162
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    ${pt_value1}=    Decode value from processed data    ${data}     ${12} 
    ${pt_value2}=    Decode value from processed data    ${data}     ${13}
    Log     ${data}
    Should Not Be Empty    ${data}     
    # Should be equal    ${pt_value1}      ${2}
    # Should be equal    ${pt_value2}      ${2}    Should not be true    ${ra1}    

DataLogging-RetrievalThroughKalkiIO-Input-EventPush-PersistentStorage-Disable-Periodic-Enable
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready       
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_evt_prd_nonpersis}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder  
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    create value change in sunspec    ${100}    72
    Sleep    5s
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    Log    ${data}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${100}
    sleep    30s
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    ${pt_value}=    Decode value from processed data    ${data}     ${0}
    Should be equal    ${pt_value}      ${100}
    Check ram db exist      ${EventDb}
    Check ram db exist      ${PeriodicDb}

DataLogging-RetrievalThroughKalkiIO-Input-EventPush-PersistentStorage-QueueSize-periodic-Enable
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready       
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_evt_prd_persis}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder  
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    create value change in sunspec    ${100}    72
    Sleep    5s
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    Log    ${data}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${100}

    create value change in sunspec    ${101}    72
    Sleep    5s
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    Log    ${data}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${101}

    sleep   10s
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    ${pt_value}=    Decode value from processed data    ${data}     ${0}
    Should be equal    ${pt_value}      ${100}

    ${rom_dbfile}=    Transfer db from test device with specific name    ${EventDb}    ${RomDbLoc}    rom_KioNode2.db
    ${ra1}=    Check Whether Row exists    ${rom_dbfile}    ${1}    ${ev_index_table}
    Should be true    ${ra1}
    ${ra1}=    Check Whether Row exists    ${rom_dbfile}    ${2}    ${ev_index_table}
    Should be true    ${ra1}
    ${rom_dbfile}=    Transfer db from test device with specific name    ${PeriodicDb}    ${RomDbLoc}    rom_KioNode2.db
    ${ra1}=    Check Whether Row exists    ${rom_dbfile}    ${1}    ${pd_index_table}
    Should be true    ${ra1}
    ${ra1}=    Check Whether Row exists    ${rom_dbfile}    ${2}    ${pd_index_table}
    Should be true    ${ra1}
    
DataLogging-Custom-Path
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready                  
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_persis_custom}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    create value change in sunspec    ${222}    72
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${222}
    check custom db exist      ${PeriodicDb}    /home/DataLogger/

DataLogging-Custom-invalidPath
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready         
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_persis_custom_invalid}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    create value change in sunspec    ${222}    72
    ${oldpid}=    Get process pid    sgl.hex
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}    
    Message for channel data    Periodic Push    #0x98
    ${error}=    Run Keyword And Expect Error    timeout: timed out    Client receives message    timeout=${20}
    Run Keyword If    "${error}" != "None"    Log    Keyword failed as expected, continuing...
    Check whether process is running    sgl.hex 
    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ${newpid}=    Get process pid    sgl.hex
    Should Be Equal    ${oldpid}    ${newpid}
    ${output}=    Execute Command    ls /hom/DataLogger/ | grep Group1_Node2_Periodic.db      sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Should Be Empty     ${output}

# DataLogging-Custom-Path-db-delete
#     [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
#     [Tags]    settings_all    settings_dccp_kalkiio    not_ready    not_ready               
#     [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_persis_custom}
#     ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
#     ...    AND      Apply configuration
#     ...    AND          start sunspec simulator
#     ...    AND          configure sunspec modbus simulator tcp
#     ...    AND      Delete the confBundleInfo
#     ...    AND      Stop Firmware
#     ...    AND      Dccp-DbDelete  
#     ...    AND      Define KIO protocol
#     ...    AND      Start Client     InternalResponder
#     ...    AND      Start Client     GPCDataResponder
#     ...    AND      Stop SyncConnect
#     ...    AND      Restart Simulator
#     ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
#     ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
#     [Teardown]    Run Keywords    Close all connections
#     ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
#     ...    AND    stop sunspec simulator
#     ...    AND    Stop_Traff_Monitor
#     ...    AND    Reset Rammbock

#     Connect to port    ${sim_port_internal}    InternalResponder
#     Connect to port    ${sim_port}      GPCDataResponder
    
#     Start SyncConnect
#     Start_Traff_Monitor    ${1}    ${252}
#     create value change in sunspec    ${222}    72
#     ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
#     ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
#     ${data}=    Process Data    ${msg}
#     ${pt_value}=    Decode value from processed data    ${data}     ${0} 
#     Should be equal    ${pt_value}      ${222}
#     check custom db exist      ${PeriodicDb}    /home/DataLogger/
#     Stop Firmware
#     Dccp-DbDelete
#     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
#     ${error}    Run Keyword And Expect Error   There were no source files matching '/home/DataLogger/Group1_Node2_Periodic.db'   Execute Command    ls /home/DataLogger/ | grep ${PeriodicDb}      sudo=${sudo_cmd}    sudo_password=${PASSWORD}
#     Run Keyword If    "${error}" != "None"    Log    Keyword failed as expected, continuing...
#     Start Firmware

DataLogging-RetrievalThroughKalkiIO-Input-EventPush-PersistentStorage-Restart
    [Documentation]    = AT-DCCP-GPCPeriodicPush-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready         
    [Setup]     Run Keywords       Set sunspec ip in configuration file    ${config_evnt_nonpersis}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}      ${FilesPath}configs_original        ConfigWrapper_DataLogger.tar
    ...    AND      Apply configuration
    ...    AND          start sunspec simulator
    ...    AND          configure sunspec modbus simulator tcp
    ...    AND      Delete the confBundleInfo
    ...    AND      Stop Firmware
    ...    AND      Dccp-DbDelete  
    ...    AND      Define KIO protocol
    ...    AND      Start Client     InternalResponder
    ...    AND      Start Client     GPCDataResponder
    ...    AND      Stop SyncConnect
    ...    AND      Restart Simulator
    ...    AND      Configure simulator for Inbound reponder     ${sim_port_internal}    ${ip_address_string}    ${dest_port_internal}    wsSync=false
    ...    AND      Configure simulator for inbound channels     ${sim_port}    ${ip_address_string}    ${dest_port}    wsSync=true
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    Stop_Traff_Monitor
    ...    AND    Reset Rammbock

    Connect to port    ${sim_port_internal}    InternalResponder
    Connect to port    ${sim_port}      GPCDataResponder
    Start SyncConnect
    Start_Traff_Monitor    ${1}    ${252}
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    create value change in sunspec    ${222}    72
    Stop Firmware
    Start Firmware
    ${sender_chno}=    Wait for channel open    address=${dest_ip_address}    port=${dest_port}
    ${msg}=    Receive channel data    ${sender_chno}    Periodic Push    #0x98
    ${data}=    Process Data    ${msg}
    # Log    ${data}
    ${pt_value}=    Decode value from processed data    ${data}     ${0} 
    Should be equal    ${pt_value}      ${222}
    Check ram db exist      ${EventDb}
 