*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 ../../../Libs/Utils/iputils.py
Resource                ../MQTT/mqttPeerResource.robot
Resource                ../MQTT/Resource.robot
Library                 MQTTLibrary
Library                 String
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Check and Install Mosquitto
...    AND    Setup And Run Mosquitto    secure=${0}
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Setup And Run Mosquitto   secure=${0}
...    AND    Close all connections

*** Variables ***
${dercontrolbasetext}                                       DERControlBase_
${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}
${2030_restport}    ${8081}    
### 2030.5 server configuration files ###
${db_srv_disable1}                                          ${serverdbDir}/2030_5_srv_DisableControl_MultipleControls.xml                       ##Testcase-1
${db_srv_disable2}                                          ${serverdbDir}/2030_5_srv_DisableControl_DefaultControlOnly.xml                     ##Testcase-2
${db_srv_disable3}                                          ${serverdbDir}/2030_5_srv_DisableControl_ConsecutiveActiveControl.xml               ##Testcase-3
${db_srv_disable4}                                          ${serverdbDir}/2030_5_srv_DisableControl_ConsecutiveActiveControl_NoOverlap.xml     ##Testcase-4/5/6
${db_srv_disable5}                                          ${serverdbDir}/2030_5_srv_DisableControl_OfflineDefault.xml                         ##Testcase-7
${db_srv_disable6}                                          ${serverdbDir}/2030_5_srv_DisableControl_NoDefault_OfflineDefault.xml               ##Testcase-8/9
${db_srv_disable7}                                          ${serverdbDir}/2030_5_srv_OpModEnergize_DisableControlMode_ToggleState.xml
${db_defaultcontrol_opModfixedW}                            ${serverdbDir}/2030_5_srv_opModfixedW_default_with_controllist.xml
${db_no_defaultcontrol_opModfixedW}                            ${serverdbDir}/2030_5_srv_no_default_with_controllist.xml

### 2030.5 server Active control configuration files ###
${db_srv_disableControl1}                                   ${serverdbDir}/2030_5_srv_DisableControl_ActControl1.xml                            ##Testcase-1
${db_srv_disableControl2}                                   ${serverdbDir}/2030_5_srv_DisableControl_ActControl2.xml                            ##Testcase-3/4/5
${db_srv_disableControl3}                                   ${serverdbDir}/2030_5_srv_DisableControl_ActControl3.xml                            ##Testcase-3/4/5
${db_srv_disableControl4}                                   ${serverdbDir}/2030_5_srv_DisableControl_ActControl4.xml                            ##Testcase-6
${db_srv_disableControl5}                                   ${serverdbDir}/2030_5_srv_DisableControl_ActControl5.xml                            ##Testcase-6
${db_srv_disableControl6}                                   ${serverdbDir}/2030_5_srv_DisableControl_ActControl6.xml                            ##Testcase-8/9
${db_srv_disableControl7}                                   ${serverdbDir}/2030_5_srv_OpModEnergize_ToggleState_ActControl.xml
${db_srv_disableControl8}                                   ${serverdbDir}/2030_5_srv_DisableControl_ActControlOpmodEnergize_Connect.xml
${db_srv_ScheduledControls}                                 ${2030.5_2023_ServerdbDir}/serverConfig_directClient_WithoutDefault.xml
${db_shdcontrol_opModFreqWatt}                              ${serverdbDir}/2030_5_ShdControl_opModFreqWatt.xml
${db_srvcontrol_opModFreqWatt}                              ${serverdbDir}/2030_5_srv_ShdopModFreqWatt.xml
${db_srv_ScheduledControls}                                 ${2030.5_2023_ServerdbDir}/serverConfig_directClient_WithoutDefault.xml
${db_srv_ScheduleControl_OpModEnergize_1}                   ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_OpModEnergize.xml
${db_srv_ScheduleControl_OpModEnergize_2}                   ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control2_OpModEnergize.xml
${db_srv_ScheduleControl_OpModEnergize_OpModConnect_1}      ${2030.5_2023_ServerdbDir}/2030_5_srv_ScheduleControl_control1_OpModEnergize_OpModConnect.xml
${opModfixedW_ScheduledControls}                            ${serverdbDir}/2030_5_ShdControl_opModfixedW.xml
### SCT configuration xml files ###
${2030_5_config_disableControl1}                            ${2030.5FilesDir}/2030_5_DisableCommand_1.xml                                       ##Testcase-1
${2030_5_config_disableControl2}                            ${2030.5FilesDir}/2030_5_DisableCommand_2.xml                                       ##Testcase-2
${2030_5_config_disableControl3}                            ${2030.5FilesDir}/2030_5_DisableCommand_3.xml                                       ##Testcase-3/4/5/6
${2030_5_config_disableControl4}                            ${2030.5FilesDir}/2030_5_DisableCommand_4.xml                                       ##Testcase-7/8/9
${2030_5_config_opmodconn_DisCntrl_toggle}                  ${2030.5FilesDir}/2030_5_opmodconnect_DisableControl_Toggle_state_NoDefault.xml
${2030_5_config_opmodconn_DisCntrl_NoAction}                  ${2030.5FilesDir}/2030_5_opmodconnect_DisableControl_NoAction_NoDefault.xml
${2030_5_config_opmodenergise_DisCntrl_toggle}              ${2030.5FilesDir}/2030_5_opmodenergise_DisableControl_Toggle_state_NoDefault.xml
${2030_5_config_opmodenergise_DisCntrl_NoAction}            ${2030.5FilesDir}/2030_5_opmodenergise_DisableControl_NoAction_NoDefault.xml
${2030_5_config_disableControl5}                            ${2030.5FilesDir}/2030_5_DisableCommand_OpmodEnergize.xml                           ##Testcase-10  
${2030_5_config_disableControl6}                            ${2030.5FilesDir}/2030_5_DisableCommand_6.xml                                       ##Testcase-11
${2030_5_config_disableControl7}                            ${2030.5FilesDir}/2030_5_ctrl_OpModEnergize_DisableControls.xml
${2030_5_config_disableControl8}                            ${2030.5FilesDir}/2030_5_ctrl_OpModEnergize_NoAction.xml                                       
${config_shdcontrol_opModFreqWatt}                          ${2030.5FilesDir}/2030_5_disableshcedule.xml
${2030_5_config_fixedW}                                     ${2030.5FilesDir}/2030_5_ctrl_OpModfixedW_controlFail.xml                                       




### Sunspec Model Maps ###
${sunspecConfig_disableControl}                             ${2030.5FilesDir}/dev_map_disablecommands.xml                                       ##common


*** Keywords ***
Schedule all controls
    FOR     ${i}    IN RANGE    ${1}    ${27}
        ${fileNo}=    Convert To String    ${i}
        ${location}=     Set interval_start in dbconfig    ${serverdbDir}/2030_5_ScheduledControls_${fileNo}.xml
        Configure 2030.5 server    ${location}
    END

Current time from server as integer
    ${currtime}=    get current time from server
    ${currtime}=    convert to Number    ${currtime}
    ${currtime}=    convert to Integer    ${currtime}
    [Return]    ${currtime}

Monitor commands written to point list
    [Arguments]    ${duration}    ${checklist}
    ${loop_sec}=    Evaluate    ${duration}+${20}+${10}
    ${list_len}=    Get length    ${checklist}
    FOR    ${i}    IN RANGE    ${loop_sec}
        sleep    1s
        FOR    ${j}    IN RANGE    ${list_len}
            ${inter_list}=    Get Dictionary Keys    ${checklist}[${j}][expectedvalue]    sort_keys=False
            ${expectedvalue_len}=    Get length    ${checklist}[${j}][expectedvalue]
            ${last_list_interval}=    Evaluate    ${expectedvalue_len}-${1}
            ${val_index}=    Evaluate    ${-1}+${0}
            FOR    ${k}    IN RANGE    ${expectedvalue_len}
                ${servertime}=    Current time from server as integer
                IF    ${servertime} >= ${inter_list}[${k}]
                    ${val_index}=    Evaluate    ${k}+${0}
                ELSE
                    Exit For Loop
                END
            END
            IF    ${val_index} != ${-1}
                Wait until keyword Succeeds    5x    1s    verify command is being written to point    ${checklist}[${j}][model]    ${checklist}[${j}][point]    ${checklist}[${j}][block]    ${checklist}[${j}][blocknumber]     ${checklist}[${j}][expectedvalue][${inter_list}[${val_index}]]    ${FALSE}
            END
        END
        IF    ${val_index}==${last_list_interval}
            Exit For Loop
        END
    END

