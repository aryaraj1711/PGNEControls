*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Resource                ../../GlobalResources/PortForwarder.robot
Library                 ../../../Libs/Utils/sunspec_utils.py


Test Template    Test Enable order
Default Tags    protocol_ieee20305sx

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
...    AND    Apply configuration
...    AND    setup portForwarder
...    AND    start portForwarder    5002    ${EXT_DEV_IP}    1502    modbus_tcp
...    AND    portForwarder Start watching
...    AND    Clear Memory test logs
...    AND    Create register list
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    stop portForwarder
...    AND    Close all connections

Test Setup    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_enableOrder}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_enableOrder}
    ...    AND    Add Schedule controls    ${db_srv_ScheduledControls}    ${5}
    ...    AND    portForwarder clear watch data


Test Teardown    Run Keywords        fetch log and check Leak any
    ...    AND    Log communication log    ${DEV_IP}    5683
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

*** Variables ***
#SCT configuration
${config_enableOrder}                                   ${2030.5FilesDir}/2030_5_Enable_Order.xml
${config_enableOrder_before}                            ${2030.5FilesDir}/2030_5_Enable_Order_before.xml
${config_enableOrder_opmodMaxLimW_after}                ${2030.5FilesDir}/2030_5_Enable_Order_OpModMaxLimW_AfterSettings.xml
${config_enableOrder_opmodMaxLimW_noOrder}              ${2030.5FilesDir}/2030_5_Enable_Order_OpModMaxLimW_NoPreference.xml
${config_enableOrder_opmodMaxLimW_before}               ${2030.5FilesDir}/2030_5_Enable_Order_OpModMaxLimW_BeforeSettings.xml
${config_enableOrder_opmodFixedW_after}                 ${2030.5FilesDir}/2030_5_Enable_Order_OpModFixedW_AfterSettings.xml
${config_enableOrder_opmodFixedW_noOrder}               ${2030.5FilesDir}/2030_5_Enable_Order_OpModFixedW_NoPreference.xml
${config_enableOrder_opmodFixedW_before}                ${2030.5FilesDir}/2030_5_Enable_Order_OpModFixedW_BeforeSettings.xml
${config_enableOrder_opmodFreqDroop_after}              ${2030.5FilesDir}/2030_5_Enable_Order_OpModFrequencyDroop_AfterSettings.xml
${config_enableOrder_opmodFreqDroop_noOrder}            ${2030.5FilesDir}/2030_5_Enable_Order_OpModFrequencyDroop_NoPreference.xml
${config_enableOrder_opmodFreqDroop_before}             ${2030.5FilesDir}/2030_5_Enable_Order_OpModFrequencyDroop_BeforeSettings.xml
${config_enableOrder_opmodVoltVar_after}                ${2030.5FilesDir}/2030_5_Enable_Order_OpModVoltVar_AfterSettings.xml
${config_enableOrder_opmodVoltVar_before}               ${2030.5FilesDir}/2030_5_Enable_Order_OpModVoltVar_BeforeSettings.xml
${config_enableOrder_opmodVoltWatt_after}               ${2030.5FilesDir}/2030_5_Enable_Order_OpModVoltWatt_AfterSettings.xml
${config_enableOrder_opmodVoltWatt_before}              ${2030.5FilesDir}/2030_5_Enable_Order_OpModVoltWatt_BeforeSettings.xml
${config_enableOrder_opmodWattVar_after}                ${2030.5FilesDir}/2030_5_Enable_Order_OpModWattVar_AfterSettings.xml
${config_enableOrder_opmodWattVar_before}               ${2030.5FilesDir}/2030_5_Enable_Order_OpModWattVar_BeforeSettings.xml

${config_enableOrder_opmodLVRT_MustTrip_after}          ${2030.5FilesDir}/2030_5_Enable_Order_OpModLVRT_MustTrip_AfterSettings.xml
${config_enableOrder_opmodLVRT_MustTrip_before}         ${2030.5FilesDir}/2030_5_Enable_Order_OpModLVRT_MustTrip_BeforeSettings.xml
${config_enableOrder_opmodLVRT_MayTrip_after}           ${2030.5FilesDir}/2030_5_Enable_Order_OpModLVRT_MayTrip_AfterSettings.xml
${config_enableOrder_opmodLVRT_MayTrip_before}          ${2030.5FilesDir}/2030_5_Enable_Order_OpModLVRT_MayTrip_BeforeSettings.xml
${config_enableOrder_opmodLVRT_MomentyCess_after}       ${2030.5FilesDir}/2030_5_Enable_Order_OpModLVRT_MomentaryCessation_AfterSettings.xml
${config_enableOrder_opmodLVRT_MomentyCess_before}      ${2030.5FilesDir}/2030_5_Enable_Order_OpModLVRT_MomentaryCessation_BeforeSettings.xml

${config_enableOrder_opmodHVRT_MustTrip_after}          ${2030.5FilesDir}/2030_5_Enable_Order_OpModHVRT_MustTrip_AfterSettings.xml
${config_enableOrder_opmodHVRT_MustTrip_before}         ${2030.5FilesDir}/2030_5_Enable_Order_OpModHVRT_MustTrip_BeforeSettings.xml
${config_enableOrder_opmodHVRT_MayTrip_after}           ${2030.5FilesDir}/2030_5_Enable_Order_OpModHVRT_MayTrip_AfterSettings.xml
${config_enableOrder_opmodHVRT_MayTrip_before}          ${2030.5FilesDir}/2030_5_Enable_Order_OpModHVRT_MayTrip_BeforeSettings.xml
${config_enableOrder_opmodHVRT_MomentyCess_after}       ${2030.5FilesDir}/2030_5_Enable_Order_OpModHVRT_MomentaryCessation_AfterSettings.xml
${config_enableOrder_opmodHVRT_MomentyCess_before}      ${2030.5FilesDir}/2030_5_Enable_Order_OpModHVRT_MomentaryCessation_BeforeSettings.xml

${config_enableOrder_opmodLFRT_MustTrip_after}          ${2030.5FilesDir}/2030_5_Enable_Order_OpModLFRT_MustTrip_AfterSettings.xml
${config_enableOrder_opmodLFRT_MustTrip_before}         ${2030.5FilesDir}/2030_5_Enable_Order_OpModLFRT_MustTrip_BeforeSettings.xml
${config_enableOrder_opmodLFRT_MayTrip_after}           ${2030.5FilesDir}/2030_5_Enable_Order_OpModLFRT_MayTrip_AfterSettings.xml
${config_enableOrder_opmodLFRT_MayTrip_before}          ${2030.5FilesDir}/2030_5_Enable_Order_OpModLFRT_MayTrip_BeforeSettings.xml

