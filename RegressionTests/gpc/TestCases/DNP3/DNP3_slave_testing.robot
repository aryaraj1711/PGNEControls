*** Settings ***
Resource          ../../GlobalResources/DNP3_M_SimulatorResource.robot
Resource          ../../GlobalResources/IEC104MasterSimulatorResource.robot
Resource          ../../GlobalResources/SunspecSimulatorResource.robot
Resource          ../MQTT/mqttPeerResource.robot
Resource          ../../GlobalResources/PortForwarder.robot
Resource          ../MQTT/Resource.robot
Resource          ../OPCUAServer/Resource.robot

Library           MQTTLibrary
Library           ../../../Libs/Utils/iputils.py
Library           Collections
Library           DateTime
Library           String
Library           Process
Library 	      JSONLibrary
Library           XML    use_lxml=True

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        setup sunspec modbus simulator    ${sunspec_map}
...    AND        Pull and tag docker image from repo    ${DNP3M_SIM_image_name}
...    AND        Pull and tag docker image from repo    ${OPCUAClient_image_name}
...    AND        Pull and tag docker image from repo     ${IEC104_simulator}

Suite Teardown    Run Keywords    stop sunspec simulator
...    AND        stop DNP3M simulator
...    AND        Remove 104 simulator file from external device
...    AND        Close all connections


*** Variables ***

${config_mqtt_slaveToSlave}                 ${DNP3_M_FilesDir}/Dnp3_mqtt_SlaveToSlaveMapping.xml
${config_mqttcommandpublisher_dnp3}         ${DNP3_M_FilesDir}/DNP3_mqttcommand_masterToSlaveMapping.xml
${config_mqttcommand_modbusMaster_dnp3}     ${DNP3_M_FilesDir}/MQTTCommand_ModbusTCPMaster_DNP3Slave_Mapping.xml

${config_analog}                        ${DNP3_M_FilesDir}/dnp3_s_analog_input.xml
${config_analog_1ev}                    ${DNP3_M_FilesDir}/dnp3_s_analog_e_input.xml
${config_analog_3ev}                    ${DNP3_M_FilesDir}/dnp3_s_analog_3e_input.xml

${config_binary}                        ${DNP3_M_FilesDir}/dnp3_s_binary_input.xml         
${config_binary_1ev}                    ${DNP3_M_FilesDir}/dnp3_s_binary_e_input.xml
${config_binary_3ev}                    ${DNP3_M_FilesDir}/dnp3_s_binary_3e_input.xml

${config_double}                        ${DNP3_M_FilesDir}/dnp3_s_double_input.xml
${config_double_1ev}                    ${DNP3_M_FilesDir}/dnp3_s_double_e_input.xml
${config_double_3ev}                    ${DNP3_M_FilesDir}/dnp3_s_double_3e_input.xml

${config_analog_op}                     ${DNP3_M_FilesDir}/dnp3_s_analog_output.xml
${config_analog_op_1ev}                 ${DNP3_M_FilesDir}/dnp3_s_analogoutput_e.xml
${config_analog_op_3ev}                 ${DNP3_M_FilesDir}/dnp3_s_analog_op_3e.xml

${config_counter}                       ${DNP3_M_FilesDir}/dnp3_s_counter.xml
${config_counter_1ev}                   ${DNP3_M_FilesDir}/dnp3_s_counter_ev.xml
${config_counter_3ev}                   ${DNP3_M_FilesDir}/dnp3_s_counter_3e.xml

${config_frozencounter}                 ${DNP3_M_FilesDir}/dnp3_s_frozencounter.xml
${config_frozencounter_1ev}             ${DNP3_M_FilesDir}/dnp3_s_frozencounter_ev.xml
${config_frozencounter_3ev}             ${DNP3_M_FilesDir}/dnp3_s_frozencounter_3e.xml

${config_binary_output}                 ${DNP3_M_FilesDir}/dnp3_s_binaryop.xml
${config_binaryop_1ev}                  ${DNP3_M_FilesDir}/dnp3_s_binaryop_e_input.xml
${config_binaryop_3ev}                  ${DNP3_M_FilesDir}/dnp3_s_binaryop_3e_input.xml

