*** Settings ***
Library                         Rammbock
Library                         Collections
Resource                        ../../GlobalResources/Resource.robot
Library                         RequestsLibrary
Library                         JSONLibrary
Library                         ../../../Libs/Database_Utils/database_utils.py
Library                         ../../../Libs/Custom_Requests.py

*** Variables ***
${KIO_Simulator_IP}             ${EXT_DEV_IP}
${KIO_Simulator_USER}           ${EXT_DEV_USERNAME}
${KIO_Simulator_PWD}            ${EXT_DEV_PASSWORD}
${KIO_Simulator_Path}           /home/${EXT_DEV_USERNAME}/
${KIO_Simulator_binary}         kioSimulator
${KIO_Simulator_binary_445}     KioSim2
${KIO_Simulator_sudo}           True
${timeout}                      100
${Base_URL}                     https://${KIO_Simulator_IP}:443

${OCSP_Simulator_IP}            ${EXT_DEV_IP}
${OCSP_Simulator_USER}          ${EXT_DEV_USERNAME}
${OCSP_Simulator_PWD}           ${EXT_DEV_PASSWORD}
${OCSP_Simulator_Path}          /home/${EXT_DEV_USERNAME}/
${OCSP_Simulator_binary}        ocspForwarder
${OCSP_Simulator_sudo}          True
${ocsp_sim_port}                61000
${ocsp_server_base_url}         http://${OCSP_Simulator_IP}:${ocsp_sim_port}

*** Keywords ***
Start KIO Simulator
    Stop KIO Simulator
    Open Connection And Log In    ${KIO_Simulator_IP}    ${KIO_Simulator_USER}    ${KIO_Simulator_PWD}    ${alias_external}
    Execute command    docker run -d --rm --name ${kiosim_name} --network host ${kiosim_image_name}    sudo=${KIO_Simulator_sudo}    sudo_password=${KIO_Simulator_PWD}

Stop KIO Simulator
    Open Connection And Log In    ${KIO_Simulator_IP}    ${KIO_Simulator_USER}    ${KIO_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a | grep ${kiosim_name} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    sudo=${KIO_Simulator_sudo}    sudo_password=${KIO_Simulator_PWD}
    Execute command    docker container rm -f ${container_id}     sudo=${KIO_Simulator_sudo}    sudo_password=${KIO_Simulator_PWD}

Restart Simulator
    Stop KIO Simulator
    Start KIO Simulator

Configure simulator for Command channels
    [Arguments]    ${sim_port}    ${command_id}    ${dataProcessorMode}=2
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${config_json}=    Convert String to JSON    {"TestServerPort":"${sim_port}","Function":5,"controlChannelParams":{"cmd":${command_id},"dataProcessorMode":${dataProcessorMode}}}
    ${response}=    Post To Url     ${Base_URL}    /forwarders    headers=${headers}    json=${config_json}    headers=${headers}           
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${201}

Configure simulator for Inbound channels
    [Arguments]    ${sim_port}    ${ip_address}    ${port_number}    ${dataProcessorMode}=1    ${wsSync}=false
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${config_json}=    Convert String to JSON    {"TestServerPort":"${sim_port}","Function":4,"wsSync":${wsSync},"TcpFwdParams":{"Ipaddress":"${ip_address}","Port":"${port_number}","dataProcessorMode":${dataProcessorMode},"localChannel":4001}}
    ${response}=    Post To Url    ${Base_URL}    /forwarders    json=${config_json}    headers=${headers}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${201}

Configure simulator for Outbound channels
    [Arguments]    ${sim_port}    ${ip_address}    ${port_number}    ${dataProcessorMode}=1    ${wsSync}=false
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${config_json}=    Convert String to JSON    {"TestServerPort":"${sim_port}","Function":4,"wsSync":${wsSync},"TcpFwdParams":{"Ipaddress":"0.0.0.0","Port":"0","dataProcessorMode":${dataProcessorMode},"localChannel":4001}}
    ${response}=    Post To Url    ${Base_URL}    /forwarders    json=${config_json}    headers=${headers}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${201}

Configure simulator for Inbound reponder
    [Arguments]    ${sim_port}    ${ip_address}    ${port_number}    ${dataProcessorMode}=3    ${wsSync}=false
    &{headers}=    Create Dictionary    Content-Type=application/json
    ${config_json}=    Convert String to JSON    {"TestServerPort":"${sim_port}","Function":4,"wsSync":${wsSync},"TcpFwdParams":{"Ipaddress":"${ip_address}","Port":"${port_number}","dataProcessorMode":${dataProcessorMode}}}
    ${response}=    Post To Url    ${Base_URL}    /forwarders    json=${config_json}    headers=${headers}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${201}

Setup OCSP Tests
    Modify hosts file to change kalkiIo ip         ${KIO_Simulator_IP}
    Install OCSP simulator

Install OCSP simulator
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}       ${alias_external}
    ${status}=    Run Keyword And Return Status    Check whether process is running    ${OCSP_Simulator_binary}      1
    Return From Keyword If    ${status}    Pass
    Stop OCSP simulator
    Put File    ${FilesPath}/${OCSP_Simulator_binary}    ${KIO_Simulator_Path}${OCSP_Simulator_binary}
    Start OCSP simulator

