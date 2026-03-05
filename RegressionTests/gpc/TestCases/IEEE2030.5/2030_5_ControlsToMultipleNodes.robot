*** Settings ***
Resource            ../../GlobalResources/Resource.robot
Resource            Resource.robot
Library             ../../../Libs/Utils/iputils.py
Resource            ../../GlobalResources/ModbusSimulatorResource.robot


Suite Setup         Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND          Pull and tag docker image from repo    ${Modbus_sim}
...    AND          Install and License SyncConnect
...    AND          Check whether Firmware is running
...    AND          Setup 2030.5 server
...    AND          Clear Memory test logs
...    AND          Get interface name

Suite Teardown      Run Keywords    Remove 2030.5server
...    AND          Close all connections

*** Variables ***

# Configuration files
${2030_5_config_CommandsToMultipleNodes}                        ${2030.5FilesDir}/2030_5_CommandToMultipleNodes.xml
${2030_5_config_CommandsToMultipleNodes_Legacy}                 ${2030.5FilesDir}/2030_5_CommandsToMultipleNodes_legacy.xml
${2030_5_config_CommandsToMultipleNodes_Legacy&Group}           ${2030.5FilesDir}/\2030_5_CommandsToMultipleNodes_Legacy&Group.xml

# 2030.5 server configurations
${2030_5_srv_CommandsToMultipleNodes}                           ${serverdbDir}/2030_5_srv_CommandsToMultipleNodes.xml
${2030_5_srv_CommandsToMultipleNodes_ActCtrl1}                  ${serverdbDir}/2030_5_srv_CommandsToMultipleNodes_ActCtrl1.xml

# Sunpec dev Map
${sunspec_Config_CommandsToMultipleNodes}                       ${2030.5FilesDir}/dev_map_CommandToMultipleNodes.xml

# modbus configuration
${modbus_configuration_zeros}                                   ${Modbus_Simulator_Dir}/conf/reg_config_zeros.json

*** Keywords ***
Set 2030.5 ip and sunspec ip for all nodes in configuration file
    [Arguments]    ${config}
    Set 2030.5 ip and sunspec ip in configuration file    ${config}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${test_config_file}    IP    ${sunspec_simulator_ip}    Type    IP    Node    Number    3
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

DerProgram count should be ${DERProgramList_count}
    ${count_DERProgramList}=    Get pollcount of resource    /DERProgramList/derpl
    ${DERProgramList_current_Count}=    Convert To Integer    ${count_DERProgramList}
    ${DERProgramList_count}=    Convert To Integer    ${DERProgramList_count}
    Should be equal    ${DERProgramList_current_Count}    ${DERProgramList_count}

wait till next DerProgram is polled
    ${count_DERProgramList}=    Get pollcount of resource    /DERProgramList/derpl
    ${count_DERProgramList}=    Convert To Integer    ${count_DERProgramList}
    ${count_DERProgramList}=    Evaluate    ${count_DERProgramList}+${1}
    Wait Until Keyword Succeeds    32x    1s    DerProgram count should be ${count_DERProgramList}

# Set 2030.5 ip and modbus ip for all nodes in configuration file
#     [Arguments]    ${config}
#     Set 2030.5 ip and sunspec ip in configuration file    ${config}
#     ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${test_config_file}    IP    ${sunspec_simulator_ip}    Type    IP    Node    Number    3
#     Should be equal    ${changed}    ${TRUE}
#     add non Persistant connection tag    ${modifiedConfiglocation}
#     Set test variable    ${test_config_file}    ${modifiedConfiglocation}


*** Test Cases ***
Ieee2030.5-DirectClient-CommandsToMultipleNodes-GroupCommandsOnly
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_srv_CommandsToMultipleNodes}
    ...    AND    Initial setup sunspec modbus    ${sunspec_Config_CommandsToMultipleNodes}
    ...    AND    Set 2030.5 ip and sunspec ip for all nodes in configuration file    ${2030_5_config_CommandsToMultipleNodes}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}     int16_4         fixed           ${0}    ${5678}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}     uint16_4        fixed           ${0}    ${1}        ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       Ena             fixed           ${0}    ${1}        ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       AdptCtlReq      fixed           ${0}    ${2}        ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       DbOf            repeating       ${2}    ${12000}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       DbUf            repeating       ${2}    ${50000}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       KOf             repeating       ${2}    ${6000}     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       KUf             repeating       ${2}    ${7000}     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       RspTms          repeating       ${2}    ${80}       ${FALSE}

