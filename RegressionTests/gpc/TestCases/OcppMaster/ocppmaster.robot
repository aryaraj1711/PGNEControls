*** Settings ***
Resource                Resource.robot
Resource                ../IEEE2030.5/Resource.robot
Resource                ../../GlobalResources/ModbusClientSimulator.robot
Resource                ../../GlobalResources/DNP3_M_SimulatorResource.robot
Resource                ../../GlobalResources/Resource.robot
Resource                ../../GlobalResources/PortForwarder.robot
Resource                ../MQTT/Resource.robot
Resource                ../MQTT/mqttPeerResource.robot
Library                 MQTTLibrary
Library                 String 

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Setup 2030.5 server
...    AND        Pull and tag docker image from repo    ${ocpp_simulator_tag_name}
...    AND        Pull and tag docker image from repo    ${ocpp_centralsystem_tag_name}
...    AND        Pull and tag docker image from repo    ${DNP3M_SIM_name}
...    AND        Pull and tag docker image from repo    modbusclientsim:V1

Suite Teardown    Close all connections

***Variables***
${config_modbus_ocpp}                                   ${ocppFilesDir}/ocppmaster_modbusSlave.xml
${config_modbus_dnp3_mqtt_ocpp}                         ${ocppFilesDir}/ocppmaster_modbusSlave_dnp3_mqtt.xml
${config_acceptAllVendors}                              ${ocppFilesDir}/ocppmaster_acceptAllVendors.xml
${config_acceptSpecifiedVendor}                         ${ocppFilesDir}/ocppmaster_acceptSpecifiedVendor.xml
${config_acceptAllIds}                                  ${ocppFilesDir}/ocppmaster_acceptAllIds.xml
${config_acceptSpecifiedId}                             ${ocppFilesDir}/ocppmaster_acceptSpecifiedId.xml
${config_enableEvent}                                   ${ocppFilesDir}/ocppmaster_enableEvent.xml
${config_OcppConnectionTest}                            ${ocppFilesDir}/ocppMaster_CMSServer_AcceptSpecific_ID_Vendor.xml
${config_ClientAuthScheme_BasicAuthentication}          ${ocppFilesDir}/ocppMaster_CMSServer_BasicAuthentication.xml
${config_ClientAuthScheme_None}                         ${ocppFilesDir}/ocppMaster_CMSServer_ClientAuth_None.xml
${ocppmaster_modbusSlave}                               ${ocppFilesDir}/ocppmaster_modbusSlave.xml
${config_modbus_dnp3_mqtt_ocpp}                         ${ocppFilesDir}/ocppmaster_modbusSlave_dnp3_mqtt.xml
${ocpp_port_testCase_8084}                              ${ocppFilesDir}/ocpp_port_testCase_8084.xml
${ocpp_ClientAuth_None}                                 ${ocppFilesDir}/ocpp_ClientAuth_None.xml
${ocpp_ClientAuth_BasicAuth}                            ${ocppFilesDir}/ocpp_ClientAuth_Basicauth.xml
${ocpp_TLS_None}                                        ${ocppFilesDir}/ocpp_TLS_None.xml
${ocpp_TLS_Basicauth}                                   ${ocppFilesDir}/ocpp_TLS_Basicauth.xml
${ocpp_TLS_clientauth}                                  ${ocppFilesDir}/ocpp_TLS_clientauth.xml
${config_acceptAllVendors}                              ${ocppFilesDir}/ocppmaster_acceptAllVendors.xml
${config_acceptSpecifiedVendor}                         ${ocppFilesDir}/ocppmaster_acceptSpecifiedVendor.xml
${config_acceptAllIds}                                  ${ocppFilesDir}/ocppmaster_acceptAllIds.xml
${config_acceptSpecifiedId}                             ${ocppFilesDir}/ocppmaster_acceptSpecifiedId.xml
${config_enableEvent}                                   ${ocppFilesDir}/ocppmaster_enableEvent.xml
${config_enableEvent}                                   ${ocppFilesDir}/ocppmaster_enableEvent.xml
${config_changeInDeadband}                              ${ocppFilesDir}/ocppmaster_deadBand.xml
${config_2030_5_meterValues}                            ${ocppFilesDir}/ocppmaster_2030_5_metervalues.xml
${ocpp_proxy_basicauth}                                 ${ocppFilesDir}/ocpp_proxy.xml
${ocpp_proxy_basicauthentication}                       ${ocppFilesDir}/ocpp_proxy_basicauth.xml
${ocpp_DiagnosticPoints}                                ${ocppFilesDir}/ocpp_DiagnosticPoints.xml

${config_proxyMode_noConnectionToCMS}      ${ocppFilesDir}/ocppmaster_proxyMode_noConnectionToCMS.xml
${config_groupCommands}                    ${ocppFilesDir}/ocppmaster_groupCommands.xml
${config_proxyMode_groupCommands}          ${ocppFilesDir}/ocppmaster_proxyServer_groupCommands.xml
${config_legacy_setChargingProfile}        ${ocppFilesDir}/ocpp_legacyProtocols_setChargingProfile.xml
${config_dnp3_setChargingProfile}          ${ocppFilesDir}/ocpp_cmsServer_dnp3Commands.xml
${config_proxyMode_legacyCommands}         ${ocppFilesDir}/ocpp_proxy_legacyProtocolCommands.xml
${config_proxyMode_dnp3Commands}           ${ocppFilesDir}/ocpp_proxyMode_dnp3Commands.xml
${config_proxyServer_modbusMapping}        ${ocppFilesDir}/ocpp_proxyMode_modbusMapping.xml
${config_measurands_modbusMapping}              ${ocppFilesDir}/ocpp_measurands_modbusMapping.xml
${config_measurandsWithPhase_modbusMapping}     ${ocppFilesDir}/ocpp_measurandsWithPhase_modbusMapping.xml
${config_ocppServer_invalidTransactionId}       ${ocppFilesDir}/ocpp_transactionId_invalid.xml
${config_ocppServer_FDLeakCheck}                ${ocppFilesDir}/ocpp_FDLeakCheck.xml
${config_proxyServer_FDLeakCheck}               ${ocppFilesDir}/ocpp_proxyMode_FDLeakCheck.xml
${config_ocpp_dnp3_CommandTimeout}               ${ocppFilesDir}/ocpp_dnp3_CommandTimeout.xml

${db_monitoring}                                            ${serverdbDir}/2030_5_ocppServer_monitoring.xml
${db_groupCommands}                                         ${serverdbDir}/2030_5_ocppServer_groupCommands.xml
${db_proxyMode_groupCommands}                               ${serverdbDir}/2030_5_proxyServer_groupCommands.xml

***Keywords***
check modbus value
    [Arguments]    ${address}     ${type}   ${modbus_Node_Addr}    ${val}
    ${response} =    ModBusMaster read value from holding register   ${address}     ${type}     ${modbus_Node_Addr}
    ${recvdMsg}=    Convert string to json    ${response}
    ${value}=    Get value from json    ${recvdMsg}    $.value
    Should Be Equal As Numbers    ${value}[0]    ${val}


