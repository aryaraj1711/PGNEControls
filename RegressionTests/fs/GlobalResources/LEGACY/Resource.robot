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
${PORT}                 5683
${dev_user}       		user
${dev_pwd}       		kalki
${PROCESS_RETRY_COUNT}  ${25}
${PROCESS_RETRY_INTL}   ${3}
${FilesDir}             ${CURDIR}/../../Files
${SYNC_Location}        /home
${home_location}        /home
${sudo_cmd}             False
${outLocation}          /home/lite/out
*** Keywords ***

Is Syncconnect Installed
	Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    ${passed}=     Run Keyword And Return Status   Check whether firmware is running
    [Return]    ${passed}

Uninstall Syncconnect
	Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    Log to console       ${\n}Uninstalling syncconnect from ${device_ip}
    ${rc}=    Execute Command    ACCEPTALL=1 dpkg --purge syncconnect     sudo=${sudo_cmd}    sudo_password=${dev_pwd}    return_rc=True
    Should be equal    ${rc}[1]    ${0}
    ${rc}=    Execute Command    systemctl stop snmpd     sudo=${sudo_cmd}    sudo_password=${dev_pwd}    return_rc=True
    Should be equal    ${rc}[1]    ${0}
    [Return]    ${rc}

Install Syncconnect
	Log to console       ${\n}Installing syncconnect on ${device_ip}
    Update DCCP Bundle
	Update GPC Bundle
    Restart Device

Install SNMP Daemon
    Fail    SNMP Daemon ont running. Cannot install SNMP Daemon.

UnInstall SNMP Daemon
    Log    Not applicable for docker

Check and Install Mosquitto
    [Arguments]    ${dev_ip}=${EXT_DEV_IP}    ${dev_username}=${EXT_DEV_USERNAME}    ${dev_password}=${EXT_DEV_PASSWORD}    ${alias_name}=${alias_external}   ${sudo}=${EXT_DEV_SUDO}
    Return From Keyword If    ${INSTALL_OTHER_APPS}!=True
    #Run Keyword If    ${MOSQUITTO_ALREADY_SETUP}    Return From Keyword
    Open Connection And Log In    ${dev_ip}    ${dev_username}    ${dev_password}   ${alias_name}   ${EXT_DEV_PORT}
    ${rc}=    Execute Command    systemctl status mosquitto   return_stdout=False    return_rc=True
    Run Keyword If    ${rc}==${3}     Run Keywords    Execute Command    systemctl start mosquitto    sudo=${sudo}    sudo_password=${EXT_DEV_PASSWORD}
    ...    AND    Return From Keyword
    ...    ELSE IF   ${rc}==${4}    Install Mosquitto

Setup And Run Mosquitto
    [Arguments]    ${dev_ip}=${EXT_DEV_IP}    ${dev_username}=${EXT_DEV_USERNAME}    ${dev_password}=${EXT_DEV_PASSWORD}    ${alias_name}=${alias_external}       ${secure}=${0}
    Return From Keyword If    ${INSTALL_OTHER_APPS}!=True
    Return from Keyword if    "${alias_name}"=="main" and ${MOSQUITTO_ALREADY_SETUP}
    Return from Keyword if    "${alias_name}"=="standby" and ${MOSQUITTO_ALREADY_SETUP_STANDBY}
    Open Connection And Log In    ${dev_ip}    ${dev_username}    ${dev_password}   ${alias_name}   ${EXT_DEV_PORT}
    Execute Command    mkdir -p /home/${EXT_DEV_USERNAME}/mosquittoconf && chmod -R 755 /home/${EXT_DEV_USERNAME}/mosquittoconf
    Execute Command    mkdir -p /etc/mosquitto/{ca_certificates,certs,conf.d} && chmod -R 755 /etc/mosquitto/{ca_certificates,certs,conf.d}    sudo=${sudo}    sudo_password=${EXT_DEV_PASSWORD}
    IF  ${secure} != ${0}
        Put File    ${FilesDir}/custom_mosquitto_secure.conf    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/custom_mosquitto.conf
        Put File    ${FilesDir}/pw    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/pw
        Execute Command    cp /home/${EXT_DEV_USERNAME}/mosquittoconf/pw /etc/mosquitto/conf.d/    sudo=${sudo}    sudo_password=${EXT_DEV_PASSWORD}
    ELSE
        Put File    ${FilesDir}/custom_mosquitto.conf    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/custom_mosquitto.conf
    END
    Put File    ${FilesDir}/mosquitto.conf    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/
    Put File    ${FilesDir}/ca.crt    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/
    Put File    ${FilesDir}/ca.key    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/
    Put File    ${FilesDir}/server.crt    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/
    Put File    ${FilesDir}/server.key    destination=/home/${EXT_DEV_USERNAME}/mosquittoconf/
    Execute Command    cp /home/${EXT_DEV_USERNAME}/mosquittoconf/{ca.crt,ca.key} /etc/mosquitto/ca_certificates/    sudo=${sudo}    sudo_password=${EXT_DEV_PASSWORD}
    Execute Command    cp /home/${EXT_DEV_USERNAME}/mosquittoconf/{server.crt,server.key} /etc/mosquitto/certs/    sudo=${sudo}    sudo_password=${EXT_DEV_PASSWORD}
    Execute Command    cp /home/${EXT_DEV_USERNAME}/mosquittoconf/custom_mosquitto.conf /etc/mosquitto/conf.d/    sudo=${sudo}    sudo_password=${EXT_DEV_PASSWORD}
    Execute Command    cp /home/${EXT_DEV_USERNAME}/mosquittoconf/mosquitto.conf /etc/mosquitto/mosquitto.conf    sudo=${sudo}    sudo_password=${EXT_DEV_PASSWORD}
    # ${rc}=    Execute Command    /etc/init.d/mosquitto stop    sudo=${sudo}    sudo_password=${EXT_DEV_PASSWORD}    return_stdout=False    return_rc=True
    ${rc}=    Execute Command    systemctl stop mosquitto    sudo=${sudo}    sudo_password=${EXT_DEV_PASSWORD}    return_stdout=False    return_rc=True
    Sleep    2s
    ${rc}=    Execute Command    systemctl start mosquitto    sudo=${sudo}    sudo_password=${EXT_DEV_PASSWORD}    return_stdout=False    return_rc=True
    Run Keyword If    ${rc}==${0}    Log    Mosquitto started successfully.
    ...    ELSE    Fail    Mosquitto broker failed to start
    # Check whether process port listening    mosquitto    8883      1
    ${pid}=    Wait until keyword succeeds    15x     1s    Get process pid    mosquitto    ${1}
    Wait until keyword succeeds    15x     1s    Check for port in netstat    8883
    Log    mosquitto running.
    Run Keyword if    "${alias_name}"=="main"    Set Global Variable    ${MOSQUITTO_ALREADY_SETUP}    True
    ...    ELSE    Set Global Variable    ${MOSQUITTO_ALREADY_SETUP_STANDBY}    True

