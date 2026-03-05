
*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../IEEE2030.5/Resource.robot
Resource                mqttPeerResource.robot
Library                 ../../../Libs/Utils/iputils.py
Library                 Collections
Library                 DateTime
Library                 String
Library                 ../../../Libs/Custom_Requests.py

Resource                Resource.robot
Library                 MQTTLibrary
Library                 String
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto   secure=${1}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Set Username And Password    user    kalki123

Suite Teardown    Run Keywords    Setup And Run Mosquitto   secure=${0}
...    AND    Close all connections

*** Variables ***

${mqtt_sim_path}                    /home/${EXT_DEV_USERNAME}/mqttsim

${config_mqtt_event_def_analog}                          ${TestFilesCommonDir}/MQTT/mqtt_event_def_analog.xml  
${config_mqtt_periodic_def_analog}                          ${TestFilesCommonDir}/MQTT/mqtt_periodic_def_analog.xml 
${config_mqtt_periodic_def_binary}                          ${TestFilesCommonDir}/MQTT/mqtt_periodic_def_binary.xml 
${config_mqtt_event_def_bool}                          ${TestFilesCommonDir}/MQTT/mqtt_event_def_boolean.xml
${config_mqtt_event_custom_binary}                      ${TestFilesCommonDir}/MQTT/mqtt_event_custom_boolean.xml
${config_mqtt_event_custom_analog}                      ${TestFilesCommonDir}/MQTT/mqtt_event_custom_analog.xml
${config_mqtt_event_custom_binary}                      ${TestFilesCommonDir}/MQTT/mqtt_event_custom_binary.xml
${config_mqtt_periodic_custom_analog}                      ${TestFilesCommonDir}/MQTT/mqtt_periodic_custom_analog.xml
${config_mqtt_periodic_custom_binary}                      ${TestFilesCommonDir}/MQTT/mqtt_periodic_custom_binary.xml
${config_mqtt_periodic_custom_analog_nonarray}                          ${TestFilesCommonDir}/MQTT/mqtt_periodic_custom_nonarray_analog.xml
${config_mqtt_periodic_custom_analog_point}                          ${TestFilesCommonDir}/MQTT/mqtt_periodic_custom_analog_point.xml 
${config_mqtt_event_custom_analog_point}                      ${TestFilesCommonDir}/MQTT/mqtt_event_custom_analog_point.xml
${config_mqtt_ArraySupport_EntireTemplate}                      ${TestFilesCommonDir}/MQTT/mqtt_periodic_ArraySupport_EntireTemplate.xml
${config_mqtt_ArraySupport_ArrayWithKey}                      ${TestFilesCommonDir}/MQTT/mqtt_periodic_Periodic_ArraySupport_ArrayWithKey.xml
${config_mqtt_ArraySupport_ArrayAndFixedData}                      ${TestFilesCommonDir}/MQTT/mqtt_periodic_ArraySupport_ArrayAndFixedData.xml
${config_mqtt_msgoversize}                      ${TestFilesCommonDir}/MQTT/mqtt_periodic_msgoversize.xml
${config_mqtt_msgocorrectsize}                      ${TestFilesCommonDir}/MQTT/mqtt_periodic_msgcorrectsize.xml
${config_mqtt_msggudsize}                      ${TestFilesCommonDir}/MQTT/mqtt_periodic_msggudsize.xml
${config_mqtt_msgqueue}                      ${TestFilesCommonDir}/MQTT/mqtt_periodic_msgquezize.xml
${config_mqtt_multi}                      ${TestFilesCommonDir}/MQTT/mqtt_periodic_custom_mutli.xml

${mqtt_sim}                          ${TestFilesCommonDir}/MQTT
${mqtt_py}                            mqttsim.py                        





${NConnections}                         ${1}
${alias_subnet_range}                   ${10}


