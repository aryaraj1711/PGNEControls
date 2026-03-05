*** Settings ***
Resource            ${EXECDIR}/gpc/GlobalResources/Resource.robot
Resource            ${EXECDIR}/gpc/GlobalResources/OPCUASimulatorResource.robot
Resource            ${EXECDIR}/gpc/GlobalResources/DNP3_M_SimulatorResource.robot
Resource            Resource.robot

Suite Setup         Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND          Check whether Firmware is running
...    AND          Pull and tag docker image from repo    ${OPCUA_simulator}
...    AND          Pull and tag docker image from repo    ${DNP3M_SIM_image_name}
...    AND          Close all connections
Suite Teardown      Run Keywords    stop OPCUA simulator
...    AND          stop DNP3M simulator
...    AND          Close all connections

# setting testcase timeout to prevent the suite from
# getting stuck, each test case will only have a max
# execution time of 5 mins. if it does not complete
# the test case fails with timeout error and proceeds
Test Timeout        300 seconds

*** Variables ***
${OPCUA_Config_NodesetImports_NamespaceTypeIndex}    ${OPCUA_SCTConf_DIR}/OPCUA_Config_NodesetImports_NamespaceTypeIndex.xml
${OPCUA_Config_AddOpcuaObject_NamespaceTypeIndex}    ${OPCUA_SCTConf_DIR}/OPCUA_Config_AddOpcuaObject_NamespaceTypeIndex.xml
${Custom_Nodeset}                                    ${OPCUA_Nodeset_DIR}/demo-model-datatypes.xml
${Expected}                                          Expected

${OPCUA_Binary_Subs_Point_Nodeid}      ${48}
${OPCUA_Binary_Cmnd_Point_Nodeid}      ${49}
${OPCUA_Binary_Read_Point_Nodeid}      ${50}

${DNP3M_Binary_Read_Point_Addres}      ${0}
${DNP3M_Binary_Cmnd_Point_Addres}      ${0}
${DNP3M_Binary_Subs_Point_Addres}      ${1}

${OPCUA_Namespace_Index}               ${2}

*** Keywords ***
Read value from DNP3M simulator and verify
    [Arguments]    ${point_type}    ${address}    ${value}

    ${data}=    DNP3M read value from DNP3M simulator    ${point_type}    ${address}
    ${data}=    Convert string to json    ${data.content}
    ${data}=    Get value from json       ${data}    $.point_details

    IF  "${data}" != "[{}]"  
        ${data}=    Get value from json    ${data}[0]    $.value   
        ${data}=    Set variable           ${data}[0]
    ELSE
        ${data}=    Set variable           ${EMPTY}
    END

    IF  "${point_type}" == "Analog"
        Set Test Variable    ${data_ret}    ${data}
        Should Be Equal As Numbers    ${data}    ${value}
    ELSE IF  "${point_type}" == "Binary"
        Set Test Variable    ${data_ret}    "${data}"
        Should Be Equal As Strings    "${data}"    ${value}
    END

Read value from OPCUA simulator and verify
    [Arguments]    ${namespace_index}    ${nodeid}    ${data_type}    ${value}
    ${data}=    Read value from OPCUA simulator    ${namespace_index}    ${nodeid}
    IF  "${data_type}" == "Analog"
        Set Test Variable    ${data_ret}    ${data}
        Should Be Equal As Numbers    ${data}    ${value}
    ELSE IF  "${data_type}" == "Binary"
        Set Test Variable    ${data_ret}    "${data}"
        Should Be Equal As Strings    "${data}"    ${value}
    END

Check DNP3 Command Status
    [Arguments]    ${address}    ${status}
    ${resp}=    DNP3M Fetch Command Response    ${address}
    Should Be Equal As Strings    ${resp.content}    ${status}
    
