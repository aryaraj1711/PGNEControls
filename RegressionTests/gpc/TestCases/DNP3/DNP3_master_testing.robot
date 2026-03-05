*** Settings ***
Resource          ../../GlobalResources/DNP3_S_SimulatorResource.robot
Resource          ../../GlobalResources/IEC104MasterSimulatorResource.robot
Resource          ../IEEE2030.5/Resource.robot
Resource          ../../GlobalResources/SunspecSimulatorResource.robot

Library           Collections
Library           DateTime
Library           String
Library           XML    use_lxml=True
Library           MQTTLibrary


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Pull and tag docker image from repo    ${DNP3_SimImageName}
...    AND        Pull and tag docker image from repo     ${IEC104_simulator}
...    AND        Setup 2030.5 server
...    AND        Check and Install Mosquitto
...    AND        Setup And Run Mosquitto   secure=${0}
Suite Teardown    Run Keywords    Close all connections
...    AND        stop all IEC104 master simulators
...    AND        stop DNP3S simulator
...    AND        Remove 104 simulator file from external device


*** Variables ***

${config_read}                             ${DNP3FilesDir}/DNP3_m_analog_read.xml
${config_readB}                            ${DNP3FilesDir}/DNP3_m_binary_read.xml
${config_readDB}                           ${DNP3FilesDir}/DNP3_m_double_read.xml
${config_readBC}                           ${DNP3FilesDir}/DNP3_m_binarycounter.xml
${config_class1}                           ${DNP3FilesDir}/DNP3_class1.xml
${config_integ}                            ${DNP3FilesDir}/DNP3_integritypoll.xml
${config_integ_intv}                       ${DNP3FilesDir}/DNP3_integrityinterval.xml
${config_event}                            ${DNP3FilesDir}/DNP3_event_analog.xml
${config_event_bin}                        ${DNP3FilesDir}/DNP3_event_bin.xml

${config_analog_command}                   ${DNP3FilesDir}/DNP3M_Analog_Out_commnd.xml
${config_analog_command_group}             ${DNP3FilesDir}/DNP3M_Analog_Out_commnd_group_.xml
${config_analog_command_select}            ${DNP3FilesDir}/DNP3M_Analog_Out_commnd_select.xml
${config_analog_command_group_select}      ${DNP3FilesDir}/DNP3M_Analog_Out_commnd_group_select.xml
${config_binary_command}                   ${DNP3FilesDir}/DNP3M_Binary_Out_commnd.xml
${config_binary_command_select}            ${DNP3FilesDir}/DNP3M_Binary_Out_commnd_select.xml
${config_binary_command_group}             ${DNP3FilesDir}/DNP3M_Binary_Out_commnd_group.xml
${config_binary_command_group_select}      ${DNP3FilesDir}/DNP3M_Binary_Out_commnd_group_select.xml
${config_analog_status}                    ${DNP3FilesDir}/DNP3M_Analog_Out_status.xml
${config_binary_status}                    ${DNP3FilesDir}/DNP3M_Binary_Out_status.xml

${legacy_config_ScheduledControls}         ${serverdbDir}/2030_5_mqtt_legacy_ScheduledControls.xml
${group_config_ScheduledControls}          ${serverdbDir}/2030_5_mqtt_group_ScheduledControls.xml
${drm1_bin_config_ScheduledControls}       ${serverdbDir}/2030_5_mqtt_drm1_ScheduledControls.xml

${db_srv_ScheduledControls}                ${serverdbDir}/2030_5_srv_ScheduledControls.xml

${config_ip}                               ${DNP3FilesDir}/DNP3_ip.xml
${restport}                                ${10000}
${autoreconnect}                           ${1}
@{x}    33  34  35 

${NConnections}                            ${1}
${alias_subnet_range}                      ${10}

${Binary_input}                            1
${Double_bit_input}                        2
${Analog_input}                            3
${Counter}                                 4
${Frozen_counter}                          5
${Binary_Output_Status}                    6
${Analog_Output_Status}                    7

${Binary_i}                                Binary Input
${Doublebitinput}                          Double bit Input
${Analog_i}                                Analog Input
${counter}                                 Counter
${Frozencounter}                           Frozen Counter
${Binary_o}                                Binary Output Status
${Analog_o}                                Analog Output Status

