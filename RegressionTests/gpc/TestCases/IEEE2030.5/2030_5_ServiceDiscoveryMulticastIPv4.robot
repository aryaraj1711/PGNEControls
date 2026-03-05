*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
Library                 RequestsLibrary
Library                 Collections
Library                 XML
Library                 ../../../Libs/Utils/sunspec_utils.py

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Setup 2030.5 xmdns server
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Remove 2030.5 xmdns server
...    AND    Close all connections

*** Variables ***
${config_mup}    ${2030.5FilesDir}/2030_5_mup_multicastipv4.xml
${config_mup_aggregator}    ${2030.5FilesDir}/2030_5_mup_aggregator_unicastipv4.xml
${config_mup_status}    ${2030.5FilesDir}/2030_5_status_unicastipv4.xml
${config_mup_settings}    ${2030.5FilesDir}/2030_5_settings_unicastipv4.xml
${config_mup_capability}    ${2030.5FilesDir}/2030_5_capability_unicastipv4.xml
${config_mup_alarm}    ${2030.5FilesDir}/2030_5_alarm_unicastipv4.xml

${db_config_direct_client_mup}    ${serverdbDir}/2030_5_direct_client_mup.xml
${db_config_aggregator_client_mup}    ${serverdbDir}/2030_5_aggregator_client_mup.xml

${meterReading_uri}    readings/
${mrid_1}    6df50c88770fbcfa6895696e7b395189
${mrid_2}    2d6fdbbf0eb13b74cd801a0fd2980f83
${sunspecConfig_status}    ${2030.5FilesDir}/dev_map_status.xml

*** Keywords ***


get value from sunspec simulator for Direct client Mirror usage point Test
    ${point1_val}=    get_value_from_config    ${101}    A          fixed    ${0}
    ${point2_val}=    get_value_from_config    ${101}    PPVphAB    fixed    ${0}
    ${point3_val}=    get_value_from_config    ${101}    Hz         fixed    ${0}
    ${point4_val}=    get_value_from_config    ${101}    PF         fixed    ${0}
    ${point5_val}=    get_value_from_config    ${101}    W          fixed    ${0}
    ${point6_val}=    get_value_from_config    ${101}    VA         fixed    ${0}
    ${point7_val}=    get_value_from_config    ${101}    VAr        fixed    ${0}


    ${point1_val}=    Convert To Number    ${point1_val}    precision=${0}
    ${point2_val}=    Convert To Number    ${point2_val}    precision=${0}
    ${point3_val}=    Convert To Number    ${point3_val}    precision=${0}
    ${point4_val}=    Convert To Number    ${point4_val}    precision=${0}
    ${point5_val}=    Convert To Number    ${point5_val}    precision=${0}
    ${point6_val}=    Convert To Number    ${point6_val}    precision=${0}
    ${point7_val}=    Convert To Number    ${point7_val}    precision=${0}
    set Test Variable    ${point1_val}
    set Test Variable    ${point2_val}
    set Test Variable    ${point3_val}
    set Test Variable    ${point4_val}
    set Test Variable    ${point5_val}
    set Test Variable    ${point6_val}
    set Test Variable    ${point7_val}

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
    Set Test Variable    ${edev_mRID}      1425B2A340863AB75A8D54D96539704E
    ${edev_vals}=    create Dictionary
    ${function_mrid}=    create Dictionary
    set to Dictionary    ${function_mrid}    current            4e8b89685b016b49570871bd346cb584
    set to Dictionary    ${function_mrid}    voltage            7ecdf55996aee6b7eb89db61ff88ebdc
    set to Dictionary    ${function_mrid}    frequency          1c949a5b81067daff24a20346625bc62
    set to Dictionary    ${function_mrid}    power factor        1519bb1078c0c00a0f68d636fe475dea
    set to Dictionary    ${function_mrid}    real power          6dfc48df034dfebfa6be40af317ddd98
    set to Dictionary    ${function_mrid}    reactive power     bbbe7dcfea558a495ef7a43e1b16c0b9
    set to Dictionary    ${function_mrid}    apparent power     a0d98bb657d1940d56f3bc896bc3b64f
    set suite variable    ${function_mrid}


    set to Dictionary    ${edev_vals}    4E8B89685B016B49570871BD346CB584    ${point1_val}
    set to Dictionary    ${edev_vals}    7ECDF55996AEE6B7EB89DB61FF88EBDC    ${point2_val}
    set to Dictionary    ${edev_vals}    1C949A5B81067DAFF24A20346625BC62    ${point3_val}
    set to Dictionary    ${edev_vals}    1519BB1078C0C00A0F68D636FE475DEA    ${point4_val}
    set to Dictionary    ${edev_vals}    6DFC48DF034DFEBFA6BE40AF317DDD98    ${point5_val}
    set to Dictionary    ${edev_vals}    BBBE7DCFEA558A495EF7A43E1B16C0B9    ${point6_val}
    set to Dictionary    ${edev_vals}    A0D98BB657D1940D56F3BC896BC3B64F    ${point7_val}
    Set Test Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${7}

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
    Wait Until Keyword Succeeds    20x    5s    fetch monitoring points and return fail or pass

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
    ${point_vals}=    Wait Until Keyword Succeeds    5x    1s    get DERSettings    ${DERSettingsLink_href}    ${settingspoints}
    Log    ${point_vals}    formatter=repr

