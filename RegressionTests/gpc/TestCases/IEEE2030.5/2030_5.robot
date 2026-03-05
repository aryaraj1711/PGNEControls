*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../../../fs/GlobalResources/Resource.robot
Resource                ../../../dccp/GlobalResources/Resource.robot
Resource                Resource.robot
Resource                ../../GlobalResources/PortForwarder.robot
Library                 RequestsLibrary
Library                 MQTTLibrary
Library                 Collections
Library                 XML
Library                 ../../../Libs/Utils/sunspec_utils.py
Library                 ../../../Libs/Utils/iputils.py


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    delete communication logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections

*** Variables ***
${broker_address}                                   ${EXT_DEV_IP}
${ext_url}        http://${EXT_DEV_IP}:${8081}
${config_mup}                                       ${2030.5FilesDir}/2030_5_mup.xml 
${config_mup_aggregator}                            ${2030.5FilesDir}/2030_5_mup_aggregator.xml
${config_mup_status}                                ${2030.5FilesDir}/2030_5_status.xml
${config_mup_settings}                              ${2030.5FilesDir}/2030_5_settings.xml
${config_mup_capability}                            ${2030.5FilesDir}/2030_5_capability.xml
${config_mup_availability}                          ${2030.5FilesDir}/2030_5_availability.xml
${config_mup_alarm}                                 ${2030.5FilesDir}/2030_5_alarm.xml
${config_capability_modessupported}                 ${2030.5FilesDir}/2030_5_capability_modessupported.xml
${config_settings_modesenabled}                     ${2030.5FilesDir}/2030_5_settings_modesenabled.xml
${config_capability_staticmodessupported}           ${2030.5FilesDir}/2030_5_capability_modessupported_staticConfiguration.xml
${config_capability_StaticConf}                     ${2030.5FilesDir}/2030_5_capability_StaticConf.xml
${config_capability_StaticConf_RtgMaxW_NoMapping}   ${2030.5FilesDir}/2030_5_capability_StaticConf_RtgMaxWNoMapping.xml
${config_capability_StaticConf_RtgMaxW_Mapping}     ${2030.5FilesDir}/2030_5_capability_StaticConf_RtgMaxWMapping.xml
${db_config_direct_client_mup}                  ${serverdbDir}/2030_5_direct_client_mup.xml
${db_config_aggregator_client_mup}              ${serverdbDir}/2030_5_aggregator_client_mup.xml
${db_config_opmodfixedw_generic}                        ${serverdbDir}/2030_5_srv_opModfixedW_cntrl_generic.xml
${db_cntrl_opmodfixedw_descriptionfieldAbove32bytes}    ${serverdbDir}/2030_5_srv_opModfixedW_cntrl_descrption_above32.xml


${config_enddevicelist}                         ${2030.5FilesDir}/2030_5_aggregator_pollRate_EndDeviceListPollCheck.xml
${db_enddevicelist}                             ${serverdbDir}/2030_5_srv_Aggregator-PollRate-EndDeviceListPollCheck.xml
${sunspecConfig_db}                             ${2030.5FilesDir}/dev_map_controls.xml


${serv_edv_enable}                              ${serverdbDir}/2030_5_srv_Edv_enable.xml
${serv_edv_disable}                              ${serverdbDir}/2030_5_srv_Edv_disable.xml


${meterReading_uri}    readings/
${mrid_1}    6df50c88770fbcfa6895696e7b395189
${mrid_2}    2d6fdbbf0eb13b74cd801a0fd2980f83
${sunspecConfig_status}    ${2030.5FilesDir}/dev_map_status.xml

${db_config_scale_factor}                       ${serverdbDir}/2030_5_srv_ScaleFactor.xml
${config_scale_factor}                          ${2030.5FilesDir}/2030_5_ScaleFactor.xml

${config_power_of_ten_multiplier}               ${2030.5FilesDir}/2030_5_PowerOfTenMultiplier_Base.xml

${dev_map_scalefactor}                          ${2030.5FilesDir}/dev_map_scalefactor.xml

${config_commandreponsetimeout}                  ${2030.5FilesDir}/2030_5_CommandResponseAfterTimeout.xml
${sunspecConfig_db_blank}                        ${2030.5FilesDir}/dev_map_700Series.xml
${db_srv_commandtimeout}                         ${serverdbDir}/2030_5_srv_sunspec_CommandTimeout.xml

${config_dynamicScaleFactor}                     ${2030.5FilesDir}/2030_5_dynamicSunspecScaleFactor.xml
${config_dynamicScaleFactor_MultipleCommands}    ${2030.5FilesDir}/2030_5_dynamicSunspecScaleFactor_MultipleCommands.xml
${config_staticScaleFactor}                      ${2030.5FilesDir}/2030_5_staticSunspecScaleFactor_AnalogOutput.xml
${config_staticScaleFactor_MultipleCommands}     ${2030.5FilesDir}/2030_5_staticSunspecScaleFactor_MultipleCommands.xml
${db_srv_scalefactor_output}                     ${serverdbDir}/2030_5_srv_Sunspec_ScaleFactor.xml
${db_payloadsize}                                ${serverdbDir}/2030_5_payloadsize.xml

${config_postMMR_ErrorHandling}                  ${2030.5FilesDir}/2030_5_postMMR_ErrorHandling.xml
${config_postMMR_ErrorHandling40x}                  ${2030.5FilesDir}/2030_5_postMMR_ErrorHandling40x.xml
${config_postMMR_30s_ErrorHandling}              ${2030.5FilesDir}/2030_5_postMMR_30sPostrate_ErrorHandling.xml

${config_poll_derp_from_dcap_enabled}            ${2030.5FilesDir}/2030_5_EnablePollingDerp.xml
${config_poll_derp_from_dcap_disabled}           ${2030.5FilesDir}/2030_5_DisablePollingDerp.xml
${config_poll_derp_from_dcap_NoTag}              ${2030.5FilesDir}/2030_5_PollDerpFromDcap_NoTag.xml
${config_2030_5_controls_descrption}                ${2030.5FilesDir}/2030_5_config_2030_5_controls_descrption.xml

${config_HrefLengthTest}                         ${2030.5FilesDir}/2030_5_HrefLengthTest.xml

${db_config_hreflengthEqual255}                  ${serverdbDir}/2030_5_srv_LonghrefLen255Characters.xml
${db_config_hreflengthAbove255}                  ${serverdbDir}/2030_5_srv_LonghrefLenAbove255Characters.xml
${db_config_hreflengthBelow255}                  ${serverdbDir}/2030_5_srv_LonghrefLenBelow255Characters.xml
${db_config_hreflengthPutRequest}                ${serverdbDir}/2030_5_srv_LonghrefPutRequestUrl.xml
${db_config_httpresp}                            ${serverdbDir}/2030_5_srv_httpresponse.xml
${config_httpresp}                               ${2030.5FilesDir}/2030_5_direct_httpresponse_config.xml
${db_config_partialresp}                         ${serverdbDir}/2030_5_srv_partialresp.xml
${2030_5_config_partialresp}                     ${2030.5FilesDir}/2030_5_patrialresponse.xml
${2030_5_payload_size}                           ${2030.5FilesDir}/2030_5_payload_size.xml

${2030_5_edv_enable}                           ${2030.5FilesDir}/2030.5_edv_enable.xml
${2030_5_Mqtt_automap_Invst}                     ${2030.5FilesDir}/2030.5_mqtt_automapInvst.xml                          
${2030_5_sunspec_automap_InvSt}                  ${2030.5FilesDir}/2030_sunspec_automapInvSt.xml

${2030_5_mqtt_automap_St}                        ${2030.5FilesDir}/2030_5_mqtt_automap_St.xml
${2030_5_sunspec_automap_St}                     ${2030.5FilesDir}/2030_5_sunspec_automap_St.xml

${db_der_discovery}                              ${serverdbDir}/2030_5_der_capability.xml
${sunspec_blank}                                 ${2030.5FilesDir}/dev_map_700Series.xml

${2030_5_activecontrol_pollrate}                        ${2030.5FilesDir}/2030_5_active_control_pollrate.xml
${2030_5_activecontrol_pollrate_zero}                        ${2030.5FilesDir}/2030_5_active_control_pollrate_zero.xml
${2030_5_activecontrol_pollrate_multi}                        ${2030.5FilesDir}/2030_5_activecontrol_pollrate_multi.xml

${db_srv_ScheduledControls_active}            ${serverdbDir}/2030_5_srv_ScheduledControls_pollrarte.xml
${db_srv_ScheduledControls_active2}            ${serverdbDir}/2030_5_srv_ScheduledControls_pollrarte2.xml
${legacy_config_ScheduledControls_active}            ${serverdbDir}/2030_5_control_pollrate1.xml
${legacy_config_ScheduledControls_active_multi}            ${serverdbDir}/2030_5_control_pollrate2.xml

${db_srv_dcap401}            ${serverdbDir}/2030_5_srv_dcap_401.xml
${2030_5_dcap401}                        ${2030.5FilesDir}/2030_5_dcap_401.xml

${2030_5_zero_pollrate}                        ${2030.5FilesDir}/2030_5_zero_pollrate.xml
${db_srv_nopoll}            ${serverdbDir}/2030_5_srv_All_pollrarte_zero.xml

${scheduleTransferFilesDir}                           ${TestFilesCommonDir}/ScheduleTransfer
${config_blank}                                             ${scheduleTransferFilesDir}/config_blank.xml
*** Keywords ***
get_value_from_simulator_base16
    [Arguments]    ${model}    ${point}    ${block}    ${blockNumber}
    ${point_value}=     get value from simulator    ${model}    ${point}    ${block}    ${blockNumber}
    ${point_value}=     Convert To Integer    ${point_value}    base=16
    [Return]    ${point_value}

get_value_from_simulator_base32
    [Arguments]    ${model}    ${point}    ${block}    ${blockNumber}
    ${point_value}=     get value from simulator    ${model}    ${point}    ${block}    ${blockNumber}
    ${point_value}=     Convert To Integer    ${point_value}    base=32
    [Return]    ${point_value}

get value from sunspec simulator for Direct client Mirror usage point Test
    ${point1_val}=    get_value_from_config    ${101}    A          fixed    ${0}
    ${point2_val}=    get_value_from_config    ${101}    PPVphAB    fixed    ${0}
    ${point3_val}=    get_value_from_config    ${101}    Hz         fixed    ${0}
    ${point4_val}=    get_value_from_config    ${101}    PF         fixed    ${0}
    ${point5_val}=    get_value_from_config    ${101}    W          fixed    ${0}
    ${point6_val}=    get_value_from_config    ${101}    VA         fixed    ${0}
    ${point7_val}=    get_value_from_config    ${101}    VAr        fixed    ${0}
    ${point8_val}=    get_value_from_simulator_base16    ${101}    TmpCab     fixed    ${0}
    ${point9_val}=    get_value_from_simulator_base16    ${63001}    int16_1    fixed    ${0}
    ${point10_val}=    get_value_from_simulator_base16    ${63001}    int16_2    fixed    ${0}
    ${point11_val}=    get_value_from_simulator_base16    ${63001}    int16_3    fixed    ${0}
    ${point12_val}=    get_value_from_simulator_base16    ${63001}    int16_4    fixed    ${0}
    ${point13_val}=    get_value_from_simulator_base16    ${63001}    int16_5    fixed    ${0}
    ${point14_val}=    get_value_from_simulator_base16    ${63001}    int16_u    fixed    ${0}
    ${point15_val}=    get_value_from_simulator_base16    ${63001}    uint16_1    fixed    ${0}
    ${point16_val}=    get_value_from_simulator_base16    ${63001}    uint16_2    fixed    ${0}
    ${point17_val}=    get_value_from_simulator_base16    ${63001}    uint16_3    fixed    ${0}
    ${point18_val}=    get_value_from_simulator_base16    ${63001}    uint16_4    fixed    ${0}
    ${point19_val}=    get_value_from_simulator_base16    ${63001}    uint16_5    fixed    ${0}
    ${point20_val}=    get_value_from_simulator_base16    ${63001}    uint16_u    fixed    ${0}
    ${point21_val}=    get_value_from_simulator_base32    ${63001}    int32_1    fixed    ${0}
    ${point22_val}=    get_value_from_simulator_base32    ${63001}    int32_2    fixed    ${0}
    ${point23_val}=    get_value_from_simulator_base32    ${63001}    int32_3    fixed    ${0}
    ${point24_val}=    get_value_from_simulator_base32    ${63001}    int32_4    fixed    ${0}
    ${point25_val}=    get_value_from_simulator_base32    ${63001}    uint32_1    fixed    ${0}
    ${point26_val}=    get_value_from_simulator_base32    ${63001}    uint32_2    fixed    ${0}
    ${point27_val}=    get_value_from_simulator_base32    ${63001}    uint32_3    fixed    ${0}
    ${point28_val}=    get_value_from_simulator_base32    ${63001}    uint32_4    fixed    ${0}
    ${point29_val}=    get_value_from_simulator_base32    ${63001}    uint32_5    fixed    ${0}


    ${point1_val}=    Convert To Number    ${point1_val}    precision=${0}
    ${point2_val}=    Convert To Number    ${point2_val}    precision=${0}
    ${point3_val}=    Convert To Number    ${point3_val}    precision=${0}
    ${point4_val}=    Convert To Number    ${point4_val}    precision=${0}
    ${point5_val}=    Convert To Number    ${point5_val}    precision=${0}
    ${point6_val}=    Convert To Number    ${point6_val}    precision=${0}
    ${point7_val}=    Convert To Number    ${point7_val}    precision=${0}
    ${point8_val}=    Convert To Number    ${point8_val}    precision=${0}
    ${point9_val}=     Convert To Number    ${point9_val}    precision=${0}
    ${point10_val}=    Convert To Number    ${point10_val}    precision=${0}
    ${point11_val}=    Convert To Number    ${point11_val}    precision=${0}
    ${point12_val}=    Convert To Number    ${point12_val}    precision=${0}
    ${point13_val}=    Convert To Number    ${point13_val}    precision=${0}
    ${point14_val}=    Convert To Number    ${point14_val}    precision=${0}
    ${point15_val}=    Convert To Number    ${point15_val}    precision=${0}
    ${point16_val}=    Convert To Number    ${point16_val}    precision=${0}
    ${point17_val}=    Convert To Number    ${point17_val}    precision=${0}
    ${point18_val}=    Convert To Number    ${point18_val}    precision=${0}
    ${point19_val}=    Convert To Number    ${point19_val}    precision=${0}
    ${point20_val}=    Convert To Number    ${point20_val}    precision=${0}
    ${point21_val}=    Convert To Number    ${point21_val}    precision=${0}
    ${point22_val}=    Convert To Number    ${point22_val}    precision=${0}
    ${point23_val}=    Convert To Number    ${point23_val}    precision=${0}
    ${point24_val}=    Convert To Number    ${point24_val}    precision=${0}
    ${point25_val}=    Convert To Number    ${point25_val}    precision=${0}
    ${point26_val}=    Convert To Number    ${point26_val}    precision=${0}
    ${point27_val}=    Convert To Number    ${point27_val}    precision=${0}
    ${point28_val}=    Convert To Number    ${point28_val}    precision=${0}
    ${point29_val}=    Convert To Number    ${point29_val}    precision=${0}
    set Test Variable    ${point1_val}
    set Test Variable    ${point2_val}
    set Test Variable    ${point3_val}
    set Test Variable    ${point4_val}
    set Test Variable    ${point5_val}
    set Test Variable    ${point6_val}
    set Test Variable    ${point7_val}
    set Test Variable    ${point8_val}
    set Test Variable    ${point9_val}
    set Test Variable    ${point10_val}
    set Test Variable    ${point11_val}
    set Test Variable    ${point12_val}
    set Test Variable    ${point13_val}
    set Test Variable    ${point14_val}
    set Test Variable    ${point15_val}
    set Test Variable    ${point16_val}
    set Test Variable    ${point17_val}
    set Test Variable    ${point18_val}
    set Test Variable    ${point19_val}
    set Test Variable    ${point20_val}
    set Test Variable    ${point21_val}
    set Test Variable    ${point22_val}
    set Test Variable    ${point23_val}
    set Test Variable    ${point24_val}
    set Test Variable    ${point25_val}
    set Test Variable    ${point26_val}
    set Test Variable    ${point27_val}
    set Test Variable    ${point28_val}
    set Test Variable    ${point29_val}

get value from sunspec simulator for aggregator Mirror usage point Test

    ${point1_val}=    get_value_from_config    ${101}    A          fixed    ${0}
    ${point2_val}=    get_value_from_config    ${101}    PPVphAB    fixed    ${0}
    ${point3_val}=    get_value_from_config    ${101}    Hz         fixed    ${0}
    ${point4_val}=    get_value_from_config    ${101}    PF         fixed    ${0}
    ${point5_val}=    get_value_from_config    ${101}    W          fixed    ${0}
    ${point6_val}=    get_value_from_config    ${101}    VA         fixed    ${0}
    ${point7_val}=    get_value_from_config    ${101}    VAr        fixed    ${0}

    ${point8_val}=    get_value_from_config    ${102}    A          fixed    ${0}
    ${point9_val}=    get_value_from_config    ${102}    PPVphAB    fixed    ${0}
    ${point10_val}=    get_value_from_config    ${102}    Hz         fixed    ${0}
    ${point11_val}=    get_value_from_config    ${102}    PF         fixed    ${0}
    ${point12_val}=    get_value_from_config    ${102}    W          fixed    ${0}
    ${point13_val}=    get_value_from_config    ${102}    VA         fixed    ${0}
    ${point14_val}=    get_value_from_config    ${102}    VAr        fixed    ${0}

    ${point15_val}=    get_value_from_config    ${111}    A          fixed    ${0}
    ${point16_val}=    get_value_from_config    ${111}    PPVphAB    fixed    ${0}
    ${point17_val}=    get_value_from_config    ${111}    Hz         fixed    ${0}
    ${point18_val}=    get_value_from_config    ${111}    PF         fixed    ${0}
    ${point19_val}=    get_value_from_config    ${111}    W          fixed    ${0}
    ${point20_val}=    get_value_from_config    ${111}    VA         fixed    ${0}
    ${point21_val}=    get_value_from_config    ${111}    VAr        fixed    ${0}


    ${point1_val}=   Convert To Number     ${point1_val}    precision=${0}
    ${point2_val}=   Convert To Number     ${point2_val}    precision=${0}
    ${point3_val}=   Convert To Number     ${point3_val}    precision=${0}
    ${point4_val}=   Convert To Number     ${point4_val}    precision=${0}
    ${point5_val}=   Convert To Number     ${point5_val}    precision=${0}
    ${point6_val}=   Convert To Number     ${point6_val}    precision=${0}
    ${point7_val}=   Convert To Number     ${point7_val}    precision=${0}
    ${point8_val}=   Convert To Number     ${point8_val}    precision=${0}
    ${point9_val}=   Convert To Number     ${point9_val}    precision=${0}
    ${point10_val}=    Convert To Number    ${point10_val}    precision=${0}
    ${point11_val}=    Convert To Number    ${point11_val}    precision=${0}
    ${point12_val}=    Convert To Number    ${point12_val}    precision=${0}
    ${point13_val}=    Convert To Number    ${point13_val}    precision=${0}
    ${point14_val}=    Convert To Number    ${point14_val}    precision=${0}
    ${point15_val}=    Convert To Number    ${point15_val}    precision=${0}
    ${point16_val}=    Convert To Number    ${point16_val}    precision=${0}
    ${point17_val}=    Convert To Number    ${point17_val}    precision=${0}
    ${point18_val}=    Convert To Number    ${point18_val}    precision=${0}
    ${point19_val}=    Convert To Number    ${point19_val}    precision=${0}
    ${point20_val}=    Convert To Number    ${point20_val}    precision=${0}
    ${point21_val}=    Convert To Number    ${point21_val}    precision=${0}

    set Test Variable    ${point1_val}
    set Test Variable    ${point2_val}
    set Test Variable    ${point3_val}
    set Test Variable    ${point4_val}
    set Test Variable    ${point5_val}
    set Test Variable    ${point6_val}
    set Test Variable    ${point7_val}
    set Test Variable    ${point8_val}
    set Test Variable    ${point9_val}
    set Test Variable    ${point10_val}
    set Test Variable    ${point11_val}
    set Test Variable    ${point12_val}
    set Test Variable    ${point13_val}
    set Test Variable    ${point14_val}
    set Test Variable    ${point15_val}
    set Test Variable    ${point16_val}
    set Test Variable    ${point17_val}
    set Test Variable    ${point18_val}
    set Test Variable    ${point19_val}
    set Test Variable    ${point20_val}
    set Test Variable    ${point21_val}


