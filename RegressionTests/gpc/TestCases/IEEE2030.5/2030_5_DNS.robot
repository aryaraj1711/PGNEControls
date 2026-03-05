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
${db_enddevicelist}                              ${serverdbDir}/2030_5_srv_Aggregator-PollRate-EndDeviceList.xml
${db_mup}                              ${serverdbDir}/2030_5_srv_Aggregator-DNS-mup.xml

${config_enddevicelist}                          ${2030.5FilesDir}/2030_5_aggregator_pollRate_EndDeviceList.xml

${sunspecConfig_controls}            ${2030.5FilesDir}/dev_map_controls.xml

*** Keywords ***
Is der control list poll count 2
    ${count_DERControlList}=    Get pollcount of resource    /DERControlList/Control1
    ${count_DERControlList}=    Convert To Integer    ${count_DERControlList}
    Should be equal   ${count_DERControlList}    ${2}

Wait for der control list to be polled
    sleep    55s
    Wait Until Keyword Succeeds    5x    2s    Is der control list poll count 2

*** Test Cases ***
Ieee2030.5-DirectClient-HttpHeaderHostFieldFormat
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx    2030_dns    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevicelist}
    ...    AND    Set 2030.5 server DNS hostname
    ...    AND    post host header
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 DNS and sunspec ip in configuration file    ${config_enddevicelist}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    Log To Console    Waiting 6 minutes...
    sleep    360s
    ${count_EndDeviceList}=                 Get pollcount of resource    /EndDeviceList/edev1
    ${count_DefaultDERControl}=             Get pollcount of resource    /DefaultDERControl/1
    ${count_DERControlList}=                Get pollcount of resource    /DERControlList/Control1
    ${count_DERProgramList}=                Get pollcount of resource    /DERProgramList/program1
    ${count_DERStatus}=                     Get pollcount of resource    /EndDeviceList/edev1/2/der/1/ders
    ${count_FunctionSetAssignmentsList}=    Get pollcount of resource    /FunctionSetAssignmentsList/fsa1
    ${mup_href}=    get mup href    42DBBC215B290C7254B1828E2B2BEF79
    ${count_MirrorUsagePointList}=          Get pollcount of resource    ${mup_href}

    ${count_EndDeviceList}=                 Convert To Integer    ${count_EndDeviceList}
    ${count_DefaultDERControl}=             Convert To Integer    ${count_DefaultDERControl}
    ${count_DERControlList}=                Convert To Integer    ${count_DERControlList}
    ${count_DERProgramList}=                Convert To Integer    ${count_DERProgramList}
    ${count_DERStatus}=                     Convert To Integer    ${count_DERStatus}
    ${count_FunctionSetAssignmentsList}=    Convert To Integer    ${count_FunctionSetAssignmentsList}
    ${count_MirrorUsagePointList}=          Convert To Integer    ${count_MirrorUsagePointList}

    Set Suite Variable    ${count_EndDeviceList}
    Set Suite Variable    ${count_DefaultDERControl}
    Set Suite Variable    ${count_DERControlList}
    Set Suite Variable    ${count_DERProgramList}
    Set Suite Variable    ${count_DERStatus}
    Set Suite Variable    ${count_FunctionSetAssignmentsList}
    Set Suite Variable    ${count_MirrorUsagePointList}
    Should Be True    ${count_EndDeviceList} >= 2    msg=Poll count should be greater than 2
    Should Be True    ${count_DefaultDERControl} >= 8    msg=Poll count should be greater than 8
    Should Be True    ${count_DERControlList} >= 8    msg=Poll count should be greater than 8
    Should Be True    ${count_DERProgramList} >= 8    msg=Poll count should be greater than 8
    Should Be True    ${count_DERStatus} >= 10    msg=Poll count should be greater than 10
    Should Be True    ${count_FunctionSetAssignmentsList} >= 2    msg=Poll count should be greater than 2
    Should Be True    ${count_MirrorUsagePointList} >= 15    msg=Poll count should be greater than 15
    check host header

Ieee2030.5-DirectClient-DnsResolutionForSubresource
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx    2030_dns    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_mup}
    ...    AND    Set 2030.5 server DNS hostname
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 DNS and sunspec ip in configuration file    ${config_enddevicelist}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    sleep    15s
    Set mup href with hostname
    sleep    20s
    ${mup_href}=    get mup href    42DBBC215B290C7254B1828E2B2BEF79
    ${count_MirrorUsagePointList}=          Get pollcount of resource    ${mup_href}
    ${count_MirrorUsagePointList}=          Convert To Integer    ${count_MirrorUsagePointList}
    Set Suite Variable    ${count_MirrorUsagePointList}
    Should Be True    ${count_MirrorUsagePointList} >= 1    msg=Poll count should be greater than 1