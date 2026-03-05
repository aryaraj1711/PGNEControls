*** Settings ***
Resource          ../../GlobalResources/DNP3_S_SimulatorResource.robot
Resource          ../../GlobalResources/SunspecSimulatorResource.robot
Resource          ../../GlobalResources/IEC104MasterSimulatorResource.robot
Library           Collections
Library           DateTime
Library           ../../../Libs/Utils/iputils.py
Library           Collections
Library           DateTime
Library           String

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Pull and tag docker image from repo    ${DNP3_SimImageName}
...    AND        setup sunspec modbus simulator    ${sunspec_map}

Suite Teardown    Close All Connections

*** Variables ***
${restports}               ${10000}
${autoreconnect}           ${1}
${NConnections}            ${1}
${alias_subnet_range}      ${10}

${Binary_i}                Binary Input
${Doublebitinput}          Double bit Input
${Analog_i}                Analog Input
${counter}                 Counter
${Frozencounter}           Frozen Counter
${Binary_i}                Binary Output Status
${Analog_o}                Analog Output Status

${Analog_input}            ${3}
${sunspec_map}             ${iec104FilesDir}/dev_map_700Series.xml
${config_read}             ${DNP3FilesDir}/config_multiple_master.xml

*** Test Cases ***
DNP3-sunspec-Read-Analog-input
    [Documentation]    = AT-GPC-DNP3-1 =
    [tags]    template_all    template_dnp3mx_sunspecmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    start DNP3 simulator
    ...    AND    sleep    4s
    ...    AND    configure DNP3 simulator    ${Analog_i}    ${1} 
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set dnp3 ip in configuration file    ${config_read}    Node_2
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    Close all connections
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3S simulator
    sleep    4s
    
    write value to DNP3 simulator    ${Analog_input}    33    0
    
    sleep    4s
    ${resp}=    read value from DNP3 simulator    Analog_input    0
    ${event_data1}=    Convert string to json    ${resp.content}
    ${event_data1}=    Get value from json    ${event_data1}    $.Point_Details
    ${event_data1}=    Get value from json    ${event_data1}[0][0]    $.Value    
    ${event_data1}=    Set variable    ${event_data1}[0]   
    
    Log     ${event_data1}
    Log to console    value in DNP3 slave ${event_data1}

    ${event_data2}=    get value from simulator    ${1}    DA    fixed    ${-1}
    ${event_data2}=    Convert To Integer    ${event_data2}    base=16

    Log to console    value from suspec master ${event_data2}
    Should Be Equal As Integers    ${event_data2}    ${event_data1}
