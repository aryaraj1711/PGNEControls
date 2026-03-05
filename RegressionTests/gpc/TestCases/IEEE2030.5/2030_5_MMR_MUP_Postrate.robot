*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 MQTTLibrary
Library                 String

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    MQTTLibrary.disconnect
...    AND    Close all connections

*** Variables ***
${mrid}                                  0200138d329236000010c7
${config_mmrpostrate_sunspec}            ${2030.5FilesDir}/2030_5_mmrpostrate_sunspecmaster.xml
${config_muppostrate_sunspec}            ${2030.5FilesDir}/2030_5_muppostrate_sunspecmaster.xml

${config_muppostrate_mqtt}               ${2030.5FilesDir}/2030_5_muppostrate_mqtt.xml
${config_muppostrate_mqtt_average}       ${2030.5FilesDir}/2030_5_muppostrate_mqtt_average.xml
${config_mmrpostrate_mqtt}               ${2030.5FilesDir}/2030_5_mmrpostrate_mqtt.xml

${db_defaultcontrol_muppostrate}         ${serverdbDir}/2030_5_srv_mmrpostrate.xml

${sunspec_blank}                         ${2030.5FilesDir}/dev_map_700Series.xml

${broker_address}                        ${EXT_DEV_IP}
${2030_restport}                         ${8081} 

***Keywords***

fetch monitoring points and return fail or pass
    ${edev_recv_val}=    Get Monitoring point values    ${mup_href}
    Log    ${edev_recv_val}    formatter=repr
    Length should be    ${edev_recv_val}    ${no_of_mup}
    check if any value in received is none    &{edev_recv_val}
    # Set suite Variable    ${edev_recv_val}
    Run keyword and continue on failure    length should be    ${edev_recv_val}    ${no_of_mup}
    Run keyword and continue on failure    length should be    ${edev_vals}    ${no_of_mup}
    ${edev_recv_val_lowerCase}=    Evaluate     {k.lower():v for k,v in ${edev_recv_val}.items()}
    ${edev_vals_lowerCase}=    Evaluate     {k.lower():v for k,v in ${edev_vals}.items()}
    log    ${edev_recv_val_lowerCase}    formatter=repr
    log    ${edev_vals_lowerCase}    formatter=repr
    Set suite variable    ${mmr_recvd}    ${edev_recv_val_lowerCase}
    Set suite variable    ${mmr_vals}    ${edev_vals_lowerCase}


get all Monitoring Point values of the end device
    Wait Until Keyword Succeeds    22x    5s    fetch monitoring points and return fail or pass

*** Test Cases ***

Ieee2030.5-MMRPostrate-Sunspecmaster
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_muppostrate}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mmrpostrate_sunspec}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Wait until keyword succeeds    15x    2s    Get process pid    sgl.hex
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    verify command is being written to point    ${121}    WMax     fixed       ${0}     ${20}


Ieee2030.5-MMRPostrate-Mqtt
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_muppostrate}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_mmrpostrate_mqtt}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher1  qos=${0}  timeout=${0}    limit=${1}
    Log To Console    Subscribing....
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}
    ${value}=    Get value from json    ${recvdMsg}    $.a1
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${20}    ${value}


Ieee2030.5-MUPPostrate-Sunspecmaster
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_muppostrate}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_muppostrate_sunspec}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    verify command is being written to point    ${121}    WMax     fixed       ${0}     ${30}

Ieee2030.5-MUPPostrate-Mqtt
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_muppostrate}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_muppostrate_mqtt}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher1  qos=${0}  timeout=${0}    limit=${1}
    Log To Console    Subscribing....
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}
    ${value}=    Get value from json    ${recvdMsg}    $.a1
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${30}    ${value}

Ieee2030.5-MUPPostrate-Mqtt-average
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee2030_5   not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_muppostrate}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_muppostrate_mqtt_average}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak  
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher1  qos=${0}  timeout=${0}    limit=${1}
    Log To Console    Subscribing....
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    30x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}
    ${value}=    Get value from json    ${recvdMsg}    $.a1
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${30}    ${value}
    MQTTLibrary.Publish     topic=KIOE/Subscriber1    message={ "instance 1" : "DER Level","ID": 701,"qualifier": 1,"a1": 11958.400000,"Var": 5710.200000,"LNV": 258.208000,"startTime": 1703679787,"duration": 10,"samples": 10}    retain=False
    ${href}=   get mup href   02af568d3191d2000010c7
    Set test variable    ${mup_href}
    get all Monitoring Point values of the end device