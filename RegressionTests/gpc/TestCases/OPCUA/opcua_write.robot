*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 MQTTLibrary
Library                 Collections

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Pull and tag docker image from repo    ${OPCUA_simulator}
...    AND        Setup 2030.5 server
Suite Teardown    Run Keywords     stop OPCUA simulator
...    AND        Remove 2030.5server
...    AND        Close all connections

*** Variables ***
${OPCUA_write_conf}                      ${OPCUA_SCTConf_DIR}/opcua_write.xml
${2030.5db_config_write}                 ${serverdbDir}/OPCUA_srv_write.xml

*** Keywords ***
*** Test Cases ***

OpcuaClient-OpcuaObjects-Write
    [Tags]    protocol_opcuamx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start OPCUA simulator
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030.5db_config_write}
    ...    AND    Set 2030.5 ip and OPCUA ip in configuration file    ${OPCUA_write_conf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${OPCUA_File_DIR}/configWrapper    ConfigWrapper_write.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    stop 2030.5 server
    ...    AND    fetch opcua and gpc logs also check Leak
    ...    AND    fetch address sanitizer logs
    Sleep    15s

OpcuaClient-OpcuaObjects-Write-Float
    [Tags]    protocol_opcuamx
    ${actualvalue}=    Read value from OPCUA simulator    2    6001
    Should Be Equal    ${7.0}    ${actualvalue}    msg= write failed

OpcuaClient-OpcuaObjects-Write-UInt16
    [Tags]    protocol_opcuamx
    ${actualvalue}=    Read value from OPCUA simulator    2    6195
    Should Be Equal    ${1}    ${actualvalue}    msg= write failed

OpcuaClient-OpcuaObjects-Write-Int16
    [Tags]    protocol_opcuamx
    ${actualvalue}=    Read value from OPCUA simulator    2    6200
    Should Be Equal    ${2}    ${actualvalue}    msg= write failed

OpcuaClient-OpcuaObjects-Write-Byte
    [Tags]    protocol_opcuamx
    ${actualvalue}=    Read value from OPCUA simulator    2    6207
    Should Be Equal    ${3}    ${actualvalue}    msg= write failed

OpcuaClient-OpcuaObjects-Write-Int32
    [Tags]    protocol_opcuamx
    ${actualvalue}=    Read value from OPCUA simulator    2    6201
    Should Be Equal    ${4}    ${actualvalue}    msg= write failed

OpcuaClient-OpcuaObjects-Write-SByte
    [Tags]    protocol_opcuamx
    ${actualvalue}=    Read value from OPCUA simulator    2    6203
    Should Be Equal    ${5}    ${actualvalue}    msg= write failed

OpcuaClient-OpcuaObjects-Write-UInt32
    [Tags]    protocol_opcuamx
    ${actualvalue}=    Read value from OPCUA simulator    2    6205
    Should Be Equal    ${6}    ${actualvalue}    msg= write failed

OpcuaClient-OpcuaObjects-Write-Double
    [Tags]    protocol_opcuamx
    ${actualvalue}=    Read value from OPCUA simulator    2    6182
    Should Be Equal    ${8}    ${actualvalue}    msg= write failed

OpcuaClient-OpcuaObjects-Write-UInt64
    [Tags]    protocol_opcuamx
    ${actualvalue}=    Read value from OPCUA simulator    2    6211
    Should Be Equal    ${9}    ${actualvalue}    msg= write failed

OpcuaClient-OpcuaObjects-Write-Int64
    [Tags]    protocol_opcuamx
    ${actualvalue}=    Read value from OPCUA simulator    2    6212
    Should Be Equal    ${95}    ${actualvalue}    msg= write failed
