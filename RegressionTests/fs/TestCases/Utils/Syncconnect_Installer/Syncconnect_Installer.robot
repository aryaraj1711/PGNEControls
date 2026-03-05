*** Settings ***
Resource          Resource.robot

*** Variables ***

${EXE_Path}       "${CURDIR}/../../../Files/Syncconnect_Installer"
${SVN_REV}        1558
${item}           ubuntu-18.04.1-server-amd64
${SW_MAXIMIZE}    3
${SW_SHOW}        5
${SW_MINIMIZE}    6
${SW_SHOWDEFAULT}    10
${Cloud_URL}      https://cvt.kochi.kalki.io
${Cloud_Username}    support@kalkitech.in
${Cloud_Password}    kalki123
${Device_Serial_number}    CONNM01KA1908000001
${Installer_Type}    Debian
${PROXY_IP}         192.168.0.178
${PROXY_PORT}       3128

*** Test Cases ***

Starting_Syncconnect_Installer_exe
    [Tags]    Single_Execution    Syncconnect_Installer
    AutoItLibrary.Run    ${CURDIR}\\..\\..\\..\\Files\\Syncconnect_Installer\\AppInstaller.exe    ${EMPTY}    ${SW_SHOW}
    Wait For Active Window    App Installer
    ${hWnd}=    WinExists    App Installer
    Should be Equal    ${hWnd}    ${1}
    Run Keyword If    ${hWnd}==${0}    Fatal Error    Window not present

Changing_URL
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Starting_Syncconnect_Installer_exe
    Control Click    \    \    WindowsForms10.Window.8.app.0.2dac507_r9_ad19
    Sleep  5
    Control Click   \       \   WindowsForms10.Window.8.app.0.2dac507_r9_ad18
    Sleep  5
    Control Click   \       \   WindowsForms10.EDIT.app.0.2dac507_r9_ad11       nNumClicks=2
    Sleep  5
    Send    ${Cloud_URL}{TAB 4}{ENTER}
    Wait For Active Window    App Installer    \    10
    ${hWnd}=    WinExists    App Installer
    Should be Equal    ${hWnd}    ${1}
    Run Keyword If    ${hWnd}==${0}    Fatal Error    Invalid URL.

Changing_Proxy_Settings
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Starting_Syncconnect_Installer_exe
    Control Click    \    \    WindowsForms10.Window.8.app.0.2dac507_r9_ad19
    Send    {DOWN}{TAB 4}{SPACE}{TAB 4}{SPACE}${PROXY_IP}{ENTER}${PROXY_PORT}{ENTER 2}{TAB}{ENTER}
    Wait For Active Window    WAN Proxy Settings    \    30
    ${hWnd}=    WinExists   WAN Proxy Settings
    Should be Equal    ${hWnd}    ${1}
    ${msg} =      Win Get Text      WAN Proxy Settings      \
    Log         ${msg}
    Send    {ENTER}{TAB}{ENTER}
    Wait For Active Window    App Installer    \    10
    ${hWnd}=    WinExists    App Installer
    Should be Equal    ${hWnd}    ${1}
    Should Contain    ${msg}     Successfully validated WAN Proxy settings.

***************** Comments *************************
Login_Invalid_Username_Actual_Password
    [Tags]    Single_Execution
    [Setup]    Require test case    Changing_URL
    Wait For Active Window    App Installer    \    10
    Send    {TAB 3}fgcjfdtygjhndtyjuyj{TAB}${Cloud_Password}{TAB}{ENTER}
    Wait For Active Window    Error    \    10
    ${hWnd}=    WinExists    Error
    Should be Equal    ${hWnd}    ${1}
    Send    {ENTER}

Login_Valid_Username_Invalid_Password
    [Tags]    Single_Execution
    [Setup]    Require test case    Login_Invalid_Username_Actual_Password
    Wait For Active Window    App Installer
    Control Click    \    \    WindowsForms10.EDIT.app.0.29531c8_r9_ad12
    Send    ${Cloud_Username}{TAB}$aregwsrthgaergfvsedfcaw{TAB}{ENTER}
    Wait For Active Window    Error    \    10
    ${hWnd}=    WinExists    Error
    Should be Equal    ${hWnd}    ${1}
    Send    {ENTER}

Login_Invalid_Username_Invalid_Password
    [Tags]    Single_Execution
    [Setup]    Require test case    Login_Valid_Username_Invalid_Password
    Wait For Active Window    App Installer
    Control Click    \    \    WindowsForms10.EDIT.app.0.29531c8_r9_ad12
    Send    jdrxthbrstfhgbsrthgbvsrxthfb{TAB}$aregwsrthgaergfvsedfcaw{TAB}{ENTER}
    Wait For Active Window    Error    \    10
    ${hWnd}=    WinExists    Error
    Should be Equal    ${hWnd}    ${1}
    Send    {ENTER}

