*** Settings ***
Library           ../../../Libs/DCCP_Connectivity/DccpConnectivity.py
Library           ../../../Libs/DCCP_Connectivity/Utils.py
Library           SSHLibrary    1 minute
Library           ../../../Libs/DCCP_Connectivity/server.py
Library           Collections
Resource          ../Resource.robot
Resource          ../SYSTEMCMDS/${SYS_CMD_TYPE}/Resource.robot


*** Variables ***
${home_Location}        /home/${dev_user}
${PKG_TYPE_RPM}         RPM
${PROCESS_RETRY_COUNT}  ${15}
${PROCESS_RETRY_INTL}   ${2}
${FilesDir}             ${CURDIR}/../../Files
${SYNC_Location}        /home/${USERNAME}/SYNCConnect
${home_location}        /home/${USERNAME}
${sudo_cmd}             True
${outLocation}          /home/${USERNAME}/SYNCConnect/lite/out
*** Keywords ***

Get Hash of config File
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    ${configHash}=     Execute Command    sha256sum ${home_Location}/SYNCConnect/lite/out/Config.xml    sudo=${sudo_cmd}    sudo_password=${dev_pwd}     return_rc=True    return_stdout=True
    [Return]    ${configHash}[0]

Is Syncconnect Installed
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    ${rc}=    Execute Command    rpm -q SYNCConnect    return_rc=True
    Log    ${rc}
    Run Keyword if    ${rc}[1]==${0}    Return from Keyword    True
    ...    ELSE    Return From Keyword    False

Uninstall Syncconnect
    log to console    ${\n}Uninstalling...
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    ${rc}=    Execute Command    rpm -e SYNCConnect    sudo=${sudo_cmd}    sudo_password=${dev_pwd}    return_rc=True
    Log Many    Uninstall returned ${rc}
    Run Keyword If    ${rc}[1]!=${0}    log to console    ${\n}Unable to uninstall since ${rc}[0]
    ...   ELSE   log to console    Successfully Uninstalled
    Run Keyword if    ${rc}[1]==${0}    Set List Value    ${rc}    ${1}    ${True}
    ...    ELSE    Return From Keyword    Set List Value    ${rc}    ${1}    ${False}
    [Return]    ${rc}

Modify hosts file to change mosquitto ip
    Execute Command in SyncConnect    grep -F 'mosquitto.kalki.com' /etc/hosts || echo '${EXT_DEV_IP} ${SPACE} ${SPACE} mosquitto.kalki.com' | sudo tee -a /etc/hosts       1

Install syncconnect package
    [Arguments]    ${filename}
    log to console    ${\n}Installing ${filename}...
    log to console    Downloading file ${filename} to hosts ${device_ip} home directory ...
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    Modify hosts file to change mosquitto ip
    Put File    ${CURDIR}/../../../fs/InputFiles/${arch}/RPM_Package/${filename}    ${home_Location}
    ${rc}=    Execute Command    rpm -ivh ${home_Location}/${filename}    return_rc=True    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    Run Keyword if    ${rc}[1]==${0}    Set List Value    ${rc}    ${1}    ${True}
    ...    ELSE    Return From Keyword    Set List Value    ${rc}    ${1}    ${False}
    Log    Install returned ${rc}
    [Return]    ${rc}

