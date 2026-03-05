*** Settings ***
Library           MQTTLibrary
Library           ../../../Libs/iec61850/iec61850Client.py
Library           ../../../Libs/Utils/modifyXml.py
Resource          ../../GlobalResources/Resource.robot
Resource          ../../GlobalResources/ModbusSimulatorResource.robot
Documentation     Uses MQTT as external protocol to test IEC61850 server.
...               MQTT broker runs on external system with ip EXT_DEV_IP.
...               'URL' tag for MQTT subscriber in Config.xml is replaced
...               with EXT_DEV_IP (broker IP) for tests. For Control Model
...               tests, commands are mapped to Modbus Master.

Suite Setup       Run Keywords     Install and License SyncConnect
...    AND        Pull and tag docker image from repo    ${Modbus_sim}
...    AND        Check whether Firmware is running
...    AND        Get interface name

Suite Teardown    Close all Connections    

Test Teardown     Run Keywords    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
...    AND        Check for Memory Leak
...    AND        Close all Connections
...    AND        post teardown actions


*** Variables ***
${FILES_DIR}                ${CURDIR}/../../Files/IEC61850
${MODBUS_PORT}              1515
${ethname}                  enp0s3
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
    # MQTTLibrary.Connect     ${brokerip}
    # MQTTLibrary.Publish     topic=${topic}    message=${message}
    # MQTTLibrary.Disconnect
    MQTTLibrary.Publish Single    topic=${topic}    payload=${message}    hostname=${brokerip}

Read Int32 Data From IEC61850 Server
    [Arguments]    ${ip}
    ${result}=    ReadXCBR1ModstVal    ${ip}
    [Return]   ${result}

Read Boolean Data From IEC61850 Server
    [Arguments]    ${ip}
    ${result}=    ReadXCBR1ChaMotEnastVal    ${ip}
    [Return]   ${result}

Read Float Data From IEC61850 Server
    [Arguments]    ${ip}
    ${result}=    ReadGGIO3AnInMagf    ${ip}
    [Return]   ${result}

Read Quality Data From IEC61850 Server
    [Arguments]    ${ip}
    ${result}=    ReadGGIO3AnInq    ${ip}
    [Return]   ${result}

Read Timestamp Data From IEC61850 Server
    [Arguments]    ${ip}
    ${result}=    ReadGGIO3AnInt    ${ip}
    [Return]   ${result}

Write Boolean True Direct With Normal Security To IEC61850 Server
    [Arguments]    ${ip}
    CtrlDirectNormalSecurity_XCBR1_Pos_Oper_ctlVal_true    ${ip}

Write Int32 Value 5 Direct With Normal Security To IEC61850 Server
    [Arguments]    ${ip}
    CtrlDirectNormalSecurity_GGIO2_OpCntRs_Oper_ctlVal_5    ${ip}

Write Boolean True SBO With Normal Security To IEC61850 Server
    [Arguments]    ${ip}
    CtrlSboNormalSecurity_GGIO1_SPCSO_Oper_ctlVal_true    ${ip}

Write Boolean True Direct With Enhanced Security To IEC61850 Server
    [Arguments]    ${ip}
    CtrlDirectEnhancedSecurity_XCBR1_BlkCls_Oper_ctlVal_true    ${ip}

Write Boolean True SBO With Enhanced Security To IEC61850 Server
    [Arguments]    ${ip}
    CtrlSboEnhancedSecurity_XCBR1_ChaMotEna_Oper_ctlVal_true    ${ip}

Write Int32 Value 5 SBO With Enhanced Security To IEC61850 Server
    [Arguments]    ${ip}
    CtrlSboEnhancedSecurity_GGIO2_Iscso_Oper_ctlVal_5    ${ip}

*** Test Cases ***

Iec61850Server-DataTypes-Int32
    [Documentation]    Configure analog point in MQTT subscriber and map it to
    ...    analog point of type 'INT32' in iec61850 server node. MQTT publish a sample
    ...    analog integer value and check if the INT32 point is updated in 61850 server..
    [Tags]    protocol_iec61850sx
    Modify Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_01.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_01_modified.tar.gz
    ...    xml_path=.//URL
    ...    new_value=${EXT_DEV_IP}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_01_modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    Publish Message to MQTT broker
    ...    brokerip=${EXT_DEV_IP}
    ...    topic=sub
    ...    message={"v":8}
    Sleep    2s
    ${result}=    Read Int32 Data From IEC61850 Server    ${DEV_IP}
    Should Be Equal    ${result}    ${8}