*** Test Cases ***
# NodesetImport Option TestCases
OpcuaClient-NamespaceTypeIndex-NodesetImport-Read
    [Tags]          protocol_opcuamx
    [Setup]         Run Keywords    start OPCUA simulator with custom nodeset    ${Custom_Nodeset}
    ...    AND      start DNP3M simulator
    ...    AND      configure DNP3M    ${DEV_IP}    ${20000}    class0123=2    # 2 seconds
    ...    AND      Set OPCUA ip in configuration file    ${OPCUA_Config_NodesetImports_NamespaceTypeIndex}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND      Apply configuration
    ...    AND      Start_Traff_Monitor    ${1}    ${2}
    [Teardown]      Run Keywords    fetch log and check leak
    ...    AND      stop OPCUA simulator
    ...    AND      stop DNP3M simulator 
    ...    AND      post teardown actions

    ${Value_Array}=      Set Variable    ${EMPTY}    # resetting suite variable
    Set Suite Variable   ${Value_Array}

    ${Value_Array}=        Create Dictionary    #Create empty dictionary 
    ${OPCUA_Datatypes}=    Create List    Float    Double    UInt16    UInt32    UInt64    Int16    Int32    Int64    Byte    SByte    Binary

    ${OPCUA_Read_NodeId_Analog}=    Evaluate    list(range(18, 28))
    ${DNP3M_Read_NodeId_Analog}=    Evaluate    list(range(00, 10))
    ${OPCUA_Read_Values_Analog}=    Evaluate    list(range(50, 60))
    ${OPCUA_Data_Type_Iterator}=    Evaluate    list(range(00, 10))
     
    ${OPCUA_Read_NodeId_Analog}=    Create List    ${OPCUA_Read_NodeId_Analog}    
    ${DNP3M_Read_NodeId_Analog}=    Create List    ${DNP3M_Read_NodeId_Analog}
    ${OPCUA_Read_Values_Analog}=    Create List    ${OPCUA_Read_Values_Analog}
    ${OPCUA_Data_Type_Iterator}=    Create List    ${OPCUA_Data_Type_Iterator}

    DNP3M connect

    Wait Until Keyword Succeeds    10x    1s    Check for port established in netstat    sgl.hex    20000
    Wait Until Keyword Succeeds    10x    1s    Check for port established in netstat    sgl.hex    4840

    FOR    ${nodeid}    ${address}    ${value}    ${iterator}    IN ZIP    @{OPCUA_Read_NodeId_Analog}    @{DNP3M_Read_NodeId_Analog}    @{OPCUA_Read_Values_Analog}    @{OPCUA_Data_Type_Iterator}
        IF  "${OPCUA_Datatypes}[${iterator}]" == "Float" or "${OPCUA_Datatypes}[${iterator}]" == "Double"
            ${value}=    Convert To Number    ${value}    1
            ${value}=    Evaluate    ${value} + 0.5
        ELSE IF    "${OPCUA_Datatypes}[${iterator}]" == "Int16" or "${OPCUA_Datatypes}[${iterator}]" == "Int32" or "${OPCUA_Datatypes}[${iterator}]" == "Int64" or "${OPCUA_Datatypes}[${iterator}]" == "SByte"
            ${value}=    Evaluate    -${value}
        END
        Write value to OPCUA simulator    ${OPCUA_Namespace_Index}    ${nodeid}    ${value}
        # keyword error is ignored, datatype error will be captured in individual testcases
        Run Keyword And Ignore Error    Wait Until Keyword Succeeds    20x    1s    Read value from DNP3M simulator and verify    Analog    ${address}    ${value}
        IF  "${OPCUA_Datatypes}[${iterator}]" == "Float" or "${OPCUA_Datatypes}[${iterator}]" == "Double"
            ${data_ret}=    Convert To Number      ${data_ret}    1    # 1 digit precision if the received value is so long like 1.9999999978
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]=${data_ret}
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]${Expected}=${value}
        ELSE
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]=${data_ret}
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]${Expected}=${value}
        END 
    END

    # Binary data Test
    # Get current value in boolean register of simulator (to avoid flip error)
    ${data}=    Read value from OPCUA simulator    2    ${OPCUA_Binary_Read_Point_Nodeid}
    IF  "${data}" == "True"
        Set Test Variable    ${bool}    "False"
    ELSE IF  "${data}" == "False"
        Set Test Variable    ${bool}    "True"
    ELSE
        Log To Console    "Invalid Binary Value in Simulator"
        Fail
    END

    # Write the flipped value to simulator
    Write value to OPCUA simulator    ${OPCUA_Namespace_Index}    ${OPCUA_Binary_Read_Point_Nodeid}    ${bool}
    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    20x    1s    Read value from DNP3M simulator and verify    Binary    ${DNP3M_Binary_Read_Point_Addres}    ${bool}
    Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${10}]=${data_ret}
    Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${10}]${Expected}=${bool}
    Set Suite Variable   ${Value_Array}
    Log                  ${Value_Array}

