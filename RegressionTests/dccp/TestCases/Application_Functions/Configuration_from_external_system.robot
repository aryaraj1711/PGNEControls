*** Settings ***
Suite Setup       Run Keywords    Install and License Syncconnect
...               AND    Check whether Firmware is running
Test Setup        Sleep    10s
Test Teardown     Check for memory leak in dccp
Resource          ../../GlobalResources/Resource.robot
Resource          Resource.robot
Library           ../../../Libs/Custom_Requests.py

Test Timeout        300 seconds

*** Variables ***
${DEV_IP}         192.168.100.52
${PORT}           5683
${USERNAME}       user
${PASSWORD}       kalki
${Base_URL}       http://${DEV_IP}:8080/services/
${body1}          ${CURDIR}/../../Files/XML_files/test.xml
${body2}          ${CURDIR}/../../Files/XML_files/ethernet_port_mismatch.xml
${body3}          ${CURDIR}/../../Files/XML_files/ethernet_port_count_exceeds_the_limit.xml
${body4}          ${CURDIR}/../../Files/XML_files/ethernet_port_count_zero.xml
${body5}          ${CURDIR}/../../Files/XML_files/More_Ethernet_ports_configured_in_PortMapping_than_in_GeneralSettings.xml
${body6}          ${CURDIR}/../../Files/XML_files/Mismatch_in_GeneralSettings_and_PortMapping_of_serial_port_count.xml
${body7}          ${CURDIR}/../../Files/XML_files/serial_port_count_exceeds_the_limit.xml
${body8}          ${CURDIR}/../../Files/XML_files/Serial_port_count_zero.xml
${body9}          ${CURDIR}/../../Files/XML_files/More_Serial_ports_configured_in_PortMapping_than_in_GeneralSettings.xml
${body10}         ${CURDIR}/../../Files/XML_files/Mapping_exceeds_the_limit.xml
${body11}         ${CURDIR}/../../Files/XML_files/Syncdb_enable.xml
${body12}         ${CURDIR}/../../Files/XML_files/Syncdb_disable.xml
${body13}         ${CURDIR}/../../Files/XML_files/Disable_communication_log.xml
${body14}         ${CURDIR}/../../Files/XML_files/Enable_communication_log.xml
${body15}         ${CURDIR}/../../Files/XML_files/Enable_diagnostic_log.xml
${body16}         ${CURDIR}/../../Files/XML_files/Disable_diagnostic_log.xml
${body17}         ${CURDIR}/../../Files/XML_files/Diagnostic_log_warning_only.xml
${body18}         ${CURDIR}/../../Files/XML_files/Diagnostic_log_error_only.xml
${body19}         ${CURDIR}/../../Files/XML_files/Diagnostic_log_notice_only.xml
${body20}         ${CURDIR}/../../Files/XML_files/Diagnostic_log_debug_only.xml
${body21}         ${CURDIR}/../../Files/XML_files/Diagnostic_log_info_only.xml
${body22}         ${CURDIR}/../../Files/XML_files/Diagnostic_log_all.xml
${body23}         ${CURDIR}/../../Files/XML_files/Enable_PDC_log.xml
${body24}         ${CURDIR}/../../Files/XML_files/Disable_PDC_log.xml
${body25}         ${CURDIR}/../../Files/XML_files/PDC_log_warning_only.xml
${body26}         ${CURDIR}/../../Files/XML_files/PDC_log_error_only.xml
${body27}         ${CURDIR}/../../Files/XML_files/PDC_log_notice_only.xml
${body28}         ${CURDIR}/../../Files/XML_files/PDC_log_debug_only.xml
${body29}         ${CURDIR}/../../Files/XML_files/PDC_log_info_only.xml
${body30}         ${CURDIR}/../../Files/XML_files/PDC_log_all.xml
${body}           ${CURDIR}/../../Files/XML_files/log.xml

