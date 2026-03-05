*** Settings ***
Resource          ../../GlobalResources/Resource.robot
Resource          Resource.robot
Resource          ${CURDIR}../../../../gpc/GlobalResources/Resource.robot
Library           SSHLibrary

Suite Setup       Run Keywords    Install and License Syncconnect
...               AND    Check whether Firmware is running
Suite Teardown    Close All Connections
Test Setup        Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
Test Teardown     check for memory leak

Test Timeout       300 seconds

*** Variables ***
${PORT}           5683
${USERNAME}       user
${PASSWORD}       kalki
${log_ena}     ${CURDIR}/../../Files/XML_files/communication log_enabled.xml     
${diagnostic}     ${CURDIR}/../../Files/XML_files/communicationdiagnostic_enabled.xml
${log_disabled}     ${CURDIR}/../../Files/XML_files/communication log_disabled.xml  
*** Test Cases ***
DeviceLogging-DiagnosticLogs-Enabled
    [Documentation]     Device Logging Feauture is checked by looking whether logs are updated file or not
    [Tags]    settings_all    settings_dccp_logging
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    make bundle and download configuration    ${diagnostic}
    ...    AND    Apply configuration
    [Teardown]    DCCP Disconnect
    Sleep     5s
    DCCP Connect    ${DEV_IP}    ${PORT}    
    ${msg}=    GetCoAPFile    14    ${CURDIR}/../../Files/Compressed8.tar.gz
    Should Be Equal    ${msg}    ${True}
    extract_tarfile     ${CURDIR}/../../Files/Compressed8.tar.gz     ${CURDIR}/../../Files/Compressed8/       
    ${ret1}    ${output1}=    OS.Run And Return Rc And Output    sha1sum '${CURDIR}/../../Files/Compressed8/merge.log' | awk '{ print \$1 }'
    Log    Message value is ${msg}
    Sleep      66s
    ${msg}=    GetCoAPFile    14    ${CURDIR}/../../Files/Compressed8.tar.gz
    Should Be Equal    ${msg}    ${True}
    extract_tarfile     ${CURDIR}/../../Files/Compressed8.tar.gz     ${CURDIR}/../../Files/Compressed8/       
    ${ret2}    ${output2}=    OS.Run And Return Rc And Output    sha1sum '${CURDIR}/../../Files/Compressed8/merge.log' | awk '{ print \$1 }'
    Should Not Be Equal    ${output1}    ${output2}
DeviceLogging-DiagnosticLogs-Disabled
    [Documentation]    Device Logging Feauture is checked by looking whether logs are updated on file or not
    [Tags]    settings_all    settings_dccp_logging
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    make bundle and download configuration    ${log_disabled}
    ...    AND    Apply configuration
    [Teardown]    DCCP Disconnect
    Sleep     5s
    DCCP Connect    ${DEV_IP}    ${PORT}    
    ${msg}=    GetCoAPFile    14    ${CURDIR}/../../Files/Compressed8.tar.gz
    Should Be Equal    ${msg}    ${True}
    extract_tarfile     ${CURDIR}/../../Files/Compressed8.tar.gz     ${CURDIR}/../../Files/Compressed8/       
    ${ret1}    ${output1}=    OS.Run And Return Rc And Output    sha1sum '${CURDIR}/../../Files/Compressed8/merge.log' | awk '{ print \$1 }'
    Log    Message value is ${msg}
    Sleep      66s
    ${msg}=    GetCoAPFile    14    ${CURDIR}/../../Files/Compressed8.tar.gz
    Should Be Equal    ${msg}    ${True}
    extract_tarfile     ${CURDIR}/../../Files/Compressed8.tar.gz     ${CURDIR}/../../Files/Compressed8/       
    ${ret2}    ${output2}=    OS.Run And Return Rc And Output    sha1sum '${CURDIR}/../../Files/Compressed8/merge.log' | awk '{ print \$1 }'
    Should Be Equal    ${output1}    ${output2}


DeviceLogging-CommunicationlogEnabled
    [Documentation]    Device Logging Feauture is checked by looking whether logs are updated on file or not
    [Tags]    settings_all    settings_dccp_logging
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    make bundle and download configuration    ${log_ena}
    ...    AND    Apply configuration
    [Teardown]    DCCP Disconnect
    Sleep     5s
    DCCP Connect    ${DEV_IP}    ${PORT}    
    ${msg}=    GetCoAPFile    12    ${CURDIR}/../../Files/Compressed8.tar.gz
    Should Be Equal    ${msg}    ${True}
    extract_tarfile     ${CURDIR}/../../Files/Compressed8.tar.gz     ${CURDIR}/../../Files/Compressed8/       
    ${ret1}    ${output1}=    OS.Run And Return Rc And Output    sha1sum '${CURDIR}/../../Files/Compressed8/merge.log' | awk '{ print \$1 }'
    Log    Message value is ${msg}
    Sleep      20s
    ${msg}=    GetCoAPFile    12    ${CURDIR}/../../Files/Compressed8.tar.gz
    Should Be Equal    ${msg}    ${True}
    extract_tarfile     ${CURDIR}/../../Files/Compressed8.tar.gz     ${CURDIR}/../../Files/Compressed8/       
    ${ret2}    ${output2}=    OS.Run And Return Rc And Output    sha1sum '${CURDIR}/../../Files/Compressed8/merge.log' | awk '{ print \$1 }'
    Should Not Be Equal    ${output1}    ${output2}