${config_dnp3_iec104_slave2slave}       ${DNP3_M_FilesDir}/config_dnp3_iec104_slave2slave.xml
${config_dnp3_mqtt_with_ack}            ${DNP3_M_FilesDir}/config_dnp3_mqttCommandPublisher.xml
${config_dnp3_opcua_slave2slave}        ${DNP3_M_FilesDir}/dnp3_s_opcua_server_slave_to_slave.xml

${config_analog_command}                ${DNP3_M_FilesDir}/dnp3s_analogcommand.xml
${config_analog_command_group}          ${DNP3_M_FilesDir}/dnp3s_analogcommand_group.xml

${sunspec_map}                          ${iec104FilesDir}/dev_map_700Series.xml
${NConnections}                         ${1}
${alias_subnet_range}                   ${10}

${Binary_input}                        Binary
${Double_bit_input}                    DoubleBitBinary
${Analog_input}                        Analog
${Counter}                             Counter
${Frozen_counter}                      FrozenCounter
${Binary_output_status}                BinaryOutputStatus
${alanog_output_status}                AnalogOutputStatus
${time}                                TimeAndInterval

${DNPMasterDestport}                   ${20000}
${Mrestport}                           ${10000}
${DNPMasterDestip}                     ${DEV_IP}
@{x}                                   33  34  35 
@{xb}                                  1  0  1
@{x_validate}                          33.0  34.0  35.0
@{xb_validate}                         True  False
@{db_validate}                         DoubleBit.INTERMEDIATE  DoubleBit.DETERMINED_ON  DoubleBit.DETERMINED_OFF  DoubleBit.INDETERMINATE
${temp}                                ${0}

${broker_address}                      ${EXT_DEV_IP}
${broker_port}                         ${1883}
${mqtt_sim_path}                       /home/${EXT_DEV_USERNAME}/mqttsim
${mqtt_sim}                            ${TestFilesCommonDir}/MQTT
${mqtt_py}                             mqttAckSim.py  

${modbus_configuration_zeros}          ${Modbus_Simulator_Dir}/conf/reg_config_zeros.json

${restport}                            ${10000}
${autoreconnect}                       ${1}
${NConnections}                        ${1}

***Keywords***
setup N IEC104 masters
    ${tmp}=    Set Variable    ${restport}
    FOR    ${i}    IN RANGE    ${NConnections}
        ${tmp1}=    Evaluate    ${tmp} + ${i}
        setup IEC104 master simulator    ${tmp1}    ${autoreconnect}
    END

check data Analog 3eventin5sec
    FOR    ${item}    IN    @{x}   
        create value change in sunspec    ${item}    5860
        IF    ${item} == 35
            Wait Until Keyword Succeeds    20x    1s    validate point data    value=35.0    type=Analog    index=1    event=1
        ELSE
            Run Keyword And Ignore Error    validate point data    value=35.0    type=Analog    index=1    event=1
            Should Not Contain    ${x_validate}    ${data_ret}
        END
        Sleep    5      
    END

check data Binary 3eventin5sec
    ${temp}=    Set variable    ${0}    
    FOR    ${item}    IN    @{xb}   
        create value change in sunspec for 32 bit mem    ${item}    110
        ${temp}=    Evaluate    ${temp}+${1}
        IF    ${temp} == ${3}
            Wait Until Keyword Succeeds    20x    1s    validate point data    value=True    type=Binary    index=1     event=1     
        ELSE
            Run Keyword And Ignore Error   validate point data    value=True    type=Binary    index=1    event=1
            Should Not Contain    ${xb_validate}    ${data_ret}  
        END
        Sleep    5
    END

check data Double 3event1in5sec
    ${temp}=    Set variable    ${0}   
    FOR    ${item}    IN    @{xb}   
        create value change in sunspec for 32 bit mem    ${item}    110
        ${temp}=    Evaluate    ${temp}+${1}
        IF    ${temp} == ${3} 
            Wait Until Keyword Succeeds    20x    1s    validate point data    value=DoubleBit.DETERMINED_ON    type=DoubleBitBinary    index=1    event=1  
        ELSE
            Run Keyword And Ignore Error    validate point data    value=DoubleBit.DETERMINED_ON    type=DoubleBitBinary    index=1    event=1
            Should Not Contain    ${db_validate}    ${data_ret}     
        END
        Sleep    5
    END