get value from sunspec simulator for direct client status test


    ${point1_val}=    get_value_from_config    ${122}    PVConn         fixed    ${0}
    ${point2_val}=    get_value_from_config    ${101}    St             fixed    ${0}
    ${point3_val}=    get_value_from_config    ${101}    StVnd          fixed    ${0}
    set Test Variable    ${point4_val}    ABCD
    ${point5_val}=    get_value_from_config    ${121}    ConnPh         fixed    ${0}
    ${point6_val}=    get_value_from_config    ${124}    ChaState       fixed    ${0}
    ${point7_val}=    get_value_from_config    ${124}    StorCtl_Mod    fixed    ${0}
    ${point8_val}=    get_value_from_config    ${122}    StorConn       fixed    ${0}
    # ${point8_val}=    get_value_from_config    ${122}    ActWh          fixed    ${0}

    set Test Variable    ${point1_val}
    set Test Variable    ${point2_val}
    set Test Variable    ${point3_val}
    set Test Variable    ${point5_val}
    set Test Variable    ${point6_val}
    set Test Variable    ${point7_val}
    set Test Variable    ${point8_val}

get value from sunspec simulator for direct client settings test
    ${point1_val}=      get_value_from_config       ${63001}        uint32_1       fixed          ${0}
    ${point2_val}=      get_value_from_config       ${63001}        uint32_2       fixed          ${0}
    ${point3_val}=      get_value_from_config       ${63001}        uint32_3       fixed          ${0}
    ${point4_val}=      get_value_from_config       ${63001}        uint16_13      repeating      ${0}
    ${point5_val}=      get_value_from_config       ${63001}        uint16_11      repeating      ${1}
    ${point6_val}=      get_value_from_config       ${63001}        uint16_13      repeating      ${1}
    ${point7_val}=      get_value_from_config       ${63001}        uint16_11      repeating      ${2}
    ${point8_val}=      get_value_from_config       ${63001}        uint16_u       repeating      ${1}
    ${point9_val}=      get_value_from_config       ${63001}        uint16_12      repeating      ${1}
    ${point10_val}=     get_value_from_config       ${63001}        uint16_u       repeating      ${0}
    ${point11_val}=     get_value_from_config       ${63001}        uint16_12      repeating      ${0}
    ${point12_val}=     get_value_from_config       ${63001}        uint16_3       fixed          ${0}
    ${point13_val}=     get_value_from_config       ${63001}        uint16_13      repeating      ${3}
    ${point14_val}=     get_value_from_config       ${63001}        uint16_u       fixed          ${0}
    ${point15_val}=     get_value_from_config       ${63001}        uint16_5       fixed          ${0}
    ${point16_val}=     get_value_from_config       ${63001}        uint16_11      repeating      ${3}
    ${point17_val}=     get_value_from_config       ${63001}        uint16_12      repeating      ${2}
    ${point18_val}=     get_value_from_config       ${63001}        uint16_13      repeating      ${2}
    ${point19_val}=     get_value_from_config       ${63001}        uint16_u       repeating      ${2}
    ${point20_val}=     get_value_from_config       ${63001}        uint16_4       fixed          ${0}
    ${point21_val}=     get_value_from_config       ${63001}        uint16_12      repeating      ${3}
    ${point22_val}=     get_value_from_config       ${63001}        uint16_u       repeating      ${3}
    ${point23_val}=     get_value_from_config       ${63001}        uint16_1       fixed          ${0}
    ${point24_val}=     get_value_from_config       ${63001}        int16_4        fixed          ${0}
    ${point25_val}=     get_value_from_config       ${63001}        int16_3        fixed          ${0}
    ${point26_val}=     get_value_from_config       ${63001}        int16_2        fixed          ${0}
    ${point27_val}=     get_value_from_config       ${63001}        int16_1        fixed          ${0}

    ${point1_val}=     Convert To Number    ${point1_val}     precision=${0}
    ${point2_val}=     Convert To Number    ${point2_val}     precision=${0}
    ${point3_val}=     Convert To Number    ${point3_val}     precision=${0}
    ${point4_val}=     Convert To Number    ${point4_val}     precision=${0}
    ${point5_val}=     Convert To Number    ${point5_val}     precision=${0}
    ${point6_val}=     Convert To Number    ${point6_val}     precision=${0}
    ${point7_val}=     Convert To Number    ${point7_val}     precision=${0}
    ${point8_val}=     Convert To Number    ${point8_val}     precision=${0}
    ${point9_val}=     Convert To Number    ${point9_val}     precision=${0}
    ${point10_val}=    Convert To Number    ${point10_val}    precision=${0}
    ${point11_val}=    Convert To Number    ${point11_val}    precision=${0}
    ${point12_val}=    Convert To Number    ${point12_val}    precision=${0}
    ${point13_val}=    Convert To Number    ${point13_val}    precision=${0}
    ${point14_val}=    Convert To Number    ${point14_val}    precision=${0}
    ${point15_val}=    Convert To Number    ${point15_val}    precision=${0}
    ${point16_val}=    Convert To Number    ${point16_val}    precision=${0}
    ${point17_val}=    Convert To Number    ${point17_val}    precision=${0}
    ${point18_val}=    Convert To Number    ${point18_val}    precision=${0}
    ${point19_val}=    Convert To Number    ${point19_val}    precision=${0}
    ${point20_val}=    Convert To Number    ${point20_val}    precision=${0}
    ${point21_val}=    Convert To Number    ${point21_val}    precision=${0}
    ${point22_val}=    Convert To Number    ${point22_val}    precision=${0}
    ${point23_val}=    Convert To Number    ${point23_val}    precision=${0}
    ${point24_val}=    Convert To Number    ${point24_val}    precision=${0}
    ${point25_val}=    Convert To Number    ${point25_val}    precision=${0}
    ${point26_val}=    Convert To Number    ${point26_val}    precision=${0}
    ${point27_val}=    Convert To Number    ${point27_val}    precision=${0}

    ${point1_val}=     Convert To Integer    ${point1_val}
    ${point2_val}=     Convert To Integer    ${point2_val}
    ${point3_val}=     Convert To Integer    ${point3_val}
    ${point4_val}=     Convert To Integer    ${point4_val}
    ${point5_val}=     Convert To Integer    ${point5_val}
    ${point6_val}=     Convert To Integer    ${point6_val}
    ${point7_val}=     Convert To Integer    ${point7_val}
    ${point8_val}=     Convert To Integer    ${point8_val}
    ${point9_val}=     Convert To Integer    ${point9_val}
    ${point10_val}=    Convert To Integer    ${point10_val}
    ${point11_val}=    Convert To Integer    ${point11_val}
    ${point12_val}=    Convert To Integer    ${point12_val}
    ${point13_val}=    Convert To Integer    ${point13_val}
    ${point14_val}=    Convert To Integer    ${point14_val}
    ${point15_val}=    Convert To Integer    ${point15_val}
    ${point16_val}=    Convert To Integer    ${point16_val}
    ${point17_val}=    Convert To Integer    ${point17_val}
    ${point18_val}=    Convert To Integer    ${point18_val}
    ${point19_val}=    Convert To Integer    ${point19_val}
    ${point20_val}=    Convert To Integer    ${point20_val}
    ${point21_val}=    Convert To Integer    ${point21_val}
    ${point22_val}=    Convert To Integer    ${point22_val}
    ${point23_val}=    Convert To Integer    ${point23_val}
    ${point24_val}=    Convert To Integer    ${point24_val}
    ${point25_val}=    Convert To Integer    ${point25_val}
    ${point26_val}=    Convert To Integer    ${point26_val}
    ${point27_val}=    Convert To Integer    ${point27_val}

    set Test Variable    ${point1_val}
    set Test Variable    ${point2_val}
    set Test Variable    ${point3_val}
    set Test Variable    ${point4_val}
    set Test Variable    ${point5_val}
    set Test Variable    ${point6_val}
    set Test Variable    ${point7_val}
    set Test Variable    ${point8_val}
    set Test Variable    ${point9_val}
    set Test Variable    ${point10_val}
    set Test Variable    ${point11_val}
    set Test Variable    ${point12_val}
    set Test Variable    ${point13_val}
    set Test Variable    ${point14_val}
    set Test Variable    ${point15_val}
    set Test Variable    ${point16_val}
    set Test Variable    ${point17_val}
    set Test Variable    ${point18_val}
    set Test Variable    ${point19_val}
    set Test Variable    ${point20_val}
    set Test Variable    ${point21_val}
    set Test Variable    ${point22_val}
    set Test Variable    ${point23_val}
    set Test Variable    ${point24_val}
    set Test Variable    ${point25_val}
    set Test Variable    ${point26_val}
    set Test Variable    ${point27_val}

get value from sunspec simulator for direct client Alarm test
    ${point_val}=    get_value_from_config    ${63001}    bitfield16    fixed    ${0}
    Set suite Variable    ${point_val}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5

    Set suite Variable    ${logEventCode_OVER_CURRENT}               ${0}
    Set suite Variable    ${logEventCode_OVER_VOLTAGE}               ${1}
    Set suite Variable    ${logEventCode_UNDER_VOLTAGE}              ${2}
    Set suite Variable    ${logEventCode_OVER_FREQUENCY}             ${3}
    Set suite Variable    ${logEventCode_UNDER_FREQUENCY}            ${4}
    Set suite Variable    ${logEventCode_VOLTAGE_IMBALANCE}          ${5}
    Set suite Variable    ${logEventCode_CURRENT_IMBALANCE}          ${6}
    Set suite Variable    ${logEventCode_EMERGENCY_LOCAL}            ${7}
    Set suite Variable    ${logEventCode_EMERGENCY_REMOTE}           ${8}
    Set suite Variable    ${logEventCode_LOW_POWER_INPUT}            ${9}
    Set suite Variable    ${logEventCode_PHASE_ROTATION}             ${10}

get bit value at position
    [Arguments]    ${n}    ${position}
    ${bin_n}=    Convert To Binary    ${n}    length=11
    @{bin_n}=    Split String To Characters    ${bin_n}
    [return]    ${bin_n}[${position}]

get logEventCode
    [Arguments]    ${Alarm_dataset}
    ${b}=    get bit value at position    ${point_val}    ${Alarm_dataset}
    ${logEventCode}=    Evaluate    ${Alarm_dataset}*2
    Return From Keyword If    '${b}'=='1'    ${logEventCode}
    ${logEventCode}=    Evaluate    ${logEventCode}+1
    [Return]    ${logEventCode}

