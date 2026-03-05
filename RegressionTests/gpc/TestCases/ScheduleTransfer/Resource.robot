*** Settings ***

Library                 Collections
Library                 DateTime
Library                 String
Library                 ../../../Libs/Custom_Requests.py
Library 	            JSONLibrary
Library             XML    use_lxml=True

***Variables***
${2030_restport}                                            ${8081}          
${config_blank}                                             ${scheduleTransferFilesDir}/config_blank.xml
***Keywords***

Process JSON Data
    [Arguments]    ${json_dict}
    ${control_body}=    Get From Dictionary    ${json_dict}    ControlBody
    ${formatted_list}=    Create List
    FOR    ${item}    IN    @{control_body}
        ${identifier}=    Get From Dictionary    ${item}    ControlPointIdentifier
        ${value}=    Get From Dictionary    ${item}    ControlValue
        ${formatted_string}=    Set Variable    ${identifier}: ${value}
        Append To List    ${formatted_list}    ${formatted_string}
    END
    log  ${formatted_list}
    [Return]    ${formatted_list}

get command response from 2030 server   
    ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}    /rsps/schedule/rsp  
    log  ${resp.content}   
    ${resp_root} = 	Parse XML 	${resp.content}
    log     ${resp_root}
    Should Be Equal 	${resp_root.tag} 	DERControlResponse
    ${elem} = 	Get Elements 	${resp_root} 	.//Response
    FOR    ${element}    IN    @{elem}
        ${status} = 	Get Element Text 	${element}   status
    END
    [Return]    ${status}

get status and time from parsed xml
    ${status}=    Get Element Text    ${element}    status 
    # ${status}=    Convert To Integer     ${status}
    ${created_datetime}=    Get Element Text    ${element}    createdDateTime
    &{dict1}=    Create Dictionary    ${status}    ${created_datetime}
    Append to list    ${final_pointlist}    ${dict1}

get response and response time from mrid
    [Arguments]   ${mrid} 
    # ${mrid}=    convert to Number    ${mrid}
    ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}     /rsps/schedule/rsp
    ${resp_root} = 	Parse XML 	${resp.content}
    Should Be Equal 	${resp_root.tag} 	DERControlResponse
    ${elem} = 	Get Elements 	${resp_root} 	.//Response
    @{final_pointlist}=    Create List
    set suite variable    ${final_pointlist}     
    FOR    ${element}    IN    @{elem}
        ${subject}=    Get Element Text    ${element}    subject
        set suite variable    ${element}
        log    ${mrid}
        Run Keyword if  "${mrid}" == "${subject}"    get status and time from parsed xml
        # ...   AND   get status and time from parsed xml
    END
    log     ${final_pointlist}
    [return]     ${final_pointlist}

Verify the start time populated in modbus
    [Arguments]    ${json}      ${control_received_time}
    ${start_date}=    Get From Dictionary    ${json}    StartDate
    ${start_time}=    Get From Dictionary    ${json}    StartTime
    # ${control_body}=    Get From Dictionary    ${json}    ControlBody
    # ${first_time_offset}=    Set Variable    ${control_body[0]['TimeOffset']}
    ${calacualted_control_received_time}=    Evaluate    ${start_date}*24*60*60 + ${start_time}
    Should Be Equal     ${calacualted_control_received_time}    ${control_received_time}

Verify the No Of Points populated in modbus
    [Arguments]    ${json}      ${calc_no_of_points}
    ${NumberOfPoints_modbus}=    Get From Dictionary    ${json}    NumberOfPoints
    Should Be Equal     ${NumberOfPoints_modbus}    ${calc_no_of_points}

