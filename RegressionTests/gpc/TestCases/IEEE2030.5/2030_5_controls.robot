*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

Test Teardown    Run Keywords     Check for Memory Leak
...    AND    Run Keyword If Test Failed    get 2030.5server logs
...    AND    Run Keyword If Test Failed    Log communication log    ${dev_ip}    5683
...    AND    Log_Traff_Monitor_On_Test_Failure    ${1}    ${2}
...    AND    Run Keyword If Test Failed    set suite variable    ${stopTrafficMonitor}    ${TRUE}
...    AND    Run Keyword If    ${stopTrafficMonitor} is ${TRUE}   Stop_Traff_Monitor



Test Template    controls test Template
Default Tags    protocol_ieee20305sx


*** Variables ***

########### Configuration files ############
${config_defaultcontrol_opModfixedW}    ${2030.5FilesDir}/2030_5_ctrl_opModfixedW.xml
${config_defaultcontrol_opModfixedPFAbsorbW}    ${2030.5FilesDir}/2030_5_ctrl_opModfixedPFAbsorbW.xml
${config_defaultcontrol_opModfixedPFInjectW}    ${2030.5FilesDir}/2030_5_ctrl_opModfixedPFInjectW.xml
${config_defaultcontrol_opModfixedVar_WMax}    ${2030.5FilesDir}/2030_5_ctrl_opModfixedVar_WMax.xml
${config_defaultcontrol_opModfixedVar_VarMax}    ${2030.5FilesDir}/2030_5_ctrl_opModfixedVar_VarMax.xml
${config_defaultcontrol_opModfixedVar_VarActual}    ${2030.5FilesDir}/2030_5_ctrl_opModfixedVar_VarActual.xml
${config_defaultcontrol_OpModHFRTMustTrip}    ${2030.5FilesDir}/2030_5_ctrl_opModHFRTMustTrip.xml
${config_defaultcontrol_OpModHFRTMayTrip}    ${2030.5FilesDir}/2030_5_ctrl_opModHFRTMayTrip.xml
${config_defaultcontrol_opModFreqdroop}    ${2030.5FilesDir}/2030_5_ctrl_opModFreqdroop.xml
${config_defaultcontrol_opModVoltVar}    ${2030.5FilesDir}/2030_5_ctrl_opModVoltVar.xml
${config_defaultcontrol_opModVoltWatt}    ${2030.5FilesDir}/2030_5_ctrl_opModVoltWatt.xml
${config_defaultcontrol_opModWattPF}    ${2030.5FilesDir}/2030_5_ctrl_opModWattPF.xml
${config_defaultcontrol_opModWattVar}    ${2030.5FilesDir}/2030_5_ctrl_opModWattVar.xml
${config_defaultcontrol_opModLFRTMustTrip}    ${2030.5FilesDir}/2030_5_ctrl_opModLFRTMustTrip.xml
${config_defaultcontrol_opModLFRTMayTrip}    ${2030.5FilesDir}/2030_5_ctrl_opModLFRTMayTrip.xml
${config_defaultcontrol_opModHVRTMustTrip}    ${2030.5FilesDir}/2030_5_ctrl_opModHVRTMustTrip.xml
${config_defaultcontrol_opModHVRTMayTrip}    ${2030.5FilesDir}/2030_5_ctrl_opModHVRTMayTrip.xml
${config_defaultcontrol_opModHVRTMomentaryCessation}    ${2030.5FilesDir}/2030_5_ctrl_opModHVRTMomentaryCessation.xml
${config_defaultcontrol_opModLVRTMustTrip}    ${2030.5FilesDir}/2030_5_ctrl_opModLVRTMustTrip.xml
${config_defaultcontrol_opModLVRTMayTrip}    ${2030.5FilesDir}/2030_5_ctrl_opModLVRTMayTrip.xml
${config_defaultcontrol_opModLVRTMomentaryCessation}    ${2030.5FilesDir}/2030_5_ctrl_opModLVRTMomentaryCessation.xml
${config_defaultcontrol_opModFreqWatt}    ${2030.5FilesDir}/2030_5_ctrl_opModFreqWatt.xml
${config_defaultcontrol_opModMaxLimW}    ${2030.5FilesDir}/2030_5_ctrl_opModMaxLimW.xml
${config_defaultcontrol_opModTargetVar}    ${2030.5FilesDir}/2030_5_ctrl_opModTargetVar.xml
${config_defaultcontrol_opModTargetW}    ${2030.5FilesDir}/2030_5_ctrl_opModTargetW.xml
${config_defaultcontrol_defaultControls}    ${2030.5FilesDir}/2030_5_ctrl_defaultControls.xml
${config_defaultcontrol_rampTms}    ${2030.5FilesDir}/2030_5_ctrl_rampTms.xml
${config_defaultcontrol_opModConnect}    ${2030.5FilesDir}/2030_5_ctrl_opModConnect.xml
${config_defaultcontrol_opModEnergize}    ${2030.5FilesDir}/2030_5_ctrl_opModEnergize.xml
${config_defaultcontrol_opModMaxLimWAbsorb}    ${2030.5FilesDir}/2030_5_opModMaxLimWAbsorb.xml
${config_defaultcontrol_opModMaxLimWInject}    ${2030.5FilesDir}/2030_5_opModMaxLimWInject.xml
${config_defaultcontrol_opModMaxLimPctWAbsorb}    ${2030.5FilesDir}/2030_5_opModMaxLimPctWAbsorb.xml

########### Server Configuration files ############
${db_defaultcontrol_opModfixedW}            ${serverdbDir}/2030_5_srv_opModfixedW.xml
${db_defaultcontrol_opModfixedPFAbsorbW}    ${serverdbDir}/2030_5_srv_opModfixedPFAbsorbW.xml
${db_defaultcontrol_opModFixedPFInjectW}    ${serverdbDir}/2030_5_srv_opModFixedPFInjectW.xml
${db_defaultcontrol_opModFixedVar_WMax}    ${serverdbDir}/2030_5_srv_opModFixedVar_WMax.xml
${db_defaultcontrol_opModFixedVar_VarMax}    ${serverdbDir}/2030_5_srv_opModFixedVar_VarMax.xml
${db_defaultcontrol_opModFixedVar_VarActual}    ${serverdbDir}/2030_5_srv_opModFixedVar_VarActual.xml
${db_defaultcontrol_OpModHFRTMustTrip}    ${serverdbDir}/2030_5_srv_opModHFRTMustTrip.xml
${db_defaultcontrol_OpModHFRTMayTrip}    ${serverdbDir}/2030_5_srv_opModHFRTMayTrip.xml
${db_defaultcontrol_opModFreqDroop}    ${serverdbDir}/2030_5_srv_opModFreqDroop.xml
${db_defaultcontrol_opModVoltVar}    ${serverdbDir}/2030_5_srv_opModVoltVar.xml
${db_defaultcontrol_opModVoltWatt}    ${serverdbDir}/2030_5_srv_opModVoltWatt.xml
${db_defaultcontrol_opModWattPF}    ${serverdbDir}/2030_5_srv_opModWattPF.xml
${db_defaultcontrol_opModWattVar}    ${serverdbDir}/2030_5_srv_opModWattVar.xml
${db_defaultcontrol_opModLFRTMustTrip}    ${serverdbDir}/2030_5_srv_opModLFRTMustTrip.xml
${db_defaultcontrol_opModLFRTMayTrip}    ${serverdbDir}/2030_5_srv_opModLFRTMayTrip.xml
${db_defaultcontrol_opModHVRTMustTrip}    ${serverdbDir}/2030_5_srv_opModHVRTMustTrip.xml
${db_defaultcontrol_opModHVRTMayTrip}    ${serverdbDir}/2030_5_srv_opModHVRTMayTrip.xml
${db_defaultcontrol_opModHVRTMomentaryCessation}    ${serverdbDir}/2030_5_srv_opModHVRTMomentaryCessation.xml
${db_defaultcontrol_opModLVRTMustTrip}    ${serverdbDir}/2030_5_srv_opModLVRTMustTrip.xml
${db_defaultcontrol_opModLVRTMayTrip}    ${serverdbDir}/2030_5_srv_opModLVRTMayTrip.xml
${db_defaultcontrol_opModLVRTMomentaryCessation}    ${serverdbDir}/2030_5_srv_opModLVRTMomentaryCessation.xml
${db_defaultcontrol_opModFreqWatt}    ${serverdbDir}/2030_5_srv_opModFreqWatt.xml
${db_defaultcontrol_opModMaxLimW}    ${serverdbDir}/2030_5_srv_opModMaxLimW.xml
${db_defaultcontrol_opModTargetVar}    ${serverdbDir}/2030_5_srv_opModTargetVar.xml
${db_defaultcontrol_opModTargetW}    ${serverdbDir}/2030_5_srv_opModTargetW.xml
${db_defaultcontrol_defaultControls}    ${serverdbDir}/2030_5_srv_defaultControls.xml
${db_defaultcontrol_rampTms}    ${serverdbDir}/2030_5_srv_rampTms.xml
${db_defaultcontrol_opModConnect}    ${serverdbDir}/2030_5_srv_opModConnect.xml
${db_defaultcontrol_opModEnergize}    ${serverdbDir}/2030_5_srv_opModEnegrize.xml
${db_defaultcontrol_opModMaxLimWAbsorb}    ${serverdbDir}/2030_5_srv_opModMaxLimAbsorbW.xml
${db_defaultcontrol_opModMaxLimWInject}    ${serverdbDir}/2030_5_srv_opModMaxLimInjectW.xml
${db_defaultcontrol_opModMaxLimPctWAbsorb}    ${serverdbDir}/2030_5_srv_opModMaxLimPctWAbsorb.xml


${sunspecConfig_controls}    ${2030.5FilesDir}/dev_map_controls.xml

#700 Series Model: Server files and Config files 
${sunspec_703_srv}                                  ${serverdbDir}/2030_5_srv_703Model.xml
${sunspec_704_srv}                                  ${serverdbDir}/2030_5_srv_704Model.xml
${sunspec_705_srv}                                  ${serverdbDir}/2030_5_srv_705Model.xml
${sunspec_706_srv}                                  ${serverdbDir}/2030_5_srv_706Model.xml
${sunspec_707_srv}                                  ${serverdbDir}/2030_5_srv_707Model.xml
${sunspec_708_srv}                                  ${serverdbDir}/2030_5_srv_708Model.xml
${sunspec_709_srv}                                  ${serverdbDir}/2030_5_srv_709Model.xml
${sunspec_710_srv}                                  ${serverdbDir}/2030_5_srv_710Model.xml
${sunspec_711_srv}                                  ${serverdbDir}/2030_5_srv_711Model.xml
${sunspec_712_srv}                                  ${serverdbDir}/2030_5_srv_712Model.xml

${sunspec_703modelconfig}                           ${sunspecFilesDir}/Sunspec_703.xml
${sunspec_704modelconfig}                           ${sunspecFilesDir}/Sunspec_704.xml
${sunspec_705modelconfig}                           ${sunspecFilesDir}/Sunspec_705.xml
${sunspec_706modelconfig}                           ${sunspecFilesDir}/Sunspec_706.xml
${sunspec_707modelconfig}                           ${sunspecFilesDir}/Sunspec_707.xml
${sunspec_707MustTripmodelconfig}                   ${sunspecFilesDir}/Sunspec_707MustTrip.xml
${sunspec_707MayTripmodelconfig}                    ${sunspecFilesDir}/Sunspec_707MayTrip.xml
${sunspec_707MomentaryCessmodelconfig}              ${sunspecFilesDir}/Sunspec_707MomentaryCess.xml
${sunspec_708MustTripmodelconfig}                   ${sunspecFilesDir}/Sunspec_708HVRTMustTrip.xml
${sunspec_708MayTripmodelconfig}                    ${sunspecFilesDir}/Sunspec_708HVRTMayTrip.xml
${sunspec_708MomentaryCessmodelconfig}              ${sunspecFilesDir}/Sunspec_708HVRTMomentaryCess.xml
${sunspec_709MustTripmodelconfig}                   ${sunspecFilesDir}/Sunspec_709LFRTMustTrip.xml
${sunspec_709MayTripmodelconfig}                    ${sunspecFilesDir}/Sunspec_709LFRTMayTrip.xml
${sunspec_710MustTripmodelconfig}                    ${sunspecFilesDir}/Sunspec_710HFRTMustTrip.xml
${sunspec_710MayTripmodelconfig}                    ${sunspecFilesDir}/Sunspec_710HFRTMayTrip.xml
${sunspec_711modelconfig}                           ${sunspecFilesDir}/Sunspec_711.xml
${sunspec_712modelconfig}                           ${sunspecFilesDir}/Sunspec_712.xml


*** Keywords ***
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


controls test Template
    [Arguments]    ${serverConfig}    ${config_file}     ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}    ${setup_req}    ${last_point}
    Run keyword if     ${last_point} is ${TRUE}    set suite variable    ${stopTrafficMonitor}    ${TRUE}
    ...    ELSE    set suite variable    ${stopTrafficMonitor}    ${FALSE}
    Run keyword if     ${setup_req} is ${TRUE}    Basic setup    ${serverConfig}    ${config_file}
    verify command is being written to point    ${model}    ${point}    ${block}    ${blockNumber}    ${expected_val}    ${setup_req}
    Run keyword if     ${last_point} is ${TRUE}    Run Keywords    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ...    AND    Check whether Firmware is running

*** Test Cases ***
#################################opModFixedW############################################################################################################################################################################################

Ieee2030.5-DirectClient-opModFixedW-ActivePower    ${db_defaultcontrol_opModfixedW}    ${config_defaultcontrol_opModfixedW}    ${63001}    int16_4     fixed       ${0}     ${95}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-1 =    
Ieee2030.5-DirectClient-opModFixedW-EnableControl    ${db_defaultcontrol_opModfixedW}    ${config_defaultcontrol_opModfixedW}    ${63001}    uint16_11     repeating       ${2}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-2 =
Ieee2030.5-DirectClient-opModFixedW-MaxChargeRateW    ${db_defaultcontrol_opModfixedW}    ${config_defaultcontrol_opModfixedW}    ${63001}    uint16_11     repeating       ${0}     ${0}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-3 =
Ieee2030.5-DirectClient-opModFixedW-MaxDischargeRateW    ${db_defaultcontrol_opModfixedW}    ${config_defaultcontrol_opModfixedW}    ${63001}    uint16_11     repeating       ${1}     ${95}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-4 =
Ieee2030.5-DirectClient-opModFixedW-RampTms             ${db_defaultcontrol_opModfixedW}    ${config_defaultcontrol_opModfixedW}    ${63001}    int32_3     fixed       ${0}     ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-4 =
Ieee2030.5-DirectClient-opModFixedW-UserDefined1        ${db_defaultcontrol_opModfixedW}    ${config_defaultcontrol_opModfixedW}    ${63001}    uint32_3     fixed       ${0}     ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-4 =
Ieee2030.5-DirectClient-opModFixedW-UserDefined2        ${db_defaultcontrol_opModfixedW}    ${config_defaultcontrol_opModfixedW}    ${63001}    int32     repeating       ${0}     ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-4 =

