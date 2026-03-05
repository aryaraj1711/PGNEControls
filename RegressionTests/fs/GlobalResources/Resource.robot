*** Settings ***
Resource            Setup.robot
Library             ../../Libs/DCCP_Connectivity/DccpConnectivity.py
Library             ../../Libs/DCCP_Connectivity/TrafficMonitorLibrary.py
Resource            ${PKG_TYPE}/Resource.robot
Resource            SYSTEMCMDS/${SYS_CMD_TYPE}/Resource.robot
Library             SSHLibrary    1 minute
Library             String
Library             OperatingSystem    WITH NAME    OS
Library             ../../Libs/archieveFileUtils.py
Resource            MemoryTestResources.robot
Resource            TrafficMonitorResources.robot
Variables           GlobalVariables.py

*** Variables ***
${PKG_TYPE}                     DEB
${arch}                         x86
${device_ip}                    ${DEV_IP}
${oprtEnv_ip}                   ${OPENV_IP}
${device_port}					${DEV_PORT}
${dev_user}                     ${USERNAME}
${dev_pwd}                      ${PASSWORD}
${alias}                        main
${alias_standby}                standby
${alias_external}               external
${SYNCConnect_Stable_Release}   SYNCConnect-Stable.rpm
${SYNCConnect_New_Release}      SYNCConnect.rpm

${Traff_Monitor}                True

# ${GPC_VERSION}                  4.8.0
# ${DCCP_VERSION}                 4.8.0
# ${KERNEL_VERSION}               4.15.0-72-generic
# ${IS_SECURE}                    YES
${EXT_DEV_IP}                     ${DEV_IP}
${EXT_DEV_PORT}                   ${DEV_PORT}
${EXT_DEV_USERNAME}               ${USERNAME}
${EXT_DEV_PASSWORD}               ${PASSWORD}
${EXT_DEV_SUDO}                   True


*** Keywords ***
Get Data
    [Arguments]     ${cmdID}    ${arg1}=${EMPTY}
    &{retData}=     GetCoAPData     ${cmdID}    ${arg1}
    [Return]    &{retData}

GetDataWithArgs
    [Arguments]     ${cmdID}    ${arg}
        &{retData}=     GetCoAPDataWithArgs     ${cmdID}    ${arg}
    [Return]    &{retData}

Put Data
    [Arguments]     ${cmdID}        &{PayLoad}
    Log     PayLoad is &{PayLoad}
    Log     cmdID is ${cmdID}
    &{retData}=     PutCoAPData     ${cmdID}    ${PayLoad}
    [Return]    &{retData}

Post Data
    [Arguments]     ${cmdID}
    Log     cmdID is ${cmdID}
    &{retData}=     PostCoAPData    ${cmdID}
    [Return]    &{retData}

Get File via SSH
    [Arguments]    ${arg1}     ${arg2}     ${arg3}     ${arg4}     ${arg5}
    Open Connection And Log In  ${arg1}     ${arg2}     ${arg3}
    SSHLibrary.Get File    ${arg4}     ${arg5}
    ${contents}=    OS.Get File    ${arg5}
    [Return]    ${contents}

Put File via SSH
    [Arguments]    ${arg1}    ${arg2}    ${arg3}    ${arg4}    ${arg5}
    Open Connection And Log In    ${arg1}    ${arg2}    ${arg3}
    Put File    ${arg4}    ${arg5}

Execute command via SSH
    [Arguments]    ${arg1}    ${arg2}=False    ${arg3}=${EMPTY}
    ${output}=    Execute Command    ${arg1}    sudo=${arg2}    sudo_password=${arg3}
    [Return]    ${output}

Login and Execute command via SSH
    [Arguments]    ${arg1}    ${arg2}    ${arg3}    ${arg4}
    Open Connection And Log In    ${arg1}    ${arg2}    ${arg3}
    ${output}=    Execute Command    ${arg4}
    Log    ${output}
    [Return]    ${output}

