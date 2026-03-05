*** Settings ***
Resource          ../../GlobalResources/Resource.robot
Library           OperatingSystem
Suite Setup       Run Keywords    Install and License Syncconnect
...    AND    Check whether Firmware is running
Test Setup        Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
Test Teardown     check for memory leak
Suite Teardown    Close All Connections

Test Timeout        300 seconds

*** Variables ***
${DEV_IP}         192.168.100.17
${PORT}           5683
${USERNAME}       user
${PASSWORD}       kalki

*** Test Cases ***
kalki-license-tool generates .hky
    [Documentation]    = AT-DCCP-Dccp_KalkiLicenseTool-1 =
    [Tags]    settings_all    settings_dccp_licensecheck
    Run kalki-license-tool    LicReq1.hky

kalki-license-tool ignores virtual interfaces
    [Documentation]    = AT-DCCP-Dccp_KalkiLicenseTool-2 =
    [Tags]    settings_all    settings_dccp_licensecheck
    #remove virtual interface
    Execute command    ip link del veth0    True    ${PASSWORD}
    Run kalki-license-tool    LicReq2.hky
    #Create virtual interfaces
    Execute command    ip link add veth0 type veth peer name veth1    True    ${PASSWORD}
    Run kalki-license-tool    LicReq3.hky
    ${sigA} =    OperatingSystem.Get File    ${CURDIR}/../../Files/LicReq2.hky_sig.hex
    ${sigB} =    OperatingSystem.Get File    ${CURDIR}/../../Files/LicReq3.hky_sig.hex
    Should Be Equal As Strings    ${sigA}    ${sigB}
    #remove virtual interface
    Execute command    ip link del veth0    True    ${PASSWORD}

kalki-license-tool ignores alias interfaces
    [Documentation]    = AT-DCCP-Dccp_KalkiLicenseTool-3 =
    [Tags]    settings_all    settings_dccp_licensecheck
    #Get main ethernet interface name
    ${MAIN_INFC} =    Execute command    ip route get 8.8.8.8 | sed -nr 's/.*dev ([^\\ ]+).*/\\1/p'
    #Tear down alias interface if any
    Execute command    ifconfig ${MAIN_INFC}:0 down    True    ${PASSWORD}
    Run kalki-license-tool    LicReq_A1.hky
    #Set up alias interface
    Execute command    ifconfig ${MAIN_INFC}:0 192.168.1.6 up    True    ${PASSWORD}
    Run kalki-license-tool    LicReq_A2.hky
    ${sigA} =    OperatingSystem.Get File    ${CURDIR}/../../Files/LicReq_A1.hky_sig.hex
    ${sigB} =    OperatingSystem.Get File    ${CURDIR}/../../Files/LicReq_A2.hky_sig.hex
    Should Be Equal As Strings    ${sigA}    ${sigB}
    #remove alias interface
    Execute command    ifconfig ${MAIN_INFC}:0 down    True    ${PASSWORD}

SYNCConnectDocker HKY
    [Documentation]    = AT-DCCP-Dccp_KalkiLicenseTool-4 =
    [Tags]    settings_all    settings_dccp_licensecheck    not_ready
    Run kalki-license-tool in docker    LicReq.hky

Check KalkiData hash matches in header file
    [Documentation]    = AT-DCCP-Dccp_KalkiLicenseTool-5 =
    [Tags]    settings_all    settings_dccp_licensecheck    not_ready
    ${stdout}    ${rc}=    Execute Command   sh -c 'docker exec syncconnectdocker_syncconnect_1 sha256sum /usr/sbin/KalkiData'    sudo=${sudo_cmd}    sudo_password=${PASSWORD}    return_stdout=True    return_rc=True
    Should Contain    ${stdout}    e249459fb91b8eb375ff4bbde3bd5e48c3c4c7d4688458b2de471c870469d10f

*** Keywords ***
Run kalki-license-tool
    [Arguments]    ${arg1}
    ${output}=    Execute Command    rm -f /home/${USERNAME}/LicReq.hky
    ${output}=    Execute Command    kalki-license-tool --all    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    SSHLibrary.File Should Exist    /home/${USERNAME}/LicReq.hky
    ${output}=    Execute Command    tar -xf /home/${USERNAME}/LicReq.hky
    SSHLibrary.Get File    /home/${USERNAME}/LicReq.hky    ${CURDIR}/../../Files/${arg1}
    SSHLibrary.Get File    /home/${USERNAME}/sig.hex    ${CURDIR}/../../Files/${arg1}_sig.hex
    SSHLibrary.Get File    /home/${USERNAME}/sig.props    ${CURDIR}/../../Files/${arg1}_sig.props
    SSHLibrary.Get File    /home/${USERNAME}/Manifest.xml    ${CURDIR}/../../Files/${arg1}_Manifest.xml

Run kalki-license-tool in docker
    [Arguments]    ${arg1}
    ${output}=    Execute Command    rm -f /home/${USERNAME}/SyncConnectDocker/LicReq.hky
    ${output}=    Execute Command    docker exec syncconnectdocker_syncconnect_1 kalki-license-tool --all    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    ${output}=    Execute Command    docker cp syncconnectdocker_syncconnect_1:/root/LicReq.hky /home/${USERNAME}/SyncConnectDocker/    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    SSHLibrary.File Should Exist    /home/${USERNAME}/SyncConnectDocker/LicReq.hky
    SSHLibrary.Get File    /home/${USERNAME}/SyncConnectDocker/LicReq.hky    ${CURDIR}/../LicFiles/${arg1}
