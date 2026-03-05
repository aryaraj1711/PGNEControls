*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Library                 ../../../Libs/Utils/iputils.py
Library                 Collections
Library                 DateTime
Library                 String
Library                 ../../../Libs/Custom_Requests.py

Resource                ../MQTT/Resource.robot
Library                 MQTTLibrary
Library                 String
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name

Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

Test Teardown    Run Keywords     fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator



Test Template    controls test Template
Default Tags    protocol_ieee20305sx


***Variables***
${ctrl_duration}                ${7}
${2030_restport}                ${8081}   
${sunspecConfig_controls}       ${2030.5FilesDir}/dev_map_controls.xml
${sunspecConfig_db_blank}       ${2030.5FilesDir}/dev_map_700Series.xml

######### Edge Config File ###################
${Config_DefaultResponded}      ${2030.5FilesDir}/2030_5_defaultresponded.xml
${Config_modesResponded}        ${2030.5FilesDir}/2030_5_modesResponded.xml
${Config_modesResponded2}       ${2030.5FilesDir}/2030_5_modesResponded2.xml

########### Server Configuration files ############

#ModesResponded
${db_defaultcontrol_opModConnect}                   ${serverdbDir}/2030_5_srv_opModConnect_responseRequired.xml
${db_defaultcontrol_opModEnergize}                  ${serverdbDir}/2030_5_srv_opModEnergize_responseRequired.xml
${db_defaultcontrol_opModfixedPFAbsorbW}            ${serverdbDir}/2030_5_srv_opModfixedPFAbsorbW_responseRequired.xml
${db_defaultcontrol_opModFixedPFInjectW}            ${serverdbDir}/2030_5_srv_opModFixedPFInjectW_responseRequired.xml
${db_defaultcontrol_opModfixedW}                    ${serverdbDir}/2030_5_srv_opModfixedW_responseRequired.xml
${db_defaultcontrol_opModFixedVar}                  ${serverdbDir}/2030_5_srv_opModFixedVar_WMax_responseRequired.xml
${db_defaultcontrol_opModFreqDroop}                 ${serverdbDir}/2030_5_srv_opModFreqDroop_responseRequired.xml
${db_defaultcontrol_opModFreqWatt}                  ${serverdbDir}/2030_5_srv_opModFreqWatt_responseRequired.xml
${db_defaultcontrol_OpModHFRTMayTrip}               ${serverdbDir}/2030_5_srv_opModHFRTMayTrip_responseRequired.xml
${db_defaultcontrol_OpModHFRTMustTrip}              ${serverdbDir}/2030_5_srv_opModHFRTMustTrip_responseRequired.xml
${db_defaultcontrol_opModHVRTMayTrip}               ${serverdbDir}/2030_5_srv_opModHVRTMayTrip_responseRequired.xml
${db_defaultcontrol_opModHVRTMomentaryCessation}    ${serverdbDir}/2030_5_srv_opModHVRTMomentaryCessation_responseRequired.xml
${db_defaultcontrol_opModHVRTMustTrip}              ${serverdbDir}/2030_5_srv_opModHVRTMustTrip_responseRequired.xml
${db_defaultcontrol_opModLFRTMayTrip}               ${serverdbDir}/2030_5_srv_opModLFRTMayTrip_responseRequired.xml
${db_defaultcontrol_opModLFRTMustTrip}              ${serverdbDir}/2030_5_srv_opModLFRTMustTrip_responseRequired.xml
${db_defaultcontrol_opModLVRTMustTrip}              ${serverdbDir}/2030_5_srv_opModLVRTMustTrip_responseRequired.xml
${db_defaultcontrol_opModLVRTMomentaryCessation}    ${serverdbDir}/2030_5_srv_opModLVRTMomentaryCessation_responseRequired.xml
${db_defaultcontrol_opModLVRTMayTrip}               ${serverdbDir}/2030_5_srv_opModLVRTMayTrip_responseRequired.xml
${db_defaultcontrol_opModMaxLimW}                   ${serverdbDir}/2030_5_srv_opModMaxLimW_responseRequired.xml
${db_defaultcontrol_opModTargetVar}                 ${serverdbDir}/2030_5_srv_opModTargetVar_responseRequired.xml
${db_defaultcontrol_opModTargetW}                   ${serverdbDir}/2030_5_srv_opModTargetW_responseRequired.xml
${db_defaultcontrol_opModVoltVar}                   ${serverdbDir}/2030_5_srv_opModVoltVar_responseRequired.xml
${db_defaultcontrol_opModVoltWatt}                  ${serverdbDir}/2030_5_srv_opModVoltWatt_responseRequired.xml
${db_defaultcontrol_opModWattPF}                    ${serverdbDir}/2030_5_srv_opModWattPF_responseRequired.xml
${db_defaultcontrol_opModWattVar}                   ${serverdbDir}/2030_5_srv_opModWattVar_responseRequired.xml
${db_defaultcontrol_opModfixedW_opModMaxLimW}       ${serverdbDir}/2030_5_srv_opModfixedW_opModmaxLimW-responseRequired.xml

#ModesResponded2
${db_defaultcontrol_opModMaxLimWAbsorb}                                ${serverdbDir}/2030_5_srv_opModMaxLimAbsorbW_responseRequired.xml
${db_defaultcontrol_opModMaxLimWInject}                                ${serverdbDir}/2030_5_srv_opModMaxLimInjectW_responseRequired.xml
${db_defaultcontrol_opModMaxLimPctWAbsorb}                             ${serverdbDir}/2030_5_srv_opModMaxLimPctWAbsorb__responseRequired.xml
${db_defaultcontrol_opModMaxLimWAbsorb_opModMaxLimWInject}             ${serverdbDir}/2030_5_srv_opModMaxLimInjectW_opModMaxLimAbsorbW_responseRequired.xml

#DefaultResponded
${db_defaultcontrol_SetEsDelay}                ${serverdbDir}/2030_5_srv_SetEsDelay_responseRequired.xml
${db_defaultcontrol_SetESHighFreq}             ${serverdbDir}/2030_5_srv_SetESHighFreq_responseRequired.xml
${db_defaultcontrol_setESHighVolt}             ${serverdbDir}/2030_5_srv_setESHighVolt_responseRequired.xml
${db_defaultcontrol_setESLowFreq}              ${serverdbDir}/2030_5_srv_setESLowFreq_responseRequired.xml
${db_defaultcontrol_setESLowVolt }             ${serverdbDir}/2030_5_srv_setESLowVolt_responseRequired.xml
${db_defaultcontrol_setESRampTms}              ${serverdbDir}/2030_5_srv_setESRampTms_responseRequired.xml
${db_defaultcontrol_setESRandomDelay}          ${serverdbDir}/2030_5_srv_setESRandomDelay_responseRequired.xml
${db_defaultcontrol_setGradW}                  ${serverdbDir}/2030_5_srv_setGradW_responseRequired.xml
${db_defaultcontrol_setSoftGradW}              ${serverdbDir}/2030_5_srv_setSoftGradW_responseRequired.xml
${db_defaultcontrol_SetEsDelay_setGradW}       ${serverdbDir}/2030_5_srv_setGradW_setesDelay_responseRequired.xml



