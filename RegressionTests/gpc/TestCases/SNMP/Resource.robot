*** Settings ***
Library            SnmpLibrary
Resource           ../../GlobalResources/Resource.robot
Library            JSONLibrary
Library            Process
Library            MQTTLibrary


*** Variables ***
${SNMP_File_DIR}                         ${TestFilesCommonDir}/SNMP
${SNMP_SCTConf_DIR}                      ${SNMP_File_DIR}/sct_configuration
${SNMP_conf}                             ${SNMP_SCTConf_DIR}/mqtt_snmptest.xml
${snmp_dockerfile_location1}             ${LibsDir}/snmp/agentsnmp.tar.gz
${snmp_dockerfile_location2}             ${LibsDir}/snmp/newagentsnmp.tar.gz
${snmp_dockfile_name}                    newagentsnmp.tar.gz
${snmp_sudo}                             true
 
*** Keywords ***
Set ip in SNMP Manager
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IPADDR    ${EXT_DEV_IP}    Type    IPADDR    Channel    DisplayName    Channel-1 SNMP Manager
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

Set port for SNMP Manager
    [Arguments]    ${configfilelocation}    ${port}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    PORT    ${port}    Type    PORT    Node    DisplayName    Node_1
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

Set ip multiple times in SNMP Manager
    [Arguments]    ${configfilelocation}
    ${changed}     ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    IPADDR    ${EXT_DEV_IP}    Type    IPADDR    Node    DisplayName    Node_1
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}
    ${changed}     ${modifiedConfiglocation}=    Change Tag Value In Config    ${test_config_file}    IPADDR    ${EXT_DEV_IP}    Type    IPADDR    Node    DisplayName    Node_2
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}
    ${changed}     ${modifiedConfiglocation}=    Change Tag Value In Config    ${test_config_file}    IPADDR    ${EXT_DEV_IP}    Type    IPADDR    Node    DisplayName    Node_3
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

Set ports for SNMP Manager nodes
    [Arguments]    ${configfilelocation}    ${port1}    ${port2}    ${port3}    
    ${changed}     ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    PORT    ${port1}    Type    PORT    Node    DisplayName    Node_1
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}
    ${changed}     ${modifiedConfiglocation}=    Change Tag Value In Config    ${test_config_file}    PORT    ${port2}    Type    PORT    Node    DisplayName    Node_2
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}
    ${changed}     ${modifiedConfiglocation}=    Change Tag Value In Config    ${test_config_file}    PORT    ${port3}    Type    PORT    Node    DisplayName    Node_3
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

Set ip for MQTT publisher
    [Arguments]    ${configfilelocation}    ${EXT_DEV_IP}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${EXT_DEV_IP}    Type    URL    Channel    DisplayName    Channel-2 MQTT Peer
    Should be equal    ${changed}    ${TRUE}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

Initiate snmp agent
    [Arguments]    ${value}    ${port_number}    ${dockername}    ${docker_imagename}
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    stop SNMP docker       ${docker_imagename}
    ${dockererror}=         Execute command    docker run --name ${dockername} -d -p ${port_number}:${port_number}/udp -e Port=${port_number} -e Value=${value} ${docker_imagename}    return_stdout=${false}    return_rc=${true}    return_stderr=${true}          
    Log To Console         ${dockererror} 

Initiate snmp agent multiple node
    [Arguments]    ${port_number1}  ${port_number2}   ${port_number3}    ${dockername1}    ${dockername2}   ${dockername3}    ${Value1}    ${Value2}    ${Value3}    ${docker_imagename}
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    stop SNMP docker       ${docker_imagename}
    ${dockererror}=         Execute command    docker run --name ${dockername1} -d -p ${port_number1}:${port_number1}/udp -e Port=${port_number1} -e Value=${Value1} ${docker_imagename}    return_stdout=${false}    return_rc=${true}    return_stdout=${true}          
    Log To Console         ${dockererror}
     ${dockererror}=        Execute command    docker run --name ${dockername2} -d -p ${port_number2}:${port_number2}/udp -e Port=${port_number2} -e Value=${Value2} ${docker_imagename}    return_stdout=${false}    return_rc=${true}    return_stdout=${true}          
    Log To Console         ${dockererror}
     ${dockererror}=        Execute command    docker run --name ${dockername3} -d -p ${port_number3}:${port_number3}/udp -e Port=${port_number3} -e Value=${Value3} ${docker_imagename}    return_stdout=${false}    return_rc=${true}    return_stdout=${true}          
    Log To Console         ${dockererror}