Creating mapped point structure
    [Arguments]    ${mapping_metadata}    ${srv_control_files_list}
    ${multiplier_present_functionset}=    Create List    opModFixedPFAbsorbW    opModFixedPFInjectW    opModTargetVar    opModTargetW
    @{final_pointlist}=    Create List
    @{final_value_list}=    Create List
    FOR    ${j}    IN    @{mapping_metadata}
        @{expected_value}=    Create List
        Set Local Variable    ${functionset_dataset}    ${j}[0]
        @{function_data_list}=    Split String    ${functionset_dataset}    _
        FOR    ${i}    IN    @{srv_control_files_list}
            Set local Variable    ${multiplier}    ${0}
            Set local Variable    ${multiplier_present}    ${0}
            IF    ("${function_data_list}[0]" == "${multiplier_present_functionset}[0]") or ("${function_data_list}[0]" == "${multiplier_present_functionset}[1]") or ("${function_data_list}[0]" == "${multiplier_present_functionset}[2]") or ("${function_data_list}[0]" == "${multiplier_present_functionset}[3]")
                Set Local variable    ${multiplier_present}    ${1}
            END
            IF    "Enable" not in "${function_data_list}"
                ${control_value}=    Get Element Text 	${i}    .//${dercontrolbasetext}${functionset_dataset}
                IF    "${control_value}" == ""
                    Append to list    ${expected_value}    ${0}
                    Continue for loop
                END
                ${control_value}=    Evaluate    ${control_value}*${j}[1]
                IF    ${multiplier_present} == ${1}
                    ${control_multiplier}=    Get Element Text 	${db_srv_disableControl1}    .//${dercontrolbasetext}${function_data_list}[0]_multiplier
                    ${control_multiplier}=    Convert to Number    ${control_multiplier}
                    IF    ${control_multiplier} != ''
                        ${control_value}=    Evaluate    ${control_value}*(${10}**${control_multiplier})
                    END
                END
                ${control_value}=    Convert To integer    ${control_value}
                Append to list    ${expected_value}    ${control_value}
            ELSE
                ${enable_required}=    checkifcontrolpresent    ${function_data_list}[0]    ${i}
                IF    ${enable_required} == ${1}
                    Append to list    ${expected_value}    ${1}
                ELSE
                    Append to list    ${expected_value}    ${0}
                END
            END
        END
        &{point_metadata}=    Create Dictionary    model=${j}[2]    point=${j}[3]    block=${j}[4]    blocknumber=${j}[5]
        
        Append to list    ${final_pointlist}    ${point_metadata}
        Append to list    ${final_value_list}    ${expected_value}
    END
    [Return]    ${final_pointlist}    ${final_value_list}

Get tag value from custom template msg List
    [Arguments]     ${list}    ${lis_index}    ${tag}
    ${recvd}=    Get From List    ${list}     ${lis_index}
    ${recvd}=    Convert string to json    ${recvd} 
    ${recvd}=    Get value from json    ${recvd}    $.${tag} 
    [Return]    ${recvd}[0]

Schedule controls in server db file for start time in epoc and duration
    [Arguments]    ${fileloc}    ${epoc_time}=${0}    ${offset}=&{0}     ${duration}=${60}
    ${location}=     Set interval_start as epoc and duration in dbconfig    ${fileloc}    ${epoc_time}    ${offset}    ${duration}
    Configure 2030.5 server    ${location}
    Set test variable    ${controloffset}    ${epoc_time}

Subcribe to mqtt topic
    [Arguments]    ${topic}=subs/subs   ${lmt}=${1}
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=${topic}  qos=${0}  timeout=${0}    limit=${lmt}
    Set test variable    ${recvdMsg}

wait until time reaches
    [Arguments]     ${startTime}
    ${currtime}=    get current time from server
    Run Keyword If   ${currtime} < ${startTime}    FAIL
    ...    ELSE    Sleep    1s

Download Configuration and apply
    [Arguments]    ${configfilelocation}
    ${bundlelocation}=    Make Config Bundle    ${configfilelocation}
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz
    Apply configuration

check the value enable in Json array
    [Arguments]    ${tag}=NULL    ${v}=0    ${e}=0   ${index}=0
    ${recvdMsg_temp}=    Set variable    ${RMsg}[${index}]
    ${recvdMsg_temp}=    Convert string to json    ${recvdMsg_temp}     
   IF    '${tag}'!='NULL'  
        ${recvdMsg_temp}=    Get Value From JSON    ${recvdMsg_temp}    $.${tag}
        ${recvdMsg_temp}=    Set variable    ${recvdMsg_temp}[0]
    END
    ${value}=    Get value from json    ${recvdMsg_temp}    $.value
    ${value}=    Set variable    ${value}[0]
    ${enable}=    Get value from json    ${recvdMsg_temp}    $.enable
    ${enable}=    Set variable    ${enable}[0]
    Should Be Equal As Numbers    ${value}    ${v}  
    Should Be Equal As Numbers    ${enable}    ${e}  
check the value disable in Json array
    [Arguments]    ${tag}=NULL    ${e}=0   ${index}=0
    ${recvdMsg_temp}=    Set variable    ${RMsg}[${index}]
    ${recvdMsg_temp}=    Convert string to json    ${recvdMsg_temp}     
   IF    '${tag}'!='NULL'  
        ${recvdMsg_temp}=    Get Value From JSON    ${recvdMsg_temp}    $.${tag}
        ${recvdMsg_temp}=    Set variable    ${recvdMsg_temp}[0]
    END
    ${enable}=    Get value from json    ${recvdMsg_temp}    $.enable
    ${enable}=    Set variable    ${enable}[0]
    Should Be Equal As Numbers    ${enable}    ${0} 

check the value enable in Json
    [Arguments]    ${tag}    ${v}    ${e}
    ${recvdMsg_temp}=    Set variable    ${RMsg}[0]
    ${recvdMsg_temp}=    Convert string to json    ${recvdMsg_temp}     
    ${recvdMsg_temp}=    Get value from json    ${recvdMsg_temp}    $.${tag}
    ${recvdMsg_temp}=    Set variable    ${recvdMsg_temp}[0]
    ${value}=    Get value from json    ${recvdMsg_temp}    $.value
    ${value}=    Set variable    ${value}[0]
    ${enable}=    Get value from json    ${recvdMsg_temp}    $.enable
    ${enable}=    Set variable    ${enable}[0]
    Should Be Equal As Numbers    ${value}    ${v}  
    Should Be Equal As Numbers    ${enable}    ${e}  

check the value disable in Json
    [Arguments]    ${tag}
    ${recvdMsg_temp}=    Set variable    ${RMsg}[1]
    ${recvdMsg_temp}=    Convert string to json    ${recvdMsg_temp}     
    ${recvdMsg_temp}=    Get value from json    ${recvdMsg_temp}    $.${tag}
    ${recvdMsg_temp}=    Set variable    ${recvdMsg_temp}[0]
    ${enable}=    Get value from json    ${recvdMsg_temp}    $.enable
    ${enable}=    Set variable    ${enable}[0]
    Should Be Equal As Numbers    ${enable}    ${0} 

get command response and creationtime from 2030 server
   ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}     /rsps/schedule/rsp
   ${resp_root} = 	Parse XML 	${resp.content}
   Should Be Equal 	${resp_root.tag} 	DERControlResponse
   ${elem} = 	Get Elements 	${resp_root} 	.//Response
   &{commandresponse}=   Create Dictionary
   FOR    ${element}    IN    @{elem}
       ${status} = 	Get Element Text 	${element} 	status     
       ${createdDateTime}=     Get Element Text 	${element} 	createdDateTime
       Set To Dictionary     ${commandresponse}    ${status}=${createdDateTime}
   END
   [Return]    ${commandresponse}

Should Contain Client Schedule Response
   [Arguments]    ${response_code}
   ${responsedict}=    get command response and creationtime from 2030 server
   Dictionary Should Contain Key    ${responsedict}    ${response_code}
   Set Test Variable    ${schedulerespdict}    ${responsedict}
