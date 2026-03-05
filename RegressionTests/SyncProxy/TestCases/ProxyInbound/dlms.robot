*** Variables ***
${message}        sampledatamessagetoverifydatatransfer
${messagereply}   sampledatamessageverified
${metersimname}   dlms_metersim_client.py
${metersimip}     ${DEV_IP}
${simulatordeviceip}     ${EXT_DEV_IP}
${metersimport}   50002
${kiosimdstprt}   4059

*** Settings ***
Resource            ../../../dccp/TestCases/KalkiIo/Resource.robot
Resource            ../Resource.robot
Library             JSONLibrary

Suite Setup         Run Keywords  transfer kio simulator to external system
...    AND          transfer metersim to external system  ${metersimname}
...    AND          Define KIO protocol
Suite Teardown      Run Keywords  stop kiosim
...    AND          stop meter simulator  ${metersimname}  ${metersimip}  ${metersimport}
...    AND          Reset Rammbock
...    AND          Close all Connections

Test Setup          Run Keywords  start kiosim
...    AND          configure kiosom for inbound channels   ${kiosimdstprt}
...    AND          start client     inbound_channel_responder
...    AND          connect to port  ${kiosimextprt}      inbound_channel_responder
...    AND          wait until keyword succeeds  20x  1s  check whether proxy connection established
...    AND          start meter simulator  ${metersimname}  ${metersimip}  ${metersimport}
Test Teardown       Run Keywords  stop kiosim
...    AND          stop meter simulator   ${metersimname}  ${metersimip}  ${metersimport}
...    AND          check for connection status in netstat  CLOSE_WAIT
...    AND          Close All Connections

Test Timeout        40 seconds

Default Tags        proxy_inbound_dlms_fixedforwarder

*** Test Cases ***
SyncProxy-Dlms-State-Machine-SlNo1
    [Documentation]    INBOUND-TCID-1
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL                                
    ...  ST_INBOUND_OPEN_QUEUED-EV_WS_CONNECTED
    ...  ST_INBOUND_OPEN_QUEUED-EV_WS_DISCONNECTED
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    Message for Channel open TCP IPV4    ${ipaddressdst}    ${kiosimdstprt}
    ${msg}=     Retry Until    Client Receives Message   timeout=${timeout}

SyncProxy-Dlms-State-Machine-SlNo2
    [Documentation]    INBOUND-TCID-2
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_WS_DISCONNECTED
    Log  Setup and Teardown is the testcase

SyncProxy-Dlms-State-Machine-SlNo3
    [Documentation]    INBOUND-TCID-3
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL
    ...  ST_INIT-EV_METER_IN_CONNECTED                               
    ...  ST_INBOUND_OPEN_QUEUED-EV_WS_CONNECTED
    ...  ST_INBOUND_OPEN_SENT-EV_KIO_OPEN_FAILURE
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    Message for Channel open TCP IPV4    ${ipaddressdst}    ${kiosimdstprt}
    ${sender_chno}=    Wait for channel connect failure    address=${ipaddressdst}    port=${kiosimdstprt}

SyncProxy-Dlms-State-Machine-SlNo4
    [Documentation]    INBOUND-TCID-4
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL                                
    ...  ST_INBOUND_OPEN_QUEUED-EV_WS_CONNECTED
    ...  ST_INBOUND_OPEN_QUEUED-EV_WS_DISCONNECTED
    ...  ST_INBOUND_OPEN_SENT-EV_WS_DISCONNECTED
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    Message for Channel open TCP IPV4    ${ipaddressdst}    ${kiosimdstprt}
    ${msg}=     Retry Until    Client Receives Message   timeout=${timeout}

SyncProxy-Dlms-State-Machine-SlNo5
    [Documentation]    INBOUND-TCID-5
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL                                
    ...  ST_INBOUND_OPEN_QUEUED-EV_WS_CONNECTED
    ...  ST_INBOUND_OPEN_SENT-EV_KIO_OPEN_FAILURE
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    Message for Channel open TCP IPV4    ${ipaddressdst}    ${kiosimdstprt}
    ${sender_chno}=    Wait for channel open failure    address=${ipaddressdst}    port=${kiosimdstprt}
SyncProxy-Dlms-State-Machine-SlNo6
    [Documentation]    INBOUND-TCID-6
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL                                
    ...  ST_INBOUND_OPEN_QUEUED-EV_WS_CONNECTED
    ...  ST_INBOUND_OPEN_SENT-EV_KIO_OPEN_CONFIRM
    ...  ST_OPEN-EV_KIO_DATA
    ...  ST_OPEN-EV_KIO_CLOSE_FRAME
    ...  ST_CLOSE_RECVD-EV_INTERNAL_CLOSE_ACK
    ...  ST_CLOSED-EV_WS_DISCONNECTED
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    ${sender_chno}=    Wait for channel open    address=${ipaddressdst}    port=${kiosimdstprt}
    ${len}=    Get Length  ${message}
    Message for channel data  Channel Data
    ${msg}=     Retry Until    Client Receives Message   timeout=${timeout}
    ${msg} =     Convert To Hex    ${msg.data}
    log   ${msg}
    ${ip}=    Get ip Address message     ${msg}
    should be equal   ${ip}   ${simulatordeviceip}  
    ${msg}=   Extract Data and Convert to String    ${msg}
    should be equal   ${msg}   ${message}  
    Message for channel close    ${sender_chno}
    Client Sends Message    err_code:0
    Message for channel close
    ${msg}=     Retry Until    Client Receives Message   timeout=${timeout}
    ${msg}=     Convert To Integer  ${msg.err_code}
    Should Be Equal   ${msg}   ${0}