${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
${sub_topic}      subs/subs
${pub_topic}      pubs/pubs

${USERNAME}       user
${PASSWORD}       kalki

${2030_restport}    ${8081}    


${genpoint}    GENPOINT    


# ${defaulttemp}    {'Gateway PointId': 17, 'Tag Id': '', 'Value': 33, 'Time': 1670578362510, 'Quality': 0, 'Event': True, 'Alias Name': 'CH1N2PR17', 'Description': ''}
@{grpomitjson}    m_id    tag_id    value2  
@{legacyjason}    m_id    tag_id    value
&{defaulttemp}  
&{customtemp}  
&{customtemppoint} 
&{customtempmulti}

${count}    ${2}
@{timelist}
@{timediff}    8    10


&{credentials}    username=user    password=kalki123

*** Keywords ***
Transfer and run mqtt simulator file to external device
    Log to console    Setting up Mqtt simulator.
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   ${1}
    Put File    ${mqtt_sim}/${mqtt_py}    ${mqtt_sim_path}/${mqtt_py} 
    # Execute command    "python3 ${mqtt_sim_path}/${mqtt_py} ${broker_address} ${broker_port}  subs/subs pubs/pubs m_id 12345"    sudo=True   sudo_password=${EXT_DEV_PASSWORD}    return_stdout=True
    ${handle}=    Start process    python3    ${mqtt_sim_path}/${mqtt_py}     ${broker_address}    ${broker_port}    subs/subs    pubs/pubs    m_id    12345
    Set Suite Variable   ${handle}

Stop mqttsim
    Terminate Process    ${handle}

decap count should be
    [Arguments]    ${numb}
    ${count_dcap}=    Get pollcount of resource    /dcap
    ${count_dcap}=          Convert To Integer    ${count_dcap}
    Should Be Equal As Integers    ${count_dcap}    ${numb}

Config download and apply
    [Arguments]    ${configfilelocation}
    Set Broker IP And Download Configuration    ${configfilelocation} 
    Apply Configuration

Set Broker Ip
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${EXT_DEV_IP}    Type    URL
    ${id}=    Generate Random String    10
    Set Suite Variable    ${clientid1}    ${id}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    CLIENTID    ${clientid1}    Type    CLIENTID
    ${bundlelocation}=    Run Keyword If    ${changed}==True    Make Config Bundle    ${modifiedConfiglocation}
    ...    ELSE    fail    Unable to set broker ip
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    return    ${CURDIR}

Set 2030.5 ip and broker ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set 2030.5 ip and wrong broker ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    192.168.10.2    Type    URL
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}
    

Publish to MQTT broker no retain
    [Arguments]    ${topic}    ${message}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=${topic}    payload=${message}    retain=False

get command response and check status
    ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}     /rsps/schedule/rsp
    ${resp_root} = 	Parse XML 	${resp.content}
    Should Be Equal 	${resp_root.tag} 	DERControlResponse
    ${elem} = 	Get Elements 	${resp_root} 	.//Response
    FOR    ${element}    IN    @{elem}
        ${status} = 	Get Element Text 	${element} 	status
    END
    [Return]    ${status}

set Schedule control
    [Arguments]    ${servcontrol}
    ${location}=     Set interval_start in dbconfig    ${servcontrol}
    Configure 2030.5 server    ${location}
    

check json msg
    [Arguments]    ${orgjason}    ${list}
    ${tag_list}=    Get Dictionary Keys    ${orgjason}
    Should Be Equal    ${tag_list}    ${list}
    
check json msg omited
    [Arguments]    ${orgjason}    ${list}
    ${tag_list}=    Get Dictionary Keys    ${orgjason}
    Should Be Equal    ${tag_list}    ${list}