${config_enableOrder_opmodHFRT_MustTrip_after}          ${2030.5FilesDir}/2030_5_Enable_Order_OpModHFRT_MustTrip_AfterSettings.xml
${config_enableOrder_opmodHFRT_MustTrip_before}         ${2030.5FilesDir}/2030_5_Enable_Order_OpModHFRT_MustTrip_BeforeSettings.xml
${config_enableOrder_opmodHFRT_MayTrip_after}           ${2030.5FilesDir}/2030_5_Enable_Order_OpModHFRT_MayTrip_AfterSettings.xml
${config_enableOrder_opmodHFRT_MayTrip_before}          ${2030.5FilesDir}/2030_5_Enable_Order_OpModHFRT_MayTrip_BeforeSettings.xml

${config_enableOrder_LVRTCommon_after}                  ${2030.5FilesDir}/2030_5_Enable_Order_LVRTCommon_AfterSettings.xml
${config_enableOrder_LVRTCommon_before}                 ${2030.5FilesDir}/2030_5_Enable_Order_LVRTCommon_BeforeSettings.xml
${config_enableOrder_LVRTCommon_noPreference}           ${2030.5FilesDir}/2030_5_Enable_Order_LVRTCommon_NoPreference.xml
${config_enableOrder_HVRTCommon_after}                  ${2030.5FilesDir}/2030_5_Enable_Order_HVRTCommon_AfterSettings.xml
${config_enableOrder_HVRTCommon_before}                 ${2030.5FilesDir}/2030_5_Enable_Order_HVRTCommon_BeforeSettings.xml
${config_enableOrder_HVRTCommon_noPreference}           ${2030.5FilesDir}/2030_5_Enable_Order_HVRTCommon_NoPreference.xml
${config_enableOrder_LFRTCommon_after}                  ${2030.5FilesDir}/2030_5_Enable_Order_LFRTCommon_AfterSettings.xml
${config_enableOrder_LFRTCommon_before}                 ${2030.5FilesDir}/2030_5_Enable_Order_LFRTCommon_BeforeSettings.xml
${config_enableOrder_LFRTCommon_noPreference}           ${2030.5FilesDir}/2030_5_Enable_Order_LFRTCommon_NoPreference.xml
${config_enableOrder_HFRTCommon_after}                  ${2030.5FilesDir}/2030_5_Enable_Order_HFRTCommon_AfterSettings.xml
${config_enableOrder_HFRTCommon_before}                 ${2030.5FilesDir}/2030_5_Enable_Order_HFRTCommon_BeforeSettings.xml
${config_enableOrder_HFRTCommon_noPreference}           ${2030.5FilesDir}/2030_5_Enable_Order_HFRTCommon_NoPreference.xml

#Server Configuration files
${db_srv_enableOrder}                                   ${serverdbDir}/2030_5_srv_enableOrder.xml
${db_srv_ScheduledControls}                             ${serverdbDir}/2030_5_ScheduledControls_enableOrder.xml

#Sunspec Model conf
${sunspecConfig_enableOrder}                            ${2030.5FilesDir}/dev_map_700Series.xml

# Point Info Column Indexes
${pointInfo_FunctionSet_DataSetColIdx}                        0
${pointInfo_ModelNoColIdx}                                    1
${pointInfo_PointIDColIdx}                                    2
${pointInfo_BlockColIdx}                                      3
${pointInfo_BlockNoColIdx}                                    4
${pointInfo_expValueColIdx}                                   5

*** Keywords ***
## TEST TEMPLATE ###########################################################################################################################

Test Enable order
    [Arguments]    ${configuration}    ${flexibleFunctionOrder}    @{PointList_inOrder}
    delete communication logs

    Wait Until Keyword Succeeds    10x    2s    Check whether process port listening    portFwder    5002    1

    Set 2030.5 ip and sunspec ip in configuration file    ${configuration}
    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    
    Include registers    ${PointList_inOrder}

    Wait Until Keyword Succeeds    10x    2s    Check whether process port established    sgl.hex    5002       #To Ensure that the connection to sunspec simulator through forwarder is success.
    Waiting till all points are written
    check Enable order    ${flexibleFunctionOrder}

############################################################################################################################################

