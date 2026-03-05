*** Settings ***
Library           ../../../Libs/DCCP_Connectivity/DccpConnectivity.py
Library           ../../../Libs/DCCP_Connectivity/zip2tar.py
Library           ../../../Libs/DCCP_Connectivity/Utils.py
Library           SSHLibrary    1 minute
Library           ../../../Libs/DCCP_Connectivity/server.py
Resource          ../Resource.robot
Resource          ../SYSTEMCMDS/${SYS_CMD_TYPE}/Resource.robot

*** Variables ***
${device_ip}            192.168.100.27
#${device_port}          5683
${dev_user}       		user
${dev_pwd}       		kalki
${PROCESS_RETRY_COUNT}  ${15}
${PROCESS_RETRY_INTL}   ${2}
${FilesDir}             ${CURDIR}/../../Files
${SYNC_Location}        /home/${USERNAME}/SYNCConnect
${home_location}        /home/${USERNAME}
${sudo_cmd}             True
${outLocation}          /home/${USERNAME}/SYNCConnect/lite/out
** Keywords ***

Transfer Installer
    Open Connection And Log In    ${device_ip}    ${dev_user}    ${dev_pwd}
    Execute command via SSH    apt-get install unzip    True    ${dev_pwd}
	#ISSUE :No offline package for ARM, Only SyncConnectDependency and SyncConnect
    Put File   ${InputFilesDir}/${arch}/DEB_Package/SyncConnect_Offline.deb    /home/${dev_user}/
    Put File   ${InputFilesDir}/${arch}/DEB_Package/SyncConnect_Offline.deb    /home/${dev_user}/
    Execute Command via SSH    rm /var/lib/dpkg/lock    True    ${dev_pwd}
    Execute Command via SSH    dpkg --configure -a    True    ${dev_pwd}
    ${msg} =    Execute command via SSH    ACCEPTALL=1 dpkg --post-invoke=/usr/bin/SYNCInstaller/Verification.sh -i /home/${dev_user}/SyncConnect_Offline.deb    True    ${dev_pwd}
    Log    The Message is ${msg}
    ${msg} =    Execute command via SSH    echo $?
    Should be Equal    ${msg}    0
    Log to console       ${\n}Successfully installed syncconnect on ${device_ip}
    #...    AND    Sleep    10s

Install SyncConnect External Dependency for ARMV7
	Execute command via SSH    apt-get -y update
	${msg}=   Execute command via SSH    ls -alh
	Log		${msg}
	${msg}=    Execute command via SSH    ./ARM_AutoInstaller.sh
	Log    ${msg}

Transfer SyncConnect Installation Files
    Put File   ${InputFilesDir}/${arch}/DEB_Package/SYNCConnectDependency.deb
    Put File   ${InputFilesDir}/${arch}/DEB_Package/SYNCConnect.deb
	Put File   ${InputFilesDir}/${arch}/ARM_AutoInstaller.sh


Install SyncConnect debian packages
	Log to Console    Install SyncConnect debian packages
	Transfer SyncConnect Installation Files
	Run Keyword if    "${arch}"=="armv7"    Install SyncConnect External Dependency for ARMV7
	...    ELSE    Fail    "Unknown platform for debian package installation(supports :armv7)"
    Execute Command via SSH    dpkg --configure -a    True    ${dev_pwd}
	Execute command via SSH    yes | ACCEPTALL=1 dpkg -i SYNCConnectDependency.deb    True    ${dev_pwd}
    ${msg} =    Execute command via SSH    ACCEPTALL=1 dpkg --post-invoke=/usr/bin/SYNCInstaller/Verification.sh -i SYNCConnect.deb    True    ${dev_pwd}
    Log    The Message is ${msg}
    ${msg} =    Execute command via SSH    echo $?
    Should be Equal    ${msg}    0
    Modify hosts file to change mosquitto ip
    Log to console       ${\n}Successfully installed syncconnect on ${device_ip}

Is Syncconnect Installed
	Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    ${rc}=              Execute Command    dpkg -s syncconnect    return_rc=True
    Log    ${rc}
    Run Keyword if    ${rc}[1]==${0}    Return from Keyword    True
    ...    ELSE    Return From Keyword    False