***Keywords***
Set 2030.5 ip and DNP ip in configuration file
    [Arguments]    ${configfilelocation}    ${node_number}
    ${dnp3_ip}=    Convert to String    ${DNP3_Simulator_ip}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${dnp3_ip}    Type    IP    Node    DisplayName    ${node_number}
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set 2030.5 ip and DNP ip adn broker in configuration file
    [Arguments]    ${configfilelocation}    ${node_number}
    ${dnp3_ip}=    Convert to String    ${DNP3_Simulator_ip}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${dnp3_ip}    Type    IP    Node    DisplayName    ${node_number}
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Read Dnp3 reg value and cheak if equals
    [Arguments]   ${type}    ${address}    ${value}
    ${resp} =   read value from DNP3 simulator    ${type}    ${address}
    ${event_data}=    Convert string to json    ${resp.content}
    ${event_data}=    Get value from json    ${event_data}    $.Point_Details
    ${event_data}=    Get value from json    ${event_data}[0][0]    $.Value
    ${event_data}=    Set variable    ${event_data}[0]
    Should Be Equal   ${event_data}   ${value}

set Schedule control
    [Arguments]    ${servcontrol}
    ${location}=     Set interval_start in dbconfig    ${servcontrol}
    Configure 2030.5 server    ${location}

get command response from 2030 server
    ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}     /rsps/schedule/rsp
    ${resp_root} = 	Parse XML 	${resp.content}
    Should Be Equal 	${resp_root.tag} 	DERControlResponse
    ${elem} = 	Get Elements 	${resp_root} 	.//Response
    FOR    ${element}    IN    @{elem}
        ${status} = 	Get Element Text 	${element} 	status
    END
    [Return]    ${status}

get mup href
    [Arguments]    ${mRID}
    ${MirrorUsagePoints}=    get MirrorUsagePoint
    ${mup_href}=    Create List
    FOR    ${MirrorUsagePoint}    IN    @{MirrorUsagePoints}
        ${device_mRID}=    Get Element Text    ${MirrorUsagePoint}    ./mRID
        ${href}=    Get Element Attribute    ${MirrorUsagePoint}    href
        Run Keyword if    '${device_mRID}'.lower() == '${mRID}'.lower()    Return From Keyword    ${href}
    END

*** Test Cases ***
DNP3M-TCP-Analog-input-Read
    [Documentation]    = AT-GPC-DNP3-1 =
    [tags]     protocol_dnp3mx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    ${Analog_i}    ${1} 
    ...    AND    Set dnp3 ip in configuration file    ${config_read}    Node_1
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    setup IEC104 master simulator     ${restport}    ${autoreconnect}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Close all connections
    ...    AND    stop all IEC104 master simulators
    ...    AND    post teardown actions

    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    write value to DNP3 simulator        ${Analog_input}    33    0   
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    ${resp}=    read value from DNP3 simulator    Analog_input    0
    ${event_data1}=    Convert string to json    ${resp.content}
    ${event_data1}=    Get value from json    ${event_data1}    $.Point_Details
    ${event_data1}=    Get value from json    ${event_data1}[0][0]    $.Value    
    ${event_data1}=    Set variable    ${event_data1}[0]   
    
    Log     ${event_data1}
    Log to console    value in DNP3 slave ${event_data1}

    ${fetchdata}=    get data from connection point    ${restport}    ${34}    ${1}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data2}=    Get value from json    ${fetchdata}    $.value
    ${event_data2}=    Set variable    ${event_data2}[0]   
    Log to console    value in 104 master ${event_data2}
    Log to console    value from 104 moaster ${fetchdata}

    Should Be Equal As Integers    ${event_data2}    ${event_data1}

DNP3M-TCP-Binary-input-Read
    [Documentation]    = AT-GPC-DNP3-1 =
    [tags]     protocol_dnp3mx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    ${Binary_i}    ${1}
    ...    AND    Set dnp3 ip in configuration file    ${config_readB}    Node_1
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    setup IEC104 master simulator     ${restport}    ${autoreconnect}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Close all connections
    ...    AND    stop all IEC104 master simulators
    ...    AND    post teardown actions

    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    write value to DNP3 simulator    ${Binary_input}    1    0
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    ${resp}=    read value from DNP3 simulator    Binary_input    0
    ${event_data1}=    Convert string to json    ${resp.content}
    ${event_data1}=    Get value from json    ${event_data1}    $.Point_Details
    ${event_data1}=    Get value from json    ${event_data1}[0][0]    $.Value    
    ${event_data1}=    Set variable    ${event_data1}[0]   
    
    Log     ${event_data1}
    Log to console    value in DNP3 slave ${event_data1}
    
    ${fetchdata}=    get data from connection point    ${restport}    ${30}    ${1}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data2}=    Get value from json    ${fetchdata}    $.value
    ${event_data2}=    Set variable    ${event_data2}[0]   
    Log to console    value in 104 master ${event_data2}
    Log to console    value from 104 moaster ${fetchdata}
    Should Be Equal As Integers    ${event_data2}    ${event_data1}