Set mrid of each point for Direct client Mirror usage point Test
    Set Test Variable    ${edev_mRID}      5A730E38C0010000CC96CFB3000010C7
    ${edev_vals}=    create Dictionary
    ${function_mrid}=    create Dictionary
    # set to Dictionary    ${function_mrid}    current            4e8b89685b016b49570871bd346cb584
    # set to Dictionary    ${function_mrid}    voltage            7ecdf55996aee6b7eb89db61ff88ebdc
    # set to Dictionary    ${function_mrid}    frequency          1c949a5b81067daff24a20346625bc62
    # set to Dictionary    ${function_mrid}    power factor        1519bb1078c0c00a0f68d636fe475dea
    # set to Dictionary    ${function_mrid}    real power          6dfc48df034dfebfa6be40af317ddd98
    # set to Dictionary    ${function_mrid}    reactive power     bbbe7dcfea558a495ef7a43e1b16c0b9
    # set to Dictionary    ${function_mrid}    apparent power     a0d98bb657d1940d56f3bc896bc3b64f
    set to Dictionary    ${function_mrid}    Current                                5a730e38c0010012cc96cfb5000010c7
    set to Dictionary    ${function_mrid}    Voltage                                5a730e38c0010013cc96cfc4000010c7
    set to Dictionary    ${function_mrid}    Frequency                              5a730e38c0010014cc96cfcf000010c7
    set to Dictionary    ${function_mrid}    Power Factor		                    5a730e38c0010015cc96cfdb000010c7
    set to Dictionary    ${function_mrid}    Real Power                             5a730e38c0010016cc96cfe6000010c7
    set to Dictionary    ${function_mrid}    Apparent Power                         5a730e38c0010017cc96cff2000010c7
    set to Dictionary    ${function_mrid}    Reactive Power                         5a730e38c0010018cc96cffd000010c7
    set to Dictionary    ${function_mrid}    Temperature                            5a730e38c0010019cc96d009000010c7
    set to Dictionary    ${function_mrid}    Relative Temperature                   5a730e38c001001acc96d013000010c7
    set to Dictionary    ${function_mrid}    Energy joule                           5a730e38c001001bcc96d020000010c7
    set to Dictionary    ${function_mrid}    Cubic Meter                            5a730e38c001001ccc96d02c000010c7
    set to Dictionary    ${function_mrid}    Volts Squared                          5a730e38c001001dcc96d037000010c7
    set to Dictionary    ${function_mrid}    Amp Squared                            5a730e38c001001fcc96d043000010c7
    set to Dictionary    ${function_mrid}    Ampere-hours/Available Charge          5a730e38c0010020cc96d04f000010c7
    set to Dictionary    ${function_mrid}    Cubic Feet                             5a730e38c0010021cc96d05b000010c7
    set to Dictionary    ${function_mrid}    Cubic Feet per Hour                    5a730e38c0010022cc96d066000010c7
    set to Dictionary    ${function_mrid}    Cubic Meter per Hour                   5a730e38c0010023cc96d072000010c7
    set to Dictionary    ${function_mrid}    US Gallons 	                        5a730e38c0010024cc96d081000010c7
    set to Dictionary    ${function_mrid}    US Gallons per Hour                    5a730e38c0010026cc96d08d000010c7
    set to Dictionary    ${function_mrid}    Imperial Gallons 	                    5a730e38c0010027cc96d099000010c7
    set to Dictionary    ${function_mrid}    Imperial Gallons per Hour              5a730e38c0010028cc96d0a4000010c7
    set to Dictionary    ${function_mrid}    British Thermal Units                  5a730e38c0010029cc96d0b1000010c7
    set to Dictionary    ${function_mrid}    British Thermal Units per Hour         5a730e38c001002acc96d0bd000010c7
    set to Dictionary    ${function_mrid}    Liter                                  5a730e38c001002ccc96d0c9000010c7
    set to Dictionary    ${function_mrid}    Liters per Hour                        5a730e38c001001ecc96d0d6000010c7
    set to Dictionary    ${function_mrid}    Gauge                                  5a730e38c0010025cc96d0e3000010c7
    set to Dictionary    ${function_mrid}    Absolute Gauge                         5a730e38c001002bcc96d0ef000010c7
    set to Dictionary    ${function_mrid}    Therm	                                5a730e38c001002ecc96d0fd000010c7
    set to Dictionary    ${function_mrid}    Not Applicable                         5a730e38c001002fcd96029a000010c7
    set suite variable    ${function_mrid}


    # set to Dictionary    ${edev_vals}    4E8B89685B016B49570871BD346CB584    ${point1_val}
    # set to Dictionary    ${edev_vals}    7ECDF55996AEE6B7EB89DB61FF88EBDC    ${point2_val}
    # set to Dictionary    ${edev_vals}    1C949A5B81067DAFF24A20346625BC62    ${point3_val}
    # set to Dictionary    ${edev_vals}    1519BB1078C0C00A0F68D636FE475DEA    ${point4_val}
    # set to Dictionary    ${edev_vals}    6DFC48DF034DFEBFA6BE40AF317DDD98    ${point5_val}
    # set to Dictionary    ${edev_vals}    BBBE7DCFEA558A495EF7A43E1B16C0B9    ${point6_val}
    # set to Dictionary    ${edev_vals}    A0D98BB657D1940D56F3BC896BC3B64F    ${point7_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010012CC96CFB5000010C7       ${point1_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010013CC96CFC4000010C7       ${point2_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010014CC96CFCF000010C7       ${point3_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010015CC96CFDB000010C7       ${point4_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010016CC96CFE6000010C7       ${point5_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010017CC96CFF2000010C7       ${point6_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010018CC96CFFD000010C7       ${point7_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010019CC96D009000010C7       ${point8_val}
    set to Dictionary    ${edev_vals}    5A730E38C001001ACC96D013000010C7       ${point9_val}
    set to Dictionary    ${edev_vals}    5A730E38C001001BCC96D020000010C7       ${point10_val}
    set to Dictionary    ${edev_vals}    5A730E38C001001CCC96D02C000010C7       ${point11_val}
    set to Dictionary    ${edev_vals}    5A730E38C001001DCC96D037000010C7       ${point12_val}
    set to Dictionary    ${edev_vals}    5A730E38C001001FCC96D043000010C7       ${point13_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010020CC96D04F000010C7       ${point14_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010021CC96D05B000010C7       ${point15_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010022CC96D066000010C7       ${point16_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010023CC96D072000010C7       ${point17_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010024CC96D081000010C7       ${point18_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010026CC96D08D000010C7       ${point19_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010027CC96D099000010C7       ${point20_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010028CC96D0A4000010C7       ${point21_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010029CC96D0B1000010C7       ${point22_val}
    set to Dictionary    ${edev_vals}    5A730E38C001002ACC96D0BD000010C7       ${point23_val}
    set to Dictionary    ${edev_vals}    5A730E38C001002CCC96D0C9000010C7       ${point24_val}
    set to Dictionary    ${edev_vals}    5A730E38C001001ECC96D0D6000010C7       ${point25_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010025CC96D0E3000010C7       ${point26_val}
    set to Dictionary    ${edev_vals}    5A730E38C001002BCC96D0EF000010C7       ${point27_val}
    set to Dictionary    ${edev_vals}    5A730E38C001002ECC96D0FD000010C7       ${point28_val}
    set to Dictionary    ${edev_vals}    5A730E38C001002FCD96029A000010C7       ${point29_val}
    Set Test Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${29}

get value from sunspec simulator for direct client capability test

    ${point1_val}=      get_value_from_config    ${63001}   uint16_12     repeating       ${0}
    ${point2_val}=      get_value_from_config    ${63001}   uint16_3      fixed           ${0}
    ${point3_val}=      get_value_from_config    ${63001}   uint16_13     repeating       ${3}
    ${point4_val}=      get_value_from_config    ${63001}   uint16_u      fixed           ${0}
    ${point5_val}=      get_value_from_config    ${63001}   uint16_5      fixed           ${0}
    ${point6_val}=      get_value_from_config    ${63001}   uint16_11     repeating       ${3}
    ${point7_val}=      get_value_from_config    ${63001}   uint16_12     repeating       ${2}
    ${point8_val}=      get_value_from_config    ${63001}   uint16_13     repeating       ${2}
    ${point9_val}=      get_value_from_config    ${63001}   uint16_u      repeating       ${2}
    ${point10_val}=     get_value_from_config    ${63001}   uint16_4      fixed           ${0}
    ${point11_val}=     get_value_from_config    ${63001}   uint16_12     repeating       ${3}
    ${point12_val}=     get_value_from_config    ${63001}   uint16_u      repeating       ${3}
    ${point13_val}=     get_value_from_config    ${63001}   uint16_1      fixed           ${0}
    ${point14_val}=     get_value_from_config    ${63001}   uint16_2      fixed           ${0}
    ${point15_val}=     get_value_from_config    ${63001}   uint16_11     repeating       ${0}
    ${point16_val}=     get_value_from_config    ${63001}   int16_u       fixed           ${0}
    ${point17_val}=     get_value_from_config    ${63001}   int16_5       fixed           ${0}
    ${point18_val}=     get_value_from_config    ${63001}   int16_4       fixed           ${0}
    ${point19_val}=     get_value_from_config    ${63001}   int16_3       fixed           ${0}
    ${point20_val}=     get_value_from_config    ${63001}   int16_2       fixed           ${0}
    ${point21_val}=     get_value_from_config    ${63001}   int16_1       fixed           ${0}
    ${point22_val}=     get_value_from_config    ${63001}   int16_12      repeating       ${0}
    ${point23_val}=     get_value_from_config    ${63001}   int16_u       repeating       ${0}

    ${point1_val}=     Convert To Number    ${point1_val}     precision=${0}
    ${point2_val}=     Convert To Number    ${point2_val}     precision=${0}
    ${point3_val}=     Convert To Number    ${point3_val}     precision=${0}
    ${point4_val}=     Convert To Number    ${point4_val}     precision=${0}
    ${point5_val}=     Convert To Number    ${point5_val}     precision=${0}
    ${point6_val}=     Convert To Number    ${point6_val}     precision=${0}
    ${point7_val}=     Convert To Number    ${point7_val}     precision=${0}
    ${point8_val}=     Convert To Number    ${point8_val}     precision=${0}
    ${point9_val}=     Convert To Number    ${point9_val}     precision=${0}
    ${point10_val}=    Convert To Number    ${point10_val}    precision=${0}
    ${point11_val}=    Convert To Number    ${point11_val}    precision=${0}
    ${point12_val}=    Convert To Number    ${point12_val}    precision=${0}
    ${point13_val}=    Convert To Number    ${point13_val}    precision=${0}
    ${point14_val}=    Convert To Number    ${point14_val}    precision=${0}
    ${point15_val}=    Convert To Number    ${point15_val}    precision=${0}
    ${point16_val}=    Convert To Number    ${point16_val}    precision=${0}
    ${point17_val}=    Convert To Number    ${point17_val}    precision=${0}
    ${point18_val}=    Convert To Number    ${point18_val}    precision=${0}
    ${point19_val}=    Convert To Number    ${point19_val}    precision=${0}
    ${point20_val}=    Convert To Number    ${point20_val}    precision=${0}
    ${point21_val}=    Convert To Number    ${point21_val}    precision=${0}
    ${point22_val}=    Convert To Number    ${point22_val}    precision=${0}
    ${point23_val}=    Convert To Number    ${point23_val}    precision=${0}

    ${point1_val}=     Convert To Integer    ${point1_val}
    ${point2_val}=     Convert To Integer    ${point2_val}
    ${point3_val}=     Convert To Integer    ${point3_val}
    ${point4_val}=     Convert To Integer    ${point4_val}
    ${point5_val}=     Convert To Integer    ${point5_val}
    ${point6_val}=     Convert To Integer    ${point6_val}
    ${point7_val}=     Convert To Integer    ${point7_val}
    ${point8_val}=     Convert To Integer    ${point8_val}
    ${point9_val}=     Convert To Integer    ${point9_val}
    ${point10_val}=    Convert To Integer    ${point10_val}
    ${point11_val}=    Convert To Integer    ${point11_val}
    ${point12_val}=    Convert To Integer    ${point12_val}
    ${point13_val}=    Convert To Integer    ${point13_val}
    ${point14_val}=    Convert To Integer    ${point14_val}
    ${point15_val}=    Convert To Integer    ${point15_val}
    ${point16_val}=    Convert To Integer    ${point16_val}
    ${point17_val}=    Convert To Integer    ${point17_val}
    ${point18_val}=    Convert To Integer    ${point18_val}
    ${point19_val}=    Convert To Integer    ${point19_val}
    ${point20_val}=    Convert To Integer    ${point20_val}
    ${point21_val}=    Convert To Integer    ${point21_val}
    ${point22_val}=    Convert To Integer    ${point22_val}
    ${point23_val}=    Convert To Integer    ${point23_val}

    set Test Variable    ${point1_val}
    set Test Variable    ${point2_val}
    set Test Variable    ${point3_val}
    set Test Variable    ${point4_val}
    set Test Variable    ${point5_val}
    set Test Variable    ${point6_val}
    set Test Variable    ${point7_val}
    set Test Variable    ${point8_val}
    set Test Variable    ${point9_val}
    set Test Variable    ${point10_val}
    set Test Variable    ${point11_val}
    set Test Variable    ${point12_val}
    set Test Variable    ${point13_val}
    set Test Variable    ${point14_val}
    set Test Variable    ${point15_val}
    set Test Variable    ${point16_val}
    set Test Variable    ${point17_val}
    set Test Variable    ${point18_val}
    set Test Variable    ${point19_val}
    set Test Variable    ${point20_val}
    set Test Variable    ${point21_val}
    set Test Variable    ${point22_val}
    set Test Variable    ${point23_val}

get value from sunspec simulator for direct client Availability test

    ${point1_val}=      get_value_from_config    ${63001}   uint16_12     repeating       ${0}
    ${point2_val}=      get_value_from_config    ${63001}   uint16_3      fixed           ${0}
    ${point3_val}=      get_value_from_config    ${63001}   uint16_13     repeating       ${3}
    ${point4_val}=      get_value_from_config    ${63001}   uint16_u      fixed           ${0}
    ${point5_val}=      get_value_from_config    ${63001}   uint16_5      fixed           ${0}
    ${point6_val}=      get_value_from_config    ${63001}   uint16_11     repeating       ${3}

    ${point1_val}=     Convert To Number    ${point1_val}     precision=${0}
    ${point2_val}=     Convert To Number    ${point2_val}     precision=${0}
    ${point3_val}=     Convert To Number    ${point3_val}     precision=${0}
    ${point4_val}=     Convert To Number    ${point4_val}     precision=${0}
    ${point5_val}=     Convert To Number    ${point5_val}     precision=${0}
    ${point6_val}=     Convert To Number    ${point6_val}     precision=${0}

    ${point1_val}=     Convert To Integer    ${point1_val}
    ${point2_val}=     Convert To Integer    ${point2_val}
    ${point3_val}=     Convert To Integer    ${point3_val}
    ${point4_val}=     Convert To Integer    ${point4_val}
    ${point5_val}=     Convert To Integer    ${point5_val}
    ${point6_val}=     Convert To Integer    ${point6_val}

    set Test Variable    ${point1_val}
    set Test Variable    ${point2_val}
    set Test Variable    ${point3_val}
    set Test Variable    ${point4_val}
    set Test Variable    ${point5_val}
    set Test Variable    ${point6_val}

Set mrid of each point for aggregator Mirror usage point Test : edev1
    ${edev_vals}=    create Dictionary
    Set Test Variable    ${edev_mRID}      2FD652025F9A0B96D4BE1E06CFDADECF
    set to Dictionary    ${edev_vals}    946232C8BB046725E350C62334E6E5D7    ${point1_val}
    set to Dictionary    ${edev_vals}    DFF1B6A906DC87F016990ABABF25A3A7    ${point2_val}
    set to Dictionary    ${edev_vals}    5EA931A8576DB956ECC80C28D0924D00    ${point3_val}
    set to Dictionary    ${edev_vals}    4B09BD815569FD0E3435A49660D62107    ${point4_val}
    set to Dictionary    ${edev_vals}    3FB522A2DBECFCC2815B80F767B57CFD    ${point5_val}
    set to Dictionary    ${edev_vals}    809137F5B13C2248D432FD925872C83A    ${point6_val}
    set to Dictionary    ${edev_vals}    0B6FDC86E50B3FE1A7B3BD72F4B7FCBF    ${point7_val}
    Set Test Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${7}

Set mrid of each point for aggregator Mirror usage point Test : edev2
    ${edev_vals}=    create Dictionary
    Set Test Variable    ${edev_mRID}      782B78667F9F04A2BA16723303E33C5B
    set to Dictionary    ${edev_vals}    DC21A0FCA8526DA4C0C8E76866710B75    ${point8_val}
    set to Dictionary    ${edev_vals}    A5C9C93C2CFB8D63D75A4FA387B378D4    ${point9_val}
    set to Dictionary    ${edev_vals}    50125F350B8C46E32F9C24A96D43F35A    ${point10_val}
    set to Dictionary    ${edev_vals}    49CBC0BBCEB688C25AC2ED87A25547E3    ${point11_val}
    set to Dictionary    ${edev_vals}    03D80E70FB8506B48ECC6FEF2C4EEF22    ${point12_val}
    set to Dictionary    ${edev_vals}    47E0ECC6FF72D78D800B19698FF320AD    ${point13_val}
    set to Dictionary    ${edev_vals}    D2953B66045C9352E863EE17FE1D5BE6    ${point14_val}
    Set Test Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${7}

Set mrid of each point for aggregator Mirror usage point Test : edev3
    ${edev_vals}=    create Dictionary
    Set Test Variable    ${edev_mRID}      DC07DCBF316696A721DF1D6D3E7E012D
    set to Dictionary    ${edev_vals}    A1BCEDD892C9D9900BACE9A12EC8C1B5    ${point15_val}
    set to Dictionary    ${edev_vals}    CFA2C67407F04B5DD2FBCFB2FE657137    ${point16_val}
    set to Dictionary    ${edev_vals}    3BB14C35BADA7C3C33EA60781435FF8A    ${point17_val}
    set to Dictionary    ${edev_vals}    917B9FBD369B931F0CD4C85C64D2B05C    ${point18_val}
    set to Dictionary    ${edev_vals}    65C69F0A97BEE03DEC73592D3397260E    ${point19_val}
    set to Dictionary    ${edev_vals}    12347758E0A708A1E164E9488B214B43    ${point20_val}
    set to Dictionary    ${edev_vals}    50A07758E0A708A1E164E9488B214B43    ${point21_val}
    Set Test Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${7}


Set Derid of each point for direct client status test

    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID}     1

    ${statuspoints}=    Create List     genConnectStatus    inverterStatus    localControlModeStatus    manufacturerStatus    operationalModeStatus    stateOfChargeStatus    storageModeStatus    storConnectStatus
    Set Test Variable    ${statuspoints}
    ${edev_vals}=    create Dictionary

    ${point1_val}=    Convert To String    ${point1_val}
    set to Dictionary    ${edev_vals}    genConnectStatus                   ${point1_val}
    ${point2_val}=    Convert To String    ${point2_val}
    set to Dictionary    ${edev_vals}    inverterStatus                     ${point2_val}
    ${point3_val}=    Convert To String    ${point3_val}
    set to Dictionary    ${edev_vals}    localControlModeStatus             ${point3_val}

    set to Dictionary    ${edev_vals}    manufacturerStatus                 ${point4_val}
    ${point5_val}=    Convert To String    ${point5_val}
    set to Dictionary    ${edev_vals}    operationalModeStatus              ${point5_val}
    ${point6_val}=    Convert To String    ${point6_val}
    set to Dictionary    ${edev_vals}    stateOfChargeStatus                ${point6_val}
    ${point7_val}=    Convert To String    ${point7_val}
    set to Dictionary    ${edev_vals}    storageModeStatus                  ${point7_val}
    ${point8_val}=    Convert To String    ${point8_val}
    set to Dictionary    ${edev_vals}    storConnectStatus                  ${point8_val}
    Set suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_status_points}      ${8}

Set Derid of each point for direct client settings test
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID}     1
    ${settingspoints}=    Create List    setESDelay    setESRampTms    setESRandomDelay    setESHighFreq    setESLowFreq    setGradW    setMaxA    setMaxAh    setMaxChargeRateVA    setMaxChargeRateW    setMaxDischargeRateVA    setMaxDischargeRateW    setMaxV    setMaxVA    setMaxW    setMaxWh    setMinPFOverExcited    setMinPFUnderExcited    setMinV    setSoftGradW    setVNom    setVRef    setVRefOfs    setESHighVolt    setESLowVolt    setMaxVar    setMaxVarNeg
    Set Test Variable    ${settingspoints}

    ${point1_val}=    Convert To String    ${point1_val}
    ${point2_val}=    Convert To String    ${point2_val}
    ${point3_val}=    Convert To String    ${point3_val}
    ${point4_val}=    Convert To String    ${point4_val}
    ${point5_val}=    Convert To String    ${point5_val}
    ${point6_val}=    Convert To String    ${point6_val}
    ${point7_val}=    Convert To String    ${point7_val}
    ${point8_val}=    Convert To String    ${point8_val}
    ${point9_val}=    Convert To String    ${point9_val}
    ${point10_val}=    Convert To String    ${point10_val}
    ${point11_val}=    Convert To String    ${point11_val}
    ${point12_val}=    Convert To String    ${point12_val}
    ${point13_val}=    Convert To String    ${point13_val}
    ${point14_val}=    Convert To String    ${point14_val}
    ${point15_val}=    Convert To String    ${point15_val}
    ${point16_val}=    Convert To String    ${point16_val}
    ${point17_val}=    Convert To String    ${point17_val}
    ${point18_val}=    Convert To String    ${point18_val}
    ${point19_val}=    Convert To String    ${point19_val}
    ${point20_val}=    Convert To String    ${point20_val}
    ${point21_val}=    Convert To String    ${point21_val}
    ${point22_val}=    Convert To String    ${point22_val}
    ${point23_val}=    Convert To String    ${point23_val}
    ${point24_val}=    Convert To String    ${point24_val}
    ${point25_val}=    Convert To String    ${point25_val}
    ${point26_val}=    Convert To String    ${point26_val}
    ${point27_val}=    Convert To String    ${point27_val}
    ${edev_vals}=    create Dictionary

    set to Dictionary    ${edev_vals}    setESDelay                ${point1_val}
    set to Dictionary    ${edev_vals}    setESRampTms              ${point2_val}
    set to Dictionary    ${edev_vals}    setESRandomDelay          ${point3_val}
    set to Dictionary    ${edev_vals}    setESHighFreq             ${point4_val}
    set to Dictionary    ${edev_vals}    setESLowFreq              ${point5_val}
    set to Dictionary    ${edev_vals}    setGradW                  ${point6_val}
    set to Dictionary    ${edev_vals}    setMaxA                   ${point7_val}
    set to Dictionary    ${edev_vals}    setMaxAh                  ${point8_val}
    set to Dictionary    ${edev_vals}    setMaxChargeRateVA        ${point9_val}
    set to Dictionary    ${edev_vals}    setMaxChargeRateW         ${point10_val}
    set to Dictionary    ${edev_vals}    setMaxDischargeRateVA     ${point11_val}
    set to Dictionary    ${edev_vals}    setMaxDischargeRateW      ${point12_val}
    set to Dictionary    ${edev_vals}    setMaxV                   ${point13_val}
    set to Dictionary    ${edev_vals}    setMaxVA                  ${point14_val}
    set to Dictionary    ${edev_vals}    setMaxW                   ${point15_val}
    set to Dictionary    ${edev_vals}    setMaxWh                  ${point16_val}
    set to Dictionary    ${edev_vals}    setMinPFOverExcited       ${point17_val}
    set to Dictionary    ${edev_vals}    setMinPFUnderExcited      ${point18_val}
    set to Dictionary    ${edev_vals}    setMinV                   ${point19_val}
    set to Dictionary    ${edev_vals}    setSoftGradW              ${point20_val}
    set to Dictionary    ${edev_vals}    setVNom                   ${point21_val}
    set to Dictionary    ${edev_vals}    setVRef                   ${point22_val}
    set to Dictionary    ${edev_vals}    setVRefOfs                ${point23_val}
    set to Dictionary    ${edev_vals}    setESHighVolt             ${point24_val}
    set to Dictionary    ${edev_vals}    setESLowVolt              ${point25_val}
    set to Dictionary    ${edev_vals}    setMaxVar                 ${point26_val}
    set to Dictionary    ${edev_vals}    setMaxVarNeg              ${point27_val}

    Set suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_settings_points}      ${27}


Set Derid of each point for direct client capability test
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID}     1
     ${capabilitypoints}=    Create List    rtgAbnormalCategory    rtgNormalCategory    rtgMaxA    rtgMaxAh    rtgMaxChargeRateVA    rtgMaxDischargeRateVA    rtgMaxV    rtgMaxVA    rtgMaxWh    rtgMinPFOverExcited    rtgMinPFUnderExcited    rtgMinV    rtgOverExcitedPF    rtgReactiveSusceptance    rtgVNom    rtgMaxChargeRateW    rtgMaxDischargeRateW    rtgMaxVar    rtgMaxVarNeg    rtgMaxW    rtgOverExcitedW    rtgUnderExcitedPF    rtgUnderExcitedW
    Set Test Variable    ${capabilitypoints}

    ${point1_val}=    Convert To String    ${point1_val}
    ${point2_val}=    Convert To String    ${point2_val}
    ${point3_val}=    Convert To String    ${point3_val}
    ${point4_val}=    Convert To String    ${point4_val}
    ${point5_val}=    Convert To String    ${point5_val}
    ${point6_val}=    Convert To String    ${point6_val}
    ${point7_val}=    Convert To String    ${point7_val}
    ${point8_val}=    Convert To String    ${point8_val}
    ${point9_val}=    Convert To String    ${point9_val}
    ${point10_val}=    Convert To String    ${point10_val}
    ${point11_val}=    Convert To String    ${point11_val}
    ${point12_val}=    Convert To String    ${point12_val}
    ${point13_val}=    Convert To String    ${point13_val}
    ${point14_val}=    Convert To String    ${point14_val}
    ${point15_val}=    Convert To String    ${point15_val}
    ${point16_val}=    Convert To String    ${point16_val}
    ${point17_val}=    Convert To String    ${point17_val}
    ${point18_val}=    Convert To String    ${point18_val}
    ${point19_val}=    Convert To String    ${point19_val}
    ${point20_val}=    Convert To String    ${point20_val}
    ${point21_val}=    Convert To String    ${point21_val}
    ${point22_val}=    Convert To String    ${point22_val}
    ${point23_val}=    Convert To String    ${point23_val}

    ${edev_vals}=    create Dictionary

    set to Dictionary    ${edev_vals}    rtgAbnormalCategory       ${point1_val}
    set to Dictionary    ${edev_vals}    rtgNormalCategory         ${point2_val}
    set to Dictionary    ${edev_vals}    rtgMaxA                   ${point3_val}
    set to Dictionary    ${edev_vals}    rtgMaxAh                  ${point4_val}
    set to Dictionary    ${edev_vals}    rtgMaxChargeRateVA        ${point5_val}
    set to Dictionary    ${edev_vals}    rtgMaxDischargeRateVA     ${point6_val}
    set to Dictionary    ${edev_vals}    rtgMaxV                   ${point7_val}
    set to Dictionary    ${edev_vals}    rtgMaxVA                  ${point8_val}
    set to Dictionary    ${edev_vals}    rtgMaxWh                  ${point9_val}
    set to Dictionary    ${edev_vals}    rtgMinPFOverExcited       ${point10_val}
    set to Dictionary    ${edev_vals}    rtgMinPFUnderExcited      ${point11_val}
    set to Dictionary    ${edev_vals}    rtgMinV                   ${point12_val}
    set to Dictionary    ${edev_vals}    rtgOverExcitedPF          ${point13_val}
    set to Dictionary    ${edev_vals}    rtgReactiveSusceptance    ${point14_val}
    set to Dictionary    ${edev_vals}    rtgVNom                   ${point15_val}
    set to Dictionary    ${edev_vals}    rtgMaxChargeRateW         ${point16_val}
    set to Dictionary    ${edev_vals}    rtgMaxDischargeRateW      ${point17_val}
    set to Dictionary    ${edev_vals}    rtgMaxVar                 ${point18_val}
    set to Dictionary    ${edev_vals}    rtgMaxVarNeg              ${point19_val}
    set to Dictionary    ${edev_vals}    rtgMaxW                   ${point20_val}
    set to Dictionary    ${edev_vals}    rtgOverExcitedW           ${point21_val}
    set to Dictionary    ${edev_vals}    rtgUnderExcitedPF         ${point22_val}
    set to Dictionary    ${edev_vals}    rtgUnderExcitedW          ${point23_val}

    Set suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_settings_points}      ${23}

Set Derid of each point for direct client availablility test
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID}     1
    ${availabilitypoints}=    Create List    availabilityDuration    maxChargeDuration    reserveChargePercent    reservePercent    statVarAvail    statWAvail
    Set Test Variable    ${availabilitypoints}

    ${point1_val}=    Convert To String    ${point1_val}
    ${point2_val}=    Convert To String    ${point2_val}
    ${point3_val}=    Convert To String    ${point3_val}
    ${point4_val}=    Convert To String    ${point4_val}
    ${point5_val}=    Convert To String    ${point5_val}
    ${point6_val}=    Convert To String    ${point6_val}

    ${edev_vals}=    create Dictionary

    set to Dictionary    ${edev_vals}    availabilityDuration     ${point1_val}
    set to Dictionary    ${edev_vals}    maxChargeDuration        ${point2_val}
    set to Dictionary    ${edev_vals}    reserveChargePercent     ${point3_val}
    set to Dictionary    ${edev_vals}    reservePercent           ${point4_val}
    set to Dictionary    ${edev_vals}    statVarAvail             ${point5_val}
    set to Dictionary    ${edev_vals}    statWAvail               ${point6_val}

    Set suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_availability_points}      ${6}

Wait until mup gets posted by 2030.5client
    [Arguments]    ${enddevice_mRID}
    ${mup_href}=    get mup href    ${enddevice_mRID}
    Run Keyword if     '${mup_href}'=='None'    FAIL    msg=Couldn't get the url to the mirror usage point of the end device ${enddevice_mRID}
    [Return]    ${mup_href}

get the url to the Mirror usage point of the end device
    [Arguments]    ${enddevice_mRID}
    ${mup_href}=    Wait Until Keyword Succeeds    15x    5s    Wait until mup gets posted by 2030.5client    ${enddevice_mRID}
    Set Test Variable    ${mup_href}

check if any value in received is none
    [Arguments]    &{recvd_val}
    FOR    ${value}    IN    @{recvd_val.values()}
        should not be equal    ${value}    None
    END

fetch monitoring points and return fail or pass
    ${edev_recv_val}=    Get Monitoring point values    ${mup_href}
    Log    ${edev_recv_val}    formatter=repr
    Length should be    ${edev_recv_val}    ${no_of_mup}
    check if any value in received is none    &{edev_recv_val}
    # Set suite Variable    ${edev_recv_val}
    Run keyword and continue on failure    length should be    ${edev_recv_val}    ${no_of_mup}
    Run keyword and continue on failure    length should be    ${edev_vals}    ${no_of_mup}
    ${edev_recv_val_lowerCase}=    Evaluate     {k.lower():v for k,v in ${edev_recv_val}.items()}
    ${edev_vals_lowerCase}=    Evaluate     {k.lower():v for k,v in ${edev_vals}.items()}
    log    ${edev_recv_val_lowerCase}    formatter=repr
    log    ${edev_vals_lowerCase}    formatter=repr
    Set suite variable    ${mmr_recvd}    ${edev_recv_val_lowerCase}
    Set suite variable    ${mmr_vals}    ${edev_vals_lowerCase}


get all Monitoring Point values of the end device
    Wait Until Keyword Succeeds    22x    5s    fetch monitoring points and return fail or pass

Verify value from sunspec simulator equals received value
    [Arguments]    ${mrid_val}
    Run keyword and continue on failure    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${mrid_val}

get url of derstatus
    [Arguments]    ${device_lfdi}    ${device_derid}
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink    ${device_lfdi}    ${device_derid}
    Set test Variable    ${DERStatusLink_href}

get value of status points
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}    ${statuspoints}
    Log    ${point_vals}    formatter=repr
    Set suite Variable    ${recvd_point_vals}    ${point_vals}

Verify value of status points
    [Arguments]    ${point_val}
    Run keyword and continue on failure     Dictionary Should Contain Sub Dictionary    ${recvd_point_vals}    ${point_val}

get url of dersettings
    [Arguments]    ${device_lfdi}    ${device_derid}
    ${DERSettingsLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERSettingsLink    ${device_lfdi}    ${device_derid}
    Set test Variable    ${DERSettingsLink_href}

get value of settings points
    ${point_vals}=    Wait Until Keyword Succeeds    10x    1s    get DERSettings    ${DERSettingsLink_href}    ${settingspoints}
    Log    ${point_vals}    formatter=repr

Verify value of point present in Dictionary
    [Arguments]    ${point_val}
    Run keyword and continue on failure    Dictionary Should Contain Sub Dictionary    ${recvd_point_vals}    ${point_val}

get url of dercapabilities
    [Arguments]    ${device_lfdi}    ${device_derid}
    ${DERCapabilitiesLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERCapabilitiesLink    ${device_lfdi}    ${device_derid}
    Set test Variable    ${DERCapabilitiesLink_href}

get url of deravailability
    [Arguments]    ${device_lfdi}    ${device_derid}
    ${DERAvailabilityLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERAvailabilityLink    ${device_lfdi}    ${device_derid}
    Set test Variable    ${DERAvailabilityLink_href}

get url of LogEvent
    [Arguments]    ${device_lfdi}
    ${LogEventLink_href}=    Wait Until Keyword Succeeds    5x    1s    get LogEventListLink    ${device_lfdi}
    Set test Variable    ${LogEventLink_href}

Check all alarm points posted
    [Arguments]    ${noofalrms}
    ${point_vals}=    get LogEvent    ${LogEventLink_href}
    Length Should Be    ${point_vals}    ${noofalrms}
    [Return]    ${point_vals}

get value of Alarm point
    ${point_vals}=    Wait Until Keyword Succeeds    15x    2s    Check all alarm points posted    ${11}
    Log    ${point_vals}    formatter=repr
    Set suite Variable    ${Alarm_point_vals}    ${point_vals}

verify Alarm points
    [Arguments]    ${eventcode}
    ${eventcode}=    Convert to String    ${eventcode}
    List Should Contain Value    ${Alarm_point_vals}    ${eventcode}

get value of capability points
    ${point_vals}=    Wait Until Keyword Succeeds    10x    1s    get DERCapabilities    ${DERCapabilitiesLink_href}    ${capabilitypoints}
    Log    ${point_vals}    formatter=repr

Verify value of capability points
    [Arguments]    ${point_val}
    Run keyword and continue on failure    Dictionary Should Contain Sub Dictionary    ${recvd_point_vals}    ${point_val}

get value of availability points
    ${point_vals}=    Wait Until Keyword Succeeds    10x    1s    get DERAvailability    ${DERAvailabilityLink_href}    ${availabilitypoints}
    Log    ${point_vals}    formatter=repr

check if capability value is posted
    [Arguments]    ${pointName}    ${val}
    get value of capability points
    ${point_val}=    Create Dictionary    ${pointName}=${val}
    Verify value of point present in Dictionary    ${point_val}

check if settings value is posted
    [Arguments]    ${pointName}    ${val}
    get value of settings points
    ${point_val}=    Create Dictionary    ${pointName}=${val}
    Verify value of point present in Dictionary    ${point_val}

set bit indexes and convert to hex
    [Arguments]    ${setBits}
    ${value}=    setBitAccordingToIndex    ${setBits}
    ${valHex}=    Convert To Hex    ${value}    length=8
    [Return]    ${valHex}

dccp post to restart device and check return code
    DCCP Connect    ${DEV_IP}    ${5683}
    &{msg}=    Post Data    103
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    Check whether system restarted

dcap count should be
    [Arguments]    ${numb}
    ${count_dcap}=    Get pollcount of resource    /dcap
    ${count_dcap}=          Convert To Integer    ${count_dcap}
    Should Be Equal As Integers    ${count_dcap}    ${numb}

set Schedule control after
    [Arguments]    ${servcontrol}    ${timeoff}
    ${location}=     Set interval_start in dbconfig    ${servcontrol}    ${timeoff}
    Configure 2030.5 server    ${location}
check poll count 
    [Arguments]    ${href}    ${expcount}
    ${count}=    Get pollcount of resource    ${href}
    ${count}=          Convert To Integer    ${count}
    Should Be Equal As Integers    ${count}    ${expcount}
check poll count greater than or equal
    [Arguments]    ${href}    ${expcount}
    ${count}=    Get pollcount of resource    ${href}
    ${count}=          Convert To Integer    ${count}
    Should Be True    ${count} >= ${expcount}
Download Configuration and apply
    [Arguments]    ${configfilelocation}
    ${bundlelocation}=    Make Config Bundle    ${configfilelocation}
    OS.Copy File    ${bundlelocation}    ${CURDIR}/../../TestFiles/common/
    Download Configuration Bundle    ${CURDIR}/../../TestFiles/common/ConfigWrapper.tar.gz
    Apply configuration
*** Test Cases ***
Ieee2030.5-Directclient-MirrorUsagePointTest
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx        
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    change value in simulator    ${101}    TmpCab    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${63001}    int16_1    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${63001}    int16_2    fixed    ${0}    00 1f
    ...    AND    change value in simulator    ${63001}    int16_3    fixed    ${0}    00 20
    ...    AND    change value in simulator    ${63001}    int16_4    fixed    ${0}    00 21
    ...    AND    change value in simulator    ${63001}    int16_5    fixed    ${0}    00 22
    ...    AND    change value in simulator    ${63001}    int16_u    fixed    ${0}    00 23
    ...    AND    change value in simulator    ${63001}    uint16_1    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${63001}    uint16_2    fixed    ${0}    00 1f
    ...    AND    change value in simulator    ${63001}    uint16_3    fixed    ${0}    00 20
    ...    AND    change value in simulator    ${63001}    uint16_4    fixed    ${0}    00 21
    ...    AND    change value in simulator    ${63001}    uint16_5    fixed    ${0}    00 22
    ...    AND    change value in simulator    ${63001}    uint16_u    fixed    ${0}    00 23
    ...    AND    change value in simulator    ${63001}    int32_1    fixed    ${0}    00 1e 00 00
    ...    AND    change value in simulator    ${63001}    int32_2    fixed    ${0}    00 1f 00 00
    ...    AND    change value in simulator    ${63001}    int32_3    fixed    ${0}    00 20 00 00
    ...    AND    change value in simulator    ${63001}    int32_4    fixed    ${0}    00 21 00 00
    ...    AND    change value in simulator    ${63001}    uint32_1    fixed    ${0}    00 22 00 00
    ...    AND    change value in simulator    ${63001}    uint32_2    fixed    ${0}    00 23 00 00
    ...    AND    change value in simulator    ${63001}    uint32_3    fixed    ${0}    00 23 00 00
    ...    AND    change value in simulator    ${63001}    uint32_4    fixed    ${0}    00 23 00 00
    ...    AND    change value in simulator    ${63001}    uint32_5    fixed    ${0}    00 23 00 00
    ...    AND    change value in simulator    ${63001}    uint32_u    fixed    ${0}    00 23 00 00
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get value from sunspec simulator for Direct client Mirror usage point Test
    Set mrid of each point for Direct client Mirror usage point Test
    get the url to the Mirror usage point of the end device    ${edev_mRID}
    get all Monitoring Point values of the end device


    # Verify value from sunspec simulator equals received value    ${edev_vals}

Ieee2030.5-DirectClient-Monitor-NotApplicable
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Not Applicable
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Current
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Current
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Voltage
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Voltage
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Frequency
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Frequency
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Powerfactor
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Power Factor
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Realpower
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Real Power
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Reactivepower
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Apparent Power
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Apparentpower
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Reactive Power
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Temperature
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Temperature
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-RelativeTemperature
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Relative Temperature
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-EnergyJoule
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Energy joule
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-CubicMeter
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Cubic Meter
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-VoltsSquared
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Volts Squared
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-AmpSquared
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Amp Squared
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-AvailableCharge
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Ampere-hours/Available Charge
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-CubicFeet
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Cubic Feet
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-CubicFeetperHour
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Cubic Feet per Hour
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-CubicMeterperHour
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Cubic Meter per Hour
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-USGallons
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    US Gallons
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-USGallonsperHour
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    US Gallons per Hour
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-ImperialGallons
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Imperial Gallons
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-ImperialGallonsperHour
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Imperial Gallons per Hour
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-BritishThermalUnits
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    British Thermal Units
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-BritishThermalUnitsperHour
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    British Thermal Units per Hour
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Liter
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Liter
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-LitersperHour
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Liters per Hour
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Gauge
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Gauge
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-AbsoluteGauge
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Absolute Gauge
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Therm
    [Tags]    protocol_ieee20305sx
    ${mrid}=    get from Dictionary    ${function_mrid}    Therm
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-Aggregator-MirrorUsagePointTest
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_aggregator_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_status}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_aggregator}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get value from sunspec simulator for aggregator Mirror usage point Test

    Set mrid of each point for aggregator Mirror usage point Test : edev1
    get the url to the Mirror usage point of the end device    ${edev_mRID}
    get all Monitoring Point values of the end device
    Verify value from sunspec simulator equals received value    ${mmr_vals}

    Set mrid of each point for aggregator Mirror usage point Test : edev2
    get the url to the Mirror usage point of the end device    ${edev_mRID}
    get all Monitoring Point values of the end device
    Verify value from sunspec simulator equals received value    ${mmr_vals}

    Set mrid of each point for aggregator Mirror usage point Test : edev3
    get the url to the Mirror usage point of the end device    ${edev_mRID}
    get all Monitoring Point values of the end device
    Verify value from sunspec simulator equals received value    ${mmr_vals}

Ieee2030.5-DirectClient-Status
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_status}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_status}
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get value from sunspec simulator for direct client status test
    Set Derid of each point for direct client status test
    get url of derstatus    ${edev_lfdi}    ${edev_derID}
    get value of status points

