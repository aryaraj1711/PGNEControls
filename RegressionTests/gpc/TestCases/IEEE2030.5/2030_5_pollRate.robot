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
${db_enddevicelist}                                    ${serverdbDir}/2030_5_srv_Aggregator-PollRate-EndDeviceList.xml
${db_expiredcontrol}                                   ${serverdbDir}/2030_5_srv_Aggregator-ExpiredControl.xml

${config_enddevicelist}                                ${2030.5FilesDir}/2030_5_aggregator_pollRate_EndDeviceList.xml
${config_expiredcontrol}                               ${2030.5FilesDir}/2030_5_aggregator_ExpiredControl.xml

${sunspecConfig_controls}                              ${2030.5FilesDir}/dev_map_controls.xml

${db_everypollratesetzero}                             ${serverdbDir}/2030_5_srv_everypollrateszero.xml
${config_pollratefromsct}                              ${2030.5FilesDir}/2030_5_pollratefromsct.xml

${config_deviceRegistartion}                           ${2030.5FilesDir}/2030_5_pollrate_deviceRegistration.xml
${db_pollrate_deviceRegistration}                      ${serverdbDir}/2030_5_srv_pollrate_deviceRegistration.xml
${db_pollrate_update_deviceRegistrationpoll}           ${serverdbDir}/2030_5_srv_update_deviceRegistrationpoll.xml

${config_commonfsaendddevices}                         ${2030.5FilesDir}/2030_5_commonfsaenddevices.xml
${db_commonfsaenddevices}                              ${serverdbDir}/2030_5_srv_commonfsaenddevices.xml

${config_commonprogramlistenddevices}                  ${2030.5FilesDir}/2030_5_commonprogramlistenddevices.xml
${db_commonprogramlist}                                ${serverdbDir}/2030_5_srv_commonprogramlistenddevices.xml

${sunspec_blank}                                       ${2030.5FilesDir}/dev_map_700Series.xml


*** Keywords ***
Is der control list poll count 2
    ${count_DERControlList}=    Get pollcount of resource    /DERControlList/Control1
    ${count_DERControlList}=    Convert To Integer    ${count_DERControlList}
    Should be equal   ${count_DERControlList}    ${2}

Wait for der control list to be polled
    sleep    55s
    Wait Until Keyword Succeeds    5x    2s    Is der control list poll count 2

*** Test Cases ***
Ieee2030.5-Aggregator-PollRate-EndDeviceList
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevicelist}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_enddevicelist}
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

Ieee2030.5-Aggregator-PollRate-DefaultDerControls
    [Tags]    protocol_ieee20305sx
    Should Be True    ${count_DefaultDERControl} >= 8    msg=Poll count should be greater than 8

Ieee2030.5-Aggregator-PollRate-DerControlList
    [Tags]    protocol_ieee20305sx
    Should Be True    ${count_DERControlList} >= 8    msg=Poll count should be greater than 8

Ieee2030.5-Aggregator-PollRate-DerProgramList
    [Tags]    protocol_ieee20305sx
    Should Be True    ${count_DERProgramList} >= 8    msg=Poll count should be greater than 8

Ieee2030.5-Aggregator-PollRate-DerStatus
    [Tags]    protocol_ieee20305sx
    Should Be True    ${count_DERStatus} >= 10    msg=Poll count should be greater than 10

​Ieee2030.5-Aggregator-PollRate-FunctionSetAssignmentsList
    [Tags]    protocol_ieee20305sx
    Should Be True    ${count_FunctionSetAssignmentsList} >= 2    msg=Poll count should be greater than 2

Ieee2030.5-Aggregator-PollRate-Mup
    [Tags]    protocol_ieee20305sx
    Should Be True    ${count_MirrorUsagePointList} >= 15    msg=Poll count should be greater than 15

Ieee2030.5-Aggregator-PollingExpiredControl
    [Documentation]    = AT-GPC-2030.5-2 =
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Setting event status as scheduled
    ...    AND    Configure 2030.5 server    ${db_expiredcontrol}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_expiredcontrol}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    Wait for der control list to be polled
    ${expired_control_count}=    Get pollcount of resource    /DERControlList/Control1/1
    ${expired_control_count}=    Convert To Integer    ${expired_control_count}
    Should Be Equal    ${expired_control_count}    ${0}

