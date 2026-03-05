*** Settings ***
Library           ../../../Libs/DCCP_Connectivity/DccpConnectivity.py
Library           ../../../Libs/DCCP_Connectivity/Utils.py
Library           SSHLibrary    1 minute
Library           ../../../Libs/DCCP_Connectivity/server.py
Library           MQTTLibrary
Library           Rammbock
Library           ../../../Libs/DNP_master_and_mqtt_subscriber.py
Library           OperatingSystem
Library           ../../../Libs/mqtt_publisher.py
Library           ../../../Libs/Utils/misc.py
Library           ../../../Libs/Config_Gen/xmlConfigGen.py
Library           Collections
Resource          ../../GlobalResources/Resource.robot
Library           String

*** Variables ***
${ethname}              enp0s3
${ipcheck}              ip a show ${ethname} label ${ethname}:0 | grep "inet" | awk '{print $2}'

*** Keywords ***


send dnp frame to slave
    [Arguments]    ${IP_Addr}    ${dnpport}    ${frame_code}    ${brkr_addr}    ${brkr_port}    ${topic}
    Log    ${IP_Addr} ${brkr_addr} ${brkr_port}
    Check whether process port established    sgl.hex    1883
    MQTTLibrary.Connect    ${brkr_addr}    clean_session=${true}
    ${response}=    MQTTLibrary.Subscribe    topic=${topic}  qos=${0}  timeout=${0}    limit=${0}
    ${DNP_error}=    send_DNP_command    ${IP_Addr}    ${dnpport}    ${frame_code}
    Log    ${DNP_error}
    Should Be Equal    ${DNP_error}    ${1}    msg=DNP error
    ${response}=    MQTTLibrary.listen    ${topic}    timeout=${10}    limit=${1}
    Log    ${response}
    Length Should Be    ${response}    ${1}    msg=message is empty
    ${response}=    evaluate    json.loads('''${response}[0]''')    json
    Log Many    ${response}[GENPOINT][0][Gateway PointId]
    [Return]    ${response}
    [Teardown]    Run keywords    MQTTLibrary.Unsubscribe    ${topic}
    ...    AND    MQTTLibrary.disconnect

StartStop GPC
    Stop GPC
    Start GPC
    # DCCP Connect    ${DEV_IP}    ${PORT}
    # &{msg}=    Post Data    101
    # Log    Message value is &{msg}
    # &{msg}=    Post Data    102
    # Log    Message value is &{msg}
    # Should Be Equal    ${msg}[RC]    ${0}
    # &{msg}=    Post Data    101
    # Log    Message value is &{msg}
    # Should Be Equal    ${msg}[RC]    ${0}
    # DCCP Disconnect

StartStop GPC With IP
	[Arguments]     ${devipaddr}
    Run Keyword if    "${devipaddr}"=="${STANDBY_IP}"    Switch to standby
    ...    ELSE    Switch to main
    Stop GPC    ${devipaddr}
    Start GPC    ${devipaddr}
    [Teardown]    Run Keyword if    "${alias}"!="main"    Switch to main


    #    DCCP Connect    ${devipaddr}    ${PORT}
    #    &{msg}=    Post Data    101
    #    Log    Message value is &{msg}
    #    &{msg}=    Post Data    102
    #    Log    Message value is &{msg}
    #    #Should Be Equal    ${msg}[RC]    ${0}
    # &{msg}=    Post Data    102
    # &{msg}=    Post Data    101
    #    Log    Message value is &{msg}
    #    Should Be Equal    ${msg}[RC]    ${0}
    #    DCCP Disconnect

Publish to broker and subscribe
    [Arguments]     ${braddr}   ${brport}   ${p_topic}  ${s_topic}  ${baseSl}   ${bval}     ${nopoints}     ${broker_username}     ${broker_password}
    Log    ${braddr} ${brport}
    ${response}=    mqtt_pub_sub   ${braddr}   ${brport}   ${p_topic}    ${s_topic}  ${baseSl}   ${bval}     ${nopoints}    ${broker_username}     ${broker_password}
    Log Many   ${response}[0]
    Log Many   ${response}[1]
    [Return]        ${response}

Generate Config file
    [Arguments]     ${nop}   ${slv}     ${broker_username}     ${broker_password}      ${isTls}     ${mainip}       ${standbyip}    ${ifacename}=${ethname}    ${bkaddr}=${broker_address}

    createxmlForTags    ${nop}     ${slv}   ${broker_username}     ${broker_password}      ${isTls}     ${mainip}       ${standbyip}       ${ifacename}    ${bkaddr}

