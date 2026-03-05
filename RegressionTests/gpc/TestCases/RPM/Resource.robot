*** Settings ***
Library           ../../../Libs/DCCP_Connectivity/DccpConnectivity.py
Library           ../../../Libs/DCCP_Connectivity/Utils.py
Library           SSHLibrary    1 minute
Library           ../../../Libs/DCCP_Connectivity/server.py
Library           Rammbock
Library           OperatingSystem
Library           CollectionsResource          ../../GlobalResources/Resource.robot


*** Variables ***
${SYNC_Location}        /home/${USERNAME}/SYNCConnect/lite/out
${home_Location}        /home/user

*** Keywords ***

Get Hash of config File
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${dev_pwd}
    ${configHash}=     Execute Command    sha256sum ${home_Location}/SYNCConnect/lite/out/Config.xml    sudo=${sudo_cmd}    sudo_password=${dev_pwd}     return_rc=True    return_stdout=True
    [Return]    ${configHash}[0]

Is Syncconnect Installed
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    ${rc}=              Execute Command    rpm -q SYNCConnect    return_rc=True
    Log    ${rc}
    Run Keyword if    ${rc}[1]==${0}    Return from Keyword    True
    ...    ELSE    Return From Keyword    False

Uninstall Syncconnect
    log to console    ${\n}UnInstalling...
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    ${rc}=    Execute Command    rpm -e SYNCConnect    sudo=${sudo_cmd}    sudo_password=${dev_pwd}    return_rc=True
    Log Many    Uninstall returned ${rc}
    Run Keyword If    ${rc}[1]!=${0}    log to console    ${\n}Unable to uninstall since ${rc}[0]
    ...   ELSE   log to console    Successfully Uninstalled
    Run Keyword if    ${rc}[1]==${0}    Set List Value    ${rc}    ${1}    ${True}
    ...    ELSE    Return From Keyword    Set List Value    ${rc}    ${1}    ${False}
    [Return]    ${rc}

Install syncconnect package
    [Arguments]    ${filename}
    log to console    ${\n}Installing...
    log to console    Downloading file ${filename} to hosts home directory ...
    Put File via SSH    ${device_ip}    ${dev_user}    ${dev_pwd}    ${CURDIR}/../../../Files/${arch}/RPM_Package/${filename}    ${home_Location}
    Open Connection And Log In     ${device_ip}    ${dev_user}    ${dev_pwd}
    ${rc}=    Execute Command    rpm -ivh ${home_Location}/${filename}    sudo=${sudo_cmd}    sudo_password=${dev_pwd}     return_rc=True
    Run Keyword if    ${rc}[1]==${0}    Set List Value    ${rc}    ${1}    ${True}
    ...    ELSE    Return From Keyword    Set List Value    ${rc}    ${1}    ${False}
    Log    Install returned ${rc}
    [Return]    ${rc}

Upgrade Syncconnect
    [Arguments]    ${filename}
    log to console    ${\n}Upgrading...
    log to console    Downloading file ${filename} to hosts home directory ...
    Put File via SSH    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${CURDIR}/../../Files/RPMS/${filename}    ${home_Location}
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ${rc}=    Execute Command    rpm -Uvh ${home_Location}/${filename}    sudo=${sudo_cmd}    sudo_password=${PASSWORD}     return_rc=True
    Run Keyword if    ${rc}[1]==${0}    Set List Value    ${rc}    ${1}    ${True}
    ...    ELSE    Return From Keyword    Set List Value    ${rc}    ${1}    ${False}
    Log    Install returned ${rc}
    [Return]    ${rc}

Downgrade Syncconnect
    [Arguments]    ${filename}
    log to console    ${\n}Downgrading...
    #log to console    Downloading file ${filename} to hosts home directory ...
    #Put File via SSH    ${DEV_IP}    ${USERNAME}    ${USER_PASSWORD}    ${CURDIR}/../../Files/RPMS/${filename}    ${home_Location}
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${USER_PASSWORD}
    ${rc}=    Execute Command    rpm -Uvh --oldpackage ${home_Location}/${filename}    sudo=${sudo_cmd}    sudo_password=${USER_PASSWORD}     return_rc=True
    Run Keyword if    ${rc}[1]==${0}    Set List Value    ${rc}    ${1}    ${True}
    ...    ELSE    Return From Keyword    Set List Value    ${rc}    ${1}    ${False}
    Log    Install returned ${rc}
    [Return]    ${rc}

Install Syncconnect
    ${isinstalled}=    Is Syncconnect Installed
    Run Keyword If    ${isinstalled}    Uninstall Syncconnect
    ${Installation_rc}=    Install syncconnect package    SYNCConnect.rpm
    Log    ${Installation_rc}
    [Return]    ${Installation_rc}

Syncconnect Upgradation
    Put File via SSH    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${CURDIR}/../../Files/RPMS/Config.xml    ${home_Location}/SYNCConnect/lite/out
    ${configBeforeUpdation}=    Get Hash of config File
    ${result}=    Upgrade Syncconnect    SYNCConnect-upgrade.rpm
    ${configAfterUpdation}=    Get Hash of config File
    Log    ${result}
    Append To List    ${result}    ${configBeforeUpdation}    ${configAfterUpdation}
    [Return]    ${result}

    #${gpcHash}=    Execute Command    sha256sum ${home_Location}/SYNCConnect/lite/out/sgl.hex    sudo=${sudo_cmd}    sudo_password=${PASSWORD}     return_rc=True    return_stdout=True
    #${dccphash}=     Execute Command    sha256sum ${home_Location}/SYNCConnect/lite/out/dccp    sudo=${sudo_cmd}    sudo_password=${PASSWORD}     return_rc=True    return_stdout=True
    #${confighash}=     Execute Command    sha256sum ${home_Location}/SYNCConnect/lite/out/Config.xml    sudo=${sudo_cmd}    sudo_password=${PASSWORD}     return_rc=True    return_stdout=True

Syncconnect Downgradation
    ${configBeforeUpdation}=    Get Hash of config File
    ${result}=    Downgrade Syncconnect    SYNCConnect.rpm
    ${configAfterUpdation}=    Get Hash of config File
    Log    ${result}
    Append To List    ${result}    ${configBeforeUpdation}    ${configAfterUpdation}
    [Return]    ${result}


Syncconnect Uninstallation
    ${uninstallation}=    Uninstall Syncconnect
    ${isInstalled}=    Is Syncconnect Installed
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${USER_PASSWORD}
    ${syncfolder}=    Execute Command    test -d ${home_Location}/SYNCConnect/lite/out    sudo=${sudo_cmd}    sudo_password=${USER_PASSWORD}     return_rc=True
    ${synclibfolder}=    Execute Command    test -d /usr/lib/SyncConnect_libs    sudo=${sudo_cmd}    sudo_password=${USER_PASSWORD}     return_rc=True
    Run Keyword If    ${syncfolder}[1]!=${0} and ${synclibfolder}[1]!=${0} and not ${isInstalled}   Set List Value        ${uninstallation}    ${1}    ${True}
    ...   ELSE     Set List Value        ${uninstallation}    ${1}    ${False}
    [Return]    ${uninstallation}

Install Mosquitto
    Execute Command  apt-get -y install mosquitto:i386    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    ${stdout}    ${rc}=    Execute Command    command -v mosquitto    return_stdout=True    return_rc=True
    Run Keyword If    ${rc}==${0}    Log    Mosquitto return status ${stdout} return code is ${rc}
    ...    ELSE    Fail    Mosquitto not found, please install mosquitto broker to continue.