#######################################################################################################################################################################################################################################
#################################opModFixedPFAbsorbW###################################################################################################################################################################################

Ieee2030.5-DirectClient-opModFixedPFAbsorbW-Displacement    ${db_defaultcontrol_opModfixedPFAbsorbW}    ${config_defaultcontrol_opModfixedPFAbsorbW}    ${63001}    int16_4     fixed       ${0}     ${950}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-5 =
Ieee2030.5-DirectClient-opModFixedPFAbsorbW-EnableControl    ${db_defaultcontrol_opModfixedPFAbsorbW}    ${config_defaultcontrol_opModfixedPFAbsorbW}    ${63001}    int16_11     repeating       ${0}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-6 =
Ieee2030.5-DirectClient-opModFixedPFAbsorbW-RampTms         ${db_defaultcontrol_opModfixedPFAbsorbW}    ${config_defaultcontrol_opModfixedPFAbsorbW}    ${63001}    int32_3     fixed       ${0}     ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-6 =
Ieee2030.5-DirectClient-opModFixedPFAbsorbW-UserDefined1    ${db_defaultcontrol_opModfixedPFAbsorbW}    ${config_defaultcontrol_opModfixedPFAbsorbW}    ${63001}    uint32_3     fixed       ${0}     ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-6 =
Ieee2030.5-DirectClient-opModFixedPFAbsorbW-UserDefined2    ${db_defaultcontrol_opModfixedPFAbsorbW}    ${config_defaultcontrol_opModfixedPFAbsorbW}    ${63001}    int64     fixed       ${0}     ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-6 =

########################################################################################################################################################################################################################################
#############################opModFixedPFInjectW###################################################################################################################################################################################

Ieee2030.5-DirectClient-opModFixedPFInjectW-Displacement    ${db_defaultcontrol_opModFixedPFInjectW}    ${config_defaultcontrol_opModfixedPFInjectW}    ${63001}    int16_4     fixed       ${0}     ${850}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-7 =
Ieee2030.5-DirectClient-opModFixedPFInjectW-EnableControl    ${db_defaultcontrol_opModFixedPFInjectW}    ${config_defaultcontrol_opModfixedPFInjectW}    ${63001}    int16_11     repeating       ${0}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-8 =
Ieee2030.5-DirectClient-opModFixedPFInjectW-RampTms         ${db_defaultcontrol_opModFixedPFInjectW}    ${config_defaultcontrol_opModfixedPFInjectW}    ${63001}    int32_3     fixed       ${0}     ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-8 =
Ieee2030.5-DirectClient-opModFixedPFInjectW-UserDefined1    ${db_defaultcontrol_opModFixedPFInjectW}    ${config_defaultcontrol_opModfixedPFInjectW}    ${63001}    uint32_3     fixed       ${0}     ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-8 =
Ieee2030.5-DirectClient-opModFixedPFInjectW-UserDefined2    ${db_defaultcontrol_opModFixedPFInjectW}    ${config_defaultcontrol_opModfixedPFInjectW}    ${63001}    int64     fixed       ${0}     ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-8 =

#######################################################################################################################################################################################################################################
##############################opModFixedVar#################################################################################################################################################################################################

