*** Variables ***
${extmeterip}     ${EXT_DEV_IP}
${testtimeoutip}  123.123.123.123
${metersimname}   metersim_server.py
${metersimdockername}   meterserversim.tar.gz
${metersimip}     0.0.0.0
${metersimport}   9595
${kiosimdstprt}   20000
${message}        sampledatamessagefromcloud
${recvmsg}        sampledatasentfromtheserver

*** Settings ***
Resource           ../../../dccp/TestCases/KalkiIo/Resource.robot
Resource           ../Resource.robot
Library            JSONLibrary

Suite Setup        Run Keywords  transfer kio simulator to external system
# ...    AND         transfer metersim to external system  ${metersimname}
...    AND         transfer metersimdocker to external system  ${metersimdockername}
...    AND         Define KIO protocol
Suite Teardown     Run Keywords  stop kiosim
...    AND         stop meter simulator docker 
...    AND         Close all Connections

Test Setup         Run Keywords  start kiosim
...    AND         configure kiosom for outbound channels   ${kiosimdstprt}
...    AND         start client     outbound_responder
...    AND         connect to port  ${kiosimextprt}  outbound_responder
...    AND         wait until keyword succeeds  20x  1s  check whether proxy connection established
Test Teardown      Run Keywords  stop kiosim
...    AND         stop meter simulator docker 
...    AND         Close all Connections

# Test Timeout       30 seconds

Default Tags       proxy_outbound_forwardproxy

*** Test Cases ***
SyncProxy-Outbound-State-Machine-SlNo1
    [Documentation]    OUTBOUND-TCID-1
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL
    ...  ST_INIT-EV_KIO_OPEN
    ...  ST_OUTBOUND_OPEN_RECVD-EV_METER_CONNECT_FAIL
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    ${ip_hex}=  convert ip address to hex  ${extmeterip}
    send channel open to meter simulator  ${ip_hex}  ${metersimport}  ${4001}
    ${err_code}=  wait for channel open failed  ${4001}
    Log  Channel Open Failed with Code : ${err_code}

SyncProxy-Outbound-State-Machine-SlNo2
    [Documentation]    OUTBOUND-TCID-2
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL
    ...  ST_INIT-EV_KIO_OPEN
    ...  ST_OUTBOUND_OPEN_RECVD-EV_METER_CONNECT_FAIL
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    ${ip_hex}=  convert ip address to hex  ${testtimeoutip}
    send channel open to meter simulator  ${ip_hex}  ${metersimport}  ${4001}
    ${err_code}=  wait for channel open failed  ${4001}
    Log  Channel Open Failed with Code : ${err_code}

SyncProxy-Outbound-State-Machine-SlNo3
    [Documentation]    OUTBOUND-TCID-3
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL
    ...  ST_INIT-EV_KIO_OPEN
    ...  ST_OUTBOUND_OPEN_RECVD-EV_WS_DISCONNECTED
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    ${ip_hex}=  convert ip address to hex  ${testtimeoutip}
    send channel open to meter simulator  ${ip_hex}  ${metersimport}  ${4001}

SyncProxy-Outbound-State-Machine-SlNo4
    [Documentation]    OUTBOUND-TCID-4
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL
    ...  ST_INIT-EV_KIO_OPEN
    ...  ST_OUTBOUND_OPEN_RECVD-EV_METER_OUT_CONNECTED
    ...  ST_OPEN-EV_WS_DISCONNECTED
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    start meter simulator docker  ${metersimdockername}  ${metersimip}  ${metersimport}
    wait until keyword succeeds  20x  1s  check for port in netstat  ${metersimport}
    ${ip_hex}=  convert ip address to hex  ${extmeterip}
    send channel open to meter simulator  ${ip_hex}  ${metersimport}  ${4001}
    ${remote_chnl}=  wait for channel open confirmation    ${4001}

SyncProxy-Outbound-State-Machine-SlNo5
    [Documentation]    OUTBOUND-TCID-5
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL
    ...  ST_INIT-EV_KIO_OPEN
    ...  ST_OUTBOUND_OPEN_RECVD-EV_METER_OUT_CONNECTED
    ...  ST_OPEN-EV_METER_DATA
    ...  ST_OPEN-EV_WS_DISCONNECTED
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    start meter simulator docker  ${metersimdockername}  ${metersimip}  ${metersimport}
    wait until keyword succeeds  20x  1s  check for port in netstat  ${metersimport}
    ${ip_hex}=  convert ip address to hex  ${extmeterip}
    send channel open to meter simulator  ${ip_hex}  ${metersimport}  ${4001}
    ${remote_chnl}=  wait for channel open confirmation    ${4001}
    ${msg}=  wait for data  local_chnl=${4001}
    should be equal  ${msg}  ${recvmsg}  

SyncProxy-Outbound-State-Machine-SlNo6
    [Documentation]    OUTBOUND-TCID-5
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL
    ...  ST_INIT-EV_KIO_OPEN
    ...  ST_OUTBOUND_OPEN_RECVD-EV_METER_OUT_CONNECTED
    ...  ST_OPEN-EV_METER_DATA
    ...  ST_OPEN-EV_KIO_DATA
    ...  ST_OPEN-EV_WS_DISCONNECTED
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    start meter simulator docker  ${metersimdockername}  ${metersimip}  ${metersimport}
    wait until keyword succeeds  20x  1s  check for port in netstat  ${metersimport}
    ${ip_hex}=  convert ip address to hex  ${extmeterip}
    send channel open to meter simulator  ${ip_hex}  ${metersimport}  ${4001}
    ${remote_chnl}=  wait for channel open confirmation    ${4001}
    ${msg}=  wait for data  local_chnl=${4001}
    should be equal  ${msg}  ${recvmsg}
    send data to meter simulator  ${message}  ${remote_chnl}