Verify the stop time populated in modbus
    [Arguments]    ${json}      ${final_control_end_time}
    ${stop_date}=    Get From Dictionary    ${json}    StopDate
    ${stop_time}=    Get From Dictionary    ${json}    StopTime
    # ${control_body}=    Get From Dictionary    ${json}    ControlBody
    # ${last_time_offset}=    Set Variable    ${control_body[-1]['TimeOffset']}
    ${calculated_stop_time_from_modbus}=    Evaluate    ${stop_date}*24*60*60 + ${stop_time}
    Should Be Equal     ${calculated_stop_time_from_modbus}    ${final_control_end_time}

verify the time offset of specific control poulated in modbus
    [Arguments]    ${json}     ${Ctrl_body_index}        ${ref_time}     ${CtrlStartTime}         ${Ctrlduration}
    ${control_body}=    Get From Dictionary    ${json}    ControlBody
    ${calc_offset_1}=     Evaluate    ${CtrlStartTime}-${ref_time}
    ${calc_offset_2}=     Evaluate    ${CtrlStartTime}+${Ctrlduration}-${ref_time}
    ${expected_time_offset_li}=     Create List    ${calc_offset_1}     ${calc_offset_1}    ${calc_offset_2}

    ${timeoffset_list_from_ctrlBody}=     Create List    ${control_body[${Ctrl_body_index}]['TimeOffset']}      ${control_body[${Ctrl_body_index}+1]['TimeOffset']}       ${control_body[${Ctrl_body_index}+2]['TimeOffset']}

    Should be Equal         ${expected_time_offset_li}          ${timeoffset_list_from_ctrlBody}



verify the time offset of specific control poulated in modbus nonOverlapping
    [Arguments]    ${json}     ${Ctrl_body_index}        ${ref_time}     ${CtrlStartTime}         ${Ctrlduration}
    ${control_body}=    Get From Dictionary    ${json}    ControlBody
    ${calc_offset_1}=     Evaluate    ${CtrlStartTime}-${ref_time}
    ${calc_offset_2}=     Evaluate    ${CtrlStartTime}+${Ctrlduration}-${ref_time}
    ${expected_time_offset_li}=     Create List    ${calc_offset_1}    ${calc_offset_2}

    ${timeoffset_list_from_ctrlBody}=     Create List    ${control_body[${Ctrl_body_index}]['TimeOffset']}      ${control_body[${Ctrl_body_index}+1]['TimeOffset']}      

    Should be Equal         ${expected_time_offset_li}          ${timeoffset_list_from_ctrlBody}



    

Read modbus register value and check if equals
    [Arguments]   ${reg}   ${noofpoints}  ${value}
    ${response_hex} =   get value from Modbus-scheduleTransfer simulator address   ${reg}   ${noofpoints}
    ${response}=    Convert To Integer    ${response_hex}    base=16
    Should Be Equal   ${response}   ${value}

Verify default control write on default and active set registers
    [Arguments]    ${expected_ctrl_val}    ${ctrl_pointID_1}    ${ctrl_pointID_2}   
    Check for value in defaultPowerSet Registers       ${ctrl_pointID_1}: ${expected_ctrl_val}     
    Check for value in ActivePowerSet Registers      ${ctrl_pointID_1}: ${expected_ctrl_val}      ${ctrl_pointID_2}: 1


Verify default control write on default and active set registers for merged
    [Arguments]    ${expected_ctrl_val_1}    ${expected_ctrl_val_2}      ${ctrl_pointID_1}    ${ctrl_pointID_2}   ${ctrl_pointID_3} 
    Check for value in defaultPowerSet Registers       ${ctrl_pointID_1}: ${expected_ctrl_val_1}     ${ctrl_pointID_2}: ${expected_ctrl_val_2}
    Check for value in ActivePowerSet Registers      ${ctrl_pointID_1}: ${expected_ctrl_val_1}     ${ctrl_pointID_2}: ${expected_ctrl_val_2}      ${ctrl_pointID_3}: 1