validate point data
    [Arguments]    ${value}    ${type}    ${index}    ${event}
    IF  ${event} == 0
        DNP3M Class0123 poll
    END
    ${data}=    DNP3M read value from DNP3M simulator    ${type}    ${index}
    ${data}=    Convert string to json     ${data.content}
    ${data}=    Get value from json        ${data}           $.point_details
    IF  "${data}" != "[{}]"  
        ${data}=    Get value from json        ${data}[0]        $.value   
        ${data}=    Set variable               ${data}[0]
    ELSE
        ${data}=    Set variable               ${EMPTY}
    END
    Set Suite Variable    ${data_ret}    ${data} 
    Should Be Equal       ${data}        ${value}

cheak if charge point connect failed
    ${response}=    Connect Ocpp ChargePoint simulator   
    Should Be Equal As Numbers    ${response.status_code}    ${500} 

Fetch Response and check if equals 
    [Arguments]  ${St}
    ${response}=  DNP3M Fetch Command Response   ${1}
    ${status}=    Convert To String    ${response.content}
    log    ${status}
    should be equal     ${status}     ${St}
Download Configuration and apply
    [Arguments]    ${configfilelocation}
    ${bundlelocation}=    Make Config Bundle    ${configfilelocation}
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz
    Apply configuration

Check DNP3 Command Status
    [Arguments]    ${address}    ${status}
    ${resp}=    DNP3M Fetch Command Response    ${address}
    Should Be Equal As Strings    ${resp.content}    ${status}


*** Test Cases ***

OCPPServer-Connect
    [Tags]        protocol_ocppmx            
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator 
    ...    AND    make bundle and download configuration     ${config_acceptAllVendors} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8081
    Send Boot Notification          SingleSocketCharger     VendorX
    Wait Until Keyword Succeeds    5x    1s      get response status of Boot Notification
    Should be Equal     ${status}     Accepted

OCPPServer-Disconnect
    [Tags]        protocol_ocppmx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    make bundle and download configuration     ${config_acceptAllVendors} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    ${ocpp_ChargePointID_1_Uri}   ${ocpp_cms_server_Base_URL}
    Connect Ocpp ChargePoint simulator

    Check whether process port established    sgl.hex    8081

    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    sleep    2s
    Wait Until Keyword Succeeds    5x    1s      get response status of Boot Notification
    Should be Equal     ${status}     Accepted

    Disconnect Ocpp ChargePoint simulator

    Check whether process port not established    sgl.hex    8081


OCPPServer-LegacyProtocols-MasterToSlaveMapping
    [Tags]        protocol_ocppmx         
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start ModBusMaster simulator
    ...    AND    start ocpp simulator
    ...    AND    Set Broker IP And Download Configuration     ${config_modbus_dnp3_mqtt_ocpp} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${4}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop ocpp simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=a/b
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=a/b   qos=${0}   timeout=${0}     limit=${1}
    DNP3M connect

    Configure Ocpp ChargePoint simulator    /cp01   ws://${DEV_IP}:${ocpp_connect_port}
    Connect Ocpp ChargePoint simulator
    Send meter value    value=1254     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues 
    ModBusMaster connect   ${DEV_IP}    ${modbus_M_connect_port}   ${modbus_Node_Addr}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${0}     uint16    ${modbus_Node_Addr}    ${1254}


    Send meter value    value=6376     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      v  
    Should Be Equal As Numbers    ${value}    ${6376}


    Send meter value    value=7865     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues
    Wait Until Keyword Succeeds    20x    1s    validate point data    value=7865.0    type=Analog    index=0    event=0 

    Disconnect Ocpp ChargePoint simulator
    
OCPPServer-BootNotificationServiceAcceptance-AcceptAllVendors
    [Tags]        protocol_ocppmx             
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    make bundle and download configuration     ${config_acceptAllVendors} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8081
    Send Boot Notification          SingleSocketCharger     VendorX
    Wait Until Keyword Succeeds    5x    1s      get response status of Boot Notification
    Should be Equal     ${status}     Accepted

OCPPServer-BootNotificationServiceAcceptance-AcceptSpecificVendors-SameVendorInClient
    [Tags]        protocol_ocppmx             
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    make bundle and download configuration     ${config_acceptSpecifiedVendor} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8081
    Send Boot Notification          SingleSocketCharger     VendorX
    Wait Until Keyword Succeeds    5x    1s      get response status of Boot Notification
    Should be Equal     ${status}     Accepted

OCPPServer-AuthorizationServiceAcceptance-AcceptAllIDs
    [Tags]        protocol_ocppmx             
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    make bundle and download configuration     ${config_acceptAllIds} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8081
    Authorize charge point              i0CNBxqSDgZGKDiQMMU6
    Wait Until Keyword Succeeds    5x    1s      get response status of Authorization
    Should be Equal     ${status}     Accepted

OCPPServer-AuthorizationServiceAcceptance-AcceptSpecificIDs-SameIDInServerAndClient
    [Tags]        protocol_ocppmx             
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    make bundle and download configuration     ${config_acceptSpecifiedId} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8081
    Authorize charge point              i0CNBxqSDgZGKDiQMMU6
    Wait Until Keyword Succeeds    5x    1s      get response status of Authorization
    Should be Equal     ${status}     Accepted

OCPPServer-BootNotificationServiceAcceptance-AcceptSpecificVendors-VendorMismatch
    [Tags]        protocol_ocppmx             
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    make bundle and download configuration     ${config_acceptSpecifiedVendor} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8081
    Send Boot Notification          SingleSocket     VendorY
    sleep    3s
    Wait Until Keyword Succeeds    5x    1s      get response status of Boot Notification
    Should be Equal     ${status}     Rejected

OCPPServer-AuthorizationServiceAcceptance-AcceptSpecificIDs-MismatchInIDs
    [Tags]        protocol_ocppmx             
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    make bundle and download configuration     ${config_acceptSpecifiedId} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8081
    Authorize charge point              abcd
    sleep    3s
    Wait Until Keyword Succeeds    5x    1s      get response status of Authorization
    Should be Equal     ${status}     Invalid

OCPPServer-Node-IPAddressOfRemote
    [Tags]        protocol_ocppmx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    Set Ocpp Server IP Address of Remote in configuration file    ${config_OcppConnectionTest}
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    Disconnect Ocpp ChargePoint simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    ${ocpp_ChargePointID_1_Uri}   ${ocpp_cms_server_Base_URL}
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8081
    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    sleep    2s
    Wait Until Keyword Succeeds    5x    1s      get response status of Boot Notification
    Should be Equal     ${status}     Accepted
    
    Authorize charge point          i0CNBxqSDgZGKDiQDDU6
    sleep    2s
    Wait Until Keyword Succeeds    5x    1s      get response status of Authorization
    Should be Equal     ${status}     Accepted              #Authorization ID Matched

OCPPServer-Node-IPAddressOfRemote-DifferentIP
    [Tags]        protocol_ocppmx     
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    Set Ocpp Server IP Address of Remote in configuration file    ${config_OcppConnectionTest}    172.168.10.10   #Setting wrong filter for the charge pointer simulator IP.
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    Disconnect Ocpp ChargePoint simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    ${ocpp_ChargePointID_1_Uri}   ${ocpp_cms_server_Base_URL}
    Connect Ocpp ChargePoint simulator
    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    sleep    1s
    get response payload of Boot Notification
    Should be Equal    ${payload}    ${None}