OpcuaClient-NamespaceTypeIndex-NodesetImport-Read-Float
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Float]        ${Value_Array}[FloatExpected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Read-Double
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Double]       ${Value_Array}[DoubleExpected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Read-UInt16
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt16]       ${Value_Array}[UInt16Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Read-UInt32
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt32]       ${Value_Array}[UInt32Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Read-UInt64
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt64]       ${Value_Array}[UInt64Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Read-Int16
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int16]        ${Value_Array}[Int16Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Read-Int32
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int32]        ${Value_Array}[Int32Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Read-Int64
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int64]        ${Value_Array}[Int64Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Read-Byte
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Byte]         ${Value_Array}[ByteExpected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Read-SByte
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[SByte]        ${Value_Array}[SByteExpected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Read-Binary
    [Tags]    protocol_opcuamx
    Should Be Equal As Strings    ${Value_Array}[Binary]       ${Value_Array}[BinaryExpected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Subscription
    [Tags]          protocol_opcuamx
    [Setup]         Run Keywords    start OPCUA simulator with custom nodeset    ${Custom_Nodeset}
    ...    AND      start DNP3M simulator
    ...    AND      configure DNP3M    ${DEV_IP}    ${20000}    enable_unsol=1
    ...    AND      Set OPCUA ip in configuration file    ${OPCUA_Config_NodesetImports_NamespaceTypeIndex}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND      Apply configuration
    ...    AND      Start_Traff_Monitor    ${1}    ${2}
    [Teardown]      Run Keywords    fetch log and check leak
    ...    AND      stop OPCUA simulator
    ...    AND      stop DNP3M simulator
    ...    AND      post teardown actions

    ${Value_Array}=      Set Variable    ${EMPTY}    # resetting suite variable
    Set Suite Variable   ${Value_Array}

    ${Value_Array}=        Create Dictionary    #Create empty dictionary 
    ${OPCUA_Datatypes}=    Create List    Float    Double    UInt16    UInt32    UInt64    Int16    Int32    Int64    Byte    SByte    Binary

    ${OPCUA_Read_NodeId_Analog}=    Evaluate    list(range(28, 38))
    ${DNP3M_Read_NodeId_Analog}=    Evaluate    list(range(10, 20))
    ${OPCUA_Read_Values_Analog}=    Evaluate    list(range(80, 90))
    ${OPCUA_Data_Type_Iterator}=    Evaluate    list(range(00, 10))
     
    ${OPCUA_Read_NodeId_Analog}=    Create List    ${OPCUA_Read_NodeId_Analog}    
    ${DNP3M_Read_NodeId_Analog}=    Create List    ${DNP3M_Read_NodeId_Analog}
    ${OPCUA_Read_Values_Analog}=    Create List    ${OPCUA_Read_Values_Analog}
    ${OPCUA_Data_Type_Iterator}=    Create List    ${OPCUA_Data_Type_Iterator}

    DNP3M connect

    Wait Until Keyword Succeeds    10x    1s    Check for port established in netstat    sgl.hex    20000
    Wait Until Keyword Succeeds    10x    1s    Check for port established in netstat    sgl.hex    4840

    FOR    ${nodeid}    ${address}    ${value}    ${iterator}    IN ZIP    @{OPCUA_Read_NodeId_Analog}    @{DNP3M_Read_NodeId_Analog}    @{OPCUA_Read_Values_Analog}    @{OPCUA_Data_Type_Iterator}
        IF  "${OPCUA_Datatypes}[${iterator}]" == "Float" or "${OPCUA_Datatypes}[${iterator}]" == "Double"
            ${value}=    Convert To Number    ${value}    1
            ${value}=    Evaluate    ${value} + 0.5
        ELSE IF    "${OPCUA_Datatypes}[${iterator}]" == "Int16" or "${OPCUA_Datatypes}[${iterator}]" == "Int32" or "${OPCUA_Datatypes}[${iterator}]" == "Int64" or "${OPCUA_Datatypes}[${iterator}]" == "SByte"
            ${value}=    Evaluate    -${value}
        END
        Write value to OPCUA simulator    ${OPCUA_Namespace_Index}    ${nodeid}    ${value}
        # keyword error is ignored, datatype error will be captured in individual testcases
        Run Keyword And Ignore Error    Wait Until Keyword Succeeds    20x    1s    Read value from DNP3M simulator and verify    Analog    ${address}    ${value}
        IF  "${OPCUA_Datatypes}[${iterator}]" == "Float" or "${OPCUA_Datatypes}[${iterator}]" == "Double"
            ${data_ret}=    Convert To Number      ${data_ret}    1    # 1 digit precision if the received value is large like 1.9999999978
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]=${data_ret}
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]${Expected}=${value}
        ELSE
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]=${data_ret}
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]${Expected}=${value}
        END
    END

    # Binary data Test
    # Get current value in boolean register of simulator (to avoid flip error)
    ${data}=    Read value from OPCUA simulator    2    ${OPCUA_Binary_Subs_Point_Nodeid}
    IF  "${data}" == "True"
        Set Test Variable    ${bool}    "False"
    ELSE IF  "${data}" == "False"
        Set Test Variable    ${bool}    "True"
    ELSE
        Log To Console    "Invalid Binary Value in Simulator"
        Fail
    END

    # Write the flipped value to simulator
    Write value to OPCUA simulator    ${OPCUA_Namespace_Index}    ${OPCUA_Binary_Subs_Point_Nodeid}    ${bool}
    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    20x    1s    Read value from DNP3M simulator and verify    Binary    ${DNP3M_Binary_Subs_Point_Addres}    ${bool}
    Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${10}]=${data_ret}
    Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${10}]${Expected}=${bool}
    Set Suite Variable   ${Value_Array}
    Log                  ${Value_Array}