Open Connection And Log In
    [Arguments]     ${IP_Addr}    ${user_name}    ${pwd}    ${alias_name}=${alias}    ${device_port}=${DEV_PORT}
    Log     alias_name: ${alias_name}
	Log    Remote :${IP_Addr} ${user_name} ${pwd} ${device_port}
    ${host}=    Get Connection    index_or_alias=${alias_name}    alias=True    port=${device_port}
	Log    ${host}
	${host_id}=    Set Variable    ${host}[0]

    Run Keyword if    "${host_id}" == "None"    Run Keywords    Open Connection     ${IP_Addr}    alias=${alias_name}    port=${device_port}    timeout=5s
    ...    AND    Login   ${user_name}     ${pwd}
    ...    ELSE    Switch Connection    ${alias_name}
    ${status}    ${stdout}=    Run Keyword And Ignore Error    Execute command    echo Hello World    return_stdout=True
    Run Keyword unless    "${stdout}" == "Hello World"    Run Keywords    Close Connection
    ...    AND    Open Connection and Log In    ${IP_Addr}    ${user_name}    ${pwd}    ${alias_name}    ${device_port}
	Log    "Connection Successful"

Switch connection with alias
    [Arguments]    ${alias_name}=${alias}
    Return From Keyword If    "${alias_name}" == "None"
    ${conn}=    Get Connection     ${alias_name}
    Run Keyword if    "${conn.alias}" == "None"    Return from Keyword
    ...    ELSE    Switch Connection    ${alias_name}

Device Reboot
    [Arguments]    ${IP_Addr}    ${user_name}    ${pwd}
    Open Connection And Log In    ${IP_Addr}    ${user_name}    ${pwd}
    Execute Command    reboot    return_stdout=False    sudo=${sudo_cmd}    sudo_password=${pwd}
    ${msg} =    PingOffTest    ${90}    ${IP_Addr}
    ${msg} =    PingTest    ${90}    ${IP_Addr}
    Log Many    PingTesting message ${msg}
    Sleep   30s

Setup SNMP Daemon
    Run Keyword if    "${PKG_TYPE}"=="LEGACY"    Return from Keyword
    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ${stdout}    ${rc}=    Execute Command    command -v snmpd    return_stdout=True    return_rc=True
    Run Keyword Unless    ${rc}==${0}    Install SNMP Daemon

Remove SNMP Daemon
    Run Keyword if    "${PKG_TYPE}"=="LEGACY"    Return from Keyword
    Run Keyword if    "${PKG_TYPE}"=="DOCKER"    Return from Keyword
    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ${stdout}    ${rc}=    Execute Command    command -v snmpd    return_stdout=True    return_rc=True
    Run Keyword if    ${rc}==${0}    UnInstall SNMP Daemon

Get Actual DNS File
    ${contents}=    Get File via SSH    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    /etc/resolv.conf    ${FilesDir}/dnsFile
    [Return]    ${contents}

# GpcControl
GpcControl
    [Documentation]    The keyword can be used to start or stop GPC. command=start|stop|apprestart
    [Arguments]    ${command}
    Execute command in SYNCConnect    /home/kioe/SYNCConnect/bin/GpcControl.sh ${command}
    Run Keyword if    "${command}"=="stop"    Run Keywords    Check whether process is not running    sgl.hex
    ...    AND    Log to console    GPC Stopped.
    ...    ELSE IF    "${command}"=="start"     Run Keywords    Check whether process is running    sgl.hex
    ...    AND    Log to console    GPC Started.
    ...    ELSE IF    "${command}"=="apprestart"    Run Keywords    Check whether process is running    sgl.hex
    ...    AND    Log to console    Application Restarted.
    ...    Fail    Unknown command


# DCCP Function Keywords
DCCP Connect
    [Arguments]     ${IP_Addr}      ${Port}
    Log    Connecting to ${IP_Addr}:${Port}
    Check whether process port listening    dccp    1081
    ${var}=     ConnectToDccp   ${IP_Addr}      ${Port}
    Run Keyword If  ${var}==True    Return from keyword
    DCCP Disconnect
    ${var}=     ConnectToDccp   ${IP_Addr}      ${Port}
    Should be True    ${var}

DCCP Connect_RBAC
    [Arguments]    ${IP_Addr}    ${Port}    ${cert1}
    Log    Connecting to ${IP_Addr}:${Port}
    Check whether process port listening    dccp    1081
    ${var}=    ConnectToDccp_RBAC    ${IP_Addr}    ${Port}    ${cert1}
    #Run Keyword If    ${var}==${0}    Fatal Error
    Log    var is ${var}
    Should be True    ${var}
    [Return]    ${var}

