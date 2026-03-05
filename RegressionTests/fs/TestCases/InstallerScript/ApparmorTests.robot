*** Settings ***
Resource          ${CURDIR}/../../GlobalResources/Resource.robot
Library           Collections
Suite Setup       Test Preconditions
Suite Teardown    Close Connection

*** Variables ***
${ROOT_DIR}       ${CURDIR}/../../../

*** Keywords ***

Test Preconditions
    # SyncConnect should be installed and Licensed
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    device_port=${DEV_PORT}

Convert To Json Object
    [Arguments]    ${stdout}
    ${json}=    evaluate    json.loads('''${stdout}''')    json
    [Return]   ${json}

Check profile enforced
    [Arguments]    ${check_for_profile}
    ${stdout}=  Execute Command     aa-status    sudo=True    sudo_password=${PASSWORD}
    Log Many    ${stdout}
    Should Contain    ${stdout}    ${check_for_profile}

*** Test Cases ***

Check Apparmor profiles enforced on GPC
    [Documentation]
    [Tags]    package_adlink
    Check profile enforced    sgl.hex

Check Apparmor profiles enforced on DCCP
    [Documentation]
    [Tags]    package_adlink
    Check profile enforced    dccp

Check Apparmor profiles enforced on SSHD
    [Documentation]
    [Tags]    package_adlink
    Check profile enforced    sshd

Check Apparmor profiles enforced on startTPAPP.sh
    [Documentation]
    [Tags]    package_adlink
    Check profile enforced    startTPAPP.sh
