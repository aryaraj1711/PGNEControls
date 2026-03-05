*** Settings ***
Library                 JSONLibrary
Library                 RequestsLibrary
# Library                 ../../Libs/Custom_Requests.py
Resource                Resource.robot
Resource                ../../GlobalResources/SunspecSimulatorResource.robot

*** Variables ***
${broker_address}                              ${EXT_DEV_IP}
${broker_port}                                 ${1883}
${ScriptEngineMasterFilesDir}                  ${TestFilesCommonDir}/ScriptEngineMaster
${sunspec_simulator_ip}                        ${EXT_DEV_IP}
${OPCUA_File_DIR}                              ${TestFilesCommonDir}/OPCUA
${scriptengine_server_db}                      ${ScriptEngineMasterFilesDir}/serverdb

*** Keywords ***

Get Json Tag Value
    [Arguments]   ${publish_json}    ${tag_name}
    ${jSON}=                      Convert String to JSON    ${publish_json}
    ${tag_value}=                Get Value From Json    ${JSON}    $.GENPOINT[-1]."${tag_name}"
    Log           ${tag_value}
    [Return]     ${tag_value}[0]
    # Should be equal As Numbers    ${value}    ${pub_value}[0]
    # ${pub_quality}=                Get Value From Json    ${JSON}    $.GENPOINT[-1].Quality
    # Log           ${pub_quality}
    # Should be equal As Numbers    ${quality}    ${pub_quality}[0] 

Get Custom Json Tag Value
    [Arguments]   ${publish_json}    ${tag_name}
    ${jSON}=                      Convert String to JSON    ${publish_json}
    ${tag_value}=                Get Value From Json    ${JSON}    $."${tag_name}"
    Log           ${tag_value}
    [Return]     ${tag_value}[0]

Set broker ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set sunspec ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Values In Config    ${configfilelocation}    IP    ${sunspec_simulator_ip}    Type    IP
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Get current process id
    [Arguments]    ${process_test}
    ${old_pid}=     Get process pid     ${process_test}
    Set Test Variable       ${old_pid}

Check current process VmData    
    [Arguments]     ${process_pid}
    ${VmData}=       Get process VMData      ${process_pid}
    [Return]    ${VmData}

verify publish value
    [Arguments]    ${recvdMsg}    ${val}    ${tagname}
    log    ${recvdMsg}
    ${recevdvalue}=    Get Json Tag Value  ${recvdMsg}    ${tagname}
    Should be equal   ${recevdvalue}    ${val}    msg=received value ${recevdvalue} not equal to expected value ${val}

get genpoint json
    [Arguments]     ${recv_msg}     ${gen_point_id_expected}
    FOR    ${item}    IN    @{recv_msg}
        ${gen_point_id}=    Get Json Tag Value    ${item}    Gateway PointId
        Log    ${item}
        ${gen_point_id}=    Convert To Number    ${gen_point_id}
        Return From Keyword If     ${gen_point_id} == ${gen_point_id_expected}    ${item}
    END
    [Return]    ${None}

set opcua ip in configuration file
    [Arguments]    ${configfilelocation}    ${node_number}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    EPURL    opc.tcp://${OPCUA_simulator_ip}:${OPCUA_simulator_server_port}${OPCUA_server_epurl}    Type    EPURL    Node    DisplayName    ${node_number}
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

set sunspec base url and port
    [Arguments]    ${rest_port}    ${listen_port}    ${sim_container_name}
    Set Test Variable    ${sunspec_simulator_container_name}      ${sim_container_name}
    Set Test Variable    ${sunspec_simulator_port}                ${rest_port}
    Set Test Variable    ${sunspec_sim_listen_port}               ${listen_port}
    Set Test Variable    ${sunspec_base_url}         http://${sunspec_simulator_ip}:${sunspec_simulator_port}

set opcua simulator name and port
    [Arguments]    ${current_simulator_server_port}    ${current_simulator_rest_port}    ${current_simulator_name}
    Set Test Variable       ${OPCUA_simulator_server_port}        ${current_simulator_server_port}
    Set Test Variable       ${OPCUA_simulator_rest_port}     ${current_simulator_rest_port}
    Set Test Variable       ${OPCUA_simulator_name}     ${current_simulator_name}
    Set Test Variable       ${OPCUA_Base_URL}                 http://${OPCUA_simulator_ip}:${OPCUA_simulator_rest_port}

stop sunspec simulator container
    [Arguments]    ${sim_container_name}
    Set Test Variable    ${sunspec_simulator_container_name}    ${sim_container_name}
    stop sunspec simulator

stop opcua simulator container
    [Arguments]    ${sim_container_name}
    Set Test Variable    ${OPCUA_simulator_name}    ${sim_container_name}
    stop OPCUA simulator

Check Timestamp Of Device
    Log To Console    Getting device timestamp (epoch in ms)...
    Open Connection And Log In    ${device_ip}    ${dev_user}    ${dev_pwd}
    ${output}=    Execute Command    date +%s%3N
    Log To Console    Device timestamp: ${output}
    ${timestamp}=    Convert To Integer    ${output}
    [Return]    ${timestamp}

Check Log Contains
    [Arguments]    ${channel_id}    ${expected}
    ${script_log}=    Get_Traff_Monitor_log    ${channel_id}
    Should Contain    ${script_log}    ${expected}

Read value from Modbus simulator and check value
    [Arguments]    ${startaddr}    ${count}    ${expected}    ${mode}    ${msw-lsw}=${True}    ${float_double}=${None}    ${signed}=${False}    ${single_indication}=${False}
    ${fetchdata}=    Read value from Modbus simulator    ${mode}    ${startaddr}    ${count}
    ${va}=    Hex register 2 actual value    ${fetchdata}    ${mode}    ${count}    ${msw-lsw}    ${float_double}    ${signed}    ${single_indication}    double_type=integer
    ${is_hex}=    Evaluate    str(${expected}).startswith(('0x', '0X'))
    ${expected}=    Run Keyword If    ${is_hex}    Evaluate    int(${expected}, 16)
    ...    ELSE    Convert To Integer    ${expected}
    ${va}=    Convert To Integer    ${va}
    Should Be Equal As Integers    ${va}    ${expected}
    [Return]    ${va}


# Keyword: Read value from Modbus simulator and check value
# Purpose:
#   Reads data from the Modbus simulator, converts it to the correct numeric value,
#   and verifies that it matches the expected value (supports both decimal and hex).
#
# Arguments:
#   ${startaddr}        → Starting Modbus address to read from (e.g., 40001)
#   ${count}            → Number of registers or coils to read (e.g., 1 or 2)
#   ${expected}         → Expected value to compare against (supports decimal or 0x-prefixed hex)
#   ${mode}             → Modbus function type:
#                           ${1} = Coils (FC01)
#                           ${2} = Discrete Inputs (FC02)
#                           ${3} = Holding Registers (FC03)
#                           ${4} = Input Registers (FC04)
#   ${msw-lsw}=${True}  → Word order:
#                           True  = MSW to LSW (normal order)
#                           False = LSW to MSW (reverse order)
#   ${float_double}=${None} → Floating-point type:
#                           'f' = 32-bit float
#                           'd' = 64-bit double
#                           None = Integer interpretation
#   ${signed}=${False}  → Interpret as signed integer if True
#   ${single_indication}=${False} → Enables conversion for single indication types
#
# Returns:
#   ${va} → The actual numeric value read from the Modbus simulator.
#
# Notes:
#   - Automatically detects and converts hex expected values (0x...) to integers.
#   - Ensures comparison is done as integers using 'Should Be Equal As Integers'.