DNP3M-TCP-class1-poll
    [Documentation]    = AT-GPC-DNP3-1 =
    [tags]     protocol_dnp3mx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    ${Analog_i}    ${1}
    ...    AND    Set dnp3 ip in configuration file    ${config_class1}    Node_1
    ...    AND    make bundle and download configuration    ${test_config_file}    
    ...    AND    Apply configuration
    ...    AND    setup IEC104 master simulator     ${restport}    ${autoreconnect}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Close all connections
    ...    AND    stop all IEC104 master simulators
    ...    AND    post teardown actions

    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    write value to DNP3 simulator    ${Analog_input}    22    0
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    ${resp}=    read value from DNP3 simulator    Analog_input    0
    ${event_data1}=    Convert string to json    ${resp.content}
    ${event_data1}=    Get value from json    ${event_data1}    $.Point_Details
    ${event_data1}=    Get value from json    ${event_data1}[0][0]    $.Value    
    ${event_data1}=    Set variable    ${event_data1}[0]   
    
    Log     ${event_data1}
    Log to console    value in DNP3 slave ${event_data1}
    
    ${fetchdata}=    get data from connection point    ${restport}    ${34}    ${1}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data2}=    Get value from json    ${fetchdata}    $.value
    ${event_data2}=    Set variable    ${event_data2}[0]   
    Log to console    value in 104 master ${event_data2}
    Log to console    value from 104 moaster ${fetchdata}

    Should Be Empty    ${event_data2}   

    sleep   20s
    ${fetchdata}=    get data from connection point    ${restport}    ${34}    ${1}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data2}=    Get value from json    ${fetchdata}    $.value
    ${event_data2}=    Set variable    ${event_data2}[0]   
    Log to console    value in 104 master ${event_data2}
    Log to console    value from 104 moaster ${fetchdata}

    Should Be Equal As Integers    ${event_data2}    ${event_data1}     

DNP3M-TCP-integrity-poll
    [Documentation]    = AT-GPC-DNP3-1 =
    [tags]     protocol_dnp3mx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    ${Analog_i}    ${1}
    ...    AND    Set dnp3 ip in configuration file    ${config_integ}    Node_1
    ...    AND    make bundle and download configuration    ${test_config_file}   
    ...    AND    Apply configuration
    ...    AND    setup IEC104 master simulator     ${restport}    ${autoreconnect}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Close all connections
    ...    AND    stop all IEC104 master simulators
    ...    AND    post teardown actions

    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    write value to DNP3 simulator    ${Analog_input}    33    0
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    ${resp}=    read value from DNP3 simulator    Analog_input    0
    ${event_data1}=    Convert string to json    ${resp.content}
    ${event_data1}=    Get value from json    ${event_data1}    $.Point_Details
    ${event_data1}=    Get value from json    ${event_data1}[0][0]    $.Value    
    ${event_data1}=    Set variable    ${event_data1}[0]   
    
    Log     ${event_data1}
    Log to console    value in DNP3 slave ${event_data1}
    sleep    30s
    ${fetchdata}=    get data from connection point    ${restport}    ${34}    ${1}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data2}=    Get value from json    ${fetchdata}    $.value
    ${event_data2}=    Set variable    ${event_data2}[0]   
    Log to console    value in 104 master ${event_data2}
    Log to console    value from 104 moaster ${fetchdata}

    Should Be Equal As Integers    ${event_data2}    ${event_data1}   