Ieee2030.5-DirectClient-Status-GenConnectStatus
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    genConnectStatus
    ${point_val}=    Create Dictionary    genConnectStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Status-InverterStatus
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    inverterStatus
    ${point_val}=    Create Dictionary    inverterStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Status-LocalControlModeStatus
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    localControlModeStatus
    ${point_val}=    Create Dictionary    localControlModeStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Status-ManufacturerStatus
    [Tags]    protocol_ieee20305sx     not_ready
    ${val}=    get from Dictionary    ${edev_vals}    manufacturerStatus
    ${point_val}=    Create Dictionary    manufacturerStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Status-OperationalModeStatus
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    operationalModeStatus
    ${point_val}=    Create Dictionary    operationalModeStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Status-StateOfChargeStatus
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    stateOfChargeStatus
    ${point_val}=    Create Dictionary    stateOfChargeStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Status-StorageModeStatus
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    storageModeStatus
    ${point_val}=    Create Dictionary    storageModeStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Status-StorConnectStatus
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    storConnectStatus
    ${point_val}=    Create Dictionary    storConnectStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Settings
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_settings}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_status}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get value from sunspec simulator for direct client settings test
    Set Derid of each point for direct client settings test
    get url of dersettings    ${edev_lfdi}    ${edev_derID}
    get value of settings points

Ieee2030.5-DirectClient-Settings-SetESDelay
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setESDelay
    ${point_val}=    Create Dictionary    setESDelay=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetESRampTms
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setESRampTms
    ${point_val}=    Create Dictionary    setESRampTms=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetESRandomDelay
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setESRandomDelay
    ${point_val}=    Create Dictionary    setESRandomDelay=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetESHighFreq
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setESHighFreq
    ${point_val}=    Create Dictionary    setESHighFreq=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetESLowFreq
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setESLowFreq
    ${point_val}=    Create Dictionary    setESLowFreq=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetGradW
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setGradW
    ${point_val}=    Create Dictionary    setGradW=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxA
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setMaxA
    ${point_val}=    Create Dictionary    setMaxA=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxAh
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setMaxAh
    ${point_val}=    Create Dictionary    setMaxAh=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxChargeRateVA
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setMaxChargeRateVA
    ${point_val}=    Create Dictionary    setMaxChargeRateVA=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxChargeRateW
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setMaxChargeRateW
    ${point_val}=    Create Dictionary    setMaxChargeRateW=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxDischargeRateVA
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setMaxDischargeRateVA
    ${point_val}=    Create Dictionary    setMaxDischargeRateVA=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxDischargeRateW
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setMaxDischargeRateW
    ${point_val}=    Create Dictionary    setMaxDischargeRateW=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxV
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setMaxV
    ${point_val}=    Create Dictionary    setMaxV=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxVA
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setMaxVA
    ${point_val}=    Create Dictionary    setMaxVA=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxW
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setMaxW
    ${point_val}=    Create Dictionary    setMaxW=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxWh
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setMaxWh
    ${point_val}=    Create Dictionary    setMaxWh=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMinPFOverExcited
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setMinPFOverExcited
    ${point_val}=    Create Dictionary    setMinPFOverExcited=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMinPFUnderExcited
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setMinPFUnderExcited
    ${point_val}=    Create Dictionary    setMinPFUnderExcited=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMinV
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setMinV
    ${point_val}=    Create Dictionary    setMinV=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetSoftGradW
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setSoftGradW
    ${point_val}=    Create Dictionary    setSoftGradW=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetVNom
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setVNom
    ${point_val}=    Create Dictionary    setVNom=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetVRef
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setVRef
    ${point_val}=    Create Dictionary    setVRef=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetVRefOfs
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setVRefOfs
    ${point_val}=    Create Dictionary    setVRefOfs=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetESHighVolt
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setESHighVolt
    ${point_val}=    Create Dictionary    setESHighVolt=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetESLowVolt
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setESLowVolt
    ${point_val}=    Create Dictionary    setESLowVolt=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxVar
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setMaxVar
    ${point_val}=    Create Dictionary    setMaxVar=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxVarNeg
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    setMaxVarNeg
    ${point_val}=    Create Dictionary    setMaxVarNeg=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_capability}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_status}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get value from sunspec simulator for direct client capability test
    Set Derid of each point for direct client capability test
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID}
    get value of capability points


Ieee2030.5-DirectClient-Capability-RtgAbnormalCategory
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgAbnormalCategory
    ${point_val}=    Create Dictionary    rtgAbnormalCategory=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgNormalCategory
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgNormalCategory
    ${point_val}=    Create Dictionary    rtgNormalCategory=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxA
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxA
    ${point_val}=    Create Dictionary    rtgMaxA=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxAh
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxAh
    ${point_val}=    Create Dictionary    rtgMaxAh=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxChargeRateVA
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxChargeRateVA
    ${point_val}=    Create Dictionary    rtgMaxChargeRateVA=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxDischargeRateVA
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxDischargeRateVA
    ${point_val}=    Create Dictionary    rtgMaxDischargeRateVA=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxV
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxV
    ${point_val}=    Create Dictionary    rtgMaxV=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxVA
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxVA
    ${point_val}=    Create Dictionary    rtgMaxVA=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxWh
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxWh
    ${point_val}=    Create Dictionary    rtgMaxWh=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMinPFOverExcited
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgMinPFOverExcited
    ${point_val}=    Create Dictionary    rtgMinPFOverExcited=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMinPFUnderExcited
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgMinPFUnderExcited
    ${point_val}=    Create Dictionary    rtgMinPFUnderExcited=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMinV
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgMinV
    ${point_val}=    Create Dictionary    rtgMinV=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgOverExcitedPF
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgOverExcitedPF
    ${point_val}=    Create Dictionary    rtgOverExcitedPF=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgReactiveSusceptance
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgReactiveSusceptance
    ${point_val}=    Create Dictionary    rtgReactiveSusceptance=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgVNom
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgVNom
    ${point_val}=    Create Dictionary    rtgVNom=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxChargeRateW
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxChargeRateW
    ${point_val}=    Create Dictionary    rtgMaxChargeRateW=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxDischargeRateW
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxDischargeRateW
    ${point_val}=    Create Dictionary    rtgMaxDischargeRateW=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxVar
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxVar
    ${point_val}=    Create Dictionary    rtgMaxVar=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxVarNeg
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxVarNeg
    ${point_val}=    Create Dictionary    rtgMaxVarNeg=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxW
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxW
    ${point_val}=    Create Dictionary    rtgMaxW=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgOverExcitedW
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgOverExcitedW
    ${point_val}=    Create Dictionary    rtgOverExcitedW=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgUnderExcitedPF
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgUnderExcitedPF
    ${point_val}=    Create Dictionary    rtgUnderExcitedPF=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgUnderExcitedW
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    rtgUnderExcitedW
    ${point_val}=    Create Dictionary    rtgUnderExcitedW=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Availability
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_availability}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_status}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get value from sunspec simulator for direct client Availability test
    Set Derid of each point for direct client availablility test
    get url of deravailability    ${edev_lfdi}    ${edev_derID}
    get value of availability points