check received message and send ack
    [Arguments]    ${recvdMsgorg}    ${count}
    Should Not Be Empty     ${recvdMsgorg}   
    ${dbvalue1}=    get Tag Value In Config    ${group_config_ScheduledControls}    DERControlBase_opModFixedW
    ${dbvalue2}=    get Tag Value In Config    ${group_config_ScheduledControls}    DERControlBase_opModFixedVar_value
    Log    ${recvdMsgorg}
    ${recvdMsg}=    Set variable    ${recvdMsgorg}[-1]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    check json msg    ${recvdMsg}    ${legacyjason}   
    ${value}=    Get value from json    ${recvdMsg}    $.value
    ${value}=    Set variable    ${value}[0]
    Log to Console    value:${value}
    Log    ${value}
    # Should Be Equal As Numbers    ${value}    ${dbvalue}   
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload=${Tmessage}    retain=False    auth=${credentials}
    Length Should Be   ${recvdMsgorg}   ${count}
    
check received message
    [Arguments]    ${recvdMsg}    ${count}
    Length Should Be   ${recvdMsg}   ${count}  
    ${dbvalue1}=    get Tag Value In Config    ${group_config_ScheduledControls}    DERControlBase_opModFixedW
    ${dbvalue2}=    get Tag Value In Config    ${group_config_ScheduledControls}    DERControlBase_opModFixedVar_value
    Log    ${recvdMsg}
    ${msg1}=    Set variable    ${recvdMsg}[0]
    ${msg2}=    Set variable    ${recvdMsg}[1]
    ${msg1}=    Convert string to json    ${msg1} 
    ${msg2}=    Convert string to json    ${msg2} 
    check json msg    ${msg1}    ${legacyjason}   
    check json msg    ${msg2}    ${legacyjason}
    ${value1}=    Get value from json    ${msg1}    $.value
    ${value1}=    Set variable    ${value1}[0]
    ${value2}=    Get value from json    ${msg2}    $.value
    ${value2}=    Set variable    ${value2}[0]
    Log    ${value1}
    Log    ${value2}
    Should Be Equal As Numbers    ${value1}    ${dbvalue2}   
    Should Be Equal As Numbers    ${value2}    ${dbvalue1}
    
check default template
    [Arguments]    ${array}
    # Create Dictionary 	defaulttemp
    Set To Dictionary 	${defaulttemp} 	Gateway PointId   17   Tag Id   ''   Value   33   Time   1670578362510   Quality   0   Event   True    Alias Name  CH1N2PR17   Description   ''
    Log    ${defaulttemp}
    Log    ${array}
    ${tags1}=    Get Dictionary Keys    ${array} 
    ${tags2}=    Get Dictionary Keys    ${defaulttemp} 
    Should Be Equal    ${tags1}    ${tags2}
    ${value} = 	Get From Dictionary 	${array} 	Value
    ${time} = 	Get From Dictionary 	${array} 	Time
    [Return]    ${value}    ${time}     

    
check custom template
    [Arguments]    ${array}
    # Create Dictionary 	defaulttemp
    Set To Dictionary 	${customtemp} 	value   100   time   5   
    Log    ${customtemp}
    Log    ${array}
    ${tags1}=    Get Dictionary Keys    ${array} 
    ${tags2}=    Get Dictionary Keys    ${customtemp} 
    Should Be Equal    ${tags1}    ${tags2}
    ${value} = 	Get From Dictionary 	${array} 	value
    ${time} = 	Get From Dictionary 	${array} 	time
    [Return]    ${value}    ${time}     

check custom multi template
    [Arguments]    ${array}
    # Create Dictionary 	defaulttemp
    Set To Dictionary 	${customtempmulti} 	value1   100    value2   100   time   5   
    Log    ${customtemp}
    Log    ${array}
    ${tags1}=    Get Dictionary Keys    ${array} 
    ${tags2}=    Get Dictionary Keys    ${customtempmulti} 
    Should Be Equal    ${tags1}    ${tags2}
    ${value1} = 	Get From Dictionary 	${array} 	value1
    ${value2} = 	Get From Dictionary 	${array} 	value2
    ${time} = 	Get From Dictionary 	${array} 	time
    [Return]    ${value1}    ${value2}    ${time}  

