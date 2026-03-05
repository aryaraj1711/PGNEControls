*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 ../../../Libs/Utils/sunspec_utils.py

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
...    AND    Apply configuration
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections
*** Variables ***
${db_config_direct_client_mup}    ${serverdbDir}/2030_5_direct_client_mup.xml
${config_mup_alarm}    ${2030.5FilesDir}/2030_5_alarm.xml
${config_mup_settings}    ${2030.5FilesDir}/2030_5_settings.xml

${sunspecConfig_status}    ${2030.5FilesDir}/dev_map_status.xml

${eventQueueSize}    ${100}

*** Keywords ***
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

get url of LogEvent
    [Arguments]    ${device_lfdi}
    ${LogEventLink_href}=    Wait Until Keyword Succeeds    5x    1s    get LogEventListLink    ${device_lfdi}
    Set test Variable    ${LogEventLink_href}

Check all alarm points posted
    [Arguments]    ${count}
    ${point_vals}=    get LogEvent    ${LogEventLink_href}
    Length Should Be    ${point_vals}    ${count}
    [Return]    ${point_vals}

get value of Alarm point
    [Arguments]    ${count}
    ${point_vals}=    Wait Until Keyword Succeeds    20x    2s    Check all alarm points posted    ${count}
    Log    ${point_vals}    formatter=repr
    Set suite Variable    ${Alarm_point_vals}    ${point_vals}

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

verify Alarm points
    [Arguments]    ${eventcode}
    ${eventcode}=    Convert to String    ${eventcode}
    List Should Contain Value    ${Alarm_point_vals}    ${eventcode}

Initial alarm post
    get value from sunspec simulator for direct client Alarm test
    get url of LogEvent    ${edev_lfdi}
    get value of Alarm point    ${11}
    verify initial alarm post

verify initial alarm post
    ${logEventCode}=    get logEventCode    ${logEventCode_OVER_CURRENT}
    verify Alarm points    ${logEventCode}

    ${logEventCode}=    get logEventCode    ${logEventCode_OVER_VOLTAGE}
    verify Alarm points    ${logEventCode}

    ${logEventCode}=    get logEventCode    ${logEventCode_UNDER_VOLTAGE}
    verify Alarm points    ${logEventCode}

    ${logEventCode}=    get logEventCode    ${logEventCode_OVER_FREQUENCY}
    verify Alarm points    ${logEventCode}

    ${logEventCode}=    get logEventCode    ${logEventCode_UNDER_FREQUENCY}
    verify Alarm points    ${logEventCode}

    ${logEventCode}=    get logEventCode    ${logEventCode_VOLTAGE_IMBALANCE}
    verify Alarm points    ${logEventCode}

    ${logEventCode}=    get logEventCode    ${logEventCode_CURRENT_IMBALANCE}
    verify Alarm points    ${logEventCode}

    ${logEventCode}=    get logEventCode    ${logEventCode_EMERGENCY_LOCAL}
    verify Alarm points    ${logEventCode}

    ${logEventCode}=    get logEventCode    ${logEventCode_EMERGENCY_REMOTE}
    verify Alarm points    ${logEventCode}

    ${logEventCode}=    get logEventCode    ${logEventCode_LOW_POWER_INPUT}
    verify Alarm points    ${logEventCode}

    ${logEventCode}=    get logEventCode    ${logEventCode_PHASE_ROTATION}
    verify Alarm points    ${logEventCode}

create event and check if posted
    change value in simulator    ${63001}    bitfield16    fixed    ${0}    07FF
    Set suite Variable    ${point_val}    ${2047}
    get value of Alarm point    ${22}
    verify initial alarm post

verify all alarm post
    FOR   ${logEventCode}   IN RANGE    ${0}    ${22}
        ${logEventCode}=    Convert to string    ${logEventCode}
        verify Alarm points    ${logEventCode}
    END


#settings Keywords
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

