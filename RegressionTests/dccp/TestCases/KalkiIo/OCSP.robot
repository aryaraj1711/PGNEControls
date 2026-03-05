#
# OCSP Settings
#

*** Settings ***
Resource            Resource.robot
Suite Setup         Run Keywords    Install and License Syncconnect
...                 AND    Check whether Firmware is running
...    AND          Setup OCSP Tests
Suite Teardown      Delete All Sessions

Test Timeout        300 seconds

*** Keywords ***

*** Test Cases ***
Check Initial OCSP Request
    [Documentation]    = AT-DCCP-OCSP-1 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready
    [Setup]               Run Keywords    Stop Syncconnect
    ...    AND          Restart OCSP Simulator
    ...    AND          Start SyncConnect
    ...    AND          Sleep    30s
    ${ocspResponse}=    Retrieve OCSP Message
    Set Suite Variable      ${ocspResponse}
    [Teardown]       Delete All Sessions

Check User Agent
    [Documentation]    = AT-DCCP-OCSP-2 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready
    Should be equal     ${ocspResponse.headers}[User-Agent]       OpenSSL/1.0.0

Check Host
    [Documentation]    = AT-DCCP-OCSP-3 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready
    Should be equal     ${ocspResponse.headers}[Host]       cvt.kochi.kalki.io

Check Accept
    [Documentation]    = AT-DCCP-OCSP-4 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready
    Should be equal     ${ocspResponse.headers}[Accept]       application/ocsp-response

Check Content-Type
    [Documentation]    = AT-DCCP-OCSP-5 =
    [Tags]    settings_all    settings_dccp_kalkiio    not_ready
    Should be equal     ${ocspResponse.headers}[Content-Type]       application/ocsp-request