Iec61850Server-DataTypes-Boolean-True
    [Documentation]    Configure digital point in MQTT subscriber and map it to
    ...    digital point of type 'BOOLEAN' in iec61850 server node. MQTT publish
    ...    boolean 'true' value and check if the BOOLEAN point is updated in 61850 server..
    [Tags]    protocol_iec61850sx
    Modify Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_02.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_02_modified.tar.gz
    ...    xml_path=.//URL
    ...    new_value=${EXT_DEV_IP}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_02_modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    Publish Message to MQTT broker
    ...    brokerip=${EXT_DEV_IP}
    ...    topic=boolean-test-subscriber
    ...    message={"bool":true}
    Sleep    2s
    ${result}=    Read Boolean Data From IEC61850 Server    ${DEV_IP}
    Should Be Equal    '${result}'    'True'
    Set Suite Variable     ${BOOLEAN_TRUE_TEST_PASSED}    ${1}

Iec61850Server-DataTypes-Boolean-False
    [Documentation]    Configure digital point in MQTT subscriber and map it to
    ...    digital point of type 'BOOLEAN' in iec61850 server node. MQTT publish
    ...    boolean 'false' value and check if the BOOLEAN point is updated in 61850 server..
    [Tags]    protocol_iec61850sx
    Run Keyword If     ${BOOLEAN_TRUE_TEST_PASSED} == ${0}    FAIL
    Publish Message to MQTT broker
    ...    brokerip=${EXT_DEV_IP}
    ...    topic=boolean-test-subscriber
    ...    message={"bool":false}
    Sleep    2s
    ${result}=    Read Boolean Data From IEC61850 Server    ${DEV_IP}
    Should Be Equal    '${result}'    'False'

Iec61850Server-DataTypes-Float32
    [Documentation]    Configure analog point in MQTT subscriber and map it to
    ...    analog point of type 'FLOAT32' in iec61850 server node. MQTT publish a sample
    ...    analog float value and check if the FLOAT32 point is updated in 61850 server..
    [Tags]    protocol_iec61850sx
    Modify Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_04.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_04_modified.tar.gz
    ...    xml_path=.//URL
    ...    new_value=${EXT_DEV_IP}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_04_modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    Publish Message to MQTT broker
    ...    brokerip=${EXT_DEV_IP}
    ...    topic=float-test-subscriber
    ...    message={"v":5.452}
    Sleep    2s
    ${result}=    Read Float Data From IEC61850 Server    ${DEV_IP}
    Should Be Equal As Numbers    ${result}    ${5.452}     precision=3

Iec61850Server-DataTypes-Quality
    [Documentation]    Configure analog point in MQTT subscriber and map it to
    ...    analog point of type 'FLOAT32' in iec61850 server node. Read the quality tag
    ...    in 61850 server to ensure initial quality is invalid. Publish a valid analog
    ...    value using MQTT publisher and read quality flag again and check if valid.
    [Tags]    protocol_iec61850sx
    Modify Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_04.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_04_modified.tar.gz
    ...    xml_path=.//URL
    ...    new_value=${EXT_DEV_IP}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_04_modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    ${result}=    Read Quality Data From IEC61850 Server    ${DEV_IP}
    Log    Quality flag is ${result}
    Should Not Be Equal    ${result}    ${0}
    Publish Message to MQTT broker
    ...    brokerip=${EXT_DEV_IP}
    ...    topic=float-test-subscriber
    ...    message={"v":1}
    Sleep    2s
    ${result}=    Read Quality Data From IEC61850 Server    ${DEV_IP}
    Log    Quality flag is ${result}
    Should Be Equal    ${result}    ${0}