OCPPServer-Node-ChargePointIdentifier
    [Tags]        protocol_ocppmx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    Set Ocpp Server IP Address of Remote in configuration file    ${config_OcppConnectionTest}
    ...    AND    Set Ocpp Server Node ChargePointID in configuration file      ${test_config_file}    CPtest
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    Disconnect Ocpp ChargePoint simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    ${ocpp_ChargePointID_test_Uri}    ${ocpp_cms_server_Base_URL}
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8081
    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    sleep    2s
    Wait Until Keyword Succeeds    5x    1s      get response status of Boot Notification
    Should be Equal     ${status}     Accepted

OCPPServer-Node-ChargePointIdentifier-WrongCPID
    [Tags]        protocol_ocppmx    
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    Set Ocpp Server IP Address of Remote in configuration file    ${config_OcppConnectionTest}
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    Disconnect Ocpp ChargePoint simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    ${ocpp_ChargePointID_test_Uri}   ${ocpp_cms_server_Base_URL}    #Trying wrong CPID for connection
    Connect Ocpp ChargePoint simulator
    Check whether process port not established    sgl.hex    8081
    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    sleep    2s
    get response payload of Boot Notification
    Should be Equal    ${payload}    ${None}

OCPPServer-Channel-CMSServer-ListenPort
    [Tags]        protocol_ocppmx    
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    Set Ocpp Server IP Address of Remote in configuration file    ${config_OcppConnectionTest}
    ...    AND    Set Ocpp Server Channel CMS Port in configuration file      ${test_config_file}    8182
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    Disconnect Ocpp ChargePoint simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    ${ocpp_ChargePointID_1_Uri}    ws://${ocpp_cms_server_ip}:8182
    Connect Ocpp ChargePoint simulator

    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    sleep    2s
    Wait Until Keyword Succeeds    5x    1s      get response status of Boot Notification
    Should be Equal     ${status}     Accepted
    
    Authorize charge point          i0CNBxqSDgZGKDiQDDU6
    sleep    2s
    Wait Until Keyword Succeeds    5x    1s      get response status of Authorization
    Should be Equal     ${status}     Accepted              #Authorization ID Matched

OCPPServer-Channel-CMSServer-DifferentListenPort
    [Tags]        protocol_ocppmx    
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    Set Ocpp Server IP Address of Remote in configuration file    ${config_OcppConnectionTest}
    ...    AND    Set Ocpp Server Channel CMS Port in configuration file      ${test_config_file}    8182
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    Disconnect Ocpp ChargePoint simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    ${ocpp_ChargePointID_test_Uri}    ${ocpp_cms_server_Base_URL}    #Trying wrong cms server listen port for connection
    cheak if charge point connect failed

    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    sleep    2s
    get response payload of Boot Notification
    Should be Equal    ${payload}    ${None}

OCPPServer-ServerMode-HTTPBasicAuthentication
    [Tags]        protocol_ocppmx    
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    Set Ocpp Server IP Address of Remote in configuration file    ${config_ClientAuthScheme_BasicAuthentication}
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    Disconnect Ocpp ChargePoint simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    ${ocpp_ChargePointID_1_Uri}    ${ocpp_cms_server_Base_URL}    Basicauth=${1}    Usrname=testinguser    Pass=kalki123
    Connect Ocpp ChargePoint simulator

    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    sleep    2s
    Wait Until Keyword Succeeds    5x    1s      get response status of Boot Notification
    Should be Equal     ${status}     Accepted
    
    Authorize charge point          i0CNBxqSDgZGKDiQDDU6
    sleep    2s
    Wait Until Keyword Succeeds    5x    1s      get response status of Authorization
    Should be Equal     ${status}     Accepted              #Authorization ID Matched\

OCPPServer-SecurityModeNone-ClientAuthenticationSchemes-BasicAuthentication-WrongPassword
    [Tags]        protocol_ocppmx    
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    Set Ocpp Server IP Address of Remote in configuration file    ${config_ClientAuthScheme_BasicAuthentication}
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    Disconnect Ocpp ChargePoint simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    ${ocpp_ChargePointID_1_Uri}    ${ocpp_cms_server_Base_URL}    Basicauth=${1}    Usrname=testinguser    Pass=kalki1234
    cheak if charge point connect failed

    Check whether process port not established    sgl.hex    8081

    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    sleep    2s
    get response payload of Boot Notification
    Should be Equal    ${payload}    ${None}

OCPPServer-SecurityModeNone-ClientAuthenticationSchemes-BasicAuthentication-WrongUsername
    [Tags]        protocol_ocppmx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    Set Ocpp Server IP Address of Remote in configuration file    ${config_ClientAuthScheme_BasicAuthentication}
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    Disconnect Ocpp ChargePoint simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    ${ocpp_ChargePointID_1_Uri}    ${ocpp_cms_server_Base_URL}    Basicauth=${1}    Usrname=testinguser123    Pass=kalki1234
    cheak if charge point connect failed

    Check whether process port not established    sgl.hex    8081

    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    sleep    2s
    get response payload of Boot Notification
    Should be Equal    ${payload}    ${None}

OCPPServer-SecurityModeNone-ClientAuthenticationSchemes-None-ChargePointSimulatorConnectsWithUserAndPassword
    [Tags]        protocol_ocppmx 
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    Set Ocpp Server IP Address of Remote in configuration file    ${config_ClientAuthScheme_None}
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    Disconnect Ocpp ChargePoint simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    ${ocpp_ChargePointID_1_Uri}    ${ocpp_cms_server_Base_URL}    Basicauth=${1}    Usrname=testinguser    Pass=kalki123
    Connect Ocpp ChargePoint simulator

    Check whether process port established    sgl.hex    8081

    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    sleep    2s
    Wait Until Keyword Succeeds    5x    1s      get response status of Boot Notification
    Should be Equal     ${status}     Accepted
    
    Authorize charge point          i0CNBxqSDgZGKDiQDDU6
    sleep    2s
    Wait Until Keyword Succeeds    5x    1s      get response status of Authorization
    Should be Equal     ${status}     Accepted              #Authorization ID Matched\

OCPPServer-SecurityModeNone-ClientAuthenticationSchemes-BasicAuthentication-ChargePointSimulatorConnectsWithNone
    [Tags]        protocol_ocppmx
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    Set Ocpp Server IP Address of Remote in configuration file    ${config_ClientAuthScheme_BasicAuthentication}
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    Disconnect Ocpp ChargePoint simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    ${ocpp_ChargePointID_1_Uri}    ${ocpp_cms_server_Base_URL}
    cheak if charge point connect failed

    Check whether process port not established    sgl.hex    8081

    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    sleep    2s
    get response payload of Boot Notification
    Should be Equal    ${payload}    ${None}