*** Test Cases ***
Put_Configuration_File
    [Documentation]    = AT-DCCP-Configuration_from_external_system-1 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    [Setup]    Create Session    put_configuration    ${Base_URL}
    ${file_data}=    Get Binary File    ${body1}
    ${files}=    Create Dictionary    file=${file_data}
    ${resp}=    Put Request    put_configuration    v1.0/configuration    files=${files}
    Log    ${resp}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Teardown]    Delete All Sessions

Post_Configuration_File
    [Documentation]    = AT-DCCP-Configuration_from_external_system-2 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    Post To Url    ${Base_URL}    v1.0/configuration/apply        
    Log to console    ${response.status_code}
    Log to console    ${response.content}
    Should Be Equal As Strings    ${response.status_code}    200
    [Teardown]    Delete All Sessions

Get_Configuration_File
    [Documentation]    = AT-DCCP-Configuration_from_external_system-3 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    [Setup]    Create Session    get_configuration    ${Base_URL}
    ${response}=    get request    get_configuration    v1.0/configuration
    Log to console    ${response.status_code}
    Log to console    ${response.content}
    Remove File    ${CURDIR}/../../Files/XML_files/test_uploaded.xml
    Create Binary File    ${CURDIR}/../../Files/XML_files/test_uploaded.xml    ${response.content}
    OperatingSystem.File Should Exist    ${CURDIR}/../../Files/XML_files/test_uploaded.xml
    [Teardown]    Delete All Sessions

Comparing_downloaded_and_uploaded_xml_files
    [Documentation]    = AT-DCCP-Configuration_from_external_system-4 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    OperatingSystem.File Should Exist    ${CURDIR}/../../Files/XML_files/test.xml
    OperatingSystem.File Should Exist    ${CURDIR}/../../Files/XML_files/test_uploaded.xml
    Diff Files    ${CURDIR}/../../Files/XML_files/test.xml    ${CURDIR}/../../Files/XML_files/test_uploaded.xml


Mismatch_in_GeneralSettings_and_PortMapping_of_ethernet_port_count
    [Documentation]    = AT-DCCP-Configuration_from_external_system-5 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body2}
    Should Contain    ${response.content}    "Ethernet port count in PortMapping does not match with that in GeneralSettings. [PortMapping]"

Ethernet_port_count_exceeds_the_limit
    [Documentation]    = AT-DCCP-Configuration_from_external_system-6 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body3}
    Should Contain    ${response.content}    Element '{http://kalkitech.com/sync/XMLSchema/config/01}EthernetPortCount': [facet 'maxInclusive'] The value '11' is greater than the maximum value allowed ('10').

Ethernet_port_count_zero
    [Documentation]    = AT-DCCP-Configuration_from_external_system-7 =
    ${response}=    XML Put and Post    ${body4}
    Should Contain    ${response.content}    Element '{http://kalkitech.com/sync/XMLSchema/config/01}EthernetPortCount': [facet 'minInclusive'] The value '0' is less than the minimum value allowed ('1').

More_Ethernet_ports_configured_in_PortMapping_than_in_GeneralSettings
    [Documentation]    = AT-DCCP-Configuration_from_external_system-8 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body5}
    Should Contain    ${response.content}    "More Ethernet ports configured in PortMapping than in GeneralSettings. [PortMapping]"

Mismatch_in_GeneralSettings_and_PortMapping_of_serial_port_count
    [Documentation]    = AT-DCCP-Configuration_from_external_system-9 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body6}
    Should Contain    ${response.content}    "Com port count in PortMapping does not match with that in GeneralSettings. [PortMapping]"

Serial_port_count_exceeds_the_limit
    [Documentation]    = AT-DCCP-Configuration_from_external_system-10 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body7}
    Should Contain    ${response.content}    "Element '{http://kalkitech.com/sync/XMLSchema/config/01}SerialPortCount': [facet 'maxInclusive'] The value '100' is greater than the maximum value allowed ('64').

Serial_port_count_zero
    [Documentation]    = AT-DCCP-Configuration_from_external_system-11 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body8}
    Should Contain    ${response.content}    "Element '{http://kalkitech.com/sync/XMLSchema/config/01}SerialPortCount': [facet 'minInclusive'] The value '0' is less than the minimum value allowed ('1').