Publish a Mqtt topic
    [Arguments]     ${broker_address}    ${broker_port}     ${pub_topic}   ${sub_topic2}    ${baseslno}     ${baseValue}    ${numberOfPoints}     ${broker_username}     ${broker_password}
    #StartStop GPC
    #Sleep    5s
    ${output2}=  Publish to broker and subscribe   ${broker_address}    ${broker_port}     ${pub_topic}   ${sub_topic2}   ${baseslno}     ${baseValue}    ${numberOfPoints}     ${broker_username}     ${broker_password}
    log Many    ${output2}[0]
    log Many    ${output2}[1]
    log Many    ${output2}[2]
    [return]    ${output2}

Execute a command
	[Arguments]     ${_DEV_IP}    ${_USERNAME}    ${_PASSWORD}  ${Command}    ${sudo}    ${als}=main
    Open Connection And Log In    ${_DEV_IP}    ${_USERNAME}    ${_PASSWORD}    ${als}
	${stdout} =    Execute command    ${Command}    sudo=${sudo}    sudo_password=${_PASSWORD}
	log    ${stdout}
	[return]    ${stdout}


MQTT_peer_test
    [Arguments]     ${numberOfPoints}   ${slaveName}  ${DEV_IP}  ${USERNAME}    ${PASSWORD}  ${file_location}   ${broker_address}    ${broker_port}     ${pub_topic}   ${sub_topic2}   ${baseslno}     ${baseValue}         ${broker_username}     ${broker_password}      ${isTls}     ${mainip}       ${standbyip}
    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    main
    Generate Config file    ${numberOfPoints}   ${slaveName}        ${broker_username}     ${broker_password}      ${isTls}     ${mainip}       ${standbyip}       ${ethname}
    Put config in Bundle and download configuration    ${CONFIG_FILE}    ${CURDIR}/../../../Libs/Config_Gen    ConfigWrapper_Generic.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}
    Check whether process port established    sgl.hex    1883
    ${result}=  Publish a Mqtt topic    ${broker_address}   ${broker_port}     ${pub_topic}   ${sub_topic2}    ${baseslno}     ${baseValue}    ${numberOfPoints}    ${broker_username}     ${broker_password}
    [return]    ${result}



Run Test With HSB
    [Arguments]     ${numberOfPoints}   ${slaveName}  ${DEV_IP}  ${USERNAME}    ${PASSWORD}  ${file_location}   ${broker_address}    ${broker_port}     ${pub_topic}   ${sub_topic2}   ${baseslno}     ${baseValue}         ${broker_username}     ${broker_password}      ${isTls}     ${mainip}       ${standbyip}
    Generate Config file    ${numberOfPoints}   ${slaveName}        ${broker_username}     ${broker_password}      ${isTls}     ${mainip}       ${standbyip}       ${ethname}
    Copy Config file To SYNCConnect   ${mainip}   ${USERNAME}    ${PASSWORD}    ${file_location}    ${CONFIG_FILE}
    Copy Config file To SYNCConnect   ${standbyip}   ${STANDBYUSERNAME}    ${STANDBYPASSWORD}    ${file_location}     ${HSB_CONFIG_FILE}    standby
    Check whether process port listening    dccp     1081
    StartStop GPC With IP   ${mainip}
    StartStop GPC With IP   ${standbyip}

    Start_Traff_Monitor_on_Main_and_Standby    ${1}     ${2}
    start mqtt broker main

    Check whether process port established    sgl.hex    1883
    ${result}=  Publish a Mqtt topic    ${mainaliasip}   ${broker_port}     ${pub_topic}   ${sub_topic2}    ${baseslno}     ${baseValue}    ${numberOfPoints}    ${broker_username}     ${broker_password}
    Force switch over
    ${stdout} =    Get Alias IP of main
    Should Contain    ${stdout}    ${standbyaliasip}
    ${stdout} =    Get Alias IP of standby
    Should Contain    ${stdout}    ${mainaliasip}
    [return]    ${result}

Force switch over
    Check whether process port listening    sgl.hex    20000
    DNPConnectandSendAsync    ${mainaliasip}    ${20000}    ${3}

Get Alias IP of main
    ${stdout}=    Execute a command    ${mainip}   ${USERNAME}    ${PASSWORD}    ip a show ${ethname} label ${ethname}:0 | grep "inet" | awk '{print $2}'    True    main
	[return]    ${stdout}

