*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../../../fs/GlobalResources/Resource.robot
Resource                ../../../gpc/GlobalResources/PortForwarder.robot
Resource                ../../../gpc/GlobalResources/ModbusSimulatorResource.robot
Resource                ../../../gpc/GlobalResources/ModbusClientSimulator.robot
Resource                Resource.robot
Library                 MQTTLibrary
Library                 Collections
Library                 ../../../Libs/Utils/sunspec_utils.py
Library                 ../../../Libs/Utils/iputils.py
Resource                ../IEEE2030.5/Resource.robot
Resource                ../../GlobalResources/OPCUASimulatorResource.robot
Resource                ../ScheduleTransfer/Resource.robot
Resource                ../../../gpc/TestCases/ModbusTCPMaster/Resource.robot
Resource                ../../../gpc/TestCases/ModbusTCPSlave/Resource.robot
Library                 DateTime

#######################################################################################################################################################################################################################################
Suite Setup         Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND          Pull and tag docker image from repo    ${OPCUA_simulator}
...    AND          Pull and tag docker image from repo    ${Modbus_sim}
...    AND          Pull and tag docker image from repo    ${CommandTestSimDockImgeNme}
...    AND          Pull and tag docker image from repo    modbusclientsim:V1
...    AND          Clear Asan Logs
Suite Teardown      Close all connections
#######################################################################################################################################################################################################################################
*** Variables ***
#######################################################################################################################################################################################################################################
${LUA_ConditionalLogicExecution_SunspecModbusProtocol_MultiLevelComparisons}                       ${ScriptEngineMasterFilesDir}/LUA_ConditionalLogicExecution-SunspecModbusProtocol-MultiLevelComparisons.xml
${config_LUA_PeriodicTriggerExecution_SunspecModbusProtocol}                                       ${ScriptEngineMasterFilesDir}/LUA_PeriodicTriggerExecution-SunspecModbusProtocol.xml
${config_LUA_ConditionalLogicExecution_SunspecModbusProtocol_ZeroValuesForTags}                    ${ScriptEngineMasterFilesDir}/LUA_ConditionalLogicExecution-SunspecModbusProtocol-ZeroValuesForTags.xml
${config_LUA_ConditionalLogicExecution_SunspecModbusProtocol_NegativeValues}                       ${ScriptEngineMasterFilesDir}/LUA_ConditionalLogicExecution-SunspecModbusProtocol-NegativeValues.xml
${LUA_ConditionalLogicExecution_SunspecModbusProtocol_DivisionByZero}                              ${ScriptEngineMasterFilesDir}/LUA_ConditionalLogicExecution-SunspecModbusProtocol-DivisionByZero.xml
${LUA_ConditionalLogicExecution_SunspecModbusProtocol_AndOrLogic}                                  ${ScriptEngineMasterFilesDir}/LUA_ConditionalLogicExecution-SunspecModbusProtocol-AndOrLogic.xml
${LUA_ForAndWhileLoops_SunspecModbusProtocol}                                                      ${ScriptEngineMasterFilesDir}/LUA_ForAndWhileLoops-SunspecModbusProtocol.xml
${LUA_QualityStatusBadOnLostComm_SunspecModbusProtocol}                                            ${ScriptEngineMasterFilesDir}/LUA_QualityStatusBadOnLostComm-SunspecModbusProtocol.xml
${LUA_QualityStatusGoodOnReestablish_SunspecModbusProtocol}                                        ${ScriptEngineMasterFilesDir}/LUA_QualityStatusGoodOnReestablish-SunspecModbusProtocol.xml
${LUA_FunctionGetValue_SunspecModbusProtocol}                                                      ${ScriptEngineMasterFilesDir}/LUA_FunctionGetValue-SunspecModbusProtocol.xml
${LUA_SetValueForInvalidAlias_SunspecModbusProtocol}                                               ${ScriptEngineMasterFilesDir}/LUA_SetValueForInvalidAlias-SunspecModbusProtocol.xml
${LUA_GetTriggerContext_VerifyPeriodicTriggerType_SunspecModbusProtocol}                           ${ScriptEngineMasterFilesDir}/LUA_GetTriggerContext-VerifyPeriodicTriggerType-SunspecModbusProtocol.xml
${LUA_GetTriggerContext_VerifyEventTriggerType_SunspecModbusProtocol}                              ${ScriptEngineMasterFilesDir}/LUA_GetTriggerContext-VerifyEventTriggerType-SunspecModbusProtocol.xml
${LUA_AdditionOfGenPoints_SunspecModbusProtocol}                                                   ${ScriptEngineMasterFilesDir}/LUA_AdditionOfGenPoints-SunspecModbusProtocol.xml
${LUA_SubtractionOfGenPoints_SunspecModbusProtocol}                                                ${ScriptEngineMasterFilesDir}/LUA_SubtractionOfGenPoints-SunspecModbusProtocol.xml
${LUA_MultiplicationOfGenPoints_SunspecModbusProtocol}                                             ${ScriptEngineMasterFilesDir}/LUA_MultiplicationOfGenPoints-SunspecModbusProtocol.xml
${LUA_DivisionOfGenPoints_SunspecModbusProtocol}                                                   ${ScriptEngineMasterFilesDir}/LUA_DivisionOfGenPoints-SunspecModbusProtocol.xml
${LUA_IntegerValuesHandling_SunspecModbusProtocol}                                                 ${ScriptEngineMasterFilesDir}/LUA_IntegerValuesHandling-SunspecModbusProtocol.xml
${LUA_Get_Tag_SunspecModbusMaster_argumentMismatch}                                                ${ScriptEngineMasterFilesDir}/LUA-Get_Tag-SunspecModbusMaster-argumentMismatch.xml
${LUA_SunSpecModbusMaster_Get_tag_BasicType_String}                                                ${ScriptEngineMasterFilesDir}/LUA-SunSpecModbusMaster-Get_tag-BasicType-String.xml
${LUA_Set_tag_value_SunspecModbusMaster_argumentMismatch}                                          ${ScriptEngineMasterFilesDir}/LUA-Set_tag_value-SunspecModbusMaster-argumentMismatch.xml
${LUA_AddScript_TwoScripts_IdenticalCode_DifferentScriptNames}                                     ${ScriptEngineMasterFilesDir}/LUA-AddScript-TwoScripts-IdenticalCode-DifferentScriptNames.xml                  
${LUA_IEEE2030_5Client_SunSpecModbusMaster_PeriodicChannelHealthinessCheck}                        ${ScriptEngineMasterFilesDir}/LUA-IEEE2030.5Client-SunSpecModbusMaster-PeriodicChannelHealthinessCheck.xml
${LUA_2030_5Client_SunSpecModbus_EventBasedChannelHealthinessCheck_EventTriggerLimitIs0}           ${ScriptEngineMasterFilesDir}/LUA-2030.5Client-SunSpecModbus-EventBasedChannelHealthinessCheck-EventTriggerLimitIs0.xml
${LUA_2030_5Client_SunSpecModbus_EventBasedChannelHealthinessCheck_EventTriggerLimitIs3}           ${ScriptEngineMasterFilesDir}/LUA-2030.5Client-SunSpecModbus-EventBasedChannelHealthinessCheck-EventTriggerLimitIs3.xml
${LUA_AdditionOfNodeswithQualityTest_SunspecModbusProtocol}                                        ${ScriptEngineMasterFilesDir}/LUA_AdditionOfNodeswithQualityTest-SunspecModbusProtocol.xml
${LUA_TriggerOnEvent_SunspecModbusProtocol}                                                        ${ScriptEngineMasterFilesDir}/LUA_TriggerOnEvent_SunspecModbusProtocol.xml
${LUA_DivideByZeroHandling_SunspecModbusProtocol}                                                  ${ScriptEngineMasterFilesDir}/LUA_DivideByZeroHandling_SunspecModbusProtocol.xml
${LUA_SunSpecModbusMaster_Get_tag_TypeMismatch_Verification}                                       ${ScriptEngineMasterFilesDir}/LUA_SunSpecModbusMaster_Get_tag_TypeMismatch_Verification.xml
${LUA_SunSpecModbusCommunicationLoss_SetTagValueBackToSunspec_PeriodicTrigger}                     ${ScriptEngineMasterFilesDir}/LUA_SunSpecModbusCommunicationLoss_SetTagValueBackToSunspec_PeriodicTrigger.xml
${LUA_SunSpecModbusCommunicationLoss_SetTagValueBackToSunspec_TriggerOnEvent}                      ${ScriptEngineMasterFilesDir}/LUA_SunSpecModbusCommunicationLoss_SetTagValueBackToSunspec_TriggerOnEvent.xml
${LUA_SunSpecModbusMaster_digitalInput}                                                            ${ScriptEngineMasterFilesDir}/LUA_SunSpecModbusMaster_digitalInput.xml
${LUA_GetValueReturnsNilForInvalidAlias_SunspecModbusProtocol}                                     ${ScriptEngineMasterFilesDir}/LUA_GetValueReturnsNilForInvalidAlias_SunspecModbusProtocol.xml
#######################################################################################################################################################################
${LUA_SetCommands_ValidDigitalOutput}                                                              ${ScriptEngineMasterFilesDir}/LUA_SetCommands_ValidDigitalOutput.xml
${LUA_SetCommands_InvalidDigitalOutput}                                                            ${ScriptEngineMasterFilesDir}/LUA_SetCommands_InvalidDigitalOutput.xml
${LUA-setcommands-DigitalOutput-ValidType-Acceptance}                                              ${ScriptEngineMasterFilesDir}/LUA-setcommands-DigitalOutput-ValidType-Acceptance.xml
${LUA-setcommands-DigitalOutput-InvalidType-ErrorHandling}                                         ${ScriptEngineMasterFilesDir}/LUA-setcommands-DigitalOutput-InvalidType-ErrorHandling.xml
${LUA-setcommands-AnalogOutput-ValidValue-Acceptance}                                              ${ScriptEngineMasterFilesDir}/LUA-setcommands-AnalogOutput-ValidValue-Acceptance.xml
${LUA-setcommands-AnalogOutput-ValidType-Acceptance}                                               ${ScriptEngineMasterFilesDir}/LUA-setcommands-AnalogOutput-ValidType-Acceptance.xml
${LUA-setcommands-AnalogOutput-InvalidType-ErrorHandling}                                          ${ScriptEngineMasterFilesDir}/LUA-setcommands-AnalogOutput-InvalidType-ErrorHandling.xml    
${LUA-setcommands-ErrorHandling-InvalidAlias-ErrorHandling}                                        ${ScriptEngineMasterFilesDir}/LUA-setcommands-ErrorHandling-InvalidAlias-ErrorHandling.xml    
${LUA-setcommands-TimeoutHandling-ErrorHandling}                                                   ${ScriptEngineMasterFilesDir}/LUA-setcommands-TimeoutHandling-ErrorHandling.xml    
${LUA-setcommands-commandStatus-InvaildHandle}                                                     ${ScriptEngineMasterFilesDir}/LUA-setcommands-commandStatus-InvaildHandle.xml
${LUA-setcommands-commandStatus-VaildHandle}                                                       ${ScriptEngineMasterFilesDir}/LUA-setcommands-commandStatus-VaildHandle.xml
${LUA-SetCommands-CommandStatus-Success}                                                           ${ScriptEngineMasterFilesDir}/LUA-SetCommands-CommandStatus-Success.xml
${LUA-SetCommands-CommandStatus-Pending}                                                           ${ScriptEngineMasterFilesDir}/LUA-SetCommands-CommandStatus-Pending.xml
${LUA-SetCommands-CommandStatus-BeforeCommandSet}                                                  ${ScriptEngineMasterFilesDir}/LUA-SetCommands-CommandStatus-BeforeCommandSet.xml
${LUA-SetCommands-CommandStatus-10SecondsAfterCommandSet}                                          ${ScriptEngineMasterFilesDir}/LUA-SetCommands-CommandStatus-10SecondsAfterCommandSet.xml
${LUA-SetCommands-CommandStatus-20SecondsAfterCommandSet}                                          ${ScriptEngineMasterFilesDir}/LUA-SetCommands-CommandStatus-20SecondsAfterCommandSet.xml
${LUA-getevent-EventQueue-Empty-ErrorHandling}                                                     ${ScriptEngineMasterFilesDir}/LUA-getevent-EventQueue-Empty-ErrorHandling.xml
${LUA-getevent-EventQueue-NonEmpty-EventRetrieval}                                                 ${ScriptEngineMasterFilesDir}/LUA-getevent-EventQueue-NonEmpty-EventRetrieval.xml
${LUA-getevent-EventDetails-FieldVerification}                                                     ${ScriptEngineMasterFilesDir}/LUA-getevent-EventDetails-FieldVerification.xml
${LUA-getevent-MultipleEventRetrieval}                                                             ${ScriptEngineMasterFilesDir}/LUA-getevent-MultipleEventRetrieval.xml
${LUA-CommandQueue-SingleRetrievalBehavior-VerifyGetCommandReturnsNilOnSecondCall}                 ${ScriptEngineMasterFilesDir}/LUA-CommandQueue-SingleRetrievalBehavior-VerifyGetCommandReturnsNilOnSecondCall.xml
${LUA-CommandTriggers-MultipleTriggerPoints-ExecutionVerification}                                 ${ScriptEngineMasterFilesDir}/LUA-CommandTriggers-MultipleTriggerPoints-ExecutionVerification.xml
#####################################################################################################################################################################################################################################################################
${LUA-ScriptEngineMaster-InfiniteLoopWithDelayGreaterThanExecutionTimeout}                         ${ScriptEngineMasterFilesDir}/LUA-ScriptEngineMaster-InfiniteLoopWithDelayGreaterThanExecutionTimeout.xml
${LUA-ScriptWithInfiniteLoopAndNoDelay}                                                            ${ScriptEngineMasterFilesDir}/LUA-ScriptWithInfiniteLoopAndNoDelay.xml
${LUA-Scripting-GetTriggerReason-EventBased}                                                       ${ScriptEngineMasterFilesDir}/LUA-Scripting-GetTriggerReason-EventBased.xml
${LUA-Scripting-GetTriggerReason-Periodic}                                                         ${ScriptEngineMasterFilesDir}/LUA-Scripting-GetTriggerReason-Periodic.xml
${ScriptEngine-GetTag-DigitalPoints-VerifyPointValue}                                              ${ScriptEngineMasterFilesDir}/ScriptEngine-GetTag-DigitalPoints-VerifyPointValue.xml
${ScriptEngine-GetTag-AnalogPoints-VerifyPointValue}                                               ${ScriptEngineMasterFilesDir}/ScriptEngine-GetTag-AnalogPoints-VerifyPointValue.xml    
${ScriptEngine-GetTag-DigitalPoints-VerifyPointDoubleIndicationValue}                              ${ScriptEngineMasterFilesDir}/ScriptEngine-GetTag-DigitalPoints-VerifyPointDoubleIndicationValue.xml
${ScriptEngine-GetTag-DoublePoints-VerifyPointValue}                                               ${ScriptEngineMasterFilesDir}/ScriptEngine-GetTag-DoublePoints-VerifyPointValue.xml
${ScriptEngine-GetCommand-AnalogPoints-VerifyDoubleIndicationValue}                                ${ScriptEngineMasterFilesDir}/ScriptEngine-GetCommand-AnalogPoints-VerifyDoubleIndicationValue.xml
${ScriptEngine-GetCommand-DigitalPoints-VerifyPointValue}                                          ${ScriptEngineMasterFilesDir}/ScriptEngine-GetCommand-DigitalPoints-VerifyPointValue.xml
${ScriptEngine-GetCommand-DigitalPoints-VerifyDoubleIndicationValue}                               ${ScriptEngineMasterFilesDir}/ScriptEngine-GetCommand-DigitalPoints-VerifyDoubleIndicationValue.xml
${ScriptEngine-GetCommand-DoublePoints-VerifyPointValue}                                           ${ScriptEngineMasterFilesDir}/ScriptEngine-GetCommand-DoublePoints-VerifyPointValue.xml
${ScriptEngine-SetTag-IncorrectArgumentCount}                                                      ${ScriptEngineMasterFilesDir}/ScriptEngine-SetTag-IncorrectArgumentCount.xml
${ScriptEngine-SetTag-InvalidArgument1}                                                            ${ScriptEngineMasterFilesDir}/ScriptEngine-SetTag-InvalidArgument1.xml
${ScriptEngine-SetTag-ArgumentTest}                                                                ${ScriptEngineMasterFilesDir}/ScriptEngine-SetTag-ArgumentBulkTest.xml
${ScriptEngine-SetTag-DigitalPoints-BulkTest}                                                      ${ScriptEngineMasterFilesDir}/ScriptEngine-SetTag-DigitalPoints-BulkTest.xml
${ScriptEngine-SetCommand-InvalidMode}                                                             ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-InvalidMode.xml
${ScriptEngine-SetCommand-InvalidType}                                                             ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-InvalidType.xml
${ScriptEngine-SetCommand-AnalogPoints-NoModeNoType}                                               ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-AnalogPoints-NoModeNoType.xml
${ScriptEngine-SetCommand-AnalogPoints-NoModeTypeDirect}                                           ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-AnalogPoints-NoModeTypeDirect.xml
${ScriptEngine-SetCommand-AnalogPoints-ModeDefaultNoType}                                          ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-AnalogPoints-ModeDefaultNoType.xml
${ScriptEngine-SetCommand-AnalogPoints-ModeDefaultTypeDirect}                                      ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-AnalogPoints-ModeDefaultTypeDirect.xml
${ScriptEngine-SetCommand-DoublePoints-ModeDoubleBinaryNoType}                                     ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-DoublePoints-ModeDoubleBinaryNoType.xml
${ScriptEngine-SetCommand-DoublePoints-ModeDoubleBinaryTypeDirect}                                 ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-DoublePoints-ModeDoubleBinaryTypeDirect.xml
${ScriptEngine-SetCommand-DigitalPoints-InvalidValue}                                              ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-DigitalPoints-InvalidValue.xml
${ScriptEngine-SetCommand-DigitalPoints-NoModeNoType}                                              ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-DigitalPoints-NoModeNoType.xml
${ScriptEngine-SetCommand-DigitalPoints-NoModeTypeDirect}                                          ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-DigitalPoints-NoModeTypeDirect.xml 
${ScriptEngine-SetCommand-DigitalPoints-ModeDefaultNoType}                                         ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-DigitalPoints-ModeDefaultNoType.xml
${ScriptEngine-SetCommand-DigitalPoints-ModeDefaultTypeDirect}                                     ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-DigitalPoints-ModeDefaultTypeDirect.xml
${ScriptEngine-SetCommand-DigitalPoints-ModeDoubleBinaryNoType}                                    ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-DigitalPoints-ModeDoubleBinaryNoType.xml
${ScriptEngine-SetCommand-DigitalPoints-ModeDoubleBinaryTypeDirect}                                ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-DigitalPoints-ModeDoubleBinaryTypeDirect.xml
${ScriptEngine-SetCommand-AnalogPoints-ModeType}                                                   ${ScriptEngineMasterFilesDir}/ScriptEngine-SetCommand-AnalogPoints-ModeType.xml
${ScriptEngine-GetEvent-AnalogPoints-VerifyPointValue}                                             ${ScriptEngineMasterFilesDir}/ScriptEngine-GetEvent-AnalogPoints-VerifyPointValue.xml
${ScriptEngine-GetEvent-DigitalPoints-VerifyPointValue}                                            ${ScriptEngineMasterFilesDir}/ScriptEngine-GetEvent-DigitalPoints-VerifyPointValue.xml
${ScriptEngine-GetEvent-DoublePoints-VerifyPointValue}                                             ${ScriptEngineMasterFilesDir}/ScriptEngine-GetEvent-DoublePoints-VerifyPointValue.xml
#######################################################################################################################################################################################################################################
${LUA_AdditionOfNodes_OPCUAProtocol}                                                                ${ScriptEngineMasterFilesDir}/LUA_AdditionOfNodes_OPCUAProtocol.xml
${LUA_SubtractionOfNodes_OPCUAProtocol}                                                             ${ScriptEngineMasterFilesDir}/LUA_SubtractionOfNodes-OPCUAProtocol.xml
${LUA_MultiplicationOfNodes_OPCUAProtocol}                                                          ${ScriptEngineMasterFilesDir}/LUA_MultiplicationOfNodes-OPCUAProtocol.xml
${LUA_DivisionOfNodes_OPCUAProtocol}                                                                ${ScriptEngineMasterFilesDir}/LUA_DivisionOfNodes-OPCUAProtocol.xml
${LUA_IntegerValuesHandling_OPCUAProtocol}                                                          ${ScriptEngineMasterFilesDir}/LUA_IntegerValuesHandling-OPCUAProtocol.xml
${LUA_PeriodicTriggerExecution_OPCUAProtocol}                                                       ${ScriptEngineMasterFilesDir}/LUA_PeriodicTriggerExecution-OPCUAProtocol.xml
${LUA_ConditionalLogicExecution_OPCUAProtocol}                                                      ${ScriptEngineMasterFilesDir}/LUA_ConditionalLogicExecution-OPCUAProtocol.xml
${LUA_ForAndWhileLoops_OPCUAProtocol}                                                               ${ScriptEngineMasterFilesDir}/LUA_ForAndWhileLoops_OPCUAProtocol.xml
${LUA_DivideByZeroHandling_OPCUAProtocol}                                                           ${ScriptEngineMasterFilesDir}/LUA_DivideByZeroHandling_OPCUAProtocol.xml
${LUA_QualityStatusBadOnLostComm_OPCUAProtocol}                                                     ${ScriptEngineMasterFilesDir}/LUA_QualityStatusBadOnLostComm-OPCUAProtocol.xml
${LUA_FunctionGetValue_OPCUAProtocol}                                                               ${ScriptEngineMasterFilesDir}/LUA_FunctionGetValue-OPCUAProtocol.xml
${LUA_GetTriggerContext_VerifyEventTriggerType_OPCUAProtocol}                                       ${ScriptEngineMasterFilesDir}/LUA_GetTriggerContext-VerifyEventTriggerType-OPCUAProtocol.xml
${LUA_AdditionOfNodeswithQualityTest_OPCUA}                                                         ${ScriptEngineMasterFilesDir}/LUA_AdditionOfNodeswithQualityTest_OPCUA.xml      
#######################################################################################################################################################################################################################################
${db_channel_healthiness}                                                                           ${scriptengine_server_db}/channel_healthiness.xml
${db_enddevice}                                                                                     ${serverdbDir}/2030_5_Lua_GetCommand_Test.xml
#######################################################################################################################################################################################################################################
${sunspec_blank}                                                                                    ${ScriptEngineMasterFilesDir}/dev_map_700Series.xml
#######################################################################################################################################################################################################################################

