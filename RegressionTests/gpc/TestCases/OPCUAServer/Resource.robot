*** Settings ***
Resource                ../../GlobalResources/OPCUAClientSimulatorResource.robot
Resource                ../../GlobalResources/ModbusSimulatorResource.robot
Library                 JSONLibrary
Library                 Collections

*** Variables ***
${OPCUAServer_File_DIR}                   ${TestFilesCommonDir}/OPCUAServer
${OPCUAServer_SCTConf_DIR}                ${OPCUAServer_File_DIR}/sct_configuration
${OPCUAServer_port}                       48140
${OPCUAServer_EndpointURI}                opc.tcp://${dev_ip}:${OPCUAServer_port}

*** Keywords ***
Set Modbus ip in configuration file
    [Arguments]    ${configfilelocation}    ${Modbus_Displayname}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${Modbus_simulator_ip}    Type    IP    Node    DisplayName     ${Modbus_Displayname}
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

fetch opcua log and check Leak
    [Arguments]  ${ignore_failure}=${0}
    Check for Memory Leak
    IF  ${ignore_failure} == ${0}
        Run Keyword If Test Failed    get OPCUA Client simulator logs
        Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
    ELSE
        get OPCUA Client simulator logs
        Log communication log    ${dev_ip}    5683
    END
    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}    ignore_failure=${ignore_failure}
    Stop_Traff_Monitor

Check Value received from OPCUA Server
    [Arguments]   ${msg}    ${expected}    ${round}=${0}
    ${value}=    Get From Dictionary    ${msg}    value
    ${value}=    Get From Dictionary    ${value}    Value
    ${value}=    Get From Dictionary    ${value}    Value
    ${value}=    Run keyword if    ${round} != ${0}    Convert To Number    ${value}    ${round}
    ...    ELSE    set Variable    ${value}
    Should be equal    ${value}    ${expected}