SyncProxy-Dlms-State-Machine-SlNo7
     [Documentation]    INBOUND-TCID-7
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL                                
    ...  ST_INBOUND_OPEN_QUEUED-EV_WS_CONNECTED
    ...  ST_INBOUND_OPEN_SENT-EV_KIO_OPEN_CONFIRM
    ...  ST_OPEN-EV_KIO_DATA
    ...  ST_OPEN-EV_METER_DATA
    ...  ST_OPEN-EV_WS_DISCONNECTED
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    ${sender_chno}=    Wait for channel open    address=${ipaddressdst}    port=${kiosimdstprt}
    ${len}=    Get Length  ${message}
    # Message for channel data  Channel Data  recpnt_chno=${sender_chno}
    # Client sends message   data_len:${len}    data:${message}
    Message for channel data  Channel Data
    ${msg}=     Retry Until    Client Receives Message   timeout=${timeout}
    ${msg} =     Convert To Hex    ${msg.data}
    log   ${msg}
    ${ip}=    Get ip Address message     ${msg}
    should be equal   ${ip}   ${simulatordeviceip}  
    ${msg}=   Extract Data and Convert to String    ${msg}
    should be equal   ${msg}   ${message}
SyncProxy-Dlms-State-Machine-SlNo8
    [Documentation]    INBOUND-TCID-9
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL                                
    ...  ST_INBOUND_OPEN_QUEUED-EV_WS_CONNECTED
    ...  ST_INBOUND_OPEN_SENT-EV_KIO_OPEN_CONFIRM
    ...  ST_OPEN-EV_KIO_DATA
    ...  ST_OPEN-EV_METER_DATA
    ...  ST_OPEN-EV_METER_DISCONNECTED
    ...  ST_CLOSE_SENT-EV_KIO_CLOSE_FRAME
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    ${sender_chno}=    Wait for channel open    address=${ipaddressdst}    port=${kiosimdstprt}
    ${len}=    Get Length  ${message}
    # Message for channel data  Channel Data  recpnt_chno=${sender_chno}
    # Client sends message   data_len:${len}    data:${message}
    Message for channel data  Channel Data
    ${msg}=     Retry Until    Client Receives Message   timeout=${timeout}
    ${msg} =     Convert To Hex    ${msg.data}
    log   ${msg}
    ${ip}=    Get ip Address message     ${msg}
    should be equal   ${ip}   ${simulatordeviceip}  
    ${msg}=   Extract Data and Convert to String    ${msg}
    should be equal   ${msg}   ${message}
    stop meter simulator   ${metersimname}  ${metersimip}  ${metersimport}

SyncProxy-Dlms-State-Machine-SlNo9
    [Documentation]    INBOUND-TCID-8
    ...  --STATE TRANSITION IDENTIFIERS--
    ...  ST_INIT-EV_WS_CONNECTED
    ...  ST_INIT-EV_METER_IN_CONNECTED
    ...  ST_INIT-EV_WS_CONNECT_FAIL                                
    ...  ST_INBOUND_OPEN_QUEUED-EV_WS_CONNECTED
    ...  ST_INBOUND_OPEN_SENT-EV_KIO_OPEN_CONFIRM
    ...  ST_OPEN-EV_KIO_DATA
    ...  ST_OPEN-EV_METER_DATA
    ...  ST_OPEN-EV_METER_DISCONNECTED
    ...  ST_CLOSE_SENT-EV_WS_DISCONNECTED
    ...  ST_CLOSED-EV_DESTROY_CONFIRMED
    ...  ST_DESTROYED
    ${sender_chno}=    Wait for channel open    address=${ipaddressdst}    port=${kiosimdstprt}
    ${len}=    Get Length  ${message}
    # Message for channel data  Channel Data  recpnt_chno=${sender_chno}
    # Client sends message   data_len:${len}    data:${message}
    Message for channel data  Channel Data
    ${msg}=     Retry Until    Client Receives Message   timeout=${timeout}
    ${msg} =     Convert To Hex    ${msg.data}
    log   ${msg}
    ${ip}=    Get ip Address message     ${msg}
    should be equal   ${ip}   ${simulatordeviceip}  
    ${msg}=   Extract Data and Convert to String    ${msg}
    should be equal   ${msg}   ${message}
    stop meter simulator   ${metersimname}  ${metersimip}  ${metersimport}
    ${errorcode}=    Wait for channel close    ${sender_chno}