Upgrade Syncconnect
    [Arguments]    ${filename}
    log to console    ${\n}Upgrading to ${filename}...
    log to console    Downloading file ${filename} to hosts ${device_ip} home directory ...
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    Put File    ${CURDIR}/../../../fs/InputFiles/${arch}/RPM_Package/${filename}    ${home_Location}
    ${Old_Gpc_Version_Info}=        Execute Command    ${home_Location}/SYNCConnect/lite/out/sgl.hex -D     return_rc=True
    ${Old_dccp_Version_Info}=       Execute Command    ${home_Location}/SYNCConnect/lite/out/dccp -D        return_rc=True
    ${rc}=                          Execute Command    rpm -Uvh ${home_Location}/${filename}                return_rc=True    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    ${New_Gpc_Version_Info}=        Execute Command    ${home_Location}/SYNCConnect/lite/out/sgl.hex -D     return_rc=True
    ${New_dccp_Version_Info}=       Execute Command    ${home_Location}/SYNCConnect/lite/out/dccp -D        return_rc=True
    Run Keyword if    ${rc}[1]==${0}        Set List Value    ${rc}    ${1}    ${True}
    ...    ELSE    Return From Keyword      Set List Value    ${rc}    ${1}    ${False}
    Append To List    ${rc}        ${Old_Gpc_Version_Info}[0]    ${Old_dccp_Version_Info}[0]    ${New_Gpc_Version_Info}[0]    ${New_dccp_Version_Info}[0]
    Log    Upgrade returned ${rc}
    [Return]    ${rc}

Downgrade Syncconnect
    [Arguments]    ${filename}
    log to console    ${\n}Downgrading to ${filename}...
    log to console    Downloading file ${filename} to hosts ${device_ip} home directory ...
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    Put File    ${CURDIR}/../../../fs/InputFiles/${arch}/RPM_Package/${filename}    ${home_Location}
    ${Old_Gpc_Version_Info}=        Execute Command    ${home_Location}/SYNCConnect/lite/out/sgl.hex -D     return_rc=True
    ${Old_dccp_Version_Info}=       Execute Command    ${home_Location}/SYNCConnect/lite/out/dccp -D        return_rc=True
    ${rc}=    Execute Command    rpm -Uvh --oldpackage ${home_Location}/${filename}    sudo=${sudo_cmd}    sudo_password=${dev_pwd}     return_rc=True
    ${New_Gpc_Version_Info}=        Execute Command    ${home_Location}/SYNCConnect/lite/out/sgl.hex -D     return_rc=True
    ${New_dccp_Version_Info}=       Execute Command    ${home_Location}/SYNCConnect/lite/out/dccp -D        return_rc=True

    Run Keyword if    ${rc}[1]==${0}    Set List Value    ${rc}    ${1}    ${True}
    ...    ELSE    Return From Keyword    Set List Value    ${rc}    ${1}    ${False}
    Append To List    ${rc}        ${Old_Gpc_Version_Info}[0]    ${Old_dccp_Version_Info}[0]    ${New_Gpc_Version_Info}[0]    ${New_dccp_Version_Info}[0]
    Log    Downgrade returned ${rc}
    [Return]    ${rc}

Install Syncconnect
    [Arguments]    ${filename}=${SYNCConnect_New_Release}
    ${isinstalled}=    Is Syncconnect Installed
    Run Keyword If    ${isinstalled}    Uninstall Syncconnect
    ${installation_Log}    ${installSuccess}=    Install syncconnect package    ${filename}
    Log    ${installation_Log}
    Should be true    ${installSuccess}
    [Return]    ${installSuccess}

Syncconnect Upgradation
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    Put File    ${CURDIR}/../../../fs/Files/RPM_Test_Files/Config.xml    ${home_Location}/SYNCConnect/lite/out
    ${configBeforeUpdation}=    Get Hash of config File
    ${result}=    Upgrade Syncconnect    ${SYNCConnect_New_Release}
    ${configAfterUpdation}=    Get Hash of config File
    Log    ${result}
    Append To List    ${result}    ${configBeforeUpdation}    ${configAfterUpdation}
    [Return]    ${result}


Syncconnect Downgradation
    ${configBeforeUpdation}=    Get Hash of config File
    ${result}=    Downgrade Syncconnect    ${SYNCConnect_Stable_Release}
    ${configAfterUpdation}=    Get Hash of config File
    Log    ${result}
    Append To List    ${result}    ${configBeforeUpdation}    ${configAfterUpdation}
    [Return]    ${result}