*** Test Cases ***
Ieee2030.5-AggregatorClient-DisableCommand-ActiveControl
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_disable1}
    ...    AND    Log to console    Active Control scheduled for 30 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl1}    ${20}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_disableControl}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_disableControl1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    ${cumulative_duration}=    Get Element Text 	${db_srv_disableControl1}    ./DERControl/interval_duration
    ${controlendtime}=    Evaluate    ${controlstarttime}+${cumulative_duration}-${1}

    Log    ${controlstarttime} : ${controlendtime}
    
    ####Control source xml List####
    ${control_source_list}=    Create List    ${db_srv_disable1}    ${db_srv_disableControl1}

    ####Each Mapped Points Metadata#### 
                                        #FunctionSet_DataSet                ScaleFactor  ModelNo     PointID               Block    BlockNo
    ${MappedPoint_1}=     Create List    opModFixedPFAbsorbW_displacement    ${1}        ${63001}    uint16_4              fixed    ${0}
    ${MappedPoint_2}=     Create List    opModFixedPFAbsorbW_Enable          ${1}        ${63001}    int32_3               fixed    ${0}
    ${MappedPoint_3}=     Create List    opModFixedPFInjectW_displacement    ${1}        ${63001}    uint32_3              fixed    ${0}
    ${MappedPoint_4}=     Create List    opModFixedPFInjectW_Enable          ${1}        ${63001}    int64                 fixed    ${0}
    ${MappedPoint_5}=     Create List    opModFixedVar_value                 ${1}        ${123}      Conn_WinTms           fixed    ${0}
    ${MappedPoint_6}=     Create List    opModFixedVar_Enable                ${1}        ${123}      Conn_RvrtTms          fixed    ${0}
    ${MappedPoint_7}=     Create List    opModFixedW                         ${1}        ${123}      WMaxLimPct            fixed    ${0}
    ${MappedPoint_8}=     Create List    opModFixedW_Enable                  ${1}        ${123}      WMaxLimPct_WinTms     fixed    ${0}
    ${MappedPoint_9}=     Create List    opModFreqDroop_dBOF                 ${1}        ${123}      WMaxLimPct_RvrtTms    fixed    ${0}
    ${MappedPoint_10}=    Create List    opModFreqDroop_Enable               ${1}        ${123}      WMaxLimPct_RmpTms     fixed    ${0}
    ${MappedPoint_11}=    Create List    opModMaxLimW                        ${1}        ${123}      OutPFSet              fixed    ${0}
    ${MappedPoint_12}=    Create List    opModMaxLimW_Enable                 ${1}        ${123}      OutPFSet_WinTms       fixed    ${0}

    ####Mapping List####
    ${ControlToMapping_List}=    Create List    ${MappedPoint_1}    ${MappedPoint_2}    ${MappedPoint_3}    ${MappedPoint_4}    ${MappedPoint_5}    ${MappedPoint_6}    ${MappedPoint_7}    ${MappedPoint_8}    ${MappedPoint_9}    ${MappedPoint_10}    ${MappedPoint_11}    ${MappedPoint_12}

    ${pointlist_structure}    ${expectedtvaluelist}=    Creating mapped point structure    ${ControlToMapping_List}    ${control_source_list}

    &{valuedict1}=     Create Dictionary    ${controlstarttime}=${expectedtvaluelist}[0][1]
    &{valuedict2}=     Create Dictionary    ${controlstarttime}=${expectedtvaluelist}[1][1]    ${controlendtime}=${0}
    &{valuedict3}=     Create Dictionary    ${controlstarttime}=${expectedtvaluelist}[2][1]
    &{valuedict4}=     Create Dictionary    ${controlstarttime}=${expectedtvaluelist}[3][1]    ${controlendtime}=${0}
    &{valuedict5}=     Create Dictionary    ${controlstarttime}=${expectedtvaluelist}[4][1]
    &{valuedict6}=     Create Dictionary    ${controlstarttime}=${expectedtvaluelist}[5][1]    ${controlendtime}=${0}
    &{valuedict7}=     Create Dictionary    ${controlstarttime}=${expectedtvaluelist}[6][1]
    &{valuedict8}=     Create Dictionary    ${controlstarttime}=${expectedtvaluelist}[7][1]    ${controlendtime}=${0}
    &{valuedict9}=     Create Dictionary    ${controlstarttime}=${expectedtvaluelist}[8][1]
    &{valuedict10}=    Create Dictionary    ${controlstarttime}=${expectedtvaluelist}[9][1]    ${controlendtime}=${0}
    &{valuedict11}=    Create Dictionary    ${controlstarttime}=${expectedtvaluelist}[10][1]
    &{valuedict12}=    Create Dictionary    ${controlstarttime}=${expectedtvaluelist}[11][1]    ${controlendtime}=${0}
    
    Set To Dictionary    ${pointlist_structure}[0]    expectedvalue=${valuedict1}
    Set To Dictionary    ${pointlist_structure}[1]    expectedvalue=${valuedict2}
    Set To Dictionary    ${pointlist_structure}[2]    expectedvalue=${valuedict3}
    Set To Dictionary    ${pointlist_structure}[3]    expectedvalue=${valuedict4}
    Set To Dictionary    ${pointlist_structure}[4]    expectedvalue=${valuedict5}
    Set To Dictionary    ${pointlist_structure}[5]    expectedvalue=${valuedict6}
    Set To Dictionary    ${pointlist_structure}[6]    expectedvalue=${valuedict7}
    Set To Dictionary    ${pointlist_structure}[7]    expectedvalue=${valuedict8}
    Set To Dictionary    ${pointlist_structure}[8]    expectedvalue=${valuedict9}
    Set To Dictionary    ${pointlist_structure}[9]    expectedvalue=${valuedict10}
    Set To Dictionary    ${pointlist_structure}[10]    expectedvalue=${valuedict11}
    Set To Dictionary    ${pointlist_structure}[11]    expectedvalue=${valuedict12}

    Log    Final Structure: ${pointlist_structure}
    Log    Expected Value List: ${expectedtvaluelist}
    
    Monitor commands written to point list    ${cumulative_duration}    ${pointlist_structure}


Ieee2030.5-AggregatorClient-DisableCommand-DefaultControlOnly
    [Documentation]    = AT-GPC-2030.5-2 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_disable2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_disableControl}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_disableControl2}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    ${currservertime}=    Current time from server as integer

    ####Control source xml List####
    ${control_source_list}=    Create List    ${db_srv_disable2}

    ####Each Mapped Points Metadata#### 
                                       #FunctionSet_DataSet                ScaleFactor  ModelNo   PointID     Block    BlockNo
    ${MappedPoint_1}=    Create List    opModFixedPFAbsorbW_displacement    ${1}        ${121}    VRef        fixed    ${0}
    ${MappedPoint_2}=    Create List    opModFixedPFAbsorbW_Enable          ${1}        ${121}    VArMaxQ1    fixed    ${0}
    ${MappedPoint_3}=    Create List    opModFixedPFInjectW_displacement    ${1}        ${121}    VMax        fixed    ${0}
    ${MappedPoint_4}=    Create List    opModFixedPFInjectW_Enable          ${1}        ${121}    VArMaxQ2    fixed    ${0}
    ${MappedPoint_5}=    Create List    opModFixedW                         ${0.01}     ${121}    VMin        fixed    ${0}
    ${MappedPoint_6}=    Create List    opModFixedW_Enable                  ${1}        ${121}    VArMaxQ3    fixed    ${0}

    ####Mapping List####
    ${ControlToMapping_List}=    Create List    ${MappedPoint_1}    ${MappedPoint_2}    ${MappedPoint_3}    ${MappedPoint_4}    ${MappedPoint_5}    ${MappedPoint_6}

    ${pointlist_structure}    ${expectedtvaluelist}=    Creating mapped point structure    ${ControlToMapping_List}    ${control_source_list}

    ${cumulative_duration}=    Evaluate    ${30}+${0}

    &{valuedict1}=    Create Dictionary    ${currservertime}=${expectedtvaluelist}[0][0]
    &{valuedict2}=    Create Dictionary    ${currservertime}=${expectedtvaluelist}[1][0]
    &{valuedict3}=    Create Dictionary    ${currservertime}=${expectedtvaluelist}[2][0]
    &{valuedict4}=    Create Dictionary    ${currservertime}=${expectedtvaluelist}[3][0]
    &{valuedict5}=    Create Dictionary    ${currservertime}=${expectedtvaluelist}[4][0]
    &{valuedict6}=    Create Dictionary    ${currservertime}=${expectedtvaluelist}[5][0]
    
    Set To Dictionary    ${pointlist_structure}[0]    expectedvalue=${valuedict1}
    Set To Dictionary    ${pointlist_structure}[1]    expectedvalue=${valuedict2}
    Set To Dictionary    ${pointlist_structure}[2]    expectedvalue=${valuedict3}
    Set To Dictionary    ${pointlist_structure}[3]    expectedvalue=${valuedict4}
    Set To Dictionary    ${pointlist_structure}[4]    expectedvalue=${valuedict5}
    Set To Dictionary    ${pointlist_structure}[5]    expectedvalue=${valuedict6}

    Log    Final Structure: ${pointlist_structure}
    Log    Expected Value List: ${expectedtvaluelist}

    Monitor commands written to point list    ${cumulative_duration}    ${pointlist_structure}