*** Test Cases ***
#######################################################################################################################################################################################################################################
LUA_PeriodicTriggerExecution-SunspecModbusProtocol
    [Documentation]    = LUA-TC-8 =
    [tags]      protocol_scriptengine_master   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${config_LUA_PeriodicTriggerExecution_SunspecModbusProtocol}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher1  qos=${1}  timeout=${0}    limit=${5}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${4}
    FOR    ${i}    IN RANGE    3
        ${current_gen_value}    Get Json Tag Value    ${recv_msg}[${i}]    Value
        ${current_time_value}    Get Json Tag Value    ${recv_msg}[${i}]    Time
        ${next_time_value}    Get Json Tag Value    ${recv_msg}[${i+1}]    Time
        ${publish_interval}    evaluate    ${next_time_value}-${current_time_value}
        SHould Be True    ${publish_interval}>=4950 and ${publish_interval}<=5050
        Should Be Equal As Numbers    ${current_gen_value}    ${10}
    END

LUA_ConditionalLogicExecution-SunspecModbusProtocol-ZeroValuesForTags 
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master   
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${config_LUA_ConditionalLogicExecution_SunspecModbusProtocol_ZeroValuesForTags}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1b
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    AphA    fixed    ${0}    00 00
    change value in simulator    ${101}    AphB    fixed    ${0}    00 00
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Json Tag Value    ${recv_msg}[-1]    Value
    Should Be Equal As Numbers    ${0}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    change value in simulator    ${101}    AphB    fixed    ${0}    00 1c
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Json Tag Value    ${recv_msg}[-1]    Value
    Should Be Equal As Numbers    ${54}    ${current_gen_value}

LUA_ConditionalLogicExecution-SunspecModbusProtocol-NegativeValues
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${config_LUA_ConditionalLogicExecution_SunspecModbusProtocol_NegativeValues}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions
    
    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    W    fixed    ${0}    ee f6    # -4362
    change value in simulator    ${101}    VA    fixed    ${0}    ee f7   # -4361
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Json Tag Value    ${recv_msg}[-1]    Value
    Should be Equal As Numbers    ${-8723}    ${current_gen_value}  # -4362 + -4361 = -8423
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    W    fixed    ${0}    00 aa    # 170
    change value in simulator    ${101}    VA    fixed    ${0}    00 ab   # 171
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Json Tag Value    ${recv_msg}[-1]    Value
    Should be Equal As Numbers    ${29070}    ${current_gen_value}  # 170 + 171 = 341