Uninstall Syncconnect
	Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    Log to console       ${\n}Uninstalling syncconnect from ${device_ip}
    ${rc}=    Execute Command    ACCEPTALL=1 dpkg --purge syncconnect     sudo=${sudo_cmd}    sudo_password=${dev_pwd}    return_rc=True
    Should be equal    ${rc}[1]    ${0}
    ${rc}=    Return From Keyword If    ${INSTALL_OTHER_APPS}!=False     Execute Command    systemctl stop snmpd     sudo=${sudo_cmd}    sudo_password=${dev_pwd}    return_rc=True
    Should be equal    ${rc}[1]    ${0}
    [Return]    ${rc}

Install Syncconnect
	Log to console       ${\n}Installing syncconnect on ${device_ip}
	Run Keyword if    "${arch}"=="armv7"    Install SyncConnect debian packages
	...    ELSE    Transfer Installer
    Modify hosts file to change mosquitto ip

Modify hosts file to change mosquitto ip
    Execute Command in SyncConnect    grep -F 'mosquitto.kalki.com' /etc/hosts || echo '${EXT_DEV_IP} ${SPACE} ${SPACE} mosquitto.kalki.com' | sudo tee -a /etc/hosts       1

Check for architecture in dpkg
    ${dpkg_arch}=     Set Variable if
    ...    "${arch}"=="x86"    i386
    ...    "${arch}"=="arm"    armhf

    ${architectures}=    Execute Command    dpkg --print-architecture ; dpkg --print-foreign-architectures    return_stdout=True
    ${match}=    Get Lines Containing String    ${architectures}    ${dpkg_arch}
    Return From Keyword If    "${match}"!="${EMPTY}"    ${dpkg_arch}
    Execute Command    dpkg --add-architecture ${dpkg_arch}    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    Execute Command    apt-get update    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    [Return]    ${dpkg_arch}

Install Mosquitto
    Return From Keyword If    ${INSTALL_OTHER_APPS}!=True
    Log to Console    ${\n}Installing mosquitto...
    ${dpkg_arch}=    Check for architecture in dpkg
    Execute Command  apt-get -y install mosquitto:${dpkg_arch}    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}
    Log to Console    ${\n}Installed mosquitto.
    ${stdout}    ${rc}=    Execute Command    command -v mosquitto    return_stdout=True    return_rc=True
    Run Keyword If    ${rc}==${0}    Log    Mosquitto return status ${stdout} return code is ${rc}
    ...    ELSE    Fail    Mosquitto not found, please install mosquitto broker to continue.

Install SNMP Daemon
    Return From Keyword If    ${INSTALL_OTHER_APPS}!=True
    Log to Console    ${\n}Installing snmpd...
    Execute Command    apt-get install -y snmpd    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    Log to Console    ${\n}Installed snmpd.
    ${stdout}    ${rc}=    Execute Command    command -v snmpd    return_stdout=True    return_rc=True
    Run Keyword If    ${rc}==${0}    Log    snmpd return status ${stdout} return code is ${rc}
    ...    ELSE    Fail    snmpd not found, please install snmpd to continue.

UnInstall SNMP Daemon
    Log to Console    ${\n}Removing snmpd...
    Execute Command    apt-get remove -y snmpd    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    Log to Console    ${\n}Removed snmpd.
    ${stdout}    ${rc}=    Execute Command    command -v snmpd    sudo=${sudo_cmd}    sudo_password=${dev_pwd}    return_stdout=True    return_rc=True
    Run Keyword If    ${rc}!=${0}    Log    snmpd return status ${stdout} return code is ${rc}
    ...    ELSE    Fail    snmpd found, please uninstall snmpd to continue.

Check and Install Mosquitto
    [Arguments]    ${dev_ip}=${EXT_DEV_IP}    ${dev_username}=${EXT_DEV_USERNAME}    ${dev_password}=${EXT_DEV_PASSWORD}    ${alias_name}=${alias_external}
    Return From Keyword If    ${INSTALL_OTHER_APPS}!=True
    #Run Keyword If    ${MOSQUITTO_ALREADY_SETUP}    Return From Keyword
    Open Connection And Log In    ${dev_ip}    ${dev_username}    ${dev_password}   ${alias_name}   ${EXT_DEV_PORT}
    ${rc}=    Execute Command    systemctl status mosquitto   return_stdout=False    return_rc=True
    Run Keyword If    ${rc}==${3}     Run Keywords    Execute Command    systemctl start mosquitto    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}
    ...    AND    Return From Keyword
    ...    ELSE IF   ${rc}==${4}    Install Mosquitto


