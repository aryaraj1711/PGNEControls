*** Settings ***
Resource          ${CURDIR}/../../GlobalResources/Resource.robot
Library           Collections
Suite Setup       Test Preconditions
Suite Teardown    Close Connection

*** Variables ***
${ROOT_DIR}       ${CURDIR}/../../../

${LOCKOUT_DURATION_PAYLOAD_3602}=    {
...        "VN" : 1,
...        "RC"  : 0,
...        "DT" : {
...                  "MD": 0,
...                  "VA": 3602
...               }
...        }

${LOCKOUT_DURATION_PAYLOAD_3603}=    {
...        "VN" : 1,
...        "RC"  : 0,
...        "DT" : {
...                  "MD": 0,
...                  "VA": 3603
...               }
...        }

${MAX_RETRY_PAYLOAD_6}=    {
...        "VN" : 1,
...        "RC"  : 0,
...        "DT" : {
...                  "MD": 1,
...                  "VA": 6
...               }
...        }

${MAX_RETRY_PAYLOAD_7}=    {
...        "VN" : 1,
...        "RC"  : 0,
...        "DT" : {
...                  "MD": 1,
...                  "VA": 7
...               }
...        }

${RESET_LOCKOUT_PAYLOAD}=    {
...        "VN" : 1,
...        "RC"  : 0,
...        "DT" : {
...                  "MD": 2,
...                  "VA": 0
...               }
...        }

*** Keywords ***

Test Preconditions
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    device_port=${DEV_PORT}

Convert To Json Object
    [Arguments]    ${stdout}
    ${json}=    evaluate    json.loads('''${stdout}''')    json
    [Return]   ${json}


*** Test Cases ***

SshHardening-Check Password Strength Enforced Using Cracklib
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command     cat /etc/pam.d/common-password
    Log    ${stdout}
    Should Contain    ${stdout}    pam_cracklib.so

SshHardening-Check Two Factor Authenication Enabled Using Google Authenicator
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command     cat /etc/pam.d/sshd
    Log    ${stdout}
    Should Contain    ${stdout}    pam_google_authenticator.so

SshHardening-Check Password Expiry Enabled For Admin and Application User
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command     chage -l admin | grep "Maximum number of days between password change"    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    450
    ${stdout}=  Execute Command     chage -l application | grep "Maximum number of days between password change"    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    450

SshHardening-Check SSH inactivity timeout config
    [Documentation]
    [Tags]    package_adlink
    # Exclude commented lines by using ^
    ${stdout}=  Execute Command     cat /etc/ssh/sshd_config | grep '^ClientAliveInterval'    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    300
    ${stdout}=  Execute Command     cat /etc/ssh/sshd_config | grep '^ClientAliveCountMax'    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    0

SshHardening-Check account lockout Enabled using tally2
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command     cat /etc/pam.d/common-auth
    Log    ${stdout}
    Should Contain    ${stdout}    pam_tally2.so
    ${stdout}=  Execute Command     cat /etc/pam.d/common-account
    Log    ${stdout}
    Should Contain    ${stdout}    pam_tally2.so


SshHardening-LockoutDuration
    [Documentation]
    [Tags]    package_adlink
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{data}=    Evaluate     json.loads($LOCKOUT_DURATION_PAYLOAD_3602)    json
    &{retData}=    Put Data    11    &{data}
    Should Be Equal    ${retData}[RC]    ${0}
    ${stdout}=  Execute Command     cat /etc/pam.d/common-auth  | grep unlock_time=
    Log    ${stdout}
    Should Contain    ${stdout}    unlock_time=3602
    &{data}=    Evaluate     json.loads($LOCKOUT_DURATION_PAYLOAD_3603)    json
    &{retData}=    Put Data    11    &{data}
    Should Be Equal    ${retData}[RC]    ${0}
    ${stdout}=  Execute Command     cat /etc/pam.d/common-auth  | grep unlock_time=
    Log    ${stdout}
    Should Contain    ${stdout}    unlock_time=3603


SshHardening-MaximumRetryAttempts
    [Documentation]
    [Tags]    package_adlink
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{data}=    Evaluate     json.loads($MAX_RETRY_PAYLOAD_6)    json
    &{retData}=    Put Data    11    &{data}
    Should Be Equal    ${retData}[RC]    ${0}
    ${stdout}=  Execute Command     cat /etc/pam.d/common-auth  | grep deny=
    Log    ${stdout}
    Should Contain    ${stdout}    deny=6
    &{data}=    Evaluate     json.loads($MAX_RETRY_PAYLOAD_7)    json
    &{retData}=    Put Data    11    &{data}
    Should Be Equal    ${retData}[RC]    ${0}
    ${stdout}=  Execute Command     cat /etc/pam.d/common-auth  | grep deny=
    Log    ${stdout}
    Should Contain    ${stdout}    deny=7