check custom point template
    [Arguments]    ${array}
    # Create Dictionary 	defaulttemp
    Set To Dictionary 	${customtemppoint} 	value   100   time   5   point    0
    Log    ${customtemppoint}
    Log    ${array}
    ${tags1}=    Get Dictionary Keys    ${array} 
    ${tags2}=    Get Dictionary Keys    ${customtemppoint} 
    Should Be Equal    ${tags1}    ${tags2}
    ${value} = 	Get From Dictionary 	${array} 	value
    ${time} = 	Get From Dictionary 	${array} 	time
    ${point} = 	Get From Dictionary 	${array}    point
    Should Be Equal As Numbers    ${point}    ${6655}
    [Return]    ${value}    ${time}   



*** test cases ***
MQTT-event-default-analog

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_event_def_analog}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":33}"    retain=False    auth=${credentials}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${maintag}=    Get Dictionary Keys    ${recvdMsg} 
    ${maintag}=    Set variable    ${maintag}[0]      
    Should Be Equal As Strings    ${maintag}     ${genpoint}
    ${array}=    Get value from json    ${recvdMsg}    $.${maintag} 
    ${array}=    Set variable    ${array}[0][0]
    ${value}    ${time}=    check default template    ${array} 
    Should Be Equal As Numbers    ${value}    33
MQTT-event-default-binary

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_event_def_bool}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":1}    retain=False    auth=${credentials}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${maintag}=    Get Dictionary Keys    ${recvdMsg} 
    ${maintag}=    Set variable    ${maintag}[0]      
    Should Be Equal As Strings    ${maintag}     ${genpoint}
    ${array}=    Get value from json    ${recvdMsg}    $.${maintag} 
    ${array}=    Set variable    ${array}[0][0]
    ${value}    ${time}=    check default template    ${array}
    Log    ${value}
    Should Be Equal As Numbers    ${value}    1

MQTT-event-custom-analog

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_event_custom_analog}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":10}"    retain=False    auth=${credentials}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}      
    ${value}    ${time}=    check custom template    ${recvdMsg} 
    Should Be Equal As Numbers    ${value}    10

MQTT-event-custom-binary

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_event_custom_binary}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":1}    retain=False    auth=${credentials}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}
    ${value}    ${time}=    check custom template    ${recvdMsg}       
    Should Be Equal As Numbers    ${value}    1


MQTT-peridic-default-analog
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_periodic_def_analog}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${count} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":${i}}"    retain=False    auth=${credentials}
        sleep   8s
    END
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${maintag}=    Get Dictionary Keys    ${recvdMsg} 
    ${maintag}=    Set variable    ${maintag}[0]      
    Should Be Equal As Strings    ${maintag}     ${genpoint}
    ${array}=    Get value from json    ${recvdMsg}    $.${maintag} 
    ${array}=    Set variable    ${array}[0]
    Log    ${array}
    FOR    ${i}    IN RANGE    ${count} 
        ${value}    ${time}=   check default template    ${array}[${i}]
        Append To List  ${timelist}    ${time}
        Should Be Equal As Numbers    ${value}    ${i}
    END
    ${limit}=   Evaluate    ${count} - ${1}
    FOR    ${i}    IN RANGE    ${limit}  
        ${ii}=    Evaluate   ${i} + 1  
        ${time_diffnew}=    Evaluate    ((${timelist}[${ii}] - ${timelist}[${i}])/1000)
        ${time_diffnew}=    Convert To Number    ${time_diffnew}    0
        IF    ${time_diffnew} >= ${timediff}[0] and ${time_diffnew} <= ${timediff}[1]
            Should Be True    1
        ELSE
            Should Be True     0
        END
    END
    