Ieee2030.5-DirectClient-Availability-AvalabilityDuration
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    availabilityDuration
    ${point_val}=    Create Dictionary    availabilityDuration=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Availability-MaxChargeDuration
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    maxChargeDuration
    ${point_val}=    Create Dictionary    maxChargeDuration=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Availability-ReserveChargePercent
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    reserveChargePercent
    ${point_val}=    Create Dictionary    reserveChargePercent=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Availability-ReservePercent
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    reservePercent
    ${point_val}=    Create Dictionary    reservePercent=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Availability-StatVarAvail
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    statVarAvail
    ${point_val}=    Create Dictionary    statVarAvail=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Availability-StatWAvail
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    statWAvail
    ${point_val}=    Create Dictionary    statWAvail=${val}
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-Alarm test
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_alarm}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Sleep    5s
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_status}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get value from sunspec simulator for direct client Alarm test
    get url of LogEvent    ${edev_lfdi}
    get value of Alarm point



Ieee2030.5-DirectClient-Alarm-OverCurrent
    [Tags]    protocol_ieee20305sx
    ${logEventCode}=    get logEventCode    ${logEventCode_OVER_CURRENT}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-OverVoltage
    [Tags]    protocol_ieee20305sx
    ${logEventCode}=    get logEventCode    ${logEventCode_OVER_VOLTAGE}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-UnderVoltage
    [Tags]    protocol_ieee20305sx
    ${logEventCode}=    get logEventCode    ${logEventCode_UNDER_VOLTAGE}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-OverFrequency
    [Tags]    protocol_ieee20305sx
    ${logEventCode}=    get logEventCode    ${logEventCode_OVER_FREQUENCY}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-UnderFrequency
    [Tags]    protocol_ieee20305sx
    ${logEventCode}=    get logEventCode    ${logEventCode_UNDER_FREQUENCY}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-VoltageImbalance
    [Tags]    protocol_ieee20305sx
    ${logEventCode}=    get logEventCode    ${logEventCode_VOLTAGE_IMBALANCE}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-CurrentImbalance
    [Tags]    protocol_ieee20305sx
    ${logEventCode}=    get logEventCode    ${logEventCode_CURRENT_IMBALANCE}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-EmergencyLocal
    [Tags]    protocol_ieee20305sx
    ${logEventCode}=    get logEventCode    ${logEventCode_EMERGENCY_LOCAL}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-EmergencyRemote
    [Tags]    protocol_ieee20305sx
    ${logEventCode}=    get logEventCode    ${logEventCode_EMERGENCY_REMOTE}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-LowPowerInput
    [Tags]    protocol_ieee20305sx
    ${logEventCode}=    get logEventCode    ${logEventCode_LOW_POWER_INPUT}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-PhaseRotation
    [Tags]    protocol_ieee20305sx
    ${logEventCode}=    get logEventCode    ${logEventCode_PHASE_ROTATION}
    verify Alarm points    ${logEventCode}

#Ieee2030.5-DirectClient-Availability
#Ieee2030.5-DirectClient-Availability-AvalabilityDuration
#Ieee2030.5-DirectClient-Availability-MaxChargeDuration
#Ieee2030.5-DirectClient-Availability-ReserveChargePercent
#Ieee2030.5-DirectClient-Availability-ReservePercent
#Ieee2030.5-DirectClient-Availability-StatVarAvail
#Ieee2030.5-DirectClient-Availability-StatWAvail

Ieee2030.5-DirectClient-Alarm-Response-400
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_alarm}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Sleep    5s
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_status}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get value from sunspec simulator for direct client Alarm test
    get url of LogEvent    ${edev_lfdi}
    get value of Alarm point
    ${logEventCode}=    get logEventCode    ${logEventCode_OVER_CURRENT}
    verify Alarm points    ${logEventCode}
    get 400 status code for next alarm
    change value in simulator    ${63001}    bitfield16    fixed    ${0}    00 01
    ${alarmList}=    Wait Until Keyword Succeeds    15x    2s    Check all alarm points posted    ${12}
    ${expected_codes}=    Create List   0
    List Should Contain Sub List    ${alarmList}    ${expected_codes}
    get 400 status code for next alarm
    change value in simulator    ${63001}    bitfield16    fixed    ${0}    00 00
    ${alarmList}=    Wait Until Keyword Succeeds    15x    2s    Check all alarm points posted    ${13}
    ${expected_codes}=    Create List   1    1
    List Should Contain Sub List    ${alarmList}    ${expected_codes}

Ieee2030.5-DirectClient-Capability-Response-400
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_capability}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_status}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get value from sunspec simulator for direct client capability test
    Set Derid of each point for direct client capability test
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID}
    get value of capability points
    ${val}=    get from Dictionary    ${edev_vals}    rtgAbnormalCategory
    ${point_val}=    Create Dictionary    rtgAbnormalCategory=${val}
    Verify value of point present in Dictionary    ${point_val}

    get 400 status code for next capability
    change value in simulator    ${63001}   uint16_12     repeating    ${0}    00 07
    Wait Until Keyword Succeeds    60x    1s    check if capability value is posted    rtgAbnormalCategory    7

    get 400 status code for next capability
    change value in simulator    ${63001}   uint16_12     repeating    ${0}    00 08
    Wait Until Keyword Succeeds    60x    1s    check if capability value is posted    rtgAbnormalCategory    8


Ieee2030.5-DirectClient-Settings-Response-400
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_settings}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_status}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get value from sunspec simulator for direct client settings test
    Set Derid of each point for direct client settings test
    get url of dersettings    ${edev_lfdi}    ${edev_derID}
    get value of settings points
    ${val}=    get from Dictionary    ${edev_vals}    setESHighFreq
    ${point_val}=    Create Dictionary    setESHighFreq=${val}
    Verify value of point present in Dictionary    ${point_val}

    get 400 status code for next settings
    change value in simulator    ${63001}    uint16_13    repeating    ${0}    00 07
    Wait Until Keyword Succeeds    60x    1s    check if settings value is posted    setESHighFreq    7

    get 400 status code for next settings
    change value in simulator    ${63001}    uint16_13    repeating    ${0}    00 08
    Wait Until Keyword Succeeds    60x    1s    check if settings value is posted    setESHighFreq    8

Ieee2030.5-Directclient-XMLWithEmptyTag
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Toggle single tag close
    ...    AND    Post mirror usage point
    ...    AND    Initial setup sunspec modbus
    ...    AND    change value in simulator    ${101}    TmpCab    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${63001}    int16_1    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${63001}    int16_2    fixed    ${0}    00 1f
    ...    AND    change value in simulator    ${63001}    int16_3    fixed    ${0}    00 20
    ...    AND    change value in simulator    ${63001}    int16_4    fixed    ${0}    00 21
    ...    AND    change value in simulator    ${63001}    int16_5    fixed    ${0}    00 22
    ...    AND    change value in simulator    ${63001}    int16_u    fixed    ${0}    00 23
    ...    AND    change value in simulator    ${63001}    uint16_1    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${63001}    uint16_2    fixed    ${0}    00 1f
    ...    AND    change value in simulator    ${63001}    uint16_3    fixed    ${0}    00 20
    ...    AND    change value in simulator    ${63001}    uint16_4    fixed    ${0}    00 21
    ...    AND    change value in simulator    ${63001}    uint16_5    fixed    ${0}    00 22
    ...    AND    change value in simulator    ${63001}    uint16_u    fixed    ${0}    00 23
    ...    AND    change value in simulator    ${63001}    int32_1    fixed    ${0}    00 1e 00 00
    ...    AND    change value in simulator    ${63001}    int32_2    fixed    ${0}    00 1f 00 00
    ...    AND    change value in simulator    ${63001}    int32_3    fixed    ${0}    00 20 00 00
    ...    AND    change value in simulator    ${63001}    int32_4    fixed    ${0}    00 21 00 00
    ...    AND    change value in simulator    ${63001}    uint32_1    fixed    ${0}    00 22 00 00
    ...    AND    change value in simulator    ${63001}    uint32_2    fixed    ${0}    00 23 00 00
    ...    AND    change value in simulator    ${63001}    uint32_3    fixed    ${0}    00 23 00 00
    ...    AND    change value in simulator    ${63001}    uint32_4    fixed    ${0}    00 23 00 00
    ...    AND    change value in simulator    ${63001}    uint32_5    fixed    ${0}    00 23 00 00
    ...    AND    change value in simulator    ${63001}    uint32_u    fixed    ${0}    00 23 00 00
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get value from sunspec simulator for Direct client Mirror usage point Test
    Set mrid of each point for Direct client Mirror usage point Test
    get the url to the Mirror usage point of the end device    ${edev_mRID}
    get all Monitoring Point values of the end device
    ${mrid}=    get from Dictionary    ${function_mrid}    Current
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

# Marking Tagging testcase as not_ready – invalid after KIOE-736 fix
Ieee2030.5-DirectClient-NoHrefAttributeInResponse
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]    protocol_ieee20305sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Avoid HREF in DeviceCapability
    ...    AND    Initial setup sunspec modbus
    ...    AND    change value in simulator    ${101}    TmpCab    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${63001}    int16_1    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${63001}    int16_2    fixed    ${0}    00 1f
    ...    AND    change value in simulator    ${63001}    int16_3    fixed    ${0}    00 20
    ...    AND    change value in simulator    ${63001}    int16_4    fixed    ${0}    00 21
    ...    AND    change value in simulator    ${63001}    int16_5    fixed    ${0}    00 22
    ...    AND    change value in simulator    ${63001}    int16_u    fixed    ${0}    00 23
    ...    AND    change value in simulator    ${63001}    uint16_1    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${63001}    uint16_2    fixed    ${0}    00 1f
    ...    AND    change value in simulator    ${63001}    uint16_3    fixed    ${0}    00 20
    ...    AND    change value in simulator    ${63001}    uint16_4    fixed    ${0}    00 21
    ...    AND    change value in simulator    ${63001}    uint16_5    fixed    ${0}    00 22
    ...    AND    change value in simulator    ${63001}    uint16_u    fixed    ${0}    00 23
    ...    AND    change value in simulator    ${63001}    int32_1    fixed    ${0}    00 1e 00 00
    ...    AND    change value in simulator    ${63001}    int32_2    fixed    ${0}    00 1f 00 00
    ...    AND    change value in simulator    ${63001}    int32_3    fixed    ${0}    00 20 00 00
    ...    AND    change value in simulator    ${63001}    int32_4    fixed    ${0}    00 21 00 00
    ...    AND    change value in simulator    ${63001}    uint32_1    fixed    ${0}    00 22 00 00
    ...    AND    change value in simulator    ${63001}    uint32_2    fixed    ${0}    00 23 00 00
    ...    AND    change value in simulator    ${63001}    uint32_3    fixed    ${0}    00 23 00 00
    ...    AND    change value in simulator    ${63001}    uint32_4    fixed    ${0}    00 23 00 00
    ...    AND    change value in simulator    ${63001}    uint32_5    fixed    ${0}    00 23 00 00
    ...    AND    change value in simulator    ${63001}    uint32_u    fixed    ${0}    00 23 00 00
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get value from sunspec simulator for Direct client Mirror usage point Test
    Set mrid of each point for Direct client Mirror usage point Test
    get the url to the Mirror usage point of the end device    ${edev_mRID}
    get all Monitoring Point values of the end device


    # Verify value from sunspec simulator equals received value    ${edev_vals}

    ${mrid}=    get from Dictionary    ${function_mrid}    Current
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Voltage
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Frequency
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Power Factor
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Real Power
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Apparent Power
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Reactive Power
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Temperature
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Relative Temperature
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Energy joule
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Cubic Meter
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Volts Squared
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Amp Squared
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Ampere-hours/Available Charge
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Cubic Feet
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Cubic Feet per Hour
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Cubic Meter per Hour
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    US Gallons
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    US Gallons per Hour
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Imperial Gallons
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Imperial Gallons per Hour
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    British Thermal Units
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    British Thermal Units per Hour
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Liter
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Liters per Hour
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Gauge
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Absolute Gauge
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Therm
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

    ${mrid}=    get from Dictionary    ${function_mrid}    Not Applicable
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-ScaleFactor
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_scale_factor}
    ...    AND    Initial setup sunspec modbus    ${dev_map_scalefactor}
    ...    AND    change value in simulator    ${63001}    int16_1    fixed    ${0}    00 0F
    ...    AND    change value in simulator    ${63001}    int16_2    fixed    ${0}    00 10
    ...    AND    change value in simulator    ${63001}    int16_3    fixed    ${0}    00 11
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_scale_factor}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    [Teardown]    fetch log and check Leak any

    sleep    2s
    Pass Execution    Success


Ieee2030.5-DirectClient-opModFixedW-ActivePower-Scale-0.01
    [Tags]    protocol_ieee20305sx
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint32_3    fixed    ${0}    ${95}

Ieee2030.5-DirectClient-opModFixedW-MaxChargeRateW-Scale-0.01
    [Tags]    protocol_ieee20305sx
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int32    repeating    ${1}    ${0}

Ieee2030.5-DirectClient-opModFixedW-MaxDisChargeRateW-Scale-0.01
    [Tags]    protocol_ieee20305sx
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint32    repeating    ${0}    ${95}

Ieee2030.5-DirectClient-opModFixedVar-Scale-0.01
    [Tags]    protocol_ieee20305sx
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int16_11    repeating    ${3}    ${50}

Ieee2030.5-DirectClient-opModMaxLimW-ActivePower-Scale-0.01
    [Tags]    protocol_ieee20305sx
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int16_11    repeating    ${0}    ${100}

Ieee2030.5-DirectClient-DefaultDerControl-setESDelay-Scale-0.01
    [Tags]    protocol_ieee20305sx
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int32_3    fixed    ${0}    ${12}

Ieee2030.5-DirectClient-RampTms-RampTms-Scale-0.01
    [Tags]    protocol_ieee20305sx
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11    repeating    ${1}    ${85}

Ieee2030.5-DirectClient-opModVoltVar-AutonomousVRefTimeConstant-Scale-0.01
    [Tags]    protocol_ieee20305sx
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11    repeating    ${3}    ${15}

Ieee2030.5-DirectClient-opModVoltVar-vRef-Scale-0.01
    [Tags]    protocol_ieee20305sx
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int16_4    fixed    ${0}    ${16}

Ieee2030.5-DirectClient-opModFreqDroop-OpenLoopTms-Scale-0.01
    [Tags]    protocol_ieee20305sx
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int32    repeating    ${2}    ${65}

Ieee2030.5-DirectClient-opModVoltVar-OpenLoopTms-Scale-0.01
    [Tags]    protocol_ieee20305sx
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int16_11    repeating    ${2}    ${17}

Ieee2030.5-DirectClient-opModVoltVar-RampDecTms-Scale-0.01
    [Tags]    protocol_ieee20305sx
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_11    repeating    ${0}    ${18}

Ieee2030.5-DirectClient-opModVoltVar-RampIncTms-Scale-0.01
    [Tags]    protocol_ieee20305sx
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    int32    repeating    ${3}    ${19}

Ieee2030.5-DirectClient-opModVoltVar-RampPT1Tms-Scale-0.01
    [Tags]    protocol_ieee20305sx
    Run Keyword And Continue On Failure    verify command is being written to point    ${63001}    uint16_4    fixed    ${0}    ${20}

Ieee2030.5-DirectClient-DerSettings-SetESDelay-Scale-100
    [Tags]    protocol_ieee20305sx
    get url of dersettings    7A9A34424F5EFABDC646113053D7C6520C676D6E    1
    ${settingspoints}=    Create List    setESDelay
    Set Test Variable    ${settingspoints}
    get value of settings points
    ${point_val}=    Create Dictionary    setESDelay=1500
    Verify value of point present in Dictionary    ${point_val}

Ieee2030.5-DirectClient-DerStatus-StateOfChargeStatusType-Scale-100
    [Tags]    protocol_ieee20305sx
    [Teardown]    Run Keywords    stop 2030.5 server
    ...    AND    stop sunspec simulator
    get url of derstatus    7A9A34424F5EFABDC646113053D7C6520C676D6E    1
    ${statuspoints}=    Create List     stateOfChargeStatus
    Set Test Variable    ${statuspoints}
    get value of status points
    ${point_val}=    Create Dictionary    stateOfChargeStatus=1700
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_scale_factor}
    ...    AND    Initial setup sunspec modbus    ${dev_map_scalefactor}
    ...    AND    change value in simulator    ${63001}    int16_1    fixed    ${0}    00 03    #-4
    ...    AND    change value in simulator    ${63001}    int16_2    fixed    ${0}    00 03    #-3
    ...    AND    change value in simulator    ${63001}    int16_3    fixed    ${0}    00 03    #-2
    ...    AND    change value in simulator    ${63001}    int16_4    fixed    ${0}    00 03    #-1
    ...    AND    change value in simulator    ${63001}    int16_5    fixed    ${0}    7F C8    #0
    ...    AND    change value in simulator    ${63001}    uint16_1    fixed    ${0}    7F C8    #1
    ...    AND    change value in simulator    ${63001}    uint16_2    fixed    ${0}    7F C8    #2
    ...    AND    change value in simulator    ${63001}    uint16_3    fixed    ${0}    7F C8    #3
    ...    AND    change value in simulator    ${63001}    uint16_4    fixed    ${0}    7F C8    #4
    ...    AND    change value in simulator    ${63001}    int32_1    fixed    ${0}    00 00 00 02      #-5
    ...    AND    change value in simulator    ${63001}    int32_2    fixed    ${0}    00 00 00 02    #-6
    ...    AND    change value in simulator    ${63001}    int32_3    fixed    ${0}    00 00 00 02    #-7
    ...    AND    change value in simulator    ${63001}    int32_4    fixed    ${0}    00 00 00 02    #-8
    ...    AND    change value in simulator    ${63001}    int32_5    fixed    ${0}    00 00 00 02    #-9
    ...    AND    change value in simulator    ${63001}    uint32_1    fixed    ${0}    7F FE B9 40     #5
    ...    AND    change value in simulator    ${63001}    uint32_2    fixed    ${0}    7F FE B9 40    #6
    ...    AND    change value in simulator    ${63001}    uint32_3    fixed    ${0}    7F FE B9 40    #7
    ...    AND    change value in simulator    ${63001}    uint32_4    fixed    ${0}    7F FE B9 40    #8
    ...    AND    change value in simulator    ${63001}    uint32_5    fixed    ${0}    7F FE B9 40    #9
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_power_of_ten_multiplier}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get the url to the Mirror usage point of the end device    4CA060A960010000CFB920EC000010C7
    ${edev_vals}=    create Dictionary

    set to Dictionary    ${edev_vals}    5a730e38c00100124bfdcf19000010c7    ${3}
    set to Dictionary    ${edev_vals}    5a730e38c00100134bfdfa01000010c7    ${3}
    set to Dictionary    ${edev_vals}    5a730e38c00100144bfe2241000010c7    ${3}
    set to Dictionary    ${edev_vals}    5a730e38c00100154bfe7df9000010c7    ${3}
    set to Dictionary    ${edev_vals}    5a730e38c00100174bfead30000010c7    ${32712}
    set to Dictionary    ${edev_vals}    5a730e38c00100194bff3569000010c7    ${32710}
    set to Dictionary    ${edev_vals}    5a730e38c001001a4bff50e1000010c7    ${32700}
    set to Dictionary    ${edev_vals}    5a730e38c001001b4bff6a91000010c7    ${33000}
    set to Dictionary    ${edev_vals}    5a730e38c001001c4bffacf1000010c7    ${30000}
    set to Dictionary    ${edev_vals}    5a730e38c00100204c00c571000010c7    ${2}
    set to Dictionary    ${edev_vals}    5a730e38c00100214c00eba9000010c7    ${2}
    set to Dictionary    ${edev_vals}    5a730e38c00100224c010f21000010c7    ${2}
    set to Dictionary    ${edev_vals}    5a730e38c00100244c012dd9000010c7    ${2}
    set to Dictionary    ${edev_vals}    5a730e38c00100254c0151a8000010c7    ${2}
    set to Dictionary    ${edev_vals}    5a730e38c00100274c01b37a000010c7    ${2147400000}
    set to Dictionary    ${edev_vals}    5a730e38c00100284c01cc81000010c7    ${2147000000}
    set to Dictionary    ${edev_vals}    5a730e38c00100294c01e882000010c7    ${2150000000}
    set to Dictionary    ${edev_vals}    5a730e38c001002b4c0203c1000010c7    ${2100000000}
    set to Dictionary    ${edev_vals}    5a730e38c001002c4c021c08000010c7    ${2000000000}

    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${19}
    get all Monitoring Point values of the end device

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Nano
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c00100254c0151a8000010c7
    ${point_val}=    Create Dictionary    5a730e38c00100254c0151a8000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Pot_-8
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c00100244c012dd9000010c7
    ${point_val}=    Create Dictionary    5a730e38c00100244c012dd9000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Pot_-7
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c00100224c010f21000010c7
    ${point_val}=    Create Dictionary    5a730e38c00100224c010f21000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Micro
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c00100214c00eba9000010c7
    ${point_val}=    Create Dictionary    5a730e38c00100214c00eba9000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Pot_-5
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c00100204c00c571000010c7
    ${point_val}=    Create Dictionary    5a730e38c00100204c00c571000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Pot_-4
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c00100124bfdcf19000010c7
    ${point_val}=    Create Dictionary    5a730e38c00100124bfdcf19000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Milli
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c00100134bfdfa01000010c7
    ${point_val}=    Create Dictionary    5a730e38c00100134bfdfa01000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Centi
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c00100144bfe2241000010c7
    ${point_val}=    Create Dictionary    5a730e38c00100144bfe2241000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Deci
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c00100154bfe7df9000010c7
    ${point_val}=    Create Dictionary    5a730e38c00100154bfe7df9000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-None
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c00100174bfead30000010c7
    ${point_val}=    Create Dictionary    5a730e38c00100174bfead30000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Deca
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c00100194bff3569000010c7
    ${point_val}=    Create Dictionary    5a730e38c00100194bff3569000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Hecto
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c001001a4bff50e1000010c7
    ${point_val}=    Create Dictionary    5a730e38c001001a4bff50e1000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Kilo
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c001001b4bff6a91000010c7
    ${point_val}=    Create Dictionary    5a730e38c001001b4bff6a91000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Pot_4
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c001001c4bffacf1000010c7
    ${point_val}=    Create Dictionary    5a730e38c001001c4bffacf1000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Pot_5
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c00100274c01b37a000010c7
    ${point_val}=    Create Dictionary    5a730e38c00100274c01b37a000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Mega
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c00100284c01cc81000010c7
    ${point_val}=    Create Dictionary    5a730e38c00100284c01cc81000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Pot_7
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c00100294c01e882000010c7
    ${point_val}=    Create Dictionary    5a730e38c00100294c01e882000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Pot_8
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c001002b4c0203c1000010c7
    ${point_val}=    Create Dictionary    5a730e38c001002b4c0203c1000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-PowerOfTenMultiplier-Giga
    [Tags]    protocol_ieee20305sx
    ${val}=    get from Dictionary    ${edev_vals}    5a730e38c001002c4c021c08000010c7
    ${point_val}=    Create Dictionary    5a730e38c001002c4c021c08000010c7=${val}
    Verify value from sunspec simulator equals received value    ${point_val}

