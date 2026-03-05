*** Settings ***
Resource                ../../GlobalResources/OPCUASimulatorResource.robot
Resource                ../IEEE2030.5/Resource.robot
Resource                ../../../fs/GlobalResources/Resource.robot
Resource                ../../GlobalResources/PortForwarder.robot

*** Variables ***
${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
${OPCUA_File_DIR}                   ${TestFilesCommonDir}/OPCUA
${OPCUA_SCTConf_DIR}                ${OPCUA_File_DIR}/sct_configuration
${OPCUA_Nodeset_DIR}                ${OPCUA_File_DIR}/nodesets

*** Keywords ***
Set broker ip and OPCUA ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    EPURL    opc.tcp://${OPCUA_simulator_ip}:${OPCUA_simulator_server_port}${OPCUA_server_epurl}
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

Set OPCUA ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    EPURL    opc.tcp://${OPCUA_simulator_ip}:${OPCUA_simulator_server_port}${OPCUA_server_epurl}
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

Set broker ip and OPCUA ip and custom port in configuration file
    [Arguments]    ${configfilelocation}    ${custom_port}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    EPURL    opc.tcp://${OPCUA_simulator_ip}:${custom_port}${OPCUA_server_epurl}
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

Set OPCUA ip and custom port in configuration file
    [Arguments]    ${configfilelocation}    ${custom_port}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    EPURL    opc.tcp://${OPCUA_simulator_ip}:${custom_port}${OPCUA_server_epurl}
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

Set 2030.5 ip and OPCUA ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    EPURL    opc.tcp://${OPCUA_simulator_ip}:${OPCUA_simulator_server_port}${OPCUA_server_epurl}
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

fetch opcua and gpc logs also check Leak
    # Get OPCUA Log
    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
    Stop_Traff_Monitor
    Check for Memory Leak

fetch opcua and gpc logs also check Leak any
    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    Log_Traff_Monitor    ${1}    ${2}
    Stop_Traff_Monitor
    Check for Memory Leak


Get recevdvalue value
    [Arguments]    ${recvdMsg}    ${tagId}    ${desc}
    FOR    ${msg}    IN    @{recvdMsg}
        ${msg}=    evaluate    json.loads('''${msg}''')    json
        ${GENPOINT}=    Get From Dictionary    ${msg}    GENPOINT
        ${msg_tagid}=    Get From Dictionary    ${GENPOINT}[0]    Tag Id
        ${msg_desc}=    Get From Dictionary    ${GENPOINT}[0]    Description
        ${msg_val}=    Get From Dictionary    ${GENPOINT}[0]    Value
        ${qulty_val}=    Get From Dictionary    ${GENPOINT}[0]    Quality
        Return From Keyword If    '${tagId}'=='${msg_tagid}' and '${desc}'=='${msg_desc}' and '${qulty_val}'=='0'    ${msg_val}
    END

Check recevdvalue value
    [Arguments]    ${recvdMsg}    ${tagId}    ${desc}    ${val}
    ${recvd}=    Set Variable    ${FALSE}
    FOR    ${msg}    IN    @{recvdMsg}
        ${msg}=    evaluate    json.loads('''${msg}''')    json
        ${GENPOINT}=    Get From Dictionary    ${msg}    GENPOINT
        ${msg_tagid}=    Get From Dictionary    ${GENPOINT}[0]    Tag Id
        ${msg_desc}=    Get From Dictionary    ${GENPOINT}[0]    Description
        ${msg_val}=    Get From Dictionary    ${GENPOINT}[0]    Value
        ${qulty_val}=    Get From Dictionary    ${GENPOINT}[0]    Quality
        ${recvd}=    Set Variable If    '${tagId}'=='${msg_tagid}' and '${desc}'=='${msg_desc}' and '${qulty_val}'=='0' and '${val}'=='${msg_val}'    ${TRUE}    ${FALSE}
        Return From Keyword If    ${recvd}==${TRUE}    ${TRUE}
    END
    [Return]    ${FALSE}

Get recevdvalue value array
    [Arguments]    ${recvdMsg}    ${tagId}    ${desc}    ${index}
    ${ind}=    Set Variable    ${-1}
    FOR    ${msg}    IN    @{recvdMsg}
        ${msg}=    evaluate    json.loads('''${msg}''')    json
        ${GENPOINT}=    Get From Dictionary    ${msg}    GENPOINT
        ${msg_tagid}=    Get From Dictionary    ${GENPOINT}[0]    Tag Id
        ${msg_desc}=    Get From Dictionary    ${GENPOINT}[0]    Description
        ${msg_val}=    Get From Dictionary    ${GENPOINT}[0]    Value
        ${qulty_val}=    Get From Dictionary    ${GENPOINT}[0]    Quality
        ${ind}=    Evaluate    ${ind} + ${1}
        Return From Keyword If    '${tagId}'=='${msg_tagid}' and '${desc}'=='${msg_desc}' and '${qulty_val}'=='0' and ${ind}==${index}    ${msg_val}
    END