Start OCSP Simulator
    [Arguments]     
    Open Connection and Login    ${OCSP_Simulator_IP}    ${OCSP_Simulator_USER}    ${OCSP_Simulator_PWD}       ${alias_external}
    Start command    ${OCSP_Simulator_Path}${OCSP_Simulator_binary}    sudo=${OCSP_Simulator_sudo}    sudo_password=${OCSP_Simulator_PWD}
    Wait until keyword succeeds    ${PROCESS_RETRY_COUNT}x     ${PROCESS_RETRY_INTL}s    Check for port in netstat   80

Stop OCSP Simulator
    Open Connection and Login    ${OCSP_Simulator_IP}    ${OCSP_Simulator_USER}    ${OCSP_Simulator_PWD}      ${alias_external}
    Execute Command    killall ${OCSP_Simulator_binary}    sudo=${OCSP_Simulator_sudo}   sudo_password=${OCSP_Simulator_PWD}

Restart OCSP Simulator
    Stop OCSP Simulator
    Start OCSP Simulator    

Retrieve OCSP Message
    Create Session    get_request    ${ocsp_server_base_url}     verify=False        disable_warnings=1
    ${response}=    Get Request    get_request    /query   
    Log    ${response} 
    Log    ${response.status_code}
    Log    ${response.content}
    Log    ${response.headers}
    Should Be Equal As Numbers    ${response.status_code}    ${200}
    [Return]    ${response}

Define KIO protocol
    New Protocol    KIO
    u8     start        0x26
    u16    reserved     0x00
    u16    messageLength
    Pdu    messageLength
    End Protocol

Message for Command ID
    [Arguments]     ${cmd_id}
    New Message      msg    protocol=KIO
    chars    *    value

Message for Channel open TCP IPV4
    [Arguments]    ${address}=0    ${port}=0
    New Message      msg    protocol=KIO
    u8     opt_hdr          0x00
    u8     channel_type     0
    u8     addr_type        1
    u32    destAddress      ${address}
    u16    destPort         ${port}
    u32    origAddress
    u16    origPort
    u16    sender_chno
    u16    init_win_size
    u16    max_pckt_size

Message for channel open ACK
    [Arguments]    ${recpnt_chno}
    New Message      msg    protocol=KIO
    u8     opt_hdr          0x04
    u16    recpnt_chno      ${recpnt_chno}
    u16    sender_chno      ${self_chno}
    u16    init_win_size
    u16    max_pckt_size

Message for channel open Failure
    [Arguments]    ${recpnt_chno}
    New Message      msg    protocol=KIO
    u8     opt_hdr          0x05
    u16    recpnt_chno      ${recpnt_chno}
    u8     error_code       

Message for channel connect Failure
    [Arguments]    ${recpnt_chno}
    New Message      msg    protocol=KIO
    u8     opt_hdr          0x05
    u16    recpnt_chno      ${recpnt_chno}
    u8     error_code       0x02