Ieee2030.5-DirectClient-CommandsToMultipleNodes-GroupCommandsOnly-consecutiveDefaultControls
    [Documentation]    = AT-GPC-2030.5-1 =      Changing Testcase to not_ready because currently the defaultder control will be sent only once and not in every parent poll.
    [tags]    protocol_ieee20305sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_srv_CommandsToMultipleNodes}
    ...    AND    Initial setup sunspec modbus    ${sunspec_Config_CommandsToMultipleNodes}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set 2030.5 ip and sunspec ip for all nodes in configuration file    ${2030_5_config_CommandsToMultipleNodes}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    [Teardown]    Run Keywords        fetch log and check Leak any
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}     int16_4         fixed           ${0}    ${5678}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}     uint16_4        fixed           ${0}    ${1}        ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       Ena             fixed           ${0}    ${1}        ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       AdptCtlReq      fixed           ${0}    ${2}        ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       DbOf            repeating       ${2}    ${12000}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       DbUf            repeating       ${2}    ${50000}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       KOf             repeating       ${2}    ${6000}     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       KUf             repeating       ${2}    ${7000}     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       RspTms          repeating       ${2}    ${80}       ${FALSE}

    change value in simulator    ${63001}     int16_4         fixed           ${0}    00 00
    change value in simulator    ${63001}     uint16_4        fixed           ${0}    00 00
    change value in simulator    ${711}       Ena             fixed           ${0}    00 00
    change value in simulator    ${711}       AdptCtlReq      fixed           ${0}    00 00
    change value in simulator    ${711}       DbOf            repeating       ${2}    00 00 00 00
    change value in simulator    ${711}       DbUf            repeating       ${2}    00 00 00 00
    change value in simulator    ${711}       KOf             repeating       ${2}    00 00
    change value in simulator    ${711}       KUf             repeating       ${2}    00 00
    change value in simulator    ${711}       RspTms          repeating       ${2}    00 00 00 00

    wait till next DerProgram is polled

    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}     int16_4         fixed           ${0}    ${5678}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}     uint16_4        fixed           ${0}    ${1}        ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       Ena             fixed           ${0}    ${1}        ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       AdptCtlReq      fixed           ${0}    ${2}        ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       DbOf            repeating       ${2}    ${12000}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       DbUf            repeating       ${2}    ${50000}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       KOf             repeating       ${2}    ${6000}     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       KUf             repeating       ${2}    ${7000}     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       RspTms          repeating       ${2}    ${80}       ${FALSE}

    change value in simulator    ${63001}     int16_4         fixed           ${0}    00 00
    change value in simulator    ${63001}     uint16_4        fixed           ${0}    00 00
    change value in simulator    ${711}       Ena             fixed           ${0}    00 00
    change value in simulator    ${711}       AdptCtlReq      fixed           ${0}    00 00
    change value in simulator    ${711}       DbOf            repeating       ${2}    00 00 00 00
    change value in simulator    ${711}       DbUf            repeating       ${2}    00 00 00 00
    change value in simulator    ${711}       KOf             repeating       ${2}    00 00
    change value in simulator    ${711}       KUf             repeating       ${2}    00 00
    change value in simulator    ${711}       RspTms          repeating       ${2}    00 00 00 00

    wait till next DerProgram is polled

    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}     int16_4         fixed           ${0}    ${5678}
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}     uint16_4        fixed           ${0}    ${1}        ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       Ena             fixed           ${0}    ${1}        ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       AdptCtlReq      fixed           ${0}    ${2}        ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       DbOf            repeating       ${2}    ${12000}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       DbUf            repeating       ${2}    ${50000}    ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       KOf             repeating       ${2}    ${6000}     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       KUf             repeating       ${2}    ${7000}     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${711}       RspTms          repeating       ${2}    ${80}       ${FALSE}

