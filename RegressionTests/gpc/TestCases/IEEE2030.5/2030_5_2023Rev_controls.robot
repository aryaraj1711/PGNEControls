*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

Test Teardown    Run Keywords     Check for Memory Leak
...    AND    Run Keyword If Test Failed    get 2030.5server logs
...    AND    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
...    AND    Stop_Traff_Monitor



Test Template    controls test Template
Default Tags     protocol_ieee20305sx


*** Variables ***

########### Configuration files ############
${config_defaultcontrol_opModMaxLimWAbsorb}    ${2030.5FilesDir}/2030_5_ctrl_opModMaxLimWAbsorb.xml
${config_defaultcontrol_opModMaxLimWInject}    ${2030.5FilesDir}/2030_5_ctrl_opModMaxLimWInject.xml


########### Server Configuration files ############
${db_defaultcontrol_opModMaxLimWAbsorb}            ${serverdbDir}/2030_5_srv_opModMaxLimWAbsorb.xml
${db_defaultcontrol_opModMaxLimWInject}            ${serverdbDir}/2030_5_srv_opModMaxLimWInject.xml

########## Sunspec simulator config file  ##########
${sunspecConfig_controls}    ${2030.5FilesDir}/dev_map_controls.xml

*** Keywords ***

Basic setup
    [Arguments]    ${serverConfig}    ${config_file}
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    start 2030.5 server    blank=${1}
    Configure 2030.5 server    ${serverConfig}
    Initial setup sunspec modbus    ${sunspecConfig_controls}
    Set 2030.5 ip and sunspec ip in configuration file    ${config_file}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

controls test Template
    [Arguments]    ${serverConfig}    ${config_file}     ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}    ${setup_req}=${TRUE}    ${last_point}=${FALSE}
    Run keyword if     ${last_point} is ${TRUE}    set suite variable    ${stopTrafficMonitor}    ${TRUE}
    ...    ELSE    set suite variable    ${stopTrafficMonitor}    ${FALSE}
    Run keyword if     ${setup_req} is ${TRUE}    Basic setup    ${serverConfig}    ${config_file}
    verify command is being written to point    ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}    ${setup_req}
    Run keyword if     ${last_point} is ${TRUE}    Run Keywords    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ...    AND    Check whether Firmware is running


*** Test Cases ***

#################################opModMaxLimWAbsorb############################################################################################################################################################################################

Ieee2030.5-DirectClient-opModMaxLimWAbsorb-ActivePower    ${db_defaultcontrol_opModMaxLimWAbsorb}    ${config_defaultcontrol_opModMaxLimWAbsorb}    ${63001}    int16_4     fixed       ${0}     ${5050}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-1 =    
Ieee2030.5-DirectClient-opModMaxLimWAbsorb-EnableControl    ${db_defaultcontrol_opModMaxLimWAbsorb}    ${config_defaultcontrol_opModMaxLimWAbsorb}    ${63001}    uint16_4     fixed       ${0}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-2 =
Ieee2030.5-DirectClient-opModMaxLimWAbsorb-RampTms             ${db_defaultcontrol_opModMaxLimWAbsorb}    ${config_defaultcontrol_opModMaxLimWAbsorb}    ${63001}    int32_3     fixed       ${0}     ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-4 =
Ieee2030.5-DirectClient-opModMaxLimWAbsorb-UserDefined1        ${db_defaultcontrol_opModMaxLimWAbsorb}    ${config_defaultcontrol_opModMaxLimWAbsorb}    ${63001}    uint32_3     fixed       ${0}     ${2222}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-4 =
Ieee2030.5-DirectClient-opModMaxLimWAbsorb-UserDefined2        ${db_defaultcontrol_opModMaxLimWAbsorb}    ${config_defaultcontrol_opModMaxLimWAbsorb}    ${63001}    int64     fixed       ${0}     ${3333}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-4 =

#################################opModMaxLimWInject############################################################################################################################################################################################

Ieee2030.5-DirectClient-opModMaxLimWInject-ActivePower    ${db_defaultcontrol_opModMaxLimWInject}    ${config_defaultcontrol_opModMaxLimWInject}    ${63001}    int16_4     fixed       ${0}     ${6060}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-1 =
Ieee2030.5-DirectClient-opModMaxLimWInject-EnableControl    ${db_defaultcontrol_opModMaxLimWInject}    ${config_defaultcontrol_opModMaxLimWInject}    ${63001}    uint16_4     fixed       ${0}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-2 =
Ieee2030.5-DirectClient-opModMaxLimWInject-RampTms             ${db_defaultcontrol_opModMaxLimWInject}    ${config_defaultcontrol_opModMaxLimWInject}    ${63001}    int32_3     fixed       ${0}     ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-4 =
Ieee2030.5-DirectClient-opModMaxLimWInject-UserDefined1        ${db_defaultcontrol_opModMaxLimWInject}    ${config_defaultcontrol_opModMaxLimWInject}    ${63001}    uint32_3     fixed       ${0}     ${1111}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-4 =
Ieee2030.5-DirectClient-opModMaxLimWInject-UserDefined2        ${db_defaultcontrol_opModMaxLimWInject}    ${config_defaultcontrol_opModMaxLimWInject}    ${63001}    int64     fixed       ${0}     ${2222}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-4 =