Message for channel data
    [Arguments]    ${payload_keyword}     @{args}   ${recpnt_chno}=${self_chno}
    New Message     msg     protocol=KIO
    u8    opt_hdr           0x03
    u16   recpnt_chno       ${recpnt_chno}
    u16   data_len
    Run Keyword    ${payload_keyword}    @{args}

Ack with Optional data
    u8    info_hdr      0x9c
    u8    version       0x01
    u8    data_type     0x9c
    u32   trans_id                  #added trans_id
    u16    op_data    0

Command Channel
    u8    info_hdr      
    u8    version       0x01
    u8    data_type     
    u32   trans_id
    u16   len
    chars   *    data          

Message for channel close
    [Arguments]    ${recpnt_chno}=${self_chno}
    New Message     msg     protocol=KIO
    u8    opt_hdr           0x01
    u16   recpnt_chno       ${recpnt_chno}
    u8    err_code

Channel Data
    chars    *    data

Close channel
    [Arguments]    ${channel_no}
    Message for channel close    ${channel_no}
    Client Sends Message    err_code:0

Retry Until
    [Arguments]     ${keyword}    @{args}
    ${ret}=    Wait Until Keyword Succeeds    10x    10ms    ${keyword}    @{args}
    [Return]    ${ret}

Receive Channel data
    [Arguments]    ${s_chno}    ${payload_keyword}    @{args}   
    Message for channel data    ${payload_keyword}    @{args}
    ${msg}=    Retry Until    Client receives message    timeout=${timeout}
    Log   INFO_HEADER ${msg.info_hdr.hex}
    IF    ${msg.info_hdr} != 0x9D    
        Message for channel data     Ack with Optional data
        Client sends message    info_hdr:0x9c    recpnt_chno:${s_chno.hex}    trans_id: ${msg.trans_id.hex}    data_len:9
    ELSE    
        Process and Send Success Command Response    ${s_chno}    ${msg}    
    END
    [Return]    ${msg}  

Process and Send Success Command Response
    [Arguments]    ${s_chno}    ${msg}
    Log  Received : ${msg.data.chars}
    ${data}=    Set Variable    ${msg.data.chars}
    ${value}=    Convert String To JSON    ${data}
    Dictionary Should Contain Key    ${value}    pointId
    Dictionary Should Contain Key    ${value}    commandType
    Dictionary Should Contain Key    ${value}    value
    Remove from Dictionary    ${value}    value
    Set To Dictionary    ${value}    status    ${1}
    ${value}=     Convert JSON To String    ${value}
    ${len}=    Get Length    ${value}
    ${data_len}=    Evaluate    9+${len}
    Message for channel data     Command channel   
    Client sends message    info_hdr:0x9e    data_len: ${data_len}    
    ...   trans_id: ${msg.trans_id.hex}    recpnt_chno:${s_chno.hex}   
    ...   len:${len}    data:${value}    data_type:0x9e
    Log    Response Send : ${value}

Send Channel data
    [Arguments]    ${sender_chno}
    Message for channel data    recpnt_chno=${sender_chno}
    ${msg}=    Client sends message

Wait for channel open
    [Arguments]    ${address}=0    ${port}=0
    Message for Channel open TCP IPV4    ${address}   ${port}
    ${msg}=     Retry Until    Client Receives Message   timeout=${timeout}
    Message for channel open ACK    ${msg.sender_chno}
    Client sends message    init_win_size:${msg.init_win_size}    max_pckt_size:${msg.max_pckt_size}
    [Return]     ${msg.sender_chno}

Wait for channel close
    [Arguments]    ${sender_chno}
    Message for channel close
    ${msg}=    Retry Until    Client receives message   timeout=${timeout}
    Message for channel close    ${sender_chno}
    Client sends message    err_code:${msg.err_code}
    [Return]    ${msg.err_code}