Check for value in Modbus Registers for schedule Transfer      
    #if only one argument is provided with the empty list as expectation then it will verify no of points written is 0
    [Arguments]    @{args}    
    log  ${args}
    ${samplejson}=    Set Variable    ${args[0]}
    @{expected_value_list}=    Get Slice From List    ${args}    1    None
    ${noOfPoints}=    Get Length    ${expected_value_list}
    log   ${samplejson}
    log   ${expected_value_list}
    ${samplejson}=    Convert string to json    ${samplejson}
    Verify the No Of Points populated in modbus    ${samplejson}    ${noOfPoints}
    ${value_list_from_modbus}=    Process JSON Data    ${samplejson}
    Should Be Equal    ${value_list_from_modbus}    ${expected_value_list}

Check for value in SchedulePowerSet Registers
    [Arguments]    @{args}
    ${expected_value_list}=    Create List    @{args}
    ${samplejson_active}=    get model json from Modbus-scheduleTransfer simulator    0
    ${noOfPoints}=      Get Length       ${expected_value_list}
    Verify the No Of Points populated in modbus        ${samplejson_active}      ${noOfPoints}
    ${value_list_from_modbus}=      Process JSON Data     ${samplejson_active}
    Should Be Equal         ${value_list_from_modbus}       ${expected_value_list}  

Check for value in defaultPowerSet Registers
    [Arguments]    @{args}
    ${expected_value_list}=    Create List    @{args}
    ${noOfPoints}=    Get Length    ${expected_value_list}
    ${samplejson_active}=    get model json from Modbus-scheduleTransfer simulator    1
    Verify the No Of Points populated in modbus    ${samplejson_active}    ${noOfPoints}
    ${value_list_from_modbus}=    Process JSON Data    ${samplejson_active}
    Should Be Equal    ${value_list_from_modbus}    ${expected_value_list}

Check for value in ActivePowerSet Registers
    [Arguments]    @{args}
    ${expected_value_list}=    Create List    @{args}
    ${samplejson_active}=    get model json from Modbus-scheduleTransfer simulator    2
    ${noOfPoints}=      Get Length       ${expected_value_list}
    Verify the No Of Points populated in modbus        ${samplejson_active}      ${noOfPoints}
    ${value_list_from_modbus}=      Process JSON Data     ${samplejson_active}
    Should Be Equal         ${value_list_from_modbus}       ${expected_value_list}  


Check for value in SchedulePowerLimit Registers
    [Arguments]    @{args}
    ${expected_value_list}=    Create List    @{args}
    ${samplejson_active}=    get model json from Modbus-scheduleTransfer simulator    3
    ${noOfPoints}=      Get Length       ${expected_value_list}
    Verify the No Of Points populated in modbus        ${samplejson_active}      ${noOfPoints}
    ${value_list_from_modbus}=      Process JSON Data     ${samplejson_active}
    Should Be Equal         ${value_list_from_modbus}       ${expected_value_list}  

Check for value in defaultPowerLimit Registers
    [Arguments]    @{args}
    ${expected_value_list}=    Create List    @{args}
    ${noOfPoints}=    Get Length    ${expected_value_list}
    ${samplejson_active}=    get model json from Modbus-scheduleTransfer simulator    4
    Verify the No Of Points populated in modbus    ${samplejson_active}    ${noOfPoints}
    ${value_list_from_modbus}=    Process JSON Data    ${samplejson_active}
    Should Be Equal    ${value_list_from_modbus}    ${expected_value_list}

Check for value in ActivePowerLimit Registers
    [Arguments]    @{args}
    ${expected_value_list}=    Create List    @{args}
    ${samplejson_active}=    get model json from Modbus-scheduleTransfer simulator    5
    ${noOfPoints}=      Get Length       ${expected_value_list}
    Verify the No Of Points populated in modbus        ${samplejson_active}      ${noOfPoints}
    ${value_list_from_modbus}=      Process JSON Data     ${samplejson_active}
    Should Be Equal         ${value_list_from_modbus}       ${expected_value_list} 

