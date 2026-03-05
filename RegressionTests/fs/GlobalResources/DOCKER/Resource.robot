*** Settings ***
Library           ../../../Libs/DCCP_Connectivity/DccpConnectivity.py
Library           ../../../Libs/DCCP_Connectivity/zip2tar.py
Library           ../../../Libs/DCCP_Connectivity/Utils.py
Library           SSHLibrary    1 minute
Library           OperatingSystem
Library           ../../../Libs/DCCP_Connectivity/server.py
Resource          ../Resource.robot
Resource          ../SYSTEMCMDS/${SYS_CMD_TYPE}/Resource.robot

*** Variables ***
${device_ip}            192.168.100.27
${PORT}                 5683
${dev_user}       		user
${dev_pwd}       		kalki
${PROCESS_RETRY_COUNT}  ${15}
${PROCESS_RETRY_INTL}   ${2}
${FilesDir}             ${CURDIR}/../../Files
# ${SYNC_Location}        /home/${USERNAME}
${SYNC_Location}        /root/SYNCConnect
${home_location}        /home/${USERNAME}
${sudo_cmd}             True
${outLocation}          /root/SYNCConnect/lite/out
*** Keywords ***

Check for architecture in dpkg
    ${dpkg_arch}=     Set Variable if
    ...    "${arch}"=="x86"    i386
    ...    "${arch}"=="arm"    armhf

    ${architectures}=    Execute Command    dpkg --print-architecture ; dpkg --print-foreign-architectures    return_stdout=True
    ${match}=    Get Lines Containing String    ${architectures}    ${dpkg_arch}
    Run Keyword if    "${match}"=="${EMPTY}"    Execute Command    dpkg --add-architecture ${dpkg_arch};apt-get update    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    [Return]    ${dpkg_arch}

Install Syncconnect
	Log       Installing syncconnect on ${device_ip}
	Install Docker package
    Check sudo list sanity
    Check KalkiData hash matches in header file

Install Mosquitto
    Return From Keyword If    ${INSTALL_OTHER_APPS}!=True
    Log to Console    ${\n}Installing mosquitto...
    ${dpkg_arch}=    Check for architecture in dpkg
    Execute Command  apt-get -y install mosquitto:${dpkg_arch}    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}
    Log to Console    ${\n}Installed mosquitto.
    ${stdout}    ${rc}=    Execute Command    command -v mosquitto    return_stdout=True    return_rc=True
    Run Keyword If    ${rc}==${0}    Log    Mosquitto return status ${stdout} return code is ${rc}
    ...    ELSE    Fail    Mosquitto not found, please install mosquitto broker to continue.

Uninstall Syncconnect
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    ${output}=    Execute Command   sh -c 'cd SyncConnectDocker; docker-compose down --volumes'     True   ${PASSWORD}

Install SNMP Daemon
    Log    Not applicable for docker
    # Log to Console    ${\n}Installing snmpd...
    # Execute Command    apt-get install -y snmpd    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    # Log to Console    ${\n}Installed snmpd.
    # ${stdout}    ${rc}=    Execute Command    command -v snmpd    sudo=${sudo_cmd}    sudo_password=${dev_pwd}    return_stdout=True    return_rc=True
    # Run Keyword If    ${rc}==${0}    Log    snmpd return status ${stdout} return code is ${rc}
    # ...    ELSE    Fail    snmpd not found, please install snmpd to continue.

UnInstall SNMP Daemon
    Log    Not applicable for docker

Modify hosts file to change mosquitto ip
    Execute Command in SyncConnect    grep -F 'mosquitto.kalki.com' /etc/hosts || echo '${EXT_DEV_IP} ${SPACE} ${SPACE} mosquitto.kalki.com' | sudo tee -a /etc/hosts       1

Install Docker package
    ${status}   ${value}=   Run Keyword And Ignore Error   OperatingSystem.File Should Exist    ${InputFilesDir}/${arch}/DOCKER_Package/SyncConnectDocker.tar.gz
    Log  status is ${status}
    Run Keyword If   '${status}'=='FAIL'      Fatal Error   Docker tarball image not found
    Open Connection and Login    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    Modify hosts file to change mosquitto ip
    ${message1}=    Put File    ${InputFilesDir}/${arch}/DOCKER_Package/SyncConnectDocker.tar.gz    destination=/home/${USERNAME}

    # Down both debug and production containers if any.
    ${output}=    Execute Command   sh -c 'cd SyncConnectDocker; docker-compose down --volumes'     True   ${PASSWORD}
    ${output}=    Execute Command   rm -rf SyncConnectDocker

    Execute Command    docker system prune -f    True   ${PASSWORD}
    Execute Command    rm -rf /tmp/_MEI*    sudo=True    sudo_password=${PASSWORD}

    # Up production container
    ${message2}=    Execute Command    tar -xvf SyncConnectDocker.tar.gz
    ${output}=    Execute Command    sh -c 'cd SyncConnectDocker; docker-compose up -d --build'    True   ${PASSWORD}

    # Wait for startup
    Sleep    5s

Check sudo list sanity
    # See if custom sudoers list syntax is valid
    [Tags]    package_docker
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    ${stdout}    ${rc}=    Execute Command   sh -c 'docker exec syncconnectdocker_syncconnect_1 sudo true'    sudo=${sudo_cmd}    sudo_password=${PASSWORD}    return_stdout=True    return_rc=True
    Should Be Equal    ${rc}    ${0}