Verify value of settings points
    [Arguments]    ${point_val}
    Run keyword and continue on failure    Dictionary Should Contain Sub Dictionary    ${recvd_point_vals}    ${point_val}

get url of dercapabilities
     [Arguments]    ${device_lfdi}    ${device_derid}
    ${DERCapabilitiesLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERCapabilitiesLink    ${device_lfdi}    ${device_derid}
    Set test Variable    ${DERCapabilitiesLink_href}

get url of LogEvent
    [Arguments]    ${device_lfdi}
    ${LogEventLink_href}=    Wait Until Keyword Succeeds    5x    1s    get LogEventListLink    ${device_lfdi}
    Set test Variable    ${LogEventLink_href}

Check all alarm points posted
    ${point_vals}=    get LogEvent    ${LogEventLink_href}
    Length Should Be    ${point_vals}    ${11}
    [Return]    ${point_vals}

get value of Alarm point
    ${point_vals}=    Wait Until Keyword Succeeds    15x    2s    Check all alarm points posted
    Log    ${point_vals}    formatter=repr
    Set suite Variable    ${Alarm_point_vals}    ${point_vals}

verify Alarm points
    [Arguments]    ${eventcode}
    ${eventcode}=    Convert to String    ${eventcode}
    List Should Contain Value    ${Alarm_point_vals}    ${eventcode}

get value of capability points
    ${point_vals}=    Wait Until Keyword Succeeds    5x    1s    get DERCapabilities    ${DERCapabilitiesLink_href}    ${capabilitypoints}
    Log    ${point_vals}    formatter=repr

Verify value of capability points
    [Arguments]    ${point_val}
    Run keyword and continue on failure    Dictionary Should Contain Sub Dictionary    ${recvd_point_vals}    ${point_val}

*** Test Cases ***
Direct client Mirror usage point Test
    [Documentation]    = AT-GPC-2030.5_multicastIPv4-1 =
    [Tags]    protocol_ieee20305sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    Set 2030.5 xmdns multicast and sunspec ip in configuration file    ${config_mup}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    Sleep    120s
    get value from sunspec simulator for Direct client Mirror usage point Test
    Set mrid of each point for Direct client Mirror usage point Test
    get the url to the Mirror usage point of the end device    ${edev_mRID}
    get all Monitoring Point values of the end device


    # Verify value from sunspec simulator equals received value    ${edev_vals}

Ieee2030.5-DirectClient-ServiceDiscoveryMulticastMode
    [Tags]    protocol_ieee20305sx    not_ready
    ${mrid}=    get from Dictionary    ${function_mrid}    current
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-ServiceDiscoveryMulticastMode-ConfiguredInEth0
    [Tags]    protocol_ieee20305sx    not_ready
    ${mrid}=    get from Dictionary    ${function_mrid}    voltage
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Frequency
    [Tags]    protocol_ieee20305sx    not_ready
    ${mrid}=    get from Dictionary    ${function_mrid}    frequency
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Powerfactor
    [Tags]    protocol_ieee20305sx    not_ready
    ${mrid}=    get from Dictionary    ${function_mrid}    power factor
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Realpower
    [Tags]    protocol_ieee20305sx    not_ready
    ${mrid}=    get from Dictionary    ${function_mrid}    real power
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Reactivepower
    [Tags]    protocol_ieee20305sx    not_ready
    ${mrid}=    get from Dictionary    ${function_mrid}    reactive power
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-DirectClient-Monitor-Apparentpower
    [Tags]    protocol_ieee20305sx    not_ready
    ${mrid}=    get from Dictionary    ${function_mrid}    apparent power
    ${val}=    get from Dictionary    ${mmr_recvd}    ${mrid}
    ${mrid_val}=    Create Dictionary    ${mrid}=${val}
    Verify value from sunspec simulator equals received value    ${mrid_val}

Ieee2030.5-Aggregator-ServiceDiscoveryMulticastModeIPv4
    [Tags]    protocol_ieee20305sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_aggregator_client_mup}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_status}
    ...    AND    Set 2030.5 xmdns multicast and sunspec ip in configuration file    ${config_mup_aggregator}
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

