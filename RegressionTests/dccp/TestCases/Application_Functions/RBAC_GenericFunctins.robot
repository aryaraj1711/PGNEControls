*** Settings ***
Suite Setup       Run Keywords    Install and License Syncconnect
...               AND    Check whether Firmware is running
Suite Teardown    Close All Connections
Test Setup        Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
Test Teardown     check for memory leak
Resource          ../../GlobalResources/Resource.robot
Resource          Resource.robot

Test Timeout        300 seconds

*** Variables ***
${DEV_IP}         192.168.100.39
${PORT}           5683
${cert1}          Download_without_permission.zip
${cert2}          Download_with_permission.zip
${cert3}          Download_Apply_with_permission.zip
${cert4}          Upload_with_permission.zip
${cert5}          Uploadwithoutpermission.zip
${cert6}          StopFirmwareWithoutpermission.zip
${cert7}          StopFirmwareWithpermission.zip
${cert8}          StartFirmwareWithoutpermission.zip
${cert9}          StartFirmwareWithpermission.zip
${cert10}         StartSYNCDbWithoutpermission.zip
${cert11}         StartSYNCDbWithpermission.zip
${cert12}         GetTimeInfoWithoutpermission.zip
${cert13}         GetTimeInfoWithpermission.zip
${cert14}         GetIpConfigurationInfoWithoutPermission.zip
${cert15}         GetIpConfigurationInfoWithPermission.zip
${cert16}         GetVersionInfoWithoutPermission.zip
${cert17}         GetVersionInfoWithPermission.zip
${cert18}         DbDeleteWithoutPermission.zip
${cert19}         DbDeleteWithPermission.zip
${cert20}         InstallLicensetoDeviceWithoutpermission1.zip
${cert21}         InstallLicensetoDeviceWithpermission.zip
${cert22}         DeviceSettingsSecurityAdvancedResetTruststoreWithoutpermission.zip
${cert23}         DeviceSettingsSecurityAdvancedResetTruststoreWithpermission.zip
${cert24}         Device SettingsSecurityAdvancedInstallTruststoreWithoutpermission.zip
${cert25}         Device SettingsSecurityAdvancedInstallTruststoreWithpermission.zip
${cert26}         DevicesystemlogsWithoutpermission.zip
${cert27}         DevicesystemlogsWithpermission.zip
${cert28}         Device accesslogsWithoutpermission.zip
${cert29}         Device accesslogsWithpermission.zip
${cert30}         CommunicationlogWithoutpermission.zip
${cert31}         CommunicationlogWithpermission.zip
${cert32}         PDClogsWithoutpermission.zip
${cert33}         PDClogsWithpermission.zip
${cert34}         GlobalFullPermission.zip
${cert35}         Download_Apply_without_permission.zip
${cert36}         UpdateDccpBundleWithPermission.zip
${cert37}         UpdateDccpBundleWithoutPermission.zip
${cert38}         Update_Update_packages_with_permission.zip
${cert39}         Update_Update_packages_without_permission.zip
${cert40}         GlobalAdminAllPermission.zip
${cert41}         Download_Third_party_application_without.zip
${cert42}         Download_Third_party_application.zip
${USERNAME}       user
${PASSWORD}       kalki

*** Test Cases ***
Download_trust_store_to_device
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-1 =
    [Tags]    settings_all    settings_dccp_device_rbac
    Download trust store to device

DownLoadWithoutPermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-2 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert1}
    ${msg}=    PutCoAPFile    1    ${CURDIR}/../../Files/ConfigWrapperToDownload.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${131}
    [Teardown]    DCCP Disconnect

DownLoadWithPermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-3 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert2}
    &{msg}=    PutCoAPFile    1    ${CURDIR}/../../Files/ConfigWrapperToDownload.tar.gz
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    [Teardown]    DCCP Disconnect

DownLoadApplyWithPermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-4 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert3}
    &{msg}=    Post Data    104
    Log    Message value is &{msg}
    Should Be True    '${msg}[RC]'=='0' or '${msg}[RC]'=='444' or '${msg}[RC]'=='443' or '${msg}[RC]'=='421'
    [Teardown]    DCCP Disconnect

DownLoadApplyWithoutPermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-5 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert35}
    &{msg}=    Post Data    104
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${131}
    [Teardown]    DCCP Disconnect

UpLoadWithPermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-6 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert4}
    ${var1}=    GetCoAPFile    1    ${CURDIR}/../../Files/ConfigWrapperUploaded.tar.gz
    Log    Message value is ${var1}
    Should Be Equal    ${var1}    ${True}
    [Teardown]    DCCP Disconnect

UpLoadWithoutPermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-7 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert5}
    ${var1}=    GetCoAPFile    1    ${CURDIR}/../../Files/ConfigWrapperUploaded.tar.gz
    Log    Message value is ${var1}
    Should Be Equal    ${var1}    ${False}
    [Teardown]    DCCP Disconnect

Stop_FirmwareWithoutPermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-8 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert6}
    &{msg}=    Post Data    102
    Log    Message value is &{msg}
    [Teardown]    DCCP Disconnect

Stop_FirmwareWithPermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-9 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert7}
    &{msg}=    Post Data    102
    Log    Message value is &{msg}
    [Teardown]    DCCP Disconnect

Start_FirmwareWithoutPermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-10 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert8}
    &{msg}=    Post Data    101
    Log    Message value is &{msg}
    [Teardown]    DCCP Disconnect

Start_FirmwareWithPermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-11 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert9}
    &{msg}=    Post Data    101
    Log    Message value is &{msg}
    [Teardown]    DCCP Disconnect

StartSyncDbWithoutPermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-12 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert10}
    &{msg}=    GetDataWithArgs    0    fc=22
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    [Teardown]    DCCP Disconnect

StartSyncDbWithPermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-13 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert11}
    &{msg}=    GetDataWithArgs    0    fc=22
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    [Teardown]    DCCP Disconnect

Get Time Info Without Permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-14 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert12}
    &{msg}=    Get Data    5
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${131}
    [Teardown]    DCCP Disconnect

Get Time Info With Permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-15 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert13}
    &{msg}=    Get Data    5
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    [Teardown]    DCCP Disconnect

Get IpConfiguration Info Without Permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-16 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert14}
    &{msg}=    Get Data    1
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${131}
    [Teardown]    DCCP Disconnect

Get IpConfiguration Info With Permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-17 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert15}
    &{msg}=    Get Data    1
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    [Teardown]    DCCP Disconnect

Get Version Info Without Permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-18 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert16}
    &{msg}=    Get Data    9
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${131}
    [Teardown]    DCCP Disconnect

Get Version Info With Permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-19 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert17}
    &{msg}=    Get Data    9
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    [Teardown]    DCCP Disconnect

DbDeleteWithout Permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-20 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert18}
    &{msg}=    Post Data    105
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${131}
    [Teardown]    DCCP Disconnect

DbDeleteWith_Permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-21 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert19}
    &{msg}=    Post Data    105
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    [Teardown]    DCCP Disconnect

InstallLicensetoDeviceWithoutpermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-22 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert20}
    ${license_present}=    Run Keyword And Return Status    OS.File Should Exist    ${InputFilesDir}/licenses/license_${device_ip}.klb
    ${licfile}=    Set variable if    ${license_present}    ${InputFilesDir}/licenses/license_${device_ip}.klb
    ...    ${InputFilesDir}/licenses/license.klb
    convertzip2tar    ${licfile}    ${InputFilesDir}/licenses/DeviceLicense.tar.gz
    ${msg}=    PutCoAPFile    8     ${InputFilesDir}/licenses/DeviceLicense.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${131}
    [Teardown]    DCCP Disconnect

InstallLicensetoDeviceWithpermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-23 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert21}
    ${license_present}=    Run Keyword And Return Status    OS.File Should Exist    ${InputFilesDir}/licenses/license_${device_ip}.klb
    ${licfile}=    Set variable if    ${license_present}    ${InputFilesDir}/licenses/license_${device_ip}.klb
    ...    ${InputFilesDir}/licenses/license.klb
    convertzip2tar    ${licfile}    ${InputFilesDir}/licenses/DeviceLicense.tar.gz
    &{msg}=    PutCoAPFile    8    ${InputFilesDir}/licenses/DeviceLicense.tar.gz
    Log    Message value is &{msg}
    Should Be True    '${msg}[RC]'=='0' or '${msg}[RC]'=='148' or '${msg}[RC]'=='443'
    Should Not Be True      '${msg}[RC]'=='131'
    [Teardown]    DCCP Disconnect