OCPPServer-PortNumber
    [Tags]        protocol_ocppmx           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    
    ...    AND    start ModBusMaster simulator
    ...    AND    start ocpp simulator
    ...    AND    Set Ocpp Server IP Address of Remote in configuration file    ${ocpp_port_testCase_8084}
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    

    Configure Ocpp ChargePoint simulator    /cp01   ${ocpp_cms_server_Base_URL}
    cheak if charge point connect failed
    Check whether process port listening    sgl.hex    8084 
    Send meter value    value=1254     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues 
    ModBusMaster connect   ${DEV_IP}    ${modbus_M_connect_port}   ${modbus_Node_Addr}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${0}     uint16    ${modbus_Node_Addr}    ${0}
    Disconnect Ocpp ChargePoint simulator
    Stop_Traff_Monitor
    Set Ocpp Server IP Address of Remote in configuration file    ${ocppmaster_modbusSlave}
    make bundle and download configuration     ${test_config_file} 
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Configure Ocpp ChargePoint simulator    /cp01   ${ocpp_cms_server_Base_URL}
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8081
    Send meter value    value=1254     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues 
    ModBusMaster connect   ${DEV_IP}    ${modbus_M_connect_port}   ${modbus_Node_Addr}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${0}     uint16    ${modbus_Node_Addr}    ${1254}
    Disconnect Ocpp ChargePoint simulator

OCPPServer-SecurityModeNone-ClientAuthenticationSchemes-None
    [Tags]        protocol_ocppmx                
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    
    ...    AND    start ModBusMaster simulator
    ...    AND    start ocpp simulator
    ...    AND    Set Ocpp Server IP Address of Remote in configuration file    ${ocpp_ClientAuth_None}
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /cp01   ${ocpp_cms_server_Base_URL}    TlsMode=0    Basicauth=0    
    Connect Ocpp ChargePoint simulator       
    Check for port established in netstat   sgl.hex   8081
    Send meter value    value=1254     measurand=Energy.Active.Import.Register
    # sleep    3s
    get response message     MeterValues 
    ModBusMaster connect   ${DEV_IP}    ${modbus_M_connect_port}   ${modbus_Node_Addr}     
    Check for port established in netstat   sgl.hex   8081
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${0}     uint16    ${modbus_Node_Addr}    ${1254}
    Disconnect Ocpp ChargePoint simulator

OCPPServer-SecurityModeNone-ClientAuthenticationSchemes-BasicAuthentication
    [Tags]        protocol_ocppmx               
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    
    ...    AND    start ModBusMaster simulator
    ...    AND    start ocpp simulator
    ...    AND    Set Ocpp Server IP Address of Remote in configuration file    ${ocpp_ClientAuth_BasicAuth}
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /cp01   ${ocpp_cms_server_Base_URL}    TlsMode=0    Basicauth=1   Usrname=user    Pass=user    
    Connect Ocpp ChargePoint simulator     
    Check for port established in netstat   sgl.hex   8081
    Send meter value    value=7768     measurand=Energy.Active.Import.Register
    ModBusMaster connect   ${DEV_IP}    ${modbus_M_connect_port}   ${modbus_Node_Addr}     
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${0}     uint16    ${modbus_Node_Addr}    ${7768}
    Disconnect Ocpp ChargePoint simulator


OCPPServer-SecurityMode-TLS-ClientAuthenticationSchemes-None
    [Tags]        protocol_ocppmx           
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    
    ...    AND    start ModBusMaster simulator
    ...    AND    start ocpp simulator
    ...    AND    Put config in Bundle and download configuration     ${ocpp_TLS_None}    ${ocppFilesDir}/configWrapper    ConfigWrapper.tar.gz 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1    wss://${DEV_IP}:8082    TlsMode=1    
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8082
    Send meter value    value=5544     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues 
    ModBusMaster connect   ${DEV_IP}    ${modbus_M_connect_port}   ${modbus_Node_Addr}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${0}     uint16    ${modbus_Node_Addr}    ${5544}
    Disconnect Ocpp ChargePoint simulator

OCPPServer-SecurityMode-TLS-ClientAuthenticationSchemes-BasicAuthentication
    [Tags]        protocol_ocppmx         
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    
    ...    AND    start ModBusMaster simulator
    ...    AND    start ocpp simulator
    ...    AND    Put config in Bundle and download configuration     ${ocpp_TLS_Basicauth}    ${ocppFilesDir}/configWrapper    ConfigWrapper.tar.gz 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1    wss://${DEV_IP}:8082    TlsMode=1     Basicauth=1    Usrname=user    Pass=user
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8082
    Send meter value    value=5544     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues 
    ModBusMaster connect   ${DEV_IP}    ${modbus_M_connect_port}   ${modbus_Node_Addr}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${0}     uint16    ${modbus_Node_Addr}    ${5544}
    Disconnect Ocpp ChargePoint simulator

OCPPServer-SecurityMode-TLS-ClientAuthenticationSchemes-ClientCertificateAuthentication     
    [Tags]        protocol_ocppmx       
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    
    ...    AND    start ModBusMaster simulator
    ...    AND    start ocpp simulator
    ...    AND    Put config in Bundle and download configuration     ${ocpp_TLS_clientauth}    ${ocppFilesDir}/configWrapper    ConfigWrapper.tar.gz 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1    wss://${DEV_IP}:8082    TlsMode=1     Basicauth=1    Usrname=user    Pass=user
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8082
    Send meter value    value=5544     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues 
    ModBusMaster connect   ${DEV_IP}    ${modbus_M_connect_port}   ${modbus_Node_Addr}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${0}     uint16    ${modbus_Node_Addr}    ${5544}
    Disconnect Ocpp ChargePoint simulator

OCPPServer-ProfileRowAddition-MeterValues-EnableEvent
    [Tags]        protocol_ocppmx                 
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start ocpp simulator
    ...    AND    Set Broker IP And Download Configuration     ${config_enableEvent} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${1}
    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}
    Connect Ocpp ChargePoint simulator

    Send meter value    value=5000     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues 
    Wait Until Keyword Succeeds    3x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recvdMsg1}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $.v
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    5000
    ${length}=    Get Length    ${recvdMsg}
    Should Be Equal As Numbers    ${length}    1
    Log    ${length}

    Send meter value    value=5000     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues
    sleep    3s
    ${length}=    Get Length    ${recvdMsg}
    Should Be Equal As Numbers    ${length}    1
    Log    ${length}

    Send meter value    value=3000     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues 
    sleep    3s
    ${length}=    Get Length    ${recvdMsg}
    Should Be Equal As Numbers    ${length}    2
    Log    ${length}
    ${recvdMsg1}=    Set variable    ${recvdMsg}[1]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $['v']
    ${value}=    Set Variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    3000
    Log    ${value}

OCPPServer-ProfileRowAddition-MeterValues-DefaultDeadband                               #Deadband is 0(default value)
    [Tags]        protocol_ocppmx                 
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start ocpp simulator
    ...    AND    Set Broker IP And Download Configuration     ${config_enableEvent} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${1}
    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}
    Connect Ocpp ChargePoint simulator

    Send meter value    value=5000     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues 
    Wait Until Keyword Succeeds    3x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recvdMsg1}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $.v
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    5000
    ${length}=    Get Length    ${recvdMsg}
    Should Be Equal As Numbers    ${length}    1
    Log    ${length}

    Send meter value    value=4999     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues 
    ${recvdMsg1}=    Set variable    ${recvdMsg}[1]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $['v']
    ${value}=    Set Variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    4999
    Log    ${value}
    ${length}=    Get Length    ${recvdMsg}
    Should Be Equal As Numbers    ${length}    2
    Log    ${length}