Iec61850Server-DataTypes-Timestamp
    [Documentation]    Configure analog point with time tag in JSON formt in MQTT subscriber and
    ...    map it to analog point of type 'FLOAT32' in iec61850 server node. Publish a valid
    ...    analog value with a time tag in epochMs using MQTT publisher. Read timestamp tag
    ...    of the analog point in 61850 server and check if it matches with the timestamp
    ...    in the published JSON message.
    [Tags]    protocol_iec61850sx
    Modify Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_05.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_05_modified.tar.gz
    ...    xml_path=.//URL
    ...    new_value=${EXT_DEV_IP}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_05_modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    Publish Message to MQTT broker
    ...    brokerip=${EXT_DEV_IP}
    ...    topic=float-test-subscriber
    ...    message={"v":43.4,"t":1595247779000}
    Sleep    2s
    ${result}=    Read Timestamp Data From IEC61850 Server    ${DEV_IP}
    Log    Timestamp is ${result}
    Should Be Equal    ${result}    ${1595247779000}

Iec61850Server-ControlDirection-DirectWithNormalSecurity-Boolean
    [Documentation]    Configure modbusmx digital output point (Single command, force single coil)
    ...    and map it to iec61850 server node. Also configure same point of modbus simulator
    ...    as digital input point (read single coil), enable event, and map it to MQTT publisher.
    ...    Issue direct control of value 'True' to iec61850 server node and verify that modbus
    ...    simulator has coil value changed, by receiving a MQTT message with value 'True'.
    [Tags]    protocol_iec61850sx
    [Teardown]   Run Keywords    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...  AND     MQTTLibrary.Unsubscribe   topic=control-direct-boolean-test
    ...  AND     MQTTLibrary.Disconnect
    ...  AND     stop modbus simulator
    ...  AND     Check for Memory Leak
    ...  AND     Close all Connections
    ...  AND     post teardown actions
    ${xmlpath_newvalue_pairs}=    Create Dictionary
    ...    .//URL=${EXT_DEV_IP}
    ...    CONFIGURATION/Channel/Node/NPRM/IP=${EXT_DEV_IP}
    ...    CONFIGURATION/Channel/Node/NPRM/PN=${MODBUS_PORT}
    Modify Multiple Tags in Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel1-digital.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel1-digital-modified.tar.gz
    ...    xmlpath_value_dict=${xmlpath_newvalue_pairs}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel1-digital-modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    Start Modbus Simulator in Simulator System
    Wait For Modbus Master Connection
    Sleep    2s
    MQTTLibrary.Connect    ${EXT_DEV_IP}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=control-direct-boolean-test  qos=${1}  timeout=${0}    limit=${1}
    Write Boolean True Direct With Normal Security To IEC61850 Server    ${DEV_IP}
    Wait Until Keyword Succeeds    5x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${JSON}=    Convert String To JSON    ${recvdMsg}[0]
    ${value}=    Get Value From Json    ${JSON}    value
    Should Be Equal    '${value}[0]'    'True'

Iec61850Server-ControlDirection-DirectWithNormalSecurity-Int32
    [Documentation]    Configure modbusmx analog output point (Analog Output command, force single register)
    ...    and map it to iec61850 server node. Also configure same point of modbus simulator
    ...    as analog input point (read single register) and map it to MQTT publisher.
    ...    Issue direct control of value '5' to iec61850 server node and verify that modbus
    ...    simulator has register value changed, by receiving a MQTT message with value '5'.
    [Tags]    protocol_iec61850sx
    [Teardown]   Run Keywords    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...  AND     MQTTLibrary.Unsubscribe   opic=control-direct-int32-test
    ...  AND     MQTTLibrary.Disconnect
    ...  AND     stop modbus simulator
    ...  AND     Check for Memory Leak
    ...  AND     Close all Connections
    ...  AND     post teardown actions
    ${xmlpath_newvalue_pairs}=    Create Dictionary
    ...    .//URL=${EXT_DEV_IP}
    ...    CONFIGURATION/Channel/Node/NPRM/IP=${EXT_DEV_IP}
    ...    CONFIGURATION/Channel/Node/NPRM/PN=${MODBUS_PORT}
    Modify Multiple Tags in Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel1-analog.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel1-analog-modified.tar.gz
    ...    xmlpath_value_dict=${xmlpath_newvalue_pairs}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel1-analog-modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    Start Modbus Simulator in Simulator System
    Wait For Modbus Master Connection
    Sleep    2s
    MQTTLibrary.Connect    ${EXT_DEV_IP}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=control-direct-int32-test  qos=${1}  timeout=${0}    limit=${1}
    Write Int32 Value 5 Direct With Normal Security To IEC61850 Server    ${DEV_IP}
    Wait Until Keyword Succeeds    5x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${JSON}=    Convert String To JSON    ${recvdMsg}[0]
    ${value}=    Get Value From Json    ${JSON}    value
    Should Be Equal    '${value}[0]'    '5'

