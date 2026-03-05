*** Settings ***
Resource                ../../GlobalResources/OcppSimulator.robot
Resource                ../../GlobalResources/OcppCentralSystemSimulator.robot

*** Variables ***
#Ocpp Charge Point Simulator Variables
${ocpp_connect_port}                       8081
${ocpp_connect_TLS_port}                   8081
${ocpp_connect_proxy_port}                 8887
${ocpp_connect_TLS_port}                   8887
${ocpp_simulator_tag_name}                 chargepointdocker:V3
${ocpp_centralsystem_tag_name}             centralsystemdocker:V1
${ocpp_cms_server_ip}                      ${DEV_IP}
${ocpp_cms_proxy_ip}                       ${EXT_DEV_IP}
${ocpp_cms_server_Base_URL}                ws://${ocpp_cms_server_ip}:${ocpp_connect_port}
${ocpp_cms_server_Base_URL_TLS}            wss://${ocpp_cms_server_ip}:${ocpp_connect_TLS_port}
${ocpp_cms_server_proxy_URL}               ws://${ocpp_cms_proxy_ip}:${ocpp_connect_proxy_port}
${ocpp_cms_server_proxy_URL_TLS}           wss://${ocpp_cms_proxy_ip}:${ocpp_connect_proxy_port}
${ocpp_ChargePointID_1_Uri}                /CP1
${ocpp_ChargePointID_2_Uri}                /CP2
${ocpp_ChargePointID_test_Uri}             /CPtest
${ocpp_CPVendor_Default}                   VendorX
${ocpp_CPModel_Default}                    SingleSocketCharger

#Modbus Master Variables
${modbus_M_connect_port}                   1506
${modbus_Node_Addr}                        1

#Mqtt Broker Variables
${broker_address}                          ${EXT_DEV_IP}
${broker_port}                             ${1883}

#Dnp3 Master Variables
${DNPMasterDestport}                       ${20000}
${DNPMasterDestip}                         ${DEV_IP}

*** Keywords ***

Set Ocpp Server IP Address of Remote in configuration file
    [Arguments]    ${configfilelocation}    ${IP_Of_Remote}=${ocpp_simulator_ip}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IP    ${IP_Of_Remote}    Type    IP    Node    DisplayName     Node_1
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set Ocpp Server Node ChargePointID in configuration file
    [Arguments]    ${configfilelocation}    ${ChargePointID}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    CPID    ${ChargePointID}    Type    CPID    Node    DisplayName     Node_1
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set Ocpp Server Channel CMS Port in configuration file
    [Arguments]    ${configfilelocation}    ${listen_port}=${ocpp_connect_port}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    PORT    ${listen_port}    Type    PORT    Channel    Name     OCPP CMS Master
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set proxy url in configuration file
    [Arguments]    ${configfilelocation}    ${CSIP}=${ocpp_cms_server_proxy_URL}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    CSMSIP    ${CSIP}    Type    CSMSIP    Channel    Name     OCPP CMS Master
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}