Login_Valid_Username_Valid_Password
    [Tags]    Single_Execution    Syncconnect_Installer
    Wait For Active Window    App Installer    \    10
    Control Click    \    \    WindowsForms10.EDIT.app.0.29531c8_r9_ad12
    Send    ${Cloud_Username}{TAB}${Cloud_Password}{TAB}{ENTER}
    Wait For Active Window    App Installer Options    \    10
    ${hWnd}=    WinExists    App Installer Options
    Should be Equal    ${hWnd}    ${1}
    Run Keyword If    ${hWnd}==${0}    Fatal Error    Unsuccessful Login
    Send    {ENTER}

Serial_Number_Selection_Window
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Login_Valid_Username_Valid_Password
    Control Click    \    \    WindowsForms10.Window.8.app.0.29531c8_r9_ad121
    Wait For Active Window    Step 1: Select the SyncConnect Evaluation License to install    \    20
    ${hWnd}=    WinExists    Step 1: Select the SyncConnect Evaluation License to install
    Should be Equal    ${hWnd}    ${1}
    Run Keyword If    ${hWnd}==${0}    Fatal Error    Serial number selection window unavailable

Search_For_Device_Serial_Number
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Serial_Number_Selection_Window
    Wait For Active Window    Step 1: Select the SyncConnect Evaluation License to install    \    10
    Send    +{TAB}${Device_Serial_number}
    Sleep    3s
    Control Click    \    \    WindowsForms10.Window.8.app.0.29531c8_r9_ad111
    Send    {DOWN}
    Sleep    2s
    Send    ^c
    ${msg}=    Clip Get
    Should Contain    ${msg}    ${Device_Serial_number}
    [Teardown]    Run Keyword If Test Failed    Fatal Error    Device Not Present

Select_Serial_Number_and_Proceed
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Search_For_Device_Serial_Number
    Wait For Active Window    Step 1: Select the SyncConnect Evaluation License to install    \    10
    Send    {TAB 2}{SPACE}
    Control Click    \    \    WindowsForms10.Window.8.app.0.29531c8_r9_ad115
    Wait For Active Window    Step 2: Enter target device details to install SyncConnect    \    10
    [Teardown]    Run Keyword If Test Failed    Fatal Error    Unable to Proceed

Settings_Configuration
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Select_Serial_Number_and_Proceed
    Wait For Active Window    Step 2: Enter target device details to install SyncConnect    \    10
    Send    +{TAB}{RIGHT}{SPACE}
    Send    ${DEV_IP}{ENTER}22{ENTER}${USERNAME}{ENTER}
    Send    {F4}Password{ENTER 2}${PASSWORD}{ENTER}
    Send    {F4}${Installer_Type}{ENTER}

Advanced_Settings_Configuration
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Settings_Configuration
    Wait For Active Window    Step 2: Enter target device details to install SyncConnect    \    10
    Send    {TAB 5}{RIGHT}{TAB 2}${PASSWORD}{ENTER 2}
    #MouseClick\935    352    1
    #Wait For Active Window    Browse For Folder
    #Send    {TAB 2}Desktop
    #Sleep    1s
    #Send    DEB_Package{ENTER 2}kalki123{ENTER}
    Control Click    \    \    WindowsForms10.Window.8.app.0.29531c8_r9_ad118
    Wait For Active Window    License Agreement    \    10
    [Teardown]    Run Keyword If Test Failed    Fatal Error    Error in settings configuration

License_Agreement
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Advanced_Settings_Configuration
    Wait For Active Window    License Agreement    \    10
    Send    {PGDN 20}
    Sleep    1s
    Control Click    \    \    WindowsForms10.Window.8.app.0.29531c8_r9_ad15
    Wait For Active Window    Step 3: Install SyncConnect    \    10
    [Teardown]    Run Keyword If Test Failed    Fatal Error    License agreement window is not present

