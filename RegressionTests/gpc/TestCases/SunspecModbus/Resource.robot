*** Settings ***
Library                 JSONLibrary
Library                 ../../../Libs/Utils/sunspec_utils.py
Library                 ../../../Libs/DNP_master_and_mqtt_subscriber.py
Library                 ../../../Libs/Config_Gen/xmlConfigGen.py
Library                 RequestsLibrary
Library                 MQTTLibrary
Library                 Collections
Library                 String
Library                 OperatingSystem
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Resource                ../../GlobalResources/OPCUASimulatorResource.robot
Resource                ../IEEE2030.5/Resource.robot

*** Variables ***
${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
${DNPport}                          ${20000}
${waitTime}                         5m

*** Keywords ***
# fetch log and check Leak
#     Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
#     Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
#     Stop_Traff_Monitor
#     Check for Memory Leak
    
fetch log and check Leak any
    Log communication log    ${dev_ip}    5683
    Log_Traff_Monitor    ${1}    ${2}
    Stop_Traff_Monitor
    Check for Memory Leak


verify models
    [Arguments]    ${recvdMsg}
    ${model_list}=    get_all_models    ${DEV_IP}    ${1502}
    FOR    ${msg}    IN    ${recvdMsg}
        ${data}=    evaluate    json.loads('''${msg}''')    json
        ${model}=    Get From Dictionary    ${data}    modelid
        Run Keyword And Continue On Failure    Should Contain Any   ${msg}    @{model_list}
        Remove Values From List    ${model_list}    ${model}
        Exit For Loop If    '@{model_list}' == '@{EMPTY}'
    END
verify values
    [Arguments]    ${recvdMsg}
    FOR    ${msg}    IN    @{recvdMsg}
        log    ${msg}
        ${data}=    evaluate    json.loads('''${msg}''')    json
        ${model}=    Get From Dictionary    ${data}    modelid
        ${point}=    Get From Dictionary    ${data}    point
        ${block}=    Get From Dictionary    ${data}    block
        ${type}=    Get From Dictionary    ${data}    type
        ${blockNumber}=    Evaluate    $data.get("blocknumber", ${0})
        ${instanceid}=    Evaluate    $data.get("instanceid", ${0})
        ${recevdvalue}=    Get From Dictionary    ${data}    value
        ${actualvalue}=    get_value_from_config    ${model}    ${point}    ${block}    ${blockNumber}    ${instanceid}
        ${recevdvalue}=    Convert To Number    ${recevdvalue}    6
        ${actualvalue}=    Convert To Number    ${actualvalue}    6
        log    ${recevdvalue}
        log    ${actualvalue}
        ${result1}=    Run Keyword If    ${recevdvalue}==${actualvalue}    set variable    passed
    ...    ELSE    set variable    failed
        ${diff_value}=    Evaluate    (${100000} * abs(${actualvalue}-${recevdvalue}))
        ${result2}=    Run Keyword If    ${diff_value} < ${5}      set variable    passed
    ...    ELSE    set variable    failed
        ${result}=    Evaluate    '${result1}'=='failed' and '${result2}'=='failed'
        Run Keyword And Continue On Failure    Run Keyword if    ${result}    Fail    msg=${actualvalue} != ${recevdvalue}
    END
        # Run Keyword And Continue On Failure    Should be equal as Numbers    ${recevdvalue}    ${actualvalue}
    # \    ${diff_value}=    Evaluate    (${0.000001} >= abs(${actualvalue}-${recevdvalue}))
    #\    Run Keyword And Continue On Failure    Run Keyword if    ${diff_value}     Fail    msg=${actualvalue} != ${recevdvalue}

verify bitstring values
    [Arguments]    ${recvdMsg}      ${analogvalue}
    FOR    ${msg}    IN    @{recvdMsg}
        log    ${msg}
        ${data}=    evaluate    json.loads('''${msg}''')    json
        ${bitposition}=    Get From Dictionary    ${data}    bitposition
        ${recevdvalue}=    Get From Dictionary    ${data}    value
        ${bitvalue}=    Run Keyword if   ${bitposition} != ${-1}         check_nth_bit      ${analogvalue}     ${bitposition}
        Run Keyword And Continue On Failure    Run Keyword if    ${bitposition} == ${-1}       Should be equal as Numbers   ${recevdvalue}     ${analogvalue}
         ...    ELSE        Should Be Equal As Strings      ${recevdvalue}      ${bitvalue}           ignore_case=true
    END

verify all nodes
    [Arguments]    ${recvdMsg}
    ${nodelist}=    Create List    ${1}    ${2}    ${3}
    FOR    ${msg}    IN    @{recvdMsg}
        log    ${msg}
        ${data}=    evaluate    json.loads('''${msg}''')    json
        ${node}=    Get From Dictionary    ${data}    node
        Remove Values From List    ${nodelist}    ${node}
        log    ${nodelist}
    END
    Should Be Empty    ${nodelist}    msg=Nodes ${nodelist} did not respond

Send dnp frame to slave and Subscribe
    [Arguments]    ${customframe}    ${expectedvalue}    ${s_topic}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${s_topic}  qos=${0}  timeout=${0}    limit=${0}
    ${DNP_error}=    send_DNP_command    ${DEV_IP}    ${DNPport}    custom    ${customframe}
    ${recvdMsg}=    MQTTLibrary.listen    ${s_topic}    timeout=${10}    limit=${1}
    Log    ${recvdMsg}
    Log    ${DNP_error}
    Should Be Equal    ${DNP_error}    ${1}    msg=DNP error
    Length Should Be    ${recvdMsg}    ${1}    msg=message is empty
    ${data}=    evaluate    json.loads('''${recvdMsg}[0]''')    json
    Should be Equal as Numbers    ${expectedvalue}    ${data}[value]    msg=received value ${data}[value] not equal to ${expectedvalue}
    [Teardown]    MQTTLibrary.Unsubscribe    ${s_topic}

verify value
    [Arguments]    ${recvdMsg}    ${val}    ${tagvalue}
    log    ${recvdMsg}
    ${data}=    evaluate    json.loads('''${recvdMsg}''')    json
    ${recevdvalue}=    Get From Dictionary    ${data}    ${tagvalue}
    Should be equal   ${recevdvalue}    ${val}    msg=received value ${recevdvalue} not equal to expected value ${val}

Subscribe to a topic in background
    [Arguments]    ${tpoic}
    Set Test Variable    ${receivedMessage}
    ${receivedMessage}=    MQTTLibrary.Subscribe    topic=${topic}  qos=${0}  timeout=${0}    limit=${1}

verify diagnostic point when simulator disconnected
    ${diagmsg}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher5/diag  qos=${0}  timeout=${0}    limit=${1}
    ${analogmsg}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher5/analog  qos=${0}  timeout=${0}    limit=${1}
    stop sunspec simulator
    sleep    5s
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${diagmsg}
    verify value    ${diagmsg}[0]    ${false}    diagnostic point
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${analogmsg}
    verify value    ${analogmsg}[0]    ${0x2080}    quality
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    sunspec/Publisher5/diag
    ...    AND    MQTTLibrary.Unsubscribe    sunspec/Publisher5/analog

verify diagnostic point when simulator connected
    ${diagmsg1}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher5/diag  qos=${0}  timeout=${0}    limit=${1}
    ${analogmsg1}=    MQTTLibrary.Subscribe    topic=sunspec/Publisher5/analog  qos=${0}  timeout=${0}    limit=${1}
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${diagmsg1}
    verify value    ${diagmsg1}[0]    ${true}    diagnostic point
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${analogmsg1}
    verify value    ${analogmsg1}[0]    ${0}    quality
    [Teardown]    Run Keywords    MQTTLibrary.Unsubscribe    sunspec/Publisher5/diag
    ...    AND    MQTTLibrary.Unsubscribe    sunspec/Publisher5/analog

create ${noOfEvents} events every ${sleepTime} with value ${initvalue} for point ${modelid} ${point} ${blocktype} ${blocknumber}
    ${val}=    set Variable    ${initvalue}
    FOR    ${i}    IN RANGE   ${noOfEvents}
        ${val}=   Evaluate    ${val}+${i}+${1}
        ${valhex}=    Convert To Hex    ${val}    length=4
        change value in simulator    ${modelid}    ${point}    ${blocktype}    ${blocknumber}    ${valhex}
        Sleep    ${sleepTime}
    END
verify event is not getting generated
    [Arguments]    ${topic}      ${modelid}    ${point}    ${blocktype}    ${blocknumber}    ${val1}
    ${val}=    set Variable    ${val1}
    ${valhex}=    Convert To Hex    ${val}    length=4
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${topic}  qos=${0}  timeout=${0}    limit=${1}
    change value in simulator    ${modelid}    ${point}    ${blocktype}    ${blocknumber}    ${valhex}
    Sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Should Be Empty    ${recvdMsg}
    [Teardown]    MQTTLibrary.Unsubscribe    ${topic}

unsupported value check
    [Arguments]    ${topic}      ${modelid}    ${point}    ${blocktype}    ${blocknumber}    ${val1}   ${hexlen}
    ${val}=    set Variable    ${val1}
    ${valhex}=    Convert To Hex    ${val}    length=${hexlen}
    #Sleep   2s
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${topic}  qos=${0}  timeout=${0}    limit=${1}
    change value in simulator    ${modelid}    ${point}    ${blocktype}    ${blocknumber}    ${valhex}
    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty    ${recvdMsg}
    verify value    ${recvdMsg}[0]    ${128}    Quality
    [Teardown]    MQTTLibrary.Unsubscribe    ${topic}

Set broker ip and sunspec ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${sunspec_simulator_ip}    Type    IP
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set opcua ip and sunspec ip in configuration file
    [Arguments]    ${configfilelocation}    ${node_number}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    EPURL    opc.tcp://${OPCUA_simulator_ip}:${OPCUA_simulator_server_port}${OPCUA_server_epurl}
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${sunspec_simulator_ip}    Type    IP    Node    DisplayName    ${node_number}
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}