Ieee2030.5-DirectClient-CommandsToMultipleNodes-GroupCommandsOnly-ScheduledControl
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_srv_CommandsToMultipleNodes}
    ...    AND    Schedule controls in server db file    ${2030_5_srv_CommandsToMultipleNodes_ActCtrl1}    ${30}
    ...    AND    Initial setup sunspec modbus    ${sunspec_Config_CommandsToMultipleNodes}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip for all nodes in configuration file    ${2030_5_config_CommandsToMultipleNodes}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    Run Keyword    verify command is being written to point    ${63001}     int16_4         fixed           ${0}    ${5678}
    Run Keyword    verify command is being written to point    ${63001}     uint16_4        fixed           ${0}    ${1}        ${FALSE}
    Run Keyword    verify command is being written to point    ${711}       Ena             fixed           ${0}    ${1}        ${FALSE}
    Run Keyword    verify command is being written to point    ${711}       AdptCtlReq      fixed           ${0}    ${2}        ${FALSE} 
    Run Keyword    verify command is being written to point    ${711}       DbOf            repeating       ${2}    ${12000}    ${FALSE}
    Run Keyword    verify command is being written to point    ${711}       DbUf            repeating       ${2}    ${50000}    ${FALSE}
    Run Keyword    verify command is being written to point    ${711}       KOf             repeating       ${2}    ${6000}     ${FALSE}
    Run Keyword    verify command is being written to point    ${711}       KUf             repeating       ${2}    ${7000}     ${FALSE}
    Run Keyword    verify command is being written to point    ${711}       RspTms          repeating       ${2}    ${80}       ${FALSE}
    Log to console    Waiting for Schedule control
    Sleep    20s
    Run Keyword    verify command is being written to point    ${63001}     int16_4         fixed           ${0}    ${3800}
    Run Keyword    verify command is being written to point    ${63001}     uint16_4        fixed           ${0}    ${1}        ${FALSE}
    Run Keyword    verify command is being written to point    ${711}       Ena             fixed           ${0}    ${1}        ${FALSE}
    Run Keyword    verify command is being written to point    ${711}       AdptCtlReq      fixed           ${0}    ${2}        ${FALSE}
    Run Keyword    verify command is being written to point    ${711}       DbOf            repeating       ${2}    ${600}      ${FALSE}
    Run Keyword    verify command is being written to point    ${711}       DbUf            repeating       ${2}    ${700}      ${FALSE}
    Run Keyword    verify command is being written to point    ${711}       KOf             repeating       ${2}    ${800}      ${FALSE}
    Run Keyword    verify command is being written to point    ${711}       KUf             repeating       ${2}    ${900}      ${FALSE}
    Run Keyword    verify command is being written to point    ${711}       RspTms          repeating       ${2}    ${90}       ${FALSE}

Ieee2030.5-DirectClient-CommandsToMultipleNodes-legacyCommandOnly-Default control
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_srv_CommandsToMultipleNodes}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${2030_5_config_CommandsToMultipleNodes_Legacy}    Node_2
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${test_config_file}    Node_3
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    Get Modbus Log
    ...    AND    stop modbus simulator
    ...    AND    Close all connections

    Check whether process port established    sgl.hex    1515
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    0        ${2}    ${5678}
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    2        ${2}    ${1}
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    4        ${2}    ${1}
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    6        ${2}    ${50000}
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    8        ${2}    ${6000}
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    10       ${2}    ${7000}
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    12       ${2}    ${80}
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    14       ${2}    ${12000}

    # Write Holding Registers value to Modbus simulator    0      0000 0000
    # Write Holding Registers value to Modbus simulator    2      0000 0000
    # Write Holding Registers value to Modbus simulator    4      0000 0000
    # Write Holding Registers value to Modbus simulator    6      0000 0000
    # Write Holding Registers value to Modbus simulator    8      0000 0000
    # Write Holding Registers value to Modbus simulator    10     0000 0000
    # Write Holding Registers value to Modbus simulator    12     0000 0000
    # Write Holding Registers value to Modbus simulator    14     0000 0000

    # wait till next DerProgram is polled

    # Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    0        ${2}    ${5678}
    # Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    2        ${2}    ${1}
    # Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    4        ${2}    ${1}
    # Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    6        ${2}    ${50000}
    # Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    8        ${2}    ${6000}
    # Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    10       ${2}    ${7000}
    # Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    12       ${2}    ${80}
    # Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    14       ${2}    ${12000}


Ieee2030.5-DirectClient-CommandsToMultipleNodes-legacyCommandOnly-Scheduled control
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030_5_srv_CommandsToMultipleNodes}
    ...    AND    Schedule controls in server db file    ${2030_5_srv_CommandsToMultipleNodes_ActCtrl1}    ${30}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${2030_5_config_CommandsToMultipleNodes_Legacy}    Node_2
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${test_config_file}    Node_3
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    Get Modbus Log
    ...    AND    stop modbus simulator
    ...    AND    Close all connections

    Check whether process port established    sgl.hex    1515
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    0        ${2}    ${5678}
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    2        ${2}    ${1}        
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    4        ${2}    ${1}        
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    6        ${2}    ${50000}    
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    8        ${2}    ${6000}     
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    10       ${2}    ${7000}     
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    12       ${2}    ${80}       
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    14       ${2}    ${12000}    

    # Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    1
    wait till next DerProgram is polled
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    0        ${2}    ${3800}
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    2        ${2}    ${1}        
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    4        ${2}    ${1}        
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    6        ${2}    ${700}      
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    8        ${2}    ${800}      
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    10       ${2}    ${900}      
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    12       ${2}    ${90}       
    Run Keyword    Wait till command is written to modbus    ${HoldingRegister}    14       ${2}    ${600}      