Ieee2030.5-DirectClient-opModFixedVar-Var%WMax    ${db_defaultcontrol_opModFixedVar_WMax}    ${config_defaultcontrol_opModfixedVar_WMax}    ${63001}    int16_4     fixed       ${0}     ${25}    ${TRUE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-9 =
Ieee2030.5-DirectClient-opModFixedVar-Var%VarMax    ${db_defaultcontrol_opModFixedVar_VarMax}    ${config_defaultcontrol_opModfixedVar_VarMax}    ${63001}    int16_4     fixed       ${0}     ${256}    ${TRUE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-10 =
Ieee2030.5-DirectClient-opModFixedVar-Var%VarActual    ${db_defaultcontrol_opModFixedVar_VarActual}    ${config_defaultcontrol_opModfixedVar_VarActual}    ${63001}    int16_4     fixed       ${0}     ${256}    ${TRUE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-11 =
Ieee2030.5-DirectClient-opModFixedVar-EnableControl    ${db_defaultcontrol_opModFixedVar_WMax}    ${config_defaultcontrol_opModfixedVar_WMax}    ${704}    VarSetEna     fixed       ${0}     ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-12 =
Ieee2030.5-DirectClient-opModFixedVar-refType    ${db_defaultcontrol_opModFixedVar_WMax}    ${config_defaultcontrol_opModfixedVar_WMax}    ${704}    VarSetMod     fixed       ${0}     ${0}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-13 =
Ieee2030.5-DirectClient-opModFixedVar-Value    ${db_defaultcontrol_opModFixedVar_WMax}    ${config_defaultcontrol_opModfixedVar_WMax}    ${704}    VarSet     fixed       ${0}     ${25}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-14 =
Ieee2030.5-DirectClient-opModFixedVar-RampTms    ${db_defaultcontrol_opModFixedVar_WMax}    ${config_defaultcontrol_opModfixedVar_WMax}    ${63001}    int32_3     fixed       ${0}     ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-14 =
Ieee2030.5-DirectClient-opModFixedVar-UserDefined1    ${db_defaultcontrol_opModFixedVar_WMax}    ${config_defaultcontrol_opModfixedVar_WMax}    ${63001}    uint32_3     fixed       ${0}     ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-14 =
Ieee2030.5-DirectClient-opModFixedVar-UserDefined2    ${db_defaultcontrol_opModFixedVar_WMax}    ${config_defaultcontrol_opModfixedVar_WMax}    ${63001}    int64     fixed       ${0}     ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-14 =

########################################################################################################################################################################################################################################
#################################OpModHFRTMustTrip############################################################################################################################################################################################

Ieee2030.5-DirectClient-opModHFRTMustTrip-EnableControl    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    ModEna    fixed        ${0}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-15 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-NumberOfCurvePoints    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    ActPt      repeating    ${0}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-16 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-OpenLoopTms        ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    RmpTms    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-17 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-RampDecTms         ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    RmpDecTmm      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-18 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-RampIncTms        ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    RmpIncTmm      repeating    ${0}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-19 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-RampPT1Tms        ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    RmpTms     repeating    ${0}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-20 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataFrequency1    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    VAr1       repeating    ${0}           ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-21 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataTime1    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    V1      repeating    ${0}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-22 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataFrequency2    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    VAr2       repeating    ${0}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-23 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataTime2    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    V2      repeating    ${0}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-24 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataFrequency3    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    VAr3       repeating    ${0}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-25 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataTime3    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    V3     repeating    ${0}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-26 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataFrequency4    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    VAr4       repeating    ${0}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-27 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataTime4    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    V4     repeating    ${0}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-28 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataFrequency5    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    VAr5       repeating    ${0}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-29 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataTime5    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    V5     repeating    ${0}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-30 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataFrequency6    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    VAr6       repeating    ${0}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-31 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataTime6    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    V6     repeating    ${0}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-32 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataFrequency7    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    VAr7       repeating    ${0}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-33 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataTime7    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    V7     repeating    ${0}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-34 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataFrequency8    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    VAr8       repeating    ${0}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-35 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataTime8    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    V8     repeating    ${0}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-36 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataFrequency9    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    VAr9       repeating    ${0}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-37 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataTime9    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    V9     repeating    ${0}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-38 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataFrequency10    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    VAr10      repeating    ${0}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-39 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-CurveDataTime10    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    V10      repeating    ${0}        ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-40 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-ActiveCurveIndex    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${126}    ActCrv    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-41 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-RampTms    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${63001}    int32_3    fixed        ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-41 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-UserDefined1    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${63001}    uint32_3    fixed        ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-41 =
Ieee2030.5-DirectClient-opModHFRTMustTrip-UserDefined2    ${db_defaultcontrol_OpModHFRTMustTrip}    ${config_defaultcontrol_OpModHFRTMustTrip}    ${63001}    int64    fixed        ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-41 =

#################################################################################################################################################################################################################################################
##################################OpModHFRTMayTrip############################################################################################################################################################################################

Ieee2030.5-DirectClient-opModHFRTMayTrip-EnableControl    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    ModEna    fixed        ${0}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-15 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-NumberOfCurvePoints    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    ActPt      repeating    ${0}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-16 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-OpenLoopTms        ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    RmpTms    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-17 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-RampDecTms         ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    RmpDecTmm      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-18 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-RampIncTms        ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    RmpIncTmm      repeating    ${0}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-19 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-RampPT1Tms        ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    RmpTms     repeating    ${0}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-20 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataFrequency1    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    VAr1       repeating    ${0}           ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-21 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataTime1    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    V1      repeating    ${0}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-22 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataFrequency2    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    VAr2       repeating    ${0}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-23 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataTime2    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    V2      repeating    ${0}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-24 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataFrequency3    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    VAr3       repeating    ${0}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-25 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataTime3    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    V3     repeating    ${0}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-26 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataFrequency4    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    VAr4       repeating    ${0}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-27 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataTime4    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    V4     repeating    ${0}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-28 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataFrequency5    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    VAr5       repeating    ${0}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-29 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataTime5    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    V5     repeating    ${0}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-30 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataFrequency6    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    VAr6       repeating    ${0}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-31 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataTime6    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    V6     repeating    ${0}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-32 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataFrequency7    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    VAr7       repeating    ${0}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-33 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataTime7    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    V7     repeating    ${0}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-34 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataFrequency8    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    VAr8       repeating    ${0}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-35 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataTime8    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    V8     repeating    ${0}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-36 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataFrequency9    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    VAr9       repeating    ${0}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-37 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataTime9    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    V9     repeating    ${0}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-38 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataFrequency10    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    VAr10      repeating    ${0}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-39 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-CurveDataTime10    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    V10      repeating    ${0}        ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-40 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-ActiveCurveIndex    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${126}    ActCrv    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-41 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-RampTms    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${63001}    int32_3    fixed        ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-41 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-UserDefined1    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${63001}    uint32_3    fixed        ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-41 =
Ieee2030.5-DirectClient-opModHFRTMayTrip-UserDefined2    ${db_defaultcontrol_OpModHFRTMayTrip}    ${config_defaultcontrol_OpModHFRTMayTrip}    ${63001}    int64    fixed        ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-41 =

##################################################################################################################################################################################################################################################
########################opModFreqDroop##########################################################################################################################################################################################################

Ieee2030.5-DirectClient-opModFreqDroop-dBOF    ${db_defaultcontrol_opModFreqDroop}    ${config_defaultcontrol_opModFreqdroop}    ${711}   DbOf    repeating    ${1}    ${12}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-42 =
Ieee2030.5-DirectClient-opModFreqDroop-dBUF    ${db_defaultcontrol_opModFreqDroop}    ${config_defaultcontrol_opModFreqdroop}    ${711}   DbUf    repeating    ${1}    ${50}    ${FALSE}   ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-43 =
Ieee2030.5-DirectClient-opModFreqDroop-kOF    ${db_defaultcontrol_opModFreqDroop}    ${config_defaultcontrol_opModFreqdroop}    ${711}    KOf    repeating    ${1}    ${60}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-44 =
Ieee2030.5-DirectClient-opModFreqDroop-kUF    ${db_defaultcontrol_opModFreqDroop}    ${config_defaultcontrol_opModFreqdroop}    ${711}    KUf    repeating    ${1}    ${40}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-45 =
Ieee2030.5-DirectClient-opModFreqDroop-openLoopTms    ${db_defaultcontrol_opModFreqDroop}    ${config_defaultcontrol_opModFreqdroop}    ${711}    RspTms    repeating    ${1}    ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-46 =
Ieee2030.5-DirectClient-opModFreqDroop-EnableControl    ${db_defaultcontrol_opModFreqDroop}    ${config_defaultcontrol_opModFreqdroop}    ${711}    Ena    fixed    ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-46 =
Ieee2030.5-DirectClient-opModFreqDroop-ActiveCurveIndex    ${db_defaultcontrol_opModFreqDroop}    ${config_defaultcontrol_opModFreqdroop}    ${711}    AdptCtlReq    fixed    ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-46 =
Ieee2030.5-DirectClient-opModFreqDroop-RampTms    ${db_defaultcontrol_opModFreqDroop}    ${config_defaultcontrol_opModFreqdroop}    ${63001}   int16_4     fixed    ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-46 =
Ieee2030.5-DirectClient-opModFreqDroop-UserDefined1    ${db_defaultcontrol_opModFreqDroop}    ${config_defaultcontrol_opModFreqdroop}    ${63001}   uint16_4     fixed    ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-46 =
Ieee2030.5-DirectClient-opModFreqDroop-UserDefined2    ${db_defaultcontrol_opModFreqDroop}    ${config_defaultcontrol_opModFreqdroop}    ${63001}   int32_3     fixed    ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-46 =
    
##################################################################################################################################################################################################################################################
#########################opModVoltVar###########################################################################################################################################################################################################

Ieee2030.5-DirectClient-opModVoltVar-EnableControl               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    ModEna    fixed        ${0}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-47 =
Ieee2030.5-DirectClient-opModVoltVar-NumberOfCurvePoints               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    ActPt      repeating    ${0}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-48 =
Ieee2030.5-DirectClient-opModVoltVar-OpenLoopTms               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    RmpTms    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-49 =
Ieee2030.5-DirectClient-opModVoltVar-RampDecTms               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    RmpDecTmm      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-50 =
Ieee2030.5-DirectClient-opModVoltVar-RampIncTms               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    RmpIncTmm      repeating    ${0}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-51 =
Ieee2030.5-DirectClient-opModVoltVar-RampPT1Tms               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    RmpTms     repeating    ${0}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-52 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataReactivePower1               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    VAr1       repeating    ${0}           ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-53 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataVoltage1               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    V1      repeating    ${0}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-54 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataReactivePower2               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    VAr2       repeating    ${0}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-55 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataVoltage2               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    V2      repeating    ${0}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-56 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataReactivePower3               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    VAr3       repeating    ${0}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-57 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataVoltage3               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    V3     repeating    ${0}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-58 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataReactivePower4               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    VAr4       repeating    ${0}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-59 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataVoltage4               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    V4     repeating    ${0}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-60 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataReactivePower5               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    VAr5       repeating    ${0}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-61 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataVoltage5               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    V5     repeating    ${0}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-62 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataReactivePower6               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    VAr6       repeating    ${0}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-63 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataVoltage6               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    V6     repeating    ${0}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-64 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataReactivePower7               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    VAr7       repeating    ${0}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-65 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataVoltage7               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    V7     repeating    ${0}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-66 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataReactivePower8               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    VAr8       repeating    ${0}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-67 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataVoltage8               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    V8     repeating    ${0}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-68 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataReactivePower9               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    VAr9       repeating    ${0}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-69 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataVoltage9               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    V9     repeating    ${0}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-70 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataReactivePower10               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    VAr10      repeating    ${0}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-71 =
Ieee2030.5-DirectClient-opModVoltVar-CurveDataVoltage10               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    V10      repeating    ${0}        ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-72 =
Ieee2030.5-DirectClient-opModVoltVar-ReactivePowerReference               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    DeptRef      repeating    ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-73 =
Ieee2030.5-DirectClient-opModVoltVar-ActiveCurveIndex               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${126}    ActCrv    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-74 =
Ieee2030.5-DirectClient-opModVoltVar-RampTms               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${63001}    int32_3    fixed        ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-74 =
Ieee2030.5-DirectClient-opModVoltVar-UserDefined1               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${63001}    uint32_3    fixed        ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-74 =
Ieee2030.5-DirectClient-opModVoltVar-UserDefined2               ${db_defaultcontrol_opModVoltVar}    ${config_defaultcontrol_opModVoltVar}    ${63001}    int64    fixed        ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-74 =

##################################################################################################################################################################################################################################################
############################opModVoltWatt####################################################################################################################################################################################################

Ieee2030.5-DirectClient-opModVoltWatt-EnableControl    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    ModEna    fixed        ${0}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-75 =
Ieee2030.5-DirectClient-opModVoltWatt-NumberOfCurvePoints    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    ActPt      repeating    ${0}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-76 =
Ieee2030.5-DirectClient-opModVoltWatt-OpenLoopTms    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    RmpTms    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-77 =
Ieee2030.5-DirectClient-opModVoltWatt-RampDecTms    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    RmpDecTmm      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-78 =
Ieee2030.5-DirectClient-opModVoltWatt-RampIncTms    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    RmpIncTmm      repeating    ${0}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-79 =
Ieee2030.5-DirectClient-opModVoltWatt-RampPT1Tms    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    RmpTms     repeating    ${0}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-80 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataActivePower1    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    VAr1       repeating    ${0}           ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-81 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataVoltage1    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    V1      repeating    ${0}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-82 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataActivePower2    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    VAr2       repeating    ${0}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-83 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataVoltage2    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    V2      repeating    ${0}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-84 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataActivePower3    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    VAr3       repeating    ${0}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-85 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataVoltage3    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    V3     repeating    ${0}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-86 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataActivePower4    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    VAr4       repeating    ${0}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-87 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataVoltage4    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    V4     repeating    ${0}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-88 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataActivePower5    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    VAr5       repeating    ${0}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-89 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataVoltage5    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    V5     repeating    ${0}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-90 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataActivePower6    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    VAr6       repeating    ${0}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-91 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataVoltage6    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    V6     repeating    ${0}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-92 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataActivePower7    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    VAr7       repeating    ${0}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-93 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataVoltage7    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    V7     repeating    ${0}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-94 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataActivePower8    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    VAr8       repeating    ${0}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-95 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataVoltage8    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    V8     repeating    ${0}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-96 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataActivePower9    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    VAr9       repeating    ${0}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-97 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataVoltage9    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    V9     repeating    ${0}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-98 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataActivePower10    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    VAr10      repeating    ${0}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-99 =
Ieee2030.5-DirectClient-opModVoltWatt-CurveDataVoltage10    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    V10      repeating    ${0}        ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-100 =
Ieee2030.5-DirectClient-opModVoltWatt-ActivePowerReference    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    DeptRef      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-101 =
Ieee2030.5-DirectClient-opModVoltWatt-ActiveCurveIndex    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${126}    ActCrv    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-102 =
Ieee2030.5-DirectClient-opModVoltWatt-RampTms    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${63001}    int32_3    fixed        ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-102 =
Ieee2030.5-DirectClient-opModVoltWatt-UserDefined1    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${63001}    uint32_3    fixed        ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-102 =
Ieee2030.5-DirectClient-opModVoltWatt-UserDefined2    ${db_defaultcontrol_opModVoltWatt}    ${config_defaultcontrol_opModVoltWatt}    ${63001}    int64    fixed        ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-102 =

##################################################################################################################################################################################################################################################
############################opModWattPF#####################################################################################################################################################################################################

Ieee2030.5-DirectClient-opModWattPF-EnableControl     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    ModEna    fixed        ${0}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-103 =
Ieee2030.5-DirectClient-opModWattPF-NumberOfCurvePoints     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    ActPt      repeating    ${0}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-104 =
Ieee2030.5-DirectClient-opModWattPF-OpenLoopTms     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    RmpTms    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-105 =
Ieee2030.5-DirectClient-opModWattPF-RampDecTms     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    RmpDecTmm      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-106 =
Ieee2030.5-DirectClient-opModWattPF-RampIncTms     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    RmpIncTmm      repeating    ${0}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-107 =
Ieee2030.5-DirectClient-opModWattPF-RampPT1Tms     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    RmpTms     repeating    ${0}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-108 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataActivePower1     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    VAr1       repeating    ${0}        ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-109 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataPF1     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    V1      repeating    ${0}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-110 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataActivePower2     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    VAr2       repeating    ${0}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-111 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataPF2     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    V2      repeating    ${0}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-112 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataActivePower3     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    VAr3       repeating    ${0}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-113 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataPF3     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    V3     repeating    ${0}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-114 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataActivePower4     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    VAr4       repeating    ${0}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-115 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataPF4     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    V4     repeating    ${0}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-116 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataActivePower5     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    VAr5       repeating    ${0}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-117 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataPF5     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    V5     repeating    ${0}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-118 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataActivePower6     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    VAr6       repeating    ${0}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-119 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataPF6     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    V6     repeating    ${0}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-120 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataActivePower7     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    VAr7       repeating    ${0}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-121 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataPF7     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    V7     repeating    ${0}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-122 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataActivePower8     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    VAr8       repeating    ${0}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-123 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataPF8     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    V8     repeating    ${0}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-124 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataActivePower9     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    VAr9       repeating    ${0}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-125 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataPF9     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    V9     repeating    ${0}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-126 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataActivePower10     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    VAr10      repeating    ${0}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-127 =
Ieee2030.5-DirectClient-opModWattPF-CurveDataPF10     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    V10      repeating    ${0}        ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-128 =
Ieee2030.5-DirectClient-opModWattPF-ActiveCurveIndex     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${126}    ActCrv    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-129 =
Ieee2030.5-DirectClient-opModWattPF-RampTms     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${63001}    int32_3    fixed        ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-129 =
Ieee2030.5-DirectClient-opModWattPF-UserDefined1     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${63001}    uint32_3    fixed        ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-129 =
Ieee2030.5-DirectClient-opModWattPF-UserDefined2     ${db_defaultcontrol_opModWattPF}    ${config_defaultcontrol_opModWattPF}    ${63001}    int64    fixed        ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-129 =

##################################################################################################################################################################################################################################################
#######################opModWattVar#############################################################################################################################################################################################################

Ieee2030.5-DirectClient-opModWattVar-EnableControl    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    ModEna    fixed        ${0}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-130 =
Ieee2030.5-DirectClient-opModWattVar-NumberOfCurvePoints    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    ActPt      repeating    ${0}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-131 =
Ieee2030.5-DirectClient-opModWattVar-OpenLoopTms    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    RmpTms    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-132 =
Ieee2030.5-DirectClient-opModWattVar-RampDecTms    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    RmpDecTmm      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-133 =
Ieee2030.5-DirectClient-opModWattVar-RampIncTms    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    RmpIncTmm      repeating    ${0}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-134 =
Ieee2030.5-DirectClient-opModWattVar-RampPT1Tms    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    RmpTms     repeating    ${0}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-135 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataReactivePower1    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    VAr1       repeating    ${0}        ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-136 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataActivePower1    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    V1      repeating    ${0}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-137 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataReactivePower2    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    VAr2       repeating    ${0}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-138 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataActivePower2    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    V2      repeating    ${0}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-139 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataReactivePower3    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    VAr3       repeating    ${0}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-140 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataActivePower3    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    V3     repeating    ${0}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-141 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataReactivePower4    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    VAr4       repeating    ${0}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-142 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataActivePower4    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    V4     repeating    ${0}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-143 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataReactivePower5    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    VAr5       repeating    ${0}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-144 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataActivePower5    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    V5     repeating    ${0}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-145 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataReactivePower6    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    VAr6       repeating    ${0}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-146 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataActivePower6    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    V6     repeating    ${0}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-147 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataReactivePower7    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    VAr7       repeating    ${0}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-148 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataActivePower7    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    V7     repeating    ${0}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-149 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataReactivePower8    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    VAr8       repeating    ${0}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-150 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataActivePower8    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    V8     repeating    ${0}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-151 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataReactivePower9    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    VAr9       repeating    ${0}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-152 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataActivePower9    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    V9     repeating    ${0}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-153 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataReactivePower10    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    VAr10      repeating    ${0}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-154 =
Ieee2030.5-DirectClient-opModWattVar-CurveDataActivePower10    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    V10      repeating    ${0}        ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-155 =
Ieee2030.5-DirectClient-opModWattVar-ActiveCurveIndex    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${126}    ActCrv    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-156 =
Ieee2030.5-DirectClient-opModWattVar-RampTms    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${63001}    int32_3    fixed        ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-156 =
Ieee2030.5-DirectClient-opModWattVar-UserDefined1    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${63001}    uint32_3    fixed        ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-156 =
Ieee2030.5-DirectClient-opModWattVar-UserDefined2    ${db_defaultcontrol_opModWattVar}    ${config_defaultcontrol_opModWattVar}    ${63001}    int64    fixed        ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-156 =

##################################################################################################################################################################################################################################################
#####################opModLFRTMustTrip###########################################################################################################################################################################################################

Ieee2030.5-DirectClient-opModLFRTMustTrip-EnableControl    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    ModEna    fixed        ${0}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-157 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-NumberOfCurvePoints    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    ActPt      repeating    ${0}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-158 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-OpenLoopTms    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    RmpTms    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-159 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-RampDecTms    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    RmpDecTmm      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-160 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-RampIncTms    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    RmpIncTmm      repeating    ${0}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-161 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-RampPT1Tms    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    RmpTms     repeating    ${0}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-162 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataFrequency1    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    VAr1       repeating    ${0}           ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-163 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataTime1    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    V1      repeating    ${0}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-164 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataFrequency2    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    VAr2       repeating    ${0}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-165 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataTime2    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    V2      repeating    ${0}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-166 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataFrequency3    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    VAr3       repeating    ${0}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-167 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataTime3    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    V3     repeating    ${0}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-168 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataFrequency4    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    VAr4       repeating    ${0}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-169 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataTime4    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    V4     repeating    ${0}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-170 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataFrequency5    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    VAr5       repeating    ${0}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-171 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataTime5    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    V5     repeating    ${0}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-172 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataFrequency6    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    VAr6       repeating    ${0}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-173 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataTime6    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    V6     repeating    ${0}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-174 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataFrequency7    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    VAr7       repeating    ${0}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-175 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataTime7    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    V7     repeating    ${0}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-176 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataFrequency8    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    VAr8       repeating    ${0}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-177 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataTime8    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    V8     repeating    ${0}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-178 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataFrequency9    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    VAr9       repeating    ${0}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-179 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataTime9    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    V9     repeating    ${0}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-180 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataFrequency10    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    VAr10      repeating    ${0}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-181 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-CurveDataTime10    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    V10      repeating    ${0}        ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-182 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-ActiveCurveIndex    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${126}    ActCrv    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-183 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-RampTms    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${63001}    int32_3    fixed        ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-183 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-UserDefined1    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${63001}    uint32_3    fixed        ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-183 =
Ieee2030.5-DirectClient-opModLFRTMustTrip-UserDefined2    ${db_defaultcontrol_opModLFRTMustTrip}    ${config_defaultcontrol_opModLFRTMustTrip}    ${63001}    int64    fixed        ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-183 =

################################################################################################################################################################################################################################################
#####################opModLFRTMayTrip###########################################################################################################################################################################################################

Ieee2030.5-DirectClient-opModLFRTMayTrip-EnableControl    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    ModEna    fixed        ${0}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-157 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-NumberOfCurvePoints    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    ActPt      repeating    ${0}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-158 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-OpenLoopTms    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    RmpTms    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-159 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-RampDecTms    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    RmpDecTmm      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-160 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-RampIncTms    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    RmpIncTmm      repeating    ${0}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-161 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-RampPT1Tms    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    RmpTms     repeating    ${0}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-162 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataFrequency1    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    VAr1       repeating    ${0}           ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-163 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataTime1    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    V1      repeating    ${0}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-164 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataFrequency2    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    VAr2       repeating    ${0}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-165 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataTime2    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    V2      repeating    ${0}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-166 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataFrequency3    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    VAr3       repeating    ${0}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-167 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataTime3    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    V3     repeating    ${0}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-168 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataFrequency4    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    VAr4       repeating    ${0}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-169 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataTime4    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    V4     repeating    ${0}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-170 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataFrequency5    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    VAr5       repeating    ${0}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-171 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataTime5    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    V5     repeating    ${0}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-172 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataFrequency6    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    VAr6       repeating    ${0}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-173 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataTime6    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    V6     repeating    ${0}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-174 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataFrequency7    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    VAr7       repeating    ${0}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-175 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataTime7    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    V7     repeating    ${0}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-176 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataFrequency8    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    VAr8       repeating    ${0}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-177 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataTime8    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    V8     repeating    ${0}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-178 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataFrequency9    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    VAr9       repeating    ${0}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-179 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataTime9    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    V9     repeating    ${0}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-180 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataFrequency10    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    VAr10      repeating    ${0}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-181 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-CurveDataTime10    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    V10      repeating    ${0}        ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-182 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-ActiveCurveIndex    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${126}    ActCrv    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-183 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-RampTms    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${63001}    int32_3    fixed        ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-183 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-UserDefined1    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${63001}    uint32_3    fixed        ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-183 =
Ieee2030.5-DirectClient-opModLFRTMayTrip-UserDefined2    ${db_defaultcontrol_opModLFRTMayTrip}    ${config_defaultcontrol_opModLFRTMayTrip}    ${63001}    int64    fixed        ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-183 =

################################################################################################################################################################################################################################################
######################opModHVRTMustTrip########################################################################################################################################################################################################

Ieee2030.5-DirectClient-opModHVRTMustTrip-EnableControl    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    ModEna    fixed        ${0}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-184 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-NumberOfCurvePoints    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    ActPt      repeating    ${0}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-185 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-OpenLoopTms    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    RmpTms    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-186 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-RampDecTms    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    RmpDecTmm      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-187 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-RampIncTms    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    RmpIncTmm      repeating    ${0}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-188 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-RampPT1Tms    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    RmpTms     repeating    ${0}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-189 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataVoltage1    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    VAr1       repeating    ${0}           ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-190 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataTime1    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    V1      repeating    ${0}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-191 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataVoltage2    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    VAr2       repeating    ${0}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-192 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataTime2    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    V2      repeating    ${0}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-193 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataVoltage3    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    VAr3       repeating    ${0}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-194 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataTime3    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    V3     repeating    ${0}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-195 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataVoltage4    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    VAr4       repeating    ${0}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-196 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataTime4    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    V4     repeating    ${0}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-197 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataVoltage5    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    VAr5       repeating    ${0}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-198 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataTime5    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    V5     repeating    ${0}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-199 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataVoltage6    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    VAr6       repeating    ${0}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-200 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataTime6    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    V6     repeating    ${0}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-201 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataVoltage7    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    VAr7       repeating    ${0}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-202 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataTime7    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    V7     repeating    ${0}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-203 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataVoltage8    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    VAr8       repeating    ${0}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-204 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataTime8    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    V8     repeating    ${0}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-205 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataVoltage9    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    VAr9       repeating    ${0}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-206 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataTime9    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    V9     repeating    ${0}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-207 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataVoltage10    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    VAr10      repeating    ${0}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-208 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-CurveDataTime10    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    V10      repeating    ${0}        ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-209 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-ActiveCurveIndex    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${126}    ActCrv    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-210 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-RampTms    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${63001}    int32_3    fixed        ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-210 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-UserDefined1    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${63001}    uint32_3    fixed        ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-210 =
Ieee2030.5-DirectClient-opModHVRTMustTrip-UserDefined2    ${db_defaultcontrol_opModHVRTMustTrip}    ${config_defaultcontrol_opModHVRTMustTrip}    ${63001}    int64    fixed        ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-210 =

##################################################################################################################################################################################################################################################
######################opModHVRTMayTrip########################################################################################################################################################################################################

Ieee2030.5-DirectClient-opModHVRTMayTrip-EnableControl    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    ModEna    fixed        ${0}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-184 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-NumberOfCurvePoints    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    ActPt      repeating    ${0}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-185 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-OpenLoopTms    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    RmpTms    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-186 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-RampDecTms    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    RmpDecTmm      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-187 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-RampIncTms    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    RmpIncTmm      repeating    ${0}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-188 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-RampPT1Tms    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    RmpTms     repeating    ${0}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-189 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataVoltage1    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    VAr1       repeating    ${0}           ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-190 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataTime1    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    V1      repeating    ${0}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-191 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataVoltage2    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    VAr2       repeating    ${0}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-192 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataTime2    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    V2      repeating    ${0}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-193 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataVoltage3    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    VAr3       repeating    ${0}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-194 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataTime3    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    V3     repeating    ${0}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-195 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataVoltage4    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    VAr4       repeating    ${0}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-196 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataTime4    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    V4     repeating    ${0}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-197 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataVoltage5    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    VAr5       repeating    ${0}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-198 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataTime5    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    V5     repeating    ${0}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-199 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataVoltage6    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    VAr6       repeating    ${0}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-200 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataTime6    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    V6     repeating    ${0}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-201 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataVoltage7    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    VAr7       repeating    ${0}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-202 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataTime7    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    V7     repeating    ${0}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-203 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataVoltage8    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    VAr8       repeating    ${0}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-204 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataTime8    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    V8     repeating    ${0}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-205 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataVoltage9    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    VAr9       repeating    ${0}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-206 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataTime9    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    V9     repeating    ${0}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-207 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataVoltage10    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    VAr10      repeating    ${0}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-208 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-CurveDataTime10    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    V10      repeating    ${0}        ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-209 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-ActiveCurveIndex    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${126}    ActCrv    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-210 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-RampTms    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${63001}    int32_3    fixed        ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-210 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-UserDefined1    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${63001}    uint32_3    fixed        ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-210 =
Ieee2030.5-DirectClient-opModHVRTMayTrip-UserDefined2    ${db_defaultcontrol_opModHVRTMayTrip}    ${config_defaultcontrol_opModHVRTMayTrip}    ${63001}    int64    fixed        ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-210 =

##################################################################################################################################################################################################################################################
########################opModHVRTMomentaryCessation###############################################################################################################################################################################################

Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-EnableControl    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    ModEna    fixed        ${0}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-211 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-NumberOfCurvePoints    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    ActPt      repeating    ${0}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-212 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-OpenLoopTms    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    RmpTms    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-213 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-RampDecTms    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    RmpDecTmm      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-214 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-RampIncTms    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    RmpIncTmm      repeating    ${0}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-215 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-RampPT1Tms    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    RmpTms     repeating    ${0}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-216 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataVoltage1    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    VAr1       repeating    ${0}           ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-217 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataTime1    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    V1      repeating    ${0}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-218 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataVoltage2    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    VAr2       repeating    ${0}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-219 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataTime2    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    V2      repeating    ${0}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-220 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataVoltage3    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    VAr3       repeating    ${0}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-221 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataTime3    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    V3     repeating    ${0}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-222 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataVoltage4    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    VAr4       repeating    ${0}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-223 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataTime4    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    V4     repeating    ${0}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-224 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataVoltage5    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    VAr5       repeating    ${0}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-225 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataTime5    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    V5     repeating    ${0}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-226 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataVoltage6    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    VAr6       repeating    ${0}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-227 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataTime6    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    V6     repeating    ${0}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-228 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataVoltage7    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    VAr7       repeating    ${0}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-229 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataTime7    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    V7     repeating    ${0}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-230 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataVoltage8    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    VAr8       repeating    ${0}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-231 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataTime8    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    V8     repeating    ${0}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-232 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataVoltage9    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    VAr9       repeating    ${0}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-233 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataTime9    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    V9     repeating    ${0}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-234 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataVoltage10    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    VAr10      repeating    ${0}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-235 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-CurveDataTime10    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    V10      repeating    ${0}        ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-236 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-ActiveCurveIndex    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${126}    ActCrv    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-237 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-RampTms    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${63001}    int32_3    fixed        ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-237 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-UserDefined1    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${63001}    uint32_3    fixed        ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-237 =
Ieee2030.5-DirectClient-opModHVRTMomentaryCessation-UserDefined2    ${db_defaultcontrol_opModHVRTMomentaryCessation}    ${config_defaultcontrol_opModHVRTMomentaryCessation}    ${63001}    int64    fixed        ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-237 =

##################################################################################################################################################################################################################################################
########################opModLVRTMustTrip#########################################################################################################################################################################################################

Ieee2030.5-DirectClient-opModLVRTMustTrip-EnableControl    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    ModEna    fixed        ${0}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-238 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-NumberOfCurvePoints    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    ActPt      repeating    ${0}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-239 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-OpenLoopTms    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    RmpTms    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-240 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-RampDecTms    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    RmpDecTmm      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-241 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-RampIncTms    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    RmpIncTmm      repeating    ${0}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-242 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-RampPT1Tms    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    RmpTms     repeating    ${0}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-243 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataVoltage1    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    VAr1       repeating    ${0}           ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-244 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataTime1    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    V1      repeating    ${0}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-245 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataVoltage2    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    VAr2       repeating    ${0}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-246 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataTime2    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    V2      repeating    ${0}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-247 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataVoltage3    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    VAr3       repeating    ${0}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-248 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataTime3    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    V3     repeating    ${0}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-249 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataVoltage4    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    VAr4       repeating    ${0}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-250 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataTime4    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    V4     repeating    ${0}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-251 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataVoltage5    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    VAr5       repeating    ${0}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-252 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataTime5    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    V5     repeating    ${0}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-253 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataVoltage6    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    VAr6       repeating    ${0}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-254 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataTime6    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    V6     repeating    ${0}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-255 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataVoltage7    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    VAr7       repeating    ${0}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-256 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataTime7    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    V7     repeating    ${0}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-257 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataVoltage8    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    VAr8       repeating    ${0}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-258 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataTime8    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    V8     repeating    ${0}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-259 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataVoltage9    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    VAr9       repeating    ${0}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-260 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataTime9    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    V9     repeating    ${0}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-261 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataVoltage10    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    VAr10      repeating    ${0}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-262 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-CurveDataTime10    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    V10      repeating    ${0}        ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-263 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-ActiveCurveIndex    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${126}    ActCrv    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-264 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-RampTms    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${63001}    int32_3    fixed        ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-264 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-UserDefined1    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${63001}    uint32_3    fixed        ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-264 =
Ieee2030.5-DirectClient-opModLVRTMustTrip-UserDefined2    ${db_defaultcontrol_opModLVRTMustTrip}    ${config_defaultcontrol_opModLVRTMustTrip}    ${63001}    int64    fixed        ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-264 =

##################################################################################################################################################################################################################################################
########################opModLVRTMayTrip#########################################################################################################################################################################################################

Ieee2030.5-DirectClient-opModLVRTMayTrip-EnableControl    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    ModEna    fixed        ${0}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-335 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-NumberOfCurvePoints    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    ActPt      repeating    ${0}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-336 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-OpenLoopTms    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    RmpTms    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-337 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-RampDecTms    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    RmpDecTmm      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-338 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-RampIncTms    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    RmpIncTmm      repeating    ${0}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-339 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-RampPT1Tms    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    RmpTms     repeating    ${0}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-340 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataVoltage1    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    VAr1       repeating    ${0}           ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-341 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataTime1    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    V1      repeating    ${0}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-342 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataVoltage2    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    VAr2       repeating    ${0}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-343 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataTime2    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    V2      repeating    ${0}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-344 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataVoltage3    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    VAr3       repeating    ${0}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-345 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataTime3    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    V3     repeating    ${0}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-346 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataVoltage4    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    VAr4       repeating    ${0}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-347 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataTime4    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    V4     repeating    ${0}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-348 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataVoltage5    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    VAr5       repeating    ${0}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-349 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataTime5    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    V5     repeating    ${0}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-350 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataVoltage6    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    VAr6       repeating    ${0}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-351 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataTime6    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    V6     repeating    ${0}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-352 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataVoltage7    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    VAr7       repeating    ${0}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-353 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataTime7    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    V7     repeating    ${0}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-354 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataVoltage8    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    VAr8       repeating    ${0}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-355 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataTime8    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    V8     repeating    ${0}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-356 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataVoltage9    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    VAr9       repeating    ${0}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-357 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataTime9    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    V9     repeating    ${0}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-358 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataVoltage10    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    VAr10      repeating    ${0}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-359 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-CurveDataTime10    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    V10      repeating    ${0}        ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-360 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-ActiveCurveIndex    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${126}    ActCrv    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-361 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-RampTms    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${63001}    int32_3    fixed        ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-361 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-UserDefined1    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${63001}    uint32_3    fixed        ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-361 =
Ieee2030.5-DirectClient-opModLVRTMayTrip-UserDefined2    ${db_defaultcontrol_opModLVRTMayTrip}    ${config_defaultcontrol_opModLVRTMayTrip}    ${63001}    int64    fixed        ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-361 =

##################################################################################################################################################################################################################################################
########################opModLVRTMomentaryCessation##############################################################################################################################################################################################

Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-EnableControl    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    ModEna    fixed        ${0}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-265 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-NumberOfCurvePoints    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    ActPt      repeating    ${0}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-266 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-OpenLoopTms    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    RmpTms    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-267 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-RampDecTms    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    RmpDecTmm      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-268 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-RampIncTms    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    RmpIncTmm      repeating    ${0}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-269 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-RampPT1Tms    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    RmpTms     repeating    ${0}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-270 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataVoltage1    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    VAr1       repeating    ${0}           ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-271 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataTime1    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    V1      repeating    ${0}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-272 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataVoltage2    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    VAr2       repeating    ${0}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-273 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataTime2    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    V2      repeating    ${0}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-274 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataVoltage3    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    VAr3       repeating    ${0}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-275 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataTime3    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    V3     repeating    ${0}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-276 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataVoltage4    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    VAr4       repeating    ${0}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-277 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataTime4    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    V4     repeating    ${0}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-278 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataVoltage5    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    VAr5       repeating    ${0}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-279 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataTime5    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    V5     repeating    ${0}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-280 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataVoltage6    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    VAr6       repeating    ${0}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-281 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataTime6    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    V6     repeating    ${0}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-282 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataVoltage7    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    VAr7       repeating    ${0}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-283 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataTime7    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    V7     repeating    ${0}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-284 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataVoltage8    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    VAr8       repeating    ${0}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-285 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataTime8    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    V8     repeating    ${0}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-286 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataVoltage9    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    VAr9       repeating    ${0}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-287 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataTime9    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    V9     repeating    ${0}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-288 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataVoltage10    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    VAr10      repeating    ${0}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-289 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-CurveDataTime10    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    V10      repeating    ${0}        ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-290 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-ActiveCurveIndex    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${126}    ActCrv    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-291 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-RampTms    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${63001}    int32_3    fixed        ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-291 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-UserDefined1    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${63001}    uint32_3    fixed        ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-291 =
Ieee2030.5-DirectClient-opModLVRTMomentaryCessation-UserDefined2    ${db_defaultcontrol_opModLVRTMomentaryCessation}    ${config_defaultcontrol_opModLVRTMomentaryCessation}    ${63001}    int64    fixed        ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-291 =

##################################################################################################################################################################################################################################################
########################opModFreqWatt############################################################################################################################################################################################################

Ieee2030.5-DirectClient-opModFreqWatt-EnableControl    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    ModEna    fixed        ${0}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-292 =
Ieee2030.5-DirectClient-opModFreqWatt-NumberOfCurvePoints    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    ActPt      repeating    ${0}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-293 =
Ieee2030.5-DirectClient-opModFreqWatt-OpenLoopTms    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    RmpTms    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-294 =
Ieee2030.5-DirectClient-opModFreqWatt-RampDecTms    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    RmpDecTmm      repeating    ${0}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-295 =
Ieee2030.5-DirectClient-opModFreqWatt-RampIncTms    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    RmpIncTmm      repeating    ${0}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-296 =
Ieee2030.5-DirectClient-opModFreqWatt-RampPT1Tms    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    RmpTms     repeating    ${0}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-297 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataActivePower1    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    VAr1       repeating    ${0}           ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-298 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataFrequency1    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    V1      repeating    ${0}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-299 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataActivePower2    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    VAr2       repeating    ${0}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-300 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataFrequency2    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    V2      repeating    ${0}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-301 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataActivePower3    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    VAr3       repeating    ${0}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-302 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataFrequency3    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    V3     repeating    ${0}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-303 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataActivePower4    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    VAr4       repeating    ${0}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-304 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataFrequency4    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    V4     repeating    ${0}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-305 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataActivePower5    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    VAr5       repeating    ${0}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-306 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataFrequency5    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    V5     repeating    ${0}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-307 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataActivePower6    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    VAr6       repeating    ${0}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-308 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataFrequency6    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    V6     repeating    ${0}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-309 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataActivePower7    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    VAr7       repeating    ${0}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-310 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataFrequency7    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    V7     repeating    ${0}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-311 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataActivePower8    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    VAr8       repeating    ${0}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-312 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataFrequency8    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    V8     repeating    ${0}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-313 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataActivePower9    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    VAr9       repeating    ${0}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-314 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataFrequency9    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    V9     repeating    ${0}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-315 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataActivePower10    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    VAr10      repeating    ${0}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-316 =
Ieee2030.5-DirectClient-opModFreqWatt-CurveDataFrequency10    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    V10      repeating    ${0}        ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-317 =
Ieee2030.5-DirectClient-opModFreqWatt-ActiveCurveIndex    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${126}    ActCrv    fixed        ${0}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-318 =
Ieee2030.5-DirectClient-opModFreqWatt-RampTms    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${63001}    int32_3    fixed        ${0}    ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-318 =
Ieee2030.5-DirectClient-opModFreqWatt-UserDefined1    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${63001}    uint32_3    fixed        ${0}    ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-318 =
Ieee2030.5-DirectClient-opModFreqWatt-UserDefined2    ${db_defaultcontrol_opModFreqWatt}    ${config_defaultcontrol_opModFreqWatt}    ${63001}    int64    fixed        ${0}    ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-318 =

##################################################################################################################################################################################################################################################
##################################opModMaxLimW############################################################################################################################################################################################

Ieee2030.5-DirectClient-opModMaxLimW-ActivePower    ${db_defaultcontrol_opModMaxLimW}    ${config_defaultcontrol_opModMaxLimW}    ${63001}    uint16_11     repeating       ${1}     ${104}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-319 =
Ieee2030.5-DirectClient-opModMaxLimW-EnableControl    ${db_defaultcontrol_opModMaxLimW}    ${config_defaultcontrol_opModMaxLimW}    ${63001}    uint16_11     repeating       ${2}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-320 =
Ieee2030.5-DirectClient-opModMaxLimW-RampTms    ${db_defaultcontrol_opModMaxLimW}    ${config_defaultcontrol_opModMaxLimW}    ${63001}    int32_3     fixed       ${0}     ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-320 =
Ieee2030.5-DirectClient-opModMaxLimW-UserDefined1    ${db_defaultcontrol_opModMaxLimW}    ${config_defaultcontrol_opModMaxLimW}    ${63001}    uint32_3     fixed       ${0}     ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-320 =
Ieee2030.5-DirectClient-opModMaxLimW-UserDefined2    ${db_defaultcontrol_opModMaxLimW}    ${config_defaultcontrol_opModMaxLimW}    ${63001}    int64     fixed       ${0}     ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-320 =

########################################################################################################################################################################################################################################
##################################opModTargetVar############################################################################################################################################################################################

Ieee2030.5-DirectClient-opModTargetVar-ActivePower    ${db_defaultcontrol_opModTargetVar}    ${config_defaultcontrol_opModTargetVar}    ${63001}    uint16_11     repeating       ${2}     ${2050}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-321 =
Ieee2030.5-DirectClient-opModTargetVar-EnableControl    ${db_defaultcontrol_opModTargetVar}    ${config_defaultcontrol_opModTargetVar}    ${63001}    int32_3     fixed       ${0}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-322 =
Ieee2030.5-DirectClient-opModTargetVar-RampTms    ${db_defaultcontrol_opModTargetVar}    ${config_defaultcontrol_opModTargetVar}    ${63001}    uint32_3     fixed       ${0}     ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-322 =
Ieee2030.5-DirectClient-opModTargetVar-UserDefined1    ${db_defaultcontrol_opModTargetVar}    ${config_defaultcontrol_opModTargetVar}    ${63001}    int64     fixed       ${0}     ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-322 =
Ieee2030.5-DirectClient-opModTargetVar-UserDefined2    ${db_defaultcontrol_opModTargetVar}    ${config_defaultcontrol_opModTargetVar}    ${63001}    int16_4     fixed       ${0}     ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-322 =

########################################################################################################################################################################################################################################
##################################opModTargetW############################################################################################################################################################################################

Ieee2030.5-DirectClient-opModTargetW-ActivePower    ${db_defaultcontrol_opModTargetW}    ${config_defaultcontrol_opModTargetW}    ${63001}    uint16_11     repeating       ${2}     ${1560}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-323 =
Ieee2030.5-DirectClient-opModTargetW-EnableControl    ${db_defaultcontrol_opModTargetW}    ${config_defaultcontrol_opModTargetW}    ${63001}    int16_4     fixed       ${0}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-324 =
Ieee2030.5-DirectClient-opModTargetW-RampTms    ${db_defaultcontrol_opModTargetW}    ${config_defaultcontrol_opModTargetW}    ${63001}    int32_3     fixed       ${0}     ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-322 =
Ieee2030.5-DirectClient-opModTargetW-UserDefined1    ${db_defaultcontrol_opModTargetW}    ${config_defaultcontrol_opModTargetW}    ${63001}    uint32_3     fixed       ${0}     ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-322 =
Ieee2030.5-DirectClient-opModTargetW-UserDefined2    ${db_defaultcontrol_opModTargetW}    ${config_defaultcontrol_opModTargetW}    ${63001}    int64     fixed       ${0}     ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-322 =

########################################################################################################################################################################################################################################
##################################DefaultControls############################################################################################################################################################################################

Ieee2030.5-DirectClient-DefaultDerControl-setESDelay    ${db_defaultcontrol_defaultControls}    ${config_defaultcontrol_defaultControls}    ${63001}    int32_3     fixed           ${0}     ${10}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-325 =
Ieee2030.5-DirectClient-DefaultDerControl-setESHighFreq    ${db_defaultcontrol_defaultControls}    ${config_defaultcontrol_defaultControls}    ${63001}    uint32      repeating         ${0}     ${20}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-326 =
Ieee2030.5-DirectClient-DefaultDerControl-setESHighVolt    ${db_defaultcontrol_defaultControls}    ${config_defaultcontrol_defaultControls}    ${63001}    int16_4     fixed           ${0}     ${30}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-327 =
Ieee2030.5-DirectClient-DefaultDerControl-setESLowFreq    ${db_defaultcontrol_defaultControls}    ${config_defaultcontrol_defaultControls}    ${63001}    uint32      repeating           ${2}     ${40}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-328 =
Ieee2030.5-DirectClient-DefaultDerControl-setESLowVolt    ${db_defaultcontrol_defaultControls}    ${config_defaultcontrol_defaultControls}    ${63001}    int32       repeating           ${1}     ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-329 =
Ieee2030.5-DirectClient-DefaultDerControl-setESRampTms    ${db_defaultcontrol_defaultControls}    ${config_defaultcontrol_defaultControls}    ${63001}    uint32_3    fixed           ${0}     ${60}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-330 =
Ieee2030.5-DirectClient-DefaultDerControl-setESRandomDelay    ${db_defaultcontrol_defaultControls}    ${config_defaultcontrol_defaultControls}    ${63001}    int16_11    repeating         ${0}     ${70}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-331 =
Ieee2030.5-DirectClient-DefaultDerControl-setGradW    ${db_defaultcontrol_defaultControls}    ${config_defaultcontrol_defaultControls}    ${63001}    int32       repeating           ${2}     ${80}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-332 =
Ieee2030.5-DirectClient-DefaultDerControl-setSoftGradW    ${db_defaultcontrol_defaultControls}    ${config_defaultcontrol_defaultControls}    ${63001}    uint16_4    fixed           ${0}     ${90}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-333 =
Ieee2030.5-DirectClient-DefaultDerControl-USerDefined1    ${db_defaultcontrol_defaultControls}    ${config_defaultcontrol_defaultControls}    ${63001}    int64    fixed           ${0}     ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-333 =
Ieee2030.5-DirectClient-DefaultDerControl-USerDefined2    ${db_defaultcontrol_defaultControls}    ${config_defaultcontrol_defaultControls}    ${63001}    uint16_11    repeating           ${0}     ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-333 =

########################################################################################################################################################################################################################################
##################################rampTms############################################################################################################################################################################################

Ieee2030.5-DirectClient-rampTms-rampTms    ${db_defaultcontrol_rampTms}    ${config_defaultcontrol_rampTms}    ${63001}    uint16_11     repeating       ${1}     ${104}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-334 =
Ieee2030.5-DirectClient-rampTms-EnableControl    ${db_defaultcontrol_rampTms}    ${config_defaultcontrol_rampTms}    ${63001}    int32_3     fixed       ${0}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-334 =
Ieee2030.5-DirectClient-rampTms-UserDefined1    ${db_defaultcontrol_rampTms}    ${config_defaultcontrol_rampTms}    ${63001}    uint32_3     fixed       ${0}     ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-334 =
Ieee2030.5-DirectClient-rampTms-UserDefined2    ${db_defaultcontrol_rampTms}    ${config_defaultcontrol_rampTms}    ${63001}    int64     fixed       ${0}     ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-334 =

########################################################################################################################################################################################################################################

######################################################700 Series Model Test#######################################################################################################################################################################

######################################################703 Model###################################################################################################################################################################################

703 Control OpModEnergize    ${sunspec_703_srv}    ${sunspec_703modelconfig}    ${703}    ES     fixed           ${-1}     ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-362 =
703 Control DefaultDerControl-setESHighVolt    ${sunspec_703_srv}    ${sunspec_703modelconfig}    ${703}    ESVHi     fixed           ${-1}     ${30}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-363 =
703 Control DefaultDerControl-setESLowVolt    ${sunspec_703_srv}    ${sunspec_703modelconfig}    ${703}    ESVLo       fixed           ${-1}     ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-364 =
703 Control DirectClient-DefaultDerControl-setESHighFreq    ${sunspec_703_srv}    ${sunspec_703modelconfig}    ${703}    ESHzHi      fixed         ${-1}     ${20}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-365 =
703 Control DirectClient-DefaultDerControl-setESLowFreq    ${sunspec_703_srv}    ${sunspec_703modelconfig}    ${703}    ESHzLo      fixed           ${-1}     ${40}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-366 =
703 Control DirectClient-DefaultDerControl-setESDelay    ${sunspec_703_srv}    ${sunspec_703modelconfig}    ${703}    ESDlyTms     fixed           ${-1}     ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-367 =
703 Control DirectClient-DefaultDerControl-setESRandomDelay    ${sunspec_703_srv}    ${sunspec_703modelconfig}    ${703}    ESRndTms    fixed         ${-1}     ${70}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-368 =
703 Control DirectClient-DefaultDerControl-setESRampTms    ${sunspec_703_srv}    ${sunspec_703modelconfig}    ${703}    ESRmpTms    fixed           ${-1}     ${60}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-369 =

######################################################704 Model###################################################################################################################################################################################

704 Control OpModFixedPFInjectW-EnableControl     ${sunspec_704_srv}    ${sunspec_704modelconfig}    ${704}    PFWInjEna     fixed       ${-1}     ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-370 =
704 Control OpModFixedPFAbsorbW-EnableControl     ${sunspec_704_srv}    ${sunspec_704modelconfig}    ${704}    PFWAbsEna     fixed       ${-1}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-371 =
704 Control OpModMaxLimW-EnableControl    ${sunspec_704_srv}    ${sunspec_704modelconfig}    ${704}    WMaxLimPctEna     fixed       ${-1}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-372 =
704 Control OpModMaxLimW-ActivePower    ${sunspec_704_srv}    ${sunspec_704modelconfig}    ${704}    WMaxLimPct     fixed       ${-1}     ${104}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-373 =
704 Control OpModFixedW-EnableControl    ${sunspec_704_srv}    ${sunspec_704modelconfig}    ${704}    WSetEna     fixed       ${-1}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-374 =
704 Control opModFixedW-ActivePower    ${sunspec_704_srv}    ${sunspec_704modelconfig}    ${704}    WSet     fixed       ${-1}     ${95}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-375 =
704 Control OpModFixedPFInjectW-Displacement    ${sunspec_704_srv}    ${sunspec_704modelconfig}    ${704}    PFWInj.PF     fixed       ${1}     ${850}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-376 =
704 Control OpModFixedPFInjectW-Excitation    ${sunspec_704_srv}    ${sunspec_704modelconfig}    ${704}    PFWInj.Ext     fixed       ${1}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-377 =
704 Control OpModFixedPFAbsorbW-Displacement    ${sunspec_704_srv}    ${sunspec_704modelconfig}    ${704}    PFWAbs.PF     fixed       ${1}     ${950}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-378 =
704 Control OpModFixedPFAbsorbW-Excitation    ${sunspec_704_srv}    ${sunspec_704modelconfig}    ${704}    PFWAbs.Ext     fixed       ${1}     ${1}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-379 =

######################################################705 Model###################################################################################################################################################################################

705 Control OpModVoltVar-EnableControl          ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Ena    fixed        ${-1}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-380 =
705 Control OpModVoltVar-ActiveCurveIndex       ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    AdptCrvReq    fixed        ${-1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-381 =
705 Control OpModVoltVar-NumberOfCurvePoints               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    ActPt      repeating    ${1}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-382 =
705 Control OpModVoltVar-ReactivePowerReference               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    DeptRef      repeating    ${1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-383 =
705 Control OpModVoltVar-VoltageReference               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    VRef      repeating    ${1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-384 =
705 Control OpModVoltVar-AutonomousVrefEnable               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    VRefAutoEna      repeating    ${1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-385 =
705 Control OpModVoltVar-AutonomousVrefTimeConstant              ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    VRefAutoTms      repeating    ${1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-386 =
705 Control OpModVoltVar-OpenLoopTms               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    RspTms    repeating        ${1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-387 =
705 Control OpModVoltVar-CurveDataVoltage1               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.V1      repeating    ${1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-388 =
705 Control OpModVoltVar-CurveDataReactivePower1               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.Var1       repeating    ${1}    ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-389 =
705 Control OpModVoltVar-CurveDataVoltage2               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.V2      repeating    ${1}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-390 =
705 Control OpModVoltVar-CurveDataReactivePower2               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.Var2       repeating    ${1}    ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-391 =
705 Control OpModVoltVar-CurveDataVoltage3               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.V3      repeating    ${1}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-392 =
705 Control OpModVoltVar-CurveDataReactivePower3               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.Var3       repeating    ${1}    ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-393 =
705 Control OpModVoltVar-CurveDataVoltage4               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.V4      repeating    ${1}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-394 =
705 Control OpModVoltVar-CurveDataReactivePower4               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.Var4       repeating    ${1}    ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-395 =
705 Control OpModVoltVar-CurveDataVoltage5               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.V5      repeating    ${1}    ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-396 =
705 Control OpModVoltVar-CurveDataReactivePower5               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.Var5       repeating    ${1}    ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-397 =
705 Control OpModVoltVar-CurveDataVoltage6               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.V6      repeating    ${1}    ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-398 =
705 Control OpModVoltVar-CurveDataReactivePower6               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.Var6       repeating    ${1}    ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-399 =
705 Control OpModVoltVar-CurveDataVoltage7               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.V7      repeating    ${1}    ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-400 =
705 Control OpModVoltVar-CurveDataReactivePower7               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.Var7       repeating    ${1}    ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-401 =
705 Control OpModVoltVar-CurveDataVoltage8               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.V8      repeating    ${1}    ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-402 =
705 Control OpModVoltVar-CurveDataReactivePower8               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.Var8       repeating    ${1}    ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-403 =
705 Control OpModVoltVar-CurveDataVoltage9               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.V9      repeating    ${1}    ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-404 =
705 Control OpModVoltVar-CurveDataReactivePower9               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.Var9       repeating    ${1}    ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-405 =
705 Control OpModVoltVar-CurveDataVoltage10               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.V10      repeating    ${1}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-406 =
705 Control OpModVoltVar-CurveDataReactivePower10               ${sunspec_705_srv}    ${sunspec_705modelconfig}    ${705}    Crv.Pt.Var10       repeating    ${1}    ${1000}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-407 =
##################################################################################################################################################################################################################################################


######################################################706 Model##############################################################################################################################################################

706 Control opModVoltWatt-EnableControl    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Ena    fixed        ${-1}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-408 =
706 Control OpModVoltWatt-ActiveCurveIndex    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    AdptCrvReq    fixed        ${-1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-409 =
706 Control OpModVoltWatt-NumberOfCurvePoints    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    ActPt      repeating    ${1}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-410 =
706 Control OpModVoltWatt-ActivePowerReference    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    DeptRef      repeating    ${1}    ${0}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-411 =
706 Control OpModVoltWatt-OpenLoopTms    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    RspTms    repeating        ${1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-412 =
706 Control OpModVoltWatt-CurveDataVoltage1    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.V1      repeating    ${1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-413 =
706 Control OpModVoltWatt-CurveDataActivePower1    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.W1       repeating    ${1}    ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-414 =
706 Control OpModVoltWatt-CurveDataVoltage2    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.V2      repeating    ${1}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-415 =
706 Control OpModVoltWatt-CurveDataActivePower2    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.W2       repeating    ${1}    ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-416 =
706 Control OpModVoltWatt-CurveDataVoltage3    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.V3      repeating    ${1}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-417 =
706 Control OpModVoltWatt-CurveDataActivePower3    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.W3       repeating    ${1}    ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-418 =
706 Control OpModVoltWatt-CurveDataVoltage4    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.V4      repeating    ${1}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-419 =
706 Control OpModVoltWatt-CurveDataActivePower4    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.W4       repeating    ${1}    ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-420 =
706 Control OpModVoltWatt-CurveDataVoltage5    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.V5      repeating    ${1}    ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-421 =
706 Control OpModVoltWatt-CurveDataActivePower5    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.W5       repeating    ${1}    ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-422 =
706 Control OpModVoltWatt-CurveDataVoltage6    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.V6      repeating    ${1}    ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-423 =
706 Control OpModVoltWatt-CurveDataActivePower6    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.W6       repeating    ${1}    ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-424 =
706 Control OpModVoltWatt-CurveDataVoltage7    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.V7      repeating    ${1}    ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-425 =
706 Control OpModVoltWatt-CurveDataActivePower7    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.W7       repeating    ${1}    ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-426 =
706 Control OpModVoltWatt-CurveDataVoltage8    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.V8      repeating    ${1}    ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-427 =
706 Control OpModVoltWatt-CurveDataActivePower8    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.W8       repeating    ${1}    ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-428 =
706 Control OpModVoltWatt-CurveDataVoltage9    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.V9      repeating    ${1}    ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-429 =
706 Control OpModVoltWatt-CurveDataActivePower9    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.W9       repeating    ${1}    ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-430 =
706 Control OpModVoltWatt-CurveDataVoltage10    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.V10      repeating    ${1}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-431 =
706 Control OpModVoltWatt-CurveDataActivePower10    ${sunspec_706_srv}    ${sunspec_706modelconfig}    ${706}    Crv.Pt.W10       repeating    ${1}    ${1000}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-432 =

##################################################################################################################################################################################################################################################


######################################################707 Model##############################################################################################################################################################
###### MUST TRIP #######
707 Control OpModLVRTMustTrip-EnableControl    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Ena    fixed        ${-1}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-433 =
707 Control OpModLVRTMustTrip-ActiveCurveIndex    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    AdptCrvReq    fixed        ${-1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-434 =
707 Control OpModLVRTMustTrip-NumberOfCurvePoints     ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.ActPt      repeating    ${1}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-435 =
707 Control OpModLVRTMustTrip-CurveDataVoltage1     ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.V1       repeating    ${1}    ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-436 =
707 Control OpModLVRTMustTrip-CurveDataTime1     ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}     Crv.MustTrip.Pt.Tms1      repeating    ${1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-437 =
707 Control OpModLVRTMustTrip-CurveDataVoltage2    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.V2       repeating    ${1}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-438 =
707 Control OpModLVRTMustTrip-CurveDataTime2    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.Tms2      repeating    ${1}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-439 =
707 Control OpModLVRTMustTrip-CurveDataVoltage3    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.V3       repeating    ${1}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-440 =
707 Control OpModLVRTMustTrip-CurveDataTime3    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.Tms3     repeating    ${1}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-441 =
707 Control OpModLVRTMustTrip-CurveDataVoltage4    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.V4       repeating    ${1}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-442 =
707 Control OpModLVRTMustTrip-CurveDataTime4    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.Tms4     repeating    ${1}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-443 =
707 Control OpModLVRTMustTrip-CurveDataVoltage5    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.V5       repeating    ${1}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-444 =
707 Control OpModLVRTMustTrip-CurveDataTime5    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.Tms5     repeating    ${1}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-445 =
707 Control OpModLVRTMustTrip-CurveDataVoltage6    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.V6       repeating    ${1}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-446 =
707 Control OpModLVRTMustTrip-CurveDataTime6    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.Tms6     repeating    ${1}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-447 =
707 Control OpModLVRTMustTrip-CurveDataVoltage7    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.V7       repeating    ${1}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-448 =
707 Control OpModLVRTMustTrip-CurveDataTime7    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.Tms7     repeating    ${1}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-449 =
707 Control OpModLVRTMustTrip-CurveDataVoltage8    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.V8       repeating    ${1}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-450 =
707 Control OpModLVRTMustTrip-CurveDataTime8    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.Tms8     repeating    ${1}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-451 =
707 Control OpModLVRTMustTrip-CurveDataVoltage9    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.V9       repeating    ${1}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-452 =
707 Control OpModLVRTMustTrip-CurveDataTime9    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.Tms9     repeating    ${1}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-453 =
707 Control OpModLVRTMustTrip-CurveDataVoltage10    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.V10      repeating    ${1}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-454 =
707 Control OpModLVRTMustTrip-CurveDataTime10    ${sunspec_707_srv}    ${sunspec_707MustTripmodelconfig}    ${707}    Crv.MustTrip.Pt.Tms10      repeating    ${1}        ${10}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-455 =

####### MAY TRIP #########
707 Control OpModLVRTMayTrip-EnableControl    ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Ena    fixed        ${-1}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-456 =
707 Control OpModLVRTMayTrip-ActiveCurveIndex    ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    AdptCrvReq    fixed        ${-1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-457 =
707 Control OpModLVRTMayTrip-NumberOfCurvePoints     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.ActPt      repeating    ${1}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-458 =
707 Control OpModLVRTMayTrip-CurveDataVoltage1     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.V1       repeating    ${1}    ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-459 =
707 Control OpModLVRTMayTrip-CurveDataTime1     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.Tms1      repeating    ${1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-460 =
707 Control OpModLVRTMayTrip-CurveDataVoltage2     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.V2       repeating    ${1}    ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-461 =
707 Control OpModLVRTMayTrip-CurveDataTime2     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.Tms2      repeating    ${1}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-462 =
707 Control OpModLVRTMayTrip-CurveDataVoltage3     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.V3       repeating    ${1}    ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-463 =
707 Control OpModLVRTMayTrip-CurveDataTime3     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.Tms3      repeating    ${1}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-464 =
707 Control OpModLVRTMayTrip-CurveDataVoltage4     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.V4       repeating    ${1}    ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-465 =
707 Control OpModLVRTMayTrip-CurveDataTime4     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.Tms4      repeating    ${1}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-466 =
707 Control OpModLVRTMayTrip-CurveDataVoltage5     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.V5       repeating    ${1}    ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-467 =
707 Control OpModLVRTMayTrip-CurveDataTime5     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.Tms5      repeating    ${1}    ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-468 =
707 Control OpModLVRTMayTrip-CurveDataVoltage6     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.V6       repeating    ${1}    ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-469 =
707 Control OpModLVRTMayTrip-CurveDataTime6     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.Tms6      repeating    ${1}    ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-470 =
707 Control OpModLVRTMayTrip-CurveDataVoltage7     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.V7       repeating    ${1}    ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-471 =
707 Control OpModLVRTMayTrip-CurveDataTime7     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.Tms7      repeating    ${1}    ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-472 =
707 Control OpModLVRTMayTrip-CurveDataVoltage8     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.V8       repeating    ${1}    ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-473 =
707 Control OpModLVRTMayTrip-CurveDataTime8     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.Tms8      repeating    ${1}    ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-474 =
707 Control OpModLVRTMayTrip-CurveDataVoltage9     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.V9       repeating    ${1}    ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-475 =
707 Control OpModLVRTMayTrip-CurveDataTime9     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.Tms9      repeating    ${1}    ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-476 =
707 Control OpModLVRTMayTrip-CurveDataVoltage10     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.V10       repeating    ${1}    ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-477 =
707 Control OpModLVRTMayTrip-CurveDataTime10     ${sunspec_707_srv}    ${sunspec_707MayTripmodelconfig}    ${707}    Crv.MayTrip.Pt.Tms10      repeating    ${1}    ${10}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-478 =

####### MOMENTARY CESSATION ######
707 Control OpModLVRTMomentaryCessation-NumberOfCurvePoints     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.ActPt      repeating    ${1}    ${10}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-479 =
707 Control OpModLVRTMomentaryCessation-CurveDataVoltage1     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.V1       repeating    ${1}    ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-480 =
707 Control OpModLVRTMomentaryCessation-CurveDataTime1     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.Tms1      repeating    ${1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-481 =
707 Control OpModLVRTMomentaryCessation-CurveDataVoltage2     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.V2       repeating    ${1}    ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-482 =
707 Control OpModLVRTMomentaryCessation-CurveDataTime2     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.Tms2      repeating    ${1}    ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-483 =
707 Control OpModLVRTMomentaryCessation-CurveDataVoltage3     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.V3       repeating    ${1}    ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-484 =
707 Control OpModLVRTMomentaryCessation-CurveDataTime3     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.Tms3      repeating    ${1}    ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-485 =
707 Control OpModLVRTMomentaryCessation-CurveDataVoltage4     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.V4       repeating    ${1}    ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-486 =
707 Control OpModLVRTMomentaryCessation-CurveDataTime4     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.Tms4      repeating    ${1}    ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-487 =
707 Control OpModLVRTMomentaryCessation-CurveDataVoltage5     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.V5       repeating    ${1}    ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-488 =
707 Control OpModLVRTMomentaryCessation-CurveDataTime5     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.Tms5      repeating    ${1}    ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-489 =
707 Control OpModLVRTMomentaryCessation-CurveDataVoltage6     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.V6       repeating    ${1}    ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-490 =
707 Control OpModLVRTMomentaryCessation-CurveDataTime6     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.Tms6      repeating    ${1}    ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-491 =
707 Control OpModLVRTMomentaryCessation-CurveDataVoltage7     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.V7       repeating    ${1}    ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-492 =
707 Control OpModLVRTMomentaryCessation-CurveDataTime7     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.Tms7      repeating    ${1}    ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-493 =
707 Control OpModLVRTMomentaryCessation-CurveDataVoltage8     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.V8       repeating    ${1}    ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-494 =
707 Control OpModLVRTMomentaryCessation-CurveDataTime8     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.Tms8      repeating    ${1}    ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-495 =
707 Control OpModLVRTMomentaryCessation-CurveDataVoltage9     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.V9       repeating    ${1}    ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-496 =
707 Control OpModLVRTMomentaryCessation-CurveDataTime9     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.Tms9      repeating    ${1}    ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-497 =
707 Control OpModLVRTMomentaryCessation-CurveDataVoltage10     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.V10       repeating    ${1}    ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-498 =
707 Control OpModLVRTMomentaryCessation-CurveDataTime10     ${sunspec_707_srv}    ${sunspec_707MomentaryCessmodelconfig}    ${707}    Crv.MomCess.Pt.Tms10      repeating    ${1}    ${10}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-499 =
##################################################################################################################################################################################################################################################



######################################################708 Model###################################################################################################################################################################################
####### MUST TRIP ########
708 Control OpModHVRTMustTrip-EnableControl    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Ena    fixed        ${-1}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-500 =
708 Control OpModHVRTMustTrip-ActiveCurveIndex    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    AdptCrvReq    fixed        ${-1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-501 =
708 Control OpModHVRTMustTrip-NumberOfCurvePoints    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.ActPt      repeating    ${1}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-502 =
708 Control OpModHVRTMustTrip-CurveDataVoltage1    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.V1       repeating    ${1}        ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-503 =
708 Control OpModHVRTMustTrip-CurveDataTime1    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.Tms1      repeating    ${1}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-504 =
708 Control OpModHVRTMustTrip-CurveDataVoltage2    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.V2       repeating    ${1}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-505 =
708 Control OpModHVRTMustTrip-CurveDataTime2    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.Tms2      repeating    ${1}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-506 =
708 Control OpModHVRTMustTrip-CurveDataVoltage3    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.V3       repeating    ${1}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-507 =
708 Control OpModHVRTMustTrip-CurveDataTime3    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.Tms3     repeating    ${1}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-508 =
708 Control OpModHVRTMustTrip-CurveDataVoltage4    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.V4       repeating    ${1}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-509 =
708 Control OpModHVRTMustTrip-CurveDataTime4    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.Tms4     repeating    ${1}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-510 =
708 Control OpModHVRTMustTrip-CurveDataVoltage5    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.V5       repeating    ${1}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-511 =
708 Control OpModHVRTMustTrip-CurveDataTime5    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.Tms5     repeating    ${1}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-512 =
708 Control OpModHVRTMustTrip-CurveDataVoltage6    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.V6       repeating    ${1}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-513 =
708 Control OpModHVRTMustTrip-CurveDataTime6    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.Tms6     repeating    ${1}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-514 =
708 Control OpModHVRTMustTrip-CurveDataVoltage7    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.V7       repeating    ${1}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-515 =
708 Control OpModHVRTMustTrip-CurveDataTime7    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.Tms7     repeating    ${1}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-516 =
708 Control OpModHVRTMustTrip-CurveDataVoltage8    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.V8       repeating    ${1}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-517 =
708 Control OpModHVRTMustTrip-CurveDataTime8    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.Tms8     repeating    ${1}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-518 =
708 Control OpModHVRTMustTrip-CurveDataVoltage9    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.V9       repeating    ${1}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-519 =
708 Control OpModHVRTMustTrip-CurveDataTime9    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.Tms9     repeating    ${1}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-520 =
708 Control OpModHVRTMustTrip-CurveDataVoltage10    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.V10      repeating    ${1}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-521 =
708 Control OpModHVRTMustTrip-CurveDataTime10    ${sunspec_708_srv}    ${sunspec_708MustTripmodelconfig}    ${708}    Crv.MustTrip.Pt.Tms10      repeating    ${1}        ${10}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-522 =
 
######## MAY TRIP #######
708 Control OpModHVRTMayTrip-EnableControl    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Ena    fixed        ${-1}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-523 =
708 Control OpModHVRTMayTrip-ActiveCurveIndex    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    AdptCrvReq    fixed        ${-1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-524 =
708 Control OpModHVRTMayTrip-NumberOfCurvePoints    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.ActPt      repeating    ${1}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-525 =
708 Control OpModHVRTMayTrip-CurveDataVoltage1    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.V1       repeating    ${1}        ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-526 =
708 Control OpModHVRTMayTrip-CurveDataTime1    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.Tms1      repeating    ${1}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-527 =
708 Control OpModHVRTMayTrip-CurveDataVoltage2    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.V2       repeating    ${1}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-528 =
708 Control OpModHVRTMayTrip-CurveDataTime2    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.Tms2      repeating    ${1}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-529 =
708 Control OpModHVRTMayTrip-CurveDataVoltage3    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.V3       repeating    ${1}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-530 =
708 Control OpModHVRTMayTrip-CurveDataTime3    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.Tms3     repeating    ${1}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-531 =
708 Control OpModHVRTMayTrip-CurveDataVoltage4    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.V4       repeating    ${1}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-532 =
708 Control OpModHVRTMayTrip-CurveDataTime4    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.Tms4     repeating    ${1}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-533 =
708 Control OpModHVRTMayTrip-CurveDataVoltage5    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.V5       repeating    ${1}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-534 =
708 Control OpModHVRTMayTrip-CurveDataTime5    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.Tms5     repeating    ${1}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-535 =
708 Control OpModHVRTMayTrip-CurveDataVoltage6    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.V6       repeating    ${1}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-536 =
708 Control OpModHVRTMayTrip-CurveDataTime6    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.Tms6     repeating    ${1}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-537 =
708 Control OpModHVRTMayTrip-CurveDataVoltage7    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.V7       repeating    ${1}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-538 =
708 Control OpModHVRTMayTrip-CurveDataTime7    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.Tms7     repeating    ${1}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-539 =
708 Control OpModHVRTMayTrip-CurveDataVoltage8    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.V8       repeating    ${1}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-540 =
708 Control OpModHVRTMayTrip-CurveDataTime8    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.Tms8     repeating    ${1}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-541 =
708 Control OpModHVRTMayTrip-CurveDataVoltage9    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.V9       repeating    ${1}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-542 =
708 Control OpModHVRTMayTrip-CurveDataTime9    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.Tms9     repeating    ${1}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-543 =
708 Control OpModHVRTMayTrip-CurveDataVoltage10    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.V10      repeating    ${1}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-544 =
708 Control OpModHVRTMayTrip-CurveDataTime10    ${sunspec_708_srv}    ${sunspec_708MayTripmodelconfig}    ${708}    Crv.MayTrip.Pt.Tms10      repeating    ${1}        ${10}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-545 =

######## MOMENTARY CESSATION ########
708 Control OpModHVRTMomentaryCessation-EnableControl    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Ena    fixed        ${-1}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-546 =
708 Control OpModHVRTMomentaryCessation-ActiveCurveIndex    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    AdptCrvReq    fixed        ${-1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-547 =
708 Control OpModHVRTMomentaryCessation-NumberOfCurvePoints    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.ActPt      repeating    ${1}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-548 =
708 Control OpModHVRTMomentaryCessation-CurveDataVoltage1    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.V1       repeating    ${1}        ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-549 =
708 Control OpModHVRTMomentaryCessation-CurveDataTime1    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.Tms1      repeating    ${1}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-550 =
708 Control OpModHVRTMomentaryCessation-CurveDataVoltage2    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.V2       repeating    ${1}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-551 =
708 Control OpModHVRTMomentaryCessation-CurveDataTime2    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.Tms2      repeating    ${1}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-552 =
708 Control OpModHVRTMomentaryCessation-CurveDataVoltage3    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.V3       repeating    ${1}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-553 =
708 Control OpModHVRTMomentaryCessation-CurveDataTime3    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.Tms3     repeating    ${1}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-554 =
708 Control OpModHVRTMomentaryCessation-CurveDataVoltage4    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.V4       repeating    ${1}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-555 =
708 Control OpModHVRTMomentaryCessation-CurveDataTime4    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.Tms4     repeating    ${1}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-556 =
708 Control OpModHVRTMomentaryCessation-CurveDataVoltage5    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.V5       repeating    ${1}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-557 =
708 Control OpModHVRTMomentaryCessation-CurveDataTime5    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.Tms5     repeating    ${1}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-558 =
708 Control OpModHVRTMomentaryCessation-CurveDataVoltage6    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.V6       repeating    ${1}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-559 =
708 Control OpModHVRTMomentaryCessation-CurveDataTime6    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.Tms6     repeating    ${1}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-560 =
708 Control OpModHVRTMomentaryCessation-CurveDataVoltage7    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.V7       repeating    ${1}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-561 =
708 Control OpModHVRTMomentaryCessation-CurveDataTime7    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.Tms7     repeating    ${1}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-562 =
708 Control OpModHVRTMomentaryCessation-CurveDataVoltage8    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.V8       repeating    ${1}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-563 =
708 Control OpModHVRTMomentaryCessation-CurveDataTime8    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.Tms8     repeating    ${1}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-564 =
708 Control OpModHVRTMomentaryCessation-CurveDataVoltage9    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.V9       repeating    ${1}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-565 =
708 Control OpModHVRTMomentaryCessation-CurveDataTime9    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.Tms9     repeating    ${1}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-566 =
708 Control OpModHVRTMomentaryCessation-CurveDataVoltage10    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.V10      repeating    ${1}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-567 =
708 Control OpModHVRTMomentaryCessation-CurveDataTime10    ${sunspec_708_srv}    ${sunspec_708MomentaryCessmodelconfig}    ${708}    Crv.MomCess.Pt.Tms10      repeating    ${1}        ${10}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-568 =
##################################################################################################################################################################################################################################################


######################################################709 Model###################################################################################################################################################################################
######## MUST TRIP ########
709 Control OpModLFRTMustTrip-EnableControl    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Ena    fixed        ${-1}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-569 =
709 Control OpModLFRTMustTrip-ActiveCurveIndex    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    AdptCrvReq    fixed        ${-1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-570 =
709 Control OpModLFRTMustTrip-NumberOfCurvePoints    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.ActPt      repeating    ${1}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-571 =
709 Control OpModLFRTMustTrip-CurveDataFrequency1    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Hz1       repeating    ${1}           ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-572 =
709 Control OpModLFRTMustTrip-CurveDataTime1    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Tms1      repeating    ${1}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-573 =
709 Control OpModLFRTMustTrip-CurveDataFrequency2    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Hz2       repeating    ${1}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-574 =
709 Control OpModLFRTMustTrip-CurveDataTime2    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Tms2      repeating    ${1}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-575 =
709 Control OpModLFRTMustTrip-CurveDataFrequency3    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Hz3       repeating    ${1}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-576 =
709 Control OpModLFRTMustTrip-CurveDataTime3    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Tms3     repeating    ${1}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-577 =
709 Control OpModLFRTMustTrip-CurveDataFrequency4    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Hz4       repeating    ${1}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-578 =
709 Control OpModLFRTMustTrip-CurveDataTime4    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Tms4     repeating    ${1}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-579 =
709 Control OpModLFRTMustTrip-CurveDataFrequency5    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Hz5       repeating    ${1}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-580 =
709 Control OpModLFRTMustTrip-CurveDataTime5    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Tms5     repeating    ${1}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-581 =
709 Control OpModLFRTMustTrip-CurveDataFrequency6    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Hz6       repeating    ${1}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-582 =
709 Control OpModLFRTMustTrip-CurveDataTime6    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Tms6     repeating    ${1}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-583 =
709 Control OpModLFRTMustTrip-CurveDataFrequency7    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Hz7       repeating    ${1}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-584 =
709 Control OpModLFRTMustTrip-CurveDataTime7    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Tms7     repeating    ${1}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-585 =
709 Control OpModLFRTMustTrip-CurveDataFrequency8    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Hz8       repeating    ${1}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-586 =
709 Control OpModLFRTMustTrip-CurveDataTime8    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Tms8     repeating    ${1}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-587 =
709 Control OpModLFRTMustTrip-CurveDataFrequency9    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Hz9       repeating    ${1}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-588 =
709 Control OpModLFRTMustTrip-CurveDataTime9    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Tms9     repeating    ${1}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-589 =
709 Control OpModLFRTMustTrip-CurveDataFrequency10    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Hz10      repeating    ${1}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-590 =
709 Control OpModLFRTMustTrip-CurveDataTime10    ${sunspec_709_srv}    ${sunspec_709MustTripmodelconfig}    ${709}    Crv.MustTrip.Pt.Tms10      repeating    ${1}        ${10}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-591 =

######### MAY TRIP ########
709 Control OpModLFRTMayTrip-EnableControl    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Ena    fixed        ${-1}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-592 =
709 Control OpModLFRTMayTrip-ActiveCurveIndex    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    AdptCrvReq    fixed        ${-1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-593 =
709 Control OpModLFRTMayTrip-NumberOfCurvePoints    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.ActPt      repeating    ${1}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-594 =
709 Control OpModLFRTMayTrip-CurveDataFrequency1    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Hz1       repeating    ${1}        ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-595 =
709 Control OpModLFRTMayTrip-CurveDataTime1    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Tms1      repeating    ${1}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-596 =
709 Control OpModLFRTMayTrip-CurveDataFrequency2    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Hz2       repeating    ${1}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-597 =
709 Control OpModLFRTMayTrip-CurveDataTime2    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Tms2      repeating    ${1}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-598 =
709 Control OpModLFRTMayTrip-CurveDataFrequency3    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Hz3       repeating    ${1}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-599 =
709 Control OpModLFRTMayTrip-CurveDataTime3    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Tms3     repeating    ${1}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-600 =
709 Control OpModLFRTMayTrip-CurveDataFrequency4    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Hz4       repeating    ${1}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-601 =
709 Control OpModLFRTMayTrip-CurveDataTime4    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Tms4     repeating    ${1}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-602 =
709 Control OpModLFRTMayTrip-CurveDataFrequency5    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Hz5       repeating    ${1}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-603 =
709 Control OpModLFRTMayTrip-CurveDataTime5    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Tms5     repeating    ${1}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-604 =
709 Control OpModLFRTMayTrip-CurveDataFrequency6    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Hz6       repeating    ${1}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-605 =
709 Control OpModLFRTMayTrip-CurveDataTime6    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Tms6     repeating    ${1}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-606 =
709 Control OpModLFRTMayTrip-CurveDataFrequency7    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Hz7       repeating    ${1}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-607 =
709 Control OpModLFRTMayTrip-CurveDataTime7    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Tms7     repeating    ${1}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-608 =
709 Control OpModLFRTMayTrip-CurveDataFrequency8    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Hz8       repeating    ${1}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-609 =
709 Control OpModLFRTMayTrip-CurveDataTime8    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Tms8     repeating    ${1}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-610 =
709 Control OpModLFRTMayTrip-CurveDataFrequency9    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Hz9       repeating    ${1}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-611 =
709 Control OpModLFRTMayTrip-CurveDataTime9    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Tms9     repeating    ${1}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-612 =
709 Control OpModLFRTMayTrip-CurveDataFrequency10    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Hz10      repeating    ${1}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-613 =
709 Control OpModLFRTMayTrip-CurveDataTime10    ${sunspec_709_srv}    ${sunspec_709MayTripmodelconfig}    ${709}    Crv.MayTrip.Pt.Tms10      repeating    ${1}        ${10}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-614 =

##################################################################################################################################################################################################################################################

######################################################710 Model###################################################################################################################################################################################
######### MUST TRIP ########
710 Control OpModHFRTMustTrip-EnableControl    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Ena    fixed        ${-1}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-615 =
710 Control OpModHFRTMustTrip-ActiveCurveIndex    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    AdptCrvReq    fixed        ${-1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-616 =
710 Control OpModHFRTMustTrip-NumberOfCurvePoints    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.ActPt      repeating    ${1}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-617 =
710 Control OpModHFRTMustTrip-CurveDataFrequency1    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Hz1       repeating    ${1}        ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-618 =
710 Control OpModHFRTMustTrip-CurveDataTime1    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Tms1      repeating    ${1}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-619 =
710 Control OpModHFRTMustTrip-CurveDataFrequency2    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Hz2       repeating    ${1}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-620 =
710 Control OpModHFRTMustTrip-CurveDataTime2    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Tms2      repeating    ${1}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-621 =
710 Control OpModHFRTMustTrip-CurveDataFrequency3    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Hz3       repeating    ${1}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-622 =
710 Control OpModHFRTMustTrip-CurveDataTime3    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Tms3     repeating    ${1}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-623 =
710 Control OpModHFRTMustTrip-CurveDataFrequency4    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Hz4       repeating    ${1}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-624 =
710 Control OpModHFRTMustTrip-CurveDataTime4    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Tms4     repeating    ${1}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-625 =
710 Control OpModHFRTMustTrip-CurveDataFrequency5    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Hz5       repeating    ${1}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-626 =
710 Control OpModHFRTMustTrip-CurveDataTime5    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Tms5     repeating    ${1}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-627 =
710 Control OpModHFRTMustTrip-CurveDataFrequency6    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Hz6       repeating    ${1}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-628 =
710 Control OpModHFRTMustTrip-CurveDataTime6    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Tms6     repeating    ${1}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-629 =
710 Control OpModHFRTMustTrip-CurveDataFrequency7    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Hz7       repeating    ${1}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-630 =
710 Control OpModHFRTMustTrip-CurveDataTime7    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Tms7     repeating    ${1}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-631 =
710 Control OpModHFRTMustTrip-CurveDataFrequency8    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Hz8       repeating    ${1}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-632 =
710 Control OpModHFRTMustTrip-CurveDataTime8    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Tms8     repeating    ${1}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-633 =
710 Control OpModHFRTMustTrip-CurveDataFrequency9    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Hz9       repeating    ${1}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-634 =
710 Control OpModHFRTMustTrip-CurveDataTime9    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Tms9     repeating    ${1}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-635 =
710 Control OpModHFRTMustTrip-CurveDataFrequency10    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Hz10      repeating    ${1}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-636 =
710 Control OpModHFRTMustTrip-CurveDataTime10    ${sunspec_710_srv}    ${sunspec_710MustTripmodelconfig}    ${710}    Crv.MustTrip.Pt.Tms10      repeating    ${1}        ${10}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-637 =

######## MAY TRIP #########
710 Control OpModHFRTMayTrip-EnableControl    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Ena    fixed        ${-1}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-638 =
710 Control OpModHFRTMayTrip-ActiveCurveIndex    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    AdptCrvReq    fixed        ${-1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-639 =
710 Control OpModHFRTMayTrip-NumberOfCurvePoints    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.ActPt      repeating    ${1}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-640 =
710 Control OpModHFRTMayTrip-CurveDataFrequency1    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Hz1       repeating    ${1}        ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-641 =
710 Control OpModHFRTMayTrip-CurveDataTime1    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Tms1      repeating    ${1}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-642 =
710 Control OpModHFRTMayTrip-CurveDataFrequency2    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Hz2       repeating    ${1}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-643 =
710 Control OpModHFRTMayTrip-CurveDataTime2    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Tms2      repeating    ${1}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-644 =
710 Control OpModHFRTMayTrip-CurveDataFrequency3    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Hz3       repeating    ${1}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-645 =
710 Control OpModHFRTMayTrip-CurveDataTime3    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Tms3     repeating    ${1}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-646 =
710 Control OpModHFRTMayTrip-CurveDataFrequency4    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Hz4       repeating    ${1}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-647 =
710 Control OpModHFRTMayTrip-CurveDataTime4    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Tms4     repeating    ${1}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-648 =
710 Control OpModHFRTMayTrip-CurveDataFrequency5    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Hz5       repeating    ${1}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-649 =
710 Control OpModHFRTMayTrip-CurveDataTime5    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Tms5     repeating    ${1}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-650 =
710 Control OpModHFRTMayTrip-CurveDataFrequency6    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Hz6       repeating    ${1}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-651 =
710 Control OpModHFRTMayTrip-CurveDataTime6    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Tms6     repeating    ${1}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-652 =
710 Control OpModHFRTMayTrip-CurveDataFrequency7    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Hz7       repeating    ${1}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-653 =
710 Control OpModHFRTMayTrip-CurveDataTime7    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Tms7     repeating    ${1}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-654 =
710 Control OpModHFRTMayTrip-CurveDataFrequency8    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Hz8       repeating    ${1}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-655 =
710 Control OpModHFRTMayTrip-CurveDataTime8    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Tms8     repeating    ${1}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-656 =
710 Control OpModHFRTMayTrip-CurveDataFrequency9    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Hz9       repeating    ${1}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-657 =
710 Control OpModHFRTMayTrip-CurveDataTime9    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Tms9     repeating    ${1}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-658 =
710 Control OpModHFRTMayTrip-CurveDataFrequency10    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Hz10      repeating    ${1}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-659 =
710 Control OpModHFRTMayTrip-CurveDataTime10    ${sunspec_710_srv}    ${sunspec_710MayTripmodelconfig}    ${710}    Crv.MayTrip.Pt.Tms10      repeating    ${1}        ${10}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-660 =
##################################################################################################################################################################################################################################################

######################################################711 Model###################################################################################################################################################################################
711 Control OpModFreqDroop-dBOF    ${sunspec_711_srv}    ${sunspec_711modelconfig}    ${711}   DbOf   repeating    ${1}    ${120}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-661 =
711 Control OpModFreqDroop-dBUF    ${sunspec_711_srv}    ${sunspec_711modelconfig}    ${711}   DbUf   repeating    ${1}    ${500}    ${FALSE}   ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-662 =
711 Control OpModFreqDroop-kOF    ${sunspec_711_srv}    ${sunspec_711modelconfig}    ${711}   KOf   repeating    ${1}    ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-663 =
711 Control OpModFreqDroop-kUF    ${sunspec_711_srv}    ${sunspec_711modelconfig}    ${711}   KUf   repeating    ${1}    ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-664 =
711 Control OpModFreqDroop-openLoopTms    ${sunspec_711_srv}    ${sunspec_711modelconfig}    ${711}   RspTms   repeating    ${1}    ${800}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-665 =
##################################################################################################################################################################################################################################################

######################################################712 Model###################################################################################################################################################################################
712 Control OpModWattVar-EnableControl    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Ena    fixed        ${-1}    ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-666 =
712 Control OpModWattVar-ActiveCurveIndex    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    AdptCrvReq    fixed        ${-1}    ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-667 =
712 Control OpModWattVar-NumberOfCurvePoints    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    ActPt      repeating    ${1}    ${10}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-668 =
712 Control OpModWattVar-CurveDataReactivePower1    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.Var1       repeating    ${1}        ${100}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-669 =
712 Control OpModWattVar-CurveDataActivePower1    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.W1      repeating    ${1}            ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-670 =
712 Control OpModWattVar-CurveDataReactivePower2    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.Var2       repeating    ${1}        ${200}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-671 =
712 Control OpModWattVar-CurveDataActivePower2    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.W2      repeating    ${1}            ${2}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-672 =
712 Control OpModWattVar-CurveDataReactivePower3    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.Var3       repeating    ${1}        ${300}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-673 =
712 Control OpModWattVar-CurveDataActivePower3    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.W3     repeating    ${1}            ${3}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-674 =
712 Control OpModWattVar-CurveDataReactivePower4    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.Var4       repeating    ${1}        ${400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-675 =
712 Control OpModWattVar-CurveDataActivePower4    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.W4     repeating    ${1}            ${4}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-676 =
712 Control OpModWattVar-CurveDataReactivePower5    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.Var5       repeating    ${1}        ${500}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-677 =
712 Control OpModWattVar-CurveDataActivePower5    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.W5     repeating    ${1}            ${5}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-678 =
712 Control OpModWattVar-CurveDataReactivePower6    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.Var6       repeating    ${1}        ${600}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-679 =
712 Control OpModWattVar-CurveDataActivePower6    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.W6     repeating    ${1}            ${6}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-680 =
712 Control OpModWattVar-CurveDataReactivePower7    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.Var7       repeating    ${1}        ${700}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-681 =
712 Control OpModWattVar-CurveDataActivePower7    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.W7     repeating    ${1}            ${7}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-682 =
712 Control OpModWattVar-CurveDataReactivePower8    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.Var8       repeating    ${1}        ${800}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-683 =
712 Control OpModWattVar-CurveDataActivePower8    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.W8     repeating    ${1}            ${8}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-684 =
712 Control OpModWattVar-CurveDataReactivePower9    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.Var9       repeating    ${1}        ${900}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-685 =
712 Control OpModWattVar-CurveDataActivePower9    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.W9     repeating    ${1}            ${9}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-686 =
712 Control OpModWattVar-CurveDataReactivePower10    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.Var10      repeating    ${1}        ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-687 =
712 Control OpModWattVar-CurveDataActivePower10    ${sunspec_712_srv}    ${sunspec_712modelconfig}    ${712}    Crv.Pt.W10      repeating    ${1}        ${10}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-688 =
#################################################################################################################################################################################################################################################

#################################opModConnect############################################################################################################################################################################################
Ieee2030.5-DirectClient-opModConnect    ${db_defaultcontrol_opModConnect}    ${config_defaultcontrol_opModConnect}    ${63001}    int16_4     fixed       ${0}     ${1}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-689 =
Ieee2030.5-DirectClient-opModConnect-RampTms             ${db_defaultcontrol_opModConnect}    ${config_defaultcontrol_opModConnect}    ${63001}    int32_3     fixed       ${0}     ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-690 =
Ieee2030.5-DirectClient-opModConnect-UserDefined1        ${db_defaultcontrol_opModConnect}    ${config_defaultcontrol_opModConnect}    ${63001}    uint32_3     fixed       ${0}     ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-691 =
Ieee2030.5-DirectClient-opModConnect-UserDefined2        ${db_defaultcontrol_opModConnect}    ${config_defaultcontrol_opModConnect}    ${63001}    int32     repeating       ${0}     ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-692 =
#######################################################################################################################################################################################################################################

#################################opModMaxLimWAbsorb############################################################################################################################################################################################
Ieee2030.5-DirectClient-opModMaxLimWAbsorb-ActivePower    ${db_defaultcontrol_opModMaxLimWAbsorb}    ${config_defaultcontrol_opModMaxLimWAbsorb}    ${63001}    int16_4     fixed       ${0}     ${25}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-693 =
Ieee2030.5-DirectClient-opModMaxLimWAbsorb-EnableControl    ${db_defaultcontrol_opModMaxLimWAbsorb}    ${config_defaultcontrol_opModMaxLimWAbsorb}    ${63001}    uint16_4     fixed       ${0}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-694 =
Ieee2030.5-DirectClient-opModMaxLimWAbsorb-RampTms             ${db_defaultcontrol_opModMaxLimWAbsorb}    ${config_defaultcontrol_opModMaxLimWAbsorb}    ${63001}    int32_3     fixed       ${0}     ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-695 =
Ieee2030.5-DirectClient-opModMaxLimWAbsorb-UserDefined1        ${db_defaultcontrol_opModMaxLimWAbsorb}    ${config_defaultcontrol_opModMaxLimWAbsorb}    ${63001}    uint32_3     fixed       ${0}     ${1000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-696 =
Ieee2030.5-DirectClient-opModMaxLimWAbsorb-UserDefined2        ${db_defaultcontrol_opModMaxLimWAbsorb}    ${config_defaultcontrol_opModMaxLimWAbsorb}    ${63001}    int32     repeating       ${0}     ${2000}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-697 =
#######################################################################################################################################################################################################################################

#################################opModMaxLimWInject############################################################################################################################################################################################
Ieee2030.5-DirectClient-opModMaxLimWInject-ActivePower    ${db_defaultcontrol_opModMaxLimWInject}    ${config_defaultcontrol_opModMaxLimWInject}    ${63001}    int16_4     fixed       ${0}     ${35}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-698 =
Ieee2030.5-DirectClient-opModMaxLimWInject-EnableControl    ${db_defaultcontrol_opModMaxLimWInject}    ${config_defaultcontrol_opModMaxLimWInject}    ${63001}    uint16_4     fixed       ${0}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-699 =
Ieee2030.5-DirectClient-opModMaxLimWInject-RampTms             ${db_defaultcontrol_opModMaxLimWInject}    ${config_defaultcontrol_opModMaxLimWInject}    ${63001}    int32_3     fixed       ${0}     ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-700 =
Ieee2030.5-DirectClient-opModMaxLimWInject-UserDefined1        ${db_defaultcontrol_opModMaxLimWInject}    ${config_defaultcontrol_opModMaxLimWInject}    ${63001}    uint32_3     fixed       ${0}     ${4400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-701 =
Ieee2030.5-DirectClient-opModMaxLimWInject-UserDefined2        ${db_defaultcontrol_opModMaxLimWInject}    ${config_defaultcontrol_opModMaxLimWInject}    ${63001}    int32     repeating       ${0}     ${5500}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-702 =
#######################################################################################################################################################################################################################################

#################################opModMaxLimPctWAbsorb############################################################################################################################################################################################
Ieee2030.5-DirectClient-opModMaxLimPctWAbsorb-ActivePower    ${db_defaultcontrol_opModMaxLimPctWAbsorb}    ${config_defaultcontrol_opModMaxLimPctWAbsorb}    ${63001}    int16_4     fixed       ${0}     ${2500}    ${TRUE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-703 =
Ieee2030.5-DirectClient-opModMaxLimPctWAbsorb-EnableControl    ${db_defaultcontrol_opModMaxLimPctWAbsorb}    ${config_defaultcontrol_opModMaxLimPctWAbsorb}    ${63001}    uint16_4     fixed       ${0}     ${1}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-704 =
Ieee2030.5-DirectClient-opModMaxLimPctWAbsorb-RampTms             ${db_defaultcontrol_opModMaxLimPctWAbsorb}    ${config_defaultcontrol_opModMaxLimPctWAbsorb}    ${63001}    int32_3     fixed       ${0}     ${5000}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-705 =
Ieee2030.5-DirectClient-opModMaxLimPctWAbsorb-UserDefined1        ${db_defaultcontrol_opModMaxLimPctWAbsorb}    ${config_defaultcontrol_opModMaxLimPctWAbsorb}    ${63001}    uint32_3     fixed       ${0}     ${4400}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-706 =
Ieee2030.5-DirectClient-opModMaxLimPctWAbsorb-UserDefined2        ${db_defaultcontrol_opModMaxLimPctWAbsorb}    ${config_defaultcontrol_opModMaxLimPctWAbsorb}    ${63001}    int32     repeating       ${0}     ${5500}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-707 =
#######################################################################################################################################################################################################################################

#################################opModEnergize############################################################################################################################################################################################
Ieee2030.5-DirectClient-opModEnergize    ${db_defaultcontrol_opModEnergize}    ${config_defaultcontrol_opModEnergize}    ${63001}    int16_4     fixed       ${0}     ${1}    ${TRUE}    ${FALSE}                     
    [Documentation]    = AT-GPC-2030.5_controls-689 =
Ieee2030.5-DirectClient-opModEnergize-RampTms             ${db_defaultcontrol_opModEnergize}    ${config_defaultcontrol_opModEnergize}    ${63001}    int32_3     fixed       ${0}     ${50}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-690 =                  
Ieee2030.5-DirectClient-opModEnergize-UserDefined1        ${db_defaultcontrol_opModEnergize}    ${config_defaultcontrol_opModEnergize}    ${63001}    uint32_3     fixed       ${0}     ${5555}    ${FALSE}    ${FALSE}
    [Documentation]    = AT-GPC-2030.5_controls-691 =          
Ieee2030.5-DirectClient-opModEnergize-UserDefined2        ${db_defaultcontrol_opModEnergize}    ${config_defaultcontrol_opModEnergize}    ${63001}    int32     repeating       ${0}     ${6666}    ${FALSE}    ${TRUE}
    [Documentation]    = AT-GPC-2030.5_controls-692 =         
#######################################################################################################################################################################################################################################