Ieee2030.5-Aggregator-ServiceDiscoveryMulticastModeIPv4-ConfiguredInEth0
    [Tags]    protocol_ieee20305sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 xmdns multicast and sunspec ip in configuration file    ${config_mup_status}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_status}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator

    get value from sunspec simulator for direct client status test
    Set Derid of each point for direct client status test
    get url of derstatus    ${edev_lfdi}    ${edev_derID}
    get value of status points

Ieee2030.5-DirectClient-Status-GenConnectStatus
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    genConnectStatus
    ${point_val}=    Create Dictionary    genConnectStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Status-InverterStatus
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    inverterStatus
    ${point_val}=    Create Dictionary    inverterStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Status-LocalControlModeStatus
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    localControlModeStatus
    ${point_val}=    Create Dictionary    localControlModeStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Status-ManufacturerStatus
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    manufacturerStatus
    ${point_val}=    Create Dictionary    manufacturerStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Status-OperationalModeStatus
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    operationalModeStatus
    ${point_val}=    Create Dictionary    operationalModeStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Status-StateOfChargeStatus
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    stateOfChargeStatus
    ${point_val}=    Create Dictionary    stateOfChargeStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Status-StorageModeStatus
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    storageModeStatus
    ${point_val}=    Create Dictionary    storageModeStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Status-StorConnectStatus
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    storConnectStatus
    ${point_val}=    Create Dictionary    storConnectStatus=${val}
    Verify value of status points    ${point_val}