OCPPServer-ProfileRowAddition-MeterValues-Deadband-ChangeValue                               #Deadband is set as 500
    [Tags]        protocol_ocppmx                 
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start ocpp simulator
    ...    AND    Set Broker IP And Download Configuration     ${config_changeInDeadband} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=KIOE/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=KIOE/Publisher2  qos=${0}  timeout=${0}    limit=${1}
    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}
    Connect Ocpp ChargePoint simulator

    Send meter value    value=5000     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues 
    Wait Until Keyword Succeeds    3x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}    repr=True
    ${recvdMsg1}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $.v
    ${value}=    Set variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    5000
    ${length}=    Get Length    ${recvdMsg}
    Should Be Equal As Numbers    ${length}    1
    Log    ${length}

    Send meter value    value=4999     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues
    sleep    3s
    ${length}=    Get Length    ${recvdMsg}
    Should Be Equal As Numbers    ${length}    1
    Log    ${length}

    Send meter value    value=4499     measurand=Energy.Active.Import.Register
    sleep    3s
    get response message     MeterValues 
    ${recvdMsg1}=    Set variable    ${recvdMsg}[1]
    ${recvdMsg1}=    Convert string to json    ${recvdMsg1} 
    ${value}=    Get value from json    ${recvdMsg1}    $['v']
    ${value}=    Set Variable    ${value}[0]
    Should Be Equal As Numbers    ${value}    4499
    Log    ${value}
    ${length}=    Get Length    ${recvdMsg}
    Should Be Equal As Numbers    ${length}    2
    Log    ${length}

OCPPServer-IEEE2030.5Client-SendMeterValues
    [Tags]        protocol_ocppmx             
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_monitoring}
    ...    AND    Set 2030.5 ip in configuration file       ${config_2030_5_meterValues}
    ...    AND    start ocpp simulator
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_ocpp.tar.gz 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop 2030.5 server
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:8082
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8082
    Send meter value    value=5000     measurand=Energy.Active.Import.Register
    Wait Until Keyword Succeeds     3x    1s    get response message     MeterValues

    ${href}=    get mup href    5A730E38C002AF56568FD084000010C7
    ${V1}=    Wait Until Keyword Succeeds    30x    1s    Get Monitoring point values    ${href}    0000000000020012568ddff9000010c7
    Should Be Equal As Numbers    ${V1}[0000000000020012568ddff9000010c7]    ${5000}

OCPPServer-ProxyMode-HTTPBasicAuthentication
    [Tags]        protocol_ocppmx      not_ready       
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    start ocpp Central System simulator
    ...    AND    Set proxy url in configuration file    ${ocpp_proxy_basicauthentication}     ${ocpp_cms_server_proxy_URL_TLS}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${ocppFilesDir}/configWrapper    ConfigWrapper.tar.gz 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    get logs from ocpp chargepoint simulator
    ...    AND    get logs from ocpp Central System simulator
    ...    AND    stop ocpp simulator
    ...    AND    stop ocpp Central System simulator
    ...    AND    Close all connections

    Configure Ocpp Central System simulator    ListentingPort=8887     TlsMode=1   Basicauth=1    Usrname=user   Pass=pass
    Configure Ocpp ChargePoint simulator    /CP1   wss://${DEV_IP}:8081   TlsMode=1    Basicauth=1    Usrname=user   Pass=pass
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8081
    Check whether process port established    sgl.hex    8887
    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    ${intervel} =   get heartbeat interval of Boot Notification
    Should be Equal     ${intervel}     ${600}

OCPPServer-ProxyMode-NoConnectionToCMSServer-ChargePointDisconnected
    [Tags]        protocol_ocppmx             
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    start ocpp Central System simulator
    ...    AND    Set proxy url in configuration file    ${config_proxyMode_noConnectionToCMS}     ws://1.1.1.1:8083
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp Central System simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:8082
    Connect Ocpp ChargePoint simulator
    Configure Ocpp Central System simulator    ListentingPort=8083   
    
    Check whether process port established    sgl.hex    8082
    Check whether process port not established   sgl.hex    8083
    Check for Memory Leak
    
OCPPServer-DiagnosticPoints
    [Tags]        protocol_ocppmx             
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start ocpp simulator
    ...    AND    Set Broker IP And Download Configuration     ${ocpp_DiagnosticPoints} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=a/b
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=a/b   qos=${0}   timeout=${0}     limit=${1}
    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:8082
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8082
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      value  
    Should Be Equal As Numbers    ${value}    ${1}
    

OCPPServer-ProxyMode-CMSEndPointUrl-Connect
    [Tags]        protocol_ocppmx              
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    start ocpp Central System simulator
    ...    AND    Set proxy url in configuration file    ${ocpp_proxy_basicauth}     ${ocpp_cms_server_proxy_URL}
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    stop ocpp Central System simulator
    ...    AND    Close all connections

    Configure Ocpp Central System simulator    ListentingPort=8887     TlsMode=0   Basicauth=0    Usrname=user   Pass=pass
    
    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:8081   Basicauth=0    Usrname=user   Pass=pass
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8887
    Check whether process port established    sgl.hex    8081
    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    Wait Until Keyword Succeeds    5x    1s      get heartbeat interval of Boot Notification
    ${intervel} =   get heartbeat interval of Boot Notification
    Should be Equal     ${intervel}     ${600}

OCPPServer-ProxyServer-ConnectionFromChargePoint
    [Tags]        protocol_ocppmx             
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    start ocpp Central System simulator
    ...    AND    Set proxy url in configuration file    ${ocpp_proxy_basicauth}     ${ocpp_cms_server_proxy_URL}
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    stop ocpp Central System simulator
    ...    AND    Close all connections

    Configure Ocpp Central System simulator    ListentingPort=8887     TlsMode=0   Basicauth=0    Usrname=user   Pass=pass
    
    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:8081   Basicauth=0    Usrname=user   Pass=pass
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8887
    Check whether process port established    sgl.hex    8081
    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    Wait Until Keyword Succeeds    5x    1s      get heartbeat interval of Boot Notification
    ${intervel} =   get heartbeat interval of Boot Notification
    Should be Equal     ${intervel}     ${600}

OCPPServer-ProxyServer-ChargePointDisconnected
    [Tags]        protocol_ocppmx             
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    start ocpp Central System simulator
    ...    AND    Set proxy url in configuration file    ${ocpp_proxy_basicauth}     ${ocpp_cms_server_proxy_URL}
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    stop ocpp Central System simulator
    ...    AND    Close all connections

    Configure Ocpp Central System simulator    ListentingPort=8887     TlsMode=0   Basicauth=0    Usrname=user   Pass=pass
    
    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:8081   Basicauth=0    Usrname=user   Pass=pass
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8887
    Check whether process port established    sgl.hex    8081
    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    Wait Until Keyword Succeeds    5x    1s      get heartbeat interval of Boot Notification
    ${intervel} =   get heartbeat interval of Boot Notification
    Should be Equal     ${intervel}     ${600}
    Disconnect Ocpp ChargePoint simulator
    Check whether process port not established    sgl.hex    8887
    Check whether process port not established    sgl.hex    8081