Syncconnect_Package_Installation_and_Save_Log
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    License_Agreement
    Wait For Active Window    Step 3: Install SyncConnect    \    10
    Control Click    \    \    WindowsForms10.Window.8.app.0.29531c8_r9_ad122
    : FOR    ${i}    IN RANGE    999999
    \    Sleep    3s
    \    Control Click    \    \    WindowsForms10.Window.8.app.0.29531c8_r9_ad111
    \    Control Click    \    \    WindowsForms10.Window.8.app.0.29531c8_r9_ad121
    \    ${hWnd}=    Win Wait Not Active    Step 3: Install SyncConnect    \    2
    \    Exit For Loop If    ${hWnd} == 1
    Run Keyword And Ignore Error    Wait For Active Window    App Installer Log    \    5
    ${hWnd}=    WinExists    App Installer Log
    Run Keyword If    ${hWnd}==${1}    Run Keywords    Remove File    ${CURDIR}\\..\\..\\..\\Files\\Syncconnect_Installer\\SyncConnectInstaller.txt
    ...    AND    Send    ${CURDIR}\\..\\..\\..\\Files\\Syncconnect_Installer\\SyncConnectInstaller.txt
    ...    AND    Send    {ENTER}
    ...    AND    Wait For Active Window    Step 3: Install SyncConnect    \    10
    ...    AND    Control Click    \    \    WindowsForms10.Window.8.app.0.29531c8_r9_ad127
    ...    AND    Wait For Active Window    App Installer Options
    ...    AND    Control Click    \    \    WindowsForms10.Window.8.app.0.29531c8_r9_ad118
    ...    AND    Send    {ENTER}
    ...    ELSE    Run Keywords    Get Active Window Info
    ...    AND    Send    {ENTER}
    ...    AND    Wait For Active Window    Step 3: Install SyncConnect    \    10
    ...    AND    Remove File    ${CURDIR}\\..\\..\\..\\Files\\Syncconnect_Installer\\SyncConnectInstaller.txt
    ...    AND    Control Click    \    \    WindowsForms10.Window.8.app.0.29531c8_r9_ad121
    ...    AND    Wait For Active Window    App Installer Log    \    5
    ...    AND    Send    ${CURDIR}\\..\\..\\..\\Files\\Syncconnect_Installer\\SyncConnectInstaller.txt
    ...    AND    Send    {ENTER}
    ...    AND    Wait For Active Window    Step 3: Install SyncConnect    \    5
    ...    AND    Control Click    \    \    WindowsForms10.Window.8.app.0.29531c8_r9_ad128
    ...    AND    Wait For Active Window    SyncConnect Installation Wizard    \    5
    ...    AND    Send    {ENTER}
    ...    AND    Fail    Installation Stopped Due to error ${sText}
    [Teardown]    Run Keyword If Test Failed    Fail    Save installation log failed

Reading_Saved_Log
    [Tags]    Single_Execution    Syncconnect_Installer
    ${File}=    OperatingSystem.Get File    ${CURDIR}\\..\\..\\..\\Files\\Syncconnect_Installer\\SyncConnectInstaller.txt
    Set Suite Variable    ${File}

Downloading_Packages
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Reading_Saved_Log
    Should Contain    ${File}    Successfully downloaded packages
    [Teardown]    Run Keyword If Test Failed    Fail    Error in downloading packages

Transferring_Installation_Packages
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Reading_Saved_Log
    Should Contain    ${File}    Successfully transferred packages to the device
    [Teardown]    Run Keyword If Test Failed    Fail    Error in transferring packages to the device

Installation_of_Syncconnect_Packages
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Reading_Saved_Log
    Run Keyword If    '${Installer_Type}'=='Debian'    Should Contain    ${File}    Debian Package Installation was successful
    ...    ELSE    Should Contain    ${File}    Docker Package Installation was successful
    [Teardown]    Run Keyword If Test Failed    Fail    Error in package installation

Hardware_Key_Upload
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Reading_Saved_Log
    Should Contain    ${File}    Successfully Uploaded Hardware License Key
    [Teardown]    Run Keyword If Test Failed    Fail    Error in hardware key upload

Retrieving_Product_License
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Reading_Saved_Log
    Should Contain    ${File}    Successfully retrieved product license
    [Teardown]    Run Keyword If Test Failed    Fail    Error in retrieving product license

Retrieving_Kalki.io_Connectivity_License
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Reading_Saved_Log
    Should Contain    ${File}    Successfully retrieved kalki.io connectivity license
    [Teardown]    Run Keyword If Test Failed    Fail    Error in retrieving kalki.io connectivity license

Installing_Product_License_to_Device
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Reading_Saved_Log
    Should Contain    ${File}    Successfully installed product license
    [Teardown]    Run Keyword If Test Failed    Fail    Error in installing product license

Installing_Kalki.io_Connectivity_License_to_Device
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Reading_Saved_Log
    Should Contain    ${File}    Successfully installed kalki.io connectivity license
    [Teardown]    Run Keyword If Test Failed    Fail    Error in installing kalki.io connectivity license

Verifying_Installation
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Reading_Saved_Log
    Should Contain    ${File}    SyncConnect is up and running
    [Teardown]    Run Keyword If Test Failed    Fail    Error in verifying installation

Kalki.io_Connectivity_Check
    [Tags]    Single_Execution    Syncconnect_Installer
    [Setup]    Require test case    Reading_Saved_Log
    Should Contain    ${File}    Kalki.io connectivity is established
    [Teardown]    Run Keyword If Test Failed    Fail    Error in kalki.io connectivity