LUA_ConditionalLogicExecution-SunspecModbusProtocol-MultiLevelComparisons
    [Documentation]    = LUA-TC-10 =
    [Tags]    protocol_scriptengine_master  
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_ConditionalLogicExecution_SunspecModbusProtocol_MultiLevelComparisons}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    VA    fixed    ${0}    00 0a   # 10
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    W    fixed    ${0}    00 6E    # 110
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Json Tag Value    ${recv_msg}[-1]    Value
    Should be Equal As Numbers    ${100}    ${current_gen_value}  # 110 - 10 = 100
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    VA    fixed    ${0}    00 37    # 55
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Json Tag Value    ${recv_msg}[-1]    Value
    Should be Equal As Numbers    ${220}    ${current_gen_value}  # 110 + 55 * 2 = 220
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2 
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    VA    fixed    ${0}    00 73    # 115
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Json Tag Value    ${recv_msg}[-1]    Value
    Should be Equal As Numbers    ${12650}    ${current_gen_value}  # 110 * 115 = 12650
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2     

    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    W   fixed    ${0}    00 37    # 55
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Json Tag Value    ${recv_msg}[-1]    Value
    Should be Equal As Numbers    ${0.478261}    ${current_gen_value}  # 55 /115 = 0.478261
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    VA   fixed    ${0}    00 46    # 70
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Json Tag Value    ${recv_msg}[-1]    Value
    Should be Equal As Numbers    ${125}    ${current_gen_value}  # 55 + 70 = 125
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    W   fixed    ${0}    00 19    # 25
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Json Tag Value    ${recv_msg}[-1]    Value
    Should be Equal As Numbers    ${120}    ${current_gen_value}  # 2 * 25 + 70 = 120
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
     ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    VA   fixed    ${0}    00 0f    # 15
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Json Tag Value    ${recv_msg}[-1]    Value
    Should be Equal As Numbers    ${40}    ${current_gen_value}  # 25 + 15 = 40
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA_ConditionalLogicExecution-SunspecModbusProtocol-DivisionByZero
    [Documentation]    = LUA-TC-11 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_ConditionalLogicExecution_SunspecModbusProtocol_DivisionByZero}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Get current process id    sgl.hex
    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    W    fixed    ${0}    00 64    # 100
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Json Tag Value    ${recv_msg}[-1]    Value
    Should Be Equal    ${current_gen_value}    ${None}    # 100 / 0
    Check whether process pid has not changed    sgl.hex    ${old_pid}  # GPC should not crash

LUA_ConditionalLogicExecution-SunspecModbusProtocol-AndOrLogic
    [Documentation]    = LUA-TC-12 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_ConditionalLogicExecution_SunspecModbusProtocol_AndOrLogic}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    W    fixed    ${0}    00 4B    # 75
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Json Tag Value    ${recv_msg}[-1]    Value
    Should Be Equal As Numbers    ${current_gen_value}    ${1}    # AND Condition
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    VA    fixed    ${0}    00 96    # 150
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Json Tag Value    ${recv_msg}[-1]    Value
    Should Be Equal As Numbers    ${current_gen_value}    ${2}    # OR Condition
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    W    fixed    ${0}    00 28    # 40
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Json Tag Value    ${recv_msg}[-1]    Value
    Should Be Equal As Numbers    ${current_gen_value}    ${3}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA_ForAndWhileLoops-SunspecModbusProtocol
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_ForAndWhileLoops_SunspecModbusProtocol}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    change value in simulator    ${101}    A    fixed    ${0}    00 32    # 50
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${50}
    FOR    ${i}    IN RANGE    50
        ${current_gen_value}    Get Json Tag Value    ${recv_msg}[${i}]    Value
        log    ${recv_msg}[${i}]
        Should Be Equal As Numbers    ${current_gen_value}    ${i}
    END

LUA_QualityStatusBadOnLostComm-SunspecModbusProtocol
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_QualityStatusBadOnLostComm_SunspecModbusProtocol}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Initial setup sunspec modbus       ${sunspec_blank}
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg}[-1]    ${0}    Value     # Good Quality
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    stop sunspec simulator
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg}[-1]    ${8320}    Value     # Communication Lost
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA_QualityStatusGoodOnReestablish-SunspecModbusProtocol
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_QualityStatusGoodOnReestablish_SunspecModbusProtocol}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Initial setup sunspec modbus       ${sunspec_blank}
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg}[-1]    ${0}    Value     # Good Quality
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    stop sunspec simulator
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg}[-1]    ${8320}    Value     # Communication Lost
    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Initial setup sunspec modbus       ${sunspec_blank}
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg}[-1]    ${0}    Value     # Good Quality

LUA_FunctionGetValue-SunspecModbusProtocol
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_FunctionGetValue_SunspecModbusProtocol}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher4  qos=${1}  timeout=${0}    limit=${5}
    ${recv_script_msg}=     MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    change value in simulator    ${101}    A    fixed    ${0}    00 0a   # 10
    Wait Until Keyword Succeeds    7x    5s    verify publish value    ${recv_event_msg}[-1]    ${10}    Value
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher4
    ${gen_time_value}    Get Json Tag Value    ${recv_event_msg}[-1]    Time
    ${gen_quality_value}    Get Json Tag Value    ${recv_event_msg}[-1]    Quality
    ${gen_gpid_value}    Get Json Tag Value    ${recv_event_msg}[-1]    Gateway PointId
    ${recv_event_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_script_msg}    ${4}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ${get_tag_value_json}=          get genpoint json    ${recv_script_msg}    ${20}
    ${get_tag_quality_json}=        get genpoint json    ${recv_script_msg}    ${19}
    ${get_tag_timestamp_json}=      get genpoint json    ${recv_script_msg}    ${21}
    ${get_tag_aliasname_json}=      get genpoint json    ${recv_script_msg}    ${23}

    ${tag_value}=    Get Json Tag Value    ${get_tag_value_json}    Value
    ${tag_quality}=    Get Json Tag Value    ${get_tag_quality_json}    Value
    ${tag_timestamp}=    Get Json Tag Value    ${get_tag_timestamp_json}    Value
    ${tag_aliasname_check_value}=    Get Json Tag Value    ${get_tag_aliasname_json}    Value

    Should Be Equal As Numbers    ${tag_value}                      ${10}
    Should Be Equal As Numbers    ${tag_timestamp}                  ${gen_time_value}
    Should Be Equal As Numbers    ${tag_quality}                    ${gen_quality_value}
    Should Be Equal As Numbers    ${tag_aliasname_check_value}      ${1}

LUA_SetValueForInvalidAlias-SunspecModbusProtocol
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA_SetValueForInvalidAlias_SunspecModbusProtocol}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher1  qos=${1}  timeout=${0}    limit=${5}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_event_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher1
    log    ${recv_event_msg}
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers    ${event_gen_value}    ${2}

LUA_GetTriggerContext-VerifyPeriodicTriggerType-SunspecModbusProtocol 
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA_GetTriggerContext_VerifyPeriodicTriggerType_SunspecModbusProtocol}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher1  qos=${1}  timeout=${0}    limit=${5}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_event_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher1
    log    ${recv_event_msg}
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers    ${event_gen_value}    ${0}

LUA_GetTriggerContext-VerifyEventTriggerType-SunspecModbusProtocol 
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_GetTriggerContext_VerifyEventTriggerType_SunspecModbusProtocol}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher1  qos=${1}  timeout=${0}    limit=${5}
    change value in simulator    ${101}    W    fixed    ${0}    00 0a   # 10
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_event_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher1
    log    ${recv_event_msg}
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers    ${event_gen_value}    ${1}

LUA_AdditionOfGenPoints-SunspecModbusProtocol
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_AdditionOfGenPoints_SunspecModbusProtocol}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 17   # 23
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1B   # 27
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_event_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_event_msg}
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers    ${event_gen_value}    ${50}    # 23 + 27 = 50

LUA_SubtractionOfGenPoints-SunspecModbusProtocol
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_SubtractionOfGenPoints_SunspecModbusProtocol}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 17   # 23
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1B   # 27
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_event_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_event_msg}
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers    ${event_gen_value}    ${-4}    # 23 - 27 = -4


LUA_MultiplicationOfGenPoints-SunspecModbusProtocol
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_MultiplicationOfGenPoints_SunspecModbusProtocol}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 17   # 23
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1B   # 27
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2s
    ...    AND    MQTTLibrary.Disconnect

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_event_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_event_msg}
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers    ${event_gen_value}    ${621}    # 23 * 27 = 621

LUA_DivisionOfGenPoints-SunspecModbusProtocol
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_DivisionOfGenPoints_SunspecModbusProtocol}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    05 E8   # 1512
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 38   # 56
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_event_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_event_msg}
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers    ${event_gen_value}    ${27}    # 1512 / 56 = 27

LUA_FloatValuesHandling-SunspecModbusProtocol
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_DivisionOfGenPoints_SunspecModbusProtocol}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 17   # 23
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1B   # 27
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_event_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_event_msg}
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers    ${event_gen_value}    ${0.851852}    # 23 / 27 = 0.851852

LUA_IntegerValuesHandling-SunspecModbusProtocol
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_IntegerValuesHandling_SunspecModbusProtocol}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    change value in simulator    ${101}    W    fixed    ${0}    FF CE   # -50
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_event_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_event_msg}
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers    ${event_gen_value}    ${-50}    
    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    change value in simulator    ${101}    W    fixed    ${0}    00 64   # 100
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_event_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_event_msg}
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers    ${event_gen_value}    ${100}    

LUA-Get_Tag-SunspecModbusMaster-argumentMismatch
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_SunSpecModbusMaster_Get_tag_BasicType_String}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    change value in simulator    ${101}    W    fixed    ${0}    00 0a      # 10
    Wait Until Keyword Succeeds    2x    5s    Length should be    ${recv_event_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_event_msg}
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers   ${event_gen_value}    ${1}   

LUA-Set_tag_value-SunspecModbusMaster-argumentMismatch
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_Set_tag_value_SunspecModbusMaster_argumentMismatch}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    change value in simulator    ${101}    A    fixed    ${0}    00 0a      # 10
    Wait Until Keyword Succeeds    2x    5s    Length should be    ${recv_event_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_event_msg}
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers   ${event_gen_value}    ${-1} 

LUA-AddScript-TwoScripts-IdenticalCode-DifferentScriptNames
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_AddScript_TwoScripts_IdenticalCode_DifferentScriptNames}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    ${recv_event_msg_1}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    ${recv_event_msg_2}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher3  qos=${1}  timeout=${0}    limit=${5}
    ${recv_event_msg_3}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher4  qos=${1}  timeout=${0}    limit=${5}
    ${recv_event_msg_4}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher5  qos=${1}  timeout=${0}    limit=${5}
    ${recv_event_msg_5}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher6  qos=${1}  timeout=${0}    limit=${5}
    change value in simulator    ${101}    A    fixed    ${0}    00 0c      # 12
    Wait Until Keyword Succeeds    2x    5s    Length should be    ${recv_event_msg_1}    ${2}
    Wait Until Keyword Succeeds    2x    5s    Length should be    ${recv_event_msg_2}    ${2}
    Wait Until Keyword Succeeds    2x    5s    Length should be    ${recv_event_msg_3}    ${2}
    Wait Until Keyword Succeeds    2x    5s    Length should be    ${recv_event_msg_4}    ${2}
    Wait Until Keyword Succeeds    2x    5s    Length should be    ${recv_event_msg_5}    ${2}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    MQTTLibrary.Unsubscribe    KIOE/Publisher3
    MQTTLibrary.Unsubscribe    KIOE/Publisher4
    MQTTLibrary.Unsubscribe    KIOE/Publisher5
    MQTTLibrary.Unsubscribe    KIOE/Publisher6

    FOR    ${msg}    IN    @{recv_event_msg_1} 
        ${event_gen_value}=    Get Json Tag Value  ${msg}  Value
        Should Be Equal As Numbers   ${event_gen_value}    ${12} 
    END
    FOR    ${msg}    IN    @{recv_event_msg_2} 
        ${event_gen_value}=    Get Json Tag Value  ${msg}  Value
        Should Be Equal As Numbers   ${event_gen_value}    ${23} 
    END
    FOR    ${msg}    IN    @{recv_event_msg_3} 
        ${event_gen_value}=    Get Json Tag Value  ${msg}  Value
        Should Be Equal As Numbers   ${event_gen_value}    ${34} 
    END
    FOR    ${msg}    IN    @{recv_event_msg_4} 
        ${event_gen_value}=    Get Json Tag Value  ${msg}  Value
        Should Be Equal As Numbers   ${event_gen_value}    ${45} 
    END
    FOR    ${msg}    IN    @{recv_event_msg_5} 
        ${event_gen_value}=    Get Json Tag Value  ${msg}  Value
        Should Be Equal As Numbers   ${event_gen_value}    ${56} 
    END