DeviceSettingsSecurityAdvancedResetTruststoreWithoutpermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-24 =
    [Tags]    settings_all    settings_dccp_device_rbac    not_ready
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert22}
    &{msg}=    Post Data    105
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    [Teardown]    DCCP Disconnect

DeviceSettingsSecurityAdvancedResetTruststoreWithpermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-25 =
    [Tags]    settings_all    settings_dccp_device_rbac    not_ready
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert23}
    &{msg}=    Post Data    105
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    [Teardown]    DCCP Disconnect

Device SettingsSecurityAdvancedInstallTruststoreWithoutpermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-26 =
    [Tags]    settings_all    settings_dccp_device_rbac    not_ready
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert24}
    &{msg}=    Post Data    105
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    [Teardown]    DCCP Disconnect

Device SettingsSecurityAdvancedInstallTruststoreWithpermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-27 =
    [Tags]    settings_all    settings_dccp_device_rbac    not_ready
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert25}
    &{msg}=    Post Data    105
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    [Teardown]    DCCP Disconnect

DevicesystemlogsWithout permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-28 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert26}
    ${msg}=    GetCoAPFile    14    ${CURDIR}/../../Files/Compressed tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${False}
    [Teardown]    DCCP Disconnect

DevicesystemlogsWith permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-29 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert27}
    ${msg}=    GetCoAPFile    14    ${CURDIR}/../../Files/Compressed tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${True}
    [Teardown]    DCCP Disconnect

Device accesslogsWithout permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-30 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert28}
    ${msg}=    GetCoAPFile    15    ${CURDIR}/../../Files/Compressed tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${False}
    [Teardown]    DCCP Disconnect

Device accesslogsWith permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-31 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert29}
    ${msg}=    GetCoAPFile    15    ${CURDIR}/../../Files/Compressed tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${True}
    [Teardown]    DCCP Disconnect

CommunicationlogWithoutpermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-32 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert30}
    ${msg}=    GetCoAPFile    12    ${CURDIR}/../../Files/Compressed tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${False}
    [Teardown]    DCCP Disconnect

CommunicationlogWithpermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-33 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert31}
    ${msg}=    GetCoAPFile    12    ${CURDIR}/../../Files/Compressed tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${True}
    [Teardown]    DCCP Disconnect

PDClogsWithoutpermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-34 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert32}
    ${msg}=    GetCoAPFile    13    ${CURDIR}/../../Files/Compressed tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${False}
    [Teardown]    DCCP Disconnect

PDClogsWithpermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-35 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert33}
    ${msg}=    GetCoAPFile    13    ${CURDIR}/../../Files/Compressed tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${True}
    [Teardown]    DCCP Disconnect

Full_Permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-36 =
    [Tags]    settings_all    settings_dccp_device_rbac
    #DownLoadWithPermission
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert34}
    &{msg}=    PutCoAPFile    1    ${CURDIR}/../../Files/ConfigWrapperToDownload.tar.gz
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    Sleep    5s
    DCCP Disconnect
    #DownLoadApplyWithPermission
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert34}
    &{msg}=    Post Data    104
    Log    Message value is &{msg}
    Should Be True    '${msg}[RC]'=='0' or '${msg}[RC]'=='151' or '${msg}[RC]'=='443' or '${msg}[RC]'=='421'
    Sleep    5s
    DCCP Disconnect
    #UpLoadWithPermission
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert34}
    ${var1}=    GetCoAPFile    1    ${CURDIR}/../../Files/ConfigWrapperToDownload.tar.gz
    Log    Message value is ${var1}
    Should Be Equal    ${var1}    ${True}
    Sleep    5s
    DCCP Disconnect
    #Stop_FirmwareWithPermission
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert34}
    &{msg}=    Post Data    102
    Log    Message value is &{msg}
    DCCP Disconnect
    #Start_FirmwareWithPermission
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert34}
    &{msg}=    Post Data    101
    Log    Message value is &{msg}
    DCCP Disconnect

