*** Settings ***
# Suite Setup       Run Keywords    Install and License SyncConnect
# ...               AND    Check whether Firmware is running    #AND    Setup And Run Mosquitto    #AND    Check and Install Mosquitto
Resource          ../../GlobalResources/Resource.robot
Resource          mqttPeerResource.robot

Suite Setup       Run Keywords     Install and License SyncConnect
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Check whether Firmware is running
...    AND    Configuration_download

Suite Teardown    Close all connections

Test Teardown     Run Keywords    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
...    AND        Check for Memory Leak
...    AND        post teardown actions

*** Variables ***
${DEV_IP}         192.168.100.39
${PORT}           5683
${USERNAME}       user
${PASSWORD}       kalki
${msg}            {"GENPOINT": [{"Gateway PointId": 1,"Tag Id": "xyz","Value": 100.0,"Time": 1569487883,"Quality": 128,"Event": true,"Alias Name": "Source data point Alias Name","Description": "This is a published point description"}]}
${DNPport}        ${20000}
${broker_address}    ${EXT_DEV_IP}
${broker_port}    ${1883}
${sub_topic}      SyncConnect/Publisher1
${pointer}        /GENPOINT/0/Gateway PointId

*** Keywords ***

Configuration_download
    Set Broker IP And Download Configuration    ${TestFilesCommonDir}/MQTT/DNP_mqtt.xml
    #Download Config Bundle    DNPSlave_to_MQTT_publisher.tar.gz
    Apply Configuration
    Check whether process port listening    sgl.hex    port=20000

*** Test Cases ***

Send_DNP_binary_output_command_and_subscribe_for_mqtt_message
    [Documentation]    = AT-GPC-MqttDNPTest-1 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    [Setup]   Check whether process port established    sgl.hex    1883
    ${output}=    send dnp frame to slave    ${DEV_IP}    ${DNPport}    1    ${broker_address}    ${broker_port}
    ...    ${sub_topic}    # DNP binary output command
    BuiltIn.Set Suite Variable    ${output}
    Should Not Be Equal    ${output}    ${None}

Gateway_point_id_check-Boolean
    [Documentation]    = AT-GPC-MqttDNPTest-2 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Gateway PointId]
    Should be Equal    ${output}[GENPOINT][0][Gateway PointId]    ${19}

Tag_id_check-Boolean
    [Documentation]    = AT-GPC-MqttDNPTest-3 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Tag Id]
    Should be Equal    ${output}[GENPOINT][0][Tag Id]    common1

Value_check-Boolean
    [Documentation]    = AT-GPC-MqttDNPTest-4 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Value]
    Should be Equal    ${output}[GENPOINT][0][Value]    ${True}

Time_check-Boolean
    [Documentation]    = AT-GPC-MqttDNPTest-5 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Time]
    Should Not be Equal    ${output}[GENPOINT][0][Time]    ${EMPTY}

Quality_check-Boolean
    [Documentation]    = AT-GPC-MqttDNPTest-6 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Quality]
    Should be Equal    ${output}[GENPOINT][0][Quality]    ${0}

Event_check-Boolean
    [Documentation]    = AT-GPC-MqttDNPTest-7 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Event]
    Should be Equal    ${output}[GENPOINT][0][Event]    ${True}

Alias_name-Boolean
    [Documentation]    = AT-GPC-MqttDNPTest-8 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Alias Name]
    Should be Equal    ${output}[GENPOINT][0][Alias Name]    CH3N3PR19

Description_check-Boolean
    [Documentation]    = AT-GPC-MqttDNPTest-9 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Description]
    Should be Equal    ${output}[GENPOINT][0][Description]    station1

Send_DNP_analog_output_command_and_subscribe_for_mqtt_message
    [Documentation]    = AT-GPC-MqttDNPTest-10 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    [Setup]   Check whether process port established    sgl.hex    1883
    ${output}=    send dnp frame to slave    ${DEV_IP}    ${DNPport}    2    ${broker_address}    ${broker_port}
    ...    ${sub_topic}    # DNP binary output command
    BuiltIn.Set Suite Variable    ${output}
    Should Not Be Equal    ${output}    ${None}

Gateway_point_id_check-Number
    [Documentation]    = AT-GPC-MqttDNPTest-11 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Gateway PointId]
    Should be Equal    ${output}[GENPOINT][0][Gateway PointId]    ${17}

Tag_id_check-Number
    [Documentation]    = AT-GPC-MqttDNPTest-12 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Tag Id]
    Should be Equal    ${output}[GENPOINT][0][Tag Id]    common2

Value_check-Number
    [Documentation]    = AT-GPC-MqttDNPTest-13 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Value]
    Should be Equal    ${output}[GENPOINT][0][Value]    ${10}

Time_check-Number
    [Documentation]    = AT-GPC-MqttDNPTest-14 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Time]
    Should Not be Equal    ${output}[GENPOINT][0][Time]    ${EMPTY}

Quality_check-Number
    [Documentation]    = AT-GPC-MqttDNPTest-15 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Quality]
    Should be Equal    ${output}[GENPOINT][0][Quality]    ${0}

Event_check-Number
    [Documentation]    = AT-GPC-MqttDNPTest-16 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Event]
    Should be Equal    ${output}[GENPOINT][0][Event]    ${True}

Alias_name_check-Number
    [Documentation]    = AT-GPC-MqttDNPTest-17 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Alias Name]
    Should be Equal    ${output}[GENPOINT][0][Alias Name]    CH3N3PR17

Description_check-Number
    [Documentation]    = AT-GPC-MqttDNPTest-18 =
    [Tags]    template_all    template_mqttpx_dnp3sx
    Log Many    ${output}[GENPOINT][0][Description]
    Should be Equal    ${output}[GENPOINT][0][Description]    station1