Ieee2030.5-AggregatorClient-DisableCommand-ConsecutiveActiveControl
    [Documentation]    = AT-GPC-2030.5-3 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_disable3}
    ...    AND    Log to console    Active Control 1 scheduled for 20 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl2}    ${20}
    ...    AND    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ...    AND    Log to console    Active Control 2 scheduled for 20 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl3}    ${40}
    ...    AND    Set local Variable    ${timeinterval2}    ${controlstarttime}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_disableControl}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_disableControl3}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    ${timeinterval2}=    Evaluate    ${timeinterval2}-${1}
    ${control2duration}=    Get Element Text 	${db_srv_disableControl3}    ./DERControl/interval_duration
    ${timeinterval3}=    Evaluate    ${timeinterval2}+${control2duration}

    Log    ${timeinterval1} : ${timeinterval2} : ${timeinterval3}

    ${cumulative_duration}=    Evaluate    ${60}+${0}

    ####Control source xml List####
    ${control_source_list}=    Create List    ${db_srv_disable1}    ${db_srv_disableControl2}    ${db_srv_disableControl3}

    ####Each Mapped Points Metadata#### 
                                       #FunctionSet_DataSet                ScaleFactor  ModelNo   PointID     Block    BlockNo
    ${MappedPoint_1}=    Create List    opModFixedPFAbsorbW_displacement    ${1}        ${121}    VRef        fixed    ${0}
    ${MappedPoint_2}=    Create List    opModFixedPFAbsorbW_Enable          ${1}        ${121}    VArMaxQ1    fixed    ${0}
    ${MappedPoint_3}=    Create List    opModFixedPFInjectW_displacement    ${1}        ${121}    VMax        fixed    ${0}
    ${MappedPoint_4}=    Create List    opModFixedPFInjectW_Enable          ${1}        ${121}    VArMaxQ2    fixed    ${0}
    ${MappedPoint_5}=    Create List    opModFixedW                         ${0.01}     ${121}    VMin        fixed    ${0}
    ${MappedPoint_6}=    Create List    opModFixedW_Enable                  ${1}        ${121}    VArMaxQ3    fixed    ${0}

    ####Mapping List####
    ${ControlToMapping_List}=    Create List    ${MappedPoint_1}    ${MappedPoint_2}    ${MappedPoint_3}    ${MappedPoint_4}    ${MappedPoint_5}    ${MappedPoint_6}

    ${pointlist_structure}    ${expectedtvaluelist}=    Creating mapped point structure    ${ControlToMapping_List}    ${control_source_list}

    &{valuedict1}=     Create Dictionary    ${timeinterval1}=${expectedtvaluelist}[0][1]
    &{valuedict2}=     Create Dictionary    ${timeinterval1}=${expectedtvaluelist}[1][1]    ${timeinterval2}=${0}
    &{valuedict3}=     Create Dictionary    ${timeinterval1}=${expectedtvaluelist}[2][1]
    &{valuedict4}=     Create Dictionary    ${timeinterval1}=${expectedtvaluelist}[3][1]    ${timeinterval2}=${0}
    &{valuedict5}=     Create Dictionary    ${timeinterval1}=${expectedtvaluelist}[4][1]    ${timeinterval2}=${expectedtvaluelist}[4][2]
    &{valuedict6}=     Create Dictionary    ${timeinterval1}=${expectedtvaluelist}[5][1]    ${timeinterval2}=${expectedtvaluelist}[5][2]    ${timeinterval3}=${0}
    
    Set To Dictionary    ${pointlist_structure}[0]    expectedvalue=${valuedict1}
    Set To Dictionary    ${pointlist_structure}[1]    expectedvalue=${valuedict2}
    Set To Dictionary    ${pointlist_structure}[2]    expectedvalue=${valuedict3}
    Set To Dictionary    ${pointlist_structure}[3]    expectedvalue=${valuedict4}
    Set To Dictionary    ${pointlist_structure}[4]    expectedvalue=${valuedict5}
    Set To Dictionary    ${pointlist_structure}[5]    expectedvalue=${valuedict6}

    Log    Final Structure: ${pointlist_structure}
    Log    Expected List: ${expectedtvaluelist}

    Monitor commands written to point list    ${cumulative_duration}    ${pointlist_structure}


Ieee2030.5-DirectClient-DisableCommand-Default-ControlA-ControlB-Default-NoOverlap
    [Documentation]    = AT-GPC-2030.5-4 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_disable4}
    ...    AND    Log to console    Active Control 1 scheduled for 20 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl2}    ${20}
    ...    AND    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ...    AND    Log to console    Active Control 2 scheduled for 20 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl3}    ${40}
    ...    AND    Set local Variable    ${timeinterval2}    ${controlstarttime}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_disableControl}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_disableControl3}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    ${currservertime}=    Current time from server as integer
    ${timeinterval2}=    Evaluate    ${timeinterval2}-${2}
    ${control2duration}=    Get Element Text 	${db_srv_disableControl3}    ./DERControl/interval_duration
    ${timeinterval3}=    Evaluate    ${timeinterval2}+${control2duration}

    Log    ${timeinterval1} : ${timeinterval2} : ${timeinterval3}

    ${cumulative_duration}=    Evaluate    ${60}+${0}

    ####Control source xml List####
    ${control_source_list}=    Create List    ${db_srv_disable4}    ${db_srv_disableControl2}    ${db_srv_disableControl3}

    ####Each Mapped Points Metadata#### 
                                       #FunctionSet_DataSet                ScaleFactor  ModelNo   PointID     Block    BlockNo
    ${MappedPoint_1}=    Create List    opModFixedPFAbsorbW_displacement    ${1}        ${121}    VRef        fixed    ${0}
    ${MappedPoint_2}=    Create List    opModFixedPFAbsorbW_Enable          ${1}        ${121}    VArMaxQ1    fixed    ${0}
    ${MappedPoint_3}=    Create List    opModFixedPFInjectW_displacement    ${1}        ${121}    VMax        fixed    ${0}
    ${MappedPoint_4}=    Create List    opModFixedPFInjectW_Enable          ${1}        ${121}    VArMaxQ2    fixed    ${0}
    ${MappedPoint_5}=    Create List    opModFixedW                         ${0.01}     ${121}    VMin        fixed    ${0}
    ${MappedPoint_6}=    Create List    opModFixedW_Enable                  ${1}        ${121}    VArMaxQ3    fixed    ${0}

    ####Mapping List####
    ${ControlToMapping_List}=    Create List    ${MappedPoint_1}    ${MappedPoint_2}    ${MappedPoint_3}    ${MappedPoint_4}    ${MappedPoint_5}    ${MappedPoint_6}

    ${pointlist_structure}    ${expectedvaluelist}=    Creating mapped point structure    ${ControlToMapping_List}    ${control_source_list}

    &{valuedict1}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[0][0]    ${timeinterval1}=${expectedvaluelist}[0][1]    ${timeinterval2}=${expectedvaluelist}[0][0]
    &{valuedict2}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[1][0]    ${timeinterval1}=${expectedvaluelist}[1][1]    ${timeinterval2}=${expectedvaluelist}[1][0]
    &{valuedict3}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[2][0]    ${timeinterval1}=${expectedvaluelist}[2][1]    ${timeinterval2}=${expectedvaluelist}[2][0]
    &{valuedict4}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[3][0]    ${timeinterval1}=${expectedvaluelist}[3][1]    ${timeinterval2}=${expectedvaluelist}[3][0]
    &{valuedict5}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[4][0]    ${timeinterval1}=${expectedvaluelist}[4][1]    ${timeinterval2}=${expectedvaluelist}[4][2]    ${timeinterval3}=${expectedvaluelist}[4][0]
    &{valuedict6}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[5][0]    ${timeinterval1}=${expectedvaluelist}[5][1]    ${timeinterval2}=${expectedvaluelist}[5][2]    ${timeinterval3}=${expectedvaluelist}[5][0]
    
    Set To Dictionary    ${pointlist_structure}[0]    expectedvalue=${valuedict1}
    Set To Dictionary    ${pointlist_structure}[1]    expectedvalue=${valuedict2}
    Set To Dictionary    ${pointlist_structure}[2]    expectedvalue=${valuedict3}
    Set To Dictionary    ${pointlist_structure}[3]    expectedvalue=${valuedict4}
    Set To Dictionary    ${pointlist_structure}[4]    expectedvalue=${valuedict5}
    Set To Dictionary    ${pointlist_structure}[5]    expectedvalue=${valuedict6}

    Log    Final Structure: ${pointlist_structure}
    Log    Expected Value List: ${expectedvaluelist}

    Monitor commands written to point list    ${cumulative_duration}    ${pointlist_structure}