Create register list
    # register addresses                                        #FunctionSet_DataSet                      ModelNo     PointID             Block           BlockNo     value
    ${reg_opModFixedVar_value}                  create list     opModFixedVar_value                       ${704}      VarSet              fixed           ${0}        ${15}
    ${reg_opModFixedVar_refType}                create list     opModFixedVar_refType                     ${704}      VarSetMod           fixed           ${0}        ${1}
    ${reg_opModFixedVar_enable}                 create list     opModFixedVar_enable                      ${704}      VarSetEna           fixed           ${0}        ${1}
    
    ${reg_opModFixedPFAbsorbW_displacement}     create list     opModFixedPFAbsorbW_displacement          ${704}      PFWAbs.PF           fixed           ${0}        ${8}
    ${reg_opModFixedPFAbsorbW_enable}           create list     opModFixedPFAbsorbW_enable                ${704}      PFWAbsEna           fixed           ${0}        ${1}
    
    ${reg_opModFixedPFInjectW_displacement}     create list     opModFixedPFInjectW_displacement          ${704}      PFWInj.PF           fixed           ${0}        ${9}
    ${reg_opModFixedPFInjectW_enable}           create list     opModFixedPFInjectW_enable                ${704}      PFWInjEna           fixed           ${0}        ${1}

    ${reg_opModMaxLimW_ActivePower}             create list     opModMaxLimW_ActivePower                  ${704}      WMaxLimPct          fixed           ${0}        ${50}
    ${reg_opModMaxLimW_enable}                  create list     opModMaxLimW_enable                       ${704}      WMaxLimPctEna       fixed           ${0}        ${1}

    ${reg_opModFixedW_ActivePower}              create list     opModFixedW_ActivePower                   ${704}      WSet                fixed           ${0}        ${60}
    ${reg_opModFixedW_enable}                   create list     opModFixedW_enable                        ${704}      WSetEna             fixed           ${0}        ${1}
    
    ${reg_opModFreqDroop_dBOF}                  create list     opModFreqDroop_dBOF                       ${711}      DbOf                repeating       ${1}        ${60}
    ${reg_opModFreqDroop_dBUF}                  create list     opModFreqDroop_dBUF                       ${711}      DbUf                repeating       ${1}        ${40}
    ${reg_opModFreqDroop_kOF}                   create list     opModFreqDroop_kOF                        ${711}      KOf                 repeating       ${1}        ${70}
    ${reg_opModFreqDroop_kUF}                   create list     opModFreqDroop_kUF                        ${711}      KUf                 repeating       ${1}        ${30}
    ${reg_opModFreqDroop_openLoopTms}           create list     opModFreqDroop_openLoopTms                ${711}      RspTms              repeating       ${1}        ${70}
    ${reg_opModFreqDroop_enable}                create list     opModFreqDroop_enable                     ${711}      Ena                 fixed           ${0}        ${1}
    
    ${reg_opModVoltVar_enable}                  create list     opModVoltVar_enable                       ${705}      Ena                 fixed           ${0}        ${1}
    ${reg_opModVoltVar_ActCrvIndx}              create list     opModVoltVar_ActCrvIndx                   ${705}      AdptCrvReq          fixed           ${0}        ${1}
    ${reg_opModVoltVar_ActPt}                   create list     opModVoltVar_ActPt                        ${705}      ActPt               repeating       ${1}        ${10}
    ${reg_opModVoltVar_VarRef}                  create list     opModVoltVar_VarRef                       ${705}      DeptRef             repeating       ${1}        ${0}
    ${reg_opModVoltVar_VRef}                    create list     opModVoltVar_VRef                         ${705}      VRef                repeating       ${1}        ${0}
    ${reg_opModVoltVar_VRefAutoEna}             create list     opModVoltVar_VRefAutoEna                  ${705}      VRefAutoEna         repeating       ${1}        ${0}
    ${reg_opModVoltVar_VRefAutoTms}             create list     opModVoltVar_VRefAutoTms                  ${705}      VRefAutoTms         repeating       ${1}        ${1}
    ${reg_opModVoltVar_OpenLoopTms}             create list     opModVoltVar_OpenLoopTms                  ${705}      RspTms              repeating       ${1}        ${10}
    ${reg_opModVoltVar_CrvV1}                   create list     opModVoltVar_CrvV1                        ${705}      Crv.Pt.V1           repeating       ${1}        ${1}

    ${reg_opModVoltWatt_enable}                 create list     opModVoltWatt_enable                      ${706}      Ena                 fixed           ${0}        ${1}
    ${reg_opModVoltWatt_ActCrvIndx}             create list     opModVoltWatt_ActCrvIndx                  ${706}      AdptCrvReq          fixed           ${0}        ${1}
    ${reg_opModVoltWatt_ActPt}                  create list     opModVoltWatt_ActPt                       ${706}      ActPt               repeating       ${1}        ${10}
    ${reg_opModVoltWatt_WRef}                   create list     opModVoltWatt_WRef                        ${706}      DeptRef             repeating       ${1}        ${0}
    ${reg_opModVoltWatt_OpenLoopTms}            create list     opModVoltWatt_OpenLoopTms                 ${706}      RspTms              repeating       ${1}        ${10}
    ${reg_opModVoltWatt_CrvV1}                  create list     opModVoltWatt_CrvV1                       ${706}      Crv.Pt.V1           repeating       ${1}        ${1}

    ${reg_opModWattVar_enable}                  create list     opModWattVar_enable                      ${712}      Ena                 fixed           ${0}        ${1}
    ${reg_opModWattVar_ActCrvIndx}              create list     opModWattVar_ActCrvIndx                  ${712}      AdptCrvReq          fixed           ${0}        ${1}
    ${reg_opModWattVar_ActPt}                   create list     opModWattVar_ActPt                       ${712}      ActPt               repeating       ${1}        ${10}
    ${reg_opModWattVar_VarRef}                  create list     opModWattVar_VarRef                      ${712}      DeptRef             repeating       ${1}        ${0}
    ${reg_opModWattVar_CrvW1}                   create list     opModWattVar_CrvW1                       ${712}      Crv.Pt.W1           repeating       ${1}        ${1}

    ${reg_opModLVRT_enable}                     create list     opModLVRT_enable                         ${707}      Ena                   fixed           ${0}        ${1}
    ${reg_opModLVRT_ActCrvIndx}                 create list     opModLVRT_ActCrvIndx                     ${707}      AdptCrvReq            fixed           ${0}        ${1}
    ${reg_opModLVRT_MustTripActPt}              create list     opModLVRT_MustTripActPt                  ${707}      Crv.MustTrip.ActPt    repeating       ${1}        ${10}
    ${reg_opModLVRT_MustTripCrvV1}              create list     opModLVRT_MustTripCrvV1                  ${707}      Crv.MustTrip.Pt.V1    repeating       ${1}        ${1}
    ${reg_opModLVRT_MayTripActPt}               create list     opModLVRT_MayTripActPt                   ${707}      Crv.MayTrip.ActPt     repeating       ${1}        ${10}
    ${reg_opModLVRT_MayTripCrvV1}               create list     opModLVRT_MayTripCrvV1                   ${707}      Crv.MayTrip.Pt.V1     repeating       ${1}        ${1}
    ${reg_opModLVRT_MomentaryActPt}             create list     opModLVRT_MomentaryActPt                 ${707}      Crv.MomCess.ActPt     repeating       ${1}        ${10}
    ${reg_opModLVRT_MomentaryCrvV1}             create list     opModLVRT_MomentaryCrvV1                 ${707}      Crv.MomCess.Pt.V1     repeating       ${1}        ${1}

    ${reg_opModHVRT_enable}                     create list     opModHVRT_enable                         ${708}      Ena                   fixed           ${0}        ${1}
    ${reg_opModHVRT_ActCrvIndx}                 create list     opModHVRT_ActCrvIndx                     ${708}      AdptCrvReq            fixed           ${0}        ${1}
    ${reg_opModHVRT_MustTripActPt}              create list     opModHVRT_MustTripActPt                  ${708}      Crv.MustTrip.ActPt    repeating       ${1}        ${10}
    ${reg_opModHVRT_MustTripCrvV1}              create list     opModHVRT_MustTripCrvV1                  ${708}      Crv.MustTrip.Pt.V1    repeating       ${1}        ${1}
    ${reg_opModHVRT_MayTripActPt}               create list     opModHVRT_MayTripActPt                   ${708}      Crv.MayTrip.ActPt     repeating       ${1}        ${10}
    ${reg_opModHVRT_MayTripCrvV1}               create list     opModHVRT_MayTripCrvV1                   ${708}      Crv.MayTrip.Pt.V1     repeating       ${1}        ${1}
    ${reg_opModHVRT_MomentaryActPt}             create list     opModHVRT_MomentaryActPt                 ${708}      Crv.MomCess.ActPt     repeating       ${1}        ${10}
    ${reg_opModHVRT_MomentaryCrvV1}             create list     opModHVRT_MomentaryCrvV1                 ${708}      Crv.MomCess.Pt.V1     repeating       ${1}        ${1}

    ${reg_opModLFRT_enable}                     create list     opModLFRT_enable                         ${709}      Ena                    fixed           ${0}        ${1}
    ${reg_opModLFRT_ActCrvIndx}                 create list     opModLFRT_ActCrvIndx                     ${709}      AdptCrvReq             fixed           ${0}        ${1}
    ${reg_opModLFRT_MustTripActPt}              create list     opModLFRT_MustTripActPt                  ${709}      Crv.MustTrip.ActPt     repeating       ${1}        ${10}
    ${reg_opModLFRT_MustTripCrvHz1}             create list     opModLFRT_MustTripCrvHz1                 ${709}      Crv.MustTrip.Pt.Hz1    repeating       ${1}        ${1}
    ${reg_opModLFRT_MayTripActPt}               create list     opModLFRT_MayTripActPt                   ${709}      Crv.MayTrip.ActPt      repeating       ${1}        ${10}
    ${reg_opModLFRT_MayTripCrvHz1}              create list     opModLFRT_MayTripCrvHz1                  ${709}      Crv.MayTrip.Pt.Hz1     repeating       ${1}        ${1}

    ${reg_opModHFRT_enable}                     create list     opModHFRT_enable                         ${710}      Ena                    fixed           ${0}        ${1}
    ${reg_opModHFRT_ActCrvIndx}                 create list     opModHFRT_ActCrvIndx                     ${710}      AdptCrvReq             fixed           ${0}        ${1}
    ${reg_opModHFRT_MustTripActPt}              create list     opModHFRT_MustTripActPt                  ${710}      Crv.MustTrip.ActPt     repeating       ${1}        ${10}
    ${reg_opModHFRT_MustTripCrvHz1}             create list     opModHFRT_MustTripCrvHz1                 ${710}      Crv.MustTrip.Pt.Hz1    repeating       ${1}        ${1}
    ${reg_opModHFRT_MayTripActPt}               create list     opModHFRT_MayTripActPt                   ${710}      Crv.MayTrip.ActPt      repeating       ${1}        ${10}
    ${reg_opModHFRT_MayTripCrvHz1}              create list     opModHFRT_MayTripCrvHz1                  ${710}      Crv.MayTrip.Pt.Hz1     repeating       ${1}        ${1}

    set suite variable    ${reg_opModFixedVar_value}
    set suite variable    ${reg_opModFixedVar_refType}
    set suite variable    ${reg_opModFixedVar_enable}
    set suite variable    ${reg_opModFixedPFAbsorbW_displacement}
    set suite variable    ${reg_opModFixedPFAbsorbW_enable}
    set suite variable    ${reg_opModFixedPFInjectW_displacement}
    set suite variable    ${reg_opModFixedPFInjectW_enable}
    set suite variable    ${reg_opModMaxLimW_ActivePower}
    set suite variable    ${reg_opModMaxLimW_enable}
    set suite variable    ${reg_opModFixedW_ActivePower}
    set suite variable    ${reg_opModFixedW_enable}
    set suite variable    ${reg_opModFreqDroop_dBOF}
    set suite variable    ${reg_opModFreqDroop_dBUF}
    set suite variable    ${reg_opModFreqDroop_kOF}
    set suite variable    ${reg_opModFreqDroop_kUF}
    set suite variable    ${reg_opModFreqDroop_openLoopTms}
    set suite variable    ${reg_opModFreqDroop_enable}
    set suite variable    ${reg_opModVoltVar_enable}     
    set suite variable    ${reg_opModVoltVar_ActCrvIndx} 
    set suite variable    ${reg_opModVoltVar_ActPt}      
    set suite variable    ${reg_opModVoltVar_VarRef}     
    set suite variable    ${reg_opModVoltVar_VRef}       
    set suite variable    ${reg_opModVoltVar_VRefAutoEna}
    set suite variable    ${reg_opModVoltVar_VRefAutoTms}
    set suite variable    ${reg_opModVoltVar_OpenLoopTms}
    set suite variable    ${reg_opModVoltVar_CrvV1}
    set suite variable    ${reg_opModVoltWatt_enable}     
    set suite variable    ${reg_opModVoltWatt_ActCrvIndx} 
    set suite variable    ${reg_opModVoltWatt_ActPt}      
    set suite variable    ${reg_opModVoltWatt_WRef}
    set suite variable    ${reg_opModVoltWatt_OpenLoopTms}
    set suite variable    ${reg_opModVoltWatt_CrvV1}      
    set suite variable    ${reg_opModWattVar_enable}     
    set suite variable    ${reg_opModWattVar_ActCrvIndx} 
    set suite variable    ${reg_opModWattVar_ActPt}      
    set suite variable    ${reg_opModWattVar_VarRef}
    set suite variable    ${reg_opModWattVar_CrvW1} 

    set suite variable    ${reg_opModLVRT_enable}
    set suite variable    ${reg_opModLVRT_ActCrvIndx}
    set suite variable    ${reg_opModLVRT_MustTripActPt}
    set suite variable    ${reg_opModLVRT_MustTripCrvV1}
    set suite variable    ${reg_opModLVRT_MayTripActPt}
    set suite variable    ${reg_opModLVRT_MayTripCrvV1}
    set suite variable    ${reg_opModLVRT_MomentaryActPt}
    set suite variable    ${reg_opModLVRT_MomentaryCrvV1}

    set suite variable    ${reg_opModHVRT_enable}
    set suite variable    ${reg_opModHVRT_ActCrvIndx}
    set suite variable    ${reg_opModHVRT_MustTripActPt}
    set suite variable    ${reg_opModHVRT_MustTripCrvV1}
    set suite variable    ${reg_opModHVRT_MayTripActPt}
    set suite variable    ${reg_opModHVRT_MayTripCrvV1}
    set suite variable    ${reg_opModHVRT_MomentaryActPt}
    set suite variable    ${reg_opModHVRT_MomentaryCrvV1}

    set suite variable    ${reg_opModLFRT_enable}
    set suite variable    ${reg_opModLFRT_ActCrvIndx}
    set suite variable    ${reg_opModLFRT_MustTripActPt}
    set suite variable    ${reg_opModLFRT_MustTripCrvHz1}
    set suite variable    ${reg_opModLFRT_MayTripActPt}
    set suite variable    ${reg_opModLFRT_MayTripCrvHz1} 

    set suite variable    ${reg_opModHFRT_enable}
    set suite variable    ${reg_opModHFRT_ActCrvIndx}
    set suite variable    ${reg_opModHFRT_MustTripActPt}
    set suite variable    ${reg_opModHFRT_MustTripCrvHz1}
    set suite variable    ${reg_opModHFRT_MayTripActPt}
    set suite variable    ${reg_opModHFRT_MayTripCrvHz1}