More_Serial_ports_configured_in_PortMapping_than_in_GeneralSettings
    [Documentation]    = AT-DCCP-Configuration_from_external_system-12 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body9}
    Should Contain    ${response.content}    "More Com ports configured in PortMapping than in GeneralSettings. [PortMapping]"

Mapping_exceeds_the_limit
    [Documentation]    = AT-DCCP-Configuration_from_external_system-13 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body10}
    Should Contain    ${response.content}    "Points exceed configured profile row points.[DNPTCPSlave_1, Node2, map1]"

Syncdb_monitor_enable
    [Documentation]    = AT-DCCP-Configuration_from_external_system-14 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body11}
    Sleep    5s
    ${output}=    Get listening port    64727    True    ${PASSWORD}
    Should Contain    ${output}    tcp
    Should Contain    ${output}    127.0.0.1:64727
    Should Contain    ${output}    LISTEN

Syncdb_monitor_disable
    [Documentation]    = AT-DCCP-Configuration_from_external_system-15 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body12}
    Sleep    5s
    ${output}=    Get listening port    64727    True    ${PASSWORD}
    Should Not Contain    ${output}    tcp
    Should Not Contain    ${output}    127.0.0.1:64727
    Should Not Contain    ${output}    LISTEN
    

Communication_log_disabled
    [Documentation]    = AT-DCCP-Configuration_from_external_system-16 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body13}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Contain    ${logging_conf}    \#local5.=debug :omfile:$log_rotation_ram_communication
    Should Contain    ${logging_conf}    \#local5.=info :omfile:$log_rotation_ram_communication

Communication_log_enabled
    [Documentation]    = AT-DCCP-Configuration_from_external_system-17 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body14}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Not Contain    ${logging_conf}    \#local5.=debug :omfile:$log_rotation_ram_communication
    Should Not Contain    ${logging_conf}    \#local5.=info :omfile:$log_rotation_ram_communication
    Should Contain    ${logging_conf}    local5.=debug :omfile:$log_rotation_ram_communication
    Should Contain    ${logging_conf}    local5.=info :omfile:$log_rotation_ram_communication

Diagnostic_log_enabled
    [Documentation]    = AT-DCCP-Configuration_from_external_system-18 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body15}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Contain    ${logging_conf}    local4.=crit :omfile:$log_rotation_flash_system

Diagnostic_log_disabled
    [Documentation]    = AT-DCCP-Configuration_from_external_system-19 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body16}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Not Contain    ${logging_conf}    local4.=crit :omfile:$log_rotation_flash_system

Diagnostic_log_warning_only
    [Documentation]    = AT-DCCP-Configuration_from_external_system-20 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body17}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Contain    ${logging_conf}    local4.=warning :omfile:$log_rotation_flash_system
    Should Not Contain Any    ${logging_conf}    local4.\=crit    local4.\=err    local4.\=notice    local4.\=debug    local4.\=info

Diagnostic_log_error_only
    [Documentation]    = AT-DCCP-Configuration_from_external_system-21 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body18}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Contain    ${logging_conf}    local4.=err :omfile:$log_rotation_flash_system
    Should Not Contain Any    ${logging_conf}    local4.\=crit    local4.\=warning    local4.\=notice    local4.\=debug    local4.\=info

Diagnostic_log_notice_only
    [Documentation]    = AT-DCCP-Configuration_from_external_system-22 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body19}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Contain    ${logging_conf}    local4.=notice :omfile:$log_rotation_flash_system
    Should Not Contain Any    ${logging_conf}    local4.\=crit    local4.\=warning    local4.\=err    local4.\=debug    local4.\=info

Diagnostic_log_debug_only
    [Documentation]    = AT-DCCP-Configuration_from_external_system-23 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body20}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Contain    ${logging_conf}    local4.=debug :omfile:$log_rotation_flash_system
    Should Not Contain Any    ${logging_conf}    local4.\=crit    local4.\=warning    local4.\=err    local4.\=notice    local4.\=info

