*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Install Application    socat
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Clear Asan Logs
...    AND    Get interface name

Test Template    model test Template
Test Teardown    Run Keywords    stop sunspec simulator
...    AND    MQTTLibrary.disconnect
...    AND    fetch log and check Leak
...    AND    fetch address sanitizer logs
Suite Teardown    Run Keywords    make bundle and download configuration    ${sunspecFilesDir}/sunspec_blankconfig.xml
...    AND    Apply configuration
...    AND    Close all connections
Default Tags        protocol_sunspecmx

*** Variables ***

*** Keywords ***

Create configuration and setup SyncConnect
    [Arguments]    @{Modelids}
    ${sunspec_custom}    ${no_of_points}    ${points_ids}=    Create_sunspec_config    ${Modelids}
    Set broker ip and sunspec ip in configuration file    ${sunspec_custom}
    make bundle and download configuration    ${test_config_file}
    [Return]    ${no_of_points}    ${points_ids}

Subscribe and wait for all points
    [Arguments]    ${no_of_points}
    MQTTLibrary.Connect    ${broker_address}
    Enable Mosquitto Broker Logging
    Log to Console    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=sunspec/modelTest  qos=${1}  timeout=${0}    limit=${no_of_points}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Check whether process port established    sgl.hex    1883
    start sunspec simulator
    configure sunspec modbus simulator tcp
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length Should Be    ${recvdMsg}    ${no_of_points}    msg=Did not receive all points
    Log to Console    UnSubscribed...
    [Teardown]    MQTTLibrary.Unsubscribe    sunspec/modelTest
    [Return]    ${recvdMsg}

Check all points present in received message
    [Arguments]    ${recvdMsg}    ${points_info}
    ${received_points_info}=    Create List
    FOR    ${msg}    IN    @{recvdMsg}
        log    ${msg}
        ${data}=    evaluate    json.loads('''${msg}''')    json
        ${model}=    Get From Dictionary    ${data}    modelid
        ${point}=    Get From Dictionary    ${data}    point
        ${block}=    Get From Dictionary    ${data}    block
        ${blockNumber}=    Evaluate    $data.get("blocknumber", ${0})
        ${received_point_info}=    Create List    ${point}    ${model}    ${block}    ${blockNumber}
        Append To List    ${received_points_info}    ${received_point_info}
    END
    log    ${points_info}
    log    ${received_points_info}
    ${diff_result}=    get_diff_List    ${received_points_info}    ${points_info}
    Run Keyword And Continue On Failure    Run Keyword if    ${diff_result}==${0}    Fail

model test Template
    [Tags]    protocol_sunspecmx
    [Arguments]    @{Modelids}
    Create configuration and setup sunspec modbus simulator    @{Modelids}
    ${no_of_points}    ${points_info}=    Create configuration and setup SyncConnect    @{Modelids}
    ${recvdMsg}=    Subscribe and wait for all points    ${no_of_points}
    Check all points present in received message    ${recvdMsg}    ${points_info}
    verify values    ${recvdMsg}

*** Test Cases ***                  Modelids
# Test models with models 1           ${1}

Test models 1 101 112 121 131          ${1}    ${101}    ${112}    ${121}    ${131}
    [Documentation]    = AT-GPC-SunspecModelTest-1 =

Test 100 series    ${101}    ${102}    ${103}
    [Documentation]    = AT-GPC-SunspecModelTest-2 =

Test 110 series    ${111}    ${112}    ${113}
    [Documentation]    = AT-GPC-SunspecModelTest-3 =

Test 120 series1    ${120}    ${121}    ${122}    ${123}    ${124}
    [Documentation]    = AT-GPC-SunspecModelTest-4 =

Test 120 series2    ${125}    ${126}    ${127}    ${128}    ${129}
    [Documentation]    = AT-GPC-SunspecModelTest-5 =

Test 130 series1    ${130}    ${131}    ${132}    ${133}    ${134}
    [Documentation]    = AT-GPC-SunspecModelTest-6 =

Test 130 series2    ${135}    ${136}    ${137}    ${138}    ${139}
    [Documentation]    = AT-GPC-SunspecModelTest-7=

Test 140 series    ${140}    ${141}    ${142}
    [Documentation]    = AT-GPC-SunspecModelTest-8 =
# All model test    ${1}    ${2}    ${3}    ${4}    ${5}    ${6}    ${7}    ${8}    ${9}    ${10}    ${11}    ${12}    ${13}    ${14}    ${15}    ${16}    ${17}    ${101}    ${102}    ${103}    ${111}    ${112}    ${113}    ${120}    ${121}    ${122}    ${123}    ${124}    ${125}    ${126}    ${127}    ${128}    ${129}    ${130}    ${131}    ${132}    ${133}    ${134}    ${135}    ${136}    ${137}    ${138}    ${139}    ${140}    ${141}    ${142}    ${201}    ${202}    ${203}    ${204}    ${211}    ${212}    ${213}    ${214}    ${220}    ${302}    ${306}    ${401}    ${402}    ${403}    ${404}    ${501}    ${502}    ${601}    ${801}    ${802}    ${803}    ${804}    ${805}    ${806}    ${807}    ${808}    ${809}    ${63002}    ${64001}    ${64020}    ${64101}    ${64110}    ${64111}    ${64112}

Test 700 series1    ${701}    ${707}
    [Documentation]    = AT-GPC-SunspecModelTest-9 =