Include registers
    [Arguments]    @{ArgPointList}
    Set test variable    ${PointList}     ${ArgPointList}[0]

get register address list
    ${registerOrderList}=    create list
    FOR   ${Point}    IN    @{PointList}
        ${offset}=    Get overall offset of the point    ${Point}[1]    ${Point}[2]    ${Point}[3]    ${Point}[4]
        Append To List    ${registerOrderList}    ${offset}
    END
    Log    ${registerOrderList}    formatter=repr
    [Return]    ${registerOrderList}

get point names Dictionary
    ${registerMetaDataDict}=    Create Dictionary

    ${no of points}=    Get Length    ${PointList}
    FOR   ${Point}    IN RANGE   ${no of points}
        ${pointInfo}=    Get From List    ${PointList}    ${Point}
        ${pointName}=    Get From List    ${pointInfo}    ${pointInfo_FunctionSet_DataSetColIdx}
        ${index}=    Convert to string    ${Point}
        set to Dictionary    ${registerMetaDataDict}    ${index}=${pointName}
    END
    Log    ${registerMetaDataDict}    formatter=repr
    [Return]    ${registerMetaDataDict}

get point IDs Dictionary
    ${registerMetaDataDict}=    Create Dictionary

    ${no of points}=    Get Length    ${PointList}
    FOR   ${Point}    IN RANGE   ${no of points}
        ${pointInfo}=    Get From List    ${PointList}    ${Point}
        ${pointID}=      Get From List    ${pointInfo}    ${pointInfo_PointIDColIdx}
        ${index}=    Convert to string    ${Point}
        set to Dictionary    ${registerMetaDataDict}    ${index}=${pointID}
    END
    Log    ${registerMetaDataDict}    formatter=repr
    [Return]    ${registerMetaDataDict}

