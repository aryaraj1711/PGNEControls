*** Settings ***
Library           MQTTLibrary
Library           ../../../Libs/iec61850/iec61850Client.py
Library           ../../../Libs/Utils/modifyXml.py
Resource          ../../GlobalResources/Resource.robot
Resource          ../../GlobalResources/ModbusSimulatorResource.robot
Documentation     Uses MQTT as external protocol to test IEC61850 server.
...               MQTT broker runs on external system with ip EXT_DEV_IP.
...               'URL' tag for MQTT subscriber in Config.xml is replaced
...               with EXT_DEV_IP (broker IP) for tests.

Suite Setup       Run Keywords     Install and License SyncConnect
...    AND    Pull and tag docker image from repo    ${Modbus_sim}
...    AND    Check whether Firmware is running

Test Teardown     Run Keywords    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
...    AND    Check for Memory Leak


*** Variables ***
${FILES_DIR}                ${CURDIR}/../../Files/IEC61850
${MODBUS_PORT}              1515

*** Keywords ***

Configure SyncConnect
    [Arguments]    ${configwrapper}
    Download and Apply Configuration From Path    ${configwrapper}

Wait For IEC61850 Server Initialization
    Check whether process port listening    sgl.hex    102

Wait For MQTT broker Connection
    Check whether process port established    sgl.hex    1883

Wait For Modbus Master Connection
     Check whether process port established    sgl.hex    ${MODBUS_PORT}

Start Modbus Simulator in Simulator System
    # setup modbus simulator
    start modbus simulator
    configure modbus simulator    /opt/modsim-coil0-false.json    1515
    # ...    modbusConfig=${FILES_DIR}/modsim-coil0-false.json
    # ...    sim_port=${MODBUS_PORT}
  
Publish Message to MQTT broker
    [Arguments]    ${brokerip}    ${topic}    ${message}
    MQTTLibrary.Connect     ${brokerip}
    MQTTLibrary.Publish     topic=${topic}    message=${message}
    MQTTLibrary.Disconnect


*** Test Cases ***
Iec61850Server-BufferedReport-Int32
    [Documentation]    Configure analog point in MQTT subscriber and map it to
    ...    analog point of type 'INT32' in iec61850 server node. MQTT publish a sample
    ...    analog integer value and check if the Buffered Report is sent by 61850 server..
    [Tags]    protocol_iec61850sx    not_ready
    Modify Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_Report01.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_Report01_modified.tar.gz
    ...    xml_path=.//URL
    ...    new_value=${EXT_DEV_IP}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_Report01_modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    enableBufferedReport    ${DEV_IP}
    Publish Message to MQTT broker
    ...    brokerip=${EXT_DEV_IP}
    ...    topic=sub
    ...    message={"iscso":8}
    Sleep    10s
    ${result}=    CheckForReportData    ${8}    INT32
    disableEnabledReport
    Should Be Equal    '${result}'    'True'


Iec61850Server-BufferedReport-Boolean-True
    [Documentation]    Configure digital point in MQTT subscriber and map it to
    ...    digital point of type 'BOOLEAN' in iec61850 server node. MQTT publish
    ...    boolean 'true' value and check if the BOOLEAN point is updated in 61850 server..
    [Tags]    protocol_iec61850sx    not_ready
    Modify Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_Report01.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_Report01_modified.tar.gz
    ...    xml_path=.//URL
    ...    new_value=${EXT_DEV_IP}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_Report01_modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    enableBufferedReport    ${DEV_IP}   
    Publish Message to MQTT broker
    ...    brokerip=${EXT_DEV_IP}
    ...    topic=boolean-test-subscriber
    ...    message={"spcso":true}
    Sleep    10s
    ${result}=   CheckForReportData    TRUE     BOOL
    disableEnabledReport
    Should Be Equal    '${result}'    'True'

Iec61850Server-BufferedReport-Float32
    [Documentation]    Configure analog point in MQTT subscriber and map it to
    ...    analog point of type 'FLOAT32' in iec61850 server node. MQTT publish a sample
    ...    analog float value and check if the FLOAT32 point is updated in 61850 server..
    [Tags]    protocol_iec61850sx    not_ready
    Modify Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_Report01.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_Report01_modified.tar.gz
    ...    xml_path=.//URL
    ...    new_value=${EXT_DEV_IP}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_Report01_modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    enableBufferedReport    ${DEV_IP}
    Publish Message to MQTT broker
    ...    brokerip=${EXT_DEV_IP}
    ...    topic=float-test-subscriber
    ...    message={"aninf":5.452}
    Sleep    10s
    ${result}=    CheckForReportData    ${5.452}    FLOAT
    disableEnabledReport
    Should Be Equal    '${result}'    'True'

Iec61850Server-UnBufferedReport-Int32
    [Documentation]    Configure analog point in MQTT subscriber and map it to
    ...    analog point of type 'INT32' in iec61850 server node. MQTT publish a sample
    ...    analog integer value and check if the Buffered Report is sent by 61850 server..
    [Tags]    protocol_iec61850sx    not_ready
    Modify Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_Report01.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_Report01_modified.tar.gz
    ...    xml_path=.//URL
    ...    new_value=${EXT_DEV_IP}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_Report01_modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    enableUnBufferedReport          ${DEV_IP}
    Publish Message to MQTT broker
    ...    brokerip=${EXT_DEV_IP}
    ...    topic=sub
    ...    message={"opcnt":8}
    Sleep    10s
    ${result}=    CheckForReportData        ${8}        INT32
    disableEnabledReport
    Should Be Equal    '${result}'    'True'

Iec61850Server-UnBufferedReport-Boolean-True
    [Documentation]    Configure digital point in MQTT subscriber and map it to
    ...    digital point of type 'BOOLEAN' in iec61850 server node. MQTT publish
    ...    boolean 'true' value and check if the BOOLEAN point is updated in 61850 server..
    [Tags]    protocol_iec61850sx    not_ready
    Modify Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_Report01.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_Report01_modified.tar.gz
    ...    xml_path=.//URL
    ...    new_value=${EXT_DEV_IP}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_Report01_modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    enableUnBufferedReport          ${DEV_IP}
    Publish Message to MQTT broker
    ...    brokerip=${EXT_DEV_IP}
    ...    topic=boolean-test-subscriber
    ...    message={"loc":true}
    Sleep    10s
    ${result}=    CheckForReportData    TRUE    BOOL
    disableEnabledReport
    Should Be Equal    '${result}'    'True'