OpcuaClient-NamespaceTypeIndex-NodesetImport-Subscription-Float
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Float]        ${Value_Array}[FloatExpected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Subscription-Double
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Double]       ${Value_Array}[DoubleExpected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Subscription-UInt16
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt16]       ${Value_Array}[UInt16Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Subscription-UInt32
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt32]       ${Value_Array}[UInt32Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Subscription-UInt64
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt64]       ${Value_Array}[UInt64Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Subscription-Int16
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int16]        ${Value_Array}[Int16Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Subscription-Int32
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int32]        ${Value_Array}[Int32Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Subscription-Int64
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int64]        ${Value_Array}[Int64Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Subscription-Byte
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Byte]         ${Value_Array}[ByteExpected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Subscription-SByte
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[SByte]        ${Value_Array}[SByteExpected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Subscription-Binary
    [Tags]    protocol_opcuamx
    Should Be Equal As Strings    ${Value_Array}[Binary]       ${Value_Array}[BinaryExpected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Write
    [Tags]          protocol_opcuamx
    [Setup]         Run Keywords    start OPCUA simulator with custom nodeset    ${Custom_Nodeset}
    ...    AND      start DNP3M simulator
    ...    AND      configure DNP3M    ${DEV_IP}    ${20000}    enable_unsol=1
    ...    AND      Set OPCUA ip in configuration file    ${OPCUA_Config_NodesetImports_NamespaceTypeIndex}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND      Apply configuration
    ...    AND      Start_Traff_Monitor    ${1}    ${2}
    [Teardown]      Run Keywords    fetch log and check leak
    ...    AND      stop OPCUA simulator
    ...    AND      stop DNP3M simulator
    ...    AND      post teardown actions

    ${Value_Array}=      Set Variable    ${EMPTY}    # resetting suite variable
    Set Suite Variable   ${Value_Array}

    ${Value_Array}=        Create Dictionary    #Create empty dictionary 
    ${OPCUA_Datatypes}=    Create List    Float    Double    UInt16    UInt32    UInt64    Int16    Int32    Int64    Byte    SByte    Binary

    ${OPCUA_Write_NodeId_Analog}=    Evaluate    list(range(38, 48))
    ${DNP3M_Write_NodeId_Analog}=    Evaluate    list(range(00, 10))
    ${DNP3M_Write_Values_Analog}=    Evaluate    list(range(40, 50))
    ${OPCUA_Data_Type_Iterator}=     Evaluate    list(range(00, 10))
     
    ${OPCUA_Write_NodeId_Analog}=    Create List    ${OPCUA_Write_NodeId_Analog}    
    ${DNP3M_Write_NodeId_Analog}=    Create List    ${DNP3M_Write_NodeId_Analog}
    ${DNP3M_Write_Values_Analog}=    Create List    ${DNP3M_Write_Values_Analog}
    ${OPCUA_Data_Type_Iterator}=     Create List    ${OPCUA_Data_Type_Iterator}

    DNP3M connect

    Wait Until Keyword Succeeds    10x    1s    Check for port established in netstat    sgl.hex    20000
    Wait Until Keyword Succeeds    10x    1s    Check for port established in netstat    sgl.hex    4840

    FOR    ${nodeid}    ${address}    ${value}    ${iterator}    IN ZIP    @{OPCUA_Write_NodeId_Analog}    @{DNP3M_Write_NodeId_Analog}    @{DNP3M_Write_Values_Analog}    @{OPCUA_Data_Type_Iterator}
        Set Test Variable    ${dnp3_data_type}    Int32
        IF  "${OPCUA_Datatypes}[${iterator}]" == "Float" or "${OPCUA_Datatypes}[${iterator}]" == "Double"
            ${value}=    Convert To Number    ${value}    1
            ${value}=    Evaluate    ${value} + 0.5
            Set Test Variable    ${dnp3_data_type}    Float32
        ELSE IF    "${OPCUA_Datatypes}[${iterator}]" == "Int16" or "${OPCUA_Datatypes}[${iterator}]" == "Int32" or "${OPCUA_Datatypes}[${iterator}]" == "Int64" or "${OPCUA_Datatypes}[${iterator}]" == "SByte"
            ${value}=    Evaluate    -${value}
        END
        DNP3M Execute Command    DirectOperate-Analog    ${address}     ${dnp3_data_type}    ${value}
        Wait Until Keyword Succeeds    20x    1s    Check DNP3 Command Status    ${address}    SUCCESS
        Run Keyword And Ignore Error    Wait Until Keyword Succeeds    20x    1s    Read value from OPCUA simulator and verify    2    ${nodeid}    Analog    ${value}
        IF  "${OPCUA_Datatypes}[${iterator}]" == "Float" or "${OPCUA_Datatypes}[${iterator}]" == "Double"
            ${data_ret}=    Convert To Number      ${data_ret}    1    # 1 digit precision if the received value is large like 1.9999999978
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]=${data_ret}
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]${Expected}=${value}
        ELSE
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]=${data_ret}
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]${Expected}=${value}
        END
    END

    # Binary data Test
    # Get current value in boolean register of simulator (to avoid flip error)
    ${data}=    Read value from OPCUA simulator    2    ${OPCUA_Binary_Cmnd_Point_Nodeid}
    IF  "${data}" == "True"
        Set Test Variable    ${bool}    "False"
    ELSE IF  "${data}" == "False"
        Set Test Variable    ${bool}    "True"
    ELSE
        Log To Console    "Invalid Binary Value in Simulator"
        Fail
    END

    DNP3M Execute Command    DirectOperate-Binary    ${DNP3M_Binary_Cmnd_Point_Addres}     Binary-Latch    ${bool}
    Wait Until Keyword Succeeds    20x    1s    Check DNP3 Command Status    ${DNP3M_Binary_Cmnd_Point_Addres}    SUCCESS
    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    20x    1s    Read value from OPCUA simulator and verify    2    ${OPCUA_Binary_Cmnd_Point_Nodeid}    Binary    ${bool}
    Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[10]=${data_ret}
    Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[10]${Expected}=${bool}
    Set Suite Variable   ${Value_Array}
    Log                  ${Value_Array}

