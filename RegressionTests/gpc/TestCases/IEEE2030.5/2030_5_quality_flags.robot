*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections


*** Variables ***
${db_quality_good}        ${serverdbDir}/2030_5_aggregator_client_mup_quality.xml

${config_mup_quality}     ${2030.5FilesDir}/2030_5_aggregator_mup_quality.xml

${mup_mrid_1}    FD51E2B50E578F7E97BBCBE5C7F343B2
${enddevice_mRID}    FD8E96A4A7ADB32D4C7AB9E66E777547

${sunspecConfig_controls}            ${2030.5FilesDir}/dev_map_controls.xml


*** Keywords ***

Wait until mup gets posted by 2030.5client
    [Arguments]    ${enddevice_mRID}
    ${mup_href}=    get mup href    ${enddevice_mRID}
    Run Keyword if     '${mup_href}'=='None'    FAIL    msg=Couldn't get the url to the mirror usage point of the end device ${enddevice_mRID}
    [Return]    ${mup_href}

get quality flag and check if good
    ${quality}=    get quality flag    ${enddevice_mRID}    ${mup_mrid_1}
    should be equal    ${quality}    ${1}


get quality flag and check if questionable
    ${quality}=    get quality flag    ${enddevice_mRID}    ${mup_mrid_1}
    should be equal    ${quality}    ${10}

get quality flag
    [Arguments]    ${edev_mrid}    ${mup_mrid}
    ${mup_href}=    get the url to the Mirror usage point of the end device    ${edev_mrid}
    ${quality}=    Wait Until Keyword Succeeds    60x    1s    get mup quality flag    ${mup_href}    ${mup_mrid}
    [Return]    ${quality}

get the url to the Mirror usage point of the end device
    [Arguments]    ${enddevice_mRID}
    ${mup_href}=    Wait Until Keyword Succeeds    15x    5s    Wait until mup gets posted by 2030.5client    ${enddevice_mRID}
    [Return]    ${mup_href}


*** Test Cases ***
Ieee2030.5-Aggregator-AnalogInputQuality-Online
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_quality_good}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_quality}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    get quality flag and check if good

Ieee2030.5-Aggregator-AnalogInputQuality-Invalid
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_quality_good}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_quality}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop 2030.5 server

    get quality flag and check if questionable