DeviceLogging-CommunicationlogDisabled
    [Documentation]    Device Logging Feauture is checked by looking whether logs are updated on file or not
    [Tags]    settings_all    settings_dccp_logging
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    make bundle and download configuration    ${log_disabled}
    ...    AND    Apply configuration
    [Teardown]    DCCP Disconnect
    Sleep     5s
    DCCP Connect    ${DEV_IP}    ${PORT}    
    ${msg}=    GetCoAPFile    12    ${CURDIR}/../../Files/Compressed8.tar.gz
    Should Be Equal    ${msg}    ${True}
    extract_tarfile     ${CURDIR}/../../Files/Compressed8.tar.gz     ${CURDIR}/../../Files/Compressed8/       
    ${ret1}    ${output1}=    OS.Run And Return Rc And Output    sha1sum '${CURDIR}/../../Files/Compressed8/merge.log' | awk '{ print \$1 }'
    Log    Message value is ${msg}
    Sleep      20s
    ${msg}=    GetCoAPFile    12    ${CURDIR}/../../Files/Compressed8.tar.gz
    Should Be Equal    ${msg}    ${True}
    extract_tarfile     ${CURDIR}/../../Files/Compressed8.tar.gz     ${CURDIR}/../../Files/Compressed8/       
    ${ret2}    ${output2}=    OS.Run And Return Rc And Output    sha1sum '${CURDIR}/../../Files/Compressed8/merge.log' | awk '{ print \$1 }'
    Should Be Equal    ${output1}    ${output2}

DeviceLogging-DeviceAccesslogs
    [Documentation]    Device Logging Feauture is checked by looking whether logs are updated on file or not
    [Tags]    settings_all    settings_dccp_logging
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    make bundle and download configuration    ${log_disabled}
    ...    AND    Apply configuration
    [Teardown]    DCCP Disconnect
    Sleep     5s
    DCCP Connect    ${DEV_IP}    ${PORT}    
    ${msg}=    GetCoAPFile    15    ${CURDIR}/../../Files/Compressed8.tar.gz
    Should Be Equal    ${msg}    ${True}
    extract_tarfile     ${CURDIR}/../../Files/Compressed8.tar.gz     ${CURDIR}/../../Files/Compressed8/       
    ${ret1}    ${output1}=    OS.Run And Return Rc And Output    sha1sum '${CURDIR}/../../Files/Compressed8/merge.log' | awk '{ print \$1 }'
    Log    Message value is ${msg}
    Sleep      5s
    Get Version Info
    Sleep    3s
    ${msg}=    GetCoAPFile    15    ${CURDIR}/../../Files/Compressed8.tar.gz
    Should Be Equal    ${msg}    ${True}
    extract_tarfile     ${CURDIR}/../../Files/Compressed8.tar.gz     ${CURDIR}/../../Files/Compressed8/       
    ${ret2}    ${output2}=    OS.Run And Return Rc And Output    sha1sum '${CURDIR}/../../Files/Compressed8/merge.log' | awk '{ print \$1 }'
    Should Not Be Equal    ${output1}    ${output2}

DeviceLogging-DeviceLogs-Critical
    [Documentation]    Device Logging Feauture is checked by looking whether logs are updated on file or not
    [Tags]    settings_all    settings_dccp_logging
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    make bundle and download configuration    ${log_ena}
    ...    AND    Apply configuration
    [Teardown]    DCCP Disconnect
    Sleep     5s
    DCCP Connect    ${DEV_IP}    ${PORT}    
    ${msg}=    GetCoAPFile    23    ${CURDIR}/../../Files/Compressed_devicelog.tar.gz
    Should Be Equal    ${msg}    ${True}
    extract_tarfile     ${CURDIR}/../../Files/Compressed_devicelog.tar.gz     ${CURDIR}/../../Files/Compressed_devicelog/       
    ${ret1}    ${output1}=    OS.Run And Return Rc And Output    sha1sum '${CURDIR}/../../Files/Compressed_devicelog/critical.log' | awk '{ print $1 }'
    make bundle and download configuration    ${diagnostic}
    Apply configuration
    Sleep    15s
    DCCP Connect    ${DEV_IP}    ${PORT}    
    ${msg}=    GetCoAPFile    23    ${CURDIR}/../../Files/Compressed_devicelog.tar.gz
    Should Be Equal    ${msg}    ${True}
    extract_tarfile     ${CURDIR}/../../Files/Compressed_devicelog.tar.gz     ${CURDIR}/../../Files/Compressed_devicelog/            
    ${ret2}    ${output2}=    OS.Run And Return Rc And Output    sha1sum '${CURDIR}/../../Files/Compressed_devicelog/critical.log' | awk '{ print $1 }'
    Should Not Be Equal    ${output1}    ${output2}

