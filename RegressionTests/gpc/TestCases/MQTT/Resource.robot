*** Settings ***
Library           ../../../Libs/DCCP_Connectivity/DccpConnectivity.py
Library           ../../../Libs/DCCP_Connectivity/Utils.py
Library           SSHLibrary    1 minute
Library           ../../../Libs/DCCP_Connectivity/server.py
Library           MQTTLibrary
#Library           Rammbock
Library           ../../../Libs/DNP_master_and_mqtt_subscriber.py
Library           OperatingSystem
Library                 String
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True




*** Variables ***

*** Keywords ***
Get tag value from custom template msg List
    [Arguments]     ${list}    ${lis_index}    ${tag}
    ${recvd}=    Get From List    ${list}     ${lis_index}
    ${recvd}=    Convert string to json    ${recvd} 
    ${recvd}=    Get value from json    ${recvd}    $.${tag} 
    [Return]    ${recvd}[0]

Get tag value from default template msg
    [Arguments]     ${msg}    ${lis_index}    ${tag}
    ${msg}=    Get From List    ${msg}     ${lis_index}
    ${msg}=    Convert string to json    ${msg} 
    ${val_array}=    Get value from json    ${msg}    $.GENPOINT 
    ${msg}=      Set VAriable    ${val_array}[0][0]
    ${recvd}=    Get value from json    ${msg}    $.${tag} 
    [Return]    ${recvd}[0]
