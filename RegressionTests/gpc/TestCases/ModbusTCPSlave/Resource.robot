*** Settings ***
Resource                ../../GlobalResources/ModbusClientSimulator.robot

*** Variables ***

*** Keywords ***
Set modbus master ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${MODBUS_M_Simulator_ip}    Type    IP    Node    DisplayName     Node_1
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}