LUA-IEEE2030.5Client-SunSpecModbusMaster-PeriodicChannelHealthinessCheck
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Setup 2030.5 server
    ...    AND    Set sunspec ip in configuration file    ${LUA_IEEE2030_5Client_SunSpecModbusMaster_PeriodicChannelHealthinessCheck}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Set 2030.5 ip    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${ScriptEngineMasterFilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${2}    ${3}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${2}    ${3}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${50}
    Wait Until Keyword Succeeds    13x    2s    verify publish value    ${recv_event_msg}[-1]    ${3}    Value
    MQTTLibrary.Unsubscribe    KIOE/Publisher2

    start 2030.5 server      blank=${1}
    Configure 2030.5 server    ${db_channel_healthiness}

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${50}
    
    ${pollcount_dcap}=              Get pollcount of resource    /dcap
    Wait Until Keyword Succeeds    12x    2s    Poll Count Changed    ${pollcount_dcap}     /dcap 

    Wait Until Keyword Succeeds    7x    2s    verify publish value    ${recv_event_msg}[-1]    ${0}    Value

    stop 2030.5 server

    Wait Until Keyword Succeeds    12x    2s    verify publish value    ${recv_event_msg}[-1]    ${3}    Value
    MQTTLibrary.Unsubscribe    KIOE/Publisher2

LUA-2030.5Client-SunSpecModbus-EventBasedChannelHealthinessCheck-EventTriggerLimitIs0
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Setup 2030.5 server
    ...    AND    Set sunspec ip in configuration file    ${LUA_2030_5Client_SunSpecModbus_EventBasedChannelHealthinessCheck_EventTriggerLimitIs0}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Set 2030.5 ip    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${ScriptEngineMasterFilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    start 2030.5 server      blank=${1}
    Configure 2030.5 server    ${db_channel_healthiness}
    Wait Until Keyword Succeeds    4x    5s    verify publish value    ${recv_event_msg}[-1]    ${0}    Value
    MQTTLibrary.Unsubscribe    KIOE/Publisher2

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    stop 2030.5 server
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_event_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers   ${event_gen_value}    ${3}

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    start 2030.5 server      blank=${1}
    Configure 2030.5 server    ${db_channel_healthiness}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_event_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers   ${event_gen_value}    ${0}

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    stop 2030.5 server
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_event_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers   ${event_gen_value}    ${3}

LUA-2030.5Client-SunSpecModbus-EventBasedChannelHealthinessCheck-EventTriggerLimitIs3
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Setup 2030.5 server
    ...    AND    Set sunspec ip in configuration file    ${LUA_2030_5Client_SunSpecModbus_EventBasedChannelHealthinessCheck_EventTriggerLimitIs3}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Set 2030.5 ip    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${ScriptEngineMasterFilesDir}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    
    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Apply configuration
    Check whether process port established    sgl.hex    1883
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_event_msg}    ${1}
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers   ${event_gen_value}    ${3}
    start 2030.5 server      blank=${1}
    Configure 2030.5 server    ${db_channel_healthiness}
    ${pollcount_dcap}=              Get pollcount of resource    /dcap
    Wait Until Keyword Succeeds    13x    1s    Poll Count Changed    ${pollcount_dcap}     /dcap 
    stop 2030.5 server
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_event_msg}    ${2}
    ${event_gen_value}=    Get Json Tag Value  ${recv_event_msg}[-1]  Value
    Should Be Equal As Numbers   ${event_gen_value}    ${3}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA_AdditionOfNodeswithQualityTest-SunspecModbusProtocol
    [Documentation]    = LUA-TC-13 =
    [Tags]    protocol_scriptengine_master
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_AdditionOfNodeswithQualityTest_SunspecModbusProtocol}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${ScriptEngineMasterFilesDir}/configWrapper
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop sunspec simulator container    sunspec_sim 
    ...    AND    stop sunspec simulator container    sunspec_sim_2
    ...    AND    stop sunspec simulator container    sunspec_sim_3 
    ...    AND    stop sunspec simulator container    sunspec_sim_4

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${100}
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_event_msg}[-1]    ${0}    Value
    Log    ${recv_event_msg}

    Initial setup sunspec modbus       ${sunspec_blank}
    change value in simulator    ${101}    A    fixed    ${0}    00 1a
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_event_msg}[-1]    ${26}    Value

    set sunspec base url and port    8845    1503    sunspec_sim_2 
    Initial setup sunspec modbus       ${sunspec_blank}
    change value in simulator    ${101}    A    fixed    ${0}    00 1b
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_event_msg}[-1]    ${53}    Value

    set sunspec base url and port    8846    1504    sunspec_sim_3 
    Initial setup sunspec modbus       ${sunspec_blank}
    change value in simulator    ${101}    A    fixed    ${0}    00 1c
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_event_msg}[-1]    ${81}    Value

    set sunspec base url and port    8847    1505    sunspec_sim_4     
    Initial setup sunspec modbus       ${sunspec_blank}
    change value in simulator    ${101}    A    fixed    ${0}    00 1d
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_event_msg}[-1]    ${110}    Value

    stop sunspec simulator container    sunspec_sim 
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_event_msg}[-1]    ${84}    Value
    stop sunspec simulator container    sunspec_sim_2
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_event_msg}[-1]    ${57}    Value
    stop sunspec simulator container    sunspec_sim_3
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_event_msg}[-1]    ${29}    Value
    stop sunspec simulator container    sunspec_sim_4
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_event_msg}[-1]    ${0}    Value

    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA_TriggerOnEvent-SunspecModbusProtocol
    [Documentation]    = AT-GPC-Sunspec =
    [Tags]        protocol_scriptengine_master
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_TriggerOnEvent_SunspecModbusProtocol}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    ${values}=    Create List    0100     0110    0120    0130    0140    0150    0160    0170    0180    0190
    Log    Subscribing...
    ${recv_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    FOR    ${value}    IN    @{values}
        change value in simulator    ${101}    A    fixed    ${0}    ${value}
        Sleep    7s
    END
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${10}
    log    ${recv_msg}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    FOR    ${i}    IN RANGE    10
        ${current_gen_value}    Get Json Tag Value    ${recv_msg}[${i}]    Value
        ${integer_value}    Evaluate    int('${values}[${i}]', 16)
        Should Be Equal As Numbers    ${current_gen_value}    ${integer_value}
    END

LUA_DivideByZeroHandling-SunspecModbusProtocol
    [Documentation]    = AT-GPC-Sunspec =
    [Tags]        protocol_scriptengine_master
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_DivideByZeroHandling_SunspecModbusProtocol}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 20  
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    Get current process id    sgl.hex
    Log    Subscribing...
    ${recv_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    log    ${recv_msg}
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg}[-1]    ${None}    Value     # 32/0  = None value
    Check whether process pid has not changed    sgl.hex    ${old_pid}  # GPC should not crash

LUA_GetValueReturnsNilForInvalidAlias-SunspecModbusProtocol
    [Documentation]    = AT-GPC-Sunspec =
    [Tags]        protocol_scriptengine_master     
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_GetValueReturnsNilForInvalidAlias_SunspecModbusProtocol}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    Log    Subscribing...
    ${recv_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg}[-1]    ${true}    Value 
    # True is set if get_tag("invalid_alias") returns nil, meaning "On"/True for the digital point. 
    # Otherwise, the value set will be False, which is "Off"/False for the digital input point.

LUA-SunSpecModbusMaster-Get_tag-TypeMismatch-Verification
    [Documentation]    = AT-GPC-Sunspec =
    [Tags]        protocol_scriptengine_master
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_SunSpecModbusMaster_Get_tag_TypeMismatch_Verification}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    Start_Traff_Monitor    ${1}    ${252}

    [Teardown]    Run Keywords    fetch log and check Leak     ${1}    ${252}
    ...    AND    stop sunspec simulator

    change value in simulator    ${101}    A    fixed    ${0}    00 31  # initiaing an event trigger for executing the script
    change value in simulator    ${101}    A    fixed    ${0}    00 32
    Sleep    2s
    ${script_log}    Get_Traff_Monitor_log    ${252}
    Log    ${script_log}
    Should Contain    ${script_log}    Error executing script
    Should Contain    ${script_log}    attempt to perform arithmetic on a table value (global 'value')

LUA-SunSpecModbusCommunicationLoss-SetTagValueBackToSunspec-PeriodicTrigger
    [Documentation]    = AT-GPC-Sunspec =
    [Tags]        protocol_scriptengine_master
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_SunSpecModbusCommunicationLoss_SetTagValueBackToSunspec_PeriodicTrigger}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 20  
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 08
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher3
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher4
    ...    AND    MQTTLibrary.Disconnect

    ${recv_msg1}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher3  qos=${1}  timeout=${0}    limit=${100}
    ${recv_msg2}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher4  qos=${1}  timeout=${0}    limit=${100}

    Initial setup sunspec modbus       ${sunspec_blank}
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg1}[-1]    ${0}    Value

    set sunspec base url and port    8845    1503    sunspec_sim_2 
    Initial setup sunspec modbus       ${sunspec_blank}
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg2}[-1]    ${0}    Value
    stop sunspec simulator container    sunspec_sim
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg1}[-1]    ${8320}    Value
    
LUA-SunSpecModbusCommunicationLoss-SetTagValueBackToSunspec-TriggerOnEvent
    [Documentation]    = AT-GPC-Sunspec =
    [Tags]        protocol_scriptengine_master
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_SunSpecModbusCommunicationLoss_SetTagValueBackToSunspec_TriggerOnEvent}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 20  
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 08
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    ${recv_msg1}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher3  qos=${1}  timeout=${0}    limit=${10}
    ${recv_msg2}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher4  qos=${1}  timeout=${0}    limit=${10}

    Initial setup sunspec modbus       ${sunspec_blank}
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg1}[-1]    ${0}    Value

    set sunspec base url and port    8845    1503    sunspec_sim_2 
    Initial setup sunspec modbus       ${sunspec_blank}
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg2}[-1]    ${0}    Value
    stop sunspec simulator container    sunspec_sim
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg1}[-1]    ${8320}    Value

LUA-SunSpecModbusMaster-digitalInput
    [Documentation]    = AT-GPC-Sunspec =
    [Tags]        protocol_scriptengine_master      
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_SunSpecModbusMaster_digitalInput}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    ${recv_msg1}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${10}
    change value in simulator    ${101}    Evt1    fixed    ${0}    00 00 00 01
    # GPC stores the value of the digital input as boolean values.
    # Thus, the value "On" for a digital input point is represented by True,
    # and the value "Off" is represented by False.
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg1}[-1]    ${true}    Value    # On
    change value in simulator    ${101}    Evt1    fixed    ${0}    00 00 00 00
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg1}[-1]    ${false}    Value    # Off

#######################################################################################################################################################################################################################################
LUA_AdditionOfNodes-OPCUAProtocol
    [Documentation]    = AT-GPC-OPCUA =
    [Tags]        protocol_scriptengine_master    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Write value to OPCUA simulator    2   6002    ${55}
    ...    AND    Write value to OPCUA simulator    2   6003    ${44}
    ...    AND    set opcua ip in configuration file    ${LUA_AdditionOfNodes_OPCUAProtocol}    Node_1
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    Wait Until Keyword Succeeds    3x    5s    verify publish value    ${recv_msg}[-1]    ${99}    Value   #55 + 44 = 99
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_msg}

LUA_SubtractionOfNodes-OPCUAProtocol
    [Documentation]    = AT-GPC-OPCUA =
    [Tags]        protocol_scriptengine_master    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Write value to OPCUA simulator    2   6002    ${86}
    ...    AND    Write value to OPCUA simulator    2   6003    ${54}
    ...    AND    set opcua ip in configuration file    ${LUA_SubtractionOfNodes_OPCUAProtocol}    Node_1
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    log    ${recv_msg}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_msg}
    ${script_gen_value}=    Get Json Tag Value  ${recv_msg}[-1]  Value
    Should Be Equal As Numbers    ${script_gen_value}    ${32}    #86 - 54 = 32

LUA_MultiplicationOfNodes-OPCUAProtocol
    [Documentation]    = AT-GPC-OPCUA =
    [Tags]        protocol_scriptengine_master    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Write value to OPCUA simulator    2   6002    ${46}
    ...    AND    Write value to OPCUA simulator    2   6003    ${66}
    ...    AND    set opcua ip in configuration file    ${LUA_MultiplicationOfNodes_OPCUAProtocol}    Node_1
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    log    ${recv_msg}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_msg}
    ${script_gen_value}=    Get Json Tag Value  ${recv_msg}[-1]  Value
    Should Be Equal As Numbers    ${script_gen_value}    ${3036}    #46 * 36 = 3036

