*** Settings ***
Resource          Resource.robot
Library           ../../Libs/DCCP_Connectivity/zip2tar.py
Library             SSHLibrary    1 minute


*** Variables ***
${INSTALL_REQUIRED}                 False
${INSTALL_REQUIRED_STANDBY}         ${INSTALL_REQUIRED}
${INSTALL_OTHER_APPS}               True
${SANITIZER}                        False
${VALGRIND}                         False
${PORT}                             5683
${DEV_IP}                           192.168.100.27
${DEV_PORT}							22
${USERNAME}                         user
${PASSWORD}                         kalki
${STANDBY_IP}                       192.168.100.117
${STANDBY_USER_NAME}                user
${STANDBY_PASSWORD}                 kalki
${ALT_IP}                           192.168.51.99
${InputFilesDir}                    ${CURDIR}/../InputFiles
${MOSQUITTO_ALREADY_SETUP}          False
${MOSQUITTO_ALREADY_SETUP_STANDBY}  False
${PLATFORM}                         generic


*** Keywords ***
Install and License Syncconnect
    ${passed}=    Run Keyword If    ${INSTALL_REQUIRED}    Run Keyword and Return Status    Check and Install Syncconnect
    ...    ELSE    Set Variable    True
    Run Keyword if     ${passed}    Set Global variable    ${INSTALL_REQUIRED}    False
    ...    ELSE    Fatal Error   Could not install SyncConnect.

Install and License SyncConnect on standby
    Switch to standby
    ${passed}=    Run Keyword If        ${INSTALL_REQUIRED_STANDBY}     Run Keyword and Return Status    Check and Install Syncconnect
    ...    ELSE    Set Variable    True

    Run Keyword If    ${passed}    Set Global Variable    ${INSTALL_REQUIRED_STANDBY}    False
    ...    ELSE    Fail     Could not install SyncConnect on Standby device

    [Teardown]    Switch to main

Uninstall SyncConnect on standby
    Switch to standby
    Uninstall Syncconnect
    [Teardown]    Switch to main

Switch to standby
    Set Global Variable     ${device_ip}     ${STANDBY_IP}
    Set Global Variable     ${dev_user}      ${STANDBYUSERNAME}
    Set Global Variable     ${dev_pwd}       ${STANDBYPASSWORD}
    Set Global Variable     ${alias}         standby
    Log to Console          Switching to standby

Switch to main
    Set Global Variable     ${device_ip}     ${DEV_IP}
    Set Global Variable     ${dev_user}      ${USERNAME}
    Set Global Variable     ${dev_pwd}       ${PASSWORD}
    Set Global Variable     ${alias}         main
    Log to Console          Switching to main

Check and Install Syncconnect
    ${isinstalled}=    Is Syncconnect Installed
    Run Keyword If    ${isinstalled}    Uninstall SyncConnect
    Install Syncconnect
    Run keyword if    "${PKG_TYPE}"!="LEGACY"    Check Scripts
    InstallLicense

Check Scripts
    Open Connection And Log In    ${device_ip}    ${dev_user}    ${dev_pwd}
    Execute command via SSH    test -f /etc/SYNCConnect/SyncConnectInstallation.log
    ${msg} =    Execute command via SSH    echo $?
    Should be Equal    ${msg}    0
    Execute command via SSH    test -f /etc/SYNCConnect/SyncConnectVerification.log
    ${msg} =    Execute command via SSH    echo $?
    Should be Equal    ${msg}    0
    Execute command via SSH    test -f /usr/sbin/GpcControl.sh
    ${msg} =    Execute command via SSH    echo $?
    Should be Equal    ${msg}    0
    Check whether process port listening    dccp    1081


InstallLicense
    DCCP Connect    ${device_ip}    ${PORT}
    # Downloaded from kalkiIo with password 'kalki123'
    ${license_present}=    Run Keyword And Return Status    OS.File Should Exist    ${InputFilesDir}/licenses/license_${device_ip}.klb
    ${licfile}=    Set variable if    ${license_present}    ${InputFilesDir}/licenses/license_${device_ip}.klb
    ...    ${InputFilesDir}/licenses/${PLATFORM}/license.klb
    #${licfile}=    Set variable        ${InputFilesDir}/licenses/license.klb
    convertzip2tar    ${licfile}    ${InputFilesDir}/licenses/DeviceLicense.tar.gz
    Sleep    1s
    &{msg}=    PutCoAPFile    8    ${InputFilesDir}/licenses/DeviceLicense.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}[RC]    ${0}
    Check whether device restarted
    #Device Reboot    ${device_ip}    ${dev_user}    ${dev_pwd}

Install KLB License
    [Arguments]     ${licfile}
    DCCP Connect    ${device_ip}    ${PORT}
    # Downloaded from kalkiIo with password 'kalki123'
    OS.File Should Exist    ${licfile}
    convertzip2tar    ${licfile}    ${licfile}.tar.gz
    Sleep    1s
    &{msg}=    PutCoAPFile    8     ${licfile}.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}[RC]    ${0}
    Check whether device restarted

InstallCloudConnectivityLicense
    [Arguments]     ${licfile}
    DCCP Connect    ${device_ip}    ${PORT}
    # Downloaded from kalkiIo with password 'kalki123'
    OS.File Should Exist    ${licfile}
    convertzip2tar    ${licfile}    ${InputFilesDir}/licenses/DeviceLicense.tar.gz
    Sleep    1s
    &{msg}=    PutCoAPFile    9    ${InputFilesDir}/licenses/DeviceLicense.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}[RC]    ${0}
    Check whether device restarted

Check whether firmware is running
    [Arguments]    ${dev_ip}=${device_ip}    ${dev_username}=${dev_user}    ${dev_password}=${dev_pwd}        ${alias_name}=${alias}
    Open Connection And Log In    ${dev_ip}    ${dev_username}    ${dev_password}    ${alias_name}
    Log    Checking whether firmware running on ${dev_ip}
    Log to Console    ${\n}Checking whether firmware is running...
    ${pid}=    Get system process pid    ./dccp    0
    Run Keyword If    '${pid}' == '${EMPTY}'    Start Syncconnect
    Check whether process port listening    dccp    port=1081
    Log to Console    ${\n}DCCP running.
    ${status}=    Run Keyword And Ignore Error    Check whether process is running   ./sgl.hex
    Run Keyword If    "${status}[0]"=="FAIL"    GpcControl    start
    ...    ELSE    Check for multiple instances of gpc