Get Alias IP of standby
    ${stdout}=    Execute a command    ${standbyip}   ${STANDBYUSERNAME}    ${STANDBYPASSWORD}    ip a show ${ethname} label ${ethname}:0 | grep "inet" | awk '{print $2}'    True    standby
	[return]    ${stdout}

close mqtt broker main
    Execute a command     ${mainip}   ${USERNAME}    ${PASSWORD}    ${killmosquitto}    True    main
	Sleep    2s
	${stdout} =    Get Process     mosquitto
	Should Not Contain    ${stdout}    mosquitto -c

close mqtt broker standby
    Execute a command     ${standbyip}   ${STANDBYUSERNAME}    ${STANDBYPASSWORD}    ${killmosquitto}    True    standby
	Sleep    2s
	${stdout} =    Get Process     mosquitto
	Should Not Contain    ${stdout}    mosquitto -c

start mqtt broker main
    Execute a command    ${mainip}   ${USERNAME}    ${PASSWORD}    systemctl start mosquitto    True    main


match aliasmainip
	${stdout} =    Get Alias IP of main
	Should Contain    ${stdout}    ${mainaliasip}

match aliasstandbyip
	${stdout} =    Get Alias IP of standby
	Should Contain    ${stdout}    ${standbyaliasip}

match main standbyaliasip
	${stdout} =    Get Alias IP of main
	Should Contain    ${stdout}    ${standbyaliasip}
match standby mainaliasip
	${stdout} =    Get Alias IP of standby
	Should Contain    ${stdout}    ${mainaliasip}

match aliasips main as warm
    match main standbyaliasip
    match standby mainaliasip

match aliasips main as hot
	match aliasmainip
    match aliasstandbyip

Do HSB Reverse Switchover
    [Arguments]     ${numberOfPoints}   ${slaveName}  ${DEV_IP}  ${USERNAME}    ${PASSWORD}  ${file_location}   ${broker_address}    ${broker_port}     ${pub_topic}   ${sub_topic2}   ${baseslno}     ${baseValue}         ${broker_username}     ${broker_password}      ${isTls}     ${mainip}       ${standbyip}
    Start_Traff_Monitor_on_Main_and_Standby    ${1}     ${2}
    ${stdout} =    Get Alias IP of standby
	${contains}=   Evaluate    """${standbyaliasip}""" in """${stdout}"""
	Force switch over
	Sleep    5s
	Run Keyword If   ${contains}==True    match aliasips main as warm
	...       ELSE   match aliasips main as hot
	#${stdout} =    Get Alias IP of main
	#Should Contain    ${stdout}    ${mainaliasip}
    [return]    ${1}



Run MQTT Client channelfailure With HSB
    [Arguments]     ${numberOfPoints}   ${slaveName}  ${DEV_IP}  ${USERNAME}    ${PASSWORD}  ${file_location}   ${broker_address}    ${broker_port}     ${pub_topic}   ${sub_topic2}   ${baseslno}     ${baseValue}         ${broker_username}     ${broker_password}      ${isTls}     ${mainip}       ${standbyip}
    StartStop GPC With IP   ${mainip}
	StartStop GPC With IP   ${standbyip}
    Start_Traff_Monitor_on_Main_and_Standby    ${1}     ${2}
	start mqtt broker main
	#Sleep    5s
	Wait Until Keyword Succeeds    3x    5s    match aliasmainip
	Wait Until Keyword Succeeds    3x    5s    match aliasstandbyip
	${stdout} =    Get Alias IP of main
	log    ${stdout}
	${stdout} =    Get Alias IP of standby
	log   ${stdout}
    ${result}=    Publish a Mqtt topic    ${mainaliasip}   ${broker_port}     ${pub_topic}   ${sub_topic2}    ${baseslno}     ${baseValue}    ${2}    ${broker_username}     ${broker_password}
	close mqtt broker main
	${stdout} =	Get Alias IP of standby
    [return]    ${result}

Set Broker IP and clientid then Download Configuration
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${broker_address}    Type    URL    Channel    Number   1
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    ${brokeralias}    Type    URL    Channel    Number   2
    ${clientid}=    Generate Random String    10
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    CLIENTID    ${clientid}    Type    CLIENTID    Channel    Number   1
    ${clientid}=    Generate Random String    10
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    CLIENTID    ${clientid}    Type    CLIENTID    Channel    Number   2

    ${bundlelocation}=    Run Keyword If    ${changed}==True    Make Config Bundle    ${modifiedConfiglocation}
    ...    ELSE    fail    Unable to set broker ip
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz

Set Broker IP And Download Configuration
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${EXT_DEV_IP}    Type    URL
    ${id}=    Generate Random String    10
    Set Suite Variable    ${clientid1}    ${id}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    CLIENTID    ${clientid1}    Type    CLIENTID
    ${bundlelocation}=    Run Keyword If    ${changed}==True    Make Config Bundle    ${modifiedConfiglocation}
    ...    ELSE    fail    Unable to set broker ip
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz

Subscribe and Publish topic
    [Arguments]    ${Subscribe_topic}    ${Publish_topic}    ${jsonPayloadFile}
    ${json}  OS.Get Binary File  ${jsonPayloadFile}
    ${json}=    evaluate    json.loads('''${json}''')    json
    ${epochTime}=    Get Time   epoch
    set to dictionary    ${json}    publishTime=${epochTime}
    ${json_string}=    evaluate    json.dumps(${json})    json
    OS.Create File     ${jsonPayloadFile}    ${json_string}
    Check whether process port established    sgl.hex    1883
    ${recvdMsg}=    publishandsubscribe     ${broker_address}    ${broker_port}    ${Subscribe_topic}    ${Publish_topic}    ${jsonPayloadFile}    ${1}    ${10}
    Should Not Be Empty    ${recvdMsg}    msg=Didn't receive any message
    [Return]    ${recvdMsg}[0][0]  ${epochTime}


MQTT Publish N times
    [Arguments]    ${jsonfilepath}    ${pubTopic}    ${N}=${1}    ${startingValue}=${0}    ${bradd}=${broker_address}

    ${json}  OS.Get Binary File  ${jsonfilepath}
    ${json}=    evaluate    json.loads('''${json}''')    json
    ${endValue}=    evaluate    ${startingValue}+${N}
    MQTTLibrary.Connect    ${bradd}
    FOR    ${i}    IN RANGE    ${startingValue}    ${endValue}
        set to dictionary    ${json}    value=${i}
        ${epochTime}=    Get Time   epoch
        set to dictionary    ${json}    publishTime=${epochTime}
        ${json_string}=    evaluate    json.dumps(${json})    json
        MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}      topic=${pubTopic}    qos=${1}    payload=${json_string}
        Log    ${json_string}
    END
    MQTTLibrary.Disconnect


Get an ip in same subnet
    [Arguments]    ${actualIp}    ${lastdigits}
    @{words}=    Split String    ${actualIp}    .    3
    log    ${words}
    ${Rangeip}=    Set Variable    ${words}[0].${words}[1].${words}[2].${lastdigits}
    log    ${Rangeip}
    [Return]    ${Rangeip}

Validate Received Msg
    [Arguments]    ${recvdMsg}    ${Length}    ${offset}
    ${noOfMsgReceived}=    Get Length    ${recvdMsg}
    Should Be Equal As Integers    ${noOfMsgReceived}    ${Length}    msg=Received ${noOfMsgReceived} messages but expected ${Length}
    FOR    ${i}    IN RANGE    ${noOfMsgReceived}
        ${data}=    evaluate    json.loads('''${recvdMsg}[${i}]''')    json
        ${expectedNo}=    evaluate    ${i}+${offset}
        Should Be Equal As Numbers    ${expectedNo}    ${data["value"]}    msg=value ${expectedNo} expected but Received ${data["value"]}
    END

stop mosquitto broker
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   ${alias_external}   ${EXT_DEV_PORT}
    ${rc}=    Execute Command    systemctl stop mosquitto    sudo=${sudo_cmd}    sudo_password=${EXT_DEV_PASSWORD}    return_stdout=False    return_rc=True
    Sleep    2s
    Run Keyword If    ${rc}==${0}    Log    Mosquitto stopped successfully.
    ...    ELSE    Fail    Mosquitto broker failed to star
    
start mosquitto broker
    Open Connection And Log In    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}   ${alias_external}   ${EXT_DEV_PORT} 
    ${rc}=  Execute Command    systemctl start mosquitto    sudo=${sudo_cmd}    sudo_password=${dev_pwd}     return_stdout=False    return_rc=True
    Run Keyword If    ${rc}==${0}    Log    Mosquitto started successfully.
    ...    ELSE    Fail    Mosquitto broker failed to star.