Wait for channel open failure
    [Arguments]    ${address}=0    ${port}=0
    Message for Channel open TCP IPV4    ${address}   ${port}
    ${msg}=     Retry Until    Client Receives Message   timeout=${timeout}
    Message for channel open Failure    ${msg.sender_chno}
    Client sends message
    [Return]     ${msg.sender_chno}

Wait for channel connect failure
    [Arguments]    ${address}=0    ${port}=0
    Message for Channel open TCP IPV4    ${address}   ${port}
    ${msg}=     Retry Until    Client Receives Message   timeout=${timeout}
    Message for channel connect Failure    ${msg.sender_chno}
    Client sends message
    [Return]     ${msg.sender_chno}

Start Client
    [Arguments]    ${client_id}=None
    Start Tcp Client    name=${client_id}    protocol=KIO

Connect to port
    [Arguments]    ${port}    ${client_id}=None
    Rammbock.Connect    ${KIO_Simulator_IP}    ${port}    name=${client_id}
Transfer db from test device with specific name
    [Arguments]      ${filename}    ${db_loc}       ${save_name}
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ${ram_db}=    SSHLibrary.Get File    ${db_loc}${filename}    ${DbFileDir}${save_name}     sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    [Return]     ${DbFileDir}${save_name}
Check Whether Row exists
    [Arguments]    ${dblocation}    ${row_no}    ${prfxtable}
    ${re_t}=     check_row_exists    ${dblocation}     ${row_no}    ${prfxtable}
    [Return]     ${re_t} 

start responder
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   ${alias_external}
    Execute command    docker kill responders    sudo=true    sudo_password=${EXT_DEV_PASSWORD}
    Execute command    docker container rm responders   sudo=true    sudo_password=${EXT_DEV_PASSWORD}
    Execute command    docker run --name responders -d -p 5555:5555 responders:V1    sudo=true    sudo_password=${EXT_DEV_PASSWORD}

stop responder
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   ${alias_external}
    Execute command    docker kill responders    sudo=${true}    sudo_password=${EXT_DEV_PASSWORD}
    Execute command    docker container rm responders     sudo=${true}    sudo_password=${EXT_DEV_PASSWORD}

#keywords may appear duplicated but the below ones are for outbound connections
#similar keywords written above are for inbound connections
send channel open to meter simulator
    [arguments]  ${ip_addr}=0  ${port}=0  ${local_chnl}=0
    message for channel open tcp ipv4    ${ip_addr}    ${port}    
    client sends message  origAddress:0x00000000  origPort:0x0000  init_win_size:0x01F4  sender_chno:${local_chnl}  max_pckt_size:0x2710

send data to meter simulator 
    [arguments]  ${message}  ${remote_chnl}=0
    ${len}=  Get Length  ${message}
    message for channel data  Channel Data  recpnt_chno=${remote_chnl}
    client sends message  data_len:${len}    data:${message}

send channel close to meter simulator
    [arguments]  ${remote_chnl}=0  ${err_code}=0x00
    message for channel close  recpnt_chno=${remote_chnl}
    client sends message  err_code:${err_code}

wait for channel open failed
    [arguments]  ${local_chnl}=0
    message for channel open failure  recpnt_chno=${local_chnl} 
    ${msg}=   retry until  client receives message    timeout=${timeout}
    [return]  ${msg.error_code}

wait for channel closed
    [arguments]  ${local_chnl}=0  ${err_code}=0x00  
    message for channel close  recpnt_chno=${local_chnl} 
    ${msg}=   retry until  client receives message  err_code:${err_code}  timeout=${timeout}
    
wait for channel open confirmation
    [arguments]  ${local_chnl}=0 
    message for channel open ack  recpnt_chno=${local_chnl} 
    ${msg}=   retry until  client receives message  sender_chno:0x0001  timeout=${timeout}
    [return]  ${msg.sender_chno}

wait for data
    [arguments]  ${local_chnl}=0
    message for channel data  Channel Data  recpnt_chno=${local_chnl}
    ${msg}=   retry until  client receives message  timeout=${timeout}
    ${data}=  convert to string  ${msg.data}
    [return]  ${data}