#ModesResponded - scheduled control
${db_server_config}                                   ${serverdbDir}/2030_5_srv_serverConfig.xml
${db_scheduledcontrol_opModConnect}                   ${serverdbDir}/2030_5_srv_ScheduledControl_opModConnect_responseRequired.xml
${db_scheduledcontrol_opModEnergize}                  ${serverdbDir}/2030_5_srv_ScheduledControl_opModEnergize_responseRequired.xml
${db_scheduledcontrol_opModfixedPFAbsorbW}            ${serverdbDir}/2030_5_srv_ScheduledControl_opModfixedPFAbsorbW_responseRequired.xml
${db_scheduledcontrol_opModFixedPFInjectW}            ${serverdbDir}/2030_5_srv_ScheduledControl_opModFixedPFInjectW_responseRequired.xml
${db_scheduledcontrol_opModfixedW}                    ${serverdbDir}/2030_5_srv_ScheduledControl_opModfixedW_responseRequired.xml
${db_scheduledcontrol_opModFixedVar}                  ${serverdbDir}/2030_5_srv_ScheduledControl_opModFixedVar_WMax_responseRequired.xml
${db_scheduledcontrol_opModFreqDroop}                 ${serverdbDir}/2030_5_srv_ScheduledControl_opModFreqDroop_responseRequired.xml

${db_scheduledcontrol_opModFreqWatt}                  ${serverdbDir}/2030_5_srv_ScheduledControl_opModFreqWatt_responseRequired.xml
${db_scheduledcontrol_OpModHFRTMayTrip}               ${serverdbDir}/2030_5_srv_ScheduledControl_opModHFRTMayTrip_responseRequired.xml
${db_scheduledcontrol_OpModHFRTMustTrip}              ${serverdbDir}/2030_5_srv_ScheduledControl_opModHFRTMustTrip_responseRequired.xml
${db_scheduledcontrol_opModHVRTMayTrip}               ${serverdbDir}/2030_5_srv_ScheduledControl_opModHVRTMayTrip_responseRequired.xml
${db_scheduledcontrol_opModHVRTMomentaryCessation}    ${serverdbDir}/2030_5_srv_ScheduledControl_opModHVRTMomentaryCessation_responseRequired.xml
${db_scheduledcontrol_opModHVRTMustTrip}              ${serverdbDir}/2030_5_srv_ScheduledControl_opModHVRTMustTrip_responseRequired.xml
${db_scheduledcontrol_opModLFRTMayTrip}               ${serverdbDir}/2030_5_srv_ScheduledControl_opModLFRTMayTrip_responseRequired.xml
${db_scheduledcontrol_opModLFRTMustTrip}              ${serverdbDir}/2030_5_srv_ScheduledControl_opModLFRTMustTrip_responseRequired.xml
${db_scheduledcontrol_opModLVRTMustTrip}              ${serverdbDir}/2030_5_srv_ScheduledControl_opModLVRTMustTrip_responseRequired.xml
${db_scheduledcontrol_opModLVRTMomentaryCessation}    ${serverdbDir}/2030_5_srv_ScheduledControl_opModLVRTMomentaryCessation_responseRequired.xml
${db_scheduledcontrol_opModLVRTMayTrip}               ${serverdbDir}/2030_5_srv_ScheduledControl_opModLVRTMayTrip_responseRequired.xml

${db_scheduledcontrol_opModMaxLimW}                   ${serverdbDir}/2030_5_srv_ScheduledControl_opModMaxLimW_responseRequired.xml
${db_scheduledcontrol_opModTargetVar}                 ${serverdbDir}/2030_5_srv_ScheduledControl_opModTargetVar_responseRequired.xml
${db_scheduledcontrol_opModTargetW}                   ${serverdbDir}/2030_5_srv_ScheduledControl_opModTargetW_responseRequired.xml

${db_scheduledcontrol_opModVoltVar}                   ${serverdbDir}/2030_5_srv_ScheduledControl_opModVoltVar_responseRequired.xml
${db_scheduledcontrol_opModVoltWatt}                  ${serverdbDir}/2030_5_srv_ScheduledControl_opModVoltWatt_responseRequired.xml
${db_scheduledcontrol_opModWattPF}                    ${serverdbDir}/2030_5_srv_ScheduledControl_opModWattPF_responseRequired.xml
${db_scheduledcontrol_opModWattVar}                   ${serverdbDir}/2030_5_srv_ScheduledControl_opModWattVar_responseRequired.xml
${db_scheduledcontrol_opModfixedW_opModMaxLimW}       ${serverdbDir}/2030_5_srv_ScheduledControl_opModfixedW_opModmaxLimW-responseRequired.xml

#ModesResponded2 -scheduled control
${db_scheduledcontrol_opModMaxLimWAbsorb}                                ${serverdbDir}/2030_5_srv_ScheduledControl_opModMaxLimAbsorbW_responseRequired.xml
${db_scheduledcontrol_opModMaxLimWInject}                                ${serverdbDir}/2030_5_srv_ScheduledControl_opModMaxLimInjectW_responseRequired.xml
${db_scheduledcontrol_opModMaxLimPctWAbsorb}                             ${serverdbDir}/2030_5_srv_ScheduledControl_opModMaxLimPctWAbsorb__responseRequired.xml
${db_scheduledcontrol_opModMaxLimWAbsorb_opModMaxLimWInject}             ${serverdbDir}/2030_5_srv_ScheduledControl_opModMaxLimInjectW_opModMaxLimAbsorbW_responseRequired.xml


### ResponseRequired Parameter under an Event Resource in 2030.5 Related Testcases ###
#### Configuration xml ####
${config_ResponseRequiredRelatedTestcases}                                      ${2030.5FilesDir}/2030_5_DirectClient_responseRequiredTagRelated.xml

#### Server Configuration Xml ####
${db_directClient_defaultcontrol_opModfixedW_noResponseRequired}                ${serverdbDir}/2030_5_srv_directClient_defaultCtrl_opModfixedW_noResponseRequired.xml
${db_directClient_defaultcontrol_opModfixedW_ResponseRequiredPresent}           ${serverdbDir}/2030_5_srv_directClient_defaultCtrl_opModfixedW_responseRequiredPresent.xml

${db_scheduleControl_opModfixedW_noResponseRequired}                            ${serverdbDir}/2030_5_srv_ScheduledControl_opModfixedW_noResponseRequired.xml
${db_scheduleControl_opModfixedW_responseRequiredPresent}                       ${serverdbDir}/2030_5_srv_ScheduledControl_opModfixedW_ResponseRequiredPresent.xml

#### Keyword Defined Outputs ####

${controlResponseChk_MatchNotFound}                         ${0}
${controlResponseChk_DerCtrlEmpty}                          ${1}
${controlResponseChk_DefaultCtrlEmpty}                      ${2}
${controlResponseChk_ReturningResponseList}                 ${3}
${controlResponseChk_InvalidArgument}                       ${4}
${controlResponseChk_MatchFoundForScheduleCtrl}             ${5}
${controlResponseChk_MatchFoundForDefaultCtrl}              ${6}

*** Keywords ***
wait until time reaches
    [Arguments]     ${startTime}
    ${currtime}=    get current time from server
    Run Keyword If   ${currtime} < ${startTime}    FAIL
    ...    ELSE    Sleep    1s 

get modesreponded from parsed xml
    [Arguments]  ${modesResponded}    ${modesResponded_Value}
    ${status}=    Get Element Text    ${element}    status 
    ${value}=    Get Element Text    ${element}    ${modesResponded}
    Should be Equal    ${modesResponded_Value}    ${value}