Setup And Run Mosquitto
    [Arguments]    ${dev_ip}=${EXT_DEV_IP}    ${dev_username}=${EXT_DEV_USERNAME}    ${dev_password}=${EXT_DEV_PASSWORD}    ${alias_name}=${alias_external}    ${secure}=${0}
    Return From Keyword If    ${INSTALL_OTHER_APPS}!=True
    Return from Keyword if    "${alias_name}"=="main" and ${MOSQUITTO_ALREADY_SETUP}
    Return from Keyword if    "${alias_name}"=="standby" and ${MOSQUITTO_ALREADY_SETUP_STANDBY}
    Open Connection And Log In    ${dev_ip}    ${dev_username}    ${dev_password}   ${alias_name}   ${EXT_DEV_PORT}
    Execute Command    mkdir -p /home/${EXT_DEV_USERNAME}/mosquittoconf && chmod -R 755 /home/${EXT_DEV_USERNAME}/mosquittoconf
    Execute Command    mkdir -p /etc/mosquitto/{ca_certificates,certs,conf.d} && chmod -R 755 /etc/mosquitto/{ca_certificates,certs,conf.d}    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}
    IF  ${secure} != ${0}
        Put File    ${FilesDir}/custom_mosquitto_secure.conf    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/custom_mosquitto.conf
        Put File    ${FilesDir}/pw    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/pw
        Execute Command    cp /home/${EXT_DEV_USERNAME}/mosquittoconf/pw /etc/mosquitto/conf.d/    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}
    ELSE
        Put File    ${FilesDir}/custom_mosquitto.conf    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/custom_mosquitto.conf
    END
    Put File    ${FilesDir}/mosquitto.conf    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/
    Put File    ${FilesDir}/ca.crt    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/
    Put File    ${FilesDir}/ca.key    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/
    Put File    ${FilesDir}/server.crt    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/
    Put File    ${FilesDir}/server.key    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/
    Execute Command    cp /home/${EXT_DEV_USERNAME}/mosquittoconf/{ca.crt,ca.key} /etc/mosquitto/ca_certificates/    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}
    Execute Command    cp /home/${EXT_DEV_USERNAME}/mosquittoconf/{server.crt,server.key} /etc/mosquitto/certs/    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}
    Execute Command    cp /home/${EXT_DEV_USERNAME}/mosquittoconf/custom_mosquitto.conf /etc/mosquitto/conf.d/    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}
    Execute Command    cp /home/${EXT_DEV_USERNAME}/mosquittoconf/mosquitto.conf /etc/mosquitto/mosquitto.conf    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}
    # ${rc}=    Execute Command    /etc/init.d/mosquitto stop    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}    return_stdout=False    return_rc=True
    ${rc}=    Execute Command    systemctl stop mosquitto    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}    return_stdout=False    return_rc=True
    Sleep    2s
    ${rc}=    Execute Command    systemctl start mosquitto    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}    return_stdout=False    return_rc=True
    Run Keyword If    ${rc}==${0}    Log    Mosquitto started successfully.
    ...    ELSE    Fail    Mosquitto broker failed to start
    Check whether process port listening    mosquitto    8883      1
    Run Keyword if    "${alias_name}"=="main"    Set Global Variable    ${MOSQUITTO_ALREADY_SETUP}    True
    ...    ELSE    Set Global Variable    ${MOSQUITTO_ALREADY_SETUP_STANDBY}    True

Copy Config file To SYNCConnect
    [Arguments]     ${DEV_IP1}    ${USERNAME1}    ${PASSWORD1}  ${SYNC_Location1}    ${FILE_NAME1}    ${als}=main
    Open Connection And Log In    ${DEV_IP1}    ${USERNAME1}    ${PASSWORD1}    ${als}

    Put File       ${FILE_NAME1}   ${SYNC_Location1}/lite/out/Config.xml

Check whether device restarted
    Open Connection And Log In    ${device_ip}    ${dev_user}    ${dev_pwd}
    ${oldpid}=    Get process pid    dccp
    Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x    ${PROCESS_RETRY_INTL}s
    ...    Check whether process pid has changed    dccp    ${oldpid}