Syncconnect Uninstallation
    ${uninstallation}=    Uninstall Syncconnect
    ${isInstalled}=    Is Syncconnect Installed
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    ${syncfolder}=    Execute Command    test -d ${home_Location}/SYNCConnect/lite/out    sudo=${sudo_cmd}    sudo_password=${dev_pwd}     return_rc=True
    ${synclibfolder}=    Execute Command    test -d /usr/lib/SyncConnect_libs    sudo=${sudo_cmd}    sudo_password=${dev_pwd}     return_rc=True
    Run Keyword If    ${syncfolder}[1]!=${0} and ${synclibfolder}[1]!=${0} and not ${isInstalled}   Set List Value        ${uninstallation}    ${1}    ${True}
    ...   ELSE     Set List Value        ${uninstallation}    ${1}    ${False}
    [Return]    ${uninstallation}

Install Mosquitto
    Return From Keyword If    ${INSTALL_OTHER_APPS}!=True
    Log to Console    ${\n}Installing mosquitto...
    Execute Command  yum -y install mosquitto    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}
    ${stdout}    ${rc}=    Execute Command    command -v mosquitto    sudo=${sudo_cmd}     sudo_password=${EXT_DEV_PASSWORD}   return_stdout=True    return_rc=True
    Log to Console    ${\n}Installed mosquitto.
    Run Keyword If    ${rc}==${0}    Log    Mosquitto return status ${stdout} return code is ${rc}
    ...    ELSE    Fail    Mosquitto not found, please install mosquitto broker to continue.

Install SNMP Daemon
    Return From Keyword If    ${INSTALL_OTHER_APPS}!=True
    Log to Console    ${\n}Installing snmpd...
    Execute Command    yum install -y snmpd    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    Log to Console    ${\n}Installed snmpd.
    ${stdout}    ${rc}=    Execute Command    command -v snmpd    return_stdout=True    return_rc=True
    Run Keyword If    ${rc}==${0}    Log    snmpd return status ${stdout} return code is ${rc}
    ...    ELSE    Fail    snmpd not found, please install snmpd to continue.

UnInstall SNMP Daemon
    Log to Console    ${\n}Removing snmpd...
    Execute Command    yum remove -y snmpd    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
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

Copy Config file To SYNCConnect
    [Arguments]     ${DEV_IP1}    ${USERNAME1}    ${PASSWORD1}  ${SYNC_Location1}    ${FILE_NAME1}    ${als}=main
    Open Connection And Log In    ${DEV_IP1}    ${USERNAME1}    ${PASSWORD1}    ${als}

    Put File       ${FILE_NAME1}   ${SYNC_Location1}/lite/out/Config.xml


Check whether device restarted
    Open Connection And Log In    ${device_ip}    ${dev_user}    ${dev_pwd}
    ${oldpid}=    Get process pid    dccp
    Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x    ${PROCESS_RETRY_INTL}s
    ...    Check whether process pid has changed    dccp    ${oldpid}

Execute command in SYNCConnect
	[Arguments]    ${command}    ${host}=0
	${rc}=    Execute Command    ${command}     sudo=${sudo_cmd}      sudo_password=${dev_pwd}     return_rc=True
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
    Run Keyword If    ${rc}==${0}    Log    SyncConnect started successfully, return code is ${rc}
    ...    ELSE    Fail    Failed to start SyncConnect, return code is ${rc}.

Stop SyncConnect Command
    ${rc}=  Execute Command    systemctl stop dccp    sudo=${sudo_cmd}    sudo_password=${dev_pwd}     return_stdout=False    return_rc=True
    Run Keyword If    ${rc}==${0}    Log    SyncConnect stopped successfully, return code is ${rc}
    ...    ELSE    Fail    Failed to stop SyncConnect, return code is ${rc}.

Start SyncConnect
    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    Wait until keyword succeeds    10x    2s    Start SyncConnect Command


Stop SyncConnect
    Open Connection and Login    ${device_ip}    ${dev_user}    ${dev_pwd}    ${alias}
    Wait until keyword succeeds    10x    2s    Stop SyncConnect Command