MQTT-peridic-default-binary

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_periodic_def_binary}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${count} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":${i}}"    retain=False    auth=${credentials}
        sleep   8s
    END

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${maintag}=    Get Dictionary Keys    ${recvdMsg} 
    ${maintag}=    Set variable    ${maintag}[0]      
    Should Be Equal As Strings    ${maintag}     ${genpoint}
    ${array}=    Get value from json    ${recvdMsg}    $.${maintag} 
    ${array}=    Set variable    ${array}[0]
    Log    ${array}
    FOR    ${i}    IN RANGE    ${count} 
        ${value}    ${time}=   check default template    ${array}[${i}]
        Append To List  ${timelist}    ${time}
        Should Be Equal As Numbers    ${value}    ${i}
    END
    ${limit}=   Evaluate    ${count} - ${1}
    FOR    ${i}    IN RANGE    ${limit}  
        ${ii}=    Evaluate   ${i} + 1  
        ${time_diffnew}=    Evaluate    ((${timelist}[${ii}] - ${timelist}[${i}])/1000)
        ${time_diffnew}=    Convert To Number    ${time_diffnew}    0
        IF    ${time_diffnew} >= ${timediff}[0] and ${time_diffnew} <= ${timediff}[1]
            Should Be True    1
        ELSE
            Should Be True     0
        END
    END 

MQTT-peridic-custom-analog

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_periodic_custom_analog}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${count} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":${i}}"    retain=False    auth=${credentials}
        sleep   8s
    END

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${maintag}=    Get Dictionary Keys    ${recvdMsg} 
    ${maintag}=    Set variable    ${maintag}[0]      
    Should Be Equal As Strings    ${maintag}     ${genpoint}
    ${array}=    Get value from json    ${recvdMsg}    $.${maintag} 
    ${array}=    Set variable    ${array}[0]
    Log    ${array}
    FOR    ${i}    IN RANGE    ${count} 
        ${value}    ${time}=   check custom template    ${array}[${i}]
        Append To List  ${timelist}    ${time}
        Should Be Equal As Numbers    ${value}    ${i}
    END
    ${limit}=   Evaluate    ${count} - ${1}
    FOR    ${i}    IN RANGE    ${limit}  
        ${ii}=    Evaluate   ${i} + 1  
        ${time_diffnew}=    Evaluate    ((${timelist}[${ii}] - ${timelist}[${i}])/1000)
        ${time_diffnew}=    Convert To Number    ${time_diffnew}    0
        IF    ${time_diffnew} >= ${timediff}[0] and ${time_diffnew} <= ${timediff}[1]
            Should Be True    1
        ELSE
            Should Be True     0
        END
    END 
MQTT-peridic-custom-binary

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_periodic_custom_binary}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${count} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":${i}}"    retain=False    auth=${credentials}
        sleep   8s
    END

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${maintag}=    Get Dictionary Keys    ${recvdMsg} 
    ${maintag}=    Set variable    ${maintag}[0]      
    Should Be Equal As Strings    ${maintag}     ${genpoint}
    ${array}=    Get value from json    ${recvdMsg}    $.${maintag} 
    ${array}=    Set variable    ${array}[0]
    Log    ${array}
    FOR    ${i}    IN RANGE    ${count} 
        ${value}    ${time}=   check custom template    ${array}[${i}]
        Append To List  ${timelist}    ${time}
        Should Be Equal As Numbers    ${value}    ${i}
    END
    ${limit}=   Evaluate    ${count} - ${1}
    FOR    ${i}    IN RANGE    ${limit}  
        ${ii}=    Evaluate   ${i} + 1  
        ${time_diffnew}=    Evaluate    ((${timelist}[${ii}] - ${timelist}[${i}])/1000)
        ${time_diffnew}=    Convert To Number    ${time_diffnew}    0
        IF    ${time_diffnew} >= ${timediff}[0] and ${time_diffnew} <= ${timediff}[1]
            Should Be True    1
        ELSE
            Should Be True     0
        END
    END 