Iec61850Server-ControlDirection-SboWithNormalSecurity-Boolean
    [Documentation]    Configure modbusmx digital output point (Single command, force single coil)
    ...    and map it to iec61850 server node. Also configure same point of modbus simulator
    ...    as digital input point (read single coil), enable event, and map it to MQTT publisher.
    ...    Issue SBO control of value 'True' to iec61850 server node and verify that modbus
    ...    simulator has coil value changed, by receiving a MQTT message with value 'True'.
    [Tags]    protocol_iec61850sx
    [Teardown]   Run Keywords    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...  AND     MQTTLibrary.Unsubscribe   topic=control-model-test
    ...  AND     MQTTLibrary.Disconnect
    ...  AND     stop modbus simulator
    ...  AND     Check for Memory Leak
    ...  AND     Close all Connections
    ...  AND     post teardown actions
    ${xmlpath_newvalue_pairs}=    Create Dictionary
    ...    .//URL=${EXT_DEV_IP}
    ...    CONFIGURATION/Channel/Node/NPRM/IP=${EXT_DEV_IP}
    ...    CONFIGURATION/Channel/Node/NPRM/PN=${MODBUS_PORT}
    Modify Multiple Tags in Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel2-digital.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel2-digital_modified.tar.gz
    ...    xmlpath_value_dict=${xmlpath_newvalue_pairs}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel2-digital_modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    Start Modbus Simulator in Simulator System
    Wait For Modbus Master Connection
    Sleep    2s
    MQTTLibrary.Connect    ${EXT_DEV_IP}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=control-model-test  qos=${1}  timeout=${0}    limit=${1}
    Write Boolean True SBO With Normal Security To IEC61850 Server    ${DEV_IP}
    Wait Until Keyword Succeeds    5x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${JSON}=    Convert String To JSON    ${recvdMsg}[0]
    ${value}=    Get Value From Json    ${JSON}    value
    Should Be Equal    '${value}[0]'    'True'

Iec61850Server-ControlDirection-DirectWithEnhancedSecurity-Boolean
    [Documentation]    Configure modbusmx digital output point (Single command, force single coil)
    ...    and map it to iec61850 server node. Also configure same point of modbus simulator
    ...    as digital input point (read single coil), enable event, and map it to MQTT publisher.
    ...    Issue value 'True' (ctrl model3) to iec61850 server node and verify that modbus
    ...    simulator has coil value changed, by receiving a MQTT message with value 'True'.
    [Tags]    protocol_iec61850sx
    [Teardown]   Run Keywords    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...  AND     MQTTLibrary.Unsubscribe   topic=controlmodel3-boolean-test
    ...  AND     MQTTLibrary.Disconnect
    ...  AND     stop modbus simulator
    ...  AND     Check for Memory Leak
    ...  AND     Close all Connections
    ...  AND     post teardown actions
    ${xmlpath_newvalue_pairs}=    Create Dictionary
    ...    .//URL=${EXT_DEV_IP}
    ...    CONFIGURATION/Channel/Node/NPRM/IP=${EXT_DEV_IP}
    ...    CONFIGURATION/Channel/Node/NPRM/PN=${MODBUS_PORT}
    Modify Multiple Tags in Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel3-digital.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel3-digital-modified.tar.gz
    ...    xmlpath_value_dict=${xmlpath_newvalue_pairs}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel3-digital-modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    Start Modbus Simulator in Simulator System
    Wait For Modbus Master Connection
    Sleep    2s
    MQTTLibrary.Connect    ${EXT_DEV_IP}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=controlmodel3-boolean-test  qos=${1}  timeout=${0}    limit=${1}
    Write Boolean True Direct With Enhanced Security To IEC61850 Server    ${DEV_IP}
    Wait Until Keyword Succeeds    5x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${JSON}=    Convert String To JSON    ${recvdMsg}[0]
    ${value}=    Get Value From Json    ${JSON}    value
    Should Be Equal    '${value}[0]'    'True'