DCCP Disconnect
    DisconnectFromDCCP

Start GPC
    [Arguments]    ${IP_Addr}=${device_ip}
    DCCP Connect    ${IP_Addr}    ${PORT}
    &{msg}=    Post Data    101
    Log    Message value is &{msg}
    Run keyword Unless    ${msg}[RC]==${0} or ${msg}[RC]==${137}     Fail
    Check whether process is running    sgl.hex
    [Teardown]    DCCP Disconnect

Stop GPC
    [Arguments]    ${IP_Addr}=${device_ip}
    DCCP Connect    ${IP_Addr}    ${PORT}
    &{msg}=    Post Data    102
    Log    Message value is &{msg}
    Run keyword Unless    ${msg}[RC]==${0} or ${msg}[RC]==${138}     Fail
    Check whether process is not running    sgl.hex
    [Teardown]    DCCP Disconnect

Update DCCP Bundle
    DCCP Connect    ${DEV_IP}    ${PORT}
    Log    ${InputFilesDir}/${arch}/FirmwareBundles/EC/dccp.tar.gz
    &{msg}=    PutCoAPFile    3    ${InputFilesDir}/${arch}/FirmwareBundles/EC/dccp.tar.gz
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    DCCP Disconnect

Update GPC Bundle
    [Tags]    package_docker    package_debian   sync2000     sanity
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    PutCoAPFile    2    ${InputFilesDir}/${arch}/FirmwareBundles/EC/gpc.tar.gz
    Log    Message value is ${msg}
    Should Be Equal    ${msg}[RC]    ${0}
    DCCP Disconnect

Update Firmware Bundle
    [Arguments]    ${ver}=1                                                     # Version:   OLD:0   ;   NEW:1 #
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Get Data    9
    Log    Version info is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}   
    Set test variable    ${platform_id}    ${msg}[DT][SYS][0][PF]
    &{msg}=    Run Keyword if    ${platform_id}==30 and ${ver}==1    PutCoAPFile    4    ${InputFilesDir}/x86/UpdateBundles/New/kioe-x86-generic.zip
    ...    ELSE IF    ${platform_id}==31 and ${ver}==1    PutCoAPFile    4    ${InputFilesDir}/arm/ARM-HF/New/kioe-armhf-generic.zip
    # ...    ELSE IF    ${platform_id}==32 and ${ver}==1    PutCoAPFile    4    ${InputFilesDir}/arm/ARM-EL/New/kioe-armel-generic.zip
    ...    ELSE IF    ${platform_id}==30 and ${ver}==0    PutCoAPFile    4    ${InputFilesDir}/x86/UpdateBundles/Former/kioe-x86-generic.zip
    ...    ELSE IF    ${platform_id}==31 and ${ver}==0    PutCoAPFile    4    ${InputFilesDir}/arm/ARM-HF/Former/kioe-armhf-generic.zip
    # ...    ELSE IF    ${platform_id}==32 and ${ver}==0    PutCoAPFile    4    ${InputFilesDir}/arm/ARM-EL/Former/kioe-armel-generic.zip
    ...    ELSE    Fail    Device's platform ID not found.
    Log    Message value is ${msg}
    Log to console    \n${msg}[MSG]
    Should Be Equal    ${msg}[RC]    ${0}
    DCCP Disconnect

Download and Apply Configuration
    [Arguments]    ${BundleFileName}
    Download Config Bundle    ${BundleFileName}
    Apply Configuration

Download and Apply Configuration From Path
    [Arguments]    ${BundleFilePath}
    OS.File Should Exist    ${BundleFilePath}
    Download Configuration Bundle    ${BundleFilePath}
    Apply Configuration

Download Config Bundle
    [Arguments]    ${BundleFileName}
    DCCP Connect    ${DEV_IP}    ${PORT}
    ${msg}=    PutCoAPFile    1     ${FilesPath}${BundleFileName}
    Log    Message value is ${msg}
    Run Keyword If    ${msg}[RC]!=${0}    Fail    Download failed with return code ${msg}[RC]
    DCCP Disconnect

Download Configuration Bundle
    [Arguments]    ${BundleFilePath}
    Log    Downloading configuraton bundle ${BundleFilePath}
    DCCP Connect    ${DEV_IP}    ${PORT}
    ${msg}=    PutCoAPFile    1     ${BundleFilePath}
    Log    Message value is ${msg}
    Run Keyword If    ${msg}[RC]!=${0}    Fail    Download failed with return code ${msg}[RC]
    DCCP Disconnect