SshHardening-ResetAccountLockout
    [Documentation]
    [Tags]    package_adlink
    #Attempt invalid login
    Open Connection    ${DEV_IP}    device_port=${DEV_PORT}
    Run Keyword And Ignore Error    Login    admin    wrong_password
    # Login with correct password to continue test
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    device_port=${DEV_PORT}
    ${stdout}=  Execute Command     pam_tally2    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    Failures
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{data}=    Evaluate     json.loads($RESET_LOCKOUT_PAYLOAD)    json
    &{retData}=    Put Data    11    &{data}
    Should Be Equal    ${retData}[RC]    ${0}
    ${stdout}=  Execute Command     pam_tally2    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Not Contain    ${stdout}    Failures


SshHardening-CIS_Clause 5.2.1 Ensure permissions on /etc/ssh/sshd_config are configured
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command    ls -l /etc/ssh/sshd_config
    Log    ${stdout}
    Should Contain    ${stdout}    -rw------- 1 root root

SshHardening-CIS_Clause 5.2.2 Ensure SSH Protocol is set to 2
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command    grep "^Protocol" /etc/ssh/sshd_config    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    Protocol 2

SshHardening-CIS_Clause 5.2.3 Ensure SSH LogLevel is set to INFO
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command    grep "^LogLevel" /etc/ssh/sshd_config    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    LogLevel INFO

SshHardening-CIS_Clause 5.2.4 Ensure SSH X11 forwarding is disabled
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command    grep "^X11Forwarding" /etc/ssh/sshd_config    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    X11Forwarding no

SshHardening-CIS_Clause 5.2.5 Ensure SSH MaxAuthTries is set to 4 or less
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command    grep "^MaxAuthTries" /etc/ssh/sshd_config    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    MaxAuthTries 4

SshHardening-CIS_Clause 5.2.6 Ensure SSH IgnoreRhosts is enabled
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command    grep "^IgnoreRhosts" /etc/ssh/sshd_config    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    IgnoreRhosts yes

SshHardening-CIS_Clause 5.2.7 Ensure SSH HostbasedAuthentication is disabled
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command    grep "^HostbasedAuthentication" /etc/ssh/sshd_config    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    HostbasedAuthentication no

SshHardening-CIS_Clause 5.2.8 Ensure SSH root login is disabled
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command    grep "^PermitRootLogin" /etc/ssh/sshd_config    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    PermitRootLogin no

SshHardening-CIS_Clause 5.2.9 Ensure SSH PermitEmptyPasswords is disabled
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command    grep "^PermitEmptyPasswords" /etc/ssh/sshd_config    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    PermitEmptyPasswords no

SshHardening-CIS_Clause 5.2.10 Ensure SSH PermitUserEnvironment is disabled
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command    grep "^PermitUserEnvironment" /etc/ssh/sshd_config    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    PermitUserEnvironment no

SshHardening-CIS_Clause 5.2.11 Ensure only approved MAC algorithms are used
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command    grep "MACs" /etc/ssh/sshd_config    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    MACs hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com,umac-128-etm@openssh.com,hmac-sha2-512,hmac-sha2-256,umac-128@openssh.com


SshHardening-CIS_Clause 5.2.12 Ensure SSH Idle Timeout Interval is configured
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command    grep "^ClientAliveInterval" /etc/ssh/sshd_config    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    ClientAliveInterval 300
    ${stdout}=  Execute Command    grep "^ClientAliveCountMax" /etc/ssh/sshd_config    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    ClientAliveCountMax 0

SshHardening-CIS_Clause 5.2.13 Ensure SSH LoginGraceTime is set to one minute or less
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command    grep "^LoginGraceTime" /etc/ssh/sshd_config    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    LoginGraceTime 60

SshHardening-CIS_Clause 5.2.14 Ensure SSH access is limited
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command    grep "^AllowUsers" /etc/ssh/sshd_config    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Not Be Empty    ${stdout}

SshHardening-CIS_Clause 5.2.15 Ensure SSH warning banner is configured
    [Documentation]
    [Tags]    package_adlink
    ${stdout}=  Execute Command    grep "^Banner" /etc/ssh/sshd_config    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${stdout}
    Should Contain    ${stdout}    Banner /etc/issue.net