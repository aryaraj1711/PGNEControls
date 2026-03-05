*** Settings ***
Library           ../../../Libs/DCCP_Connectivity/DccpConnectivity.py
Library           ../../../Libs/DCCP_Connectivity/Utils.py
Library           SSHLibrary    1 minute
Library           ../../../Libs/DCCP_Connectivity/server.py
Library           Selenium2Library
Library           SnmpLibrary

*** Keywords ***
# PrepareCONNM01KA1904000016
#     [Arguments]    ${arg1}    ${arg2}
#     convertziptotar    ${arg1}    ${arg2}

# DCCP infoserverVerifyHash
#     [Arguments]    ${arg}
#     ${var}=    handle_verifyHashService    ${arg}
#     Run Keyword If    ${var}==${-1}    Fatal Error

# DCCP infoserverStartup
#     ${var}=    handle_startupService
#     Run Keyword If    ${var}==${-1}    Fatal Error

# DCCP infoserverReboot
#     ${var}=    handle_RebootService
#     Run Keyword If    ${var}==${-1}    Fatal Error

# DCCP infoserverRecv
#     [Arguments]    ${index}
#     ${var}=    handle_client_connection    ${index}
#     Run Keyword If    ${var}==${-1}    Fatal Error

# DCCP infoserverlisten
#     [Arguments]    ${IP_Addr}    ${Port}
#     ${var}=    server_listen    ${IP_Addr}    ${Port}
#     Run Keyword If    ${var}==${-1}    Fatal Error

# DCCP Connect
#     [Arguments]    ${IP_Addr}    ${Port}
#     ${var}=    ConnectToDccp    ${IP_Addr}    ${Port}
#     Run Keyword If    ${var}==${0}    Fatal Error

# DCCP Disconnect
#     DisconnectFromDCCP

# Get Data
#     [Arguments]    ${cmdID}    ${arg1}=${EMPTY}
#     &{retData}=    GetCoAPData    ${cmdID}    ${arg1}
#     [Return]    &{retData}

# GetDataWithArgs
#     [Arguments]    ${cmdID}    ${arg}
#     &{retData}=    GetCoAPDataWithArgs    ${cmdID}    ${arg}
#     [Return]    &{retData}

# Put Data
#     [Arguments]    ${cmdID}    &{PayLoad}
#     Log    PayLoad is &{PayLoad}
#     Log    cmdID is ${cmdID}
#     &{retData}=    PutCoAPData    ${cmdID}    ${PayLoad}
#     [Return]    &{retData}

# Post Data
#     [Arguments]    ${cmdID}
#     Log    cmdID is ${cmdID}
#     &{retData}=    PostCoAPData    ${cmdID}
#     [Return]    &{retData}

# Get File via SSH
#     [Arguments]    ${arg1}    ${arg2}    ${arg3}    ${arg4}    ${arg5}
#     Open Connection And Log In    ${arg1}    ${arg2}    ${arg3}
#     Get File    ${arg4}    ${arg5}
#     Close All Connections

# COAP GET FILE
#     [Arguments]    ${cmdID}    ${arg2}
#     ${retData}=    GetCoAPFile    ${cmdID}    ${arg2}
#     [Return]    ${retData}

# COAP PUT FILE
#     [Arguments]    ${cmdID}    ${arg2}
#     ${retData}=    PutCoAPFile    ${cmdID}    ${arg2}
#     [Return]    ${retData}

# Open Connection And Log In
#     [Arguments]    ${IP_Addr}    ${USERNAME}    ${PASSWORD}
#     Open Connection    ${IP_Addr}
#     Login    ${USERNAME}    ${PASSWORD}

# Execute command via SSH
#     [Arguments]    ${arg1}    ${arg2}    ${arg3}    ${arg4}
#     Open Connection And Log In    ${arg1}    ${arg2}    ${arg3}
#     ${output}=    Execute Command    ${arg4}
#     Log    ${output}
#     Close All Connections
#     [Return]    ${output}