get status and modesreponded from parsed xml
    [Arguments]  ${modesResponded}    ${modesResponded_Value}   ${status_int}
    ${status_value}=    Convert To String    ${status_int}
    ${status}=    Get Element Text    ${element}    status 
    ${value}=    Get Element Text    ${element}    ${modesResponded}
    Should be Equal    ${status_value}    ${status}
    Should be Equal    ${modesResponded_Value}    ${value}


verify the value of Responded Tag 
    [Arguments]   ${modesResponded}    ${modesResponded_Value}      ${mode}
    ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}     /rsps/schedule/rsp?mode=${mode}
    ${resp_root} = 	Parse XML 	${resp.content}
    log     ${resp.content}
    # Should Be Equal 	${resp_root.tag} 	DefaultDERControlResponse 
    ${elem} = 	Get Elements 	${resp_root} 	.//Response
    Should not be empty  ${elem}
    set test variable   ${status}   ${1}   
    FOR    ${element}    IN    @{elem}
        ${subject}=    Get Element Text    ${element}    subject
        set suite variable    ${element}
        get status and modesreponded from parsed xml    ${modesResponded}    ${ModesResponded_Value}   ${status}
        ${status}=    Evaluate    ${status} + 1
    END

verify the value of Scheduled Responded 
    [Arguments]   ${modesResponded}    ${modesResponded_Value}    ${mode}=schedule
    ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}     /rsps/schedule/rsp?mode=${mode}
    ${resp_root} = 	Parse XML 	${resp.content}
    log     ${resp.content}
    Should Be Equal 	${resp_root.tag} 	DERControlResponse 
    ${elem} = 	Get Elements 	${resp_root} 	.//Response
    Should not be empty  ${elem}  
    set test variable   ${status}   ${1}
    FOR    ${element}    IN    @{elem}
        ${subject}=    Get Element Text    ${element}    subject
        set suite variable    ${element}
        get status and modesreponded from parsed xml    ${modesResponded}    ${ModesResponded_Value}    ${status}
        ${status}=    Evaluate    ${status} + 1
    END


verify the value of Responded Tag for multiple control 
    [Arguments]   ${modesResponded}    ${modesResponded_Value}   ${mode}=default
    ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}     /rsps/schedule/rsp?mode=${mode}
    ${resp_root} =  Parse XML   ${resp.content}
    log     ${resp.content}
    ${elem} =  Get Elements   ${resp_root}   .//Response
    Should not be empty  ${elem}
    ${element} =    Get From List    ${elem}    0
    ${subject} =    Get Element Text    ${element}    subject
    set suite variable    ${element}
    get modesreponded from parsed xml    ${modesResponded}    ${ModesResponded_Value}

Basic setup
    [Arguments]    ${serverConfig}    ${config_file}
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    start 2030.5 server    blank=${1}
    Configure 2030.5 server    ${serverConfig}
    Initial setup sunspec modbus    ${sunspecConfig_controls}
    Set 2030.5 ip and sunspec ip in configuration file    ${config_file}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

Basic setup for schduled control
    [Arguments]    ${serverConfig}    ${config_file}
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    start 2030.5 server    blank=${1}
    Configure 2030.5 server    ${db_server_config}    
    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ###############################################
    ${currtime}=    get current time from server
    Schedule controls in server db file for start time in epoc and duration    ${serverConfig}    ${currtime}    ${10}     ${ctrl_duration}    
    Set test Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}
    set test variable  ${cumulative_endtime}
    #################################
    Set 2030.5 ip and sunspec ip in configuration file    ${config_file}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

controls test Template
    [Arguments]    ${serverConfig}    ${config_file}     ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}    ${modesResponded}    ${modesResponded_Value}
    Basic setup    ${serverConfig}    ${config_file}
    verify command is being written to point    ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val} 
    verify the value of Responded Tag     ${modesResponded}    ${modesResponded_Value}     default

controls test Template for multiple default control
    [Arguments]    ${serverConfig}    ${config_file}     ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}    ${modesResponded}    ${modesResponded_Value}
    Basic setup    ${serverConfig}    ${config_file}
    verify command is being written to point    ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}   
    verify the value of Responded Tag for multiple control     ${modesResponded}    ${modesResponded_Value}

controls test Template for multiple Schedule control
    [Arguments]    ${serverConfig}    ${config_file}     ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}    ${modesResponded}    ${modesResponded_Value}
    Basic setup for schduled control    ${serverConfig}    ${config_file}
    verify command is being written to point    ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}  
    Wait Until Keyword Succeeds   13x   1s  wait until time reaches    ${cumulative_endtime}
    verify the value of Responded Tag for multiple control     ${modesResponded}    ${modesResponded_Value}    schedule

controls test Template for schduled control
    [Arguments]    ${serverConfig}    ${config_file}     ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}    ${modesResponded}    ${modesResponded_Value}
    Basic setup for schduled control    ${serverConfig}    ${config_file}
    verify command is being written to point    ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}   
    Wait Until Keyword Succeeds   13x   1s  wait until time reaches    ${cumulative_endtime}
    verify the value of Scheduled Responded     ${modesResponded}    ${modesResponded_Value}    schedule