check data counter 3eventin5sec
    FOR    ${item}    IN    @{x}   
        create value change in sunspec    ${item}    5860
        IF    ${item} == 35
            Wait Until Keyword Succeeds    20x    1s    validate point data    value=35    type=Counter    index=1    event=1   
        ELSE
            Run Keyword And Ignore Error    validate point data    value=35    type=Counter    index=1    event=1
            Should Not Contain    ${x}    ${data_ret}     
        END
        Sleep    5
    END

check data Frozencounter 3eventin5sec
    FOR    ${item}    IN    @{x}   
        create value change in sunspec    ${item}    5860
        IF    ${item} == 35
            Wait Until Keyword Succeeds    20x    1s    validate point data    value=35    type=FrozenCounter    index=1    event=1   
        ELSE
            Run Keyword And Ignore Error    validate point data    value=35    type=FrozenCounter    index=1    event=1
            Should Not Contain    ${x}    ${data_ret}      
        END
        Sleep    5
    END

check data Analog Output 3eventin5sec
    FOR    ${item}    IN    @{x}
        create value change in sunspec    ${item}    5860   
        IF    ${item} == 35
            Wait Until Keyword Succeeds    20x    1s    validate point data    value=35    type=AnalogOutputStatus    index=1    event=1   
        ELSE
            Run Keyword And Ignore Error    validate point data    value=35    type=AnalogOutputStatus    index=1    event=1
            Should Not Contain    ${x}    ${data_ret}      
        END
        Sleep    5
    END

check data Binary Output 3eventin5sec
    ${temp}=    Set variable    ${0}    
    FOR    ${item}    IN    @{xb}   
        create value change in sunspec for 32 bit mem    ${item}    110
        ${temp}=    Evaluate    ${temp}+${1}
        IF    ${temp} == ${3}
            Wait Until Keyword Succeeds    20x    1s    validate point data    value=True    type=BinaryOutputStatus    index=1     event=1     
        ELSE
            Run Keyword And Ignore Error   validate point data    value=True    type=BinaryOutputStatus    index=1    event=1
            Should Not Contain    ${xb_validate}    ${data_ret}  
        END
        Sleep    5
    END
    
validate point data
    [Arguments]    ${value}    ${type}    ${index}    ${event}
    IF  ${event} == 0
        DNP3M Class0123 poll
    END
    ${data}=    DNP3M read value from DNP3M simulator    ${type}    ${index}
    ${data}=    Convert string to json     ${data.content}
    ${data}=    Get value from json        ${data}           $.point_details
    IF  "${data}" != "[{}]"  
        ${data}=    Get value from json        ${data}[0]        $.value   
        ${data}=    Set variable               ${data}[0]
    ELSE
        ${data}=    Set variable               ${EMPTY}
    END
    Set Suite Variable    ${data_ret}    ${data} 
    Should Be Equal       ${data}        ${value}

validate point data OPCUA
    [Arguments]         ${index}    ${uri}    ${value}
    ${read_val}=        OPCUA Client simulator read    ${19}    urn:kalkitech:UaServer:Model
    Check Value received from OPCUA Server    ${read_val}    ${value}    ${1}

validate command status DNP3
    [Arguments]         ${status}
    ${response}=        DNP3M Fetch Command Response    ${1}
    Should be Equal     ${response.content}    SUCCESS

Set Broker IP And Download Configuration
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${EXT_DEV_IP}    Type    URL
    ${id}=    Generate Random String    10
    Set Suite Variable    ${clientid1}    ${id}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    CLIENTID    ${clientid1}    Type    CLIENTID
    ${bundlelocation}=    Run Keyword If    ${changed}==True    Make Config Bundle    ${modifiedConfiglocation}
    ...    ELSE    fail    Unable to set broker ip
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz

Set Modbus ip in configuration file
    [Arguments]    ${configfilelocation}    ${Modbus_Displayname}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${Modbus_simulator_ip}    Type    IP    Node    DisplayName     ${Modbus_Displayname}
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

