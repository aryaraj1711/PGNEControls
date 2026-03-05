*** Settings ***
Resource            Resource.robot
Suite Setup         Check whether Firmware is running
Test Setup          Sleep    10s
Test Teardown       Close All Connections
Suite Teardown      Close All Connections

Test Timeout        300 seconds

*** Variables ***
${DEV_IP}         192.168.43.30
${PORT}           5683
${USERNAME}       kalki
${PASSWORD}       kalki
${CONFIG_PORT}    8080

*** Test Cases ***
RestAPI-Mqtt-PutConfigurationFile
    [Documentation]    = RestAPI-Mqtt-PutConfigurationFile
    [Tags]    settings_dccp_restapiservices    not_ready
    ${ret}=     putConfigurationFile    ${DEV_IP}   ${CONFIG_PORT}  ${CURDIR}/../../Files/RestAPIConfigs/mqttDnp3.xml
    Should Be Equal    ${ret}    ${200}

RestAPI-Mqtt-GetConfigurationFile
    [Documentation]    = RestAPI-Mqtt-GetConfigurationFile
    [Tags]    settings_dccp_restapiservices    not_ready
    ${ret}=     putConfigurationFile    ${DEV_IP}   ${CONFIG_PORT}  ${CURDIR}/../../Files/RestAPIConfigs/mqttDnp3.xml
    Should Be Equal    ${ret}    ${200}
    Sleep    10s
    ${ret}=     getConfigurationFile    ${DEV_IP}   ${CONFIG_PORT}
    Should Be Equal    ${ret}    ${200}

RestAPI-Mqtt-PostRequest
    [Documentation]    = RestAPI-Mqtt-PostRequest
    [Tags]    settings_dccp_restapiservices    not_ready
    ${ret}=     putConfigurationFile    ${DEV_IP}   ${CONFIG_PORT}  ${CURDIR}/../../Files/RestAPIConfigs/mqttDnp3.xml
    Should Be Equal    ${ret}    ${200}
    Sleep    10s
    ${ret}=     restApiApplyConfiguration    ${DEV_IP}   ${CONFIG_PORT}
    Should Be Equal    ${ret}    ${200}

RestAPI-Mqtt-PutBundle
    [Documentation]    = RestAPI-Mqtt-PutBundle
    [Tags]    settings_dccp_restapiservices    not_ready
    ${ret}=     putConfigurationBundle    ${DEV_IP}   ${CONFIG_PORT}  ${CURDIR}/../../Files/RestAPIConfigs/bundle.tar.gz
    Should Be Equal    ${ret}    ${200}

RestAPI-Mqtt-GetConfigurationBundle
    [Documentation]    = RestAPI-Mqtt-GetConfigurationBundle
    [Tags]    settings_dccp_restapiservices    not_ready
    ${ret}=     putConfigurationBundle    ${DEV_IP}   ${CONFIG_PORT}  ${CURDIR}/../../Files/RestAPIConfigs/bundle.tar.gz
    Should Be Equal    ${ret}    ${200}
    Sleep    10s
    ${ret}=     getConfigurationBundle    ${DEV_IP}   ${CONFIG_PORT}
    Should Be Equal    ${ret}    ${200}

RestAPI-Mqtt-PostRequestBundle
    [Documentation]    = RestAPI-Mqtt-PostRequestBundle
    [Tags]    settings_dccp_restapiservices    not_ready
    ${ret}=      putConfigurationBundle    ${DEV_IP}   ${CONFIG_PORT}  ${CURDIR}/../../Files/RestAPIConfigs/bundle.tar.gz
    Should Be Equal    ${ret}    ${200}
    Sleep    10s
    ${ret}=     restApiApplyConfiguration    ${DEV_IP}   ${CONFIG_PORT}
    Should Be Equal    ${ret}    ${200}