### Keyword:"check whether the corresponding control response is present or not" Return Codes ###
#
#       ${0}= Match Not Found for given control input
#       ${1}= DerControlResponse is empty
#       ${2}= DefaultDERControlResponse is empty
#       ${3}= Returning response list as test variable
#       ${4}= Invalid Argument Combination
#       ${5}= Match Found for Schedule Control Response Combination
#       ${6}= Match Found for Default Control Response Combination
#################################################################################################
check whether the corresponding control response is present or not
    [Arguments]    ${rspMode}=schedule    ${chk_controlMrid}=${None}    ${chk_StatusValue}=${None}    ${chk_modesRespondedValue}=${None}
    ${respXml}=    Get From Url    ${2030.5_server_Base_URL}    /rsps/schedule/rsp?mode=${rspMode}
    Log     ${respXml.content}
    ${resp_root} = 	Parse XML 	${respXml.content}

    IF    '${rspMode}' == 'schedule' 
        Should Be Equal    ${resp_root.tag}    DERControlResponse
    ELSE IF    '${rspMode}' == 'default'
        Should Be Equal    ${resp_root.tag}    DefaultDERControlResponse
    END

    ${rspElems}=    Get Elements    ${resp_root}    .//Response
    ${responseCount}=    Get Length    ${rspElems}
    IF    '${rspMode}' == 'schedule'    
        IF    ${responseCount} == 0
            Log    No DerControlResponse(s) found in server
            ${funcRet}    Set Variable    ${1}
            Set Test Variable    ${controlReponseChk_FuncMsg}    No DerControlResponse(s) found in server
            Return From Keyword    ${funcRet}
        END
    ELSE IF    '${rspMode}' == 'default'
        IF    ${responseCount} == 0
            Log    No DefaultDerControlResponse(s) found in server
            ${funcRet}    Set Variable    ${2}
            Set Test Variable    ${controlReponseChk_FuncMsg}    No DefaultDerControlResponse(s) found in server
            Return From Keyword    ${funcRet}
        END
    END

    Set Test Variable    ${controlReponseList}    ${rspElems}

    IF    "${chk_controlMrid}" == "${None}" 
        IF    "${chk_StatusValue}" == "${None}"
            IF    "${chk_modesRespondedValue}" == "${None}"
                ${funcRet}    Set Variable    ${4}
                Set Test Variable    ${controlReponseChk_FuncMsg}    Returning Response List through test variable
                Return From Keyword    ${funcRet}
            END
        END
    END

    IF    "${chk_controlMrid}" == "${None}" 
        ${funcRet}    Set Variable    ${3}
        Set Test Variable    ${controlReponseChk_FuncMsg}    Invalid argument combination for the function
        Return From Keyword    ${funcRet}
    ELSE IF    "${chk_StatusValue}" == "${None}"
        IF    "${chk_modesRespondedValue}" == "${None}"
            ${funcRet}    Set Variable    ${3}
            Set Test Variable    ${controlReponseChk_FuncMsg}    Invalid argument combination for the function
            Return From Keyword    ${funcRet}
        END
    END

    ${combination_Status_ModesRpd}=    Evaluate    "${chk_StatusValue}" != "${None}" and "${chk_modesRespondedValue}" != "${None}"

    FOR    ${ele}    IN    @{rspElems}
        ${status}=                  Get Element Text    ${ele}    status
        ${subject}=                 Get Element Text    ${ele}    subject
        IF    '${rspMode}' == 'default'
            ${defaultsResponded}=       Get Element Text    ${ele}    defaultsResponded
        END
        ${modesResponded}=          Get Element Text    ${ele}    modesResponded
        ${modesResponded2}=         Get Element Text    ${ele}    modesResponded2

        IF    '${rspMode}' == 'schedule'
            ${check_ModesResponded_Equality}=    Evaluate    "${chk_modesRespondedValue}" == "${modesResponded}" or "${chk_modesRespondedValue}" == "${modesResponded2}"
            IF    ${combination_Status_ModesRpd} == True
                IF    "${subject}" == "${chk_controlMrid}"
                    IF    "${chk_StatusValue}" == "${status}"
                        IF    ${check_ModesResponded_Equality} == True
                            ${funcRet}    Set Variable    ${5}
                            Set Test Variable    ${controlReponseChk_FuncMsg}    Match found for the provided der control response input: mrid, status, modesResponded
                            Return From Keyword    ${funcRet}
                        END
                    END
                END
            ELSE IF    "${chk_StatusValue}" != "${None}"
                IF    "${subject}" == "${chk_controlMrid}" 
                    IF    "${chk_StatusValue}" == "${status}"
                        ${funcRet}    Set Variable    ${5}
                        Set Test Variable    ${controlReponseChk_FuncMsg}    Match found for the provided der control response input: mrid, status
                        Return From Keyword    ${funcRet}
                    END
                END
            ELSE IF    "${chk_modesRespondedValue}" != "${None}"
                IF    "${subject}" == "${chk_controlMrid}"
                    IF    ${check_ModesResponded_Equality} == True
                        ${funcRet}    Set Variable    ${5}
                        Set Test Variable    ${controlReponseChk_FuncMsg}    Match found for the provided der control response input: mrid, modesResponded
                        Return From Keyword    ${funcRet}
                    END
                END
            END
        ELSE IF    '${rspMode}' == 'default'
            IF    ${combination_Status_ModesRpd} == True
                IF    "${subject}" == "${chk_controlMrid}"
                    IF    "${chk_StatusValue}" == "${status}"
                        IF    "${chk_modesRespondedValue}" == "${defaultsResponded}"
                            ${funcRet}    Set Variable    ${6}
                            Set Test Variable    ${controlReponseChk_FuncMsg}    Match found for the provided default control response input: mrid, status, defaultsResponded
                            Return From Keyword    ${funcRet}
                        END
                    END
                END
            ELSE IF    "${chk_StatusValue}" != "${None}"
                IF    "${subject}" == "${chk_controlMrid}"
                    IF    "${chk_StatusValue}" == "${status}"
                        ${funcRet}    Set Variable    ${6}
                        Set Test Variable    ${controlReponseChk_FuncMsg}    Match found for the provided default control response input: mrid, status
                        Return From Keyword    ${funcRet}
                    END
                END
            ELSE IF    "${chk_modesRespondedValue}" != "${None}"
                IF    "${subject}" == "${chk_controlMrid}"
                    IF    "${chk_modesRespondedValue}" == "${defaultsResponded}"
                        ${funcRet}    Set Variable    ${6}
                        Set Test Variable    ${controlReponseChk_FuncMsg}    Match found for the provided default control response input: mrid, defaultsResponded
                        Return From Keyword    ${funcRet}
                    END
                END
            END
        END
    END
    ${funcRet}    Set Variable    ${0}
    Set Test Variable    ${controlReponseChk_FuncMsg}    No Match Found for the given control response inputs
    Return From Keyword    ${funcRet}

***Test Cases***
######################################################## Default Responded Cases with Default Controls

Ieee2030.5-DefaultDERControlResponse-DefaultResponded-setESDelay          ${db_defaultcontrol_SetEsDelay}          ${Config_DefaultResponded}    ${63001}    int16_4       fixed         ${0}     ${10}    defaultsResponded   00000001   
Ieee2030.5-DefaultDERControlResponse-DefaultResponded-setESHighFreq       ${db_defaultcontrol_SetESHighFreq}       ${Config_DefaultResponded}    ${63001}    uint16_4      fixed         ${0}     ${20}    defaultsResponded   00000002
Ieee2030.5-DefaultDERControlResponse-DefaultResponded-setESHighVolt       ${db_defaultcontrol_setESHighVolt}       ${Config_DefaultResponded}    ${63001}    int32_3       fixed         ${0}     ${30}    defaultsResponded   00000004
Ieee2030.5-DefaultDERControlResponse-DefaultResponded-setESLowFreq        ${db_defaultcontrol_setESLowFreq}        ${Config_DefaultResponded}    ${63001}    uint32_3      fixed         ${0}     ${40}    defaultsResponded   00000008
Ieee2030.5-DefaultDERControlResponse-DefaultResponded-setESLowVolt        ${db_defaultcontrol_setESLowVolt }       ${Config_DefaultResponded}    ${63001}    int16_11      repeating     ${0}     ${50}    defaultsResponded   00000010
Ieee2030.5-DefaultDERControlResponse-DefaultResponded-setESRampTms        ${db_defaultcontrol_setESRampTms}        ${Config_DefaultResponded}    ${63001}    uint16_11     repeating     ${0}     ${60}    defaultsResponded   00000020
Ieee2030.5-DefaultDERControlResponse-DefaultResponded-setESRandomDelay    ${db_defaultcontrol_setESRandomDelay}    ${Config_DefaultResponded}    ${63001}    int32         repeating     ${0}     ${70}    defaultsResponded   00000040
Ieee2030.5-DefaultDERControlResponse-DefaultResponded-setGradW            ${db_defaultcontrol_setGradW}            ${Config_DefaultResponded}    ${63001}    uint32        repeating     ${0}     ${80}    defaultsResponded   00000080
Ieee2030.5-DefaultDERControlResponse-DefaultResponded-setSoftGradW        ${db_defaultcontrol_setSoftGradW}        ${Config_DefaultResponded}    ${63001}    int16_11      repeating     ${1}     ${90}    defaultsResponded   00000100

