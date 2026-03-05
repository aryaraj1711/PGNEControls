*** Settings ***
Resource          Resource_Local.robot
Library           ../../../../Libs/Easyconnect/DependencyLibrary.py

*** Variables ***
${DEV_IP}         192.168.100.52
${USERNAME}       user
${PASSWORD}       kalki

*** Test Cases ***
CHECK FOR SETTINGS FILE REQUIRED FOR TESTCASE
    [Documentation]    Checks wether Settings.xml file was there
    [Tags]    package_debian    package_docker
    ${value}=    Launch AutoIt CHECK_TESTCASE_SETTINGS_FILE.au3 Script
    Should Be Equal    ${value}    Pass

CHECK WETHER EC IS THERE IN PC
    [Tags]    package_debian    package_docker
    [Setup]    Require test case    CHECK FOR SETTINGS FILE REQUIRED FOR TESTCASE
    ${value} =    Launch AutoIt CHECK_EC_IN_PC.au3 Script
    Should Be Equal    ${value}    Pass

LOGIN TO EC
    [Tags]    package_debian    package_docker
    [Setup]    Require test case    CHECK WETHER EC IS THERE IN PC
    ${value} =    Launch AutoIt EC_LOGIN.au3 Script
    Should Be Equal    ${value}    Pass

CHECK FOR SYNCCONNECT MODEL
    [Tags]    package_debian    package_docker
    [Setup]    Require test case    LOGIN TO EC
    ${value} =    Launch AutoIt SYNCCONNECT_CHECK_MODEL_AVAILABLE.au3 Script
    Should Be Equal    ${value}    Pass

CHECK FOR HARDWARE DETAILS WINDOW
    [Tags]    package_debian    package_docker
    [Setup]    Require test case    CHECK FOR SYNCCONNECT MODEL
    ${value} =    Launch AutoIt SYNCCONNECT_PORTCONFIGURE_WINDOW.au3 Script
    Should Be Equal    ${value}    Pass

ADD SYNCCONNECT
    [Tags]    package_debian    package_docker
    [Setup]    Require test case    CHECK FOR HARDWARE DETAILS WINDOW
    ${value} =    Launch AutoIt SYNCCONNECT_ADD_DEVICE.au3 Script
    Should Be Equal    ${value}    Pass

OPEN CONFIGURATION FILE
    [Tags]    package_debian    package_docker
    [Setup]    Require test case    LOGIN TO EC
    ${value} =    Launch AutoIt OPEN_ECC_FILE.au3 Script
    Should Be Equal    ${value}    Pass

DOWNLOAD DEBIAN
    [Tags]    package_debian
    [Setup]    Require test case    OPEN CONFIGURATION FILE
    ${value} =    Launch AutoIt DOWNLOAD.au3 Script
    Should Be Equal    ${value}    Pass
    stop start dccp    ${DEV_IP}    ${USERNAME}    ${PASSWORD}

DOWNLOAD DOCKER
    [Tags]    package_docker
    [Setup]    Require test case    OPEN CONFIGURATION FILE
    ${value} =    Launch AutoIt DOWNLOAD.au3 Script
    Should Be Equal    ${value}    Pass