LUA_DivisionOfNodes-OPCUAProtocol
    [Documentation]    = AT-GPC-OPCUA =    
    [Tags]        protocol_scriptengine_master    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Write value to OPCUA simulator    2   6002    ${48}
    ...    AND    Write value to OPCUA simulator    2   6003    ${12}
    ...    AND    set opcua ip in configuration file    ${LUA_DivisionOfNodes_OPCUAProtocol}    Node_1
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    log    ${recv_msg}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_msg}
    ${script_gen_value}=    Get Json Tag Value  ${recv_msg}[-1]  Value
    Should Be Equal As Numbers    ${script_gen_value}    ${4}    #48 / 12 = 4

LUA_FloatValuesHandling-OPCUAProtocol
    [Documentation]    = AT-GPC-OPCUA =
    [Tags]        protocol_scriptengine_master    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Write value to OPCUA simulator    2   6002    ${37}
    ...    AND    Write value to OPCUA simulator    2   6003    ${14}
    ...    AND    set opcua ip in configuration file    ${LUA_DivisionOfNodes_OPCUAProtocol}    Node_1
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    log    ${recv_msg}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_msg}
    ${script_gen_value}=    Get Json Tag Value  ${recv_msg}[-1]  Value
    Should Be Equal As Numbers    ${script_gen_value}    ${2.642857}    #37 / 14 = 2.642857

LUA_IntegerValuesHandling-OPCUAProtocol
    [Documentation]    = AT-GPC-OPCUA =
    [Tags]        protocol_scriptengine_master    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    set opcua ip in configuration file    ${LUA_IntegerValuesHandling_OPCUAProtocol}    Node_1
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    Write value to OPCUA simulator    2   6002    ${37}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    log    ${recv_msg}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_msg}
    ${script_gen_value}=    Get Json Tag Value  ${recv_msg}[-1]  Value
    Should Be Equal As Numbers    ${script_gen_value}    ${37}   #Positive value

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    Write value to OPCUA simulator    2   6002    ${-50}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    log    ${recv_msg}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_msg}
    ${script_gen_value}=    Get Json Tag Value  ${recv_msg}[-1]  Value
    Should Be Equal As Numbers    ${script_gen_value}    ${-50}    #Negative value

LUA_TriggerOnEvent-OPCUAProtocol
    [Documentation]    = AT-GPC-OPCUA =
    [Tags]        protocol_scriptengine_master    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    set opcua ip in configuration file    ${LUA_IntegerValuesHandling_OPCUAProtocol}    Node_1
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    ${values}=    Create List    ${36}    ${47}    ${-58}    ${69}    ${80}    ${0.91}    ${-102}    ${113}    ${124}    ${-135}
    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    FOR    ${value}    IN    @{values}
        Write value to OPCUA simulator    2   6002    ${value}
        Sleep    2s
    END
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${10}
    log    ${recv_msg}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    FOR    ${i}    IN RANGE    10
        ${current_gen_value}    Get Json Tag Value    ${recv_msg}[${i}]    Value
        Should Be Equal As Numbers    ${current_gen_value}    ${values}[${i}]
    END

LUA_PeriodicTriggerExecution-OPCUAProtocol
    [Documentation]    = AT-GPC-OPCUA =
    [Tags]        protocol_scriptengine_master    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Write value to OPCUA simulator    2   6002    ${99}
    ...    AND    set opcua ip in configuration file    ${LUA_PeriodicTriggerExecution_OPCUAProtocol}    Node_1
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${4}
    FOR    ${i}    IN RANGE    3
        ${current_gen_value}    Get Json Tag Value    ${recv_msg}[${i}]    Value
        ${current_time_value}    Get Json Tag Value    ${recv_msg}[${i}]    Time
        ${next_time_value}    Get Json Tag Value    ${recv_msg}[${i+1}]    Time
        ${publish_interval}    evaluate    ${next_time_value}-${current_time_value}
        SHould Be True    ${publish_interval}>=4950 and ${publish_interval}<=5050
        Should Be Equal As Numbers    ${current_gen_value}    ${99}
    END

LUA_ConditionalLogicExecution-OPCUAProtocol
    [Documentation]    = AT-GPC-OPCUA =
    [Tags]        protocol_scriptengine_master    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Write value to OPCUA simulator    2   6002    ${99}
    ...    AND    Write value to OPCUA simulator    2   6003    ${89}
    ...    AND    set opcua ip in configuration file    ${LUA_ConditionalLogicExecution_OPCUAProtocol}    Node_1
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Write value to OPCUA simulator    2   6002    ${0}
    Write value to OPCUA simulator    2   6003    ${0}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${2}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_msg}
    ${script_gen_value}=    Get Json Tag Value  ${recv_msg}[-1]  Value
    Should Be Equal As Numbers    ${script_gen_value}    ${0}   #if condition
    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Write value to OPCUA simulator    2   6002    ${74}
    Write value to OPCUA simulator    2   6003    ${82}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${2}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_msg}
    ${script_gen_value}=    Get Json Tag Value  ${recv_msg}[-1]  Value
    Should Be Equal As Numbers    ${script_gen_value}    ${156}   #else condition

LUA_ForAndWhileLoops-OPCUAProtocol
    [Documentation]    = AT-GPC-OPCUA =
    [Tags]        protocol_scriptengine_master    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    set opcua ip in configuration file    ${LUA_ForAndWhileLoops_OPCUAProtocol}    Node_1
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    Write value to OPCUA simulator    2   6002    ${15}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${15}
    FOR    ${i}    IN RANGE    15
        ${current_gen_value}    Get Json Tag Value    ${recv_msg}[${i}]    Value
        log    ${recv_msg}[${i}]
        Should Be Equal As Numbers    ${current_gen_value}    ${i}
    END

LUA_DivideByZeroHandling-OPCUAProtocol
    [Documentation]    = AT-GPC-OPCUA =
    [Tags]        protocol_scriptengine_master    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    set opcua ip in configuration file    ${LUA_DivideByZeroHandling_OPCUAProtocol}    Node_1
    ...    AND    Write value to OPCUA simulator    2   6002    ${80}
    ...    AND    Write value to OPCUA simulator    2   6003    ${60}
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    Get current process id    sgl.hex
    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    Write value to OPCUA simulator    2   6003    ${0}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    log    ${recv_msg}
    ${script_gen_value}=    Get Json Tag Value  ${recv_msg}[-1]  Value
    Should Be Equal    ${script_gen_value}    ${None}
    Check whether process pid has not changed    sgl.hex    ${old_pid}  # GPC should not crash

LUA_FunctionGetValue-OPCUAProtocol
    [Documentation]    = AT-GPC-OPCUA =
    [Tags]        protocol_scriptengine_master    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    set opcua ip in configuration file    ${LUA_FunctionGetValue_OPCUAProtocol}    Node_1
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher4
    ...    AND    MQTTLibrary.Disconnect

    ${recv_event_msg}=      MQTTLibrary.Subscribe    topic=KIOE/Publisher4  qos=${1}  timeout=${0}    limit=${5}
    ${recv_script_msg}=     MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Write value to OPCUA simulator    2   6002    ${88}
    Wait Until Keyword Succeeds    7x    5s    verify publish value    ${recv_event_msg}[-1]    ${88}    Value
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher4
    ${gen_time_value}    Get Json Tag Value    ${recv_event_msg}[-1]    Time
    ${gen_quality_value}    Get Json Tag Value    ${recv_event_msg}[-1]    Quality
    ${gen_gpid_value}    Get Json Tag Value    ${recv_event_msg}[-1]    Gateway PointId
    ${recv_event_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_script_msg}    ${4}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ${get_tag_value_json}=          get genpoint json    ${recv_script_msg}    ${20}
    ${get_tag_quality_json}=        get genpoint json    ${recv_script_msg}    ${23}
    ${get_tag_timestamp_json}=      get genpoint json    ${recv_script_msg}    ${24}
    ${get_tag_aliasname_json}=      get genpoint json    ${recv_script_msg}    ${25}

    ${tag_value}=    Get Json Tag Value    ${get_tag_value_json}    Value
    ${tag_quality}=    Get Json Tag Value    ${get_tag_quality_json}    Value
    ${tag_timestamp}=    Get Json Tag Value    ${get_tag_timestamp_json}    Value
    ${tag_aliasname_check_value}=    Get Json Tag Value    ${get_tag_aliasname_json}    Value

    Should Be Equal As Numbers    ${tag_value}                      ${88}
    Should Be Equal As Numbers    ${tag_timestamp}                  ${gen_time_value}
    Should Be Equal As Numbers    ${tag_quality}                    ${gen_quality_value}
    Should Be Equal As Numbers    ${tag_aliasname_check_value}      ${1}

LUA_GetTriggerContext-VerifyEventTriggerType-OPCUAProtocol
    [Documentation]    = AT-GPC-OPCUA =
    [Tags]        protocol_scriptengine_master    
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    set opcua ip in configuration file    ${LUA_GetTriggerContext_VerifyEventTriggerType_OPCUAProtocol}    Node_1
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    ${recv_script_msg}=     MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    Write value to OPCUA simulator    2   6002    ${74}
    Wait Until Keyword Succeeds    2x    5s    Length should be    ${recv_script_msg}    ${1}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ${script_gen_value}=    Get Json Tag Value  ${recv_script_msg}[-1]  Value
    Should Be Equal    ${script_gen_value}    ${1}

LUA_QualityStatusBadOnLostComm-OPCUAProtocol
    [Documentation]    = AT-GPC-OPCUA =
    [Tags]        protocol_scriptengine_master
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    set opcua ip in configuration file    ${LUA_QualityStatusBadOnLostComm_OPCUAProtocol}    Node_1
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    ${recv_script_msg}=     MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    start OPCUA simulator
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_script_msg}[-1]    ${0}    Value     #Good Quality
    log    ${recv_script_msg}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ${recv_script_msg}=     MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    stop OPCUA simulator
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_script_msg}[-1]    ${8320}    Value     #Communication Lost
    log    ${recv_script_msg}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2

LUA_QualityStatusGoodOnReestablish-OPCUAProtocol
    [Documentation]    = AT-GPC-OPCUA =
    [Tags]        protocol_scriptengine_master
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    set opcua ip in configuration file    ${LUA_QualityStatusBadOnLostComm_OPCUAProtocol}    Node_1
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    ${recv_script_msg}=     MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    start OPCUA simulator
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_script_msg}[-1]    ${0}    Value     #Good Quality
    log    ${recv_script_msg}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ${recv_script_msg}=     MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    stop OPCUA simulator
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_script_msg}[-1]    ${8320}    Value     #Communication Lost
    log    ${recv_script_msg}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ${recv_script_msg}=     MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${5}
    start OPCUA simulator
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_script_msg}[-1]    ${0}    Value     #Good Quality
    log    ${recv_script_msg}
    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    
LUA_AdditionOfNodeswithQualityTest-OPCUA
    [Documentation]    = AT-GPC-OPCUA =
    [Tags]        protocol_scriptengine_master
    [setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    Write value to OPCUA simulator    2   6002    ${55}
    ...    AND    set opcua ip in configuration file    ${LUA_AdditionOfNodeswithQualityTest_OPCUA}    Node_1
    ...    AND    set opcua simulator name and port   ${4841}     ${8089}     opcua-server-docker2
    ...    AND    set opcua ip in configuration file    ${test_config_file}    Node_3
    ...    AND    set opcua simulator name and port   ${4842}     ${8090}     opcua-server-docker3
    ...    AND    set opcua ip in configuration file    ${test_config_file}    Node_4
    ...    AND    set opcua simulator name and port   ${4843}     ${8091}     opcua-server-docker4
    ...    AND    set opcua ip in configuration file    ${test_config_file}    Node_5
    ...    AND    set opcua simulator name and port   ${4840}     ${8088}     opcua-server-docker
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${OPCUA_File_DIR}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop opcua simulator container    opcua-server-docker
    ...    AND    stop opcua simulator container    opcua-server-docker2
    ...    AND    stop opcua simulator container    opcua-server-docker3
    ...    AND    stop opcua simulator container    opcua-server-docker4
    ...    AND    stop OPCUA simulator
    ...    AND    MQTTLibrary.Unsubscribe    KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${10}
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg}[-1]    ${55}    Value

    set opcua simulator name and port   ${4841}     ${8089}     opcua-server-docker2
    start OPCUA simulator
    Write value to OPCUA simulator    2   6002    ${56}
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg}[-1]    ${111}    Value

    set opcua simulator name and port   ${4842}     ${8090}     opcua-server-docker3
    start OPCUA simulator
    Write value to OPCUA simulator    2   6002    ${57}
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg}[-1]    ${168}    Value

    set opcua simulator name and port   ${4843}     ${8091}     opcua-server-docker4
    start OPCUA simulator
    Write value to OPCUA simulator    2   6002    ${58}
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg}[-1]    ${226}    Value

    stop opcua simulator container    opcua-server-docker
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg}[-1]    ${171}    Value

    stop opcua simulator container    opcua-server-docker2
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg}[-1]    ${115}    Value
    
    stop opcua simulator container    opcua-server-docker3
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg}[-1]    ${58}    Value

    stop opcua simulator container    opcua-server-docker4
    Wait Until Keyword Succeeds    5x    5s    verify publish value    ${recv_msg}[-1]    ${0}    Value