Iec61850Server-ControlDirection-SboWithEnhancedSecurity-Boolean
    [Documentation]    Configure modbusmx digital output point (Single command, force single coil)
    ...    and map it to iec61850 server node. Also configure same point of modbus simulator
    ...    as digital input point (read single coil), enable event, and map it to MQTT publisher.
    ...    Issue value 'True' (ctrl model4) to iec61850 server node and verify that modbus
    ...    simulator has coil value changed, by receiving a MQTT message with value 'True'.
    [Tags]    protocol_iec61850sx
    [Teardown]   Run Keywords    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...  AND     MQTTLibrary.Unsubscribe   topic=controlmodel4-boolean-test
    ...  AND     MQTTLibrary.Disconnect
    ...  AND     stop modbus simulator
    ...  AND     Check for Memory Leak
    ...  AND     Close all Connections
    ...  AND     post teardown actions
    ${xmlpath_newvalue_pairs}=    Create Dictionary
    ...    .//URL=${EXT_DEV_IP}
    ...    CONFIGURATION/Channel/Node/NPRM/IP=${EXT_DEV_IP}
    ...    CONFIGURATION/Channel/Node/NPRM/PN=${MODBUS_PORT}
    Modify Multiple Tags in Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel4-digital.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel4-digital-modified.tar.gz
    ...    xmlpath_value_dict=${xmlpath_newvalue_pairs}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel4-digital-modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    Start Modbus Simulator in Simulator System
    Wait For Modbus Master Connection
    Sleep    2s
    MQTTLibrary.Connect    ${EXT_DEV_IP}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=controlmodel4-boolean-test  qos=${1}  timeout=${0}    limit=${1}
    Write Boolean True SBO With Enhanced Security To IEC61850 Server    ${DEV_IP}
    Wait Until Keyword Succeeds    5x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${JSON}=    Convert String To JSON    ${recvdMsg}[0]
    ${value}=    Get Value From Json    ${JSON}    value
    Should Be Equal    '${value}[0]'    'True'


Iec61850Server-ControlDirection-SboWithEnhancedSecurity-Int32
    [Documentation]    Configure modbusmx analog output point (Analog Output command, force single register)
    ...    and map it to iec61850 server node. Also configure same point of modbus simulator
    ...    as analog input point (read single register) and map it to MQTT publisher.
    ...    Issue sbo-enhancedsecurity control of value '5' to iec61850 server node and verify that modbus
    ...    simulator has register value changed, by receiving a MQTT message with value '5'.
    [Tags]    protocol_iec61850sx
    [Teardown]   Run Keywords    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ...  AND     MQTTLibrary.Unsubscribe   topic=controlmodel4-analog-test
    ...  AND     MQTTLibrary.Disconnect
    ...  AND     stop modbus simulator
    ...  AND     Check for Memory Leak
    ...  AND     Close all Connections
    ...  AND     post teardown actions
    ${xmlpath_newvalue_pairs}=    Create Dictionary
    ...    .//URL=${EXT_DEV_IP}
    ...    CONFIGURATION/Channel/Node/NPRM/IP=${EXT_DEV_IP}
    ...    CONFIGURATION/Channel/Node/NPRM/PN=${MODBUS_PORT}
    Modify Multiple Tags in Configuration Wrapper
    ...    src_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel4-analog.tar.gz
    ...    dest_config_wrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel4-analog-modified.tar.gz
    ...    xmlpath_value_dict=${xmlpath_newvalue_pairs}
    ...    ifacename=${ethname}
    Configure SyncConnect
    ...    configwrapper=${FILES_DIR}/ConfigWrapper_61850sx_ctrlmodel4-analog-modified.tar.gz
    Wait For IEC61850 Server Initialization
    Wait For MQTT broker Connection
    Start Modbus Simulator in Simulator System
    Wait For Modbus Master Connection
    Sleep    2s
    MQTTLibrary.Connect    ${EXT_DEV_IP}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=controlmodel4-analog-test  qos=${1}  timeout=${0}    limit=${1}
    Write Int32 Value 5 SBO With Enhanced Security To IEC61850 Server    ${DEV_IP}
    Wait Until Keyword Succeeds    5x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${JSON}=    Convert String To JSON    ${recvdMsg}[0]
    ${value}=    Get Value From Json    ${JSON}    value
    Should Be Equal    '${value}[0]'    '5'