DNP3M-TCP-analog-event
    [Documentation]    = AT-GPC-DNP3-1 =
    [tags]     protocol_dnp3mx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    ${Analog_i}    ${1}
    ...    AND    Set dnp3 ip in configuration file    ${config_event}    Node_1
    ...    AND    make bundle and download configuration    ${test_config_file}  
    ...    AND    Apply configuration
    ...    AND    setup IEC104 master simulator     ${restport}    ${autoreconnect}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Close all connections
    ...    AND    stop all IEC104 master simulators
    ...    AND    post teardown actions

    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    write value to DNP3 simulator    ${Analog_input}    33    0
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    ${resp}=    read value from DNP3 simulator    Analog_input    0
    ${event_data1}=    Convert string to json    ${resp.content}
    ${event_data1}=    Get value from json    ${event_data1}    $.Point_Details
    ${event_data1}=    Get value from json    ${event_data1}[0][0]    $.Value    
    ${event_data1}=    Set variable    ${event_data1}[0]   
    
    Log     ${event_data1}
    Log to console    value in DNP3 slave ${event_data1}
    
    ${fetchdata}=    get data from connection point    ${restport}    ${34}    ${1}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data2}=    Get value from json    ${fetchdata}    $.value
    ${event_data2}=    Set variable    ${event_data2}[0]   
    Log to console    value in 104 master ${event_data2}
    Log to console    value from 104 moaster ${fetchdata}

    Should Be Equal As Integers    ${event_data2}    ${event_data1}

DNP3M-TCP-binary-event
    [Documentation]    = AT-GPC-DNP3-1 =
    [tags]     protocol_dnp3mx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    ${Binary_i}    ${1}
    ...    AND    Set dnp3 ip in configuration file    ${config_event_bin}    Node_1
    ...    AND    make bundle and download configuration    ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    setup IEC104 master simulator     ${restport}    ${autoreconnect}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Close all connections
    ...    AND    stop all IEC104 master simulators
    ...    AND    post teardown actions

    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    write value to DNP3 simulator    ${Binary_input}    1    0
    sleep    2s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    ${resp}=    read value from DNP3 simulator    Binary_input    0
    ${event_data1}=    Convert string to json    ${resp.content}
    ${event_data1}=    Get value from json    ${event_data1}    $.Point_Details
    ${event_data1}=    Get value from json    ${event_data1}[0][0]    $.Value    
    ${event_data1}=    Set variable    ${event_data1}[0]   
    
    Log     ${event_data1}
    Log to console    value in DNP3 slave ${event_data1}
    
    ${fetchdata}=    get data from connection point    ${restport}    ${30}    ${1}
    ${fetchdata}=    Convert string to json    ${fetchdata}
    ${event_data2}=    Get value from json    ${fetchdata}    $.value
    ${event_data2}=    Set variable    ${event_data2}[0]   
    Log to console    value in 104 master ${event_data2}
    Log to console    value from 104 moaster ${fetchdata}

    Should Be Equal As Integers    ${event_data2}    ${event_data1}    

DNP3M-TCP-integrity-interval
    [Documentation]    = AT-GPC-DNP3-1 =
    [tags]     protocol_dnp3mx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    ${Analog_i}    ${1}
    ...    AND    Set dnp3 ip in configuration file    ${config_integ_intv}    Node_1
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    setup IEC104 master simulator     ${restport}    ${autoreconnect}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
  
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    Close all connections
    ...    AND    stop all IEC104 master simulators
    ...    AND    post teardown actions
    
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    FOR    ${item}    IN    @{x}
        Log    ${item} 
        write value to DNP3 simulator    ${Analog_input}    ${item}    0
        sleep    2s
        ${condetails}=    get activation status of a connection    ${restport}
        Should be equal    ${condetails}    ${True}
        ${resp}=    read value from DNP3 simulator    Analog_input    0
        ${event_data1}=    Convert string to json    ${resp.content}
        ${event_data1}=    Get value from json    ${event_data1}    $.Point_Details
        ${event_data1}=    Get value from json    ${event_data1}[0][0]    $.Value    
        ${event_data1}=    Set variable    ${event_data1}[0]   
        Log     ${event_data1}
        Log to console    value in DNP3 slave ${event_data1}
        ${fetchdata}=    get data from connection point    ${restport}    ${34}    ${1}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data2}=    Get value from json    ${fetchdata}    $.value
        ${event_data2}=    Set variable    ${event_data2}[0]   
        Log to console    value in 104 master ${event_data2}
        Log to console    value from 104 moaster ${fetchdata} 
        ${l}=    Get Length  ${event_data2}
        Log   ${l}
        IF    ${l} == 0
            ${event_data2}=    Set variable    0
        END    
        Should Not Be Equal As Integers   ${event_data2}    ${item} 
        sleep   30s
        ${fetchdata}=    get data from connection point    ${restport}    ${34}    ${1}
        ${fetchdata}=    Convert string to json    ${fetchdata}
        ${event_data2}=    Get value from json    ${fetchdata}    $.value
        ${event_data2}=    Set variable    ${event_data2}[0]   
        Log to console    value in 104 master ${event_data2}
        Log to console    value from 104 moaster ${fetchdata}
        Should Be Equal As Integers    ${event_data2}    ${item} 
    END