Transfer and run mqtt ack simulator file to external device
    Log to console    Setting up Mqtt simulator.
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   ${1}
    Put File    ${mqtt_sim}/${mqtt_py}    ${mqtt_sim_path}/${mqtt_py} 
    Execute command    "python3 ${mqtt_sim_path}/${mqtt_py} ${broker_address} > sim.txt   sudo=True   sudo_password=${EXT_DEV_PASSWORD}    return_stdout=True

Fetch Response and check if equals 
    [Arguments]  ${St}
    ${response}=  DNP3M Fetch Command Response   ${1}
    ${status}=    Convert To String    ${response.content}
    log    ${status}
    should be equal     ${status}     ${St}

*** Test Cases ***
DNP3S-TCP-analog-input   
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_analog}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect 
    create value change in sunspec    ${125}    5860
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=125.0    type=Analog    index=1    event=0        

DNP3S-TCP-Binary-input
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_binary}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect
    create value change in sunspec for 32 bit mem    ${1}    110
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=True    type=Binary    index=1    event=0        
 
DNP3S-TCP-Double-input-1
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_double}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}    
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect  
    create value change in sunspec for 32 bit mem    ${1}    110
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=DoubleBit.DETERMINED_ON    type=DoubleBitBinary    index=1    event=0
       
DNP3S-TCP-Double-input-0 
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_double}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}    
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect   
    create value change in sunspec for 32 bit mem    ${0}    110
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=DoubleBit.DETERMINED_OFF    type=DoubleBitBinary    index=1    event=0

DNP3S-TCP-analog-input-1eventin5sec
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_analog_1ev}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect  
    create value change in sunspec    ${125}    5860
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=125.0    type=Analog    index=1    event=1 

DNP3S-TCP-Binary-input-1eventin5sec   
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_binary_1ev}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect  
    create value change in sunspec for 32 bit mem    ${1}    110
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=True    type=Binary    index=1    event=1

DNP3S-TCP-double-1event1in5sec 
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_double_1ev}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}    
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect   
    create value change in sunspec for 32 bit mem    ${1}    110
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=DoubleBit.DETERMINED_ON    type=DoubleBitBinary    index=1    event=1 

DNP3S-TCP-double-1event0in5sec
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M   ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_double_1ev}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}    
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect
    create value change in sunspec for 32 bit mem    ${1}    110
    sleep    2    #for sunspec to detect the event, polling cycle is 1s
    create value change in sunspec for 32 bit mem    ${0}    110
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=DoubleBit.DETERMINED_OFF    type=DoubleBitBinary    index=1    event=1

DNP3S-TCP-analog-input-3eventin5sec 
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_analog_3ev}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect
    check data Analog 3eventin5sec    

DNP3S-TCP-Binary-input-3eventin5sec 
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_binary_3ev}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect
    check data Binary 3eventin5sec

DNP3S-TCP-Double-3event1in5sec
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M   ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_double_3ev}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect  
    check data Double 3event1in5sec

DNP3S-TCP-counter-1
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_counter}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect   
    create value change in sunspec    ${1}    5860
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=1   type=Counter    index=1    event=0    

DNP3S-TCP-counter-11
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_counter}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect
    create value change in sunspec    ${11}    5860
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=11    type=Counter    index=1    event=0  
    
DNP3S-TCP-counter-1eventin5sec 
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_counter_1ev}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect
    create value change in sunspec    ${12}    5860
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=12    type=Counter    index=1    event=1  

DNP3S-TCP-counter-3eventin5sec
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_counter_3ev}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect
    check data counter 3eventin5sec

DNP3S-TCP-frozencounter-1  
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_frozencounter}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect       
    create value change in sunspec    ${1}    5860 
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=1   type=FrozenCounter    index=1    event=0  

DNP3S-TCP-frozencounter-10
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_frozencounter}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect       
    create value change in sunspec    ${10}    5860
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=10    type=FrozenCounter    index=1    event=0 
 
DNP3S-TCP-Frozencounter-1eventin5sec
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_frozencounter_1ev}  
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect  
    create value change in sunspec    ${12}    5860
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=12    type=FrozenCounter    index=1    event=1 

DNP3S-TCP-Frozencounter-3eventin5sec 
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_frozencounter_3ev}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect   
    check data Frozencounter 3eventin5sec

