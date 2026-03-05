*** Settings ***
Library           SSHLibrary
Library           OperatingSystem
Library           Collections
Library           ../../../../Libs/VMProvisioning/Pingstatus.py
Library           AutoItLibrary
Library           ../../../../Libs/Test_Case_Dependency/DependencyLibrary.py
Library           String

*** Variables ***
${DEV_IP}         192.168.100.32
${USERNAME}       kalki
${PASSWORD}       kalki

*** Keywords ***
Vm Command
    [Arguments]    ${ScriptName}
    Launchvm    ${ScriptName}

check_status_online
    [Arguments]    ${DEV_IP}
    ${Var}=    check_ping_status_online    ${DEV_IP}
    [Return]    ${Var}

check_status_offline
    [Arguments]    ${DEV_IP}
    ${Var}=    check_ping_status_offline    ${DEV_IP}
    [Return]    ${Var}

Log in to remote device
    [Arguments]    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    Sleep    3s
    Open Connection    ${DEV_IP}
    Login    ${USERNAME}    ${PASSWORD}

Uninstall SYNCConnect
    ${message}=    Execute Command    ACCEPTALL=1 dpkg -r syncconnect    sudo=True    sudo_password=${PASSWORD}
    Log    Output is ${message}
    ${message1} =    Execute Command    dpkg --purge syncconnect    sudo=True    sudo_password=${PASSWORD}
    Log    Output is ${message1}

Transfer file to remote device
    ${message2} =    Put File    ${PACKAGE_PATH}\\DEB_Package\\SyncConnect_Offline.deb    destination=/home/user
    Log    Output is ${message2}

Installing SYNCConnect
    Execute Command    rm /var/lib/dpkg/lock    sudo=True    sudo_password=${PASSWORD}
    Execute Command    dpkg --configure -a    sudo=True    sudo_password=${PASSWORD}
    ${message3}=    Execute Command    ACCEPTALL=1 dpkg -i --post-invoke=/usr/bin/SYNCInstaller/Verification.sh SyncConnect_Offline.deb    sudo=True    sudo_password=${PASSWORD}
    Log    Output is ${message3}

Get hardware key
    [Arguments]    ${Destination_path}
    ${message2} =    SSHLibrary.Get File    /home/user/LicReq.hky    ${Destination_path}
    Log    Output is ${message2}

Device license install
    [Arguments]    ${Device_license}    ${DEV_IP}
    AutoItLibrary.Run    C:\\Program Files (x86)\\KalkiTech\\EasyConnect\\EasyConnect.exe    ${EMPTY}    ${SW_SHOW}
    Wait For Active Window    EasyConnect
    Send    ${EC_Username}{TAB}${EC_Password}{ENTER}
    Wait For Active Window    EasyConnect
    Sleep    2s
    Send    {ALT}+F
    Send    o
    Wait For Active Window    Open File
    #Log many    Output is    ${EC_config}
    Send    ${EC_config}
    Send    {ENTER}
    Wait For Active Window    EasyConnect - EC_config
    Send    {DOWN}{TAB 2}{RIGHT}
    Send    +{TAB 2}{SPACE}
    Wait For Active Window    Password Required for Admin
    Send    ${EC_Password}{TAB 3}{SPACE}{TAB 2}{ENTER}
    Wait For Active Window    fclsImportLicense
    Send    {TAB}{SPACE}
    Wait For Active Window    Open File
    Send    ${Device_license}{ENTER}
    Sleep    .300
    Send    +{TAB 2}{DOWN}{ENTER}
    Sleep    .300
    Send    {TAB 3}sa{ENTER}
    Wait For Active Window    License Information
    Control Click    \    \    WindowsForms10.BUTTON.app.0.2780b98_r9_ad11
    Wait For Active Window    Warning
    Send    {ENTER}
    Wait For Active Window    Install License
    Send    ${DEV_IP}{ENTER}
    Wait For Active Window    Installation Successful
    Send    {ENTER}

