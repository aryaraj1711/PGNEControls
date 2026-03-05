*** Settings ***
Resource                ../../GlobalResources/DLMS_M_SimulatorResource.robot
Resource                ../../GlobalResources/IEC104MasterSimulatorResource.robot
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Library                 ../../../Libs/Utils/iputils.py
Library                 Collections
Library                 DateTime
Library                 String
Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND     Pull and tag docker image from repo         ${DLMSDocker}
...    AND    setup sunspec modbus simulator    ${sunspec_map}

Suite Teardown    Run Keywords    Close all connections

*** Variables ***
${config_analog}                        ${DLMS_M_FilesDir}/dlms_slave_test.xml
${config_intfCls3}                      ${DLMS_M_FilesDir}/dlms_slave_InterfaceClass3.xml
${config_intfCls4}                      ${DLMS_M_FilesDir}/dlms_slave_InterfaceClass4.xml
${config_intfCls5}                      ${DLMS_M_FilesDir}/dlms_slave_InterfaceClass5.xml
${config_intfCls8}                      ${DLMS_M_FilesDir}/dlms_slave_InterfaceClass8.xml
${sunspec_map}                          ${iec104FilesDir}/dev_map_700Series.xml
${intfCls3_read}                        0.1.0.0.0.255
${intfCls3_write}                       0.2.0.0.0.255
${intfCls4_read}                        0.0.1.0.0.255
${intfCls4_write}                       0.0.2.0.0.255
${intfCls5_read}                        0.0.0.1.0.255
${intfCls5_write}                       0.0.0.2.0.255
${intfCls8_read}                        0.0.0.0.1.255
${intfCls8_write}                       0.0.0.0.2.255

*** Test Cases ***
DLMSS-TCP-InterfaceClass1-Read
    [Documentation]    = AT-GPC-DLMS-1 =
    [tags]     protocol_dlmssx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    sleep    4s
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_analog}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop DLMSM simulator  
    start DLMSM simulator
    create value change in sunspec    ${125}    520
    Sleep    8s
    ${re_da} =    DLMSM read value from DLMSM simulator    1    0.1.0.0.0.255    2
    Should Be Equal    ${re_da}    ${125}

DLMSS-TCP-InterfaceClass1-Write
    [Documentation]    = AT-GPC-DLMS-1 =
    [tags]     protocol_dlmssx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    sleep    5s
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_analog}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop DLMSM simulator  
    start DLMSM simulator
    sleep    5s
    ${wr_d}=    DLMSM write value through DLMSM simulator     1    0.1.0.0.0.255    2    23
    sleep    10s
    ${event_data2}=     get value from simulator    ${123}    Conn_WinTms    fixed    ${00}
    ${event_data2}=    Convert To Integer    ${event_data2}    base=16
    Should Be Equal     ${event_data2}      ${23}


DLMSS-TCP-InterfaceClass3-Read
    [Documentation]    = AT-GPC-DLMS-1 =
    [tags]     protocol_dlmssx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    sleep    5s
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_intfCls3}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}   
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop DLMSM simulator 
    start DLMSM simulator
    create value change in sunspec    ${125}    521
    sleep    15s
    ${re_da} =    DLMSM read value from DLMSM simulator    3    ${intfCls3_read}    2
    Should Be Equal    ${re_da}    ${125}

DLMSS-TCP-InterfaceClass3-Write
    [Documentation]    = AT-GPC-DLMS-1 =
    [tags]     protocol_dlmssx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    sleep    5s
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_intfCls3}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop DLMSM simulator  
    start DLMSM simulator
    sleep    5s
    ${wr_d}=    DLMSM write value through DLMSM simulator    3    ${intfCls3_write}    2    23
    sleep    10s
    ${event_data2}=     get value from simulator    ${123}    Conn_RvrtTms    fixed    ${00}
    ${event_data2}=    Convert To Integer    ${event_data2}    base=16
    Should Be Equal     ${event_data2}      ${23}

DLMSS-TCP-InterfaceClass4-Read
    [Documentation]    = AT-GPC-DLMS-1 =
    [tags]        protocol_dlmssx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    sleep    5s
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_intfCls4}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}   
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop DLMSM simulator 
    start DLMSM simulator
    create value change in sunspec    ${125}    520
    sleep    15s
    ${re_da} =    DLMSM read value from DLMSM simulator    4    ${intfCls4_read}    2
    Should Be Equal    ${re_da}    ${125}    

DLMSS-TCP-InterfaceClass4-Write
    [Documentation]    = AT-GPC-DLMS-1 =
    [tags]     protocol_dlmssx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    sleep    5s
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_intfCls4}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop DLMSM simulator  
    start DLMSM simulator
    sleep    5s
    ${wr_d}=    DLMSM write value through DLMSM simulator    4    ${intfCls4_write}    2    23
    sleep    10s
    ${event_data2}=     get value from simulator    ${123}    Conn_WinTms    fixed    ${00}
    ${event_data2}=    Convert To Integer    ${event_data2}    base=16
    Should Be Equal     ${event_data2}      ${23}    

DLMSS-TCP-InterfaceClass5-Read
    [Documentation]    = AT-GPC-DLMS-1 =
    [tags]     protocol_dlmssx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    sleep   5s
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_intfCls5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}   
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop DLMSM simulator 
    start DLMSM simulator
    create value change in sunspec    ${125}    520
    sleep    15s
    ${re_da} =    DLMSM read value from DLMSM simulator    5    ${intfCls5_read}    2
    Should Be Equal    ${re_da}    ${125}    

DLMSS-TCP-InterfaceClass8-Read
    [Documentation]    = AT-GPC-DLMS-1 =
    [tags]     protocol_dlmssx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    sleep    5s
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_intfCls8}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}   
    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop DLMSM simulator 
    start DLMSM simulator
    create value change in sunspec    ${125}    521
    sleep    15s
    ${re_da} =    DLMSM read value from DLMSM simulator    8    ${intfCls8_read}    7
    Should Be Equal    ${re_da}    ${125}  