DeviceLogging-DeviceLogs-Info
    [Documentation]    Device Logging Feauture is checked by looking whether logs are updated on file or not
    [Tags]    settings_all    settings_dccp_logging
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    make bundle and download configuration    ${log_ena}
    ...    AND    Apply configuration
    [Teardown]    DCCP Disconnect
    Sleep     5s
    DCCP Connect    ${DEV_IP}    ${PORT}    
    ${msg}=    GetCoAPFile    23    ${CURDIR}/../../Files/Compressed_devicelog.tar.gz
    Should Be Equal    ${msg}    ${True}
    extract_tarfile     ${CURDIR}/../../Files/Compressed_devicelog.tar.gz     ${CURDIR}/../../Files/Compressed_devicelog/       
    ${ret1}    ${output1}=    OS.Run And Return Rc And Output    sha1sum '${CURDIR}/../../Files/Compressed_devicelog/info.log' | awk '{ print $1 }'
    Stop Firmware
    Sleep    3s
    Start Firmware
    Sleep    3s
    DCCP Connect    ${DEV_IP}    ${PORT}    
    ${msg}=    GetCoAPFile    23    ${CURDIR}/../../Files/Compressed_devicelog.tar.gz
    Should Be Equal    ${msg}    ${True}
    extract_tarfile     ${CURDIR}/../../Files/Compressed_devicelog.tar.gz     ${CURDIR}/../../Files/Compressed_devicelog/            
    ${ret2}    ${output2}=    OS.Run And Return Rc And Output    sha1sum '${CURDIR}/../../Files/Compressed_devicelog/info.log' | awk '{ print $1 }'
    Should Not Be Equal    ${output1}    ${output2}

Apply Configuration Bundle with Logging disabled
    [Documentation]    = AT-DCCP-Dccp_DeviceSettings-1 =
    [Tags]    settings_all    settings_dccp_logging    
    DCCP Connect    ${DEV_IP}    ${PORT}
    ${msg}=    PutCoAPFile    1    ${CURDIR}/../../Files/ConfigWrapperSyncConnectLogDisabled.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}[RC]    ${0}
    ${msg}=    Apply Configuration and Return Code
    Log    Message value is ${msg}
    # TODO: add checks


Apply Configuration Bundle with Logging enabled And verify whether dccp automatic reboot
    [Documentation]    = AT-DCCP-Dccp_DeviceSettings-2 =
    [Tags]    settings_all    settings_dccp_logging    
    Download Config Bundle    ConfigWrapperSyncConnectLogEnabled.tar.gz
    ${msg}=    Apply Configuration and Return Code
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${444}
    # TODO: add checks

Apply Configuration Bundle with Logging enabled Second time And verify whether dccp not asked for system rebooot
    [Documentation]    = AT-DCCP-Dccp_DeviceSettings-3 =
    [Tags]    settings_all    settings_dccp_logging    
    Download Config Bundle    ConfigWrapperSyncConnectLogEnabled.tar.gz
    ${msg}=    Apply Configuration and Return Code
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${0}
    # TODO: add checks

Apply Configuration Bundle with Logging enabled for system Log Push
    [Documentation]    = AT-DCCP-Dccp_DeviceSettings-4 =
    [Tags]    settings_all    settings_dccp_logging    
    DCCP Connect    ${DEV_IP}    ${PORT}
    ${msg}=    PutCoAPFile    1    ${CURDIR}/../../Files/ConfigWrapperSyncConnectWithSystemLogEnabledForLogPush.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}[RC]    ${0}
    # TODO: add checks

PUT Configuration Bundle with Logging enabled with IPV6address Host
    [Documentation]    = AT-DCCP-Dccp_DeviceSettings-5 =
    [Tags]    settings_all    settings_dccp_logging    
    DCCP Connect    ${DEV_IP}    ${PORT}
    ${msg}=    PutCoAPFile    1    ${CURDIR}/../../Files/ConfigWrapperSynConnectWithIPV6HostLogPush.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}[RC]    ${0}
    # TODO: add checks

Get Rsyslog Config File
    [Documentation]    = AT-DCCP-Dccp_DeviceSettings-6 =
    [Tags]    settings_all    settings_dccp_logging
    ${msg}=    Execute command     ls -l /etc/rsyslog.conf
    Log    Message value is ${msg}
    ${ret}=    Run Keyword And Return Status    Should Contain    ${msg}    /etc/rsyslog.conf
    Run Keyword If    ${ret} == ${1}    Get File via SSH    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    /etc/rsyslog.d/sync_rsyslog.conf
    ...    ${CURDIR}/../../Files/logging.conf
    ...    ELSE    Get File via SSH    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    /etc/sync_syslog.tmp
    ...    ${CURDIR}/../../Files/logging.conf
