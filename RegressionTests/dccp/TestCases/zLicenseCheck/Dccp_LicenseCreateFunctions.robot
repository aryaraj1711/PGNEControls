** Settings ***
Resource          ../../GlobalResources/Resource.robot
Library           OperatingSystem
Suite Setup       Run Keywords    Install and License Syncconnect
...    AND    Check whether Firmware is running
...    AND    Open Connection And Log In     ${DEV_IP}     ${PORT}     ${PASSWORD}
Suite Teardown      Run Keywords     Close All Connections
...     AND     Remove Files     LicReqC1.hky    LicReqC1.hky_sig.hex    LicReqC1.hky_sig.props     LicReqC1.hky_Manifest.xml

Test Timeout        300 seconds

*** Variables ***
${DEV_IP}         192.168.100.17
${PORT}           5683
${USERNAME}       user
${PASSWORD}       kalki
${LicFileLocation}       /home/${USERNAME}

*** Test Cases ***


Verify Number of Ethernet Interfaces in LicHky
    [Documentation]      AT-DCCP-Dccp_LicenseCreateFunctions-1 =
    [Tags]    settings_all    settings_dccp_licensecheck    not_ready
    ${interface}=     Execute command     ls -l /sys/class/net/ | grep -v virtual | grep -v wlan | grep -v total | wc -l
    ${interfacecount}=      Convert To Integer     ${interface}    
    ${props} =    Get Properties from LicHky File
    ${oids}=      Fetch From Right      ${props}[0]      =
    @{oidsList} =        Split String     ${oids}      ,
    ${Count}=    Set Variable    0
    FOR     ${oid}       IN      @{oidsList}
         ${value}=       Convert To Integer      ${oid}
         Continue for loop If      ${value} > 10
         ${Count}=    Evaluate     ${Count} + 1
    END
    Should be Equal     ${Count}     ${interfacecount}    
    Log      @{props}[2]      
   

Check Virtualisation detected correctly
    [Documentation]      AT-DCCP-Dccp_LicenseCreateFunctions-3 =
    [Tags]    settings_all    settings_dccp_licensecheck    not_ready
    ${props} =    Get Properties from LicHky File
    ${virtualString}=      Fetch From Right      ${props}[1]      =
    ${VirtualSystem}=      Execute Command      cat /proc/cpuinfo | grep -o 'hypervisor' | wc -l
    Should be Equal        ${virtualString}       ${VirtualSystem} 
 
Check Number of Cores detected correctly
    [Documentation]      AT-DCCP-Dccp_LicenseCreateFunctions-4 =
    [Tags]    settings_all    settings_dccp_licensecheck    not_ready
    ${props} =    Get Properties from LicHky File
    ${noOfCoresString}=      Fetch From Right      ${props}[2]      = 
    ${noOfCoresSystem}=      Execute Command      cat /proc/cpuinfo |grep "cpu cores" |awk '{print $4}'
    Should be Equal       ${noOfCoresSystem}      ${noOfCoresString} 


*** Keywords ***
Run kalki-license-tool
    [Arguments]    ${arg1}
    ${output}=    Execute Command    rm -f ${LicFileLocation}/LicReq.hky
    ${output}=    Execute Command    kalki-license-tool --all    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    SSHLibrary.File Should Exist    ${LicFileLocation}/LicReq.hky
    ${output}=    Execute Command    tar -xf ${LicFileLocation}/LicReq.hky
    SSHLibrary.Get File    ${LicFileLocation}/LicReq.hky    ${CURDIR}/../../Files/${arg1}
    SSHLibrary.Get File    ${LicFileLocation}/sig.hex    ${CURDIR}/../../Files/${arg1}_sig.hex
    SSHLibrary.Get File    ${LicFileLocation}/sig.props    ${CURDIR}/../../Files/${arg1}_sig.props
    SSHLibrary.Get File    ${LicFileLocation}/Manifest.xml    ${CURDIR}/../../Files/${arg1}_Manifest.xml

Run kalki-license-tool in docker
    [Arguments]    ${arg1}
    ${output}=    Execute Command    rm -f /home/${USERNAME}/SyncConnectDocker/LicReq.hky
    ${output}=    Execute Command    docker exec syncconnectdocker_syncconnect_1 kalki-license-tool --all    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    ${output}=    Execute Command    docker cp syncconnectdocker_syncconnect_1:/root/LicReq.hky /home/${USERNAME}/SyncConnectDocker/    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    SSHLibrary.File Should Exist    /home/${USERNAME}/SyncConnectDocker/LicReq.hky
    SSHLibrary.Get File    /home/${USERNAME}/SyncConnectDocker/LicReq.hky    ${CURDIR}/../LicFiles/${arg1}


Get Properties from LicHky File
    Run kalki-license-tool    LicReqC1.hky
    ${propC1} =    OperatingSystem.Get File    ${CURDIR}/../../Files/LicReqC1.hky_sig.props
    @{propsC1} =        Split String     ${propC1}
    [Return]     @{propsC1}