#######################################################################################################################################################################################################################################
LUA-setcommands-DigitalOutput-ValidValue-Acceptance
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master    
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_SetCommands_ValidDigitalOutput}   
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    Evt1    fixed    ${0}    00 00 00 00
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Log    Subscribing...
    log to console    changing value in simulator...
    change value in simulator    ${101}    Evt1    fixed    ${0}    00 00 00 01
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${1}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    Log    Subscribing...
    change value in simulator    ${101}    Evt1    fixed    ${0}    00 00 00 00
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${1}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${0}    ${current_gen_value}

LUA-setcommands-DigitalOutput-InvalidValue-ErrorHandling
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master       
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA_SetCommands_InvalidDigitalOutput}   
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${704}    PFWInjEna    fixed    ${0}    00 00
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    post teardown actions

    ${script_log}    Get_Traff_Monitor_log    ${252}
    should Contain    ${script_log}    invalid value [0.000000] for binary point 
    change value in simulator    ${704}    PFWInjEna    fixed    ${0}    00 01
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    ${252}    invalid value [1.000000] for binary point

LUA-setcommands-DigitalOutput-ValidType-Acceptance
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master    
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-setcommands-DigitalOutput-ValidType-Acceptance}  
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher1  qos=${1}  timeout=${0}    limit=${0}
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${true}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1

LUA-setcommands-DigitalOutput-InvalidType-ErrorHandling
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master   
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-setcommands-DigitalOutput-InvalidType-ErrorHandling}  
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    post teardown actions

    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    ${252}    invalid command type : INVALID


LUA-setcommands-AnalogOutput-ValidValue-Acceptance
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master       
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-setcommands-AnalogOutput-ValidValue-Acceptance}  
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher1  qos=${1}  timeout=${0}    limit=${0}
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${50}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1

LUA-setcommands-AnalogOutput-InvalidValue-ErrorHandling
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master    
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-setcommands-AnalogOutput-InvalidType-ErrorHandling}  
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    post teardown actions

    
    ${script_log}    Get_Traff_Monitor_log    ${252}
    should Contain    ${script_log}    invalid command type : INVALID 

LUA-setcommands-AnalogOutput-ValidType-Acceptance
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master      
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-setcommands-AnalogOutput-ValidType-Acceptance}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher1  qos=${1}  timeout=${0}    limit=${0}
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${50}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1

LUA-setcommands-AnalogOutput-InvalidType-ErrorHandling
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master    
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-setcommands-AnalogOutput-InvalidType-ErrorHandling}  
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions
    
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    ${252}    invalid command type : INVALID

LUA-setcommands-ErrorHandling-InvalidAlias-ErrorHandling
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master    
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-setcommands-ErrorHandling-InvalidAlias-ErrorHandling}   
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    ${252}    point INVALIDALIAS not found

LUA-setcommands-TimeoutHandling-ErrorHandling
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master           
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    1502
    ...    AND    Set sunspec ip in configuration file    ${LUA-setcommands-TimeoutHandling-ErrorHandling}  
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    3333
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging


    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions
    ...    AND    stop portForwarder

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${0}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    pause portForwarder
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${2}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA-setcommands-commandStatus-InvaildHandle
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master    
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-setcommands-commandStatus-InvaildHandle}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${1}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    # 1 will be set if the handle is invalid and 0 if its valid

LUA-setcommands-commandStatus-VaildHandle
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master        
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-setcommands-commandStatus-VaildHandle}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${0}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    # 1 will be set if the handle is invalid and 0 if its valid

LUA-SetCommands-CommandStatus-Timeout
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master        
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    1502
    ...    AND    Set sunspec ip in configuration file    ${LUA-setcommands-TimeoutHandling-ErrorHandling}  
    ...    AND    Set broker ip in configuration file    ${test_config_file}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    3333
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging


    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions
    ...    AND    stop portForwarder

    Log    Subscribing...
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${0}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    pause portForwarder
    sleep    10s
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${2}
    Wait Until Keyword Succeeds    5x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${2}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA-SetCommands-CommandStatus-Success
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master        
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-SetCommands-CommandStatus-Success}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${0}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA-SetCommands-CommandStatus-Failure
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master        
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-SetCommands-CommandStatus-Success}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${1}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA-SetCommands-CommandStatus-Pending
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master      
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-SetCommands-CommandStatus-Pending}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Wait Until Keyword Succeeds    2x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${3}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA-SetCommands-CommandStatus-BeforeCommandSet
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master        
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-SetCommands-CommandStatus-BeforeCommandSet}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    
    ${script_log}    Get_Traff_Monitor_log    ${252}
    should Contain    ${script_log}    get_command_status -> arg #1 expected object 

LUA-SetCommands-CommandStatus-10SecondsAfterCommandSet
    [Documentation]    = LUA-TC-9 =
    [Tags]    protocol_scriptengine_master        
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-SetCommands-CommandStatus-10SecondsAfterCommandSet}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${0}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA-SetCommands-CommandStatus-20SecondsAfterCommandSet
    [Tags]    protocol_scriptengine_master        
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-SetCommands-CommandStatus-20SecondsAfterCommandSet}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${0}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA-getevent-EventQueue-Empty-ErrorHandling
    [Tags]    protocol_scriptengine_master            
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set sunspec ip in configuration file    ${LUA-getevent-EventQueue-Empty-ErrorHandling}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Start_Traff_Monitor    ${1}    ${252}

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    post teardown actions

    
    ${script_log}    Get_Traff_Monitor_log    ${252}
    should Contain    ${script_log}    attempt to index a nil value (global 'ev')  ##ev is the variable to which get_event is being assigned periodically every 5 seconds
LUA-getevent-EventQueue-NonEmpty-EventRetrieval
    [Tags]    protocol_scriptengine_master        
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-getevent-EventQueue-NonEmpty-EventRetrieval}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    change value in simulator    ${704}    PFWInjRvrtRem    fixed    ${0}    00 00 00 01
    sleep    5s
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${1}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    change value in simulator    ${704}    PFWInjRvrtRem    fixed    ${0}    00 00 00 10
    sleep    5s
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${16}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA-getevent-EventDetails-FieldVerification
    [Tags]    protocol_scriptengine_master        
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-getevent-EventDetails-FieldVerification}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    change value in simulator    ${704}    PFWInjRvrtRem    fixed    ${0}    00 00 00 10
    ${timestamp}=    Check Timestamp Of Device
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${4}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    value
    Should Be Equal As Numbers    ${16}    ${current_gen_value}
    ${current_gen_quality}    Get Custom Json Tag Value    ${recv_msg}[-2]    quality
    Should Be Equal As Numbers    ${0}    ${current_gen_quality}
    ${current_gen_timestamp}    Get Custom Json Tag Value    ${recv_msg}[-3]    timestamp
    ${current_gen_timestamp}=    Convert To Integer    ${current_gen_timestamp}
    ${timestamp}=    Convert To Integer    ${timestamp}
    ${diff}=    Evaluate    abs(${timestamp} - ${current_gen_timestamp})
    Should Be True    ${diff} < 5000    Device and event timestamps should be within 5 seconds
    ${current_gen_name}    Get Custom Json Tag Value    ${recv_msg}[-4]    name
    Should Be Equal As Numbers    ${1}    ${current_gen_name}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

    #-- Compare event name (assuming CH1N1PR18 is a string)
    # if ev.name == "CH1N1PR18" then
    # flag = 1
    # else
    # flag = 0
    # end

LUA-getevent-MultipleEventRetrieval
    [Tags]    protocol_scriptengine_master        
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-getevent-MultipleEventRetrieval}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502  
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    change value in simulator    ${704}    PFWInjRvrtRem    fixed    ${0}    00 00 00 01
    Wait Until Keyword Succeeds    6x    3s    Length should be    ${recv_msg}    ${1}
    change value in simulator    ${704}    PFWInjRvrtRem    fixed    ${0}    00 00 00 10
    Wait Until Keyword Succeeds    6x    3s    Length should be    ${recv_msg}    ${2}  
    change value in simulator    ${704}    PFWInjRvrtRem    fixed    ${0}    00 00 01 00
    Wait Until Keyword Succeeds    6x    3s    Length should be    ${recv_msg}    ${3}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${256}    ${current_gen_value}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-2]    cmd
    Should Be Equal As Numbers    ${16}    ${current_gen_value}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-3]    cmd
    Should Be Equal As Numbers    ${1}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA-getevent-EventProcessing-LoopTermination
    [Tags]    protocol_scriptengine_master        
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-getevent-MultipleEventRetrieval}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502  
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    change value in simulator    ${704}    PFWInjRvrtRem    fixed    ${0}    00 00 00 01
    Wait Until Keyword Succeeds    6x    3s    Length should be    ${recv_msg}    ${1}
    change value in simulator    ${704}    PFWInjRvrtRem    fixed    ${0}    00 00 00 10
    Wait Until Keyword Succeeds    6x    3s    Length should be    ${recv_msg}    ${2}  
    change value in simulator    ${704}    PFWInjRvrtRem    fixed    ${0}    00 00 01 00
    Wait Until Keyword Succeeds    6x    3s    Length should be    ${recv_msg}    ${3}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${256}    ${current_gen_value}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-2]    cmd
    Should Be Equal As Numbers    ${16}    ${current_gen_value}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-3]    cmd
    Should Be Equal As Numbers    ${1}    ${current_gen_value}
    Wait Until Keyword Succeeds    10x    3s    Run Keyword And Expect Error    *    Length should be    ${recv_msg}    ${4}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA-getevent-EventQueue-ConsistentRetrieval
    [Tags]    protocol_scriptengine_master        
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-getevent-MultipleEventRetrieval}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    Check whether process port established    sgl.hex    1502  
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    change value in simulator    ${704}    PFWInjRvrtRem    fixed    ${0}    00 00 00 01
    Wait Until Keyword Succeeds    6x    3s    Length should be    ${recv_msg}    ${1}
    change value in simulator    ${704}    PFWInjRvrtRem    fixed    ${0}    00 00 00 10
    Wait Until Keyword Succeeds    6x    3s    Length should be    ${recv_msg}    ${2}  
    change value in simulator    ${704}    PFWInjRvrtRem    fixed    ${0}    00 00 01 00
    Wait Until Keyword Succeeds    6x    3s    Length should be    ${recv_msg}    ${3}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${256}    ${current_gen_value}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-2]    cmd
    Should Be Equal As Numbers    ${16}    ${current_gen_value}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-3]    cmd
    Should Be Equal As Numbers    ${1}    ${current_gen_value}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA-getevent-DebugPrint-OutputVerification
    [Tags]    protocol_scriptengine_master            
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-getevent-EventDetails-FieldVerification}
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    change value in simulator    ${704}    PFWInjRvrtRem    fixed    ${0}    00 00 00 10
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${4}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    value
    Should Be Equal As Numbers    ${16}    ${current_gen_value}
    ${current_gen_quality}    Get Custom Json Tag Value    ${recv_msg}[-2]    quality
    Should Be Equal As Numbers    ${0}    ${current_gen_quality}
    ${current_gen_timestamp}    Get Custom Json Tag Value    ${recv_msg}[-3]    timestamp
    ${current_gen_timestamp}=    Convert To Integer    ${current_gen_timestamp}
    ${current_gen_name}    Get Custom Json Tag Value    ${recv_msg}[-4]    name
    Should Be Equal As Numbers    ${1}    ${current_gen_name}

    ${script_log}    Get_Traff_Monitor_log    ${252}
    Log    ${script_log}
    Should Contain    ${script_log}    this is the name  CH1N1PR18
    Should Contain    ${script_log}    this is the quality  ${current_gen_name}
    Should Contain    ${script_log}    this is the value  ${current_gen_value}
    Should Contain    ${script_log}    this is the timestamp  ${current_gen_timestamp}
    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2

LUA-CommandQueue-SingleRetrievalBehavior-VerifyGetCommandReturnsNilOnSecondCall
    [Tags]    protocol_scriptengine_master       
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    log to console    deleting communication logs
    ...    AND    delete communication logs
    ...    AND    Set broker ip in configuration file    ${LUA-CommandQueue-SingleRetrievalBehavior-VerifyGetCommandReturnsNilOnSecondCall}
    ...    AND    Set 2030.5 ip    ${test_config_file}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevice}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883 
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop 2030.5 server
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions
    
    ${mrid_1}=       get Tag Value In Config    ${db_enddevice}    mRID
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_1}      opModFixedW      1212
    Wait Until Keyword Succeeds    6x    10s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${1212}    ${current_gen_value}
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    ${252}    attempt to index a nil value (global 'cmd')