Apply Configuration
    ${pid}=    Wait until keyword succeeds    15x    2s    Get process pid    sgl.hex
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Post Data    104
    Log    Message value is &{msg}
    Run Keyword If    ${msg}[RC]==${443}    Device Reboot    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    ELSE IF    ${msg}[RC]==${444}    Check whether process pid has changed    sgl.hex    ${pid}
    ...    ELSE IF    ${msg}[RC]==${151}    Check whether device restarted
    ...    ELSE IF    ${msg}[RC]==${421}    Log    Configuration Already applied.
    ...    ELSE IF    ${msg}[RC]==${0}      Log    Apply Configuration successfull.
    ...    ELSE    Fail    Apply Configuration Failed with return code = ${msg}[RC]
    ${pidAfterApply}=    Wait until keyword succeeds    15x    1s    Get process pid    sgl.hex
    Log    sgl.hex PID after applying configuration: ${pidAfterApply}
    DCCP Disconnect

Apply Configuration and Return Code
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Post Data    104
    Sleep     2s
    DCCP Disconnect
    [Return]    ${msg}[RC]

# Check for process/port keywords
Check pid change
    [Arguments]    ${process_name}    ${oldpid}
    Open Connection And Log In    ${device_ip}    ${dev_user}    ${dev_pwd}
    ${newpid}=    Get process pid    ${process_name}
    Should not be equal    ${oldpid}    ${newpid}

Check pid had not changed
    [Arguments]    ${process_name}    ${oldpid}
    Open Connection And Log In    ${device_ip}    ${dev_user}    ${dev_pwd}
    ${newpid}=    Get process pid    ${process_name}
    Should be equal    ${oldpid}    ${newpid}

Check for port in netstat
    [Arguments]    ${listen_port}
    Run keyword if     ${listen_port}==${0}    Return from Keyword
    ${msg} =    Get listening port       ${listen_port}    True    ${dev_pwd}
    Log Many    ${msg}
    Should not be empty    ${msg}
    Should Contain    "${msg}"    ${listen_port}

Check for port established in netstat
    [Arguments]    ${process}    ${port}
    Run keyword if     '${port}'=='0'    Return from Keyword
    ${process}=    Run Keyword If    ${VALGRIND}    Set Variable    valgrind.bin
    ...     ELSE    Set Variable    ${process}
    ${msg} =    Get established process port   ${port}   ${process}    ${sudo_cmd}    ${dev_pwd}
    Log Many    ${msg}
    Should not be empty    ${msg}
    Should Contain    ${msg}    ${port}
    Should Contain    ${msg}    ESTABLISHED

Check for port established in netstat in testDevice
    [Arguments]    ${process}    ${port}
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    Run keyword if     '${port}'=='0'    Return from Keyword
    ${process}=    Run Keyword If    ${VALGRIND}    Set Variable    valgrind.bin
    ...     ELSE    Set Variable    ${process}
    ${msg} =    Get established process port   ${port}   ${process}    ${sudo_cmd}    ${dev_pwd}
    Log Many    ${msg}
    Should not be empty    ${msg}
    Should Contain    ${msg}    ${port}
    Should Contain    ${msg}    ESTABLISHED

Check for port not established in netstat
    [Arguments]    ${process}    ${port}
    Run keyword if     '${port}'=='0'    Return from Keyword
    ${process}=    Run Keyword If    ${VALGRIND}    Set Variable    valgrind.bin
    ...     ELSE    Set Variable    ${process}
    ${msg} =    Get established process port   ${port}   ${process}    ${sudo_cmd}    ${dev_pwd}
    Log Many    ${msg}
    Should Not Contain    ${msg}    ESTABLISHED

Check for process not running in pgrep
    [Arguments]    ${process}
    ${stdout}=    Get system process pid   ${process}
    Run Keyword If    "${stdout}"=="${EMPTY}"    Log    ${process} return status ${stdout}
    ...    ELSE    Fail    ${process} is running.