################################################## Modes Responded Cases with Default Controls

Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModConnect                   ${db_defaultcontrol_opModConnect}                   ${Config_modesResponded}    ${63001}    int16_4       fixed         ${0}     ${1}     modesResponded   00000004                  
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModEnergize                  ${db_defaultcontrol_opModEnergize}                  ${Config_modesResponded}    ${63001}      uint16_4      fixed         ${0}     ${1}     modesResponded   00000008     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModFixedPFAbsorbW            ${db_defaultcontrol_opModfixedPFAbsorbW}            ${Config_modesResponded}    ${63001}    int32_3       fixed         ${0}     ${950}    modesResponded   00000010     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModFixedPFInjectW            ${db_defaultcontrol_opModFixedPFInjectW}            ${Config_modesResponded}    ${63001}    uint32_3      fixed         ${0}     ${850}    modesResponded   00000020     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModFixedW                    ${db_defaultcontrol_opModfixedW}                    ${Config_modesResponded}    ${63001}    uint16_11     repeating     ${0}     ${9500}    modesResponded   00000080     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModFixedVar                  ${db_defaultcontrol_opModFixedVar}                  ${Config_modesResponded}    ${63001}    int16_11      repeating     ${0}     ${2500}    modesResponded   00000040     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModFreqDroop                 ${db_defaultcontrol_opModFreqDroop}                 ${Config_modesResponded}    ${63001}    int32         repeating     ${0}     ${12000}    modesResponded   00000100     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModFreqWatt                  ${db_defaultcontrol_opModFreqWatt}                  ${Config_modesResponded}    ${63001}    uint32        repeating     ${0}     ${100}    modesResponded   00000200     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModHFRTMayTrip               ${db_defaultcontrol_OpModHFRTMayTrip}               ${Config_modesResponded}    ${63001}    int16_11      repeating     ${1}     ${100}    modesResponded   00000400     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModHFRTMustTrip              ${db_defaultcontrol_OpModHFRTMustTrip}              ${Config_modesResponded}    ${63001}    uint16_11     repeating     ${1}     ${100}    modesResponded   00000800     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModHVRTMayTrip               ${db_defaultcontrol_opModHVRTMayTrip}               ${Config_modesResponded}    ${63001}    int32         repeating     ${1}     ${100}    modesResponded   00001000     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModHVRTMomentaryCessation    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${Config_modesResponded}    ${63001}    uint32        repeating     ${1}     ${100}    modesResponded   00002000     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModHVRTMustTrip              ${db_defaultcontrol_opModHVRTMustTrip}              ${Config_modesResponded}    ${63001}    int16_11      repeating     ${2}     ${100}    modesResponded   00004000     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModLFRTMayTrip               ${db_defaultcontrol_opModLFRTMayTrip}               ${Config_modesResponded}    ${63001}    uint16_11     repeating     ${2}     ${100}    modesResponded   00008000     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModLFRTMustTrip              ${db_defaultcontrol_opModLFRTMustTrip}              ${Config_modesResponded}    ${63001}    int32         repeating     ${2}     ${100}    modesResponded   00010000     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModLVRTMayTrip               ${db_defaultcontrol_opModLVRTMayTrip}              ${Config_modesResponded}    ${63001}    uint32        repeating     ${2}     ${100}    modesResponded   00020000     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModLVRTMomentaryCessation    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${Config_modesResponded}    ${63001}    int16_11      repeating     ${3}     ${100}    modesResponded   00040000     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModLVRTMustTrip              ${db_defaultcontrol_opModLVRTMustTrip}               ${Config_modesResponded}    ${63001}    uint16_11     repeating     ${3}     ${100}    modesResponded   00080000     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModMaxLimW                   ${db_defaultcontrol_opModMaxLimW}                   ${Config_modesResponded}    ${63001}    int32         repeating     ${3}     ${104}    modesResponded   00100000     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModTargetVar                 ${db_defaultcontrol_opModTargetVar}                 ${Config_modesResponded}    ${63001}    uint32        repeating     ${3}     ${2050}   modesResponded   00200000     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModTargetW                   ${db_defaultcontrol_opModTargetW}                   ${Config_modesResponded2}      ${63001}    int16_4       fixed         ${0}     ${1560}    modesResponded   00400000     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModVoltVar                   ${db_defaultcontrol_opModVoltVar}                   ${Config_modesResponded2}      ${63001}    uint16_4      fixed         ${0}     ${100}     modesResponded   00800000     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModVoltWatt                  ${db_defaultcontrol_opModVoltWatt}                  ${Config_modesResponded2}      ${63001}    int32_3       fixed         ${0}     ${100}     modesResponded   01000000     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModWattPF                    ${db_defaultcontrol_opModWattPF}                    ${Config_modesResponded2}      ${63001}    uint32_3      fixed         ${0}     ${100}     modesResponded   02000000     
Ieee2030.5-DefaultDERControlResponse-ModesResponded-opModWattVar                   ${db_defaultcontrol_opModWattVar}                   ${Config_modesResponded2}      ${63001}    int16_11     repeating     ${0}     ${100}     modesResponded   04000000     
################################################## Modes Responded2 Cases with Default Controls

Ieee2030.5-DefaultDERControlResponse-ModesResponded2-opModMaxLimPctWAbsorb         ${db_defaultcontrol_opModMaxLimPctWAbsorb}          ${Config_modesResponded2}     ${63001}    uint16_11      repeating     ${0}     ${2500}    modesResponded2   00000010     
Ieee2030.5-DefaultDERControlResponse-ModesResponded2-opModMaxLimWAbsorb            ${db_defaultcontrol_opModMaxLimWAbsorb}             ${Config_modesResponded2}     ${63001}    int32         repeating     ${0}     ${2500}    modesResponded2   00000080     
Ieee2030.5-DefaultDERControlResponse-ModesResponded2-opModMaxLimWInject            ${db_defaultcontrol_opModMaxLimWInject}             ${Config_modesResponded2}     ${63001}    uint32        repeating     ${0}     ${3500}    modesResponded2   00000100     

##################################################  Cases with multiple Default Controls

Ieee2030.5-DefaultDERControlResponse-ModesResponded-MultipleFunction               ${db_defaultcontrol_opModfixedW_opModMaxLimW}                          ${Config_modesResponded}      ${63001}    uint16_11     repeating     ${0}     ${9500}    modesResponded      00100080  
    [Template]    controls test Template for multiple default control
Ieee2030.5-DefaultDERControlResponse-DefaultResponded-MultipleFunction             ${db_defaultcontrol_SetEsDelay_setGradW}                               ${Config_DefaultResponded}    ${63001}    int16_4       fixed         ${0}     ${10}      defaultsResponded   00000081   
    [Template]    controls test Template for multiple default control
Ieee2030.5-DefaultDERControlResponse-ModesResponded2-MultipleFunction              ${db_defaultcontrol_opModMaxLimWAbsorb_opModMaxLimWInject}             ${Config_modesResponded2}     ${63001}    uint32        repeating     ${0}     ${3500}    modesResponded2     00000190     
    [Template]    controls test Template for multiple default control


################################################## Modes Responded Cases with Scheduled Controls