LUA-CommandTriggers-MultipleTriggerPoints-ExecutionVerification
    [Tags]    protocol_scriptengine_master      
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    log to console    deleting communication logs
    ...    AND    delete communication logs
    ...    AND    Set broker ip in configuration file    ${LUA-CommandTriggers-MultipleTriggerPoints-ExecutionVerification}
    ...    AND    Set 2030.5 ip    ${test_config_file}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevice}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883 
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop 2030.5 server
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions
    
    ${mrid_1}=       get Tag Value In Config    ${db_enddevice}    mRID
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_1}      opModFixedW      1212
    Wait Until Keyword Succeeds    6x    3s    Length should be    ${recv_msg}    ${1}
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_1}      opModMaxLimW      2345
    Wait Until Keyword Succeeds    6x    3s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${2345}    ${current_gen_value}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-2]    cmd
    Should Be Equal As Numbers    ${1212}    ${current_gen_value}

LUA-GetTriggerReason-CommandTrigger
    [Tags]    protocol_scriptengine_master    
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    log to console    deleting communication logs
    ...    AND    delete communication logs
    ...    AND    Set broker ip in configuration file    ${LUA-CommandQueue-SingleRetrievalBehavior-VerifyGetCommandReturnsNilOnSecondCall}
    ...    AND    Set 2030.5 ip    ${test_config_file}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevice}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883 
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop 2030.5 server
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions
    
    ${mrid_1}=       get Tag Value In Config    ${db_enddevice}    mRID
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_1}      opModFixedW      1212
    Wait Until Keyword Succeeds    6x    10s    Length should be    ${recv_msg}    ${1}
    ${script_log}    Get_Traff_Monitor_log    ${252}
    should Contain    ${script_log}    this is the trigger reason : 2 

LUA-GetCommand-TriggerReason-CommandProcessing-SetGlobal-UpdateCommandStatus
    [Tags]    protocol_scriptengine_master       
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    log to console    deleting communication logs
    ...    AND    delete communication logs
    ...    AND    Set broker ip in configuration file    ${LUA-CommandQueue-SingleRetrievalBehavior-VerifyGetCommandReturnsNilOnSecondCall}
    ...    AND    Set 2030.5 ip    ${test_config_file}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevice}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883 
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop 2030.5 server
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions
    
    ${mrid_1}=       get Tag Value In Config    ${db_enddevice}    mRID
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_1}      opModFixedW      1212
    Wait Until Keyword Succeeds    6x    10s    Length should be    ${recv_msg}    ${1}
    ${script_log}    Get_Traff_Monitor_log    ${252}
    should Contain    ${script_log}    this is the trigger reason : 2
    should Contain    ${script_log}    this is the value : 1212.0 
    should Contain    ${script_log}    this is the name : AO 
    should Contain    ${script_log}    this is the gpid : 17.0


LUA-getCommand-ArgumentsExpected
    [Tags]    protocol_scriptengine_master      
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    log to console    deleting communication logs
    ...    AND    delete communication logs
    ...    AND    Set broker ip in configuration file    ${LUA-CommandQueue-SingleRetrievalBehavior-VerifyGetCommandReturnsNilOnSecondCall}
    ...    AND    Set 2030.5 ip    ${test_config_file}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevice}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883 
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop 2030.5 server
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions
    
    ${mrid_1}=       get Tag Value In Config    ${db_enddevice}    mRID
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_1}      opModFixedW      1212
    Wait Until Keyword Succeeds    6x    10s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${1212}    ${current_gen_value}
#########################################################################################################################################################################################################
LUA-ScriptEngineMaster-InfiniteLoopWithDelayGreaterThanExecutionTimeout
    [Tags]    protocol_scriptengine_master                
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-ScriptEngineMaster-InfiniteLoopWithDelayGreaterThanExecutionTimeout}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions


    
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher1  qos=${1}  timeout=${0}    limit=${0}
    Wait Until Keyword Succeeds    20x    1s    Length should be    ${recv_msg}    ${1}
    ${start}=    Get Time    epoch
    Wait Until Keyword Succeeds    20x    1s    Length should be    ${recv_msg}    ${2}
    ${end}=    Get Time    epoch
    ${diff}=    Evaluate    ${end}-${start}
    Log    Time difference: ${diff} seconds
    Should Be True    ${diff} >= 15

LUA-ScriptWithInfiniteLoopAndNoDelay
    [Tags]    protocol_scriptengine_master              
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-ScriptWithInfiniteLoopAndNoDelay}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions


    
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher1  qos=${1}  timeout=${0}    limit=${0}
    Wait Until Keyword Succeeds    60s    1s    Length should be    ${recv_msg}    ${1}
    ${timestamp1}=    check timestamp of device
    Wait Until Keyword Succeeds    60s    1s    Length should be    ${recv_msg}    ${2}
    ${timestamp2}=    check timestamp of device
    ${diff}=    Evaluate    abs(${timestamp2} - ${timestamp1})
    Should Be True    ${diff} < 11000

LUA-Scripting-GetTriggerReason-EventBased
    [Tags]    protocol_scriptengine_master           
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-Scripting-GetTriggerReason-EventBased}   
    ...    AND    Set sunspec ip in configuration file    ${test_config_file}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop sunspec simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    change value in simulator    ${704}    PFWInjEna    fixed    ${0}    00 01
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${1}    ${current_gen_value}


LUA-Scripting-GetTriggerReason-CommandBased
    [Tags]    protocol_scriptengine_master    
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    log to console    deleting communication logs
    ...    AND    delete communication logs
    ...    AND    Set broker ip in configuration file    ${LUA-CommandQueue-SingleRetrievalBehavior-VerifyGetCommandReturnsNilOnSecondCall}
    ...    AND    Set 2030.5 ip    ${test_config_file}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevice}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883 
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop 2030.5 server
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions
    
    ${mrid_1}=       get Tag Value In Config    ${db_enddevice}    mRID
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_1}      opModFixedW      1212
    Wait Until Keyword Succeeds    6x    10s    Length should be    ${recv_msg}    ${1}
    ${script_log}    Get_Traff_Monitor_log    ${252}
    should Contain    ${script_log}    this is the trigger reason : 2 

ScriptEngine-GetTag-DigitalPoints-VerifyPointValue
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1502}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1502}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-GetTag-DigitalPoints-VerifyPointValue} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions    
    
    Write coil value to Modbus simulator    0    1
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    this is the value : true
    Write coil value to Modbus simulator    0    0
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    this is the value : false

    
ScriptEngine-GetTag-AnalogPoints-VerifyPointValue
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1502}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1502}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-GetTag-AnalogPoints-VerifyPointValue} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions   
     
    
    Write Holding Registers value to Modbus simulator    0    0000 0011
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    this is the value : 17
    Write Holding Registers value to Modbus simulator    0    0000 0001
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    this is the value : 1

ScriptEngine-GetTag-DigitalPoints-VerifyPointDoubleIndicationValue
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1502}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1502}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-GetTag-DigitalPoints-VerifyPointDoubleIndicationValue} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions   
    
    
    Write coil value to Modbus simulator    0    0
    Write coil value to Modbus simulator    1    0
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    this is the value : 0
    Write coil value to Modbus simulator    0    1
    Write coil value to Modbus simulator    1    0
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    this is the value : 1
    Write coil value to Modbus simulator    0    0
    Write coil value to Modbus simulator    1    1
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    this is the value : 2
    Write coil value to Modbus simulator    0    1 
    Write coil value to Modbus simulator    1    1
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    this is the value : 3
    

ScriptEngine-GetTag-DoublePoints-VerifyPointValue
    [Tags]         protocol_scriptengine_master     
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1502}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1502}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-GetTag-DoublePoints-VerifyPointValue} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak
    ...    AND     post teardown actions   
    
    
    Write coil value to Modbus simulator    0    0
    Write coil value to Modbus simulator    1    0
    Wait Until Keyword Succeeds    5s    2s    Check Log Contains    252    this is the value : 0
    Write coil value to Modbus simulator    0    1
    Write coil value to Modbus simulator    1    0
    Wait Until Keyword Succeeds    5s    2s    Check Log Contains    252    this is the value : 1
    Write coil value to Modbus simulator    0    0
    Write coil value to Modbus simulator    1    1
    Wait Until Keyword Succeeds    5s    2s    Check Log Contains    252    this is the value : 2
    Write coil value to Modbus simulator    0    1
    Write coil value to Modbus simulator    1    1
    Wait Until Keyword Succeeds    5s    2s    Check Log Contains    252    this is the value : 3

ScriptEngine-GetCommand-AnalogPoints-VerifyPointValue
    [Tags]    protocol_scriptengine_master     
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    log to console    deleting communication logs
    ...    AND    delete communication logs
    ...    AND    Set broker ip in configuration file    ${LUA-CommandTriggers-MultipleTriggerPoints-ExecutionVerification}
    ...    AND    Set 2030.5 ip    ${test_config_file}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevice}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883 
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    stop 2030.5 server
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions
    
    ${mrid_1}=       get Tag Value In Config    ${db_enddevice}    mRID
    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_1}      opModFixedW      1212
    Wait Until Keyword Succeeds    6x    10s    Length should be    ${recv_msg}    ${1}
    Modify the Control Value On Existing Control       DefaultDERControl       ${mrid_1}      opModMaxLimW      2345
    Wait Until Keyword Succeeds    6x    10s    Length should be    ${recv_msg}    ${2}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${2345}    ${current_gen_value}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-2]    cmd
    Should Be Equal As Numbers    ${1212}    ${current_gen_value}

ScriptEngine-GetCommand-AnalogPoints-VerifyDoubleIndicationValue
    [Tags]        protocol_scriptengine_master           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-GetCommand-AnalogPoints-VerifyDoubleIndicationValue}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections
    
    ModBusMaster connect   ${DEV_IP}    ${502}   ${1}
    ModBusMaster write value to holding register    ${0}     uint16    ${1}    ${1}
    Wait Until Keyword Succeeds    5s    1s    Check Log Contains    252    value : nil

ScriptEngine-GetCommand-DigitalPoints-VerifyPointValue
    [Tags]        protocol_scriptengine_master          
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-GetCommand-DigitalPoints-VerifyPointValue}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections
    
    ModBusMaster connect   ${DEV_IP}    ${502}   ${1}
    ModBusMaster write single coil to Force Coil register    ${0}    ${1}    ${1}
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252    value : true
    sleep   5s
    ModBusMaster write single coil to Force Coil register    ${0}    ${0}    ${1}
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252    value : false

ScriptEngine-GetCommand-DigitalPoints-VerifyDoubleIndicationValue
    [Tags]        protocol_scriptengine_master           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-GetCommand-DigitalPoints-VerifyDoubleIndicationValue}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections
    
    ModBusMaster connect   ${DEV_IP}    ${502}   ${1}
    ModBusMaster write single coil to Force Coil register    ${0}    ${1}    ${1}
    Wait Until Keyword Succeeds    10s    1s    Check Log Contains    252    value : 2
    sleep   5s
    ModBusMaster write single coil to Force Coil register    ${0}    ${0}    ${1}
    Wait Until Keyword Succeeds    10s    1s    Check Log Contains    252    value : 1

ScriptEngine-GetCommand-DoublePoints-VerifyPointValue
    [Tags]        protocol_scriptengine_master           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-GetCommand-DoublePoints-VerifyPointValue}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${502}   ${1}
    sleep    5s
    ModBusMaster write multiple coil to Force Coil register     ${0}    [0,1]    ${1}
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252    value : true
    sleep   5s
    ModBusMaster write multiple coil to Force Coil register     ${0}    [1,0]    ${1}
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252    value : false

ScriptEngine-GetCommand-DoublePoints-VerifyDoubleIndicationValue
    [Tags]        protocol_scriptengine_master           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-GetCommand-DoublePoints-VerifyPointValue}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    ModBusMaster connect   ${DEV_IP}    ${502}   ${1}
    ModBusMaster write multiple coil to Force Coil register     ${0}    [0,1]    ${1}
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252    doubleIndication : 2
    ModBusMaster write multiple coil to Force Coil register     ${0}    [1,0]    ${1}
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252    doubleIndication : 1
    ModBusMaster write multiple coil to Force Coil register     ${0}    [1,1]    ${1}
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252    doubleIndication : 3
    ModBusMaster write multiple coil to Force Coil register     ${0}    [0,0]    ${1}
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252    doubleIndication : 0