get url of dersettings
    [Arguments]    ${device_lfdi}    ${device_derid}
    ${DERSettingsLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERSettingsLink    ${device_lfdi}    ${device_derid}
    Set test Variable    ${DERSettingsLink_href}

get value of settings points
    ${point_vals}=    Wait Until Keyword Succeeds    5x    1s    get DERSettings    ${DERSettingsLink_href}    ${settingspoints}
    Log    ${point_vals}    formatter=repr

Verify value of settings points
    [Arguments]    ${point_val}
    Run keyword and continue on failure    Dictionary Should Contain Sub Dictionary    ${recvd_point_vals}    ${point_val}

Initial settings post
    get value from sunspec simulator for direct client settings test
    Set Derid of each point for direct client settings test
    get url of dersettings    ${edev_lfdi}    ${edev_derID}
    get value of settings points
    verify initial settings post

verify initial settings post
    ${val}=    get from Dictionary    ${edev_vals}    setESDelay
    ${point_val}=    Create Dictionary    setESDelay=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setESRampTms
    ${point_val}=    Create Dictionary    setESRampTms=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setESRandomDelay
    ${point_val}=    Create Dictionary    setESRandomDelay=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setESHighFreq
    ${point_val}=    Create Dictionary    setESHighFreq=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setESLowFreq
    ${point_val}=    Create Dictionary    setESLowFreq=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setGradW
    ${point_val}=    Create Dictionary    setGradW=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setMaxA
    ${point_val}=    Create Dictionary    setMaxA=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setMaxAh
    ${point_val}=    Create Dictionary    setMaxAh=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setMaxChargeRateVA
    ${point_val}=    Create Dictionary    setMaxChargeRateVA=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setMaxChargeRateW
    ${point_val}=    Create Dictionary    setMaxChargeRateW=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setMaxDischargeRateVA
    ${point_val}=    Create Dictionary    setMaxDischargeRateVA=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setMaxDischargeRateW
    ${point_val}=    Create Dictionary    setMaxDischargeRateW=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setMaxV
    ${point_val}=    Create Dictionary    setMaxV=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setMaxVA
    ${point_val}=    Create Dictionary    setMaxVA=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setMaxW
    ${point_val}=    Create Dictionary    setMaxW=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setMaxWh
    ${point_val}=    Create Dictionary    setMaxWh=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setMinPFOverExcited
    ${point_val}=    Create Dictionary    setMinPFOverExcited=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setMinPFUnderExcited
    ${point_val}=    Create Dictionary    setMinPFUnderExcited=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setMinV
    ${point_val}=    Create Dictionary    setMinV=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setSoftGradW
    ${point_val}=    Create Dictionary    setSoftGradW=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setVNom
    ${point_val}=    Create Dictionary    setVNom=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setVRef
    ${point_val}=    Create Dictionary    setVRef=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setVRefOfs
    ${point_val}=    Create Dictionary    setVRefOfs=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setESHighVolt
    ${point_val}=    Create Dictionary    setESHighVolt=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setESLowVolt
    ${point_val}=    Create Dictionary    setESLowVolt=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setMaxVar
    ${point_val}=    Create Dictionary    setMaxVar=${val}
    Verify value of settings points    ${point_val}

    ${val}=    get from Dictionary    ${edev_vals}    setMaxVarNeg
    ${point_val}=    Create Dictionary    setMaxVarNeg=${val}
    Verify value of settings points    ${point_val}

change settings value
    set test Variable    ${point1_val}    4
    set test Variable    ${point2_val}    0
    set test Variable    ${point3_val}    8909252
    set test Variable    ${point4_val}    5221
    set test Variable    ${point5_val}    0
    set test Variable    ${point6_val}    8532
    set test Variable    ${point7_val}    2
    set test Variable    ${point8_val}    3695
    set test Variable    ${point9_val}    17241
    set test Variable    ${point10_val}    11256
    set test Variable    ${point11_val}    7
    set test Variable    ${point12_val}    2
    set test Variable    ${point13_val}    26836
    set test Variable    ${point14_val}    13643
    set test Variable    ${point15_val}    11784
    set test Variable    ${point16_val}    0
    set test Variable    ${point17_val}    2384
    set test Variable    ${point18_val}    3469
    set test Variable    ${point19_val}    22992
    set test Variable    ${point20_val}    7783
    set test Variable    ${point21_val}    2225
    set test Variable    ${point22_val}    281
    set test Variable    ${point23_val}    1949
    set test Variable    ${point24_val}    7496
    set test Variable    ${point25_val}    20419
    set test Variable    ${point26_val}    3124
    set test Variable    ${point27_val}    20320

    change value in simulator    ${63001}        uint32_1       fixed          ${0}    1766 A7D9
    change value in simulator    ${63001}        uint32_2       fixed          ${0}    4F3A A275
    change value in simulator    ${63001}        uint32_3       fixed          ${0}    351A 709C
    change value in simulator    ${63001}        uint16_13      repeating      ${0}    1465
    change value in simulator    ${63001}        uint16_11      repeating      ${1}    4C30
    change value in simulator    ${63001}        uint16_13      repeating      ${1}    2154
    change value in simulator    ${63001}        uint16_11      repeating      ${2}    452F
    change value in simulator    ${63001}        uint16_u       repeating      ${1}    0E6F
    change value in simulator    ${63001}        uint16_12      repeating      ${1}    4359
    change value in simulator    ${63001}        uint16_u       repeating      ${0}    2BF8
    change value in simulator    ${63001}        uint16_12      repeating      ${0}    0007
    change value in simulator    ${63001}        uint16_3       fixed          ${0}    0002
    change value in simulator    ${63001}        uint16_13      repeating      ${3}    68D4
    change value in simulator    ${63001}        uint16_u       fixed          ${0}    354B
    change value in simulator    ${63001}        uint16_5       fixed          ${0}    2E08
    change value in simulator    ${63001}        uint16_11      repeating      ${3}    24C9
    change value in simulator    ${63001}        uint16_12      repeating      ${2}    5D1E
    change value in simulator    ${63001}        uint16_13      repeating      ${2}    0D8D
    change value in simulator    ${63001}        uint16_u       repeating      ${2}    59D0
    change value in simulator    ${63001}        uint16_4       fixed          ${0}    1E67
    change value in simulator    ${63001}        uint16_12      repeating      ${3}    56E6
    change value in simulator    ${63001}        uint16_u       repeating      ${3}    0119
    change value in simulator    ${63001}        uint16_1       fixed          ${0}    079D
    change value in simulator    ${63001}        int16_4        fixed          ${0}    1D48
    change value in simulator    ${63001}        int16_3        fixed          ${0}    4FC3
    change value in simulator    ${63001}        int16_2        fixed          ${0}    7A0A
    change value in simulator    ${63001}        int16_1        fixed          ${0}    4F60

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

check if settings point posted
    Wait Until keyword Succeeds    5x    2s    Run Keywords        get value of settings points
    ...   AND   verify initial settings post

convert to hexadecimal
    [Arguments]    ${num}
    ${h}=    convert to hex    ${num}
    ${l}=    get length    ${h}
    ${width}=    Evaluate    int(4*(math.ceil(${l}/4.0)))    modules=math
    ${width}=    convert to string    ${width}
    ${hex_str}=    Evaluate    '{:0${width}X}'.format(${num})
    [Return]    ${hex_str}
*** Test Cases ***
Ieee2030.5-DirectClient-Alarms-EventQueue
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_alarm}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_status}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    # sleep    20s
    Initial alarm post
    create event and check if posted
    backup 2030.5 dbfile