Ieee2030.5-Server-All-zero-pollrate-DefaultSCT
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]        protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_everypollratesetzero}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_pollratefromsct}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    sleep    65s
    Log To Console    Waiting for 60 seconds
    Log To Console    Pollrate set from server is zero for all resources
    Log to console    Pollrate 10s set from sct for Enddevice list,DerControl list ,FunctionSet Assignment list and deviceCapability
    Log To Console    So pollcount should be atleast 6
    ${count_EndDeviceList}=                 Get pollcount of resource    /EndDeviceList/edev1
    ${count_DERControlList}=                Get pollcount of resource    /DERControlList/Control1
    ${count_FunctionSetAssignmentsList}=    Get pollcount of resource    /FunctionSetAssignmentsList/fsa1
    ${count_DERProgramList}=                Get pollcount of resource    /DERProgramList/program1
    ${count_DeviceCapability}=              Get pollcount of resource    /dcap
    ${count_EndDeviceList}=                 Convert To Integer    ${count_EndDeviceList}
    ${count_DERControlList}=                Convert To Integer    ${count_DERControlList}
    ${count_DERProgramList}=                Convert To Integer    ${count_DERProgramList}
    ${count_FunctionSetAssignmentsList}=    Convert To Integer    ${count_FunctionSetAssignmentsList}
    ${count_DeviceCapability}=              Convert To Integer    ${count_DeviceCapability}       
    Set Suite Variable    ${count_EndDeviceList}
    Set Suite Variable    ${count_DERControlList}
    Set Suite Variable    ${count_DERProgramList}
    Set Suite Variable    ${count_FunctionSetAssignmentsList}
    Set Suite Variable    ${count_DeviceCapability}
    ${count_time_EndDeviceList}=                    Get pollcount and timestamp of resource       /EndDeviceList/edev1
    ${count_time_DERControlList}=                   Get pollcount and timestamp of resource       /DERControlList/Control1
    ${count_time_FunctionSetAssignmentsList}=       Get pollcount and timestamp of resource       /FunctionSetAssignmentsList/fsa1
    ${count_time_DERProgramList}=                   Get pollcount and timestamp of resource       /DERProgramList/program1
    ${count_time_DeviceCapability}=                 Get pollcount and timestamp of resource       /dcap
    Should Be True    ${count_EndDeviceList} >= 6    msg=Poll count should be greater than 6
    Should Be True    ${count_DERControlList} >= 6    msg=Poll count should be greater than 6
    Should Be True    ${count_DERProgramList} >= 6    msg=Poll count should be greater than 6
    Should Be True    ${count_FunctionSetAssignmentsList} >= 6    msg=Poll count should be greater than 6
    Should be True    ${count_DeviceCapability} >=6     msg=Poll count should be greater than 6 


Ieee2030.5-device-reg-edvlist
    [Tags]        protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_pollrate_deviceRegistration}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceRegistartion}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server  
    Log To Console    Waiting for 50 seconds
    sleep    50s 
    ${count_deviceRegistration}=        Get pollcount of resource    /EndDeviceList/edev1/1/reg
    ${count_deviceRegistration}=        Convert To Integer    ${count_deviceRegistration}
    Set Suite Variable    ${count_deviceRegistration}
    Should Be True    ${count_deviceRegistration} >= 5    msg=Poll count should be greater than 5

Ieee2030.5-device-reg-backend
    [Tags]        protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_pollrate_update_deviceRegistrationpoll}
    ...    AND    Update resource in 2030.5 server    /EndDeviceList/edev1/1/reg    @pollRate    10 
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceRegistartion}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server  
    Log To Console    Waiting for 50 seconds 
    sleep    50s  
    ${count_deviceRegistration}=        Get pollcount of resource    /EndDeviceList/edev1/1/reg
    ${count_deviceRegistration}=        Convert To Integer    ${count_deviceRegistration}
    Set Suite Variable    ${count_deviceRegistration}
    Should Be True    ${count_deviceRegistration} >= 5    msg=Poll count should be greater than 5    



Ieee2030.5-PollRate-CommonFSA-TwoEnddevice
    [Tags]        protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_commonfsaenddevices}
    ...    AND    Initial setup sunspec modbus    ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_commonfsaendddevices}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server  

    Log To Console    Waiting for 50 seconds 
    sleep    50s
    ${count_commonfsa}=        Get pollcount of resource    /FunctionSetAssignmentsList/fsa1
    ${count_commonfsa}=        Convert To Integer    ${count_commonfsa}
    Should Be True    ${count_commonfsa} <=7 
    verify command is being written to point    ${121}    WMax     fixed       ${0}     ${95}
    verify command is being written to point    ${121}    VRef     fixed       ${0}     ${95}

Ieee2030.5-PollRate-CommonProgramList-TwoEnddevice
    [Tags]        protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_commonprogramlist} 
    ...    AND    Initial setup sunspec modbus    ${sunspec_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_commonprogramlistenddevices}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_pollSchedule.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server  

    Log To Console    Waiting for 50 seconds 
    sleep    50s
    ${count_commonprogramlist}=        Get pollcount of resource    /DERProgramList/program1
    ${count_commonprogramlist}=        Convert To Integer    ${count_commonprogramlist}
    Should Be True    ${count_commonprogramlist} <=7
    verify command is being written to point    ${121}    WMax     fixed       ${0}     ${95}
    verify command is being written to point    ${121}    VRef     fixed       ${0}     ${95}
