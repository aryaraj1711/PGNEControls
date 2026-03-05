** Settings ***
Resource          ../../GlobalResources/Resource.robot
Library           ../../Files/zLicenseCheck/generateLicHky.py
Library           OperatingSystem
Suite Setup       Run Keywords    Install and License Syncconnect
...    AND    Check whether Firmware is running
...    AND    Get Device License Files
Test Teardown     Run Keywords    DCCP Disconnect
...    AND    check for memory leak

Test Timeout        300 seconds
   
*** Variables ***
${DEV_IP}         192.168.100.17
${PORT}           5683
${USERNAME}       user
${PASSWORD}       kalki
${sig}            54996d627bbf279fcc94ae6f5132e61ddadd24f398aa609ba92e7b05c3f92401       
${DeviceFolder}   Device1     
${LicFileLocation}       /home/${USERNAME}

*** Test Cases ***

Install License with Incorrect Hash Should Fail
    [Documentation]    = AT-DCCP-DDccp_LicenseVerificationFunctions-1 =
    [Tags]    settings_all    settings_dccp_licensecheck    not_ready
    [Setup]    DCCP Connect    ${DEV_IP}    ${PORT}
    ${status}=     Install product License     ${DeviceFolder}     WrongHash
    Log     ${status}
    Should Not be True       ${status}

Install License with Incorrect OID Should Fail
    [Documentation]    = AT-DCCP-DDccp_LicenseVerificationFunctions-1 =
    [Tags]    settings_all    settings_dccp_licensecheck    not_ready
    [Setup]    DCCP Connect    ${DEV_IP}    ${PORT}
    ${status}=     Install product License     ${DeviceFolder}     WrongOID
    Log      ${status}
    Should Not be True       ${status}

Install License with Incorrect Interface Count Should Fail
    [Documentation]    = AT-DCCP-DDccp_LicenseVerificationFunctions-1 =
    [Tags]    settings_all    settings_dccp_licensecheck    not_ready
    [Setup]    DCCP Connect    ${DEV_IP}    ${PORT}
    ${status}=     Install product License     ${DeviceFolder}     WrongEthInterface
    Log      ${status}
    Should Not be True       ${status}


Install License with Correct hash Should Pass
    [Documentation]    = AT-DCCP-DDccp_LicenseVerificationFunctions-1 =
    [Tags]    settings_all    settings_dccp_licensecheck    not_ready
    [Setup]    DCCP Connect    ${DEV_IP}    ${PORT}
    Run kalki-license-tool    LicReqV1.hky
    ${sigA} =    OperatingSystem.Get File    ${CURDIR}/../../Files/zLicenseCheck/LicReqV1.hky_sig.hex
    Log     ${sigA}    
    Run keyword If    '${sigA}'=='${sig}'     Log   Hardware Signature Matched
    ...  ELSE      Log     Hardware Signature Mismatch, genrate License for Device
    ...  AND       FAIL
    &{msg}=    PutCoAPFile    8     ${CURDIR}/../../Files/zLicenseCheck/LicenseVerification/${DeviceFolder}/CorrectHash/ProductLicense.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}[RC]    ${0}
    Check whether device restarted
    [Teardown]    Remove Files     LicReqV1.hky    LicReqV1.hky_sig.hex    LicReqV1.hky_sig.props     LicReqV1.hky_Manifest.xml   


** Keywords ***
Run kalki-license-tool
    [Arguments]    ${arg1}
    ${output}=    Execute Command    rm -f ${LicFileLocation}/LicReq.hky
    ${output}=    Execute Command    kalki-license-tool --all    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    SSHLibrary.File Should Exist    ${LicFileLocation}/LicReq.hky
    ${output}=    Execute Command    tar -xf ${LicFileLocation}/LicReq.hky
    SSHLibrary.Get File    ${LicFileLocation}/LicReq.hky    ${CURDIR}/../../Files/zLicenseCheck/${arg1}
    SSHLibrary.Get File    ${LicFileLocation}/sig.hex    ${CURDIR}/../../Files/zLicenseCheck/${arg1}_sig.hex
    SSHLibrary.Get File    ${LicFileLocation}/sig.props    ${CURDIR}/../../Files/zLicenseCheck/${arg1}_sig.props
    SSHLibrary.Get File    ${LicFileLocation}/Manifest.xml    ${CURDIR}/../../Files/zLicenseCheck/${arg1}_Manifest.xml


Install product License
    [Arguments]     ${DeviceName}    ${TestName}     
    Log      ${DeviceName} , ${TestName}   
    PutCoAPFile    8     ${CURDIR}/../../Files/zLicenseCheck/LicenseVerification/${DeviceName}/${TestName}/ProductLicense.tar.gz
    Sleep     5s
    ${passed}=     Run Keyword And Return Status    Check whether firmware is running
    [Return]     ${passed}
    
Get Device License Files
    Run kalki-license-tool       LicReq.hky_New
    ${sigA} =    OperatingSystem.Get File    ${CURDIR}/../../Files/zLicenseCheck/LicReq.hky_New_sig.hex
    ${deviceFolder} =      compare_device_lichky     ${sigA}
    Should Not be Equal      ${deviceFolder}      0
    Set Global Variable      ${DeviceFolder}     ${deviceFolder}