MQTT-peridic-custom-analog-nonarray

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_periodic_custom_analog_nonarray}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${count} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":${i}}"    retain=False    auth=${credentials}
        sleep   8s
    END

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    FOR    ${i}    IN RANGE    ${count} 
        ${newmsg}=    Set variable    ${recvdMsg}[${i}]
        ${newmsg}=    Convert string to json    ${newmsg} 
        ${value}    ${time}=   check custom template    ${newmsg}
        Append To List  ${timelist}    ${time}
        Should Be Equal As Numbers    ${value}    ${i}
    END
    ${limit}=   Evaluate    ${count} - ${1}
    FOR    ${i}    IN RANGE    ${limit}  
        ${ii}=    Evaluate   ${i} + 1  
        ${time_diffnew}=    Evaluate    ((${timelist}[${ii}] - ${timelist}[${i}])/1000)
        ${time_diffnew}=    Convert To Number    ${time_diffnew}    0
        IF    ${time_diffnew} >= ${timediff}[0] and ${time_diffnew} <= ${timediff}[1]
            Should Be True    1
        ELSE
            Should Be True     0
        END
    END 

MQTT-peridic-custom-analog-pointspecific

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_periodic_custom_analog_point}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${count} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":${i}}"    retain=False    auth=${credentials}
        sleep   8s
    END

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${maintag}=    Get Dictionary Keys    ${recvdMsg} 
    ${maintag}=    Set variable    ${maintag}[0]      
    Should Be Equal As Strings    ${maintag}     ${genpoint}
    ${array}=    Get value from json    ${recvdMsg}    $.${maintag} 
    ${array}=    Set variable    ${array}[0]
    Log    ${array}
    FOR    ${i}    IN RANGE    ${count} 
        ${value}    ${time}=   check custom point template    ${array}[${i}]
        Append To List  ${timelist}    ${time}
        Should Be Equal As Numbers    ${value}    ${i}
    END
    ${limit}=   Evaluate    ${count} - ${1}
    FOR    ${i}    IN RANGE    ${limit}  
        ${ii}=    Evaluate   ${i} + 1  
        ${time_diffnew}=    Evaluate    ((${timelist}[${ii}] - ${timelist}[${i}])/1000)
        ${time_diffnew}=    Convert To Number    ${time_diffnew}    0
        IF    ${time_diffnew} >= ${timediff}[0] and ${time_diffnew} <= ${timediff}[1]
            Should Be True    1
        ELSE
            Should Be True     0
        END
    END 
MQTT-event-custom-analog-point

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_event_custom_analog_point}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":10}    retain=False    auth=${credentials}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}
    check custom point template    ${recvdMsg}       
    ${array}=    Get value from json    ${recvdMsg}    $.value 
    ${value}=    Set variable    ${array}[0]
    Log    ${value}
    Should Be Equal As Numbers    ${value}    10

MQTT-peridic-default-analog-publish-interval

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_periodic_def_analog}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    ${epochTime1}=    Get Time   epoch
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${count} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":${i}}"    retain=False    auth=${credentials}
        sleep   8s
    END
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    ${epochTime2}=    Get Time   epoch
    Log    ${recvdMsg}
    ${pubinterval}=    Evaluate    (${epochTime2} - ${epochTime1})
    Log    ${pubinterval}
    IF    ${pubinterval} >= ${19} and ${pubinterval} <= ${22}
            Should Be True    1
        ELSE
            Should Be True     0
    END

MQTT-peridic-custom-analog-publish-interval

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_periodic_custom_analog}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    ${epochTime1}=    Get Time   epoch
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${count} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":${i}}"    retain=False    auth=${credentials}
        sleep   8s
    END

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    ${epochTime2}=    Get Time   epoch
    Log    ${recvdMsg}
    ${pubinterval}=    Evaluate    (${epochTime2} - ${epochTime1})
    Log    ${pubinterval}
    IF    ${pubinterval} >= ${19} and ${pubinterval} <= ${22}
            Should Be True    1
        ELSE
            Should Be True     0
    END


