*** Settings ***
Library                 SSHLibrary
Library                 Collections
Library                 RequestsLibrary
Library                 JSONLibrary
Library                 OperatingSystem
Library                 Process
Library                 String

*** Variables ***
${kiosimpswd}                ${EXT_DEV_PASSWORD}
${kiosimuser}                ${EXT_DEV_USERNAME}
${kiosimpath}                SyncProxy/Files/kiosim
${kiosimname}                kioSimulator
${kiosimsudo}                true
${kioconfcrt}                alice_ca.pem
${kioconfkey}                alice.key
${kiosimpathexternal}        /home/${kiosimuser}

${self_chno}                4001
${kiosimextprt}             4444
# ${kiosimdstprt}             4059
${ipaddressstr}             127.0.0.1
${ipaddressdst}             0x7f000001

${metersimpath}             ${LibsDir}/SyncProxy/
${metersimpathext}          /home/${kiosimuser}

*** Keywords ***
transfer kio simulator to external system
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   1
    ${simsha256sim}=    OS.Run And Return Rc And Output    sha256sum ${kiosimpath}/${kiosimname} | awk '{ print $1 }'
    ${simsha256crt}=    OS.Run And Return Rc And Output    sha256sum ${kiosimpath}/conf/${kioconfcrt} | awk '{ print $1 }'
    ${simsha256key}=    OS.Run And Return Rc And Output    sha256sum ${kiosimpath}/conf/${kioconfkey} | awk '{ print $1 }'
    ${simsha256simext}=    Execute command    sha256sum ${kiosimpathexternal}/kiosim/${kiosimname} | awk '{ print $1 }'    sudo=${kiosimsudo}    sudo_password=${kiosimpswd}    return_stdout=true
    ${simsha256crtext}=    Execute command    sha256sum ${kiosimpathexternal}/kiosim/conf/${kioconfcrt} | awk '{ print $1 }'    sudo=${kiosimsudo}    sudo_password=${kiosimpswd}    return_stdout=true
    ${simsha256keyext}=    Execute command    sha256sum ${kiosimpathexternal}/kiosim/conf/${kioconfkey} | awk '{ print $1 }'    sudo=${kiosimsudo}    sudo_password=${kiosimpswd}    return_stdout=true
    ${strlensim}=    Get Length    ${simsha256simext}
    ${strlencrt}=    Get Length    ${simsha256crtext}
    ${strlenkry}=    Get Length    ${simsha256keyext}
    Run Keyword If  ${strlensim} == ${0} or ${strlencrt} == ${0} or ${strlenkry} == ${0}
    ...   Run Keywords  Put Directory   ${kiosimpath}   ${kiosimpathexternal}
    ...   AND  Put Directory   ${kiosimpath}/conf   ${kiosimpathexternal}/kiosim/  
    Run Keyword If  ${strlensim} != ${0} or ${strlencrt} != ${0} or ${strlenkry} != ${0}   
    ...   Run Keyword If  '${simsha256sim[1]}' != '${simsha256simext}' or '${simsha256crt[1]}' != '${simsha256crtext}' or '${simsha256key[1]}' != '${simsha256keyext}'
    ...   Run Keywords  Put Directory   ${kiosimpath}   ${kiosimpathexternal}
    ...   AND  Put Directory   ${kiosimpath}/conf   ${kiosimpathexternal}/kiosim/
    Close Connection

transfer metersim to external system
    [Arguments]  ${metersimname}
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   1
    ${simsha256sim}=    OS.Run And Return Rc And Output    sha256sum ${metersimpath}/${metersimname} | awk '{ print $1 }'
    ${simsha256simext}=    Execute command    sha256sum ${metersimpathext}/${metersimname} | awk '{ print $1 }'    sudo=${kiosimsudo}    sudo_password=${kiosimpswd}    return_stdout=true
    ${strlensim}=    Get Length    ${simsha256simext}
    Run Keyword If  ${strlensim} == ${0}  
    ...  Put File   ${metersimpath}/${metersimname}   ${metersimpathext}/${metersimname}
    Run Keyword If  ${strlensim} != ${0}  Run Keyword If  '${simsha256sim[1]}' != '${simsha256simext}'
    ...  Put File   ${metersimpath}/${metersimname}   ${metersimpathext}/${metersimname}
    Close Connection

start kiosim
    stop kiosim
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   1
    Start command    ${kiosimpathexternal}/kiosim/${kiosimname}    sudo=${kiosimsudo}    sudo_password=${kiosimpswd}
    Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x     ${PROCESS_RETRY_INTL}s    Check for port in netstat   443

stop kiosim
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   1
    ${simstoprc}=    Execute command    pkill ${kiosimname}   sudo=${kiosimsudo}    sudo_password=${kiosimpswd}    return_rc=true
    Close Connection