Ieee2030.5-DirectClient-Alarms-EventQueue-InitiallyClosed
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    backup 2030.5 dbfile
    ...    AND    stop 2030.5 server
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_alarm}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_status}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    change value in simulator    ${63001}    bitfield16    fixed    ${0}    07FF
    start 2030.5 server    dbfile=${2030_5_dbName}    transferDbfile=${FALSE}
    get value from sunspec simulator for direct client Alarm test
    get url of LogEvent    ${edev_lfdi}
    get value of Alarm point    ${22}
    verify all alarm post

Ieee2030.5-DirectClient-Alarms-EventQueue-WhileClosed
    [Tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_mup_alarm}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_status}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    Put config in Bundle and download configuration    ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator


    Initial alarm post
    backup 2030.5 dbfile
    stop 2030.5 server
    change value in simulator    ${63001}    bitfield16    fixed    ${0}    07FF
    start 2030.5 server    dbfile=${2030_5_dbName}    transferDbfile=${FALSE}
    get value from sunspec simulator for direct client Alarm test
    get url of LogEvent    ${edev_lfdi}
    get value of Alarm point    ${22}
    verify all alarm post

Ieee2030.5-DirectClient-Settings-EventQueue-WhileClosed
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

    Initial settings post
    backup 2030.5 dbfile
    stop 2030.5 server
    change settings value
    start 2030.5 server    dbfile=${2030_5_dbName}    transferDbfile=${FALSE}
    check if settings point posted