Ieee2030.5-DirectClient-Settings
    [Tags]    protocol_ieee20305sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 xmdns multicast and sunspec ip in configuration file    ${config_mup_settings}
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
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setESDelay
    ${point_val}=    Create Dictionary    setESDelay=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetESRampTms
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setESRampTms
    ${point_val}=    Create Dictionary    setESRampTms=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetESRandomDelay
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setESRandomDelay
    ${point_val}=    Create Dictionary    setESRandomDelay=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetESHighFreq
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setESHighFreq
    ${point_val}=    Create Dictionary    setESHighFreq=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetESLowFreq
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setESLowFreq
    ${point_val}=    Create Dictionary    setESLowFreq=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetGradW
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setGradW
    ${point_val}=    Create Dictionary    setGradW=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxA
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setMaxA
    ${point_val}=    Create Dictionary    setMaxA=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxAh
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setMaxAh
    ${point_val}=    Create Dictionary    setMaxAh=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxChargeRateVA
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setMaxChargeRateVA
    ${point_val}=    Create Dictionary    setMaxChargeRateVA=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxChargeRateW
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setMaxChargeRateW
    ${point_val}=    Create Dictionary    setMaxChargeRateW=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxDischargeRateVA
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setMaxDischargeRateVA
    ${point_val}=    Create Dictionary    setMaxDischargeRateVA=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxDischargeRateW
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setMaxDischargeRateW
    ${point_val}=    Create Dictionary    setMaxDischargeRateW=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxV
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setMaxV
    ${point_val}=    Create Dictionary    setMaxV=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxVA
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setMaxVA
    ${point_val}=    Create Dictionary    setMaxVA=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxW
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setMaxW
    ${point_val}=    Create Dictionary    setMaxW=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxWh
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setMaxWh
    ${point_val}=    Create Dictionary    setMaxWh=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMinPFOverExcited
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setMinPFOverExcited
    ${point_val}=    Create Dictionary    setMinPFOverExcited=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMinPFUnderExcited
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setMinPFUnderExcited
    ${point_val}=    Create Dictionary    setMinPFUnderExcited=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMinV
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setMinV
    ${point_val}=    Create Dictionary    setMinV=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetSoftGradW
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setSoftGradW
    ${point_val}=    Create Dictionary    setSoftGradW=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetVNom
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setVNom
    ${point_val}=    Create Dictionary    setVNom=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetVRef
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setVRef
    ${point_val}=    Create Dictionary    setVRef=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetVRefOfs
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setVRefOfs
    ${point_val}=    Create Dictionary    setVRefOfs=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetESHighVolt
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setESHighVolt
    ${point_val}=    Create Dictionary    setESHighVolt=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetESLowVolt
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setESLowVolt
    ${point_val}=    Create Dictionary    setESLowVolt=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxVar
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setMaxVar
    ${point_val}=    Create Dictionary    setMaxVar=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Settings-SetMaxVarNeg
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    setMaxVarNeg
    ${point_val}=    Create Dictionary    setMaxVarNeg=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability
    [Tags]    protocol_ieee20305sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 xmdns multicast and sunspec ip in configuration file    ${config_mup_capability}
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
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgAbnormalCategory
    ${point_val}=    Create Dictionary    rtgAbnormalCategory=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgNormalCategory
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgNormalCategory
    ${point_val}=    Create Dictionary    rtgNormalCategory=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxA
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxA
    ${point_val}=    Create Dictionary    rtgMaxA=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxAh
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxAh
    ${point_val}=    Create Dictionary    rtgMaxAh=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxChargeRateVA
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxChargeRateVA
    ${point_val}=    Create Dictionary    rtgMaxChargeRateVA=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxDischargeRateVA
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxDischargeRateVA
    ${point_val}=    Create Dictionary    rtgMaxDischargeRateVA=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxV
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxV
    ${point_val}=    Create Dictionary    rtgMaxV=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxVA
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxVA
    ${point_val}=    Create Dictionary    rtgMaxVA=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxWh
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxWh
    ${point_val}=    Create Dictionary    rtgMaxWh=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMinPFOverExcited
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgMinPFOverExcited
    ${point_val}=    Create Dictionary    rtgMinPFOverExcited=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMinPFUnderExcited
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgMinPFUnderExcited
    ${point_val}=    Create Dictionary    rtgMinPFUnderExcited=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMinV
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgMinV
    ${point_val}=    Create Dictionary    rtgMinV=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgOverExcitedPF
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgOverExcitedPF
    ${point_val}=    Create Dictionary    rtgOverExcitedPF=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgReactiveSusceptance
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgReactiveSusceptance
    ${point_val}=    Create Dictionary    rtgReactiveSusceptance=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgVNom
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgVNom
    ${point_val}=    Create Dictionary    rtgVNom=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxChargeRateW
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxChargeRateW
    ${point_val}=    Create Dictionary    rtgMaxChargeRateW=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxDischargeRateW
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxDischargeRateW
    ${point_val}=    Create Dictionary    rtgMaxDischargeRateW=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxVar
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxVar
    ${point_val}=    Create Dictionary    rtgMaxVar=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxVarNeg
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxVarNeg
    ${point_val}=    Create Dictionary    rtgMaxVarNeg=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgMaxW
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgMaxW
    ${point_val}=    Create Dictionary    rtgMaxW=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgOverExcitedW
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgOverExcitedW
    ${point_val}=    Create Dictionary    rtgOverExcitedW=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgUnderExcitedPF
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgUnderExcitedPF
    ${point_val}=    Create Dictionary    rtgUnderExcitedPF=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Capability-RtgUnderExcitedW
    [Tags]    protocol_ieee20305sx    not_ready
    ${val}=    get from Dictionary    ${edev_vals}    rtgUnderExcitedW
    ${point_val}=    Create Dictionary    rtgUnderExcitedW=${val}
    Verify value of settings points    ${point_val}