DNP3S-TCP-analog-output
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_analog_op}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect  
    create value change in sunspec    ${1}    5860
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=1.0    type=AnalogOutputStatus    index=1    event=0

DNP3S-TCP-analog-output-1eventin5sec
    [Tags]        protocol_dnp3sx    not_ready
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_analog_op_1ev} 
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect   
    create value change in sunspec    ${1}    5860
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=1.0    type=AnalogOutputStatus    index=1    event=1

DNP3S-TCP-analog-output-3eventin5sec
    [Tags]        protocol_dnp3sx    not_ready
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_analog_op_3ev}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect  
    check data Analog Output 3eventin5sec

DNP3S-TCP-Binary-output
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_binary_output}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect 
    create value change in sunspec for 32 bit mem    ${1}    110
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=True    type=BinaryOutputStatus    index=1    event=0

DNP3S-TCP-Binary-output-1eventin5sec
    [Tags]        protocol_dnp3sx    not_ready
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_binaryop_1ev}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect   
    create value change in sunspec for 32 bit mem    ${1}    110
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=True    type=BinaryOutputStatus    index=1    event=1

DNP3S-TCP-Binary-output-3eventin5sec
    [Tags]        protocol_dnp3sx    not_ready
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start sunspec simulator
    ...    AND    configure sunspec modbus simulator tcp
    ...    AND    Set sunspec ip in configuration file    ${config_binaryop_3ev}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    DNP3M connect
    check data Binary Output 3eventin5sec

DNPTCPSlave-MQTTPublisher-SlaveToSlaveMapping-GenPointUpdation-basicCommunication
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    Set Broker IP And Download Configuration         ${config_mqtt_slaveToSlave}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${1}
    DNP3M connect
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${12}
    
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recvdMsg1}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $.v
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    12

DNPTCPSlave-MQTTCommandPublisher-MasterToSlaveMapping-GenPointUpdation-basicCommunication
    [Tags]        protocol_dnp3sx   
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    Set Broker IP And Download Configuration         ${config_mqttcommandpublisher_dnp3}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${1}
    DNP3M connect
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${25}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recvdMsg1}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $.v
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    25

MQTTCommandPublisher-ModbusTCPMaster-DNPTCPSlave-BasicCommunication
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Pull and tag docker image from repo    ${Modbus_sim}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set Modbus ip in configuration file    ${config_mqttcommand_modbusMaster_dnp3}    Node_2
    ...    AND    Set Broker IP And Download Configuration         ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop DNP3M simulator
    ...    AND    stop modbus simulator
    ...    AND    Close all connections 
    
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher1  qos=${0}  timeout=${0}    limit=${1}
    DNP3M connect
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${111}
    
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recvdMsg1}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $.v
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    111

    Write value to Modbus simulator    ${3}    ${1}     1320    #4896
    Wait Until Keyword Succeeds    25x    1s    validate point data    value=4896.0    type=Analog    index=1    event=0

DNPTCPSlave-IEC104Slave-SlaveToSlaveMapping-GenPointUpdation-basicCommunication
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    stop all IEC104 master simulators
    ...    AND    setup N IEC104 masters
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    make bundle and download configuration    ${config_dnp3_iec104_slave2slave}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop all IEC104 master simulators
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections

    DNP3M connect
    sleep    4s
    connect IEC104 master to slave    ${DEV_IP}    ${restport}
    start data transfer on connection    ${restport}
    sleep    4s
    ${condetails}=    get activation status of a connection    ${restport}
    Should be equal    ${condetails}    ${True}
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${25}
    Wait Until Keyword Succeeds    20x    1s    get IOA data point value from connection point    ${restport}    ${34}    ${1}    ${25}
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${75}
    Wait Until Keyword Succeeds    20x    1s    get IOA data point value from connection point    ${restport}    ${34}    ${1}    ${75}    

