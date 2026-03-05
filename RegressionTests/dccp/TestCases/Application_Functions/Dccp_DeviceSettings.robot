# Profile specific DCCP features which are optionally enabled in specific KIOE installation.

*** Settings ***
Resource          ../../GlobalResources/Resource.robot
Resource          Resource.robot
Suite Setup       Install and License Syncconnect
Test Setup        Run Keywords    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Check whether Firmware is running

...    AND    check for memory leak
Suite Teardown    Close All Connections

Test Timeout        300 seconds

*** Variables ***
${DEV_IP}         192.168.100.17
${PORT}           5683
${USERNAME}       user
${PASSWORD}       kalki

${firewall_ip_xml}          ${CURDIR}/../../Files/FirewallSettings/firewall_ip.xml
${firewall_acceptAll}       ${CURDIR}/../../Files/FirewallSettings/firewall_acceptall.xml

${DNS_PAYLOAD}=    {
...       "VN" : 1,
...       "DT" :
...           [ { "NS": "8.8.8.8" },
...             { "NS": "192.168.0.178"}
...           ]
...       }

${ZERO_DNS_PAYLOAD}=    {
...       "VN" : 1,
...       "DT" :
...           [ { "NS": "0.0.0.0" }
...           ]
...       }

${ALT_DNS_PAYLOAD}=    {
...       "VN" : 1,
...       "DT" :
...           [ { "NS": "8.8.8.8" },
...             { "NS": "12.45.67.8"},
...             { "NS": "45.78.90.2"}
...           ]
...       }

${TIME_SET_PAYLOAD}=    {
...       "VN" : 1,
...       "DT" : {
...                 "SC" : 1607904000,
...                 "TZ" : 0,
...                 "MD" : 1
...               }
...       }

${TIMEZONE_SET_PAYLOAD}=    {
...       "VN" : 1,
...       "DT" : {
...                 "SC" : 0,
...                 "TZ" : 47,
...                 "MD" : 3
...               }
...       }

${TIMEZONE_INVALID_SET_PAYLOAD}=    {
...       "VN" : 1,
...       "DT" : {
...                 "SC" : 0,
...                 "TZ" : 0,
...                 "MD" : 3
...               }
...       }

${ALT_IP_PAYLOAD_JSON}=    {
...        "VN" : 1,
...        "RC"  : 0,
...        "DT" : {
...                  "IN": "eth0",
...                  "IP": "${ALT_IP}",
...                  "SN": "255.255.255.0",
...                  "GW": "192.168.51.1"
...               }
...        }

*** Keywords ***

Set Firewall Setting Using XML
    [Arguments]    ${firewallXML}=${CURDIR}/../../Files/FirewallSettings/firewall.xml
    DCCP Connect    ${DEV_IP}    ${PORT}
    ${msg}=    PutCoAPFile    18    ${firewallXML}
    Log    Message value is ${msg}
    Should Be Equal    ${msg}[RC]    ${0}

Get Firewall Setting and Compare With XML
    DCCP Connect    ${DEV_IP}    ${PORT}
    ${msg}=    GetCoAPFile    18    ${CURDIR}/../../Files/FirewallSettings/firewall_get.xml
    ${set} =    OS.Get File    ${CURDIR}/../../Files/FirewallSettings/firewall.xml
    ${get} =    OS.Get File    ${CURDIR}/../../Files/FirewallSettings/firewall_get.xml
    Should Be Equal As Strings    ${set}    ${get}

Set DNS Using JSON
    [Arguments]    ${dns_json_payload}
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{data}=    Evaluate     json.loads($dns_json_payload)    json
    &{retData}=    Put Data    6    &{data}
    Should Be Equal    ${retData}[RC]    ${0}
    [Teardown]    DCCP Disconnect

Get DNS And Check for Entry
    [Arguments]    ${check_for_this_entry}
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{retData}=    Get Data    6
    Should Be Equal    ${retData}[RC]    ${0}
    Log    ${retData}
    Should contain    ${retData}.stringify()    ${check_for_this_entry}
    DCCP Disconnect

Get Device IP And Check for Entry
    [Arguments]    ${check_for_this_entry}
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{retData}=    Get Data    1
    Should Be Equal    ${retData}[RC]    ${0}
    Log    ${retData}
    Should contain    ${retData}.stringify()    ${check_for_this_entry}
    DCCP Disconnect

Get And Set Device IP
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{retData}=    Get Data    1
    Should Be Equal    ${retData}[RC]    ${0}
    Log    ${retData}
    &{retData}=    Put Data    1    &{retData}
    Should Be Equal    ${retData}[RC]    ${0}
    DCCP Disconnect

check if iptables has rule
    [Arguments]    ${policy}    ${filter_ip}    ${filter_port}
    ${rules}=    Execute command via SSH    iptables -L -n -v | grep "${policy}" | grep "${filter_ip}" | grep "${filter_port}"    True    ${PASSWORD}
    should contain    ${rules}    ${filter_ip}    msg=filter ip missing
    should contain    ${rules}    ${filter_port}    msg=filter port missing


*** Test Cases ***

DccpAction-SetFirewallSettings
    [Documentation]   Check one time set of firewall settings works, using XML which has default
    ...    policy of accept, to avoid dependency of interface name in test system
    [Tags]    settings_all    settings_dccp_device_firewall_settings
    Set Firewall Setting Using XML