MQTT-Periodic-CustomTemplate-Periodic-ArraySupport-EntireTemplate

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_ArraySupport_EntireTemplate}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${count} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":${i}}"    retain=False    auth=${credentials}
        sleep   8s
    END

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${array}=    Convert string to json    ${recvdMsg} 
    FOR    ${i}    IN RANGE    ${count} 
        ${value}    ${time}=   check default template    ${array}[${i}]
        Append To List  ${timelist}    ${time}
        Should Be Equal As Numbers    ${value}    ${i}
    END
    ${limit}=   Evaluate    ${count} - ${1}
    FOR    ${i}    IN RANGE    ${limit}  
        ${ii}=    Evaluate   ${i} + 1  
        ${time_diffnew}=    Evaluate    ((${timelist}[${ii}] - ${timelist}[${i}])/1000)
        ${time_diffnew}=    Convert To Number    ${time_diffnew}    0
        IF    ${time_diffnew} >= ${timediff}[0] and ${time_diffnew} <= ${timediff}[1]
            Should Be True    1
        ELSE
            Should Be True     0
        END
    END 

MQTT-Periodic-CustomTemplate-Periodic-ArrayWithKey

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_ArraySupport_ArrayWithKey}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${count} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":${i}}"    retain=False    auth=${credentials}
        sleep   8s
    END

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
     ${maintag}=    Get Dictionary Keys    ${recvdMsg} 
    ${maintag}=    Set variable    ${maintag}[0]      
    Should Be Equal As Strings    ${maintag}     ${genpoint}
    ${array}=    Get value from json    ${recvdMsg}    $.${maintag} 
    ${array}=    Set variable    ${array}[0]
    Log    ${array}
    FOR    ${i}    IN RANGE    ${count} 
        ${value}    ${time}=   check default template    ${array}[${i}]
        Append To List  ${timelist}    ${time}
        Should Be Equal As Numbers    ${value}    ${i}
    END
    ${limit}=   Evaluate    ${count} - ${1}
    FOR    ${i}    IN RANGE    ${limit}  
        ${ii}=    Evaluate   ${i} + 1  
        ${time_diffnew}=    Evaluate    ((${timelist}[${ii}] - ${timelist}[${i}])/1000)
        ${time_diffnew}=    Convert To Number    ${time_diffnew}    0
        IF    ${time_diffnew} >= ${timediff}[0] and ${time_diffnew} <= ${timediff}[1]
            Should Be True    1
        ELSE
            Should Be True     0
        END
    END 

MQTT-Periodic-CustomTemplate-Periodic-ArrayAndFixedData

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_ArraySupport_ArrayAndFixedData}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${count} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":${i}}"    retain=False    auth=${credentials}
        sleep   8s
    END

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}     
    ${Tags}=    Get Dictionary Keys    ${recvdMsg} 
    Should Be Equal As Strings    ${Tags}    ['GENPOINT', 'PublishingTime', 'deviceName']
    ${maintag}=    Set variable    ${Tags}[0] 
    ${array}=    Get value from json    ${recvdMsg}    $.${maintag} 
    ${array}=    Set variable    ${array}[0]
    Log    ${array}  
    FOR    ${i}    IN RANGE    ${count} 
        ${value}    ${time}=   check default template    ${array}[${i}]
        Append To List  ${timelist}    ${time}
        Should Be Equal As Numbers    ${value}    ${i}
    END
    ${limit}=   Evaluate    ${count} - ${1}
    FOR    ${i}    IN RANGE    ${limit}  
        ${ii}=    Evaluate   ${i} + 1  
        ${time_diffnew}=    Evaluate    ((${timelist}[${ii}] - ${timelist}[${i}])/1000)
        ${time_diffnew}=    Convert To Number    ${time_diffnew}    0
        IF    ${time_diffnew} >= ${timediff}[0] and ${time_diffnew} <= ${timediff}[1]
            Should Be True    1
        ELSE
            Should Be True     0
        END
    END 

MQTT-Periodic-msgoversize
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_msgoversize}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${count} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":${i}}"    retain=False    auth=${credentials}
        sleep   8s
    END

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Be Empty     ${recvdMsg}
 