Check KalkiData hash matches in header file
    [Tags]    package_docker
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    ${stdout}    ${rc}=    Execute Command   sh -c 'docker exec syncconnectdocker_syncconnect_1 sha256sum /usr/sbin/KalkiData'    sudo=${sudo_cmd}    sudo_password=${PASSWORD}    return_stdout=True    return_rc=True
    Should Contain    ${stdout}    e249459fb91b8eb375ff4bbde3bd5e48c3c4c7d4688458b2de471c870469d10f


Check and Install Mosquitto
    [Arguments]    ${dev_ip}=${EXT_DEV_IP}    ${dev_username}=${EXT_DEV_USERNAME}    ${dev_password}=${EXT_DEV_PASSWORD}      ${alias_name}=${alias_external}
    Return From Keyword If    ${INSTALL_OTHER_APPS}!=True
    #Run Keyword If    ${MOSQUITTO_ALREADY_SETUP}    Return From Keyword
    Open Connection And Log In    ${dev_ip}    ${dev_username}    ${dev_password}   ${alias_name}   ${EXT_DEV_PORT}
    ${rc}=    Execute Command    systemctl status mosquitto   return_stdout=False    return_rc=True
    Run Keyword If    ${rc}==${3}     Run Keywords    Execute Command    systemctl start mosquitto    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}
    ...    AND    Return From Keyword
    ...    ELSE IF   ${rc}==${4}    Install Mosquitto


Setup And Run Mosquitto
    [Arguments]    ${dev_ip}=${EXT_DEV_IP}    ${dev_username}=${EXT_DEV_USERNAME}    ${dev_password}=${EXT_DEV_PASSWORD}    ${alias_name}=${alias_external}       ${secure}=${0}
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

Get File from SYNCConnect
    [Arguments]    ${source_path}    ${dest_path}
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    Execute command    rm -rf /home/${USERNAME}/tmpPath    return_rc=True
    ${rc}=    Execute command    mkdir /home/${USERNAME}/tmpPath    return_rc=True
    Should Be Equal    ${rc}[1]    ${0}
    ${rc}=    Execute command    docker cp syncconnectdocker_syncconnect_1:${source_path} /home/${USERNAME}/tmpPath/tmpfile    return_rc=True
    Should Be Equal    ${rc}[1]    ${0}
    SSHLibrary.Get File    /home/${USERNAME}/tmpPath/tmpfile    ${dest_path}
    Should Be Equal    ${rc}[1]    ${0}

Get Directory from SYNCConnect
    [Arguments]    ${source_path}    ${dest_path}
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    Execute command    rm -rf /home/${USERNAME}/tmpPath    return_rc=True
    ${rc}=    Execute command    mkdir /home/${USERNAME}/tmpPath    return_rc=True
    Should Be Equal    ${rc}[1]    ${0}
    ${rc}=    Execute command    docker cp syncconnectdocker_syncconnect_1:${source_path} /home/${USERNAME}/tmpPath/copydir    return_rc=True
    Should Be Equal    ${rc}[1]    ${0}
    SSHLibrary.Get Directory    /home/${USERNAME}/tmpPath/copydir    ${dest_path}
    Should Be Equal    ${rc}[1]    ${0}

Execute command in SYNCConnect
    [Arguments]    ${command}    ${host}=0
    ${rc}=   Run Keyword If    ${host}==${0}    Execute command    docker exec -t syncconnectdocker_syncconnect_1 /bin/bash -c \"${command}\"     sudo=${sudo_cmd}      sudo_password=${dev_pwd}     return_rc=True
    ...    ELSE    Execute Command    ${command}     sudo=${sudo_cmd}      sudo_password=${dev_pwd}     return_rc=True
    Should Be Equal    ${rc}[1]    ${0}

Copy Config file To SYNCConnect
    [Arguments]     ${DEV_IP1}    ${USERNAME1}    ${PASSWORD1}  ${SYNC_Location1}    ${FILE_NAME1}    ${als}=main
    Open Connection And Log In    ${DEV_IP1}    ${USERNAME1}    ${PASSWORD1}    ${als}
    Put File       ${FILE_NAME1}   ${home_location}/Config.xml
    Execute command    docker cp ${home_location}/Config.xml syncconnectdocker_syncconnect_1:${SYNC_Location1}/lite/out/Config.xml

Check whether device restarted
    Open Connection And Log In    ${device_ip}    ${dev_user}    ${dev_pwd}
    ${oldpid}=    Get process pid    dccp
    Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x    ${PROCESS_RETRY_INTL}s
    ...    Check whether process pid has changed    dccp    ${oldpid}

Get process pid
    [Arguments]    ${process}    ${isExternal}=0
    ${stdout}=    Get system process pid   ${process}    isExternal=${isExternal}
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
    Put File    ${CURDIR}/../../Files/LicFiles/User_CONNM01KA1904000016.pem    /home/${USERNAME}/SyncConnectDocker/User_CONNM01KA1904000016.pem
    Sleep    2s
    ${output}=    Execute command    docker cp /home/${USERNAME}/SyncConnectDocker/User_CONNM01KA1904000016.pem syncconnectdocker_syncconnect_1:/root/SYNCConnect/Licensing/User.pem    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Force Restart

Remove trust store from device
    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    Execute command in SYNCConnect    rm -f /root/SYNCConnect/Licensing/User.pem
    Sleep    2s
    Force Restart

Force Restart
    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    Execute command in SYNCConnect    reboot

Stop SyncConnect
    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    Execute Command    docker kill syncconnectdocker_syncconnect_1    sudo=${dev_pwd}

Start SyncConnect
    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    Execute Command    docker start syncconnectdocker_syncconnect_1   sudo=${dev_pwd}