OCPPServer-ProxyMode-DisconnectFromCMSServer
    [Tags]        protocol_ocppmx             
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    start ocpp Central System simulator
    ...    AND    Set proxy url in configuration file    ${ocpp_proxy_basicauth}     ${ocpp_cms_server_proxy_URL}
    ...    AND    make bundle and download configuration     ${test_config_file} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    stop ocpp Central System simulator
    ...    AND    Close all connections

    Configure Ocpp Central System simulator    ListentingPort=8887     TlsMode=0   Basicauth=0    Usrname=user   Pass=pass
    
    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:8081   Basicauth=0    Usrname=user   Pass=pass
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8887
    Check whether process port established    sgl.hex    8081
    Send Boot Notification          ${ocpp_CPModel_Default}     ${ocpp_CPVendor_Default}
    Wait Until Keyword Succeeds    5x    1s      get heartbeat interval of Boot Notification
    ${intervel} =   get heartbeat interval of Boot Notification
    Should be Equal     ${intervel}     ${600}
    Disconnect Ocpp ChargePoint simulator
    Check whether process port not established    sgl.hex    8887
    Check whether process port not established    sgl.hex    8081


OCPPServer-HeartBeatInterval
    [Tags]        protocol_ocppmx            
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    make bundle and download configuration     ${config_acceptAllVendors} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}
    Connect Ocpp ChargePoint simulator
    Send Boot Notification          SingleSocketCharger     VendorX
    Wait Until Keyword Succeeds    5x    1s      get response status of Boot Notification
    Should be Equal     ${status}     Accepted
    Wait Until Keyword Succeeds    5x    1s      get heartbeat interval of Boot Notification
    ${intervel} =   get heartbeat interval of Boot Notification
    Should be Equal     ${intervel}     ${30}
    Send Heart Beat
    sleep    1s
    ${status} =      get status of heartbeat
    Should be Equal     ${status}     Success
    Sleep   5s
    Send Heart Beat
    sleep   1s
    ${status} =      get status of heartbeat
    Should be Equal     ${status}     Success
    Sleep    5s
    sleep    1s
    Send Heart Beat
    ${status} =      get status of heartbeat
    Should be Equal     ${status}     Success

OCPPServer-CMSServer-SetChargingProfile-BasicCommunication-IEEE2030.5-GroupCommands
    [Tags]        protocol_ocppmx                     
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_groupCommands}
    ...    AND    Schedule controls in server db file    ${serverdbDir}/2030_5_ocppServer_scheduledCtrl.xml    ${10}
    ...    AND    Set 2030.5 ip in configuration file       ${config_groupCommands}
    ...    AND    start ocpp simulator
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_ocpp.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop 2030.5 server
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:8084
    Connect Ocpp ChargePoint simulator
    Sleep   12s
    Get ChargingProfile
    ${duration}=    Get Values From SetChargingProfile    csChargingProfiles.chargingSchedule.duration
    Should Be Equal As Numbers    ${duration}    50

OCPPServer-ProxyServer-SetChargingProfile-BasicCommunication-IEEE2030.5-GroupCommands
    [Tags]        protocol_ocppmx                  
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    start ocpp Central System simulator
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_proxyMode_groupCommands}
    ...    AND    Schedule controls in server db file    ${serverdbDir}/2030_5_ocppProxyServer_groupCommands.xml    ${25}
    ...    AND    Set 2030.5 ip in configuration file       ${config_proxyMode_groupCommands}
    ...    AND    Set proxy url in configuration file    ${test_config_file}     ${ocpp_cms_server_proxy_URL}
    ...    AND    Put config in Bundle and download configuration     ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_ocpp.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop 2030.5 server
    ...    AND    stop ocpp simulator
    ...    AND    stop ocpp Central System simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:8084
    Connect Ocpp ChargePoint simulator
    Configure Ocpp Central System simulator    ListentingPort=8887   
    
    Check whether process port established    sgl.hex    8084
    Check whether process port established   sgl.hex    8887
    Sleep   33s
    Get ChargingProfile
    ${duration}=    Get Values From SetChargingProfile    csChargingProfiles.chargingSchedule.duration
    Should Be Equal As Numbers    ${duration}    50
    

OCPPServer-CMSServer-SetChargingProfile-LegacyCommandFromModbus
    [Tags]        protocol_ocppmx          
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    
    ...    AND    start ModBusMaster simulator
    ...    AND    start ocpp simulator
    ...    AND    Put config in Bundle and download configuration     ${config_legacy_setChargingProfile}    ${ocppFilesDir}/configWrapper    ConfigWrapper.tar.gz 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions

    Configure Ocpp ChargePoint simulator    /CP1    ws://${DEV_IP}:8082     
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8082
    ModBusMaster connect   ${DEV_IP}    ${modbus_M_connect_port}   ${modbus_Node_Addr}
    ModBusMaster write value to holding register    ${0}     uint16    ${1234}    ${modbus_Node_Addr}
    Get ChargingProfile
    ${duration}=    Get Values From SetChargingProfile    csChargingProfiles.chargingSchedule.duration
    Should Be Equal As Numbers    ${duration}    1234

OCPPServer-CMSServer-SetChargingProfile-LegacyCommandFromDNP3
    [Tags]        protocol_ocppmx                
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start ocpp simulator
    ...    AND    make bundle and download configuration     ${config_dnp3_setChargingProfile} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions

    Configure Ocpp ChargePoint simulator    /CP1    ws://${DEV_IP}:8082     
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8082
    DNP3M connect
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${12}
    sleep    2s
    Get ChargingProfile
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals     SUCCESS
    ${duration}=    Get Values From SetChargingProfile    csChargingProfiles.chargingSchedule.duration
    Should Be Equal As Numbers    ${duration}    12


OCPPServer-ProxyServer-SetChargingProfile-LegacyCommandFromModbus     
    [Tags]        protocol_ocppmx                       
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    
    ...    AND    start ModBusMaster simulator
    ...    AND    start ocpp simulator
    ...    AND    start ocpp Central System simulator
    ...    AND    Set proxy url in configuration file    ${config_proxyMode_legacyCommands}    ${ocpp_cms_server_proxy_URL}
    ...    AND    make bundle and download configuration     ${test_config_file}    
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop ocpp simulator
    ...    AND    stop ocpp Central System simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions
   
    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:8082
    Connect Ocpp ChargePoint simulator
    Configure Ocpp Central System simulator    ListentingPort=8887   
    
    Check whether process port established    sgl.hex    8082
    Check whether process port established   sgl.hex    8887

    ModBusMaster connect   ${DEV_IP}    ${modbus_M_connect_port}   ${modbus_Node_Addr}
    ModBusMaster write value to holding register    ${0}     uint16    ${1234}    ${modbus_Node_Addr}
    Get ChargingProfile
    ${duration}=    Get Values From SetChargingProfile    csChargingProfiles.chargingSchedule.duration
    Should Be Equal As Numbers    ${duration}    1234