Ieee2030.5-DirectClient-Polling-EndDeviceList                 #To Check whether polling happens even after a parse error for EndDeviceList.
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_enddevicelist}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_enddevicelist}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    Log To Console    Waiting 2 minutes...
    sleep    120s
    ${count_EndDeviceList}=                 Get pollcount of resource    /EndDeviceList/edev1
    ${count_EndDeviceList}=                 Convert To Integer    ${count_EndDeviceList}

    Set Suite Variable    ${count_EndDeviceList}
    Should Be True    ${count_EndDeviceList} >= 4    msg=Poll count should be greater than 4

Ieee2030.5-DirectClient-SunspecModbusMaster-GroupCommandTimeout
    [Tags]    protocol_ieee20305sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_commandtimeout}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    setup portForwarder
    ...    AND    start portForwarder    5002    ${EXT_DEV_IP}    1502    modbus_tcp
    ...    AND    portForwarder register address to watch and pause    ${16}    ${6559}
    ...    AND    portForwarder Start watching
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_commandreponsetimeout}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop portForwarder
    ...    AND    stop 2030.5 server

    sleep    65s                            #Takes 1 minute for TCP Timeout, sunspec master goes offline.
    resume portForwarder                    #Resuming portforwarding, sunspec modbus master reconnects.
    sleep    15s
    fetch value and check if written    ${707}    Crv.MustTrip.ActPt    repeating    ${1}    ${10}       #Verify command is written for next default der control.

SunspecModbusMaster-ScaleFactorProfile-AnalogOutput
    [Tags]    protocol_ieee20305sx    not_ready  
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_scalefactor_output}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${704}    WSet_SF    fixed    ${0}    00 01      #Setting Wset scale factor as 1
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_dynamicScaleFactor}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    verify command is being written to point    ${704}    WSet    fixed    ${0}    ${52}
    change value in simulator    ${704}    WSet_SF    fixed    ${0}    00 00      #Setting Wset scale factor as 0
    sleep    12s
    verify command is being written to point    ${704}    WSet    fixed    ${0}    ${521}

SunspecModbusMaster-DynamicScaleFactor-MultipleCommands
    [Tags]    protocol_ieee20305sx      not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_scalefactor_output}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${705}    DeptRef_SF    fixed    ${0}    00 02      #Setting y axis scale factor as 2
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_dynamicScaleFactor_MultipleCommands}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    verify command is being written to point    ${705}      Crv.Pt.Var1    fixed    ${0}    ${1}       #OpmodVoltVar, Var1
    verify command is being written to point    ${705}      Crv.Pt.Var2    fixed    ${0}    ${2}       #OpmodVoltVar, Var2
    verify command is being written to point    ${705}      Crv.Pt.Var3    fixed    ${0}    ${3}       #OpmodVoltVar, Var3
    change value in simulator    ${705}    DeptRef_SF    fixed    ${0}    00 00                     #Setting y axis scale factor as 0
    sleep    12s
    verify command is being written to point    ${705}      Crv.Pt.Var1    fixed    ${0}    ${100}     #OpmodVoltVar, Var1
    verify command is being written to point    ${705}      Crv.Pt.Var2    fixed    ${0}    ${200}     #OpmodVoltVar, Var2
    verify command is being written to point    ${705}      Crv.Pt.Var3    fixed    ${0}    ${300}     #OpmodVoltVar, Var3

SunspecModbusMaster-ScaleFactorProfile-PositiveExponentSF
    [Tags]    protocol_ieee20305sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_scalefactor_output}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${704}    WSet_SF    fixed    ${0}    00 02      #Setting Wset scale factor as 2
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_dynamicScaleFactor}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    verify command is being written to point    ${704}    WSet    fixed    ${0}    ${5}
    change value in simulator    ${704}    WSet_SF    fixed    ${0}    00 00      #Setting Wset scale factor as 0
    sleep    12s
    verify command is being written to point    ${704}    WSet    fixed    ${0}    ${521}

SunspecModbusMaster-ScaleFactorProfile-NegativeExponentSF
    [Tags]    protocol_ieee20305sx   not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_scalefactor_output}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${704}    WSet_SF    fixed    ${0}    FF FF      #Setting Wset scale factor as -1
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_dynamicScaleFactor}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    verify command is being written to point    ${704}    WSet    fixed    ${0}    ${5210}
    change value in simulator    ${704}    WSet_SF    fixed    ${0}    00 00      #Setting Wset scale factor as 0
    sleep    12s
    verify command is being written to point    ${704}    WSet    fixed    ${0}    ${521}

SunspecModbusMaster-ScaleFactorProfile-ZeroExponentSF
    [Tags]    protocol_ieee20305sx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_scalefactor_output}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${704}    WSet_SF    fixed    ${0}    00 00      #Setting Wset scale factor as 1
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_dynamicScaleFactor}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    verify command is being written to point    ${704}    WSet    fixed    ${0}    ${521}

SunspecModbusMaster-StaticScaleFactor-SingleCommands
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_scalefactor_output}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${704}    WSet_SF    fixed    ${0}    00 02      #Setting Wset scale factor as 2
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_staticScaleFactor}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    verify command is being written to point    ${704}    WSet    fixed    ${0}    ${5}
    change value in simulator    ${704}    WSet_SF    fixed    ${0}    00 00      #Setting Wset scale factor as 0, since static scaling factor, change won't be reflectd.
    sleep    12s
    verify command is being written to point    ${704}    WSet    fixed    ${0}    ${5}

SunspecModbusMaster-StaticScaleFactor-MultipleCommands
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_scalefactor_output}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${705}    DeptRef_SF    fixed    ${0}    00 02      #Setting y axis scale factor as 2
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_staticScaleFactor_MultipleCommands}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    verify command is being written to point    ${705}      Crv.Pt.Var1    fixed    ${0}    ${1}       #OpmodVoltVar, Var1
    verify command is being written to point    ${705}      Crv.Pt.Var2    fixed    ${0}    ${2}       #OpmodVoltVar, Var2
    verify command is being written to point    ${705}      Crv.Pt.Var3    fixed    ${0}    ${3}       #OpmodVoltVar, Var3
    change value in simulator    ${705}    DeptRef_SF    fixed    ${0}    00 00                     #Setting y axis scale factor as 0
    sleep    12s
    verify command is being written to point    ${705}      Crv.Pt.Var1    fixed    ${0}    ${1}       #OpmodVoltVar, Var1
    verify command is being written to point    ${705}      Crv.Pt.Var2    fixed    ${0}    ${2}       #OpmodVoltVar, Var2
    verify command is being written to point    ${705}      Crv.Pt.Var3    fixed    ${0}    ${3}       #OpmodVoltVar, Var3

Ieee2030.5-DirectClient-Capability-Modessupported
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_modessupported}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${3}    ${4}    ${7}    ${9}    ${11}    ${12}    ${13}    #Set bits for value 1500
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${702}    CtrlModes    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    modesSupported
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${modessupported_vals}=    get from Dictionary    ${recvd_point_vals}     modesSupported
    ${modessupported_vals}=    Evaluate    int("${modessupported_vals}",16)
    Should be equal    ${expected_value}    ${modessupported_vals}

Ieee2030.5-DirectClient-Capability-Modessupported-opModMaxLimW
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_modessupported}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${0}                                                      #Set index 0
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${702}    CtrlModes    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    modesSupported
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${modessupported_vals}=    get from Dictionary    ${recvd_point_vals}     modesSupported
    ${modessupported_vals}=    Evaluate    int("${modessupported_vals}",16)
    Should be equal    ${expected_value}    ${modessupported_vals}

Ieee2030.5-DirectClient-Capability-Modessupported-opModFixedW
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_modessupported}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${1}                                                      #Set index 1
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${702}    CtrlModes    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    modesSupported
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${modessupported_vals}=    get from Dictionary    ${recvd_point_vals}     modesSupported
    ${modessupported_vals}=    Evaluate    int("${modessupported_vals}",16)
    Should be equal    ${expected_value}    ${modessupported_vals}

Ieee2030.5-DirectClient-Capability-Modessupported-opModFixedVar
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_modessupported}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${2}                                                      #Set index 2
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${702}    CtrlModes    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    modesSupported
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${modessupported_vals}=    get from Dictionary    ${recvd_point_vals}     modesSupported
    ${modessupported_vals}=    Evaluate    int("${modessupported_vals}",16)
    Should be equal    ${expected_value}    ${modessupported_vals}

Ieee2030.5-DirectClient-Capability-Modessupported-opModFixedPFAbsorbW-opModFixedPFInjectW
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_modessupported}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${3}                                                      #Set index 3
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${702}    CtrlModes    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    modesSupported
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${modessupported_vals}=    get from Dictionary    ${recvd_point_vals}     modesSupported
    ${modessupported_vals}=    Evaluate    int("${modessupported_vals}",16)
    Should be equal    ${expected_value}    ${modessupported_vals}

Ieee2030.5-DirectClient-Capability-Modessupported-opModVoltVar
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_modessupported}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${4}                                                      #Set index 4
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${702}    CtrlModes    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    modesSupported
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${modessupported_vals}=    get from Dictionary    ${recvd_point_vals}     modesSupported
    ${modessupported_vals}=    Evaluate    int("${modessupported_vals}",16)
    Should be equal    ${expected_value}    ${modessupported_vals}

Ieee2030.5-DirectClient-Capability-Modessupported-opModFreqWatt
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_modessupported}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${5}                                                      #Set index 5
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${702}    CtrlModes    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    modesSupported
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${modessupported_vals}=    get from Dictionary    ${recvd_point_vals}     modesSupported
    ${modessupported_vals}=    Evaluate    int("${modessupported_vals}",16)
    Should be equal    ${expected_value}    ${modessupported_vals}

Ieee2030.5-DirectClient-Capability-Modessupported-opModLVRTMayTrip-opModLVRTMomentaryCessation-opModLVRTMustTrip
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_modessupported}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${7}                                                     #Set index 7
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedAndModesEnabled    ${SetBits}
    change value in simulator    ${702}    CtrlModes    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    modesSupported
    Set Test Variable    ${capabilitypoints}
    sleep    15s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${modessupported_vals}=    get from Dictionary    ${recvd_point_vals}     modesSupported
    ${modessupported_vals}=    Evaluate    int("${modessupported_vals}",16)
    Should be equal    ${expected_value}    ${modessupported_vals}

Ieee2030.5-DirectClient-Capability-Modessupported-opModHVRTMayTrip-opModHVRTMomentaryCessation-opModHVRTMustTrip
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_modessupported}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${8}                                                      #Set index 8
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${702}    CtrlModes    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    modesSupported
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${modessupported_vals}=    get from Dictionary    ${recvd_point_vals}     modesSupported
    ${modessupported_vals}=    Evaluate    int("${modessupported_vals}",16)
    Should be equal    ${expected_value}    ${modessupported_vals}

Ieee2030.5-DirectClient-Capability-Modessupported-opModWattVar
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_modessupported}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${9}                                                      #Set index 9
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${702}    CtrlModes    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    modesSupported
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${modessupported_vals}=    get from Dictionary    ${recvd_point_vals}     modesSupported
    ${modessupported_vals}=    Evaluate    int("${modessupported_vals}",16)
    Should be equal    ${expected_value}    ${modessupported_vals}

Ieee2030.5-DirectClient-Capability-Modessupported-opModVoltWatt
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_modessupported}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${10}                                                      #Set index 10
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${702}    CtrlModes    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    modesSupported
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${modessupported_vals}=    get from Dictionary    ${recvd_point_vals}     modesSupported
    ${modessupported_vals}=    Evaluate    int("${modessupported_vals}",16)
    Should be equal    ${expected_value}    ${modessupported_vals}

Ieee2030.5-DirectClient-Capability-Modessupported-opModLFRTMayTrip-opModLFRTMustTrip
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_modessupported}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${12}                                                      #Set index 12
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${702}    CtrlModes    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    modesSupported
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${modessupported_vals}=    get from Dictionary    ${recvd_point_vals}     modesSupported
    ${modessupported_vals}=    Evaluate    int("${modessupported_vals}",16)
    Should be equal    ${expected_value}    ${modessupported_vals}

Ieee2030.5-DirectClient-Capability-Modessupported-opModHFRTMayTrip-opModHFRTMustTrip
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_modessupported}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${13}                                                      #Set index 13
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${702}    CtrlModes    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    modesSupported
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${modessupported_vals}=    get from Dictionary    ${recvd_point_vals}     modesSupported
    ${modessupported_vals}=    Evaluate    int("${modessupported_vals}",16)
    Should be equal    ${expected_value}    ${modessupported_vals}

Ieee2030.5-DirectClient-Capability-Modessupported-DERObject
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_staticmodessupported}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    modesSupported
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${modessupported_vals}=    get from Dictionary    ${recvd_point_vals}     modesSupported
    ${modessupported_vals}=    Evaluate    int("${modessupported_vals}",16)
    set suite variable     ${modessupported_vals}
    Should be equal    ${134217727}    ${modessupported_vals}

    ${bit_val}=     Evaluate    (1 << 20)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 7)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 6)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 4)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 5)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 23)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 9)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 17)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 18)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 19)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 12)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 13)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 14)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 26)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 24)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 15)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 16)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 10)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 11)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 0)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 1)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 2)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 3)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 8)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 21)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 22)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

    ${bit_val}=     Evaluate    (1 << 25)
    ${bit_set}=    Evaluate    ${modessupported_vals} & ${bit_val}
    should not be equal    ${bit_set}    ${0}

Ieee2030.5-DirectClient-Settings-ModesEnabled
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_settings_modesenabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${3}    ${4}    ${7}    ${9}    ${11}    ${12}    ${13}    #Set bits for value 1500
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${63001}    bitfield32_u    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${settingspoints}=    Create List    modesEnabled
    Set Test Variable    ${settingspoints}
    sleep    10s
    get url of dersettings    ${edev_lfdi}    ${edev_derID_1}
    get value of settings points
    ${modesenabled_vals}=    get from Dictionary    ${recvd_point_vals}     modesEnabled
    ${modesenabled_vals}=    Evaluate    int("${modesenabled_vals}",16)
    Should be equal    ${expected_value}    ${modesenabled_vals}

Ieee2030.5-DirectClient-Settings-ModesEnabled-opModMaxLimW
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_settings_modesenabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${0}    #Set index 0
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${63001}    bitfield32_u    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${settingspoints}=    Create List    modesEnabled
    Set Test Variable    ${settingspoints}
    sleep    10s
    get url of dersettings    ${edev_lfdi}    ${edev_derID_1}
    get value of settings points
    ${modesenabled_vals}=    get from Dictionary    ${recvd_point_vals}     modesEnabled
    ${modesenabled_vals}=    Evaluate    int("${modesenabled_vals}",16)
    Should be equal    ${expected_value}    ${modesenabled_vals}

Ieee2030.5-DirectClient-Settings-ModesEnabled-opModFixedW
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_settings_modesenabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${1}    #Set index 1
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${63001}    bitfield32_u    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${settingspoints}=    Create List    modesEnabled
    Set Test Variable    ${settingspoints}
    sleep    10s
    get url of dersettings    ${edev_lfdi}    ${edev_derID_1}
    get value of settings points
    ${modesenabled_vals}=    get from Dictionary    ${recvd_point_vals}     modesEnabled
    ${modesenabled_vals}=    Evaluate    int("${modesenabled_vals}",16)
    Should be equal    ${expected_value}    ${modesenabled_vals}

Ieee2030.5-DirectClient-Settings-ModesEnabled-opModFixedVar
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_settings_modesenabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${2}    #Set index 2
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${63001}    bitfield32_u    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${settingspoints}=    Create List    modesEnabled
    Set Test Variable    ${settingspoints}
    sleep    10s
    get url of dersettings    ${edev_lfdi}    ${edev_derID_1}
    get value of settings points
    ${modesenabled_vals}=    get from Dictionary    ${recvd_point_vals}     modesEnabled
    ${modesenabled_vals}=    Evaluate    int("${modesenabled_vals}",16)
    Should be equal    ${expected_value}    ${modesenabled_vals}

Ieee2030.5-Intermediate-certificate-chain
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_settings_modesenabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    Intermediate_chain.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${2}    #Set index 2
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${63001}    bitfield32_u    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${settingspoints}=    Create List    modesEnabled
    Set Test Variable    ${settingspoints}
    sleep    10s
    get url of dersettings    ${edev_lfdi}    ${edev_derID_1}
    get value of settings points
    ${modesenabled_vals}=    get from Dictionary    ${recvd_point_vals}     modesEnabled
    ${modesenabled_vals}=    Evaluate    int("${modesenabled_vals}",16)
    Should be equal    ${expected_value}    ${modesenabled_vals}