Ieee2030.5-DirectClient-DisableCommand-Default-ControlA-ControlB-Default-PartialOverlap
    [Documentation]    = AT-GPC-2030.5-5 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_disable4}
    ...    AND    Log to console    Active Control 1 scheduled for 20 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl2}    ${20}
    ...    AND    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ...    AND    Log to console    Active Control 2 scheduled for 20 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl3}    ${30}
    ...    AND    Set local Variable    ${timeinterval2}    ${controlstarttime}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_disableControl}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_disableControl3}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    ${control1duration}=    Get Element Text 	${db_srv_disableControl2}    ./DERControl/interval_duration
    ${timeinterval3}=    Evaluate    ${timeinterval1}+${control1duration}-${1}

    ${timeinterval2}=    Evaluate    ${timeinterval2}-${1}
    ${control2duration}=    Get Element Text 	${db_srv_disableControl3}    ./DERControl/interval_duration
    ${timeinterval4}=    Evaluate    ${timeinterval2}+${control2duration}

    ${currservertime}=    Current time from server as integer
    
    Log    ${currservertime} : ${timeinterval1} : ${timeinterval2} : ${timeinterval3} : ${timeinterval4}

    ${cumulative_duration}=    Evaluate    ${60}+${0}

    ####Control source xml List####
    ${control_source_list}=    Create List    ${db_srv_disable4}    ${db_srv_disableControl2}    ${db_srv_disableControl3}

    ####Each Mapped Points Metadata#### 
                                       #FunctionSet_DataSet                ScaleFactor  ModelNo   PointID     Block    BlockNo
    ${MappedPoint_1}=    Create List    opModFixedPFAbsorbW_displacement    ${1}        ${121}    VRef        fixed    ${0}
    ${MappedPoint_2}=    Create List    opModFixedPFAbsorbW_Enable          ${1}        ${121}    VArMaxQ1    fixed    ${0}
    ${MappedPoint_3}=    Create List    opModFixedPFInjectW_displacement    ${1}        ${121}    VMax        fixed    ${0}
    ${MappedPoint_4}=    Create List    opModFixedPFInjectW_Enable          ${1}        ${121}    VArMaxQ2    fixed    ${0}
    ${MappedPoint_5}=    Create List    opModFixedW                         ${0.01}     ${121}    VMin        fixed    ${0}
    ${MappedPoint_6}=    Create List    opModFixedW_Enable                  ${1}        ${121}    VArMaxQ3    fixed    ${0}

    ####Mapping List####
    ${ControlToMapping_List}=    Create List    ${MappedPoint_1}    ${MappedPoint_2}    ${MappedPoint_3}    ${MappedPoint_4}    ${MappedPoint_5}    ${MappedPoint_6}

    ${pointlist_structure}    ${expectedvaluelist}=    Creating mapped point structure    ${ControlToMapping_List}    ${control_source_list}

    &{valuedict1}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[0][0]    ${timeinterval1}=${expectedvaluelist}[0][1]    ${timeinterval3}=${expectedvaluelist}[0][0]
    &{valuedict2}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[1][0]    ${timeinterval1}=${expectedvaluelist}[1][1]    ${timeinterval3}=${expectedvaluelist}[1][0]
    &{valuedict3}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[2][0]    ${timeinterval1}=${expectedvaluelist}[2][1]    ${timeinterval3}=${expectedvaluelist}[2][0]
    &{valuedict4}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[3][0]    ${timeinterval1}=${expectedvaluelist}[3][1]    ${timeinterval3}=${expectedvaluelist}[3][0]
    &{valuedict5}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[4][0]    ${timeinterval2}=${expectedvaluelist}[4][2]    ${timeinterval4}=${expectedvaluelist}[4][0]
    &{valuedict6}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[5][0]    ${timeinterval2}=${expectedvaluelist}[5][2]    ${timeinterval4}=${expectedvaluelist}[5][0]
    
    Set To Dictionary    ${pointlist_structure}[0]    expectedvalue=${valuedict1}
    Set To Dictionary    ${pointlist_structure}[1]    expectedvalue=${valuedict2}
    Set To Dictionary    ${pointlist_structure}[2]    expectedvalue=${valuedict3}
    Set To Dictionary    ${pointlist_structure}[3]    expectedvalue=${valuedict4}
    Set To Dictionary    ${pointlist_structure}[4]    expectedvalue=${valuedict5}
    Set To Dictionary    ${pointlist_structure}[5]    expectedvalue=${valuedict6}

    Log    Final Structure: ${pointlist_structure}
    Log    Expected Value List: ${expectedvaluelist}

    Monitor commands written to point list    ${cumulative_duration}    ${pointlist_structure}


Ieee2030.5-DirectClient-DisableCommand-Default-ControlA-ControlB-Default-FullOverlap
    [Documentation]    = AT-GPC-2030.5-6 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_disable4}
    ...    AND    Log to console    Active Control 1 scheduled for 20 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl4}    ${20}
    ...    AND    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ...    AND    Log to console    Active Control 2 scheduled for 20 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl5}    ${20}
    ...    AND    Set local Variable    ${timeinterval2}    ${controlstarttime}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_disableControl}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_disableControl3}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    ${timeinterval2}=    Evaluate    ${timeinterval2}-${1}
    ${control2duration}=    Get Element Text 	${db_srv_disableControl5}    ./DERControl/interval_duration
    ${timeinterval3}=    Evaluate    ${timeinterval2}+${control2duration}

    ${currservertime}=    Current time from server as integer
    
    Log    Start time for different control regions: ${currservertime} : ${timeinterval2} : ${timeinterval3}

    ${cumulative_duration}=    Evaluate    ${20}+${0}

    ####Control source xml List####
    ${control_source_list}=    Create List    ${db_srv_disable4}    ${db_srv_disableControl4}    ${db_srv_disableControl5}

    ####Each Mapped Points Metadata#### 
                                       #FunctionSet_DataSet                ScaleFactor  ModelNo   PointID     Block    BlockNo
    ${MappedPoint_1}=    Create List    opModFixedPFAbsorbW_displacement    ${1}        ${121}    VRef        fixed    ${0}
    ${MappedPoint_2}=    Create List    opModFixedPFAbsorbW_Enable          ${1}        ${121}    VArMaxQ1    fixed    ${0}
    ${MappedPoint_3}=    Create List    opModFixedPFInjectW_displacement    ${1}        ${121}    VMax        fixed    ${0}
    ${MappedPoint_4}=    Create List    opModFixedPFInjectW_Enable          ${1}        ${121}    VArMaxQ2    fixed    ${0}
    ${MappedPoint_5}=    Create List    opModFixedW                         ${0.01}     ${121}    VMin        fixed    ${0}
    ${MappedPoint_6}=    Create List    opModFixedW_Enable                  ${1}        ${121}    VArMaxQ3    fixed    ${0}

    ####Mapping List####
    ${ControlToMapping_List}=    Create List    ${MappedPoint_1}    ${MappedPoint_2}    ${MappedPoint_3}    ${MappedPoint_4}    ${MappedPoint_5}    ${MappedPoint_6}

    ${pointlist_structure}    ${expectedvaluelist}=    Creating mapped point structure    ${ControlToMapping_List}    ${control_source_list}

    &{valuedict1}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[0][0]    ${timeinterval2}=${expectedvaluelist}[0][2]    ${timeinterval3}=${expectedvaluelist}[0][0]
    &{valuedict2}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[1][0]    ${timeinterval2}=${expectedvaluelist}[1][2]    ${timeinterval3}=${expectedvaluelist}[1][0]
    &{valuedict3}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[2][0]    ${timeinterval2}=${expectedvaluelist}[2][2]    ${timeinterval3}=${expectedvaluelist}[2][0]
    &{valuedict4}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[3][0]    ${timeinterval2}=${expectedvaluelist}[3][2]    ${timeinterval3}=${expectedvaluelist}[3][0]
    &{valuedict5}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[4][0]    ${timeinterval2}=${expectedvaluelist}[4][2]    ${timeinterval3}=${expectedvaluelist}[4][0]
    &{valuedict6}=     Create Dictionary    ${currservertime}=${expectedvaluelist}[5][0]    ${timeinterval2}=${expectedvaluelist}[5][2]    ${timeinterval3}=${expectedvaluelist}[5][0]
    
    Set To Dictionary    ${pointlist_structure}[0]    expectedvalue=${valuedict1}
    Set To Dictionary    ${pointlist_structure}[1]    expectedvalue=${valuedict2}
    Set To Dictionary    ${pointlist_structure}[2]    expectedvalue=${valuedict3}
    Set To Dictionary    ${pointlist_structure}[3]    expectedvalue=${valuedict4}
    Set To Dictionary    ${pointlist_structure}[4]    expectedvalue=${valuedict5}
    Set To Dictionary    ${pointlist_structure}[5]    expectedvalue=${valuedict6}

    Log    Final Structure: ${pointlist_structure}
    Log    Expected Value List: ${expectedvaluelist}

    Monitor commands written to point list    ${cumulative_duration}    ${pointlist_structure}