DNPTCPSlave-MQTTCommandPublisher-AckEnabled-CommandTimeout
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    Set Broker IP And Download Configuration         ${config_dnp3_mqtt_with_ack}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=pub/2030
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=pub/2030  qos=${0}  timeout=${0}    limit=${1}
    DNP3M connect

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${25}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      v  
    Should Be Equal As Numbers    ${value}    ${25}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${65}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      v  
    Should Be Equal As Numbers    ${value}    ${65}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${87}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      2      v  
    Should Be Equal As Numbers    ${value}    ${87}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${33}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      3      v  
    Should Be Equal As Numbers    ${value}    ${33}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${12}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${5}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      4      v  
    Should Be Equal As Numbers    ${value}    ${12}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${99}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${6}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      5      v  
    Should Be Equal As Numbers    ${value}    ${99}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${169}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${7}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      6      v  
    Should Be Equal As Numbers    ${value}    ${169}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${52}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${8}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      7      v  
    Should Be Equal As Numbers    ${value}    ${52}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${78}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${9}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      8      v  
    Should Be Equal As Numbers    ${value}    ${78}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${26}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${10}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      9      v  
    Should Be Equal As Numbers    ${value}    ${26}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${18}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${11}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      10      v  
    Should Be Equal As Numbers    ${value}    ${18}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${67}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${12}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      11      v  
    Should Be Equal As Numbers    ${value}    ${67}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${35}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${13}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      12      v  
    Should Be Equal As Numbers    ${value}    ${35}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${95}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${14}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      13      v  
    Should Be Equal As Numbers    ${value}    ${95}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${12}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${15}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      14      v  
    Should Be Equal As Numbers    ${value}    ${12}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${94}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${16}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      15      v  
    Should Be Equal As Numbers    ${value}    ${94}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${75}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${17}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      16      v  
    Should Be Equal As Numbers    ${value}    ${75}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${18}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${18}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      17      v  
    Should Be Equal As Numbers    ${value}    ${18}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED 

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${46}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${19}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      18      v  
    Should Be Equal As Numbers    ${value}    ${46}
    MQTTLibrary.Publish     topic=ack     message={"p" :0}    retain=False 
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals    NOT_SUPPORTED  

    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${20}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${20}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      19      v  
    Should Be Equal As Numbers    ${value}    ${20}
    MQTTLibrary.Publish     topic=ack     message={"p" :1}    retain=False
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals     SUCCESS

DNPTCPSlave-OPCUAServer-SlaveToSlaveMapping
    [Tags]        protocol_dnp3sx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M   ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=0
    ...    AND    Start OPCUA Client simulator    ${OPCUAServer_EndpointURI}
    ...    AND    Put config in Bundle and download configuration    ${config_dnp3_opcua_slave2slave}    ${OPCUAServer_File_DIR}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop sunspec simulator
    ...    AND    stop DNP3M simulator
    ...    AND    stop OPCUA Client simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions

    OPCUA Client simulator Connect
    DNP3M connect
    DNP3M Execute Command           DirectOperate-Analog    ${1}     Int32     ${25}
    Wait Until Keyword Succeeds     20x    1s    validate point data OPCUA     ${19}    urn:kalkitech:UaServer:Model    ${25}
    OPCUA Client simulator Disconnect

DNPTCPSlave-AnalogCommand
   [Tags]        protocol_dnp3sx    
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    Set Broker IP And Download Configuration         ${config_analog_command}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    DNP3M connect
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${12}
    
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recvdMsg1}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $.v
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    12

DNPTCPSlave-AnalogCommand-Selectoperate
    [Tags]        protocol_dnp3sx    
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    Set Broker IP And Download Configuration         ${config_analog_command}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${1}
    DNP3M connect
    DNP3M Execute Command       SelectAndOperate-Analog    ${1}     Int32    ${12}
    
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recvdMsg1}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $.v
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    12

DNPTCPSlave-AlanogCommand-multiple
    [Tags]        protocol_dnp3sx    
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    Set Broker IP And Download Configuration         ${config_analog_command_group}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=p/p
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=p/p  qos=${0}  timeout=${0}    limit=${2}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    DNP3M connect
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${12}
    DNP3M Execute Command       DirectOperate-Analog    ${2}     Int32    ${13}
    
    Wait Until Keyword Succeeds    10x    1s    Length should be     ${recvdMsg}    ${2}
    Log    ${recvdMsg}    repr=True
    ${recvdMsg1}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $.v1
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    12
    ${recvdMsg1}=    Set variable    ${recvdMsg}[1]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $.v2
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    13