Check whether system restarted
    Open Connection And Log In    ${device_ip}    ${dev_user}    ${dev_pwd}
    ${msg} =    PingOffTest    ${90}    ${device_ip}
    Close All Connections
    ${msg} =    PingTest    ${90}    ${device_ip}
    Sleep    10s
    Check whether process port listening    dccp    port=1081

Execute command in SYNCConnect
	[Arguments]    ${command}    ${host}=0
	${rc}=    Execute Command    ${command}     sudo=${sudo_cmd}      sudo_password=${dev_pwd}      return_rc=True
	Should Be Equal    ${rc}[1]    ${0}

Get File from SYNCConnect
    [Arguments]    ${source_path}    ${dest_path}
    SSHLibrary.Get File    ${source_path}    ${dest_path}

Get Directory from SYNCConnect
    [Arguments]    ${source_path}    ${dest_path}
    SSHLibrary.Get Directory    ${source_path}    ${dest_path}

Get process pid
    [Arguments]    ${process}    ${isExternal}=0
    ${stdout}=    Get system process pid   ${process}    isExternal=${isExternal}
    Should not be empty    ${stdout}
    [Return]    ${stdout}

Get process VMData
    [Arguments]    ${process}    ${isExternal}=0
    ${stdout}=    Get system process VMData   ${process}    isExternal=${isExternal}
    Should not be empty    ${stdout}
    [Return]    ${stdout}

Log communication log
    [Arguments]   ${d_IP}    ${d_port}
    Log    Connecting to DCCP in device ${d_IP}
    DCCP Connect   ${d_IP}    ${d_port}
    ${msg}=    GetCoAPFile   12    ${FilesDir}/log.tar.gz
    Log   Message value is ${msg}
    ${log}=    Run Keyword If    ${msg}==${True}    extractFileTextFromTar    ${FilesDir}/log.tar.gz    merge.log
    Log    ${log}
    DCCP Disconnect

Download trust store to device
    Put File    ${CURDIR}/../../Files/LicFiles/User_CONNM01KA1904000016.pem    /home/${USERNAME}/SYNCConnect/Licensing/User.pem
    Sleep    2s
    Force Restart

Remove trust store from device
    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    Execute command in SYNCConnect    rm -f /home/${USERNAME}/SYNCConnect/Licensing/User.pem
    Sleep    2s
    Force Restart

Force Restart
    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    Execute command in SYNCConnect    systemctl restart dccp

Start SyncConnect Command
    ${rc}=  Execute Command    systemctl start dccp    sudo=${sudo_cmd}    sudo_password=${dev_pwd}     return_stdout=False    return_rc=True
    Sleep   5  #to avoid systemctl based start/stop errors
    ${rs}=  Execute Command    systemctl status dccp    sudo=${sudo_cmd}    sudo_password=${dev_pwd}     return_stdout=True
    Run Keyword If    ${rc}==${0}    Log  SyncConnect started successfully, return code is ${rc}
    ...    ELSE    Run Keywords      Log  systemctl status : ${rs}      
    ...    AND     Log    Failed to start SyncConnect, return code is ${rc} attempting systemctl reset
    ...    AND     Execute Command   systemctl reset-failed dccp    sudo=${sudo_cmd}    sudo_password=${dev_pwd} 
    ...    AND     FAIL

Stop SyncConnect Command
    ${rc}=  Execute Command    systemctl stop dccp    sudo=${sudo_cmd}    sudo_password=${dev_pwd}     return_stdout=False    return_rc=True
    Sleep   5  #to avoid systemctl based start/stop errors
    ${rs}=  Execute Command    systemctl status dccp    sudo=${sudo_cmd}    sudo_password=${dev_pwd}     return_stdout=True
    Run Keyword If    ${rc}==${0}    Log  SyncConnect stopped successfully, return code is ${rc}
    ...    ELSE    Run Keywords      Log  systemctl status : ${rs}  
    ...    AND     Log  Failed to stop SyncConnect, return code is ${rc} attempting systemctl reset 
    ...    AND     Execute Command   systemctl reset-failed dccp    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    ...    AND     FAIL

Start SyncConnect
    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    Wait until keyword succeeds    10x    2s    Start SyncConnect Command


Stop SyncConnect
    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    Wait until keyword succeeds    10x    2s    Stop SyncConnect Command