OCPPServer-ProxyServer-SetChargingProfile-LegacyCommandFromDNP3
    [Tags]        protocol_ocppmx                   
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}    enable_unsol=1
    ...    AND    start ocpp simulator
    ...    AND    start ocpp Central System simulator
    ...    AND    Set proxy url in configuration file    ${config_proxyMode_dnp3Commands}     ${ocpp_cms_server_proxy_URL}
    ...    AND    make bundle and download configuration     ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    stop ocpp Central System simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    ...    AND    post teardown actions

    Configure Ocpp ChargePoint simulator    /CP1    ws://${DEV_IP}:8082     
    Connect Ocpp ChargePoint simulator
    Configure Ocpp Central System simulator    ListentingPort=8887   
    
    Check whether process port established    sgl.hex    8082
    Check whether process port established   sgl.hex    8887
    DNP3M connect
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${12}
    sleep    2s
    Get ChargingProfile
    wait until keyword Succeeds     10x    1s    Fetch Response and check if equals     SUCCESS
    ${duration}=    Get Values From SetChargingProfile    csChargingProfiles.chargingSchedule.duration
    Should Be Equal As Numbers    ${duration}    12

OCPPServer-ProxyServerMode-ExternalCMSServerAndChargePoint-ModbusMapping
    [Tags]        protocol_ocppmx                        
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    
    ...    AND    start ModBusMaster simulator
    ...    AND    start ocpp simulator
    ...    AND    start ocpp Central System simulator
    ...    AND    Set proxy url in configuration file    ${config_proxyServer_modbusMapping}    ${ocpp_cms_server_proxy_URL}
    ...    AND    make bundle and download configuration     ${test_config_file}    
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop ocpp simulator
    ...    AND    stop ocpp Central System simulator
    ...    AND    Close all connections
   
    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:8082
    Connect Ocpp ChargePoint simulator
    Configure Ocpp Central System simulator    ListentingPort=8887   
    
    Check whether process port established    sgl.hex    8082
    Check whether process port established   sgl.hex    8887

    ModBusMaster connect   ${DEV_IP}    ${modbus_M_connect_port}   ${modbus_Node_Addr}
    ModBusMaster write value to holding register    ${0}     uint16    ${1234}    ${modbus_Node_Addr}
    Get ChargingProfile
    ${duration}=    Get Values From SetChargingProfile    csChargingProfiles.chargingSchedule.duration
    Should Be Equal As Numbers    ${duration}    1234

OCPPServer-ProfileRowAddition-MeterValues-MeasurandsOtherThanNA-NoPhaseDependancy
    [Tags]        protocol_ocppmx              
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    start ocpp simulator
    ...    AND    Put config in Bundle and download configuration     ${config_measurands_modbusMapping}    ${ocppFilesDir}/configWrapper    ConfigWrapper.tar.gz 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${4}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:8081
    Connect Ocpp ChargePoint simulator
    ModBusMaster connect   ${DEV_IP}    ${modbus_M_connect_port}   ${modbus_Node_Addr}
    Send meter value    value=10     measurand=Energy.Active.Import.Register
    Send meter value    value=20     measurand=Energy.Active.Export.Register
    Send meter value    value=30     measurand=Energy.Reactive.Export.Register
    Send meter value    value=40     measurand=Energy.Reactive.Import.Register
    Send meter value    value=50     measurand=Energy.Active.Export.Interval
    Send meter value    value=60     measurand=Energy.Active.Import.Interval
    Send meter value    value=70     measurand=Energy.Reactive.Export.Interval
    Send meter value    value=80     measurand=Energy.Reactive.Import.Interval
    Send meter value    value=90     measurand=SoC
    Send meter value    value=100    measurand=RPM
    
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${0}     uint16    ${modbus_Node_Addr}    ${10}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${1}     uint16    ${modbus_Node_Addr}    ${20}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${2}     uint16    ${modbus_Node_Addr}    ${30}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${3}     uint16    ${modbus_Node_Addr}    ${40}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${4}     uint16    ${modbus_Node_Addr}    ${50}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${5}     uint16    ${modbus_Node_Addr}    ${60}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${6}     uint16    ${modbus_Node_Addr}    ${70}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${7}     uint16    ${modbus_Node_Addr}    ${80}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${8}     uint16    ${modbus_Node_Addr}    ${90}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${9}     uint16    ${modbus_Node_Addr}    ${100}

OCPPServer-ProfileRowAddition-MeterValues-MeasurandsWithPhaseDependancy
    [Tags]        protocol_ocppmx              
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ModBusMaster simulator
    ...    AND    start ocpp simulator
    ...    AND    Put config in Bundle and download configuration     ${config_measurandsWithPhase_modbusMapping}    ${ocppFilesDir}/configWrapper    ConfigWrapper.tar.gz 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${4}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    ModBusMaster diconnect    
    ...    AND    stop ModBusMaster simulator
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:8081
    Connect Ocpp ChargePoint simulator
    ModBusMaster connect   ${DEV_IP}    ${modbus_M_connect_port}   ${modbus_Node_Addr}

    Send meter value    value=10     measurand=Power.Active.Export
    Send meter value    value=20     measurand=Power.Active.Import
    Send meter value    value=30     measurand=Power.Offered
    Send meter value    value=40     measurand=Power.Reactive.Export
    Send meter value    value=50     measurand=Power.Reactive.Import
    Send meter value    value=60     measurand=Power.Factor
    Send meter value    value=70     measurand=Current.Import
    Send meter value    value=80     measurand=Current.Export
    Send meter value    value=90     measurand=Current.Offered
    Send meter value    value=100    measurand=Voltage
    Send meter value    value=110    measurand=Frequency
    Send meter value    value=120    measurand=Temperature

    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${0}     uint16    ${modbus_Node_Addr}    ${10}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${1}     uint16    ${modbus_Node_Addr}    ${20}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${2}     uint16    ${modbus_Node_Addr}    ${30}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${3}     uint16    ${modbus_Node_Addr}    ${40}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${4}     uint16    ${modbus_Node_Addr}    ${50}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${5}     uint16    ${modbus_Node_Addr}    ${60}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${6}     uint16    ${modbus_Node_Addr}    ${70}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${7}     uint16    ${modbus_Node_Addr}    ${80}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${8}     uint16    ${modbus_Node_Addr}    ${90}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${9}     uint16    ${modbus_Node_Addr}    ${100}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${10}    uint16    ${modbus_Node_Addr}    ${110}
    Wait Until Keyword Succeeds    15x    1s    check modbus value      ${11}    uint16    ${modbus_Node_Addr}    ${120}

OCPPServer-StopTransaction-InvalidTransactionIdFromClient
    [Tags]        protocol_ocppmx             
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    make bundle and download configuration     ${config_ocppServer_invalidTransactionId} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}
    Connect Ocpp ChargePoint simulator
    Check whether process port established    sgl.hex    8081
    Start Transaction             i0CNBxqSDgZGKDiQMMU6     1     1725
    get response message         StartTransaction
    Stop Transaction             1725          WrongId=1
    get response message         StopTransaction
    get response status of Stop Transaction
    Should be Equal     ${status}     Invalid


OCPPServer-MultipleConnectionsOnSameNode-SameChargePointID
    [Tags]        protocol_ocppmx                
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator    simulation=${0}     simport=${3544}   
    ...    AND    start ocpp simulator    simulation=${0}     simport=${7369}    dockerimagename=cp65r
    ...    AND    make bundle and download configuration     ${config_acceptAllVendors} 
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    stop ocpp simulator    dockerimagename=cp65r
    ...    AND    Close all connections

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}     ocpp_simulator_rest_port=7369
    Connect Ocpp ChargePoint simulator       ocpp_simulator_rest_port=7369
    Check whether process port established    sgl.hex    8081
    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}   
    Connect Ocpp ChargePoint simulator  
    Check whether process port established    sgl.hex    8081
    Send Boot Notification          SingleSocketCharger     VendorX
    Wait Until Keyword Succeeds    5x    1s      get response status of Boot Notification
    Should be Equal     ${status}     Accepted