MQTT-Periodic-msg-correctlimit
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_msgocorrectsize}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${count} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":${i}}"    retain=False    auth=${credentials}
        sleep   8s
    END

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsgt}=    Set variable    ${recvdMsg}[0]
    ${recvdMsgt}=    Convert string to json    ${recvdMsgt} 
    ${maintag}=    Get Dictionary Keys    ${recvdMsgt} 
    ${maintag}=    Set variable    ${maintag}[0]      
    Should Be Equal As Strings    ${maintag}     ${genpoint}
    ${array}=    Get value from json    ${recvdMsgt}    $.${maintag} 
    ${array}=    Set variable    ${array}[0]
    # ${recvdMsg1}=    Convert string to json    ${array}[0]
    # ${recvdMsg2}=    Convert string to json    ${array}[1] 
    Should Be Equal As Strings    ${array}[0]    {'time': 0, 'value': 0}
    Should Be Equal As Strings    ${array}[1]    {'time': 0, 'value': 1}


MQTT-Periodic-msg-size-underlimit
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_msggudsize}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${count} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":${i}}"    retain=False    auth=${credentials}
        sleep   8s
    END

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    
    FOR    ${i}    IN RANGE    ${count} 
        ${recvdMsgt}=    Set variable    ${recvdMsg}[${i}]
        ${recvdMsgt}=    Convert string to json    ${recvdMsgt} 
        ${maintag}=    Get Dictionary Keys    ${recvdMsgt} 
        ${maintag}=    Set variable    ${maintag}[0]      
        Should Be Equal As Strings    ${maintag}     ${genpoint}
        ${array}=    Get value from json    ${recvdMsgt}    $.${maintag} 
        ${array}=    Set variable    ${array}[0]
        Log    ${array}
        ${value}    ${time}=   check custom template    ${array}[0]
        Append To List  ${timelist}    ${time}
        Should Be Equal As Numbers    ${value}    ${i}
    END

MQTT-Periodic-msgqueue
    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_msgqueue}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${6} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value":${i}}"    retain=False    auth=${credentials}
        sleep   9s
    END

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${maintag}=    Get Dictionary Keys    ${recvdMsg} 
    ${maintag}=    Set variable    ${maintag}[0]      
    Should Be Equal As Strings    ${maintag}     ${genpoint}
    ${array}=    Get value from json    ${recvdMsg}    $.${maintag} 
    ${array}=    Set variable    ${array}[0]
    ${cnt}=    Get Length    ${array}
    Should Be Equal As Numbers    ${cnt}    ${5}
    Log    ${array}
    FOR    ${i}    IN RANGE    ${cnt} 
        ${value}    ${time}=   check custom template    ${array}[${i}]
        Append To List  ${timelist}    ${time}
        Should Be Equal As Numbers    ${value}    ${i}
    END
    

MQTT-peridic-custom-mutli

    [Documentation]    = mqtt-points =
    [Tags]    protocol_mqttpx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Config download and apply   ${config_mqtt_multi}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=subs/subs  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    FOR    ${i}    IN RANGE    ${count} 
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=pubs/pubs    payload={"value1":${i},"value2":${i}}"    retain=False    auth=${credentials}
        sleep   8s
    END

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg} 
    ${maintag}=    Get Dictionary Keys    ${recvdMsg} 
    ${maintag}=    Set variable    ${maintag}[0]      
    Should Be Equal As Strings    ${maintag}     ${genpoint}
    ${array}=    Get value from json    ${recvdMsg}    $.${maintag} 
    ${array}=    Set variable    ${array}[0]
    Log    ${array}
    FOR    ${i}    IN RANGE    ${count} 
        ${value1}    ${value2}        ${time}=   check custom multi template    ${array}[${i}]
        Append To List  ${timelist}    ${time}
        Should Be Equal As Numbers    ${value1}    ${i}
        Should Be Equal As Numbers    ${value2}    ${i}
    END
   
