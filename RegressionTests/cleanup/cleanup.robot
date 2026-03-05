*** Settings ***
Library			  SSHLibrary
Suite Teardown    Run Keywords    Close all connections


*** Variables ***
${sudo_cmd}             True
${dev_pwd}              vagrant

*** Test Cases ***
CLEANUP
    [Documentation]    [SIMULATOR SYSTEM CLEANUP]
    [Tags]   CLEANUP
    Open Connection		${EXT_DEV_IP}		    port=${EXT_DEV_PORT} 
	Login				${EXT_DEV_USERNAME}		${EXT_DEV_PASSWORD}
    ${rc}=    Execute Command  rm -rf /tmp/_M*   sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}    return_rc=True    return_stdout=False
    Should be Equal    ${rc}    ${0}
    Log    Cleanup Finished