Check whether process port listening
    [Arguments]    ${process}    ${port}=0      ${isExternal}=0
    Run Keyword if    ${isExternal}==${0}    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    ...    ELSE    Open Connection and Login    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    ${alias_external}
    ${pid}=    Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x     ${PROCESS_RETRY_INTL}s    Get process pid    ${process}    isExternal=${isExternal}
    Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x     ${PROCESS_RETRY_INTL}s    Check for port in netstat    ${port}
    Log    ${process} running.

Check whether process port established
    [Arguments]    ${process}    ${port}=0      ${isExternal}=0
    Run Keyword if    ${isExternal}==${0}    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    ...    ELSE    Open Connection and Login    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    ${alias_external}
    ${pid}=    Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x     ${PROCESS_RETRY_INTL}s    Get process pid    ${process}
    Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x     ${PROCESS_RETRY_INTL}s    Check for port established in netstat    ${pid}    ${port}
    Log    ${process} running.

Check whether process port not established
    [Arguments]    ${process}    ${port}=0      ${isExternal}=0
    Run Keyword if    ${isExternal}==${0}    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    ...    ELSE    Open Connection and Login    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    ${alias_external}
    ${pid}=    Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x     ${PROCESS_RETRY_INTL}s    Get process pid    ${process}
    Sleep    10s
    Check for port not established in netstat    ${pid}    ${port}

Check whether process is running
    [Arguments]    ${process}       ${isExternal}=0
    Run Keyword if    ${isExternal}==${0}    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    ...    ELSE    Open Connection and Login    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    ${alias_external}
    Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x     ${PROCESS_RETRY_INTL}s    Get process pid    ${process}
    Log    ${process} running.

Check whether process is not running
    [Arguments]    ${process}      ${isExternal}=0
   Run Keyword if    ${isExternal}==${0}    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    ...    ELSE    Open Connection and Login    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    ${alias_external}
    Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x     ${PROCESS_RETRY_INTL}s    Check for process not running in pgrep    ${process}
    Log    ${process} not running.

Check whether application restarted
    [Arguments]    ${oldpid}
    Sleep    10s
    ${newpid}=    Wait until keyword succeeds    15x    2s    Get process pid     sgl.hex
    Should Not Be Equal    ${oldpid}    ${newpid}
    Log    Apply Configuration successful. Application restarted.

Check whether process pid has changed
    [Arguments]    ${process_name}    ${oldpid}
    Log To Console    checking...
    Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x    ${PROCESS_RETRY_INTL}s    Check pid change     ${process_name}    ${oldpid}
    

Check whether process pid has not changed
    [Arguments]    ${process_name}    ${oldpid}
    Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x    ${PROCESS_RETRY_INTL}s    Check pid had not changed     ${process_name}    ${oldpid}

Check for multiple instances of gpc
    ${pids}=    Get process pid    sgl.hex
    @{listOfPids} =  Split String    ${pids}
    log    ${listOfPids}
    ${noOfProcess}=    Get Length  ${listOfPids}
    log    ${noOfProcess}
    Run Keyword If    ${noOfProcess} > 1    Run Keywords    log    ${noOfProcess} instances of sgl.hex running    level=ERROR     console=True
    ...    AND    Fail
    ...    ELSE    log    GPC running.    console=True

Restart Device
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Post Data    103
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    DCCP Disconnect
    Check whether device restarted

Install Application
    [Arguments]    ${app}    ${pkg}=${None}
    Return From Keyword If    ${INSTALL_OTHER_APPS}!=True
    ${curr_conn}=    Get Connection
    Open Connection and Login    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    ${alias_external}
    Log to Console    ${\n}Installing ${app}...
    Run Keyword If  ${pkg} is ${None}     Execute Command  apt-get -y install ${app}    sudo=${EXT_DEV_SUDO}    sudo_password=${EXT_DEV_PASSWORD}
    ...    ELSE    Execute Command  apt-get -y install ${app}:${pkg}    sudo=${EXT_DEV_SUDO}    sudo_password=${EXT_DEV_PASSWORD}
    Log to Console    ${\n}Installed ${app}.
    ${stdout}    ${rc}=    Execute Command    command -v ${app}    return_stdout=True    return_rc=True
    Run Keyword If    ${rc}==${0}    Log    ${app} return status ${stdout} return code is ${rc}
    ...    ELSE    Fail    ${app} not found, please install ${app} to continue.
    Switch connection with alias    ${curr_conn.alias}