Device trust store install
    [Arguments]    ${Device_license}    ${DEV_IP}
    Wait For Active Window    EasyConnect - EC_config
    Control Click    \    \    WindowsForms10.SysTreeView32.app.0.2780b98_r9_ad11
    Send    {RIGHT 1}{DOWN 2}{RIGHT 1}{DOWN 2}
    Send    {TAB 4}${DEV_IP}{TAB 3}{SPACE}
    Wait For Active Window    Open File
    Send    ${Truststore}
    Send    {ENTER}
    Wait For Active Window    Install Trust Store
    Send    {ENTER}
    Wait For Active Window    fclsImportLicense
    Send    {TAB}{SPACE}
    Wait For Active Window    Open File
    Send    ${Device_license}{ENTER}
    Sleep    .300
    Send    +{TAB 2}{DOWN}{ENTER}
    Sleep    .300
    Send    {TAB 3}sa{ENTER}
    Wait For Active Window    License Information
    Control Click    \    \    WindowsForms10.BUTTON.app.0.2780b98_r9_ad11
    Wait For Active Window    Warning
    Send    {ENTER}
    Wait For Active Window    Installation Successful
    Send    {ENTER}

Device cloud connectivity install
    [Arguments]    ${Device_license}    ${DEV_IP}
    Wait For Active Window    EasyConnect - EC_config
    Control Click    \    \    WindowsForms10.SysTreeView32.app.0.2780b98_r9_ad11
    Send    {LEFT 3}{TAB 2}{RIGHT}+{TAB}{SPACE}
    Wait For Active Window    fclsImportLicense
    Send    {TAB}{SPACE}
    Wait For Active Window    Open File
    Send    ${Device_license}{ENTER}
    Sleep    .300
    Send    +{TAB 2}{DOWN}{ENTER}
    Sleep    .300
    Send    {TAB 3}sa{ENTER}
    Wait For Active Window    License Information
    Control Click    \    \    WindowsForms10.BUTTON.app.0.2780b98_r9_ad11
    Wait For Active Window    Install License
    Send    ${DEV_IP}{ENTER}
    Wait For Active Window    Installation Successful
    Send    {ENTER}

Device configuration download
    Wait For Active Window    EasyConnect - EC_config
    Send    {ALT}+S{ENTER}
    Wait For Active Window    Download (Send) To Device
    Send    {TAB 2}${DEV_IP}{ENTER}
    Wait For Active Window    Apply Configuration
    Send    {ENTER}
    Wait For Active Window    Information
    Send    {ENTER}
    WinClose    EasyConnect - EC_config
    Send    {ENTER}

stop start dccp
    Sleep    3s
    Execute Command    systemctl stop dccp    sudo=True    sudo_password=${PASSWORD}
    Sleep    3s
    Execute Command    systemctl start dccp    sudo=True    sudo_password=${PASSWORD}

Trasfer and install package file
    ${message3} =    Put File    ${PACKAGE_PATH}\\SyncConnectDependencyLibs.deb    destination=/home/user
    Log    Output is ${message3}
    ${message4} =    Put File    ${PACKAGE_PATH}\\dependentfiles.sh    destination=/home/user
    Log    Output is ${message4}
    Execute Command    chmod +x dependentfiles.sh    sudo=True    sudo_password=${PASSWORD}
    Execute Command    sudo apt install dos2unix    sudo=True    sudo_password=${PASSWORD}
    Execute Command    dos2unix dependentfiles.sh
    Execute Command    ./dependentfiles.sh    sudo=True    sudo_password=${PASSWORD}

Reboot system
    Open Connection    ${DEV_IP}
    Login    ${USERNAME}    ${PASSWORD}
    ${message4} =    Execute Command    reboot    sudo=True    sudo_password=${PASSWORD}
    Close All Connections

Launch AutoIt ${ScriptName} Script
    ${returnval} =    StartAutoITScript    ${ScriptName}
    [Return]    ${returnval}

Get Active Window Info
    ${sText}=    WinGetText    [ACTIVE]
    Set Suite Variable    ${sText}
    Send    {ENTER}
    [Return]    ${sText}