Ieee2030.5-DERControlResponse-ModesResponded-opModConnect                   ${db_scheduledcontrol_opModConnect}                   ${Config_modesResponded}    ${63001}    int16_4       fixed         ${0}     ${1}     modesResponded   00000004                  
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModEnergize                  ${db_scheduledcontrol_opModEnergize}                  ${Config_modesResponded}    ${63001}    uint16_4      fixed         ${0}     ${1}     modesResponded   00000008     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModFixedPFAbsorbW            ${db_scheduledcontrol_opModfixedPFAbsorbW}            ${Config_modesResponded}    ${63001}    int32_3       fixed         ${0}     ${950}    modesResponded   00000010     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModFixedPFInjectW            ${db_scheduledcontrol_opModFixedPFInjectW}            ${Config_modesResponded}    ${63001}    uint32_3      fixed         ${0}     ${850}     modesResponded   00000020     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModFixedW                    ${db_scheduledcontrol_opModfixedW}                    ${Config_modesResponded}    ${63001}    uint16_11     repeating     ${0}     ${9500}    modesResponded   00000080     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModFixedVar                  ${db_scheduledcontrol_opModFixedVar}                  ${Config_modesResponded}    ${63001}    int16_11      repeating     ${0}     ${2500}    modesResponded   00000040     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModFreqDroop                 ${db_scheduledcontrol_opModFreqDroop}                 ${Config_modesResponded}    ${63001}    int32         repeating     ${0}     ${12000}    modesResponded   00000100     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModFreqWatt                  ${db_scheduledcontrol_opModFreqWatt}                  ${Config_modesResponded}    ${63001}    uint32        repeating     ${0}     ${100}    modesResponded   00000200     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModHFRTMayTrip               ${db_scheduledcontrol_OpModHFRTMayTrip}               ${Config_modesResponded}    ${63001}    int16_11      repeating     ${1}     ${100}    modesResponded   00000400     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModHFRTMustTrip              ${db_scheduledcontrol_OpModHFRTMustTrip}              ${Config_modesResponded}    ${63001}    uint16_11     repeating     ${1}     ${100}    modesResponded   00000800     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModHVRTMayTrip               ${db_scheduledcontrol_opModHVRTMayTrip}               ${Config_modesResponded}    ${63001}    int32         repeating     ${1}     ${100}    modesResponded   00001000     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModHVRTMomentaryCessation    ${db_scheduledcontrol_opModHVRTMomentaryCessation}    ${Config_modesResponded}    ${63001}    uint32        repeating     ${1}     ${100}    modesResponded   00002000     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModHVRTMustTrip              ${db_scheduledcontrol_opModHVRTMustTrip}              ${Config_modesResponded}    ${63001}    int16_11      repeating     ${2}     ${100}    modesResponded   00004000     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModLFRTMayTrip               ${db_scheduledcontrol_opModLFRTMayTrip}               ${Config_modesResponded}    ${63001}    uint16_11     repeating     ${2}     ${100}    modesResponded   00008000     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModLFRTMustTrip              ${db_scheduledcontrol_opModLFRTMustTrip}              ${Config_modesResponded}    ${63001}    int32         repeating     ${2}     ${100}    modesResponded   00010000     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModLVRTMayTrip               ${db_scheduledcontrol_opModLVRTMayTrip}              ${Config_modesResponded}    ${63001}    uint32        repeating     ${2}     ${100}    modesResponded   00020000     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModLVRTMomentaryCessation    ${db_scheduledcontrol_opModLVRTMomentaryCessation}    ${Config_modesResponded}    ${63001}    int16_11      repeating     ${3}     ${100}    modesResponded   00040000     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModLVRTMustTrip              ${db_scheduledcontrol_opModLVRTMustTrip}               ${Config_modesResponded}    ${63001}    uint16_11     repeating     ${3}     ${100}    modesResponded   00080000     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModMaxLimW                   ${db_scheduledcontrol_opModMaxLimW}                   ${Config_modesResponded}    ${63001}    int32         repeating     ${3}     ${104}    modesResponded   00100000     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModTargetVar                 ${db_scheduledcontrol_opModTargetVar}                 ${Config_modesResponded}    ${63001}    uint32        repeating     ${3}     ${2050}   modesResponded   00200000     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModTargetW                   ${db_scheduledcontrol_opModTargetW}                   ${Config_modesResponded2}      ${63001}    int16_4       fixed         ${0}     ${1560}    modesResponded   00400000     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModVoltVar                   ${db_scheduledcontrol_opModVoltVar}                   ${Config_modesResponded2}      ${63001}    uint16_4      fixed         ${0}     ${100}     modesResponded   00800000     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModVoltWatt                  ${db_scheduledcontrol_opModVoltWatt}                  ${Config_modesResponded2}      ${63001}    int32_3       fixed         ${0}     ${100}     modesResponded   01000000     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModWattPF                    ${db_scheduledcontrol_opModWattPF}                    ${Config_modesResponded2}      ${63001}    uint32_3      fixed         ${0}     ${100}     modesResponded   02000000     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded-opModWattVar                   ${db_scheduledcontrol_opModWattVar}                   ${Config_modesResponded2}      ${63001}    int16_11     repeating     ${0}     ${100}     modesResponded   04000000     
    [Template]    controls test Template for schduled control

##################################################  Responded Cases with Multiple Scheduled Controls

Ieee2030.5-DERControlResponse-ModesResponded-MultipleFunction               ${db_scheduledcontrol_opModfixedW_opModMaxLimW}                          ${Config_modesResponded}      ${63001}    uint16_11     repeating     ${0}     ${9500}    modesResponded      00100080  
    [Template]    controls test Template for multiple Schedule control
################################################## Modes Responded2 Cases with Scheduled Controls

Ieee2030.5-DERControlResponse-ModesResponded2-opModMaxLimPctWAbsorb         ${db_scheduledcontrol_opModMaxLimPctWAbsorb}          ${Config_modesResponded2}     ${63001}    uint16_11      repeating     ${0}     ${2500}    modesResponded2   00000010     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded2-opModMaxLimWAbsorb            ${db_scheduledcontrol_opModMaxLimWAbsorb}             ${Config_modesResponded2}     ${63001}    int32         repeating     ${0}     ${2500}    modesResponded2   00000080     
    [Template]    controls test Template for schduled control
Ieee2030.5-DERControlResponse-ModesResponded2-opModMaxLimWInject            ${db_scheduledcontrol_opModMaxLimWInject}             ${Config_modesResponded2}     ${63001}    uint32        repeating     ${0}     ${3500}    modesResponded2   00000100     
    [Template]    controls test Template for schduled control

##################################################  Responded Cases with Multiple Scheduled Controls

Ieee2030.5-DERControlResponse-ModesResponded2-MultipleFunction              ${db_scheduledcontrol_opModMaxLimWAbsorb_opModMaxLimWInject}             ${Config_modesResponded2}     ${63001}    uint32        repeating     ${0}     ${3500}    modesResponded2     00000180     
    [Template]    controls test Template for multiple Schedule control

##################################################  Responded Cases with Scheduled Controls and Default Controls##########################
Ieee2030.5-DefaultDERControlResponse-With-ActiveControl
   [Template]    NONE    # No template required for this test case.
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...   AND     start 2030.5 server    blank=${1}
    ...   AND     Configure 2030.5 server    ${db_defaultcontrol_opModfixedW}
    ...   AND     Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...   AND     Schedule controls in server db file   ${db_scheduledcontrol_opModfixedW} 
    ...   AND     Set 2030.5 ip and sunspec ip in configuration file    ${Config_modesResponded}
    ...   AND     Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...   AND     Apply configuration
    ...   AND     Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    verify the value of Scheduled Responded     modesResponded   00000080    schedule
    verify the value of Responded Tag for multiple control     modesResponded   00000080    default
##########################################################################################################################################