Check for the schedule control status
    [Arguments]    ${list_of_ctrlstatusdict}    ${key}
    ${key_found}=    Set Variable    False
    FOR    ${dict}    IN    @{list_of_ctrlstatusdict}
        Log   ${key}
        ${keys}=     Get Dictionary Keys    ${dict}
        ${key_found}=    Set Variable If    '${key}' in ${keys}       ${True}    ${False} 
        Log   ${key_found}
        Log   ${key}
        Exit For Loop If    ${key_found} == True
    END
    Run Keyword If    not ${key_found}    Fail    Key '${key}' not found in any of the control response.

check for the response status count 
    [Arguments]    ${list_of_ctrlstatusdict}    ${key}      ${count}
    ${key_count}=    Set Variable    0
    set test variable  ${key_count}
    FOR    ${dict}    IN    @{list_of_ctrlstatusdict}
        ${keys}=    Get Dictionary Keys    ${dict}
        ${key_count}=     Set Variable If     '${key}' in ${keys}     ${key_count} + 1      ${key_count}
    END
    Log   Number of occurrences of '${key}' is ${key_count}
    Run Keyword If    ${key_count} != ${count}    Fail    Expected count of '${key}' is ${count}, but found ${key_count}.

Config download and apply
    [Arguments]    ${configfilelocation}
    Set Broker IP And Download Configuration    ${configfilelocation} 
    Apply Configuration

Poll Count Changed
    [Arguments]     ${initial_poll_count}        ${resource}
    ${current_poll_count}=    Get Pollcount Of Resource    ${resource}
    Run Keyword If    ${initial_poll_count} == ${current_poll_count}    FAIL
    ...    ELSE    Sleep    1s
    Log    PollCOuntChanged   #review _change temporaray
    Set Test Variable      ${current_poll_count_after_retry}      ${current_poll_count}

wait until time reaches
    [Arguments]     ${startTime}
    ${currtime}=    get current time from server
    Run Keyword If   ${currtime} < ${startTime}    FAIL
    ...    ELSE    Sleep    1s  #REVIEW_ change temp

Read modbus register value and convert to int
    [Arguments]   ${reg}   ${noofpoints}  
    ${response_hex} =   get value from Modbus-scheduleTransfer simulator address   ${reg}   ${noofpoints}
    ${response}=    Convert To Integer    ${response_hex}    base=16
    [return]    ${response}

Read modbus register value and convert to int of base 32
    [Arguments]   ${reg}   ${noofpoints}  
    ${response_hex} =   get value from Modbus-scheduleTransfer simulator address   ${reg}   ${noofpoints}
    ${response}=    Convert To Integer    ${response_hex}    base=32
    [return]    ${response}

get response and response time from mrid and modesenabled
    [Arguments]   ${mrid}    ${mresponse}
    # ${mrid}=    convert to Number    ${mrid}
    ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}     /rsps/schedule/rsp
    ${resp_root} = 	Parse XML 	${resp.content}
    Should Be Equal 	${resp_root.tag} 	DERControlResponse
    ${elem} = 	Get Elements 	${resp_root} 	.//Response
    @{final_pointlist}=    Create List
    set suite variable    ${final_pointlist}     
    FOR    ${element}    IN    @{elem}
        ${subject}=    Get Element Text    ${element}    subject
        ${modesResponded2}=  Get Element Text    ${element}    modesResponded2
        ${modesResponded2}=  Convert To Integer    ${modesResponded2}
        set suite variable    ${element}
        log    ${mresponse}
        log    ${mrid}
        Run Keyword if  "${mrid}" == "${subject}" and "${mresponse}" == "${modesResponded2}"    get status and time from parsed xml
    END
    log     ${final_pointlist}
    [return]     ${final_pointlist}

Set 2030.5 ip and comport in configuration file
    [Arguments]    ${configfilelocation}         ${Interfacename}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri       ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}     Type     Uri
    Should be equal    ${changed}    ${TRUE} 
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    VALUE     ${Interfacename}    parent=COM
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}