Waiting till all points are written
    ${counter}    Set Variable    0
    FOR    ${Point}    IN    @{PointList}
        ${counter}=    Evaluate    ${counter} + 1
        Run Keyword If    ${counter} == 1    verify command is being written to point    ${Point}[${pointInfo_ModelNoColIdx}]    ${Point}[${pointInfo_PointIDColIdx}]    ${Point}[${pointInfo_BlockColIdx}]    ${Point}[${pointInfo_BlockNoColIdx}]    ${Point}[${pointInfo_expValueColIdx}]    ${TRUE}
        ...    ELSE    verify command is being written to point    ${Point}[${pointInfo_ModelNoColIdx}]    ${Point}[${pointInfo_PointIDColIdx}]    ${Point}[${pointInfo_BlockColIdx}]    ${Point}[${pointInfo_BlockNoColIdx}]    ${Point}[${pointInfo_expValueColIdx}]
    END

check Partial Match for Register Lists
    [Arguments]    ${expList}    ${recvList}    ${pointIDsDict}    ${errorMsg}=None
    ${unmatchedRegisterList} =    Create List

    ${are_equal}=    Evaluate    ${expList} == ${recvList}
    Run Keyword and Return if    ${are_equal}    Log    Both the lists are equal
    ${count_match}=   Evaluate    len(${expList}) == len(${recvList})
    Run Keyword and Return if    not ${count_match}    Fail    Length of the lists are not equal

    FOR    ${pIndx}    ${pID}    IN    &{pointIDsDict}
        Log    Key: ${pIndx}, Value: ${pID}
        Run Keyword if    "${pID}" == "Ena" or "${pID}" == "AdptCrvReq"    Should Be Equal As Integers    ${expList}[${pIndx}]    ${recvList}[${pIndx}]
        ...    ELSE    Append To List    ${unmatchedRegisterList}    ${expList}[${pIndx}]
    END
    Log    Unmatched Registers: ${unmatchedRegisterList}
    ${contains_all_unmatched}=  Evaluate    set(${unmatchedRegisterList}).issubset(set(${recvList}))
    Run Keyword If    not ${contains_all_unmatched}    Fail    ${errorMsg}
    ...    ELSE    Log    ${TEST NAME}: Recieved List's Order not as expected    level=WARN

check Enable order
    [Arguments]    ${flexibleFunctionOrder}
    ${watchlist}=    portForwarder get watchlist
    ${watchlist}=    Convert string to JSON    ${watchlist}
    ${watchlist}=    Get From Dictionary    ${watchlist}    watchdata
    @{registerOrderList}=    get register address list
    Log    ${registerOrderList}    formatter=repr
    Log    ${watchlist}    formatter=repr
    ${watchlist_order}=    Create list
    FOR    ${frameInfo}    IN    @{watchlist}
        ${register}=    Get From Dictionary    ${frameInfo}    register
        ${command}=    Get From Dictionary    ${frameInfo}    command
        Run keyword If    $register in $registerOrderList and $command == 16    Append To List    ${watchlist_order}    ${register}
    END
    Log    ${watchlist_order}    formatter=repr
    ${names} =     get point names Dictionary
    ${pointIDs} =    get point IDs Dictionary
    
    IF    not ${flexibleFunctionOrder}
        Lists Should Be Equal    ${registerOrderList}    ${watchlist_order}    msg=Order not as expected ${\n}Expected register order != written order    names=${names}
    ELSE
        check Partial Match for Register Lists    ${registerOrderList}    ${watchlist_order}    ${pointIDs}    errorMsg=Contents of the lists do not match each other.
    END

*** Test Cases ***
#Test case Name                                                    #Configuration file           #Flexible Function Order   # point list in the order in which it is written
Ieee2030.5-DirectClient-EnableOrder-opModFixedPFAbsorbW-After      ${config_enableOrder}                        False       ${reg_opModFixedPFAbsorbW_displacement}
    ...                                                                                                                     ${reg_opModFixedPFAbsorbW_enable}

Ieee2030.5-DirectClient-EnableOrder-opModFixedPFAbsorbW-Before     ${config_enableOrder_before}                 False       ${reg_opModFixedPFAbsorbW_enable}
    ...                                                                                                                     ${reg_opModFixedPFAbsorbW_displacement}