OCPPServer- CMSServerMode-TCPConnectionEstablished-MultipleOCPPClients-FDLeakCheck
    [Tags]        protocol_ocppmx              
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator    simulation=${0}     simport=${3544}   
    ...    AND    start ocpp simulator    simulation=${0}     simport=${7369}    dockerimagename=cp65r
    ...    AND    make bundle and download configuration     ${config_ocppServer_FDLeakCheck} 

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    stop ocpp simulator    dockerimagename=cp65r
    ...    AND    Close all connections

    Apply configuration
    ${count}=    get FD count
    Log    ${count}
    Start_Traff_Monitor    ${1}    ${2}
    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}     ocpp_simulator_rest_port=7369
    Connect Ocpp ChargePoint simulator       ocpp_simulator_rest_port=7369
    Check whether process port established    sgl.hex    8081
    Configure Ocpp ChargePoint simulator    /CP2   ws://${DEV_IP}:${ocpp_connect_port}      ocpp_simulator_rest_port=3544  
    Connect Ocpp ChargePoint simulator       ocpp_simulator_rest_port=3544  

    Disconnect Ocpp ChargePoint simulator       ocpp_simulator_rest_port=3544  
    Disconnect Ocpp ChargePoint simulator       ocpp_simulator_rest_port=7369
    Check whether process port not established    sgl.hex    8081

    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${ocpp_connect_port}     ocpp_simulator_rest_port=7369
    Connect Ocpp ChargePoint simulator       ocpp_simulator_rest_port=7369
    Check whether process port established    sgl.hex    8081
    Disconnect Ocpp ChargePoint simulator       ocpp_simulator_rest_port=7369
    Check whether process port not established    sgl.hex    8081

    Sleep    3s
    ${count1}=    get FD count
    Log    ${count1}

    ${count_final}=    Evaluate    ${count1} - ${count}
    Should be Equal    ${count_final}    ${1}

OCPPServer- ProxyMode-TCPConnectionEstablished-MultipleOCPPClients-FDLeakCheck
    [Tags]        protocol_ocppmx              
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator    simulation=${0}
    ...    AND    start ocpp Central System simulator
    ...    AND    Set proxy url in configuration file    ${config_proxyServer_FDLeakCheck}    ${ocpp_cms_server_proxy_URL}
    ...    AND    make bundle and download configuration     ${test_config_file}    

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Stop_Traff_Monitor
    ...    AND    stop ocpp simulator
    ...    AND    stop ocpp Central System simulator
    ...    AND    Close all connections

    Apply configuration
    ${count1}=    get FD count
    Log    ${count1}
    Start_Traff_Monitor    ${1}    ${2}

    Configure Ocpp Central System simulator    ListentingPort=8887   
    

    ${count2}=    get FD count
    Log    ${count2}
    
    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:8082
    Connect Ocpp ChargePoint simulator
    
    ${count3}=    get FD count
    Log    ${count3}

    Check whether process port established   sgl.hex    8887
    Check whether process port established   sgl.hex    8082

    Disconnect Ocpp ChargePoint simulator 
    Check whether process port not established    sgl.hex    8082
    
    Sleep    3s
    ${count4}=    get FD count
    Log    ${count4}
    
    ${count_final}=    Evaluate    ${count4} - ${count2}
    Should be Equal    ${count_final}    ${2}

OCPPServer-DNP3slave-CommandTimeout
    [Tags]        protocol_ocppmx   not_ready
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  8087    ${EXT_DEV_IP}    8000    host
    ...    AND    Put config in Bundle and download configuration     ${config_ocpp_dnp3_CommandTimeout}    ${ocppFilesDir}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
 
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop ocpp simulator
    ...    AND    stop DNP3M simulator
    ...    AND    stop portForwarder
    ...    AND    Close all connections
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    post teardown actions
 
    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${8087}
    Connect Ocpp ChargePoint simulator
    Wait Until Keyword Succeeds    20x    1s    Check for port established in netstat in testDevice    sgl.hex    8087
    DNP3M connect
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${12}
    Wait Until Keyword Succeeds    10x    1s    Check DNP3 Command Status    ${1}    SUCCESS
    Get ChargingProfile
    ${value}=    Get Values From limit of SetChargingProfile    csChargingProfiles.chargingSchedule.chargingSchedulePeriod[0].limit
    Should Be Equal As Numbers    ${value}    12
 
    pause portForwarder
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${65}
    Wait Until Keyword Succeeds    15x    1s    Check DNP3 Command Status    ${1}    TIMEOUT

    resume portForwarder
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${89}
    Wait Until Keyword Succeeds    15x    1s    Check DNP3 Command Status    ${1}    SUCCESS
    Get ChargingProfile
    ${value}=    Get Values From limit of SetChargingProfile    csChargingProfiles.chargingSchedule.chargingSchedulePeriod[0].limit
    Should Be Equal As Numbers    ${value}    89

OCPPServer-DNP3slave-CommandFailure
    [Tags]        protocol_ocppmx    not_ready   
    [Setup]       Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start ocpp simulator
    ...    AND    start DNP3M simulator
    ...    AND    configure DNP3M    ${DNPMasterDestip}    ${DNPMasterDestport}
    ...    AND    Put config in Bundle and download configuration     ${config_ocpp_dnp3_CommandTimeout}    ${ocppFilesDir}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
 
    [Teardown]    Run Keywords    fetch log and check leak
    ...    AND    stop ocpp simulator
    ...    AND    stop DNP3M simulator
    ...    AND    Close all connections
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    post teardown actions
 
    Configure Ocpp ChargePoint simulator    /CP1   ws://${DEV_IP}:${8000}
    Connect Ocpp ChargePoint simulator
    Wait Until Keyword Succeeds    20x    1s    Check for port established in netstat in testDevice    sgl.hex    8000
    DNP3M connect
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${12}
    Wait Until Keyword Succeeds    10x    1s    Check DNP3 Command Status    ${1}    SUCCESS
    Get ChargingProfile
    ${value}=    Get Values From limit of SetChargingProfile    csChargingProfiles.chargingSchedule.chargingSchedulePeriod[0].limit
    Should Be Equal As Numbers    ${value}    12
    
    stop ocpp simulator  
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${65}
    Wait Until Keyword Succeeds    15x    1s    Check DNP3 Command Status    ${1}    NOT_SUPPORTED
    
    start ocpp simulator 
    Wait Until Keyword Succeeds    20x    1s    Check for port established in netstat in testDevice    sgl.hex    8000 
    DNP3M Execute Command       DirectOperate-Analog    ${1}     Int32    ${89}
    Wait Until Keyword Succeeds    15x    1s    Check DNP3 Command Status    ${1}    SUCCESS
    Get ChargingProfile
    ${value}=    Get Values From limit of SetChargingProfile    csChargingProfiles.chargingSchedule.chargingSchedulePeriod[0].limit 
    Should Be Equal As Numbers    ${value}    89