Ieee2030.5-DirectClient-Settings-ModesEnabled-opModFixedPFAbsorbW-opModFixedPFInjectW
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_settings_modesenabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${3}    #Set index 3
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${63001}    bitfield32_u    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${settingspoints}=    Create List    modesEnabled
    Set Test Variable    ${settingspoints}
    sleep    10s
    get url of dersettings    ${edev_lfdi}    ${edev_derID_1}
    get value of settings points
    ${modesenabled_vals}=    get from Dictionary    ${recvd_point_vals}     modesEnabled
    ${modesenabled_vals}=    Evaluate    int("${modesenabled_vals}",16)
    Should be equal    ${expected_value}    ${modesenabled_vals}

Ieee2030.5-DirectClient-Settings-ModesEnabled-opModVoltVar
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_settings_modesenabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${4}    #Set index 4
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${63001}    bitfield32_u    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${settingspoints}=    Create List    modesEnabled
    Set Test Variable    ${settingspoints}
    sleep    10s
    get url of dersettings    ${edev_lfdi}    ${edev_derID_1}
    get value of settings points
    ${modesenabled_vals}=    get from Dictionary    ${recvd_point_vals}     modesEnabled
    ${modesenabled_vals}=    Evaluate    int("${modesenabled_vals}",16)
    Should be equal    ${expected_value}    ${modesenabled_vals}

Ieee2030.5-DirectClient-Settings-ModesEnabled-opModFreqWatt
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_settings_modesenabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${5}    #Set index 5
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${63001}    bitfield32_u    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${settingspoints}=    Create List    modesEnabled
    Set Test Variable    ${settingspoints}
    sleep    10s
    get url of dersettings    ${edev_lfdi}    ${edev_derID_1}
    get value of settings points
    ${modesenabled_vals}=    get from Dictionary    ${recvd_point_vals}     modesEnabled
    ${modesenabled_vals}=    Evaluate    int("${modesenabled_vals}",16)
    Should be equal    ${expected_value}    ${modesenabled_vals}

Ieee2030.5-DirectClient-Settings-ModesEnabled-opModLVRTMayTrip-opModLVRTMomentaryCessation-opModLVRTMustTrip
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_settings_modesenabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${7}    #Set index 7
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${63001}    bitfield32_u    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${settingspoints}=    Create List    modesEnabled
    Set Test Variable    ${settingspoints}
    sleep    10s
    get url of dersettings    ${edev_lfdi}    ${edev_derID_1}
    get value of settings points
    ${modesenabled_vals}=    get from Dictionary    ${recvd_point_vals}     modesEnabled
    ${modesenabled_vals}=    Evaluate    int("${modesenabled_vals}",16)
    Should be equal    ${expected_value}    ${modesenabled_vals}

Ieee2030.5-DirectClient-Settings-ModesEnabled-opModHVRTMayTrip-opModHVRTMomentaryCessation-opModHVRTMustTrip
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_settings_modesenabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${8}    #Set index 8
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${63001}    bitfield32_u    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${settingspoints}=    Create List    modesEnabled
    Set Test Variable    ${settingspoints}
    sleep    10s
    get url of dersettings    ${edev_lfdi}    ${edev_derID_1}
    get value of settings points
    ${modesenabled_vals}=    get from Dictionary    ${recvd_point_vals}     modesEnabled
    ${modesenabled_vals}=    Evaluate    int("${modesenabled_vals}",16)
    Should be equal    ${expected_value}    ${modesenabled_vals}

Ieee2030.5-DirectClient-Settings-ModesEnabled-opModWattVar
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_settings_modesenabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${9}    #Set index 9
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${63001}    bitfield32_u    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${settingspoints}=    Create List    modesEnabled
    Set Test Variable    ${settingspoints}
    sleep    10s
    get url of dersettings    ${edev_lfdi}    ${edev_derID_1}
    get value of settings points
    ${modesenabled_vals}=    get from Dictionary    ${recvd_point_vals}     modesEnabled
    ${modesenabled_vals}=    Evaluate    int("${modesenabled_vals}",16)
    Should be equal    ${expected_value}    ${modesenabled_vals}

Ieee2030.5-DirectClient-Settings-ModesEnabled-opModVoltWatt
    [Tags]    protocol_ieee20305sx
   [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_settings_modesenabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${10}    #Set index 10
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${63001}    bitfield32_u    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${settingspoints}=    Create List    modesEnabled
    Set Test Variable    ${settingspoints}
    sleep    10s
    get url of dersettings    ${edev_lfdi}    ${edev_derID_1}
    get value of settings points
    ${modesenabled_vals}=    get from Dictionary    ${recvd_point_vals}     modesEnabled
    ${modesenabled_vals}=    Evaluate    int("${modesenabled_vals}",16)
    Should be equal    ${expected_value}    ${modesenabled_vals}

Ieee2030.5-DirectClient-Settings-ModesEnabled-opModLFRTMayTrip-opModLFRTMustTrip
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_settings_modesenabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${12}    #Set index 12
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${63001}    bitfield32_u    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${settingspoints}=    Create List    modesEnabled
    Set Test Variable    ${settingspoints}
    sleep    10s
    get url of dersettings    ${edev_lfdi}    ${edev_derID_1}
    get value of settings points
    ${modesenabled_vals}=    get from Dictionary    ${recvd_point_vals}     modesEnabled
    ${modesenabled_vals}=    Evaluate    int("${modesenabled_vals}",16)
    Should be equal    ${expected_value}    ${modesenabled_vals}

Ieee2030.5-DirectClient-Settings-ModesEnabled-opModHFRTMayTrip-opModHFRTMustTrip
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_settings_modesenabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    @{SetBits}=    Create List    ${13}    #Set index 13
    ${sunspec_value}=    set bit indexes and convert to hex    ${SetBits}
    ${expected_value}=    applySpecialMappingModesSupportedandModesEnabled    ${SetBits}
    change value in simulator    ${63001}    bitfield32_u    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${settingspoints}=    Create List    modesEnabled
    Set Test Variable    ${settingspoints}
    sleep    10s
    get url of dersettings    ${edev_lfdi}    ${edev_derID_1}
    get value of settings points
    ${modesenabled_vals}=    get from Dictionary    ${recvd_point_vals}     modesEnabled
    ${modesenabled_vals}=    Evaluate    int("${modesenabled_vals}",16)
    Should be equal    ${expected_value}    ${modesenabled_vals}

Ieee2030.5-DeviceCapability-StaticConfiguration
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_StaticConf}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    # change value in simulator    ${63001}    bitfield32_u    fixed    ${0}    ${sunspec_value}
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    rtgMaxW
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${rtgMaxW_val}=    get from Dictionary    ${recvd_point_vals}     rtgMaxW
    Should Be Equal As Integers    ${rtgMaxW_val}    ${5000}

Ieee2030.5-DeviceCapability-StaticConfiguration-rtgMaxW-NoMapping
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${1}    DA    fixed    ${0}    0B B8             #Set rtgMaxW as 3000.
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_StaticConf_RtgMaxW_NoMapping}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    rtgMaxA    rtgMaxW
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${rtgMaxA_val}=    get from Dictionary    ${recvd_point_vals}     rtgMaxA
    Should Be Equal As Integers    ${rtgMaxA_val}    ${3000}
    ${rtgMaxW_val}=    get from Dictionary    ${recvd_point_vals}     rtgMaxW
    Should Be Equal As Integers    ${rtgMaxW_val}    ${5000}

Ieee2030.5-DeviceCapability-StaticConfiguration-rtgMaxW-Mapping
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${1}    DA    fixed    ${0}    11 94             #Set rtgMaxW as 4500.
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_capability_StaticConf_RtgMaxW_Mapping}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    Set Test Variable    ${edev_lfdi}      090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Set Test Variable    ${edev_derID_1}     1
    ${capabilitypoints}=    Create List    rtgMaxW
    Set Test Variable    ${capabilitypoints}
    sleep    10s
    get url of dercapabilities    ${edev_lfdi}    ${edev_derID_1}
    get value of capability points
    ${rtgMaxW_val}=    get from Dictionary    ${recvd_point_vals}     rtgMaxW
    Should Be Equal As Integers    ${rtgMaxW_val}    ${4500}


#####
#####
#do not add any testcase between mup and mmr testcases#
#####
#####
Ieee2030.5-MMR-postFailure-MUP-available 
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    get 404 status code for next post mmr
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_postMMR_ErrorHandling}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    sleep    25s
    ${mup_href}=    get mup href    2FD652025F9A0B96D4BE1E06CFDADECF
    ${count_MirrorUsagePointList}=    Get pollcount of resource    ${mup_href}
    ${count_MirrorUsagePointList}=          Convert To Integer    ${count_MirrorUsagePointList}
    Should Be True    ${count_MirrorUsagePointList} == 8    msg=Poll count should be equal to 8

Ieee2030.5-MMR-postFailure-MUP-unavailable
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_postMMR_30s_ErrorHandling}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    sleep    20s
    stop 2030.5 server
    sleep     35s
    start 2030.5 server    blank=${1}
    Configure 2030.5 server    ${db_config_direct_client_mup}
    ${mup_href}=    Wait Until Keyword Succeeds    30x    1s    Wait until mup gets posted by 2030.5client    2FD652025F9A0B96D4BE1E06CFDADECF
    ${count_MirrorUsagePointList}=    Get pollcount of resource    ${mup_href}
    ${count_MirrorUsagePointList}=          Convert To Integer    ${count_MirrorUsagePointList}
    Should Be True    ${count_MirrorUsagePointList} == 4    msg=Poll count should be equal to 4-count after serverrestart

Ieee2030.5-MupPostFailure
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    get 404 status code for next post mup
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_postMMR_ErrorHandling}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    sleep    25s
    ${mup_href}=    get mup href    2FD652025F9A0B96D4BE1E06CFDADECF
    Log    ${mup_href}
    ${count_MirrorUsagePointList}=    Get pollcount of resource    ${mup_href}
    ${count_MirrorUsagePointList}=          Convert To Integer    ${count_MirrorUsagePointList}
    Log    ${count_MirrorUsagePointList}
    Should Be True    ${count_MirrorUsagePointList} >= 4    msg=Poll count should be greater than 4

Ieee2030.5-MupGetFailure
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    get 404 status code for next get mup
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_postMMR_ErrorHandling}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    sleep    20s
    ${mup_href}=    get mup href    2FD652025F9A0B96D4BE1E06CFDADECF
    ${count_MirrorUsagePointList}=    Get pollcount of resource    ${mup_href}
    ${count_MirrorUsagePointList}=          Convert To Integer    ${count_MirrorUsagePointList}
    Should Be True    ${count_MirrorUsagePointList} >= 4    msg=Poll count should be greater than 4
Ieee2030.5-MupPostFailure400
    [Documentation]      To verify if decap is retryed after 10s when post mup fails with response 400 
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${63001}    int32_1    fixed    ${0}    00 1e 00 00  # value:1966080
    ...    AND    get 400 status code for next post mup
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_postMMR_ErrorHandling40x}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator


    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    8x    4s     check poll count    /mup/0    ${1}    # poll count for  post /mup/0
    check poll count    /mup    ${4}    # poll count for get and post /mup 

    ${count_dcap}=    Get pollcount of resource    /dcap
    ${count_dcap}=          Convert To Integer    ${count_dcap}
    Log    ${count_dcap}
    Should Be True    ${count_dcap} == 2  

    
    Set Test Variable    ${no_of_mmr}      ${1}
    ${edev_recv_val}=    Get Monitoring point values     /mup/0
    Log    ${edev_recv_val}    formatter=repr
    Length should be    ${edev_recv_val}    ${no_of_mmr}
    check if any value in received is none    &{edev_recv_val}
    ${mmr_recvd}=    Evaluate     {k.lower():v for k,v in ${edev_recv_val}.items()}
    log    ${mmr_recvd}    formatter=repr
    Should Be Equal As Numbers    ${mmr_recvd}[00000000000100121b8a2198000010c7]    ${1966080}
Ieee2030.5-MMRPostFailure400
    [Documentation]      To verify if MUP is retryed after 10s when post MMR fails with response 404
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${63001}    int32_1    fixed    ${0}    00 1e 00 00    # value:1966080
    ...    AND    get 400 status code for next post mmr
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_postMMR_ErrorHandling40x}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    delete communication logs
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    8x    4s     check poll count    /mup/0    ${2}
    check poll count    /mup    ${4}
    ${count_dcap}=    Get pollcount of resource    /dcap
    ${count_dcap}=          Convert To Integer    ${count_dcap}
    Log    ${count_dcap}
    Should Be True    ${count_dcap} == 1  

    Set Test Variable    ${no_of_mmr}      ${1}
    ${edev_recv_val}=    Get Monitoring point values     /mup/0
    Log    ${edev_recv_val}    formatter=repr
    Length should be    ${edev_recv_val}    ${no_of_mmr}
    check if any value in received is none    &{edev_recv_val}
    ${mmr_recvd}=    Evaluate     {k.lower():v for k,v in ${edev_recv_val}.items()}
    log    ${mmr_recvd}    formatter=repr
    Should Be Equal As Numbers    ${mmr_recvd}[00000000000100121b8a2198000010c7]    ${1966080}
    
Ieee2030.5-MupPostFailure403
    [Documentation]      To verify if decap is retryed after 10s when post mup fails with response 403
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${63001}    int32_1    fixed    ${0}    00 1e 00 00    # value:1966080
    ...    AND    get 403 status code for next post mup
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_postMMR_ErrorHandling40x}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    8x    4s     check poll count    /mup/0    ${1}
    check poll count    /mup    ${4}

    ${count_dcap}=    Get pollcount of resource    /dcap
    ${count_dcap}=          Convert To Integer    ${count_dcap}
    Log    ${count_dcap}
    Should Be True    ${count_dcap} == 2  

    
    Set Test Variable    ${no_of_mmr}      ${1}
    ${edev_recv_val}=    Get Monitoring point values     /mup/0
    Log    ${edev_recv_val}    formatter=repr
    Length should be    ${edev_recv_val}    ${no_of_mmr}
    check if any value in received is none    &{edev_recv_val}
    ${mmr_recvd}=    Evaluate     {k.lower():v for k,v in ${edev_recv_val}.items()}
    log    ${mmr_recvd}    formatter=repr
    Should Be Equal As Numbers    ${mmr_recvd}[00000000000100121b8a2198000010c7]    ${1966080}

Ieee2030.5-MMRPostFailure403
    [Documentation]      To verify if MUP is retryed after 10s when post MMR fails with response 403
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${63001}    int32_1    fixed    ${0}    00 1e 00 00    # value:1966080
    ...    AND    get 403 status code for next post mmr
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_postMMR_ErrorHandling40x}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    8x    4s     check poll count    /mup/0    ${2}
    check poll count    /mup    ${4}
    ${count_dcap}=    Get pollcount of resource    /dcap
    ${count_dcap}=          Convert To Integer    ${count_dcap}
    Log    ${count_dcap}
    Should Be True    ${count_dcap} == 1  

    Set Test Variable    ${no_of_mmr}      ${1}
    ${edev_recv_val}=    Get Monitoring point values     /mup/0
    Log    ${edev_recv_val}    formatter=repr
    Length should be    ${edev_recv_val}    ${no_of_mmr}
    check if any value in received is none    &{edev_recv_val}
    ${mmr_recvd}=    Evaluate     {k.lower():v for k,v in ${edev_recv_val}.items()}
    log    ${mmr_recvd}    formatter=repr
    Should Be Equal As Numbers    ${mmr_recvd}[00000000000100121b8a2198000010c7]    ${1966080}
    Should Be True    ${count_dcap} ==1
#####
#####
#till this point do not any any testcase in between#
#####
#####
Ieee2030.5-DirectClient-PollDerpFromDcap-Enabled
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_scale_factor}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file   ${config_poll_derp_from_dcap_enabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    sleep    10s
    ${count_derprogramlist}=    Get pollcount of resource    /DERProgramList/derpl
    ${count_derprogramlist}=          Convert To Integer    ${count_derprogramlist}
    Log    ${count_derprogramlist}
    Should Be True    ${count_derprogramlist} >= 2    msg=Poll count should be greater or equal to 2 [${count_derprogramlist}]

Ieee2030.5-DirectClient-PollDerpFromDcap-Disabled
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_scale_factor}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file   ${config_poll_derp_from_dcap_disabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    sleep    10s
    ${count_derprogramlist}=    Get pollcount of resource    /DERProgramList/derpl
    ${count_derprogramlist}=          Convert To Integer    ${count_derprogramlist}
    Log    ${count_derprogramlist}
    Should Be True    ${count_derprogramlist} >= 1    msg=Poll count should be greater or equal to 1 [${count_derprogramlist}]

Ieee2030.5-DirectClient-PollDerpFromDcap-NoTagInConfig
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_scale_factor}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_poll_derp_from_dcap_NoTag}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    sleep    10s
    ${count_derprogramlist}=    Get pollcount of resource    /DERProgramList/derpl
    ${count_derprogramlist}=          Convert To Integer    ${count_derprogramlist}
    Log    ${count_derprogramlist}
    Should Be True    ${count_derprogramlist} >= 2    msg=Poll count should be greater or equal to 2 [${count_derprogramlist}]

Ieee2030.5-DirectClient-HrefLength-Generic
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_hreflengthBelow255}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_poll_derp_from_dcap_enabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    sleep    10s
    ${count_derprogramlist}=    Get pollcount of resource    /DERProgramList/derpl11111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111
    ${count_derprogramlist}=          Convert To Integer    ${count_derprogramlist}
    Log    ${count_derprogramlist}
    Should Be True    ${count_derprogramlist} == 1    msg=Poll count should be equal to 1 [${count_derprogramlist}]

Ieee2030.5-DirectClient-HrefLength-LengthBelowOrEqual255
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_hreflengthEqual255}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_poll_derp_from_dcap_enabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    sleep    10s
    ${count_derprogramlist}=    Get pollcount of resource    /DERProgramList/derpl111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111
    ${count_derprogramlist}=          Convert To Integer    ${count_derprogramlist}
    Log    ${count_derprogramlist}
    Should Be True    ${count_derprogramlist} == 1    msg=Poll count should be equal to 1 [${count_derprogramlist}]

Ieee2030.5-DirectClient-HrefLength-LengthAbove255
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_hreflengthAbove255}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_poll_derp_from_dcap_enabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    sleep    10s
    ${count_derprogramlist}=    Get pollcount of resource    /DERProgramList/derpl1111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111
    ${count_derprogramlist}=          Convert To Integer    ${count_derprogramlist}
    Log    ${count_derprogramlist}
    Should Be True    ${count_derprogramlist} == 0    msg=Poll count should be equal to 0 [${count_derprogramlist}]

Ieee2030.5-DirectClient-HrefLength-HandlingForPutRequest
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_hreflengthPutRequest}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_HrefLengthTest}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    sleep    10s
    ${count_derCapability}=    Get pollcount of resource    /EndDeviceList/edev1/1/der/1111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111/dercap
    ${count_derCapability}=          Convert To Integer    ${count_derCapability}
    Log    ${count_derCapability}
    Should Be True    ${count_derCapability} == 0    msg=Poll count should be equal to 0 [${count_derCapability}]

Ieee2030.5-DirectClient-CommunicationAfterDeviceReboot
    [Tags]    protocol_ieee20305_slave_deviceSpecific    not_ready
    [setup]    Run Keywords    dccp post to restart device and check return code
    ...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_scale_factor}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_poll_derp_from_dcap_NoTag}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    sleep    10s
    ${count_EndDeviceList}=    Get pollcount of resource    /EndDeviceList/edev1
    ${count_EndDeviceList}=          Convert To Integer    ${count_EndDeviceList}
    Log    ${count_EndDeviceList}
    Should Be True    ${count_EndDeviceList} >= 1    msg=Poll count should be greater or equal to 1 [${count_EndDeviceList}]