Diagnostic_log_info_only
    [Documentation]    = AT-DCCP-Configuration_from_external_system-24 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body21}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Contain    ${logging_conf}    local4.=info :omfile:$log_rotation_flash_system
    Should Not Contain Any    ${logging_conf}    local4.\=crit    local4.\=warning    local4.\=err    local4.\=notice    local4.\=debug

Diagnostic_log_all
    [Documentation]    = AT-DCCP-Configuration_from_external_system-25 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body22}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Contain    ${logging_conf}    local4.=crit :omfile:$log_rotation_flash_system
    Should Contain    ${logging_conf}    local4.=err :omfile:$log_rotation_flash_system
    Should Contain    ${logging_conf}    local4.=warning :omfile:$log_rotation_flash_system
    Should Contain    ${logging_conf}    local4.=notice :omfile:$log_rotation_flash_system
    Should Contain    ${logging_conf}    local4.=debug :omfile:$log_rotation_flash_system
    Should Contain    ${logging_conf}    local4.=info :omfile:$log_rotation_flash_system

PDC_log_enabled
    [Documentation]    = AT-DCCP-Configuration_from_external_system-26 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body23}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Contain    ${logging_conf}    local3.=crit :omfile:$log_rotation_flash_pdc

PDC_log_disabled
    [Documentation]    = AT-DCCP-Configuration_from_external_system-27 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body24}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Not Contain    ${logging_conf}    local3.=crit :omfile:$log_rotation_flash_pdc

PDC_log_warning_only
    [Documentation]    = AT-DCCP-Configuration_from_external_system-28 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body25}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Contain    ${logging_conf}    local3.=warning :omfile:$log_rotation_flash_pdc
    Should Not Contain Any    ${logging_conf}    local3.\=crit    local3.\=err    local3.\=notice    local3.\=debug    local3.\=info

PDC_log_error_only
    [Documentation]    = AT-DCCP-Configuration_from_external_system-29 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body26}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Contain    ${logging_conf}    local3.=err :omfile:$log_rotation_flash_pdc
    Should Not Contain Any    ${logging_conf}    local3.\=crit    local3.\=warning    local3.\=notice    local3.\=debug    local3.\=info

PDC_log_notice_only
    [Documentation]    = AT-DCCP-Configuration_from_external_system-30 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body27}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Contain    ${logging_conf}    local3.=notice :omfile:$log_rotation_flash_pdc
    Should Not Contain Any    ${logging_conf}    local3.\=crit    local3.\=warning    local3.\=err    local3.\=debug    local3.\=info

PDC_log_debug_only
    [Documentation]    = AT-DCCP-Configuration_from_external_system-31 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body28}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Contain    ${logging_conf}    local3.=debug :omfile:$log_rotation_flash_pdc
    Should Not Contain Any    ${logging_conf}    local3.\=crit    local3.\=warning    local3.\=err    local3.\=notice    local3.\=info

PDC_log_info_only
    [Documentation]    = AT-DCCP-Configuration_from_external_system-32 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body29}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Contain    ${logging_conf}    local3.=info :omfile:$log_rotation_flash_pdc
    Should Not Contain Any    ${logging_conf}    local3.\=crit    local3.\=warning    local3.\=err    local3.\=notice    local3.\=debug

PDC_log_all
    [Documentation]    = AT-DCCP-Configuration_from_external_system-33 =
    [Tags]    settings_all    settings_dccp_application_functions    not_ready
    ${response}=    XML Put and Post    ${body30}
    ${logging_conf}=    Get sync_rsyslog configuration file
    Should Contain    ${logging_conf}    local3.=crit :omfile:$log_rotation_flash_pdc
    Should Contain    ${logging_conf}    local3.=err :omfile:$log_rotation_flash_pdc
    Should Contain    ${logging_conf}    local3.=warning :omfile:$log_rotation_flash_pdc
    Should Contain    ${logging_conf}    local3.=notice :omfile:$log_rotation_flash_pdc
    Should Contain    ${logging_conf}    local3.=debug :omfile:$log_rotation_flash_pdc
    Should Contain    ${logging_conf}    local3.=info :omfile:$log_rotation_flash_pdc