configure kiosom for inbound channels
    [Arguments]  ${kiosimdstprt}
    Configure simulator for Inbound channels   ${kiosimextprt}   ${ipaddressstr}   ${kiosimdstprt}   wsSync=true

configure kiosom for outbound channels
    [Arguments]  ${kiosimdstprt}
    Configure simulator for Outbound channels  ${kiosimextprt}   ${ipaddressstr}   ${kiosimdstprt}   wsSync=true

start meter simulator
    [Arguments]  ${metersimname}  ${metersimipaddr}  ${metersimport}
    stop meter simulator  ${metersimname}  ${metersimipaddr}  ${metersimport}
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   1
    start command   python3 ${metersimpathext}/${metersimname} ${metersimipaddr} ${metersimport}

start meter simulator docker
    [Arguments]  ${metersimname}  ${metersimipaddr}  ${metersimport}
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   1
    stop meter simulator docker
    Execute command    docker run -d --network host meterserversim:V1    sudo=${EXT_DEV_USERNAME}    sudo_password=${EXT_DEV_PASSWORD}

stop meter simulator docker
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    1
    ${container_id}=   Execute command    docker ps | grep meterserversim:V1 | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    sudo=${EXT_DEV_USERNAME}    sudo_password=${EXT_DEV_PASSWORD}
    Execute command    docker container rm ${container_id}     sudo=${EXT_DEV_USERNAME}    sudo_password=${EXT_DEV_PASSWORD}
stop meter simulator
    [Arguments]  ${metersimname}  ${metersimipaddr}  ${metersimport}
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   1
    ${metersimpid}=   Execute command   pgrep -f "python3 ${metersimpathext}/${metersimname} ${metersimipaddr} ${metersimport}"   return_stdout=true
    ${metersimstoprc}=   Execute command   kill -9 ${metersimpid}

check for connection status in netstat
    [Arguments]   ${state}
    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}   0
    ${connlist}=   Execute command    netstat -antp | grep ${state}   sudo=${kiosimsudo}    sudo_password=${kiosimpswd}    return_stdout=true
    Should Be Empty  ${connlist}

check for file descriptor leak
    [Arguments]   ${fdtype}
    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}   0
    ${pidapp}=    Execute command    pgrep -f "./kioApp -c /etc/kioconfig/configuration/syncProxyConfig.xml"    return_stdout=true
    ${fdlist}=    Execute command    lsof -p ${pidapp} | grep ${fdtype} | wc -l    sudo=${kiosimsudo}   sudo_password=${kiosimpswd}    return_stdout=true
    [Return]   ${fdlist}

convert ip address to hex
    [arguments]  ${ip_address}
    ${ip_parts}  Split String    ${ip_address}    .
    ${hex_ip}    Set Variable    0x
    FOR     ${part}    IN    @{ip_parts}
            ${hex_part}    Evaluate    hex(int('${part}'))[2:]
            IF  int('${part}') <= 15
                ${hex_part}  Set Variable  0${hex_part}
            END  
            ${hex_ip}      Set Variable     ${hex_ip}${hex_part}
    END
    [return]  ${hex_ip}

check whether proxy connection established
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   1
    ${filter}=  Execute Command   sh -c 'netstat -entp | grep ${kiosimname} | grep 443'  sudo=true  sudo_password=${EXT_DEV_PASSWORD}  return_rc=false  return_stdout=true
    Should Not Be Empty  ${filter}

Get ip Address message
    [arguments]  ${msg} 
    ${ip_hex} =    Get Substring    ${msg}    1    9    # Extract 8 bytes starting from index 1 (skipping first nibble)
    ${ip_bytes} =    Convert To Bytes    ${ip_hex}    hex    # Convert hex string to bytes
    ${ip_parts} =    Create List    ${ip_bytes}[0:1]    ${ip_bytes}[1:2]    ${ip_bytes}[2:3]    ${ip_bytes}[3:4]
    ${ip_address} =    Evaluate    ".".join(str(int.from_bytes(b, byteorder='big')) for b in ${ip_parts})
    Log    IP Address: ${ip_address}
    [return]  ${ip_address}
Extract Data and Convert to String
    [arguments]  ${msg}
    ${length_hex} =    Get Substring    ${msg}    15    19    # Extract the length indicator (0013)
    ${length_dec} =    Convert To Integer    ${length_hex}    base=16    # Convert hexadecimal length to decimal
    ${length_dec} =    Evaluate  ${length_dec *2}+19
    ${data_hex} =    Get Substring    ${msg}    19    ${length_dec}    # Extract data based on length indicator
    ${data_string} =    Evaluate    bytes.fromhex($data_hex).decode('utf-8')
    Log    Extracted Data: ${data_string}
    [return]  ${data_string}