Ieee2030.5-AggregatorClient-DisableCommand-DefaultControl-OfflineDefault
    [Documentation]    = AT-GPC-2030.5-7 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_disable5}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_disableControl}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_disableControl4}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    Set local variable    ${offlineTimeout}    ${45}
    ####Control source xml List####
    ${control_source_list}=    Create List    ${db_srv_disable5}

    ####Each Mapped Points Metadata#### 
                                       #FunctionSet_DataSet                ScaleFactor  ModelNo   PointID     Block    BlockNo
    ${MappedPoint_1}=    Create List    opModFixedPFAbsorbW_displacement    ${1}        ${121}    VRef        fixed    ${0}
    ${MappedPoint_2}=    Create List    opModFixedPFAbsorbW_Enable          ${1}        ${121}    VArMaxQ1    fixed    ${0}
    ${MappedPoint_3}=    Create List    opModFixedPFInjectW_displacement    ${1}        ${121}    VMax        fixed    ${0}
    ${MappedPoint_4}=    Create List    opModFixedPFInjectW_Enable          ${1}        ${121}    VArMaxQ2    fixed    ${0}
    ${MappedPoint_5}=    Create List    opModFixedW                         ${0.01}     ${121}    VMin        fixed    ${0}
    ${MappedPoint_6}=    Create List    opModFixedW_Enable                  ${1}        ${121}    VArMaxQ3    fixed    ${0}

    ####Mapping List####
    ${ControlToMapping_List}=    Create List    ${MappedPoint_1}    ${MappedPoint_2}    ${MappedPoint_3}    ${MappedPoint_4}    ${MappedPoint_5}    ${MappedPoint_6}

    ${pointlist_structure}    ${expectedvaluelist}=    Creating mapped point structure    ${ControlToMapping_List}    ${control_source_list}

    Run Keyword And Continue On Failure    verify command is being written to point    ${pointlist_structure}[0][model]    ${pointlist_structure}[0][point]    ${pointlist_structure}[0][block]    ${pointlist_structure}[0][blocknumber]    ${expectedvaluelist}[0][0]     ${TRUE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${pointlist_structure}[1][model]    ${pointlist_structure}[1][point]    ${pointlist_structure}[1][block]    ${pointlist_structure}[1][blocknumber]    ${expectedvaluelist}[1][0]     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${pointlist_structure}[2][model]    ${pointlist_structure}[2][point]    ${pointlist_structure}[2][block]    ${pointlist_structure}[2][blocknumber]    ${expectedvaluelist}[2][0]     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${pointlist_structure}[3][model]    ${pointlist_structure}[3][point]    ${pointlist_structure}[3][block]    ${pointlist_structure}[3][blocknumber]    ${expectedvaluelist}[3][0]     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${pointlist_structure}[4][model]    ${pointlist_structure}[4][point]    ${pointlist_structure}[4][block]    ${pointlist_structure}[4][blocknumber]    ${expectedvaluelist}[4][0]     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${pointlist_structure}[5][model]    ${pointlist_structure}[5][point]    ${pointlist_structure}[5][block]    ${pointlist_structure}[5][blocknumber]    ${expectedvaluelist}[5][0]     ${FALSE}

    stop 2030.5 server    

    ### Check if offline preconfigured control written ###
    Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    fetch value and check if written    ${pointlist_structure}[0][model]    ${pointlist_structure}[0][point]    ${pointlist_structure}[0][block]    ${pointlist_structure}[0][blocknumber]    ${500}
    Wait Until Keyword Succeeds    4x                    1s    fetch value and check if written    ${pointlist_structure}[1][model]    ${pointlist_structure}[1][point]    ${pointlist_structure}[1][block]    ${pointlist_structure}[1][blocknumber]    ${1}
    Wait Until Keyword Succeeds    4x                    1s    fetch value and check if written    ${pointlist_structure}[2][model]    ${pointlist_structure}[2][point]    ${pointlist_structure}[2][block]    ${pointlist_structure}[2][blocknumber]    ${600}
    Wait Until Keyword Succeeds    4x                    1s    fetch value and check if written    ${pointlist_structure}[3][model]    ${pointlist_structure}[3][point]    ${pointlist_structure}[3][block]    ${pointlist_structure}[3][blocknumber]    ${1}


Ieee2030.5-AggregatorClient-DisableCommand-ActiveControl-OfflineDefault
    [Documentation]    = AT-GPC-2030.5-8 =
    [tags]    protocol_ieee20305sx   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_disable6}
    ...    AND    Log to console    Active Control 1 scheduled for 50 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl6}
    ...    AND    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_disableControl}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_disableControl4}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    Log communication log    ${DEV_IP}    5683
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    Set local variable    ${offlineTimeout}    ${55}

    ####Control source xml List####
    ${control_source_list}=    Create List    ${db_srv_disable6}    ${db_srv_disableControl6}

    ####Each Mapped Points Metadata#### 
                                       #FunctionSet_DataSet                ScaleFactor  ModelNo   PointID     Block    BlockNo
    ${MappedPoint_1}=    Create List    opModFixedPFAbsorbW_displacement    ${1}        ${121}    VRef        fixed    ${0}
    ${MappedPoint_2}=    Create List    opModFixedPFAbsorbW_Enable          ${1}        ${121}    VArMaxQ1    fixed    ${0}
    ${MappedPoint_3}=    Create List    opModFixedPFInjectW_displacement    ${1}        ${121}    VMax        fixed    ${0}
    ${MappedPoint_4}=    Create List    opModFixedPFInjectW_Enable          ${1}        ${121}    VArMaxQ2    fixed    ${0}
    ${MappedPoint_5}=    Create List    opModFixedW                         ${0.01}     ${121}    VMin        fixed    ${0}
    ${MappedPoint_6}=    Create List    opModFixedW_Enable                  ${1}        ${121}    VArMaxQ3    fixed    ${0}

    ####Mapping List####
    ${ControlToMapping_List}=    Create List    ${MappedPoint_1}    ${MappedPoint_2}    ${MappedPoint_3}    ${MappedPoint_4}    ${MappedPoint_5}    ${MappedPoint_6}

    ${pointlist_structure}    ${expectedvaluelist}=    Creating mapped point structure    ${ControlToMapping_List}    ${control_source_list}

    Run Keyword And Continue On Failure    verify command is being written to point    ${pointlist_structure}[0][model]    ${pointlist_structure}[0][point]    ${pointlist_structure}[0][block]    ${pointlist_structure}[0][blocknumber]    ${expectedvaluelist}[0][1]     ${TRUE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${pointlist_structure}[1][model]    ${pointlist_structure}[1][point]    ${pointlist_structure}[1][block]    ${pointlist_structure}[1][blocknumber]    ${expectedvaluelist}[1][1]     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${pointlist_structure}[2][model]    ${pointlist_structure}[2][point]    ${pointlist_structure}[2][block]    ${pointlist_structure}[2][blocknumber]    ${expectedvaluelist}[2][1]     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${pointlist_structure}[3][model]    ${pointlist_structure}[3][point]    ${pointlist_structure}[3][block]    ${pointlist_structure}[3][blocknumber]    ${expectedvaluelist}[3][1]     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${pointlist_structure}[4][model]    ${pointlist_structure}[4][point]    ${pointlist_structure}[4][block]    ${pointlist_structure}[4][blocknumber]    ${expectedvaluelist}[4][1]     ${FALSE}
    Run Keyword And Continue On Failure    verify command is being written to point    ${pointlist_structure}[5][model]    ${pointlist_structure}[5][point]    ${pointlist_structure}[5][block]    ${pointlist_structure}[5][blocknumber]    ${expectedvaluelist}[5][1]     ${FALSE}

    stop 2030.5 server    

    ### Check if offline preconfigured control written ###
    Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    fetch value and check if written    ${pointlist_structure}[0][model]    ${pointlist_structure}[0][point]    ${pointlist_structure}[0][block]    ${pointlist_structure}[0][blocknumber]    ${4600}
    Wait Until Keyword Succeeds    4x                    1s    fetch value and check if written    ${pointlist_structure}[1][model]    ${pointlist_structure}[1][point]    ${pointlist_structure}[1][block]    ${pointlist_structure}[1][blocknumber]    ${1}
    Wait Until Keyword Succeeds    4x                    1s    fetch value and check if written    ${pointlist_structure}[2][model]    ${pointlist_structure}[2][point]    ${pointlist_structure}[2][block]    ${pointlist_structure}[2][blocknumber]    ${2600}
    Wait Until Keyword Succeeds    4x                    1s    fetch value and check if written    ${pointlist_structure}[3][model]    ${pointlist_structure}[3][point]    ${pointlist_structure}[3][block]    ${pointlist_structure}[3][blocknumber]    ${1}
    Wait Until Keyword Succeeds    4x                    1s    fetch value and check if written    ${pointlist_structure}[4][model]    ${pointlist_structure}[4][point]    ${pointlist_structure}[4][block]    ${pointlist_structure}[4][blocknumber]    ${30}
    Wait Until Keyword Succeeds    4x                    1s    fetch value and check if written    ${pointlist_structure}[5][model]    ${pointlist_structure}[5][point]    ${pointlist_structure}[5][block]    ${pointlist_structure}[5][blocknumber]    ${0}


Ieee2030.5-AggregatorClient-DisableCommand-ActiveAfterOffline
    [Documentation]    = AT-GPC-2030.5-9 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_disable6}
    ...    AND    Log to console    Active Control 1 scheduled for 50 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl6}    ${40}
    ...    AND    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_disableControl}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_disableControl4}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    Set local variable    ${offlineTimeout}    ${60}

    stop 2030.5 server    

    ####Control source xml List####
    ${control_source_list}=    Create List    ${db_srv_disable6}    ${db_srv_disableControl6}

    ####Each Mapped Points Metadata#### 
                                       #FunctionSet_DataSet                ScaleFactor  ModelNo   PointID     Block    BlockNo
    ${MappedPoint_1}=    Create List    opModFixedPFAbsorbW_displacement    ${1}        ${121}    VRef        fixed    ${0}
    ${MappedPoint_2}=    Create List    opModFixedPFAbsorbW_Enable          ${1}        ${121}    VArMaxQ1    fixed    ${0}
    ${MappedPoint_3}=    Create List    opModFixedPFInjectW_displacement    ${1}        ${121}    VMax        fixed    ${0}
    ${MappedPoint_4}=    Create List    opModFixedPFInjectW_Enable          ${1}        ${121}    VArMaxQ2    fixed    ${0}
    ${MappedPoint_5}=    Create List    opModFixedW                         ${0.01}     ${121}    VMin        fixed    ${0}
    ${MappedPoint_6}=    Create List    opModFixedW_Enable                  ${1}        ${121}    VArMaxQ3    fixed    ${0}

    ####Mapping List####
    ${ControlToMapping_List}=    Create List    ${MappedPoint_1}    ${MappedPoint_2}    ${MappedPoint_3}    ${MappedPoint_4}    ${MappedPoint_5}    ${MappedPoint_6}

    ${pointlist_structure}    ${expectedvaluelist}=    Creating mapped point structure    ${ControlToMapping_List}    ${control_source_list}

    ### Check if offline preconfigured control written ###
    Wait Until Keyword Succeeds    ${offlineTimeout}x    1s    fetch value and check if written    ${pointlist_structure}[0][model]    ${pointlist_structure}[0][point]    ${pointlist_structure}[0][block]    ${pointlist_structure}[0][blocknumber]    ${240}
    Wait Until Keyword Succeeds    4x                    1s    fetch value and check if written    ${pointlist_structure}[1][model]    ${pointlist_structure}[1][point]    ${pointlist_structure}[1][block]    ${pointlist_structure}[1][blocknumber]    ${1}
    Wait Until Keyword Succeeds    4x                    1s    fetch value and check if written    ${pointlist_structure}[2][model]    ${pointlist_structure}[2][point]    ${pointlist_structure}[2][block]    ${pointlist_structure}[2][blocknumber]    ${520}
    Wait Until Keyword Succeeds    4x                    1s    fetch value and check if written    ${pointlist_structure}[3][model]    ${pointlist_structure}[3][point]    ${pointlist_structure}[3][block]    ${pointlist_structure}[3][blocknumber]    ${1}
