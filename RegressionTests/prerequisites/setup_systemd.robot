*** Settings ***
Library			  SSHLibrary
Resource          ../fs/GlobalResources/Resource.robot
Resource          ../fs/GlobalResources/SYSTEMCMDS/${SYS_CMD_TYPE}/Resource.robot

Suite Setup    Run Keyword    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}

Suite Teardown    Run Keywords    Close all connections


*** Variables ***
${dccpServiceName}              dccp.service
${dccpServiceFile}              /etc/systemd/system/dccp.service

***Keywords***
Check If Systemd Is Supported
    ${systemdSupport}    Set Variable    False
    ${stdout}    ${rc}=    Execute Command   pidof systemd    sudo=${sudo_cmd}    sudo_password=${PASSWORD}    return_rc=True
    Return From Keyword If    ${rc}!=0    ${systemdSupport}
    IF  '${stdout}' != '${EMPTY}'
        Log    Systemd supported
        ${systemdSupport}    Set Variable    True
    ELSE
        Log    Systemd NOT supported
        ${systemdSupport}    Set Variable    False
    END
    Return From Keyword    ${systemdSupport}

Disable Systemd Rate Limit
    Execute Command    cp ${dccpServiceFile} ${dccpServiceFile}.bak    sudo=${sudo_cmd}    sudo_password=${PASSWORD}

    Execute Command    sed -i 's/^StartLimitInterval.*/StartLimitInterval=0/' ${dccpServiceFile}    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Execute Command    sed -i 's/^StartLimitBurst.*/StartLimitBurst=0/' ${dccpServiceFile}    sudo=${sudo_cmd}    sudo_password=${PASSWORD}

    # Execute Command    systemctl daemon-reexec    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Execute Command    systemctl daemon-reload    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Execute Command    systemctl restart ${dccpServiceName}    sudo=${sudo_cmd}    sudo_password=${PASSWORD}

    Log  Disabled rate limiting for ${dccpServiceName}

*** Test Cases ***
Ensure Systemd Rate Limit is Disabled
    [Documentation]    [Ensure Systemd Rate Limit Disabled]
    [Tags]   PREREQUISITE
    ${systemdSupport}=    Check If Systemd Is Supported
    IF  ${systemdSupport} == ${True}
        Disable Systemd Rate Limit
        Log    Firmware Service Rate limit disabled
    END