#################################### Schedule/Default Control Response Required Tag Related Testcases ####################################
#                 Value encoded as hex according to the following bit assignments, any combination is possible. 
#                 0 - End device shall indicate that message was received       [EventReceived]
#                 1 - End device shall indicate specific response.              [EventReceived, EventStarted, EventEnded, EventCancelled, EventSuperseded]
#                 2 - End user / customer response is required.                 [Not Currently Used]
#                 All other values reserved.
##########################################################################################################################################
Ieee2030.5-ActiveCtrl-DefaultCtrl-ResponseRequiredNotPresent
    [Documentation]    IEEE2030.5 Testcase related to ResponseRequired Tag inside Event Resources
    [Tags]    protocol_ieee20305sx    
    [Template]    NONE    # No template required for this test case.
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_directClient_defaultcontrol_opModfixedW_noResponseRequired}
    ...    AND    Schedule controls in server db file    ${db_scheduleControl_opModfixedW_noResponseRequired}    ${5}
    ...    AND    Log to Console    "Scheduled Control 1 starting after ${controloffset} sec...."
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ResponseRequiredRelatedTestcases}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Log to console    "Testcase execution started...."
    verify command is being written to point    ${63001}      int16_4    fixed    ${0}    ${9500}
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=default
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_DefaultCtrlEmpty}    msg=Error: DefaultDerControlResponse List is not empty        #DefaultDerControlResponse elements are empty.

    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=schedule
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_DerCtrlEmpty}    msg=Error: DerControlResponse List is not empty         #DerControlResponse elements are empty.
    
Ieee2030.5-CsipV2023-ActiveControl-DefaultCtrl-ResponseRequired-1
    [Documentation]    IEEE2030.5 Testcase related to ResponseRequired Tag inside Event Resources
    [Tags]    protocol_ieee20305sx    
    [Template]    NONE
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    change ResponseRequired Tag value for controls in server db file    ${db_directClient_defaultcontrol_opModfixedW_ResponseRequiredPresent}    01
    ...    AND    Configure 2030.5 server    ${modified_dbConfig_location}
    ...    AND    change ResponseRequired Tag value for controls in server db file    ${db_scheduleControl_opModfixedW_responseRequiredPresent}    01
    ...    AND    Schedule controls in server db file    ${modified_dbConfig_location}    ${5}
    ...    AND    Log to Console    "Scheduled Control 1 starting after ${controloffset} sec...."
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ResponseRequiredRelatedTestcases}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Log to console    "Testcase execution started...."
    verify command is being written to point    ${63001}      int16_4    fixed    ${0}    ${9500}
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=default    chk_controlMrid=800200005f34310b00000004000010cd    chk_StatusValue=1
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForDefaultCtrl}    msg=Error: Match not found for- defaultCtrl : 800200005f34310b00000004000010cd : status[1]         #Check whether DefaultDerControlResponse matched
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=default    chk_controlMrid=800200005f34310b00000004000010cd    chk_StatusValue=2
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchNotFound}    msg=Error: Match found for- defaultCtrl : 800200005f34310b00000004000010cd : status[2]         #Check whether DefaultDerControlResponse not matched for status 2, since respRequired is 01

    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=schedule    chk_controlMrid=800200005f34310b00000004000010c7    chk_StatusValue=1
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForScheduleCtrl}    msg=Error: Match not found for- scheduleCtrl : 800200005f34310b00000004000010c7 : status[1]         #Check whether DerControlResponse matched
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=schedule    chk_controlMrid=800200005f34310b00000004000010c7    chk_StatusValue=2
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchNotFound}    msg=Error: Match found for- scheduleCtrl : 800200005f34310b00000004000010c7 : status[2]         #Check whether DerControlResponse not matched for status 2, since respRequired is 01

Ieee2030.5-CsipV2023-ActiveControl-DefaultCtrl-ResponseRequired-2
    [Documentation]    IEEE2030.5 Testcase related to ResponseRequired Tag inside Event Resources
    [Tags]    protocol_ieee20305sx    
    [Template]    NONE
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    change ResponseRequired Tag value for controls in server db file    ${db_directClient_defaultcontrol_opModfixedW_ResponseRequiredPresent}    02
    ...    AND    Configure 2030.5 server    ${modified_dbConfig_location}
    ...    AND    change ResponseRequired Tag value for controls in server db file    ${db_scheduleControl_opModfixedW_responseRequiredPresent}    02
    ...    AND    Schedule controls in server db file    ${modified_dbConfig_location}    ${5}
    ...    AND    Log to Console    "Scheduled Control 1 starting after ${controloffset} sec...."
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ResponseRequiredRelatedTestcases}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Log to console    "Testcase execution started...."
    verify command is being written to point    ${63001}      int16_4    fixed    ${0}    ${9500}
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=default    chk_controlMrid=800200005f34310b00000004000010cd    chk_StatusValue=1
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForDefaultCtrl}    msg=Error: Match not found for- defaultCtrl : 800200005f34310b00000004000010cd : status[1]         #Check whether DefaultDerControlResponse matched
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=default    chk_controlMrid=800200005f34310b00000004000010cd    chk_StatusValue=2
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForDefaultCtrl}    msg=Error: Match not found for- defaultCtrl : 800200005f34310b00000004000010cd : status[2]         #Check whether DefaultDerControlResponse not matched for status 2, since respRequired is 02

    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=schedule    chk_controlMrid=800200005f34310b00000004000010c7    chk_StatusValue=1
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForScheduleCtrl}    msg=Error: Match not found for- scheduleCtrl : 800200005f34310b00000004000010c7 : status[1]         #Check whether DerControlResponse matched
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=schedule    chk_controlMrid=800200005f34310b00000004000010c7    chk_StatusValue=2
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForScheduleCtrl}    msg=Error: Match not found for- scheduleCtrl : 800200005f34310b00000004000010c7 : status[2]         #Check whether DerControlResponse not matched for status 2, since respRequired is 02

Ieee2030-Control-ResponseRequiredTag-WithValue-0
    [Documentation]    IEEE2030.5 Testcase related to ResponseRequired Tag inside Event Resources
    [Tags]    protocol_ieee20305sx    
    [Template]    NONE
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    change ResponseRequired Tag value for controls in server db file    ${db_directClient_defaultcontrol_opModfixedW_ResponseRequiredPresent}    00
    ...    AND    Configure 2030.5 server    ${modified_dbConfig_location}
    ...    AND    change ResponseRequired Tag value for controls in server db file    ${db_scheduleControl_opModfixedW_responseRequiredPresent}    00
    ...    AND    Schedule controls in server db file    ${modified_dbConfig_location}    ${5}
    ...    AND    Log to Console    "Scheduled Control 1 starting after ${controloffset} sec...."
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ResponseRequiredRelatedTestcases}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Log to console    "Testcase execution started...."
    verify command is being written to point    ${63001}      int16_4    fixed    ${0}    ${9500}
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=default
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_DefaultCtrlEmpty}    msg=Error: DefaultDerControlResponse List is not empty        #DefaultDerControlResponse elements must be empty.

    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=schedule
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_DerCtrlEmpty}    msg=Error: DerControlResponse List is not empty         #DerControlResponse elements must be empty.