Ieee2030.5-OpModEnergize-DisableControlMode-ToggleState-ConsecutiveActiveControl
    [Documentation]    = AT-GPC-2030.5-9 =
    [Tags]    protocol_ieee20305sx    not_ready          
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=v1/models/703/instances/1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=v1/models/703/instances/1  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    ${currtime}=    get current time from server
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModEnergize_1}    ${currtime}    ${20}      ${20}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModEnergize_2}    ${currtime}    ${40}     ${20}
    
    
    Set 2030.5 ip and broker ip in configuration file    ${2030_5_config_disableControl5}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    # sleep    15s
    Wait Until Keyword Succeeds    22x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      0      ES
    Log to Console    "Control 1 OpModEnergize:${value}"   
    Should Be Equal As Numbers    ${value}    ${1} 
    
    Wait Until Keyword Succeeds    25x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${value}=    Get tag value from custom template msg List      ${recvdMsg}      1      ES
    Log to Console    "Control 2 OpModEnergize:${value}"   
    Should Be Equal As Numbers    ${value}    ${1}  

Ieee2030.5-OpModEnergize-OpModConnect-DisableControlMode-ToggleState-AfterScheduledControl-NoDefault
    [Documentation]    = AT-GPC-2030.5-9 =
    [Tags]    protocol_ieee20305sx    not_ready          
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Check and Install Mosquitto
    ...    AND    Setup And Run Mosquitto    secure=${0}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls}
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=v1/models/703/instances/1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=v1/models/703/instances/1  qos=${0}  timeout=${0}    limit=${1}
    Set test variable    ${recvdMsg}
    ${currtime}=    get current time from server
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_OpModEnergize_OpModConnect_1}    ${currtime}    ${20}      ${20}
    
    
    Set 2030.5 ip and broker ip in configuration file    ${2030_5_config_disableControl6}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    # sleep    15s
    Wait Until Keyword Succeeds    22x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    ${energize}=    Get tag value from custom template msg List      ${recvdMsg}      0      ES
    ${connect}=    Get tag value from custom template msg List      ${recvdMsg}      0      ESVHi
    Log to Console    "Control 1 OpModEnergize:${energize}"   
    Log to Console    "Control 1 OpModConnect:${connect}"   

    Should Be Equal As Numbers    ${energize}    ${1} 
    Should Be Equal As Numbers    ${connect}    ${1} 

    
    Wait Until Keyword Succeeds    25x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    ${energize}=    Get tag value from custom template msg List      ${recvdMsg}      1      ES
    ${connect}=    Get tag value from custom template msg List      ${recvdMsg}      1      ESVHi
    Log to Console    "Control 1 OpModEnergize:${energize}"   
    Log to Console    "Control 1 OpModConnect:${connect}"   

    Should Be Equal As Numbers    ${energize}    ${0} 
    Should Be Equal As Numbers    ${connect}    ${0} 

Ieee2030.5-OpModEnergize-DisableControlMode-ToggleState-AfterScheduledControl-DefaultCntrlPresent
    [Documentation]    = AT-GPC-2030.5-10 =
    [tags]    protocol_ieee20305sx  
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_disable7}
    ...    AND    Log to console    Active Control 1 scheduled for 30 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl7}    ${20}
    ...    AND    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_disableControl}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_disableControl7}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
 
    Wait Until Keyword Succeeds    ${10}x        1s    fetch value and check if written    ${63001}      int16_11     repeating     ${0}     ${1}
    Wait Until Keyword Succeeds    ${9}x         2s    fetch value and check if written    ${63001}      int16_11     repeating     ${0}     ${0} 
    Wait Until Keyword Succeeds    ${9}x         2s    fetch value and check if written    ${63001}      int16_11     repeating     ${0}     ${1}

Ieee2030.5-OpModEnergize-DisableControlMode-NoAction-AfterScheduledControl-DefaultCntrlPresent
    [Documentation]    = AT-GPC-2030.5-10 =
    [tags]    protocol_ieee20305sx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_disable7}
    ...    AND    Log to console    Active Control 1 scheduled for 30 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl7}    ${30}
    ...    AND    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_disableControl}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_disableControl8}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections

    Wait Until Keyword Succeeds    ${10}x        1s    fetch value and check if written    ${63001}      int16_11     repeating     ${0}     ${1}
    Wait Until Keyword Succeeds    ${9}x         2s    fetch value and check if written    ${63001}      int16_11     repeating     ${0}     ${0} 
    Wait Until Keyword Succeeds    ${9}x         2s    fetch value and check if written    ${63001}      int16_11     repeating     ${0}     ${1}

Ieee2030.5-OpModConnect-DisableControlMode-ToggleState-AfterScheduledControl-NoDefaultCntrlPresent
    [Documentation]    = AT-GPC-2030.5-9 =
    [tags]    protocol_ieee20305sx         
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_disable6}
    ...    AND    Log to console    Active Control 1 scheduled for 10 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl8}    ${20}
    ...    AND    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_disableControl}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_opmodconn_DisCntrl_toggle}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    Wait Until Keyword Succeeds    20x      1s    fetch value and check if written    ${123}     Conn        fixed          ${0}     ${1}
    Wait Until Keyword Succeeds    15x      1s    fetch value and check if written    ${123}     Conn        fixed          ${0}     ${0}

Ieee2030.5-OpModConnect-DisableControlMode-NoAction-AfterScheduledControl-NoDefaultCntrlPresent
    [Documentation]    = AT-GPC-2030.5-9 =
    [tags]    protocol_ieee20305sx         
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_disable6}
    ...    AND    Log to console    Active Control 1 scheduled for 10 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl8}    ${20}
    ...    AND    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_disableControl}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_opmodconn_DisCntrl_NoAction}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    Wait Until Keyword Succeeds    20x      1s    fetch value and check if written    ${123}     Conn        fixed          ${0}     ${1}
    Sleep    15s
    Wait Until Keyword Succeeds    2x      1s    fetch value and check if written    ${123}     Conn        fixed          ${0}     ${1}

