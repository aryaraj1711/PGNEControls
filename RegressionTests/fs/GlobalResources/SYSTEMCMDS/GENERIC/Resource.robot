*** Settings ***
Library           ../../../../Libs/DCCP_Connectivity/DccpConnectivity.py
Library           ../../../../Libs/DCCP_Connectivity/zip2tar.py
Library           ../../../../Libs/DCCP_Connectivity/Utils.py
Library           SSHLibrary    1 minute
Library           ../../../../Libs/DCCP_Connectivity/server.py

*** Variables ***
${device_ip}            192.168.100.27
#${device_port}          5683
${dev_user}       		${USER}
${dev_pwd}       		${PASSWORD}
${PROCESS_RETRY_COUNT}  ${15}
${PROCESS_RETRY_INTL}   ${2}
${FilesDir}             ${CURDIR}/../../Files
${SYNC_Location}        /home/${USERNAME}/SYNCConnect
${home_location}        /home/${USERNAME}
${sudo_cmd}             True
${outLocation}          /home/${USERNAME}/SYNCConnect/lite/out

** Keywords ***

Get Process
    [Arguments]    ${process}       ${sudo_cmd}=False       ${dev_pwd}=${EMPTY}
    ${stdout} =    Execute command    ps ax | grep ${process}       sudo=${sudo_cmd}         sudo_password=${dev_pwd}
    [Return]    ${stdout}


Get system process pid
    [Arguments]    ${process}       ${sudo_cmd}=False       ${dev_pwd}=${EMPTY}    ${isExternal}=0
    ${stdout}=    Execute Command   ps ax | grep -v grep | grep -w ${process} | awk '{print $1}'   sudo=${sudo_cmd}         sudo_password=${dev_pwd}
    ${psLog}=    Execute command     ps ax | grep -v grep | grep -w ${process}
    Log Many   ${psLog}
    [Return]    ${stdout}

Get system process VMData
    [Arguments]    ${process}       ${sudo_cmd}=False       ${dev_pwd}=${EMPTY}    ${isExternal}=0
    ${stdout}=    Execute Command   cat /proc/${process}/status | grep -i VmData | awk '{print $2}'   sudo=${sudo_cmd}         sudo_password=${dev_pwd}    return_stdout=True
    Log Many   ${psLog}
    [Return]    ${stdout}

Get listening port
    [Arguments]    ${listen_port}       ${sudo_cmd}=False       ${dev_pwd}=''
    ${stdout}=    Execute command    netstat -lnt | grep ${listen_port}    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    [Return]    ${stdout}

Get established process port
    [Arguments]    ${port}    ${process}=${EMPTY}       ${sudo_cmd}=False       ${dev_pwd}=''

    ${stdout}=    Run keyword if    "${process}"=="${EMPTY}"      Execute command   netstat -entp | grep ${port}    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    ...    ELSE    Execute command   netstat -entp | grep ${port} | grep ${process}    sudo=${sudo_cmd}    sudo_password=${dev_pwd}
    [Return]    ${stdout}

Get interface name
    [Arguments]    ${_ip}=${DEV_IP}    ${_user}=${USERNAME}    ${_pwd}=${PASSWORD}     ${_port}=${DEV_PORT}    ${_alias}=main   ${_su}=True    ${setGlobal}=${True}
    Open Connection And Log In    ${_ip}    ${_user}    ${_pwd}    ${_alias}      ${_port}
    ${check_ip}=     Run Keyword If     '${_ip}' == '${DEV_IP}'      Set Variable       ${DEV_IP}
    ...    ELSE    Set Variable      ${_ip}
    ${ret}=    Execute command    ip a |grep ${check_ip} |awk '{print $NF}'    sudo=${_su}   sudo_password=${_pwd}    return_stdout=True
    Should not be empty    ${ret}
    ${stripped}=    Strip String    ${ret}
    @{stripped}=    Split String    ${stripped}
    Run Keyword If    ${setGlobal}==${True}    Set Global Variable    ${ethname}    ${stripped}[-1]
    [Return]    ${stripped}[-1]

Add alias ip
    [Arguments]    ${aliasdev_ip}   ${aliasdev_username}    ${aliasdev_password}    ${aliasdev_port}      ${aliasdev_alias}    ${aliasdev_sudo}    ${aliasip_tobe_added}    ${alias_label}=0
    ${inface}=    Get interface name    ${aliasdev_ip}    ${aliasdev_username}    ${aliasdev_password}    ${aliasdev_port}    ${aliasdev_alias}    ${aliasdev_sudo}    ${False}
    ${aliasdev_ip}=     Set Variable If      '${aliasdev_ip}' == '${DEV_IP}'      ${DEV_IP}
    Open Connection And Log In    ${aliasdev_ip}    ${aliasdev_username}    ${aliasdev_password}    ${aliasdev_alias}    ${aliasdev_port}
    ${stdout}=    Execute command    ip a add ${aliasip_tobe_added}/24 dev ${inface} label ${inface}:${alias_label}    sudo=${aliasdev_sudo}   sudo_password=${aliasdev_password}    return_stdout=True
    [Return]    ${stdout}

Remove alias ip
    [Arguments]    ${aliasdev_ip}   ${aliasdev_username}    ${aliasdev_password}    ${aliasdev_port}     ${aliasdev_alias}    ${aliasdev_sudo}    ${alias_label}=0
    ${inface}=    Get interface name    ${aliasdev_ip}    ${aliasdev_username}    ${aliasdev_password}    ${aliasdev_port}      ${aliasdev_alias}    ${aliasdev_sudo}    ${False}
    Open Connection And Log In    ${aliasdev_ip}    ${aliasdev_username}    ${aliasdev_password}    ${aliasdev_alias}   ${aliasdev_port}
    ${stdout}=    Execute command    ip -4 addr flush label ${inface}:${alias_label}    sudo=${aliasdev_sudo}    sudo_password=${aliasdev_password}    return_stdout=True
    log    ${stdout}
    [Return]    ${stdout}

Remove all alias ip
    [Arguments]    ${aliasdev_ip}   ${aliasdev_username}    ${aliasdev_password}    ${aliasdev_port}     ${aliasdev_alias}    ${aliasdev_sudo}
    ${inface}=    Get interface name    ${aliasdev_ip}    ${aliasdev_username}    ${aliasdev_password}    ${aliasdev_port}      ${aliasdev_alias}    ${aliasdev_sudo}    ${False}
    Open Connection And Log In    ${aliasdev_ip}    ${aliasdev_username}    ${aliasdev_password}    ${aliasdev_alias}   ${aliasdev_port}
    ${stdout}=    Execute command    ip -4 addr flush label ${inface}:*    sudo=${aliasdev_sudo}    sudo_password=${aliasdev_password}    return_stdout=True
    log    ${stdout}
    [Return]    ${stdout}