Install Mosquitto
    Return From Keyword If    ${INSTALL_OTHER_APPS}!=True
    Log to Console    ${\n}Installing mosquitto...
    ${dpkg_arch}=    Check for architecture in dpkg
    Execute Command  apt-get -y install mosquitto:${dpkg_arch}    sudo=${EXT_DEV_SUDO}    sudo_password=${EXT_DEV_PASSWORD}
    Log to Console    ${\n}Installed mosquitto.
    ${stdout}    ${rc}=    Execute Command    command -v mosquitto    return_stdout=True    return_rc=True
    Run Keyword If    ${rc}==${0}    Log    Mosquitto return status ${stdout} return code is ${rc}
    ...    ELSE    Fail    Mosquitto not found, please install mosquitto broker to continue.

Set DNS
    [Arguments]    ${dns_json_payload}
    DCCP Connect    ${device_ip}    ${PORT}
    &{data}=    Evaluate     json.loads($dns_json_payload)    json
    &{retData}=    Put Data    6    &{data}
    Should Be Equal    ${retData}[RC]    ${0}
    [Teardown]    DCCP Disconnect

Copy Config file To SYNCConnect
    [Arguments]     ${DEV_IP1}    ${USERNAME1}    ${PASSWORD1}  ${SYNC_Location1}    ${FILE_NAME1}    ${als}=main
    Open Connection And Log In    ${DEV_IP1}    ${USERNAME1}    ${PASSWORD1}    ${als}
    Put File       ${FILE_NAME1}   ${SYNC_Location1}/lite/out/Config.xml


Check whether device restarted
    Open Connection And Log In    ${device_ip}    ${dev_user}    ${dev_pwd}
    ${msg} =    PingOffTest    ${90}    ${device_ip}
    Close All Connections
    ${msg} =    PingTest    ${90}    ${device_ip}
    Sleep    5s
    Check whether process port listening    dccp    port=1081

Execute command in SYNCConnect
	[Arguments]    ${command}
	${rc}=    Execute Command    ${command}     return_rc=True
	Should Be Equal    ${rc}[1]    ${0}

Get File from SYNCConnect
    [Arguments]    ${source_path}    ${dest_path}
    SSHLibrary.Get File    ${source_path}    ${dest_path}

Get Directory from SYNCConnect
    [Arguments]    ${source_path}    ${dest_path}
    SSHLibrary.Get Directory    ${source_path}    ${dest_path}

Get process pid
    [Arguments]    ${process}    ${isExternal}=${0}
    ${stdout}=    Get system process pid       process=${process}    isExternal=${isExternal}
    Should not be empty    ${stdout}
    [Return]    ${stdout}

Log communication log
    [Arguments]   ${d_IP}    ${d_port}
	log    Logging not suported in SYNC2000


Download trust store to device
    Put File    ${CURDIR}/../../Files/LicFiles/User_CONNM01KA1904000016.pem   /etc/Licensing/User.pem
    Sleep    2s
    Restart Device

Remove trust store from device
    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    Execute command in SYNCConnect    rm -f /etc/Licensing/User.pem
    Sleep    2s
    Restart Device