ScriptEngine-SetTag-IncorrectArgumentCount
    [Tags]        protocol_scriptengine_master               
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-IncorrectArgumentCount}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    argument mismatch [expected 2, got 3]
    Wait Until Keyword Succeeds    5s     1s    Check Log Contains    252    argument mismatch [expected 2, got 1]
    Wait Until Keyword Succeeds    5s     5s    Check Log Contains    252    argument mismatch [expected 2, got 0]

ScriptEngine-SetTag-InvalidArgument1
    [Tags]        protocol_scriptengine_master           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-InvalidArgument1}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252    set_tag -> point invalidPoint not found

ScriptEngine-SetTag-InvalidArgument2
    [Tags]        protocol_scriptengine_master           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-InvalidArgument1}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252    set_tag -> one mandatory param required in tag object[value, timestamp, quality]

ScriptEngine-SetTag-AnalogPoints-NoValue-NoEvent-NoTimeStamp-NoQuality-NoMode
    [Tags]        protocol_scriptengine_master           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-ArgumentTest}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252    one mandatory param required in tag object[value, timestamp, quality]

ScriptEngine-SetTag-AnalogPoints-Value-NoEvent-NoTimeStamp-NoQuality-NoMode
    [Tags]        protocol_scriptengine_master           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-ArgumentTest}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   value updated : 100.000000
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   AI1 value: 100.0

ScriptEngine-SetTag-AnalogPoints-Value-Event-NoTimeStamp-NoQuality-NoMode
    [Tags]        protocol_scriptengine_master           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-ArgumentTest}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   event is functioning

ScriptEngine-SetTag-AnalogPoints-Value-Event-TimeStamp-NoQuality-NoMode
    [Tags]        protocol_scriptengine_master               
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-ArgumentTest}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   AI2 timestamp: 4444444444.0
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   AI2 value: 90.0
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   event is functioning

ScriptEngine-SetTag-AnalogPoints-Value-Event-TimeStamp-Quality-NoMode
    [Tags]        protocol_scriptengine_master               
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-ArgumentTest}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   AI3 timestamp: 3333333333.0
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   AI3 value: 80.0
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   event is functioning
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   AI3 quality: 1111

ScriptEngine-SetTag-AnalogPoints-Value-Event-TimeStamp-Quality-ModeDefault
    [Tags]        protocol_scriptengine_master               
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-ArgumentTest}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   AI4 timestamp: 1111111111.0
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   AI4 value: 70.0
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   event is functioning
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   AI4 quality: 2222

ScriptEngine-SetTag-AnalogPoints-Value-Event-TimeStamp-Quality-ModeDoubleBinary
    [Tags]        protocol_scriptengine_master           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-ArgumentTest}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   point AI5new invalid mode : DOUBLE-BINARY for analog point

ScriptEngine-SetTag-DigitalPoints-NoValue-NoEvent-NoTimeStamp-NoQuality-NoMode
    [Tags]        protocol_scriptengine_master           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-DigitalPoints-BulkTest} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   set_tag -> one mandatory param required in tag object[value, timestamp, quality]

ScriptEngine-SetTag-DigitalPoints-Value-NoEvent-NoTimeStamp-NoQuality-NoMode
    [Tags]        protocol_scriptengine_master           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-DigitalPoints-BulkTest} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   func : set_tag DI1 -> value updated : ON
    Wait Until Keyword Succeeds    15s    2s    Run Keyword And Expect Error    *    Check Log Contains    252   event triggered by DI1


ScriptEngine-SetTag-DigitalPoints-Value-Event-NoTimeStamp-NoQuality-NoMode
    [Tags]        protocol_scriptengine_master           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-DigitalPoints-BulkTest} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   func : set_tag DI1 -> value updated : ON
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   event triggered by DI2

ScriptEngine-SetTag-DigitalPoints-Value-Event-TimeStamp-NoQuality-NoMode
    [Tags]        protocol_scriptengine_master        
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-DigitalPoints-BulkTest} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   DI4 value: false
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   event triggered by DI2
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   DI4 timestamp: 1111111111

ScriptEngine-SetTag-DigitalPoints-Value-Event-TimeStamp-Quality-NoMode
    [Tags]        protocol_scriptengine_master        
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-DigitalPoints-BulkTest} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   DI4 value: false
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   event triggered by DI2
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   DI4 timestamp: 1111111111
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   DI4 quality: 2222

ScriptEngine-SetTag-DigitalPoints-Value-Event-TimeStamp-Quality-ModeDefault
    [Tags]        protocol_scriptengine_master        
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-DigitalPoints-BulkTest} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   DI4 value: false
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   event triggered by DI2
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   DI4 timestamp: 1111111111
    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   DI4 quality: 2222

ScriptEngine-SetTag-DigitalPoints-Value-Event-TimeStamp-Quality-ModeDoubleBinary
    [Tags]        protocol_scriptengine_master        
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetTag-DigitalPoints-BulkTest} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252   set_tag -> invalid value [true] for double indication point [DI5]

ScriptEngine-SetCommand-InvalidMode
    [Tags]        protocol_scriptengine_master        
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetCommand-InvalidMode} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252    set_command -> point ForceSingleCoil invalid command mode : DOUBLE-BINARY-FAKE


ScriptEngine-SetCommand-InvalidType
    [Tags]        protocol_scriptengine_master        
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    make bundle and download configuration    ${ScriptEngine-SetCommand-InvalidType} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252     point ForceSingleCoil invalid command type : DIRECT-FAKE

ScriptEngine-SetCommand-AnalogPoints-NoModeNoType
    [Tags]        protocol_scriptengine_master    
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator    sim_port=${1506}
    ...    AND    configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND    Set modbus ip in configuration file    ${ScriptEngine-SetCommand-AnalogPoints-NoModeNoType} 
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check leak    ${1}    ${252}    
    ...    AND    stop ModBusMaster simulator
    ...    AND    Close all connections
    
    sleep    5s
    ${val}=    Read value from Modbus simulator and check Value    0    1    21    3    


ScriptEngine-SetCommand-AnalogPoints-NoModeTypeDirect
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-SetCommand-AnalogPoints-NoModeTypeDirect} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions

    sleep    5s
    ${val}=    Read value from Modbus simulator and check Value    0    1    36    3 

ScriptEngine-SetCommand-AnalogPoints-ModeDefaultNoType
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-SetCommand-AnalogPoints-ModeDefaultNoType} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions

    sleep    5s
    ${val}=    Read value from Modbus simulator and check Value    0    1    92    3

ScriptEngine-SetCommand-AnalogPoints-ModeDefaultTypeDirect
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-SetCommand-AnalogPoints-ModeDefaultTypeDirect} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions

    sleep    5s
    ${val}=    Read value from Modbus simulator and check Value    0    1    11    3

ScriptEngine-SetCommand-DoublePoints-ModeDoubleBinaryNoType
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-SetCommand-DoublePoints-ModeDoubleBinaryNoType} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions

    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    0    2    0    1
    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    2    2    1    1
    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    4    2    2    1
    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    6    2    3    1

ScriptEngine-SetCommand-DoublePoints-ModeDoubleBinaryTypeDirect
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-SetCommand-DoublePoints-ModeDoubleBinaryTypeDirect} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions

    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    0    2    0    1
    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    2    2    1    1
    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    4    2    2    1
    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    6    2    3    1

ScriptEngine-SetCommand-DigitalPoints-InvalidValue
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-SetCommand-DigitalPoints-InvalidValue} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions

    Wait Until Keyword Succeeds    15s    2s    Check Log Contains    252     set_command -> invalid value [20.000000] for binary point [ForceSingleCoil] - unable to execute command

ScriptEngine-SetCommand-DigitalPoints-NoModeNoType
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-SetCommand-DigitalPoints-NoModeNoType} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions

    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    0    1    0    1
    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    1    1    1    1

ScriptEngine-SetCommand-DigitalPoints-NoModeTypeDirect
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-SetCommand-DigitalPoints-NoModeTypeDirect} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions

    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    0    1    0    1
    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    1    1    1    1
    
ScriptEngine-SetCommand-DigitalPoints-ModeDefaultNoType
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-SetCommand-DigitalPoints-ModeDefaultNoType} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions

    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    0    1    0    1
    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    1    1    1    1

ScriptEngine-SetCommand-DigitalPoints-ModeDefaultTypeDirect
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-SetCommand-DigitalPoints-ModeDefaultTypeDirect} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions

    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    0    1    0    1
    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    1    1    1    1

ScriptEngine-SetCommand-DigitalPoints-ModeDoubleBinaryNoType
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-SetCommand-DigitalPoints-ModeDoubleBinaryNoType} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions

    Run Keyword And Expect Error    *    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    2    2    1    1
    Run Keyword And Expect Error    *    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    4    2    2    1
    Run Keyword And Expect Error    *    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    6    2    3    1

ScriptEngine-SetCommand-DigitalPoints-ModeDoubleBinaryTypeDirect
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-SetCommand-DigitalPoints-ModeDoubleBinaryTypeDirect} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions

    Run Keyword And Expect Error    *    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    2    2    1    1
    Run Keyword And Expect Error    *    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    4    2    2    1
    Run Keyword And Expect Error    *    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    6    2    3    1
    
ScriptEngine-SetCommand-AnalogPoints-ModeDoubleBinaryNoType
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-SetCommand-AnalogPoints-ModeType}
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions

    Run Keyword And Expect Error    *    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    0    1    12    3

ScriptEngine-SetCommand-AnalogPoints-ModeDoubleBinaryTypeDirect
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-SetCommand-AnalogPoints-ModeType}
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions

    Run Keyword And Expect Error    *    Wait Until Keyword Succeeds    10s    1s    Read value from Modbus simulator and check Value    3    1    34    3

ScriptEngine-GetEvent-AnalogPoints-VerifyPointValue
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-GetEvent-AnalogPoints-VerifyPointValue} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions   
     
    
    Write Holding Registers value to Modbus simulator    0    0000 0011
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    Value: 17.0
    Write Holding Registers value to Modbus simulator    0    0000 0001
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    Value: 1.0

ScriptEngine-GetEvent-AnalogPoints-VerifyDoubleIndicationValue
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-GetEvent-AnalogPoints-VerifyPointValue} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions   
     
    
    Write Holding Registers value to Modbus simulator    0    0000 0011
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    Double Indication: nil

ScriptEngine-GetEvent-DigitalPoints-VerifyPointValue
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-GetEvent-DigitalPoints-VerifyPointValue} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions   
     
    
    Write coil value to Modbus simulator    0    1
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    Value: true
    Write coil value to Modbus simulator    0    0
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    Value: false

ScriptEngine-GetEvent-DigitalPoints-VerifyDoubleIndicationValue
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-GetEvent-DigitalPoints-VerifyPointValue} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions   
     
    
    Write coil value to Modbus simulator    0    1
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    Double Indication: 1
    Write coil value to Modbus simulator    0    0
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    Double Indication: 2

ScriptEngine-GetEvent-DoublePoints-VerifyPointValue
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-GetEvent-DoublePoints-VerifyPointValue} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions   
     
    
    Write coil value to Modbus simulator    0    0
    Write coil value to Modbus simulator    1    1
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    Value: true

ScriptEngine-GetEvent-DoublePoints-VerifyDoubleIndicationValue
    [Tags]         protocol_scriptengine_master    
    [Setup]        Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND     delete communication logs
    ...    AND     start modbus simulator    sim_port=${1506}
    ...    AND     configure modbus simulator    configuration=/opt/reg_config_zeros.json    tcp_port=${1506}
    ...    AND     Set modbus ip in configuration file    ${ScriptEngine-GetEvent-DoublePoints-VerifyPointValue} 
    ...    AND     make bundle and download configuration    ${test_config_file}
    ...    AND     Apply configuration
    ...    AND     Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]     Run Keywords    stop modbus simulator 
    ...    AND     fetch log and check Leak    ${1}    ${252}
    ...    AND     post teardown actions   
     
    
    Write coil value to Modbus simulator    0    0
    Write coil value to Modbus simulator    1    1
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    Double Indication: 2
    Write coil value to Modbus simulator    0    1
    Write coil value to Modbus simulator    1    1
    Wait Until Keyword Succeeds    10s    2s    Check Log Contains    252    Double Indication: 3

LUA-Scripting-GetTriggerReason-Periodic
    [Tags]    protocol_scriptengine_master           
    [Setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set broker ip in configuration file    ${LUA-Scripting-GetTriggerReason-Periodic}   
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${252}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging

    [Teardown]    Run Keywords    fetch log and check Leak    ${1}    ${252}
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recv_msg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${1}  timeout=${0}    limit=${0}
    Wait Until Keyword Succeeds    6x    5s    Length should be    ${recv_msg}    ${1}
    ${current_gen_value}    Get Custom Json Tag Value    ${recv_msg}[-1]    cmd
    Should Be Equal As Numbers    ${0}    ${current_gen_value}

#################################################################################################################################################################################################################################################