Ieee2030-Control-ResponseRequiredTag-WithValue-03
    [Documentation]    IEEE2030.5 Testcase related to ResponseRequired Tag inside Event Resources
    [Tags]    protocol_ieee20305sx    
    [Template]    NONE
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    change ResponseRequired Tag value for controls in server db file    ${db_directClient_defaultcontrol_opModfixedW_ResponseRequiredPresent}    03
    ...    AND    Configure 2030.5 server    ${modified_dbConfig_location}
    ...    AND    change ResponseRequired Tag value for controls in server db file    ${db_scheduleControl_opModfixedW_responseRequiredPresent}    03
    ...    AND    Schedule controls in server db file    ${modified_dbConfig_location}    ${5}
    ...    AND    Log to Console    "Scheduled Control 1 starting after ${controloffset} sec...."
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ResponseRequiredRelatedTestcases}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Log to console    "Testcase execution started...."
    verify command is being written to point    ${63001}      int16_4    fixed    ${0}    ${9500}
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=default    chk_controlMrid=800200005f34310b00000004000010cd    chk_StatusValue=1
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForDefaultCtrl}    msg=Error: Match not found for- defaultCtrl : 800200005f34310b00000004000010cd : status[1]         #Check whether DefaultDerControlResponse matched
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=default    chk_controlMrid=800200005f34310b00000004000010cd    chk_StatusValue=2
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForDefaultCtrl}    msg=Error: Match not found for- defaultCtrl : 800200005f34310b00000004000010cd : status[2]         #Check whether DefaultDerControlResponse not matched for status 2, since respRequired is 03

    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=schedule    chk_controlMrid=800200005f34310b00000004000010c7    chk_StatusValue=1
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForScheduleCtrl}    msg=Error: Match not found for- scheduleCtrl : 800200005f34310b00000004000010c7 : status[1]         #Check whether DerControlResponse matched
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=schedule    chk_controlMrid=800200005f34310b00000004000010c7    chk_StatusValue=2
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForScheduleCtrl}    msg=Error: Match not found for- scheduleCtrl : 800200005f34310b00000004000010c7 : status[2]         #Check whether DerControlResponse not matched for status 2, since respRequired is 03

Ieee2030-Control-ResponseRequiredTag-WithValue-04
    [Documentation]    IEEE2030.5 Testcase related to ResponseRequired Tag inside Event Resources
    [Tags]    protocol_ieee20305sx    
    [Template]    NONE
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    change ResponseRequired Tag value for controls in server db file    ${db_directClient_defaultcontrol_opModfixedW_ResponseRequiredPresent}    04
    ...    AND    Configure 2030.5 server    ${modified_dbConfig_location}
    ...    AND    change ResponseRequired Tag value for controls in server db file    ${db_scheduleControl_opModfixedW_responseRequiredPresent}    04
    ...    AND    Schedule controls in server db file    ${modified_dbConfig_location}    ${5}
    ...    AND    Log to Console    "Scheduled Control 1 starting after ${controloffset} sec...."
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ResponseRequiredRelatedTestcases}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Log to console    "Testcase execution started...."
    verify command is being written to point    ${63001}      int16_4    fixed    ${0}    ${9500}
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=default
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_DefaultCtrlEmpty}    msg=Error: DefaultDerControlResponse List is not empty        #DefaultDerControlResponse elements must be empty as no response sent since responseRequiredTag value is 04

    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=schedule
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_DerCtrlEmpty}    msg=Error: DerControlResponse List is not empty         #DerControlResponse elements must be empty as no response sent since responseRequiredTag value is 04

Ieee2030-Control-ResponseRequiredTag-WithValue-05
    [Documentation]    IEEE2030.5 Testcase related to ResponseRequired Tag inside Event Resources
    [Tags]    protocol_ieee20305sx    
    [Template]    NONE
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    change ResponseRequired Tag value for controls in server db file    ${db_directClient_defaultcontrol_opModfixedW_ResponseRequiredPresent}    05
    ...    AND    Configure 2030.5 server    ${modified_dbConfig_location}
    ...    AND    change ResponseRequired Tag value for controls in server db file    ${db_scheduleControl_opModfixedW_responseRequiredPresent}    05
    ...    AND    Schedule controls in server db file    ${modified_dbConfig_location}    ${5}
    ...    AND    Log to Console    "Scheduled Control 1 starting after ${controloffset} sec...."
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ResponseRequiredRelatedTestcases}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Log to console    "Testcase execution started...."
    verify command is being written to point    ${63001}      int16_4    fixed    ${0}    ${9500}
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=default    chk_controlMrid=800200005f34310b00000004000010cd    chk_StatusValue=1
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForDefaultCtrl}    msg=Error: Match not found for- defaultCtrl : 800200005f34310b00000004000010cd : status[1]         #Check whether DefaultDerControlResponse matched
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=default    chk_controlMrid=800200005f34310b00000004000010cd    chk_StatusValue=2
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchNotFound}    msg=Error: Match found for- defaultCtrl : 800200005f34310b00000004000010cd : status[2]         #Check whether DefaultDerControlResponse not matched for status 2, since respRequired is 05

    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=schedule    chk_controlMrid=800200005f34310b00000004000010c7    chk_StatusValue=1
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForScheduleCtrl}    msg=Error: Match not found for- scheduleCtrl : 800200005f34310b00000004000010c7 : status[1]         #Check whether DerControlResponse matched
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=schedule    chk_controlMrid=800200005f34310b00000004000010c7    chk_StatusValue=2
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchNotFound}    msg=Error: Match found for- scheduleCtrl : 800200005f34310b00000004000010c7 : status[2]         #Check whether DerControlResponse not matched for status 2, since respRequired is 05

Ieee2030-Control-ResponseRequiredTag-WithValue-06
    [Documentation]    IEEE2030.5 Testcase related to ResponseRequired Tag inside Event Resources
    [Tags]    protocol_ieee20305sx    
    [Template]    NONE
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    change ResponseRequired Tag value for controls in server db file    ${db_directClient_defaultcontrol_opModfixedW_ResponseRequiredPresent}    06
    ...    AND    Configure 2030.5 server    ${modified_dbConfig_location}
    ...    AND    change ResponseRequired Tag value for controls in server db file    ${db_scheduleControl_opModfixedW_responseRequiredPresent}    06
    ...    AND    Schedule controls in server db file    ${modified_dbConfig_location}    ${5}
    ...    AND    Log to Console    "Scheduled Control 1 starting after ${controloffset} sec...."
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_ResponseRequiredRelatedTestcases}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Log communication log    ${dev_ip}    5683
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Log to console    "Testcase execution started...."
    verify command is being written to point    ${63001}      int16_4    fixed    ${0}    ${9500}
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=default    chk_controlMrid=800200005f34310b00000004000010cd    chk_StatusValue=1
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForDefaultCtrl}    msg=Error: Match not found for- defaultCtrl : 800200005f34310b00000004000010cd : status[1]         #Check whether DefaultDerControlResponse matched
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=default    chk_controlMrid=800200005f34310b00000004000010cd    chk_StatusValue=2
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForDefaultCtrl}    msg=Error: Match not found for- defaultCtrl : 800200005f34310b00000004000010cd : status[2]         #Check whether DefaultDerControlResponse not matched for status 2, since respRequired is 06

    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=schedule    chk_controlMrid=800200005f34310b00000004000010c7    chk_StatusValue=1
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForScheduleCtrl}    msg=Error: Match not found for- scheduleCtrl : 800200005f34310b00000004000010c7 : status[1]         #Check whether DerControlResponse matched
    ${chckOutput}=    check whether the corresponding control response is present or not    rspMode=schedule    chk_controlMrid=800200005f34310b00000004000010c7    chk_StatusValue=2
    Should be equal as integers    ${chckOutput}    ${controlResponseChk_MatchFoundForScheduleCtrl}    msg=Error: Match not found for- scheduleCtrl : 800200005f34310b00000004000010c7 : status[2]         #Check whether DerControlResponse not matched for status 2, since respRequired is 06

##################################################################################################################################################################################################