Global_Admin_Permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-37 =
    [Tags]    settings_all    settings_dccp_device_rbac
    #DownLoadWithPermission
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert40}
    &{msg}=    PutCoAPFile    1    ${CURDIR}/../../Files/ConfigWrapperToDownload.tar.gz
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    Sleep    5s
    DCCP Disconnect
    #DownLoadApplyWithPermission
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert40}
    &{msg}=    Post Data    104
    Log    Message value is &{msg}
    Should Be True    '${msg}[RC]'=='0' or '${msg}[RC]'=='151' or '${msg}[RC]'=='443' or '${msg}[RC]'=='421'
    Sleep    5s
    DCCP Disconnect
    #UpLoadWithPermission
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert40}
    ${var1}=    GetCoAPFile    1    ${CURDIR}/../../Files/ConfigWrapperToDownload.tar.gz
    Log    Message value is ${var1}
    Should Be Equal    ${var1}    ${True}
    Sleep    5s
    DCCP Disconnect
    #Stop_FirmwareWithPermission
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert40}
    &{msg}=    Post Data    102
    Log    Message value is &{msg}
    DCCP Disconnect
    #Start_FirmwareWithPermission
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert40}
    &{msg}=    Post Data    101
    Log    Message value is &{msg}
    DCCP Disconnect

UpdateDccpBundle with permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-38 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert36}
    &{msg}=    PutCoAPFile    3    ${InputFilesDir}/${arch}/FirmwareBundles/EC/dccp.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}[RC]    ${0}
    [Teardown]    DCCP Disconnect

UpdateDccpBundle without permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-39 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert37}
    ${msg}=    PutCoAPFile    3    ${InputFilesDir}/${arch}/FirmwareBundles/EC/dccp.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${131}
    [Teardown]    DCCP Disconnect

UpdateGpcBundle with permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-40 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert36}
    &{msg}=    PutCoAPFile    2    ${InputFilesDir}/${arch}/FirmwareBundles/EC/gpc.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}[RC]    ${0}
    [Teardown]    DCCP Disconnect

UpdateGpcBundle without permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-41 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert37}
    ${msg}=    PutCoAPFile    2    ${InputFilesDir}/${arch}/FirmwareBundles/EC/gpc.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${131}
    [Teardown]    DCCP Disconnect

UpdatePackageBundle with permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-42 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert38}
    &{msg}=    PutCoAPFile    4    ${InputFilesDir}/${arch}/FirmwareBundles/EC/update.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}[RC]    ${0}
    [Teardown]    DCCP Disconnect

UpdatePackageBundle without permission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-43 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert39}
    ${msg}=    PutCoAPFile    4    ${InputFilesDir}/${arch}/FirmwareBundles/EC/update.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${131}
    [Teardown]    DCCP Disconnect

InstallCloudLicensetoDeviceWithoutpermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-44 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert20}
    ${msg}=    PutCoAPFile    9    ${CURDIR}/../../Files/LicFiles/Cloud_Connectivity.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${131}
    [Teardown]    DCCP Disconnect

InstallCloudLicensetoDeviceWithpermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-45 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert21}
    &{msg}=    PutCoAPFile    9    ${CURDIR}/../../Files/LicFiles/Cloud_Connectivity.tar.gz
    Log    Message value is &{msg}
    # Check RC value for success, both automatic reboot and reboot required cases.
    Should Be True    '${msg}[RC]'=='0' or '${msg}[RC]'=='148' or '${msg}[RC]'=='443'
    Should Not Be True      '${msg}[RC]'=='131'
    [Teardown]    DCCP Disconnect

Download thirdparty Withoutpermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-46 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert41}
    ${msg}=    PutCoAPFile    7    ${InputFilesDir}/${arch}/FirmwareBundles/EC/tp.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}    ${131}
    [Teardown]    DCCP Disconnect

Download_thirdparty_Withpermission
    [Documentation]    = AT-DCCP-RBAC_GenericFunctions-47 =
    [Tags]    settings_all    settings_dccp_device_rbac
    DCCP Connect_RBAC    ${DEV_IP}    ${PORT}    ${cert42}
    ${msg}=    PutCoAPFile    7    ${InputFilesDir}/${arch}/FirmwareBundles/EC/tp.tar.gz
    Log    Message value is ${msg}
    Should Be True    '${msg}[RC]'=='0' or '${msg}[RC]'=='444' or '${msg}[RC]'=='443'
    Should Not Be True      '${msg}[RC]'=='131'
    [Teardown]    DCCP Disconnect
