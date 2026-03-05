*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../../GlobalResources/ModbusSimulatorResource.robot
Resource                Resource.robot


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Pull and tag docker image from repo    ${Modbus_sim}
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

*** Variables ***

${config_xml_legacy_commands}     ${2030.5FilesDir}/2030_5_legacy_commands.xml

${modbus_configuration_zeros}     ${Modbus_Simulator_Dir}/conf/reg_config_zeros.json

${db_DirectClient_Legacy_Commands}                    ${serverdbDir}/2030_5_srv_DirectClient_Legacy_Commands.xml
${db_DirectClient_Legacy_Commands_dcap}                    ${serverdbDir}/2030_5_srv_DirectClient_Legacy_Commands_dcap.xml

${setESDelay_startingAddress}        0
${setESDelay_value}                  ${1}
${ControlEnabled_startingAddress}    1
${ControlEnabled_value}              ${1}
${opModFixedW_startingAddress}       2
${opModFixedW_defaultvalue}          ${95}
${opModFixedW_controlvalue}          ${100}
# ${HoldingRegister}                   ${3}

*** Keywords ***

*** Test Cases ***

Ieee2030.5-DirectClient-Legacy-Commands
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and modbus ip in configuration file    ${config_xml_legacy_commands}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set interval_start in dbconfig    ${db_DirectClient_Legacy_Commands}    ${20}
    ...    AND    Configure 2030.5 server    ${modified_dbConfig_location}
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    Get Modbus Log
    ...    AND    stop modbus simulator
    ...    AND    stop 2030.5 server

    Check whether process port established    sgl.hex    1515
    Wait till command is written to modbus    ${HoldingRegister}    ${setESDelay_startingAddress}        ${1}    ${setESDelay_value}
    Wait till command is written to modbus    ${HoldingRegister}    ${ControlEnabled_startingAddress}    ${1}    ${ControlEnabled_value}
    Wait till command is written to modbus    ${HoldingRegister}    ${opModFixedW_startingAddress}       ${1}    ${opModFixedW_defaultvalue}
    Update resource in 2030.5 server    /DERControlList/Control1/1    EventStatus_currentStatus    1

    # Schedule Event    Control1    ${5}    800200005f34310b00000004000010c7    ${60}
    Wait till command is written to modbus    ${HoldingRegister}    ${opModFixedW_startingAddress}       ${1}    ${opModFixedW_controlvalue}