Ieee2030.5-DirectClient-Alarm test
    [Tags]    protocol_ieee20305sx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_config_direct_client_mup}
    ...    AND    Set 2030.5 xmdns multicast and sunspec ip in configuration file    ${config_mup_alarm}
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
    [Tags]    protocol_ieee20305sx    not_ready
    ${logEventCode}=    get logEventCode    ${logEventCode_OVER_CURRENT}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-OverVoltage
    [Tags]    protocol_ieee20305sx    not_ready
    ${logEventCode}=    get logEventCode    ${logEventCode_OVER_VOLTAGE}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-UnderVoltage
    [Tags]    protocol_ieee20305sx    not_ready
    ${logEventCode}=    get logEventCode    ${logEventCode_UNDER_VOLTAGE}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-OverFrequency
    [Tags]    protocol_ieee20305sx    not_ready
    ${logEventCode}=    get logEventCode    ${logEventCode_OVER_FREQUENCY}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-UnderFrequency
    [Tags]    protocol_ieee20305sx    not_ready
    ${logEventCode}=    get logEventCode    ${logEventCode_UNDER_FREQUENCY}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-VoltageImbalance
    [Tags]    protocol_ieee20305sx    not_ready
    ${logEventCode}=    get logEventCode    ${logEventCode_VOLTAGE_IMBALANCE}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-CurrentImbalance
    [Tags]    protocol_ieee20305sx    not_ready
    ${logEventCode}=    get logEventCode    ${logEventCode_CURRENT_IMBALANCE}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-EmergencyLocal
    [Tags]    protocol_ieee20305sx    not_ready
    ${logEventCode}=    get logEventCode    ${logEventCode_EMERGENCY_LOCAL}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-EmergencyRemote
    [Tags]    protocol_ieee20305sx    not_ready
    ${logEventCode}=    get logEventCode    ${logEventCode_EMERGENCY_REMOTE}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-LowPowerInput
    [Tags]    protocol_ieee20305sx    not_ready
    ${logEventCode}=    get logEventCode    ${logEventCode_LOW_POWER_INPUT}
    verify Alarm points    ${logEventCode}

Ieee2030.5-DirectClient-Alarm-PhaseRotation
    [Tags]    protocol_ieee20305sx    not_ready
    ${logEventCode}=    get logEventCode    ${logEventCode_PHASE_ROTATION}
    verify Alarm points    ${logEventCode}

#Ieee2030.5-DirectClient-Availability
#Ieee2030.5-DirectClient-Availability-AvalabilityDuration
#Ieee2030.5-DirectClient-Availability-MaxChargeDuration
#Ieee2030.5-DirectClient-Availability-ReserveChargePercent
#Ieee2030.5-DirectClient-Availability-ReservePercent
#Ieee2030.5-DirectClient-Availability-StatVarAvail
#Ieee2030.5-DirectClient-Availability-StatWAvail