SyncProxy-Outbound-State-Machine-SlNo7
    [Documentation]    OUTBOUND-TCID-7
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL
    ...  ST_INIT-EV_KIO_OPEN
    ...  ST_OUTBOUND_OPEN_RECVD-EV_METER_OUT_CONNECTED
    ...  ST_OPEN-EV_METER_DATA
    ...  ST_OPEN-EV_KIO_DATA
    ...  ST_OPEN-EV_METER_DISCONNECTED
    ...  ST_CLOSE_SENT-EV_WS_DISCONNECTED
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    start meter simulator docker  ${metersimdockername}  ${metersimip}  ${metersimport}
    wait until keyword succeeds  20x  1s  check for port in netstat  ${metersimport}
    ${ip_hex}=  convert ip address to hex  ${extmeterip}
    send channel open to meter simulator  ${ip_hex}  ${metersimport}  ${4001}
    ${remote_chnl}=  wait for channel open confirmation    ${4001}
    ${msg}=  wait for data  local_chnl=${4001}
    should be equal  ${msg}  ${recvmsg}
    send data to meter simulator    ${message}  ${remote_chnl}
    wait for channel closed   ${4001}  0x0E
    
SyncProxy-Outbound-State-Machine-SlNo8
    [Documentation]    OUTBOUND-TCID-7
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL
    ...  ST_INIT-EV_KIO_OPEN
    ...  ST_OUTBOUND_OPEN_RECVD-EV_METER_OUT_CONNECTED
    ...  ST_OPEN-EV_METER_DATA
    ...  ST_OPEN-EV_KIO_DATA
    ...  ST_OPEN-EV_METER_DISCONNECTED
    ...  ST_CLOSE_SENT-EV_KIO_CLOSE_FRAME
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    start meter simulator docker  ${metersimdockername}  ${metersimip}  ${metersimport}
    wait until keyword succeeds  20x  1s  check for port in netstat  ${metersimport}
    ${ip_hex}=  convert ip address to hex  ${extmeterip}
    send channel open to meter simulator  ${ip_hex}  ${metersimport}  ${4001}
    ${remote_chnl}=  wait for channel open confirmation    ${4001}
    ${msg}=  wait for data  local_chnl=${4001}
    should be equal  ${msg}  ${recvmsg}
    send data to meter simulator    ${message}  ${remote_chnl}
    wait for channel closed   ${4001}  0x0E
    send channel close to meter simulator  ${remote_chnl}  0x0E

SyncProxy-Outbound-State-Machine-SlNo9
    [Documentation]    OUTBOUND-TCID-9
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL
    ...  ST_INIT-EV_KIO_OPEN
    ...  ST_OUTBOUND_OPEN_RECVD-EV_METER_OUT_CONNECTED
    ...  ST_OPEN-EV_KIO_DATA
    ...  ST_OPEN-EV_WS_DISCONNECTED
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    start meter simulator docker  ${metersimdockername}  ${metersimip}  ${metersimport}
    wait until keyword succeeds  20x  1s  check for port in netstat  ${metersimport}
    ${ip_hex}=  convert ip address to hex  ${extmeterip}
    send channel open to meter simulator  ${ip_hex}  ${metersimport}  ${4001}
    ${remote_chnl}=  wait for channel open confirmation    ${4001}
    send data to meter simulator    ${message}  ${remote_chnl}

SyncProxy-Outbound-State-Machine-SlNo10
    [Documentation]    OUTBOUND-TCID-10
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL
    ...  ST_INIT-EV_KIO_OPEN
    ...  ST_OUTBOUND_OPEN_RECVD-EV_METER_OUT_CONNECTED
    ...  ST_OPEN-EV_KIO_DATA
    ...  ST_OPEN-EV_METER_DATA
    ...  ST_OPEN-EV_WS_DISCONNECTED
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    start meter simulator docker  ${metersimdockername}  ${metersimip}  ${metersimport}
    wait until keyword succeeds  20x  1s  check for port in netstat  ${metersimport}
    ${ip_hex}=  convert ip address to hex  ${extmeterip}
    send channel open to meter simulator  ${ip_hex}  ${metersimport}  ${4001}
    ${remote_chnl}=  wait for channel open confirmation    ${4001}
    send data to meter simulator    ${message}  ${remote_chnl}
    ${msg}=  wait for data  local_chnl=${4001}

SyncProxy-Outbound-State-Machine-SlNo11
    [Documentation]    OUTBOUND-TCID-10
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL
    ...  ST_INIT-EV_KIO_OPEN
    ...  ST_OUTBOUND_OPEN_RECVD-EV_METER_OUT_CONNECTED
    ...  ST_OPEN-EV_KIO_DATA
    ...  ST_OPEN-EV_METER_DATA
    ...  ST_OPEN-EV_KIO_CLOSE_FRAME
    ...  ST_CLOSE_RECVD-EV_INTERNAL_CLOSE_ACK
    ...  ST_CLOSED-EV_WS_DISCONNECTED
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    start meter simulator docker  ${metersimdockername}  ${metersimip}  ${metersimport}
    wait until keyword succeeds  20x  1s  check for port in netstat  ${metersimport}
    ${ip_hex}=  convert ip address to hex  ${extmeterip}
    send channel open to meter simulator  ${ip_hex}  ${metersimport}  ${4001}
    ${remote_chnl}=  wait for channel open confirmation    ${4001}
    send data to meter simulator    ${message}  ${remote_chnl}
    ${msg}=  wait for data  local_chnl=${4001}
    should be equal  ${msg}  ${recvmsg}
    send channel close to meter simulator  ${remote_chnl}  0x0E
    wait for channel closed   ${4001}  0x00    