Ieee2030.5-DirectClient-DcapPollingAfterDeviceReboot
    [Tags]    protocol_ieee20305_slave_deviceSpecific    not_ready
    [setup]    Run Keywords    dccp post to restart device and check return code
    ...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_scale_factor}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_poll_derp_from_dcap_NoTag}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    sleep    10s
    ${count_dcap}=    Get pollcount of resource    /dcap
    ${count_dcap}=          Convert To Integer    ${count_dcap}
    Log    ${count_dcap}
    Should Be True    ${count_dcap} >= 1    msg=Poll count should be greater or equal to 1 [${count_dcap}]

Ieee2030.5-DirectClient-ProgramListPollingAfterDeviceReboot
    [Tags]    protocol_ieee20305_slave_deviceSpecific    not_ready
    [setup]    Run Keywords    dccp post to restart device and check return code
    ...    AND    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_scale_factor}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_poll_derp_from_dcap_NoTag}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    sleep    10s
    ${count_derprogramlist}=    Get pollcount of resource    /DERProgramList/derpl
    ${count_derprogramlist}=          Convert To Integer    ${count_derprogramlist}
    Log    ${count_derprogramlist}
    Should Be True    ${count_derprogramlist} >= 1    msg=Poll count should be greater or equal to 1 [${count_derprogramlist}]

Ieee2030.5-DirectClient-HttpCloseAfterResponseTimeout
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_httpresp}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_httpresp}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server
    Wait Until Keyword Succeeds    80x    1s    dcap count should be    2
    addResourceException    timeoutresources=/EndDeviceList/edev1?l=1
    ${old_closecount}=    get http close count
    ${old_closecount}=    Evaluate    ${old_closecount}+${1}
    sleep    70s
    ${new_closecount}=    get http close count
    Log    ${new_closecount}
    Should Be Equal    ${new_closecount}    ${old_closecount}

Ieee2030.5-DirectClient-PartialResponseForRequest
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_partialresp}
    ...    AND    delete communication logs
    ...    AND    Set 2030.5 ip    ${2030_5_config_partialresp}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    Wait Until Keyword Succeeds    12x    1s    dcap count should be    2
    sleep    2s
    ${count_edvlist}=    Get pollcount of resource    /EndDeviceList/edev1/1/reg
    ${count_edvlist}=          Convert To Integer    ${count_edvlist}
    Log    ${count_edvlist}
    Should Be Equal As integers    ${count_edvlist}  ${2}

    addResourceException    /EndDeviceList/edev1?l=1
    Wait Until Keyword Succeeds    12x    1s    dcap count should be    3
    sleep    2s
    ${count_edvlist}=    Get pollcount of resource    /EndDeviceList/edev1/1/reg
    ${count_edvlist}=          Convert To Integer    ${count_edvlist}
    Log    ${count_edvlist}
    Should Be Equal As integers    ${count_edvlist}  ${2}

    removeResourceException    /EndDeviceList/edev1?l=1
    Wait Until Keyword Succeeds    12x    1s    dcap count should be    4
    sleep    2s
    ${count_edvlist}=    Get pollcount of resource    /EndDeviceList/edev1/1/reg
    ${count_edvlist}=          Convert To Integer    ${count_edvlist}
    Log    ${count_edvlist}
    Should Be Equal As integers    ${count_edvlist}    ${3}

Ieee2030.5-PayloadSize-Greaterthan32kb
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_payloadsize}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_db_blank}
    ...    AND    change value in simulator    ${102}    W    fixed    ${0}    00 8a
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_payload_size}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator
    ...    AND    stop 2030.5 server

    Sleep    10s
    ${edev_muphref}=       get the url to the Mirror usage point of the end device 700       439C2A5D500400009193A077000010C7
    ${edev_vals}=    create Dictionary
    set to Dictionary    ${edev_vals}    439c2a5d50040043919b8394000010c7    ${138}
    Set Suite Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${82}
    get all Monitoring Point values of the end device 700
    Log    ${mmr_recvd}
    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${edev_vals}

Ieee2030.5Client-DescriptionField-SizeSupport32Bytes
    [Documentation]      protocol_ieee20305_slave_ASAN_crashes_are_tested
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server     ${db_config_opmodfixedw_generic}
    ...    AND    Initial setup sunspec modbus     ${sunspecConfig_db_blank}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_2030_5_controls_descrption}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    verify command is being written to point        ${123}    WMaxLimPct     fixed       ${0}     ${1000}


Ieee2030.5Client-DescriptionField-SizeSupportAbove32Bytes
    [Documentation]      protocol_ieee20305_slave_ASAN_crashes_are_tested
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server     ${db_cntrl_opmodfixedw_descriptionfieldAbove32bytes}
    ...    AND    Initial setup sunspec modbus     ${sunspecConfig_db_blank}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_2030_5_controls_descrption}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Get old process id      sgl.hex
    Sleep     10s
    Check whether process pid has not changed      sgl.hex      ${old_pid}


Ieee2030.5-SpecialMap-operationalModeStatus-stage0
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1c
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2c
    ...    AND    change value in simulator    ${101}    PPVphCA    fixed    ${0}    00 2e
    ...    AND    change value in simulator    ${101}    PhVphA    fixed    ${0}    00 3a
    ...    AND    change value in simulator    ${101}    PhVphB    fixed    ${0}    00 3c
    ...    AND    change value in simulator    ${101}    PhVphC    fixed    ${0}    00 3e
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${derhrefobjects_conf1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

Ieee2030.5-SpecialMap-operationalModeStatus-stage1
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${101}    AphA    fixed    ${0}    00 1a
    ...    AND    change value in simulator    ${101}    AphB    fixed    ${0}    00 1c
    ...    AND    change value in simulator    ${101}    AphC    fixed    ${0}    00 1e
    ...    AND    change value in simulator    ${101}    PPVphAB    fixed    ${0}    00 2a
    ...    AND    change value in simulator    ${101}    PPVphBC    fixed    ${0}    00 2c
    ...    AND    change value in simulator    ${101}    PPVphCA    fixed    ${0}    00 2e
    ...    AND    change value in simulator    ${101}    PhVphA    fixed    ${0}    00 3a
    ...    AND    change value in simulator    ${101}    PhVphB    fixed    ${0}    00 3c
    ...    AND    change value in simulator    ${101}    PhVphC    fixed    ${0}    00 3e
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${derhrefobjects_conf1}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator


MqttToIEEE2030.5SpecialMapping-701modelInvStValue0-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${2030_5_Mqtt_automap_Invst}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server

    MQTTLibrary.Publish     topic=KIOE/Subscriber1    message={"InvSt":0,"ID":701}    retain=false
    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${1}


MqttToIEEE2030.5SpecialMapping-701modelInvStValue1-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${2030_5_Mqtt_automap_Invst}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server

    MQTTLibrary.Publish     topic=KIOE/Subscriber1    message={"InvSt":1,"ID":701}    retain=false
    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${2}


MqttToIEEE2030.5SpecialMapping-701modelInvStValue2-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${2030_5_Mqtt_automap_Invst}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server

    MQTTLibrary.Publish     topic=KIOE/Subscriber1    message={"InvSt":2,"ID":701}    retain=false
    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${3}
    # Fail


MqttToIEEE2030.5SpecialMapping-701modelInvStValue3-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${2030_5_Mqtt_automap_Invst}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server

    MQTTLibrary.Publish     topic=KIOE/Subscriber1    message={"InvSt":3,"ID":701}    retain=false
    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${4}
    # Fail


MqttToIEEE2030.5SpecialMapping-701modelInvStValue4-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${2030_5_Mqtt_automap_Invst}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server

    MQTTLibrary.Publish     topic=KIOE/Subscriber1    message={"InvSt":4,"ID":701}    retain=false
    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${5}


MqttToIEEE2030.5SpecialMapping-701modelInvStValue5-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${2030_5_Mqtt_automap_Invst}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server

    MQTTLibrary.Publish     topic=KIOE/Subscriber1    message={"InvSt":5,"ID":701}    retain=false
    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${6}


MqttToIEEE2030.5SpecialMapping-701modelInvStValue6-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${2030_5_Mqtt_automap_Invst}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server

    MQTTLibrary.Publish     topic=KIOE/Subscriber1    message={"InvSt":6,"ID":701}    retain=false
    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${7}
    # Fail


MqttToIEEE2030.5SpecialMapping-701modelInvStValue7-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${2030_5_Mqtt_automap_Invst}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server

    MQTTLibrary.Publish     topic=KIOE/Subscriber1    message={"InvSt":7,"ID":701}    retain=false
    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    15x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${8}
    # Fail


SunspecToIEEE2030.5SpecialMapping-701modelInvStValue0-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${701}    InvSt    fixed    ${0}    00 00
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_sunspec_automap_InvSt}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${1}


SunspecToIEEE2030.5SpecialMapping-701modelInvStValue1-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${701}    InvSt    fixed    ${0}    00 01
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_sunspec_automap_InvSt}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${2}


SunspecToIEEE2030.5SpecialMapping-701modelInvStValue2-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${701}    InvSt    fixed    ${0}    00 02
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_sunspec_automap_InvSt}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${3}


SunspecToIEEE2030.5SpecialMapping-701modelInvStValue3-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${701}    InvSt    fixed    ${0}    00 03
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_sunspec_automap_InvSt}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${4}


SunspecToIEEE2030.5SpecialMapping-701modelInvStValue4-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${701}    InvSt    fixed    ${0}    00 04
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_sunspec_automap_InvSt}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${5}


SunspecToIEEE2030.5SpecialMapping-701modelInvStValue5-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${701}    InvSt    fixed    ${0}    00 05
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_sunspec_automap_InvSt}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${6}


SunspecToIEEE2030.5SpecialMapping-701modelInvStValue6-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${701}    InvSt    fixed    ${0}    00 06
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_sunspec_automap_InvSt}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${7}


SunspecToIEEE2030.5SpecialMapping-701modelInvStValue7-inverterStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${701}    InvSt    fixed    ${0}    00 07
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_sunspec_automap_InvSt}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_InverterStatus}= 	Get Value From Json 	${point_vals}    inverterStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_InverterStatus}
    Should Be Equal As Numbers    ${Server_InverterStatus}[0]    ${8}

MqttToIEEE2030.5SpecialMapping-701modelStValue0-operationalModeStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${2030_5_mqtt_automap_St}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server

    MQTTLibrary.Publish     topic=KIOE/Subscriber1    message={"St":0,"ID":701}    retain=false
    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_operationalModeStatus}= 	Get Value From Json 	${point_vals}    operationalModeStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_operationalModeStatus}
    Should Be Equal As Numbers    ${Server_operationalModeStatus}[0]    ${1}

MqttToIEEE2030.5SpecialMapping-701modelStValue1-operationalModeStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${2030_5_mqtt_automap_St}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server

    MQTTLibrary.Publish     topic=KIOE/Subscriber1    message={"St":1,"ID":701}    retain=false
    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_operationalModeStatus}= 	Get Value From Json 	${point_vals}    operationalModeStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_operationalModeStatus}
    Should Be Equal As Numbers    ${Server_operationalModeStatus}[0]    ${2}


SunspecToIEEE2030.5SpecialMapping-701modelStValue0-operationalModeStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${701}    St    fixed    ${0}    00 00
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_sunspec_automap_St}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_operationalModeStatus}= 	Get Value From Json 	${point_vals}    operationalModeStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_operationalModeStatus}
    Should Be Equal As Numbers    ${Server_operationalModeStatus}[0]    ${1}

SunspecToIEEE2030.5SpecialMapping-701modelStValue1-operationalModeStatus
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_der_discovery}
    ...    AND    Initial setup sunspec modbus       ${sunspec_blank}
    ...    AND    change value in simulator    ${701}    St    fixed    ${0}    00 01
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${2030_5_sunspec_automap_St}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Sleep    20s
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Should Not Be Empty     ${point_vals}
    ${Server_operationalModeStatus}= 	Get Value From Json 	${point_vals}    operationalModeStatus    #fail_on_empty=${True}
    Should Not Be Empty    ${Server_operationalModeStatus}
    Should Be Equal As Numbers    ${Server_operationalModeStatus}[0]    ${2}

IEEE2030.5-EnddeviceList-EnableAttributeTrue
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${serv_edv_enable}
    ...    AND    Set 2030.5 ip    ${2030_5_edv_enable}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    sleep    4s
    ${count_Registration}=    Get pollcount of resource    /EndDeviceList/edev1/1/reg
    ${count_Registration}=          Convert To Integer    ${count_Registration}
    Should Be True    ${count_Registration} >= 1    msg=Poll count should be greater than 1

IEEE2030.5-EnddeviceList-EnableAttributeFalse
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${serv_edv_disable}
    ...    AND    Set 2030.5 ip    ${2030_5_edv_enable}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    sleep    4s
    ${count_Registration}=    Get pollcount of resource    /EndDeviceList/edev1/1/reg
    ${count_Registration}=          Convert To Integer    ${count_Registration}
    Should Be Equal As Integers    ${count_Registration}    ${0}

IEEE2030.5Client-ResourceConfguration-ActiveDERContolCheck
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx       
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls_active}
    ...    AND    set Schedule control after    ${legacy_config_ScheduledControls_active}    ${20}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${2030_5_activecontrol_pollrate}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    stop 2030.5 server
    ...    AND    MQTTLibrary.Unsubscribe    topic=c/c
    ...    AND    MQTTLibrary.Disconnect

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=c/c  qos=${0}  timeout=${0}    limit=${4}
    Apply configuration
    delete communication logs

    #len=defc+defc+sched+defc
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length Should Be    ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${recvdMsg1}=    Set variable    ${recvdMsg}[2]
    ${Msg}=    Convert string to json    ${recvdMsg1}  
    ${value}=    Get value from json    ${Msg}    $.v
    Should Be Equal As Integers    ${value}[0]    ${1111}
    ${recvdMsg2}=    Set variable    ${recvdMsg}[1]
    ${Msg}=    Convert string to json    ${recvdMsg2}  
    ${value}=    Get value from json    ${Msg}    $.v
     Should Be Equal As Integers    ${value}[0]    ${2323}

    ${count}=    Get pollcount of resource    /DERControlList/Control1/1
    ${count}=          Convert To Integer    ${count}
    # Should Be Equal As Integers    ${count}    ${3}
    Should Be True    ${count} >= ${2}

IEEE2030.5Client-ResourceConfguration-ActiveDERContolCheck_multi
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls_active2}
    ...    AND    set Schedule control after    ${legacy_config_ScheduledControls_active}    ${20}
    ...    AND    set Schedule control after    ${legacy_config_ScheduledControls_active_multi}    ${20}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${2030_5_activecontrol_pollrate_multi}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    stop 2030.5 server
    ...    AND    MQTTLibrary.Unsubscribe    topic=c/c
    ...    AND    MQTTLibrary.Unsubscribe    topic=v/v
    ...    AND    MQTTLibrary.Disconnect
    
    ${recvdMsg_ct1}=    MQTTLibrary.Subscribe    topic=c/c  qos=${0}  timeout=${0}    limit=${4}
    ${recvdMsg_ct2}=    MQTTLibrary.Subscribe    topic=v/v  qos=${0}  timeout=${0}    limit=${4}
    Apply configuration

    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length Should Be    ${recvdMsg_ct1}    ${3}
    Log    ${recvdMsg_ct1}
    Log    ${recvdMsg_ct2}
    ${recvdMsg1}=    Set variable    ${recvdMsg_ct1}[2]
    ${Msg}=    Convert string to json    ${recvdMsg1}  
    ${value}=    Get value from json    ${Msg}    $.v
    Should Be Equal As Integers    ${value}[0]    ${1111}
    ${recvdMsg2}=    Set variable    ${recvdMsg_ct1}[1]
    ${Msg}=    Convert string to json    ${recvdMsg2}  
    ${value}=    Get value from json    ${Msg}    $.v
     Should Be Equal As Integers    ${value}[0]    ${2323}

     ${recvdMsg1}=    Set variable    ${recvdMsg_ct2}[2]
    ${Msg}=    Convert string to json    ${recvdMsg1}  
    ${value}=    Get value from json    ${Msg}    $.v
    Should Be Equal As Integers    ${value}[0]    ${2222}
    ${recvdMsg2}=    Set variable    ${recvdMsg_ct2}[1]
    ${Msg}=    Convert string to json    ${recvdMsg2}  
    ${value}=    Get value from json    ${Msg}    $.v
     Should Be Equal As Integers    ${value}[0]    ${3232}


    ${count}=    Get pollcount of resource    /DERControlList/Control1/1
    ${count}=          Convert To Integer    ${count}
    # Should Be Equal As Integers    ${count}    ${3}
    Should Be True    ${count} >= ${2}

    ${count}=    Get pollcount of resource    /DERControlList/Control1/2
    ${count}=          Convert To Integer    ${count}
    # Should Be Equal As Integers    ${count}    ${2}
    Should Be True    ${count} >= ${1}

IEEE2030.5Client-ResourceConfguration-ActiveDERContolCheck-PollRateSetAsZero
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_ScheduledControls_active}
    ...    AND    set Schedule control after    ${legacy_config_ScheduledControls_active}    ${20}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${2030_5_activecontrol_pollrate_zero}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz

    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    stop 2030.5 server
    ...    AND    MQTTLibrary.Unsubscribe    topic=c/c
    ...    AND    MQTTLibrary.Disconnect

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=c/c  qos=${0}  timeout=${0}    limit=${4}
    Apply configuration
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    60x    1s    Length Should Be    ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    ${recvdMsg1}=    Set variable    ${recvdMsg}[2]
    ${Msg}=    Convert string to json    ${recvdMsg1}  
    ${value}=    Get value from json    ${Msg}    $.v
    Should Be Equal As Integers    ${value}[0]    ${1111}
    ${recvdMsg2}=    Set variable    ${recvdMsg}[1]
    ${Msg}=    Convert string to json    ${recvdMsg2}  
    ${value}=    Get value from json    ${Msg}    $.v
     Should Be Equal As Integers    ${value}[0]    ${2323}

    ${count}=    Get pollcount of resource    /DERControlList/Control1/1
    ${count}=          Convert To Integer    ${count}
    ${validList} =	Create List	   ${0}	   ${1}
    # Should Be Equal As Integers    ${count}    ${1}
    List should contain value    ${validList}    ${count}


IEEE2030.5Client-EndDeviceRemovedFromServer
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_dcap401}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set 2030.5 ip in configuration file    ${2030_5_dcap401}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz
    [Teardown]    Run Keywords    fetch log and check Leak any
    ...    AND    stop 2030.5 server

    Apply configuration
    
    ${count}=    Get pollcount of resource    /dcap
    ${count1}=          Convert To Integer    ${count}
    ${count}=    Get pollcount of resource    /EndDeviceList/edev1
    ${countedv1}=          Convert To Integer    ${count}
    Update resource in 2030.5 server to NULL    /dcap   EndDeviceListLink
    sleep    10s
    ${count}=    Get pollcount of resource    /dcap
    ${count2}=          Convert To Integer    ${count}
    Should Be True    ${count2} > ${count1}
    ${count}=    Get pollcount of resource    /EndDeviceList/edev1
    ${countedv2}=          Convert To Integer    ${count}
    Should Be Equal As Numbers    ${countedv2}    ${countedv1}

IEEE2030.5Client-ResourceConfiguration-PollRateSetAsZero
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]      protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Download Configuration and apply   ${config_blank}
    ...    AND    delete communication logs
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_srv_nopoll}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Set 2030.5 ip in configuration file    ${2030_5_zero_pollrate}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz

    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    Apply configuration
    sleep    20s
    check poll count    /dcap    ${1}
    check poll count    /EndDeviceList/edev1    ${1}
    check poll count    /FunctionSetAssignmentsList/fsa1    ${1}
    check poll count    /DERProgramList/program1    ${1}
    check poll count    /mup    ${1}
    check poll count    /EndDeviceList/edev1/1/der    ${1}
    check poll count    /DERControlList/Control1    ${1}
    check poll count    /DefaultDERControl/1    ${1}