DNP3M-TCP-AnalogOutput-command
    [Documentation]    = mqtt-points =
    [Tags]    protocol_dnp3mx    not_ready 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    Analog Output Status    ${2} 
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and DNP ip in configuration file    ${config_analog_command}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop 2030.5 server
    ...    AND    stop DNP3S simulator
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    20x    1s    Read Dnp3 reg value and cheak if equals    Analog_output_status    1    ${2323}

DNP3M-TCP-AnalogOutput-command-select
    [Documentation]    = mqtt-points =
    [Tags]    protocol_dnp3mx    not_ready 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    Analog Output Status    ${2} 
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and DNP ip in configuration file    ${config_analog_command_select}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop 2030.5 server
    ...    AND    stop DNP3S simulator
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    20x    1s    Read Dnp3 reg value and cheak if equals    Analog_output_status    1    ${2323}
    ${resp}=    read selectedReg from DNP3 simulator
    ${event_data}=    Convert string to json    ${resp}
    Log   ${event_data}
    ${event_data}=    Get value from json    ${event_data}    $.details
    ${indexdata}=    Get value from json    ${event_data}[0][0]    $.index
    ${command}=    Get value from json    ${event_data}[0][0]    $.command
    ${index}=    Set variable    ${indexdata}[0]
    Should Be Equal   ${index}   1
    Should Contain    ${command}[0]    AnalogOutputInt16