Initiate snmp agent multiple node single port
    [Arguments]    ${port_number}    ${dockername}    ${docker_imagename}    ${Value1}    ${Value2}    ${Value3} 
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    stop SNMP docker       ${docker_imagename}
    ${dockererror}=         Execute command    docker run --name ${dockername} -d -p ${port_number}:${port_number}/udp -e Port=${port_number} -e Value1=${Value1} -e Value2=${Value2} -e Value3=${Value3} ${docker_imagename}    return_stdout=${true}    return_rc=${true}          
    Log To Console         ${dockererror}


Get JSON message
    [Arguments]    ${topic}
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    ${json}=       Execute Command    mosquitto_sub -t ${topic} -C 1
    Log to Console    ${json}
    [Teardown]    Run Keywords     Close all connections
    [Return]       ${json}

Matching pubValue
    [Arguments]                   ${json}    ${JsonPath}    ${value}
    Log                           ${json}
    ${jSON}=                      Convert String to JSON    ${json}
    ${pub_values}=                Get Value From Json    ${JSON}    ${JsonPath}         
    Should be equal As Numbers    ${value}    ${pub_values}[0] 


transfer and load SNMP docker file to external device
    [Arguments]        ${snmp_dockerfilename}        
    Log to console    Transferring the SNMP DOCKER file.
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    # Run Keyword And Return Status    Directory Should Exist    /home/${EXT_DEV_USERNAME}/SNMP    ||    Create Directory    /home/${EXT_DEV_USERNAME}/SNMP
    Put File    ${LibsDir}/snmp/${snmp_dockerfilename}    /home/${EXT_DEV_USERNAME}/SNMP/ 
    ${dockererror}=    Execute command    sh -c 'docker load < /home/${EXT_DEV_USERNAME}/SNMP/${snmp_dockerfilename}'    return_stdout=${false}    return_rc=${true}
    Log To Console         ${dockererror}

start SNMP docker multiple case
    [Arguments]                    ${port}    ${dockername}
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    stop SNMP docker       ${dockername}
    ${dockererrr}=         Execute command    docker run --name ${dockername} -d -p ${port}:${port}/udp ${SNMP_Dockername} ${port}    return_stdout=True    return_stderr=True          
    Log To Console         ${dockererrr}

stop SNMP docker
    [Arguments]                    ${docker_imagename}
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    ${stdout}=         Execute command    docker ps -a | grep ${docker_imagename} | awk '{print $1}'    return_stdout=true
    Log To Console     ${stdout}
    @{snmp_container_IDs}    Split String    ${stdout}    separator=\n    max_split=-1
    Log to Console            ${snmp_container_IDs}          
    FOR    ${snmp_container_id}    IN    @{snmp_container_IDs}
        Execute command           docker kill ${snmp_container_id}    sudo=${snmp_sudo}    sudo_password=${EXT_DEV_PASSWORD}
        Execute command           docker container rm -f ${snmp_container_id}     sudo=${snmp_sudo}    sudo_password=${EXT_DEV_PASSWORD}             
    END

Create SNMP Testcase Files Directory
    Log To Console        Creating the SNMP Testcase Files Directory
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    ${SNMP_file_Dir_Status}       Run Keyword And Return Status     SSHLibrary.Directory Should Exist   /home/${EXT_DEV_USERNAME}/SNMP/
    # Run Keyword If    ${SNMP_file_Dir_Status}==False    Create Directory    /home/${EXT_DEV_USERNAME}/SNMP/
    Execute Command       mkdir -p /home/${EXT_DEV_USERNAME}/SNMP/ 


Remove SNMP TestCase Files Directory
    Log To Console        Removing the SNMP Testcase Files Directory 
    Open Connection And Log In      ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    external
    ${SNMP_file_Dir_Status}        Run Keyword And Return Status     SSHLibrary.Directory Should Exist   /home/${EXT_DEV_USERNAME}/SNMP/
    Execute Command   rm -r /home/${EXT_DEV_USERNAME}/SNMP/    #sudo=True    sudo_password=${EXT_DEV_PASSWORD}    return_stdout=True
    # Run Keyword If    ${SNMP_file_Dir_Status}     SSHLibrary.Remove Directory    /home/${EXT_DEV_USERNAME}/SNMP/
