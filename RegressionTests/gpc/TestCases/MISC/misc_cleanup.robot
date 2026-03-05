*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../IEEE2030.5/Resource.robot
Library                 MQTTLibrary
Library                 Collections

Suite Setup       Run Keyword     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}

Suite Teardown    Run Keyword     Close all connections

*** Variables ***
# ${config_blank1}                               

*** Keywords ***

Reomve TempFiles In simulator
    Open Connection     ${EXT_DEV_IP}    port=${EXT_DEV_PORT}
    Login    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}
    Execute Command     rm -rf /tmp/_M*    sudo=True    sudo_password=${EXT_DEV_PASSWORD}
    Close Connection

*** Test Cases ***
Setup Suite For Next Platform
    [Tags]    protocol_misc     
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    Apply configuration
    Reomve TempFiles In simulator