Ieee2030.5-OpModEnergize-DisableControlMode-ToggleState-AfterScheduledControl-NoDefaultCntrlPresent
    [Documentation]    = AT-GPC-2030.5-9 =
    [tags]    protocol_ieee20305sx      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_disable6}
    ...    AND    Log to console    Active Control 1 scheduled for 10 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl8}    ${20}
    ...    AND    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_disableControl}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_opmodenergise_DisCntrl_toggle}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    Wait Until Keyword Succeeds    20x      1s    fetch value and check if written    ${123}     Conn        fixed          ${0}     ${1}
    Wait Until Keyword Succeeds    16x      1s    fetch value and check if written    ${123}     Conn        fixed          ${0}     ${0}

Ieee2030.5-OpModEnergize-DisableControlMode-NoAction-AfterScheduledControl-NoDefaultCntrlPresent
    [Documentation]    = AT-GPC-2030.5-9 =
    [tags]    protocol_ieee20305sx         
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_disable6}
    ...    AND    Log to console    Active Control 1 scheduled for 10 seconds.
    ...    AND    Schedule controls in server db file    ${db_srv_disableControl8}    ${20}
    ...    AND    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_disableControl}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_config_opmodenergise_DisCntrl_NoAction}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper     ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords        fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    ...    AND    Close all connections
    Wait Until Keyword Succeeds    20x      1s    fetch value and check if written    ${123}     Conn        fixed          ${0}     ${1}
    Sleep    11s
    Wait Until Keyword Succeeds    2x      1s    fetch value and check if written    ${123}     Conn        fixed          ${0}     ${1}

Ieee2030.5-Disablecontrol
    [Documentation]    = AT-GPC-2030.5-1 =
    [tags]         protocol_ieee20305sx    not_ready    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Subcribe to mqtt topic    topic=subs/subs    lmt=24
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srvcontrol_opModFreqWatt}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${config_shdcontrol_opModFreqWatt}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz 
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    ${ctrl_duration}=       Set Variable            ${20}

    Schedule controls in server db file for start time in epoc and duration    ${db_shdcontrol_opModFreqWatt}    ${currtime}    ${10}      ${ctrl_duration}
    Set local Variable    ${controlStartTime_1}    ${controlstarttime}
    ${controlEndTime_1}=   Evaluate   ${controlStartTime_1}+${ctrl_duration}

    Apply configuration
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlStartTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Wait Until Keyword Succeeds   35x   1s  wait until time reaches    ${controlEndTime_1}
    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Set Suite Variable     ${RMsg}   ${recvdMsg}

Ieee2030.5-Disablecontrol_opModFreqWatt
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModFreqWatt    1    1
    check the value disable in Json    opModFreqWatt
Ieee2030.5-Disablecontrol_opModHFRTMustTrip
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModHFRTMustTrip    1    1
    check the value disable in Json    opModHFRTMustTrip

Ieee2030.5-Disablecontrol_opModHFRTMayTrip
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModHFRTMayTrip    1    1
    check the value disable in Json    opModHFRTMayTrip
Ieee2030.5-Disablecontrol_opModHVRTMomentaryCessation
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModHVRTMomentaryCessation    1    1
    check the value disable in Json    opModHVRTMomentaryCessation
Ieee2030.5-Disablecontrol_opModHVRTMustTrip
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModHVRTMustTrip    1    1
    check the value disable in Json    opModHVRTMustTrip
Ieee2030.5-Disablecontrol_opModHVRTMustTrip
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModHVRTMustTrip    1    1
    check the value disable in Json    opModHVRTMustTrip
Ieee2030.5-Disablecontrol_opModHVRTMayTrip
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModHVRTMayTrip    1    1
    check the value disable in Json    opModHVRTMayTrip
Ieee2030.5-Disablecontrol_opModLFRTMustTrip
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModLFRTMustTrip    1    1
    check the value disable in Json    opModLFRTMustTrip
Ieee2030.5-Disablecontrol_opModLFRTMayTrip
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModLFRTMayTrip    1    1
    check the value disable in Json    opModLFRTMayTrip
Ieee2030.5-Disablecontrol_opModLVRTMomentaryCessation
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModLVRTMomentaryCessation    1    1
    check the value disable in Json    opModLVRTMomentaryCessation
Ieee2030.5-Disablecontrol_opModLVRTMustTrip
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModLVRTMustTrip    1    1
    check the value disable in Json    opModLVRTMustTrip
Ieee2030.5-Disablecontrol_opModLVRTMayTrip
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModLVRTMayTrip    1    1
    check the value disable in Json    opModLVRTMayTrip
Ieee2030.5-Disablecontrol_opModVoltVar
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModVoltVar    1    1
    check the value disable in Json    opModVoltVar
Ieee2030.5-Disablecontrol_opModVoltWatt
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModVoltWatt    1    1
    check the value disable in Json    opModVoltWatt
Ieee2030.5-Disablecontrol_opModWattPF
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModWattPF    1    1
    check the value disable in Json    opModWattPF
Ieee2030.5-Disablecontrol_opModWattVar
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModWattVar    1    1
    check the value disable in Json    opModWattVar
Ieee2030.5-Disablecontrol_rampTms
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   rampTms    1111    1
    check the value disable in Json    rampTms
Ieee2030.5-Disablecontrol_opModGenLimW
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModGenLimW    8888    1
    check the value disable in Json    opModGenLimW
Ieee2030.5-Disablecontrol_opModLoadLimW
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModLoadLimW    9999    1
    check the value disable in Json    opModLoadLimW
Ieee2030.5-Disablecontrol_opModImpLimW
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModImpLimW    6666    1
    check the value disable in Json    opModImpLimW
Ieee2030.5-Disablecontrol_opModExpLimW
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModExpLimW    5555    1
    check the value disable in Json    opModExpLimW
Ieee2030.5-Disablecontrol_opModTargetW
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModTargetW    2222    1
    check the value disable in Json    opModTargetW
Ieee2030.5-Disablecontrol_opModTargetVar
    [tags]         protocol_ieee20305sx    not_ready 
    check the value enable in Json   opModTargetVar    3333    1
    check the value disable in Json    opModTargetVar

Ieee2030.5-ActiveCtrlStartFailed-DefaultCtrlPresent
    [Documentation]    to check if default control is triggered when an active control get failed
    [tags]         protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${2030_5_config_fixedW}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz 
    ...    AND    Apply configuration
    ...    AND    Stop gpc
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_defaultcontrol_opModfixedW}
    ...    AND    Subcribe to mqtt topic    topic=subs/subs    lmt=24

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Schedule controls in server db file for start time in epoc and duration    ${opModfixedW_ScheduledControls}    ${currtime}    ${10}     ${3600}
    Start gpc
    Start_Traff_Monitor    ${1}    ${2}

    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=ack/ack    payload={"s":0}  retain=False
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=ack/ack    payload={"s":1}  retain=False
    Wait Until Keyword Succeeds    5x    1s    Should Contain Client Schedule Response    252
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${3}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=ack/ack    payload={"s":0}  retain=False
    Log    ${recvdMsg}
    Set Suite Variable     ${RMsg}   ${recvdMsg}
    check the value enable in Json array    v=9500    e=1    index=0
    check the value enable in Json array    v=2323    e=1    index=1
    check the value enable in Json array    v=9500    e=1    index=2

Ieee2030.5-ActiveCtrlStartFailed-DefaultCtrlAbsent
    [Documentation]    to check if disable control is triggered when an active control get failed
    [tags]         protocol_ieee20305sx  
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${2030_5_config_fixedW}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    ...    AND    Stop gpc
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_no_defaultcontrol_opModfixedW}
    ...    AND    Subcribe to mqtt topic    topic=subs/subs    lmt=24

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.Unsubscribe    topic=subs/subs
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    stop 2030.5 server
    ...    AND    post teardown actions

    ${currtime}=    get current time from server
    ${currtime}=    Evaluate    int(${currtime})
    Schedule controls in server db file for start time in epoc and duration    ${opModfixedW_ScheduledControls}    ${currtime}    ${5}     ${3600}
    Start gpc
    Start_Traff_Monitor    ${1}    ${2}

    Wait Until Keyword Succeeds    5x    1s    Length should be      ${recvdMsg}    ${1}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=ack/ack    payload={"s":1}  retain=False
    Wait Until Keyword Succeeds    5x    1s    Should Contain Client Schedule Response    252
    Wait Until Keyword Succeeds    10x    1s    Length should be      ${recvdMsg}    ${2}
    MQTTLibrary.Publish Single   hostname=${EXT_DEV_IP}     topic=ack/ack    payload={"s":0}  retain=False
    Log    ${recvdMsg}
    Set Suite Variable     ${RMsg}   ${recvdMsg}
    check the value enable in Json array    v=2323    e=1    index=0
    check the value disable in Json array    e=0    index=1