OpcuaClient-NamespaceTypeIndex-NodesetImport-Write-Float
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Float]        ${Value_Array}[FloatExpected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Write-Double
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Double]       ${Value_Array}[DoubleExpected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Write-UInt16
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt16]       ${Value_Array}[UInt16Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Write-UInt32
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt32]       ${Value_Array}[UInt32Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Write-UInt64
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt64]       ${Value_Array}[UInt64Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Write-Int16
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int16]        ${Value_Array}[Int16Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Write-Int32
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int32]        ${Value_Array}[Int32Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Write-Int64
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int64]        ${Value_Array}[Int64Expected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Write-Byte
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Byte]         ${Value_Array}[ByteExpected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Write-SByte
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[SByte]        ${Value_Array}[SByteExpected]

OpcuaClient-NamespaceTypeIndex-NodesetImport-Write-Binary
    [Tags]    protocol_opcuamx
    Should Be Equal As Strings    ${Value_Array}[Binary]       ${Value_Array}[BinaryExpected]

# AddOpcuaObjects Option TestCases
OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Read
    [Tags]          protocol_opcuamx
    [Setup]         Run Keywords    start OPCUA simulator with custom nodeset    ${Custom_Nodeset}
    ...    AND      start DNP3M simulator
    ...    AND      configure DNP3M    ${DEV_IP}    ${20000}    class0123=2    # 2 seconds
    ...    AND      Set OPCUA ip in configuration file    ${OPCUA_Config_AddOpcuaObject_NamespaceTypeIndex}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND      Apply configuration
    ...    AND      Start_Traff_Monitor    ${1}    ${2}
    [Teardown]      Run Keywords    fetch log and check leak
    ...    AND      stop OPCUA simulator
    ...    AND      stop DNP3M simulator 
    ...    AND      post teardown actions

    ${Value_Array}=      Set Variable    ${EMPTY}    # resetting suite variable
    Set Suite Variable   ${Value_Array}

    ${Value_Array}=        Create Dictionary    #Create empty dictionary 
    ${OPCUA_Datatypes}=    Create List    Float    Double    UInt16    UInt32    UInt64    Int16    Int32    Int64    Byte    SByte    Binary

    ${OPCUA_Read_NodeId_Analog}=    Evaluate    list(range(18, 28))
    ${DNP3M_Read_NodeId_Analog}=    Evaluate    list(range(00, 10))
    ${OPCUA_Read_Values_Analog}=    Evaluate    list(range(50, 60))
    ${OPCUA_Data_Type_Iterator}=    Evaluate    list(range(00, 10))
     
    ${OPCUA_Read_NodeId_Analog}=    Create List    ${OPCUA_Read_NodeId_Analog}    
    ${DNP3M_Read_NodeId_Analog}=    Create List    ${DNP3M_Read_NodeId_Analog}
    ${OPCUA_Read_Values_Analog}=    Create List    ${OPCUA_Read_Values_Analog}
    ${OPCUA_Data_Type_Iterator}=    Create List    ${OPCUA_Data_Type_Iterator}

    DNP3M connect

    Wait Until Keyword Succeeds    10x    1s    Check for port established in netstat    sgl.hex    20000
    Wait Until Keyword Succeeds    10x    1s    Check for port established in netstat    sgl.hex    4840

    FOR    ${nodeid}    ${address}    ${value}    ${iterator}    IN ZIP    @{OPCUA_Read_NodeId_Analog}    @{DNP3M_Read_NodeId_Analog}    @{OPCUA_Read_Values_Analog}    @{OPCUA_Data_Type_Iterator}
        IF  "${OPCUA_Datatypes}[${iterator}]" == "Float" or "${OPCUA_Datatypes}[${iterator}]" == "Double"
            ${value}=    Convert To Number    ${value}    1
            ${value}=    Evaluate    ${value} + 0.5
        ELSE IF    "${OPCUA_Datatypes}[${iterator}]" == "Int16" or "${OPCUA_Datatypes}[${iterator}]" == "Int32" or "${OPCUA_Datatypes}[${iterator}]" == "Int64" or "${OPCUA_Datatypes}[${iterator}]" == "SByte"
            ${value}=    Evaluate    -${value}
        END
        Write value to OPCUA simulator    ${OPCUA_Namespace_Index}    ${nodeid}    ${value}
        # keyword error is ignored, datatype error will be captured in individual testcases
        Run Keyword And Ignore Error    Wait Until Keyword Succeeds    20x    1s    Read value from DNP3M simulator and verify    Analog    ${address}    ${value}
        IF  "${OPCUA_Datatypes}[${iterator}]" == "Float" or "${OPCUA_Datatypes}[${iterator}]" == "Double"
            ${data_ret}=    Convert To Number      ${data_ret}    1    # 1 digit precision if the received value is large like 1.9999999978
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]=${data_ret}
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]${Expected}=${value}
        ELSE
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]=${data_ret}
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]${Expected}=${value}
        END   
    END

    # Binary data Test
    # Get current value in boolean register of simulator (to avoid flip error)
    ${data}=    Read value from OPCUA simulator    2    ${OPCUA_Binary_Read_Point_Nodeid}
    IF  "${data}" == "True"
        Set Test Variable    ${bool}    "False"
    ELSE IF  "${data}" == "False"
        Set Test Variable    ${bool}    "True"
    ELSE
        Log To Console    "Invalid Binary Value in Simulator"
        Fail
    END

    # Write the flipped value to simulator
    Write value to OPCUA simulator    ${OPCUA_Namespace_Index}    ${OPCUA_Binary_Read_Point_Nodeid}    ${bool}
    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    20x    1s    Read value from DNP3M simulator and verify    Binary    ${DNP3M_Binary_Read_Point_Addres}    ${bool}
    Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${10}]=${data_ret}
    Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${10}]${Expected}=${bool}
    Set Suite Variable   ${Value_Array}
    Log                  ${Value_Array}

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Read-Float
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Float]        ${Value_Array}[FloatExpected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Read-Double
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Double]       ${Value_Array}[DoubleExpected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Read-UInt16
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt16]       ${Value_Array}[UInt16Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Read-UInt32
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt32]       ${Value_Array}[UInt32Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Read-UInt64
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt64]       ${Value_Array}[UInt64Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Read-Int16
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int16]        ${Value_Array}[Int16Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Read-Int32
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int32]        ${Value_Array}[Int32Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Read-Int64
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int64]        ${Value_Array}[Int64Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Read-Byte
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Byte]         ${Value_Array}[ByteExpected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Read-SByte
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[SByte]        ${Value_Array}[SByteExpected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Read-Binary
    [Tags]    protocol_opcuamx
    Should Be Equal As Strings    ${Value_Array}[Binary]       ${Value_Array}[BinaryExpected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Subscription
    [Tags]          protocol_opcuamx
    [Setup]         Run Keywords    start OPCUA simulator with custom nodeset    ${Custom_Nodeset}
    ...    AND      start DNP3M simulator
    ...    AND      configure DNP3M    ${DEV_IP}    ${20000}    enable_unsol=1
    ...    AND      Set OPCUA ip in configuration file    ${OPCUA_Config_AddOpcuaObject_NamespaceTypeIndex}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND      Apply configuration
    ...    AND      Start_Traff_Monitor    ${1}    ${2}
    [Teardown]      Run Keywords    fetch log and check leak
    ...    AND      stop OPCUA simulator
    ...    AND      stop DNP3M simulator
    ...    AND      post teardown actions

    ${Value_Array}=      Set Variable    ${EMPTY}    # resetting suite variable
    Set Suite Variable   ${Value_Array}

    ${Value_Array}=        Create Dictionary    #Create empty dictionary 
    ${OPCUA_Datatypes}=    Create List    Float    Double    UInt16    UInt32    UInt64    Int16    Int32    Int64    Byte    SByte    Binary

    ${OPCUA_Read_NodeId_Analog}=    Evaluate    list(range(28, 38))
    ${DNP3M_Read_NodeId_Analog}=    Evaluate    list(range(10, 20))
    ${OPCUA_Read_Values_Analog}=    Evaluate    list(range(80, 90))
    ${OPCUA_Data_Type_Iterator}=    Evaluate    list(range(00, 10))
     
    ${OPCUA_Read_NodeId_Analog}=    Create List    ${OPCUA_Read_NodeId_Analog}    
    ${DNP3M_Read_NodeId_Analog}=    Create List    ${DNP3M_Read_NodeId_Analog}
    ${OPCUA_Read_Values_Analog}=    Create List    ${OPCUA_Read_Values_Analog}
    ${OPCUA_Data_Type_Iterator}=    Create List    ${OPCUA_Data_Type_Iterator}

    DNP3M connect

    Wait Until Keyword Succeeds    10x    1s    Check for port established in netstat    sgl.hex    20000
    Wait Until Keyword Succeeds    10x    1s    Check for port established in netstat    sgl.hex    4840

    FOR    ${nodeid}    ${address}    ${value}    ${iterator}    IN ZIP    @{OPCUA_Read_NodeId_Analog}    @{DNP3M_Read_NodeId_Analog}    @{OPCUA_Read_Values_Analog}    @{OPCUA_Data_Type_Iterator}
        IF  "${OPCUA_Datatypes}[${iterator}]" == "Float" or "${OPCUA_Datatypes}[${iterator}]" == "Double"
            ${value}=    Convert To Number    ${value}    1
            ${value}=    Evaluate    ${value} + 0.5
        ELSE IF    "${OPCUA_Datatypes}[${iterator}]" == "Int16" or "${OPCUA_Datatypes}[${iterator}]" == "Int32" or "${OPCUA_Datatypes}[${iterator}]" == "Int64" or "${OPCUA_Datatypes}[${iterator}]" == "SByte"
            ${value}=    Evaluate    -${value}
        END
        Write value to OPCUA simulator    ${OPCUA_Namespace_Index}    ${nodeid}    ${value}
        # keyword error is ignored, datatype error will be captured in individual testcases
        Run Keyword And Ignore Error    Wait Until Keyword Succeeds    20x    1s    Read value from DNP3M simulator and verify    Analog    ${address}    ${value}
        IF  "${OPCUA_Datatypes}[${iterator}]" == "Float" or "${OPCUA_Datatypes}[${iterator}]" == "Double"
            ${data_ret}=    Convert To Number      ${data_ret}    1    # 1 digit precision if the received value is large like 1.9999999978
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]=${data_ret}
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]${Expected}=${value}
        ELSE
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]=${data_ret}
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]${Expected}=${value}
        END
    END

    # Binary data Test
    # Get current value in boolean register of simulator (to avoid flip error)
    ${data}=    Read value from OPCUA simulator    2    ${OPCUA_Binary_Subs_Point_Nodeid}
    IF  "${data}" == "True"
        Set Test Variable    ${bool}    "False"
    ELSE IF  "${data}" == "False"
        Set Test Variable    ${bool}    "True"
    ELSE
        Log To Console    "Invalid Binary Value in Simulator"
        Fail
    END

    # Write the flipped value to simulator
    Write value to OPCUA simulator    ${OPCUA_Namespace_Index}    ${OPCUA_Binary_Subs_Point_Nodeid}    ${bool}
    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    20x    1s    Read value from DNP3M simulator and verify    Binary    ${DNP3M_Binary_Subs_Point_Addres}    ${bool}
    Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${10}]=${data_ret}
    Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${10}]${Expected}=${bool}
    Set Suite Variable   ${Value_Array}
    Log                  ${Value_Array}

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Subscription-Float
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Float]        ${Value_Array}[FloatExpected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Subscription-Double
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Double]       ${Value_Array}[DoubleExpected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Subscription-UInt16
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt16]       ${Value_Array}[UInt16Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Subscription-UInt32
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt32]       ${Value_Array}[UInt32Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Subscription-UInt64
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt64]       ${Value_Array}[UInt64Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Subscription-Int16
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int16]        ${Value_Array}[Int16Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Subscription-Int32
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int32]        ${Value_Array}[Int32Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Subscription-Int64
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int64]        ${Value_Array}[Int64Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Subscription-Byte
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Byte]         ${Value_Array}[ByteExpected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Subscription-SByte
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[SByte]        ${Value_Array}[SByteExpected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Subscription-Binary
    [Tags]    protocol_opcuamx
    Should Be Equal As Strings    ${Value_Array}[Binary]       ${Value_Array}[BinaryExpected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Write
    [Tags]          protocol_opcuamx
    [Setup]         Run Keywords    start OPCUA simulator with custom nodeset    ${Custom_Nodeset}
    ...    AND      start DNP3M simulator
    ...    AND      configure DNP3M    ${DEV_IP}    ${20000}    enable_unsol=1
    ...    AND      Set OPCUA ip in configuration file    ${OPCUA_Config_AddOpcuaObject_NamespaceTypeIndex}
    ...    AND      Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND      Apply configuration
    ...    AND      Start_Traff_Monitor    ${1}    ${2}
    [Teardown]      Run Keywords    fetch log and check leak
    ...    AND      stop OPCUA simulator
    ...    AND      stop DNP3M simulator
    ...    AND      post teardown actions

    ${Value_Array}=      Set Variable    ${EMPTY}    # resetting suite variable
    Set Suite Variable   ${Value_Array}

    ${Value_Array}=        Create Dictionary    #Create empty dictionary 
    ${OPCUA_Datatypes}=    Create List    Float    Double    UInt16    UInt32    UInt64    Int16    Int32    Int64    Byte    SByte    Binary

    ${OPCUA_Write_NodeId_Analog}=    Evaluate    list(range(38, 48))
    ${DNP3M_Write_NodeId_Analog}=    Evaluate    list(range(00, 10))
    ${DNP3M_Write_Values_Analog}=    Evaluate    list(range(40, 50))
    ${OPCUA_Data_Type_Iterator}=     Evaluate    list(range(00, 10))
     
    ${OPCUA_Write_NodeId_Analog}=    Create List    ${OPCUA_Write_NodeId_Analog}    
    ${DNP3M_Write_NodeId_Analog}=    Create List    ${DNP3M_Write_NodeId_Analog}
    ${DNP3M_Write_Values_Analog}=    Create List    ${DNP3M_Write_Values_Analog}
    ${OPCUA_Data_Type_Iterator}=     Create List    ${OPCUA_Data_Type_Iterator}

    DNP3M connect

    Wait Until Keyword Succeeds    10x    1s    Check for port established in netstat    sgl.hex    20000
    Wait Until Keyword Succeeds    10x    1s    Check for port established in netstat    sgl.hex    4840

    FOR    ${nodeid}    ${address}    ${value}    ${iterator}    IN ZIP    @{OPCUA_Write_NodeId_Analog}    @{DNP3M_Write_NodeId_Analog}    @{DNP3M_Write_Values_Analog}    @{OPCUA_Data_Type_Iterator}
        Set Test Variable    ${dnp3_data_type}    Int32
        IF  "${OPCUA_Datatypes}[${iterator}]" == "Float" or "${OPCUA_Datatypes}[${iterator}]" == "Double"
            ${value}=    Convert To Number    ${value}    1
            ${value}=    Evaluate    ${value} + 0.5
            Set Test Variable    ${dnp3_data_type}    Float32
        ELSE IF    "${OPCUA_Datatypes}[${iterator}]" == "Int16" or "${OPCUA_Datatypes}[${iterator}]" == "Int32" or "${OPCUA_Datatypes}[${iterator}]" == "Int64" or "${OPCUA_Datatypes}[${iterator}]" == "SByte"
            ${value}=    Evaluate    -${value}
        END
        DNP3M Execute Command    DirectOperate-Analog    ${address}     ${dnp3_data_type}    ${value}    # UInt32 is used to handle all datatypes
        Wait Until Keyword Succeeds    20x    1s    Check DNP3 Command Status    ${address}    SUCCESS
        Run Keyword And Ignore Error    Wait Until Keyword Succeeds    20x    1s    Read value from OPCUA simulator and verify    2    ${nodeid}    Analog    ${value}
        IF  "${OPCUA_Datatypes}[${iterator}]" == "Float" or "${OPCUA_Datatypes}[${iterator}]" == "Double"
            ${data_ret}=    Convert To Number      ${data_ret}    1    # 1 digit precision if the received value is large like 1.9999999978
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]=${data_ret}
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]${Expected}=${value}
        ELSE
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]=${data_ret}
            Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[${iterator}]${Expected}=${value}
        END
    END

    # Binary data Test
    # Get current value in boolean register of simulator (to avoid flip error)
    ${data}=    Read value from OPCUA simulator    2    ${OPCUA_Binary_Cmnd_Point_Nodeid}
    IF  "${data}" == "True"
        Set Test Variable    ${bool}    "False"
    ELSE IF  "${data}" == "False"
        Set Test Variable    ${bool}    "True"
    ELSE
        Log To Console    "Invalid Binary Value in Simulator"
        Fail
    END

    DNP3M Execute Command    DirectOperate-Binary    ${DNP3M_Binary_Cmnd_Point_Addres}     Binary-Latch    ${bool}
    Wait Until Keyword Succeeds    20x    1s    Check DNP3 Command Status    ${DNP3M_Binary_Cmnd_Point_Addres}    SUCCESS
    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    20x    1s    Read value from OPCUA simulator and verify    2    ${OPCUA_Binary_Cmnd_Point_Nodeid}    Binary    ${bool}
    Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[10]=${data_ret}
    Set To Dictionary    ${Value_Array}    ${OPCUA_Datatypes}[10]${Expected}=${bool}
    Set Suite Variable   ${Value_Array}
    Log                  ${Value_Array}

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Write-Float
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Float]        ${Value_Array}[FloatExpected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Write-Double
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Double]       ${Value_Array}[DoubleExpected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Write-UInt16
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt16]       ${Value_Array}[UInt16Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Write-UInt32
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt32]       ${Value_Array}[UInt32Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Write-UInt64
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[UInt64]       ${Value_Array}[UInt64Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Write-Int16
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int16]        ${Value_Array}[Int16Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Write-Int32
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int32]        ${Value_Array}[Int32Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Write-Int64
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Int64]        ${Value_Array}[Int64Expected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Write-Byte
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[Byte]         ${Value_Array}[ByteExpected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Write-SByte
    [Tags]    protocol_opcuamx
    Should Be Equal As Numbers    ${Value_Array}[SByte]        ${Value_Array}[SByteExpected]

OpcuaClient-NamespaceTypeIndex-AddOpcuaObject-Write-Binary
    [Tags]    protocol_opcuamx
    Should Be Equal As Strings    ${Value_Array}[Binary]       ${Value_Array}[BinaryExpected]