Ieee2030.5-DirectClient-EnableOrder-opModFixedPFInjectW-After      ${config_enableOrder}                        False       ${reg_opModFixedPFInjectW_displacement}
    ...                                                                                                                     ${reg_opModFixedPFInjectW_enable}

Ieee2030.5-DirectClient-EnableOrder-opModFixedPFInjectW-Before     ${config_enableOrder_before}                 False       ${reg_opModFixedPFInjectW_enable}
    ...                                                                                                                     ${reg_opModFixedPFInjectW_displacement}

Ieee2030.5-DirectClient-EnableOrder-opModFixedVar-After            ${config_enableOrder}                        False       ${reg_opModFixedVar_refType}
    ...                                                                                                                     ${reg_opModFixedVar_value}
    ...                                                                                                                     ${reg_opModFixedVar_enable}

Ieee2030.5-DirectClient-EnableOrder-opModFixedVar-Before           ${config_enableOrder_before}                 False       ${reg_opModFixedVar_enable}
    ...                                                                                                                     ${reg_opModFixedVar_refType}
    ...                                                                                                                     ${reg_opModFixedVar_value}

Ieee2030.5-DirectClient-EnableOrder-OpModMaxLimW-After             ${config_enableOrder_opmodMaxLimW_after}         False       ${reg_opModMaxLimW_ActivePower}
    ...                                                                                                                         ${reg_opModMaxLimW_enable}

Ieee2030.5-DirectClient-EnableOrder-OpModMaxLimW-NoOrder           ${config_enableOrder_opmodMaxLimW_noOrder}       False       ${reg_opModMaxLimW_enable}

Ieee2030.5-DirectClient-EnableOrder-OpModMaxLimW-Before            ${config_enableOrder_opmodMaxLimW_before}        False       ${reg_opModMaxLimW_enable}
    ...                                                                                                                         ${reg_opModMaxLimW_ActivePower}

Ieee2030.5-DirectClient-EnableOrder-OpModFixedW-After              ${config_enableOrder_opmodFixedW_after}          False       ${reg_opModFixedW_ActivePower}
    ...                                                                                                                         ${reg_opModFixedW_enable}

Ieee2030.5-DirectClient-EnableOrder-OpModFixedW-NoOrder            ${config_enableOrder_opmodFixedW_noOrder}        False       ${reg_opModFixedW_enable}
    ...                                                                                                                         ${reg_opModFixedW_ActivePower}

Ieee2030.5-DirectClient-EnableOrder-OpModFixedW-Before             ${config_enableOrder_opmodFixedW_before}         False       ${reg_opModFixedW_enable}
    ...                                                                                                                         ${reg_opModFixedW_ActivePower}

Ieee2030.5-DirectClient-EnableOrder-OpModFreqDroop-After           ${config_enableOrder_opmodFreqDroop_after}       False       ${reg_opModFreqDroop_dBOF}
    ...                                                                                                                         ${reg_opModFreqDroop_enable}

Ieee2030.5-DirectClient-EnableOrder-OpModFreqDroop-NoOrder         ${config_enableOrder_opmodFreqDroop_noOrder}     False       ${reg_opModFreqDroop_enable}
    ...                                                                                                                         ${reg_opModFreqDroop_dBOF}

Ieee2030.5-DirectClient-EnableOrder-OpModFreqDroop-Before          ${config_enableOrder_opmodFreqDroop_before}      False       ${reg_opModFreqDroop_enable}
    ...                                                                                                                         ${reg_opModFreqDroop_dBOF}

Ieee2030.5-DirectClient-EnableOrder-OpModVoltVar-After              ${config_enableOrder_opmodVoltVar_after}        False       ${reg_opModVoltVar_ActPt}
    ...                                                                                                                         ${reg_opModVoltVar_VRef}
    ...                                                                                                                         ${reg_opModVoltVar_VRefAutoEna}
    ...                                                                                                                         ${reg_opModVoltVar_CrvV1}
    ...                                                                                                                         ${reg_opModVoltVar_ActCrvIndx}
    ...                                                                                                                         ${reg_opModVoltVar_enable}

Ieee2030.5-DirectClient-EnableOrder-OpModVoltVar-Before             ${config_enableOrder_opmodVoltVar_before}       False       ${reg_opModVoltVar_enable}
    ...                                                                                                                         ${reg_opModVoltVar_ActPt}
    ...                                                                                                                         ${reg_opModVoltVar_VRef}
    ...                                                                                                                         ${reg_opModVoltVar_VRefAutoEna}
    ...                                                                                                                         ${reg_opModVoltVar_CrvV1}
    ...                                                                                                                         ${reg_opModVoltVar_ActCrvIndx}
    
Ieee2030.5-DirectClient-EnableOrder-OpModVoltWatt-After             ${config_enableOrder_opmodVoltWatt_after}       False       ${reg_opModVoltWatt_ActPt}
    ...                                                                                                                         ${reg_opModVoltWatt_CrvV1}
    ...                                                                                                                         ${reg_opModVoltWatt_ActCrvIndx}
    ...                                                                                                                         ${reg_opModVoltWatt_enable}