DccpAction-SetFirewallSettings-Multiple-Times
    [Documentation]   Check for system failure issue which used to happen intermittently,
    ...    Bug 38045:System command failure occurred while doing firewall set operation - Intermittent issue
    [Tags]    settings_all    settings_dccp_device_firewall_settings
    Repeat Keyword    20 times     Set Firewall Setting Using XML

DccpAction-GetFirewallSettings
    [Documentation]   Get currently applied firewall settings and check if it matches with
    ...    previously set rules.
    [Tags]    settings_all    settings_dccp_device_firewall_settings
    Get Firewall Setting and Compare With XML

DccpAction-SetFirewallSettings-RejectIP
    [Documentation]   Check if firewall settings work when an ip reject rule is added
    [Tags]    settings_all    settings_dccp_device_firewall_settings
    Set Firewall Setting Using XML    ${firewall_ip_xml}
    check if iptables has rule    REJECT    192.168.100.37    tcp dpt:4059
    [Teardown]    Set Firewall Setting Using XML    ${firewall_acceptAll}

DccpAction-SetDnsSettings
    [Documentation]   Set new DNS settings
    [Tags]    settings_all    settings_dccp_device_dns_settings
    Set DNS Using JSON    ${DNS_PAYLOAD}

DccpAction-GetDnsSettings
    [Documentation]   Get currently applied DNS settings and check if it matches with
    ...    previously set DNS entries.
    [Tags]    settings_all    settings_dccp_device_dns_settings
    Get DNS And Check For Entry     192.168.0.178

Check DNS Settings
    [Documentation]    Deprecated
    [Tags]    settings_all    settings_dccp_device_dns_settings    not_ready
    Set DNS    ${ZERO_DNS_PAYLOAD}
    ${dns}=    Get Actual DNS File
    Should contain    ${dns}    0.0.0.0
    Set DNS    ${ALT_DNS_PAYLOAD}
    ${dns}=    Get Actual DNS File
    Should contain    ${dns}    8.8.8.8
    Should contain    ${dns}    12.45.67.8
    Should contain    ${dns}    45.78.90.2

DccpAction-RestartDevice
    [Documentation]    Not supported in all devices
    [Tags]    settings_dccp_device_reboot_settings    not_ready
    [Setup]    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Post Data    103
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    Check whether system restarted

DccpAction-SetTime
    [Documentation]    = AT-DCCP-Dccp_GenericFunctions-12 =
    [Tags]    settings_all    settings_dccp_device_time_settings
    [Setup]    Run keywords    Execute command in SYNCConnect   timedatectl set-ntp false
    ...   AND  DCCP Connect    ${DEV_IP}    ${PORT}
    &{data}=    Evaluate     json.loads($TIME_SET_PAYLOAD)    json
    &{retData}=    Put Data    5    &{data}
    Should Be Equal    ${retData}[RC]    ${0}
    &{msg}=    Get Data    5
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[DT][SC]    ${1607904000}
    [Teardown]    Run Keywords    DCCP Disconnect
    ...    AND    Execute command in SYNCConnect   timedatectl set-ntp true
    ...    AND    Close All Connections
    ...    AND    check for memory leak

DccpAction-SetInvalidTimezone
    [Documentation]    = AT-DCCP-Dccp_GenericFunctions-14 =
    [Tags]    settings_all    settings_dccp_device_time_settings
    [Setup]  DCCP Connect    ${DEV_IP}    ${PORT}
    &{data}=    Evaluate     json.loads($TIMEZONE_INVALID_SET_PAYLOAD)    json
    &{retData}=    Put Data    5    &{data}
    Should Be Equal    ${retData}[RC]    ${106}

DccpAction-SetValidTimezone
    [Documentation]    = AT-DCCP-Dccp_GenericFunctions-13 =
    [Tags]    settings_all    settings_dccp_device_time_settings
    [Setup]  DCCP Connect    ${DEV_IP}    ${PORT}
    &{data}=    Evaluate     json.loads($TIMEZONE_SET_PAYLOAD)    json
    &{retData}=    Put Data    5    &{data}
    Should Be Equal    ${retData}[RC]    ${0}
    DCCP Disconnect
    Check whether device restarted
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Get Data    5
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[DT][TZ]    ${47}
    [Teardown]    Run Keywords    DCCP Disconnect
    ...    AND    Close All Connections
    ...    AND    check for memory leak

Set Device IP
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    [Setup]    DCCP Connect    ${DEV_IP}    ${PORT}
    &{data}=    Evaluate     json.loads($ALT_IP_PAYLOAD_JSON)    json
    &{retData}=    Put Data    1    &{data}
    Should Be Equal    ${retData}[RC]    ${0}


DccpAction-GetIpSettings
    [Documentation]   Get currently applied IP settings and check if it matches with
    ...    current device IP
    [Tags]    settings_all    settings_dccp_device_ip_settings
    Get Device IP And Check for Entry    ${DEV_IP}

DccpAction-SetIpSettings
    [Documentation]   Set back IP settings that were retrieved from the device
    [Tags]    settings_all    settings_dccp_device_ip_settings
    Get and Set Device IP
    #Wait for network restart
    Check whether device restarted
    Get Device IP And Check for Entry    ${DEV_IP}