DNP3M-TCP-AnalogOutput-Command-Group
    [Documentation]    = mqtt-points =
    [Tags]    protocol_dnp3mx    not_ready       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    Analog Output Status    ${3} 
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${group_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and DNP ip in configuration file    ${config_analog_command_group}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop 2030.5 server
    ...    AND    stop DNP3S simulator
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    20x    1s    Read Dnp3 reg value and cheak if equals    Analog_output_status    1    ${2323}
    Wait Until Keyword Succeeds    20x    1s    Read Dnp3 reg value and cheak if equals    Analog_output_status    2    ${1111}

DNP3M-TCP-AnalogOutput-Command-Group-select
    [Documentation]    = mqtt-points =
    [Tags]    protocol_dnp3mx    not_ready 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    Analog Output Status    ${3} 
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${group_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and DNP ip in configuration file    ${config_analog_command_group_select}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop 2030.5 server
    ...    AND    stop DNP3S simulator
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    20x    1s    Read Dnp3 reg value and cheak if equals    Analog_output_status    1    ${2323}
    Wait Until Keyword Succeeds    20x    1s    Read Dnp3 reg value and cheak if equals    Analog_output_status    2    ${1111}
    ${resp}=    read selectedReg from DNP3 simulator
    ${event_data}=    Convert string to json    ${resp}
    Log   ${event_data}
    ${event_data}=    Get value from json    ${event_data}    $.details
    ${indexdata}=    Get value from json    ${event_data}[0][0]    $.index
    ${command}=    Get value from json    ${event_data}[0][0]    $.command
    ${index}=    Set variable    ${indexdata}[0]
    Should Be Equal   ${index}   2
    Should Contain    ${command}[0]    AnalogOutputInt16
    ${indexdata}=    Get value from json    ${event_data}[0][1]    $.index
    ${command}=    Get value from json    ${event_data}[0][1]    $.command
    ${index}=    Set variable    ${indexdata}[0]
    Should Be Equal   ${index}   1
    Should Contain    ${command}[0]    AnalogOutputInt16

DNP3M-TCP-BinaryOutput-command
    [Documentation]    = mqtt-points =
    [Tags]    protocol_dnp3mx    not_ready 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    Binary Output Status    ${2} 
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm1_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and DNP ip in configuration file    ${config_binary_command}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop 2030.5 server
    ...    AND    stop DNP3S simulator
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    20x    1s    Read Dnp3 reg value and cheak if equals    Binary_output_status    1    ${1}

DNP3M-TCP-BinaryOutput-command-select
    [Documentation]    = mqtt-points =
    [Tags]    protocol_dnp3mx    not_ready   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    Binary Output Status    ${3} 
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm1_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and DNP ip in configuration file    ${config_binary_command_select}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop 2030.5 server
    ...    AND    stop DNP3S simulator
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    20x    1s    Read Dnp3 reg value and cheak if equals    Binary_output_status    1    ${1}
    ${resp}=    read selectedReg from DNP3 simulator
    ${event_data}=    Convert string to json    ${resp}
    Log   ${event_data}
    ${event_data}=    Get value from json    ${event_data}    $.details
    ${indexdata}=    Get value from json    ${event_data}[0][0]    $.index
    ${command}=    Get value from json    ${event_data}[0][0]    $.command
    ${index}=    Set variable    ${indexdata}[0]
    Should Be Equal   ${index}   1
    Should Contain    ${command}[0]    ControlRelayOutputBlock

DNP3M-TCP-BinaryOutput-Command-Group
    [Documentation]    = mqtt-points =
    [Tags]    protocol_dnp3mx    not_ready 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    Binary Output Status    ${3} 
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm1_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and DNP ip in configuration file    ${config_binary_command_group}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop 2030.5 server
    ...    AND    stop DNP3S simulator
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    write value to DNP3 simulator    ${Binary_Output_Status}    1    2

    Wait Until Keyword Succeeds    20x    1s    Read Dnp3 reg value and cheak if equals    Binary_output_status    1    ${1}
    Wait Until Keyword Succeeds    20x    1s    Read Dnp3 reg value and cheak if equals    Binary_output_status    2    ${0}

DNP3M-TCP-BinaryOutput-Command-Group-Select
    [Documentation]    = mqtt-points =
    [Tags]    protocol_dnp3mx    not_ready 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    Binary Output Status    ${3} 
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm1_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and DNP ip in configuration file    ${config_binary_command_group_select}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop 2030.5 server
    ...    AND    stop DNP3S simulator
    ...    AND    post teardown actions

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    write value to DNP3 simulator    ${Binary_Output_Status}    1    2

    Wait Until Keyword Succeeds    20x    1s    Read Dnp3 reg value and cheak if equals    Binary_output_status    1    ${1}
    Wait Until Keyword Succeeds    20x    1s    Read Dnp3 reg value and cheak if equals    Binary_output_status    2    ${0}
   
    ${resp}=    read selectedReg from DNP3 simulator
    ${event_data}=    Convert string to json    ${resp}
    Log   ${event_data}
    ${event_data}=    Get value from json    ${event_data}    $.details
    ${indexdata}=    Get value from json    ${event_data}[0][0]    $.index
    ${command}=    Get value from json    ${event_data}[0][0]    $.command
    ${index}=    Set variable    ${indexdata}[0]
    Should Be Equal   ${index}   1
    Should Contain    ${command}[0]    ControlRelayOutputBlock
    ${indexdata}=    Get value from json    ${event_data}[0][1]    $.index
    ${command}=    Get value from json    ${event_data}[0][1]    $.command
    ${index}=    Set variable    ${indexdata}[0]
    Should Be Equal   ${index}   2
    Should Contain    ${command}[0]    ControlRelayOutputBlock

DNP3M-TCP-AnalogOutput-Status
    [Documentation]    = mqtt-points =
    [Tags]    protocol_dnp3mx    not_ready 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    Analog Output Status    ${2} 
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${legacy_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and DNP ip adn broker in configuration file    ${config_analog_status}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server
    ...    AND    stop DNP3S simulator
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    20x    1s    Read Dnp3 reg value and cheak if equals    Analog_output_status    1    ${2323}
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    15x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.v
    ${value}=    Set variable    ${value}[0]  
    Should Be Equal As Numbers    ${value}     ${2323}

DNP3M-TCP-BinaryOutput-Status
    [Documentation]    = mqtt-points =
    [Tags]    protocol_dnp3mx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start DNP3 simulator
    ...    AND    configure DNP3 simulator    Binary Output Status    ${2} 
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    ...    AND    set Schedule control    ${drm1_bin_config_ScheduledControls}    
    ...    AND    Set 2030.5 ip and DNP ip adn broker in configuration file    ${config_binary_status}    Node_1
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log from simulator    ${restport}
    ...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    ...    AND    Stop_Traff_Monitor
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server
    ...    AND    stop DNP3S simulator
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Wait Until Keyword Succeeds    20x    1s    Read Dnp3 reg value and cheak if equals    Binary_output_status    1    ${1}
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    15x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${value}=    Get value from json    ${recvdMsg}    $.v
    ${value}=    Set variable    ${value}[0]  
    Should Be Equal As Numbers    ${value}     ${1}
