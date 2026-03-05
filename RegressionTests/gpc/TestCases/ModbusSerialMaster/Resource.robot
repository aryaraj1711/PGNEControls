*** Settings ***
Resource                ../../GlobalResources/ModbusSimulatorResource.robot
Library                 ../../../Libs/DNP_master_and_mqtt_subscriber.py
Library                 MQTTLibrary
Resource                ../IEEE2030.5/Resource.robot

*** Variables ***
${sudo}     true    
${SERIAL_IP}       ${DEV_IP}
${SERIAL_PWD}     ${PASSWORD}
${SERIAL_USR}        ${USERNAME}
${scheduleTransfer_simulator_rest_port}     8084
${substring}        Status: install ok installed

*** Keywords ***
make virtual com port pairs
    [Arguments]         ${com0}     ${com1}
    Destroy virtual com port pairs     ${com0}     ${com1}
    # Create a pair of virtual serial ports for SERIAL COMMUNICATION
    Open Connection And Log In    ${SERIAL_IP}    ${SERIAL_USR}    ${SERIAL_PWD}
    #on default port pairs are with rs 232, 8 data bits, 1 stop bits and parity is none
    start command    sudo socat -d -d pty,raw,echo=0,link=${com0},b9600,group=dialout,mode=660 pty,raw,echo=0,link=${com1},b9600,group=dialout,mode=660       sudo=${sudo}    sudo_password=${SERIAL_PWD}
    Sleep    1s

    ${port_number}=    Split String    ${com0}    /
    ${port_0}=    Execute command    ls -la /dev|grep "${port_number}[1]"    sudo=${sudo}    sudo_password=${SERIAL_PWD}    return_stdout=True
    Should contain      ${port_0}          ${port_number}[1]
    
    ${port_number}=    Split String    ${com1}    /
    ${port_1}=    Execute command    ls -la /dev|grep "${port_number}[1]"    sudo=${sudo}    sudo_password=${SERIAL_PWD}    return_stdout=True
    Should contain        ${port_1}     ${port_number}[1]
    Close Connection
Destroy virtual com port pairs
# Destroy the created virtual serial ports
    [Arguments]         ${com0}     ${com1}
    Open Connection And Log In    ${SERIAL_IP}    ${SERIAL_USR}    ${SERIAL_PWD}
    Execute command    killall socat    sudo=${sudo}    sudo_password=${SERIAL_PWD}
    Execute command    rm -f ${com0} ${com1}    sudo=${sudo}    sudo_password=${SERIAL_PWD}
    Close Connection
Set suite variables for serial communication
    Set Suite Variable     ${scheduleTransfer_simulator_ip}        ${SERIAL_IP}
    Set Suite Variable     ${scheduleTransfer_simulator_username}        ${SERIAL_USR}
    Set Suite Variable     ${scheduleTransfer_Simulator_PWD}        ${SERIAL_PWD}
    Set Suite Variable     ${scheduleTransfer_Simulator_PWD}        ${SERIAL_PWD}
    Set Suite Variable     ${alias_external}        main
    Set Suite Variable      ${schedule_transfer_base_url}                         http://${SERIAL_IP}:${scheduleTransfer_simulator_rest_port}

Install App Package in Linux
    [Arguments]    ${app}     ${IP}     ${USR}      ${PSWD}     ${ext}      ${pkg}=${None}   
    ${curr_conn}=    Get Connection     
    Open Connection and Login    ${IP}    ${USR}    ${PSWD}    ${ext}
    ${status}=      Execute command    dpkg -s socat        return_stdout=true
    ${result}=    Run Keyword And Return Status    Should Contain    ${status}     ${substring}    
    IF   '${result}' == 'False'
        Log to Console    ${\n}Installing ${app}...
        Run Keyword If  ${pkg} is ${None}     Execute Command  apt-get -y install ${app}    sudo=${sudo}    sudo_password=${PSWD}
        ...    ELSE    Execute Command  apt-get -y install ${app}:${pkg}    sudo=${sudo}    sudo_password=${PSWD}
        Log to Console    ${\n}Installed ${app}.
        ${stdout}    ${rc}=    Execute Command    command -v ${app}    return_stdout=True    return_rc=True
        Run Keyword If    ${rc}==${0}    Log    ${app} return status ${stdout} return code is ${rc}
        ...    ELSE    Fail    ${app} not found, please install ${app} to continue.
    ELSE
        Log     Already socat installed 
    END
    Switch connection with alias    ${curr_conn.alias}

Set broker ip and comport in configuration file
    [Arguments]    ${configfilelocation}       ${Interfacename}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    VALUE     ${Interfacename}    parent=COM
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}