Ieee2030.5-DirectClient-EnableOrder-OpModVoltWatt-Before            ${config_enableOrder_opmodVoltWatt_before}      False       ${reg_opModVoltWatt_enable}
    ...                                                                                                                         ${reg_opModVoltWatt_ActPt}
    ...                                                                                                                         ${reg_opModVoltWatt_CrvV1}
    ...                                                                                                                         ${reg_opModVoltWatt_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-OpModWattVar-After              ${config_enableOrder_opmodWattVar_after}        False       ${reg_opModWattVar_ActPt}
    ...                                                                                                                         ${reg_opModWattVar_CrvW1}
    ...                                                                                                                         ${reg_opModWattVar_ActCrvIndx}
    ...                                                                                                                         ${reg_opModWattVar_enable}

Ieee2030.5-DirectClient-EnableOrder-OpModWattVar-Before             ${config_enableOrder_opmodWattVar_before}       False       ${reg_opModWattVar_enable}
    ...                                                                                                                         ${reg_opModWattVar_ActPt}
...                                                                                                                             ${reg_opModWattVar_CrvW1}
...                                                                                                                             ${reg_opModWattVar_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-OpModLVRT-MustTrip-After         ${config_enableOrder_opmodLVRT_MustTrip_after}     False       ${reg_opModLVRT_MustTripActPt}
    ...                                                                                                                             ${reg_opModLVRT_ActCrvIndx}
    ...                                                                                                                             ${reg_opModLVRT_enable}

Ieee2030.5-DirectClient-EnableOrder-OpModLVRT-MustTrip-Before        ${config_enableOrder_opmodLVRT_MustTrip_before}    False       ${reg_opModLVRT_enable}
    ...                                                                                                                             ${reg_opModLVRT_MustTripActPt}
    ...                                                                                                                             ${reg_opModLVRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-OpModLVRT-MayTrip-After         ${config_enableOrder_opmodLVRT_MayTrip_after}       False       ${reg_opModLVRT_MayTripActPt}
    ...                                                                                                                             ${reg_opModLVRT_ActCrvIndx}
    ...                                                                                                                             ${reg_opModLVRT_enable}

Ieee2030.5-DirectClient-EnableOrder-OpModLVRT-MayTrip-Before        ${config_enableOrder_opmodLVRT_MayTrip_before}      False       ${reg_opModLVRT_enable}
    ...                                                                                                                             ${reg_opModLVRT_MayTripActPt}
    ...                                                                                                                             ${reg_opModLVRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-OpModLVRT-MomentyCess-After         ${config_enableOrder_opmodLVRT_MomentyCess_after}       False      ${reg_opModLVRT_MomentaryActPt}
    ...                                                                                                                                     ${reg_opModLVRT_ActCrvIndx}
    ...                                                                                                                                     ${reg_opModLVRT_enable}

Ieee2030.5-DirectClient-EnableOrder-OpModLVRT-MomentyCess-Before        ${config_enableOrder_opmodLVRT_MomentyCess_before}      False     ${reg_opModLVRT_enable}
    ...                                                                                                                                     ${reg_opModLVRT_MomentaryActPt}
    ...                                                                                                                                     ${reg_opModLVRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-OpModHVRT-MustTrip-After          ${config_enableOrder_opmodHVRT_MustTrip_after}            False           ${reg_opModHVRT_MustTripActPt}
    ...                                                                                                                                     ${reg_opModHVRT_ActCrvIndx}
    ...                                                                                                                                     ${reg_opModHVRT_enable} 

Ieee2030.5-DirectClient-EnableOrder-OpModHVRT-MustTrip-Before         ${config_enableOrder_opmodHVRT_MustTrip_before}           False          ${reg_opModHVRT_enable}
    ...                                                                                                                                     ${reg_opModHVRT_MustTripActPt}
    ...                                                                                                                                     ${reg_opModHVRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-OpModHVRT-MayTrip-After         ${config_enableOrder_opmodHVRT_MayTrip_after}               False              ${reg_opModHVRT_MayTripActPt}
    ...                                                                                                                                     ${reg_opModHVRT_ActCrvIndx}
    ...                                                                                                                                     ${reg_opModHVRT_enable}

Ieee2030.5-DirectClient-EnableOrder-OpModHVRT-MayTrip-Before        ${config_enableOrder_opmodHVRT_MayTrip_before}              False             ${reg_opModHVRT_enable}
    ...                                                                                                                                     ${reg_opModHVRT_MayTripActPt}
    ...                                                                                                                                     ${reg_opModHVRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-OpModHVRT-MomentyCess-After         ${config_enableOrder_opmodHVRT_MomentyCess_after}       False      ${reg_opModHVRT_MomentaryActPt}
    ...                                                                                                                                     ${reg_opModHVRT_ActCrvIndx}
    ...                                                                                                                                     ${reg_opModHVRT_enable}

Ieee2030.5-DirectClient-EnableOrder-OpModHVRT-MomentyCess-Before        ${config_enableOrder_opmodHVRT_MomentyCess_before}      False     ${reg_opModHVRT_enable}
    ...                                                                                                                                     ${reg_opModHVRT_MomentaryActPt}
    ...                                                                                                                                     ${reg_opModHVRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-OpModLFRT-MustTrip-After          ${config_enableOrder_opmodLFRT_MustTrip_after}            False           ${reg_opModLFRT_MustTripActPt}
    ...                                                                                                                                     ${reg_opModLFRT_ActCrvIndx}
    ...                                                                                                                                     ${reg_opModLFRT_enable} 

Ieee2030.5-DirectClient-EnableOrder-OpModLFRT-MustTrip-Before         ${config_enableOrder_opmodLFRT_MustTrip_before}           False          ${reg_opModLFRT_enable}
    ...                                                                                                                                     ${reg_opModLFRT_MustTripActPt}
    ...                                                                                                                                     ${reg_opModLFRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-OpModLFRT-MayTrip-After          ${config_enableOrder_opmodLFRT_MayTrip_after}              False             ${reg_opModLFRT_MayTripActPt}
    ...                                                                                                                                     ${reg_opModLFRT_ActCrvIndx}
    ...                                                                                                                                     ${reg_opModLFRT_enable} 

Ieee2030.5-DirectClient-EnableOrder-OpModLFRT-MayTrip-Before         ${config_enableOrder_opmodLFRT_MayTrip_before}             False            ${reg_opModLFRT_enable}
    ...                                                                                                                                     ${reg_opModLFRT_MayTripActPt}
    ...                                                                                                                                     ${reg_opModLFRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-OpModHFRT-MustTrip-After          ${config_enableOrder_opmodHFRT_MustTrip_after}            False           ${reg_opModHFRT_MustTripActPt}
    ...                                                                                                                                     ${reg_opModHFRT_ActCrvIndx}
    ...                                                                                                                                     ${reg_opModHFRT_enable} 

Ieee2030.5-DirectClient-EnableOrder-OpModHFRT-MustTrip-Before         ${config_enableOrder_opmodHFRT_MustTrip_before}           False          ${reg_opModHFRT_enable}
    ...                                                                                                                                     ${reg_opModHFRT_MustTripActPt}
    ...                                                                                                                                     ${reg_opModHFRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-OpModHFRT-MayTrip-After          ${config_enableOrder_opmodHFRT_MayTrip_after}              False             ${reg_opModHFRT_MayTripActPt}
    ...                                                                                                                                     ${reg_opModHFRT_ActCrvIndx}
    ...                                                                                                                                     ${reg_opModHFRT_enable} 

Ieee2030.5-DirectClient-EnableOrder-OpModHFRT-MayTrip-Before         ${config_enableOrder_opmodHFRT_MayTrip_before}             False       ${reg_opModHFRT_enable}
    ...                                                                                                                                     ${reg_opModHFRT_MayTripActPt}
    ...                                                                                                                                     ${reg_opModHFRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-LVRTCommon-After                  ${config_enableOrder_LVRTCommon_after}            True            ${reg_opModLVRT_MomentaryActPt}
    ...                                                                                                                                 ${reg_opModLVRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModLVRT_enable}
    ...                                                                                                                                 ${reg_opModLVRT_MayTripActPt}
    ...                                                                                                                                 ${reg_opModLVRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModLVRT_enable}
    ...                                                                                                                                 ${reg_opModLVRT_MustTripActPt}
    ...                                                                                                                                 ${reg_opModLVRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModLVRT_enable}

Ieee2030.5-DirectClient-EnableOrder-LVRTCommon-Before                 ${config_enableOrder_LVRTCommon_before}           True            ${reg_opModLVRT_enable}
    ...                                                                                                                                 ${reg_opModLVRT_MomentaryActPt}
    ...                                                                                                                                 ${reg_opModLVRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModLVRT_enable}
    ...                                                                                                                                 ${reg_opModLVRT_MayTripActPt}
    ...                                                                                                                                 ${reg_opModLVRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModLVRT_enable}
    ...                                                                                                                                 ${reg_opModLVRT_MustTripActPt}
    ...                                                                                                                                 ${reg_opModLVRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-LVRTCommon-NoPreference           ${config_enableOrder_LVRTCommon_noPreference}     True            ${reg_opModLVRT_enable}
    ...                                                                                                                                 ${reg_opModLVRT_MomentaryActPt}
    ...                                                                                                                                 ${reg_opModLVRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModLVRT_enable}
    ...                                                                                                                                 ${reg_opModLVRT_MayTripActPt}
    ...                                                                                                                                 ${reg_opModLVRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModLVRT_enable}
    ...                                                                                                                                 ${reg_opModLVRT_MustTripActPt}
    ...                                                                                                                                 ${reg_opModLVRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-HVRTCommon-After                  ${config_enableOrder_HVRTCommon_after}            True            ${reg_opModHVRT_MomentaryActPt}
    ...                                                                                                                                 ${reg_opModHVRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModHVRT_enable}
    ...                                                                                                                                 ${reg_opModHVRT_MayTripActPt}
    ...                                                                                                                                 ${reg_opModHVRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModHVRT_enable}
    ...                                                                                                                                 ${reg_opModHVRT_MustTripActPt}
    ...                                                                                                                                 ${reg_opModHVRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModHVRT_enable}

Ieee2030.5-DirectClient-EnableOrder-HVRTCommon-Before                 ${config_enableOrder_HVRTCommon_before}           True            ${reg_opModHVRT_enable}
    ...                                                                                                                                 ${reg_opModHVRT_MomentaryActPt}
    ...                                                                                                                                 ${reg_opModHVRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModHVRT_enable}
    ...                                                                                                                                 ${reg_opModHVRT_MayTripActPt}
    ...                                                                                                                                 ${reg_opModHVRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModHVRT_enable}
    ...                                                                                                                                 ${reg_opModHVRT_MustTripActPt}
    ...                                                                                                                                 ${reg_opModHVRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-HVRTCommon-NoPreference           ${config_enableOrder_HVRTCommon_noPreference}    True             ${reg_opModHVRT_enable}
    ...                                                                                                                                 ${reg_opModHVRT_MomentaryActPt}
    ...                                                                                                                                 ${reg_opModHVRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModHVRT_enable}
    ...                                                                                                                                 ${reg_opModHVRT_MayTripActPt}
    ...                                                                                                                                 ${reg_opModHVRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModHVRT_enable}
    ...                                                                                                                                 ${reg_opModHVRT_MustTripActPt}
    ...                                                                                                                                 ${reg_opModHVRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-LFRTCommon-After                  ${config_enableOrder_LFRTCommon_after}            True            ${reg_opModLFRT_MayTripActPt}
    ...                                                                                                                                 ${reg_opModLFRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModLFRT_enable}
    ...                                                                                                                                 ${reg_opModLFRT_MustTripActPt}
    ...                                                                                                                                 ${reg_opModLFRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModLFRT_enable}

Ieee2030.5-DirectClient-EnableOrder-LFRTCommon-Before                 ${config_enableOrder_LFRTCommon_before}           True            ${reg_opModLFRT_enable}
    ...                                                                                                                                 ${reg_opModLFRT_MayTripActPt}
    ...                                                                                                                                 ${reg_opModLFRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModLFRT_enable}
    ...                                                                                                                                 ${reg_opModLFRT_MustTripActPt}
    ...                                                                                                                                 ${reg_opModLFRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-LFRTCommon-NoPreference           ${config_enableOrder_LFRTCommon_noPreference}     True            ${reg_opModLFRT_enable}
    ...                                                                                                                                 ${reg_opModLFRT_MayTripActPt}
    ...                                                                                                                                 ${reg_opModLFRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModLFRT_enable}
    ...                                                                                                                                 ${reg_opModLFRT_MustTripActPt}
    ...                                                                                                                                 ${reg_opModLFRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-HFRTCommon-After                  ${config_enableOrder_HFRTCommon_after}            True            ${reg_opModHFRT_MayTripActPt}
    ...                                                                                                                                 ${reg_opModHFRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModHFRT_enable}
    ...                                                                                                                                 ${reg_opModHFRT_MustTripActPt}
    ...                                                                                                                                 ${reg_opModHFRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModHFRT_enable}

Ieee2030.5-DirectClient-EnableOrder-HFRTCommon-Before                 ${config_enableOrder_HFRTCommon_before}           True            ${reg_opModHFRT_enable}
    ...                                                                                                                                 ${reg_opModHFRT_MayTripActPt}
    ...                                                                                                                                 ${reg_opModHFRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModHFRT_enable}
    ...                                                                                                                                 ${reg_opModHFRT_MustTripActPt}
    ...                                                                                                                                 ${reg_opModHFRT_ActCrvIndx}

Ieee2030.5-DirectClient-EnableOrder-HFRTCommon-NoPreference           ${config_enableOrder_HFRTCommon_noPreference}     True            ${reg_opModHFRT_enable}
    ...                                                                                                                                 ${reg_opModHFRT_MayTripActPt}
    ...                                                                                                                                 ${reg_opModHFRT_ActCrvIndx}
    ...                                                                                                                                 ${reg_opModHFRT_enable}
    ...                                                                                                                                 ${reg_opModHFRT_MustTripActPt}
    ...                                                                                                                                 ${reg_opModHFRT_ActCrvIndx}