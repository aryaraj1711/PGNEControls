*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../IEEE2030.5/Resource.robot
Resource                ../../GlobalResources/SunspecSimulatorResource.robot
Resource                mqttPeerResource.robot
Library                 ../../../Libs/Utils/iputils.py
Library                 Collections
Library                 DateTime
Library                 String
Library                 josncompare.py

Resource                Resource.robot
Resource                sunspecmodel.robot
Library                 MQTTLibrary
Library                 String
Library                 Collections
Library 	            JSONLibrary
Library             XML    use_lxml=True



Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Check and Install Mosquitto
...    AND    Setup 2030.5 server
...    AND    Setup And Run Mosquitto    secure=${0}   
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running


Suite Teardown    Run Keywords    Close all connections
...    AND    stop 2030.5 server




*** Variables ***
# ${mqtt_2030_701_monitor}                 ${TestFilesCommonDir}/MQTT/mqtt_2030_701_monitor.xml
${mqtt_2030_701_monitor}                 ${TestFilesCommonDir}/MQTT/mqtt_2030_monitor.xml
${mqtt_2030_703_control}                 ${TestFilesCommonDir}/MQTT/mqtt_2030_control_703.xml


${sonnen_V2_nameplate}                 ${TestFilesCommonDir}/MQTT/sonnen_v2_nameplate.xml


${broker_address}                   ${EXT_DEV_IP}
${broker_port}                      ${1883}

${db_monitor}                                   ${serverdbDir}/2030_5_monitoring_db.xml
${db_devinfo}                                   ${serverdbDir}/2030_5_devinfo_db.xml


${DB_Sonnen_schBase}                                   ${serverdbDir}/2030.5_sonnen_Nameplate_ScheduleDB.xml
${db_Sonnen_sch_control_704}                                   ${serverdbDir}/2030_5_sonnen_Schcontrol_704_db.xml
${db_Sonnen_sch_PFInjectW_704}                                   ${serverdbDir}/2030_5_sonnen_Schcontrol_704_PFInjectW_db.xml
${db_Sonnen_sch_setReactive_704}                                   ${serverdbDir}/2030_5_sonnen_Schcontrol_704_setReactive_db.xml

${DB_Sonnen_Nameplate}                                   ${serverdbDir}/2030.5_sonnen_Nameplate_DB.xml
${DB_Sonnen_Nameplate_701}                                   ${serverdbDir}/2030.5_sonnen_Nameplate_701_DB.xml

${db_Sonnen_def_control}                                   ${serverdbDir}/2030_5_sonnen_Defcontrol_BASE_db.xml
${db_Sonnen_def_control_703}                                   ${serverdbDir}/2030_5_sonnen_Defcontrol_703_db.xml
${db_Sonnen_def_control_704}                                   ${serverdbDir}/2030_5_sonnen_Defcontrol_704_db.xml
${db_Sonnen_def_setreactive_704}                                   ${serverdbDir}/2030_5_sonnen_Defcontrol_704_SetReactive_db.xml
${db_Sonnen_def_control_705}                                   ${serverdbDir}/2030_5_sonnen_Defcontrol_705_db.xml
${db_Sonnen_def_control_706}                                   ${serverdbDir}/2030_5_sonnen_Defcontrol_706_db.xml
${db_Sonnen_def_control_707}                                   ${serverdbDir}/2030_5_sonnen_Defcontrol_707_db.xml
${db_Sonnen_def_control_708}                                   ${serverdbDir}/2030_5_sonnen_Defcontrol_708_db.xml
${db_Sonnen_def_control_709}                                   ${serverdbDir}/2030_5_sonnen_Defcontrol_709_db.xml
${db_Sonnen_def_control_710}                                   ${serverdbDir}/2030_5_sonnen_Defcontrol_710_db.xml
${db_Sonnen_def_control_711}                                   ${serverdbDir}/2030_5_sonnen_Defcontrol_711_db.xml
${db_Sonnen_def_control_712}                                   ${serverdbDir}/2030_5_sonnen_Defcontrol_712_db.xml

${2030_restport}    ${8081} 
${offlineTimeout}    60

${logEventCode_OVER_CURRENT}               0
${logEventCode_OVER_VOLTAGE}               2
${logEventCode_OVER_FREQUENCY}             6
${logEventCode_UNDER_FREQUENCY}            8
${logEventCode_VOLTAGE_IMBALANCE}          10
${logEventCode_CURRENT_IMBALANCE}          12
${logEventCode_LOW_POWER_INPUT}            18
${logEventCode_PHASE_ROTATION}             20



${705}    {"Crv":[{"Pt":[{"V":1,"Var":100},{"V":2,"Var":200},{"V":3,"Var":300},{"V":4,"Var":400},{"V":5,"Var":500},{"V":6,"Var":600},{"V":7,"Var":700},{"V":8,"Var":800},{"V":9,"Var":900},{"V":10,"Var":1000}],"DeptRef":0,"ActPt":10,"VRefAutoEna":0,"VRef":0,"VRefAutoTms":0.010000,"RspTms":0.010000}],"CommandId":"705:1","name":"DERVoltVar","ID":705,"Ena":1}
${706}    {"Crv":[{"Pt":[{"V":1,"W":100},{"V":2,"W":200},{"V":3,"W":300},{"V":4,"W":400},{"V":5,"W":500},{"V":6,"W":600},{"V":7,"W":700},{"V":8,"W":800},{"V":9,"W":900},{"V":10,"W":1000}],"RspTms":0.010000,"ActPt":10,"DeptRef":0}],"CommandId":"706:1","name":"DERVoltWatt","ID":706,"Ena":1}
${707}    {"Crv":[{"MustTrip":{"Pt":[{"V":100,"Tms":1},{"V":200,"Tms":2},{"V":300,"Tms":3},{"V":400,"Tms":4},{"V":500,"Tms":5},{"V":600,"Tms":6},{"V":700,"Tms":7},{"V":800,"Tms":8},{"V":900,"Tms":9},{"V":1000,"Tms":10}],"ActPt":10},"MayTrip":{"Pt":[{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0}],"ActPt":0},"MomCess":{"Pt":[{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0}],"ActPt":0}}],"CommandId":"707:1","name":"DERTripLV","ID":707,"Ena":1}
${708}    {"Crv":[{"MustTrip":{"Pt":[{"V":100,"Tms":1},{"V":200,"Tms":2},{"V":300,"Tms":3},{"V":400,"Tms":4},{"V":500,"Tms":5},{"V":600,"Tms":6},{"V":700,"Tms":7},{"V":800,"Tms":8},{"V":900,"Tms":9},{"V":1000,"Tms":10}],"ActPt":10},"MayTrip":{"Pt":[{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0}],"ActPt":0},"MomCess":{"Pt":[{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0},{"V":0,"Tms":0}],"ActPt":0}}],"CommandId":"708:1","name":"DERTripHV","ID":708,"Ena":1}
${709}    {"Crv":[{"MustTrip":{"Pt":[{"Hz":100,"Tms":1},{"Hz":200,"Tms":2},{"Hz":300,"Tms":3},{"Hz":400,"Tms":4},{"Hz":500,"Tms":5},{"Hz":600,"Tms":6},{"Hz":700,"Tms":7},{"Hz":800,"Tms":8},{"Hz":900,"Tms":9},{"Hz":1000,"Tms":10}],"ActPt":10},"MayTrip":{"Pt":[{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0}],"ActPt":0},"MomCess":{"Pt":[{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0}],"ActPt":0}}],"CommandId":"709:1","name":"DERTripLF","ID":709,"Ena":1}
${710}    {"Crv":[{"MustTrip":{"Pt":[{"Hz":100,"Tms":1},{"Hz":200,"Tms":2},{"Hz":300,"Tms":3},{"Hz":400,"Tms":4},{"Hz":500,"Tms":5},{"Hz":600,"Tms":6},{"Hz":700,"Tms":7},{"Hz":800,"Tms":8},{"Hz":900,"Tms":9},{"Hz":1000,"Tms":10}],"ActPt":10},"MayTrip":{"Pt":[{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0}],"ActPt":0},"MomCess":{"Pt":[{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0},{"Hz":0,"Tms":0}],"ActPt":0}}],"CommandId":"710:1","name":"DERTripHF","ID":710,"Ena":1}
${711}    {"Ctl":[{"DbOf":0.12,"DbUf":0.5,"KOf":0.6,"KUf":0.7,"RspTms":8}],"CommandId":"711:1","name":"DERFreqDroop","ID":711,"Ena":1}
${712}    {"Crv":[{"Pt":[{"W":1,"Var":100},{"W":2,"Var":200},{"W":3,"Var":300},{"W":4,"Var":400},{"W":5,"Var":500},{"W":6,"Var":600},{"W":7,"Var":700},{"W":8,"Var":800},{"W":9,"Var":900},{"W":10,"Var":1000}],"ActPt":10,"DeptRef":0}],"CommandId":"712:1","name":"DERWattVar","ID":712,"Ena":1}
*** Keywords ***

Config download and apply
    [Arguments]    ${configfilelocation}
    Set Broker IP And Download Configuration    ${configfilelocation} 
    Apply Configuration


Set 2030.5 ip and broker ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_Base_URL_TLS}${2030.5_device_capability_URL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    URL    ${broker_address}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}



get url of derstatus
    [Arguments]    ${device_lfdi}    ${device_derid}
    ${DERStatusLink_href}=    Wait Until Keyword Succeeds    5x    1s    get DERStatusLink    ${device_lfdi}    ${device_derid}
    Set test Variable    ${DERStatusLink_href}

get value of status points
    ${point_vals}=    Wait Until Keyword Succeeds    10x    2s    get DERStatus    ${DERStatusLink_href}      ${None}
    Log    ${point_vals}    formatter=repr
    Should Not Be Empty    ${point_vals}    
    [return]    ${point_vals}

get Der capabilities dict
    [Arguments]    ${capability_href} 
    ${DERCapabilities}=    get    ${2030.5_server_Base_URL}    ${capability_href}    expected_RC=${200}
    @{DERCapability}=    Get Elements    ${DERCapabilities}    ./
    Should Not Be Empty    ${DERCapability}    
    [return]     ${DERCapabilities}
get check capabilities val
    [Arguments]    ${DERCapabilities}    ${capability}    ${val}    ${tag}=${None}
     IF    '${tag}' == '${None}' 
        ${Dercapabilityelement}=   Get Element Text    ${DERCapabilities}    ./${capability}
        Should Be Equal As Numbers    ${Dercapabilityelement}    ${val}   
    ELSE 
        ${Dercapabilityelement}=   Get Element    ${DERCapabilities}    ./${capability}   
        ${DERvalue}=       Get Element Text        ${Dercapabilityelement}     ${tag}     
        Should Be Equal As Numbers    ${DERvalue}    ${val} 
    END

get Der settings dict 
    [Arguments]    ${settings_href} 
    ${DERSettings}=    get    ${2030.5_server_Base_URL}    ${settings_href}    expected_RC=${200}
    @{DERSettingslst}=    Get Elements    ${DERSettings}    ./
    Should Not Be Empty    ${DERSettingslst} 
    [Return]     ${DERSettings}

get check Der settings val
    [Arguments]    ${DERSettings}    ${setting}    ${val}    ${tag}=${None}
     IF    '${tag}' == '${None}' 
        ${DERSettingElement}=   Get Element Text    ${DERSettings}    ./${setting}
        Should Be Equal As Numbers    ${DERSettingElement}    ${val}   
    ELSE 
        ${DERSettingElement}=   Get Element    ${DERSettings}    ./${setting}   
        ${DERvalue}=       Get Element Text        ${DERSettingElement}     ${tag}     
        Should Be Equal As Numbers    ${DERvalue}    ${val} 
    END
Check all alarm points posted
    [Arguments]    ${noofalrms}    ${LogEventLink_href}
    ${point_vals}=    get LogEvent    ${LogEventLink_href}
    Length Should Be    ${point_vals}    ${noofalrms}
    [Return]    ${point_vals}

get value of Alarm point
    [Arguments]    ${LogEventLink_href}
    ${point_vals}=    Wait Until Keyword Succeeds    15x    2s    Check all alarm points posted    ${8}    ${LogEventLink_href}
    Log    ${point_vals}    formatter=repr
    [Return]    ${point_vals}

get url of LogEvent
    [Arguments]    ${device_lfdi}
    ${LogEventLink_href}=    Wait Until Keyword Succeeds    5x    1s    get LogEventListLink    ${device_lfdi}
    [Return]    ${LogEventLink_href}

verify Alarm points
    [Arguments]    ${Alarm_point_vals}    ${eventcode}
    ${eventcode}=    Convert to String    ${eventcode}
    List Should Contain Value    ${Alarm_point_vals}    ${eventcode}

get command response and check status
    ${resp}=    Get From Url    http://${EXT_DEV_IP}:${2030_restport}    /rsps/schedule/rsp
    ${resp_root} = 	Parse XML 	${resp.content}
    Should Be Equal 	${resp_root.tag} 	DERControlResponse
    ${elem} = 	Get Elements 	${resp_root} 	.//Response
    FOR    ${element}    IN    @{elem}
        ${status} = 	Get Element Text 	${element} 	status
    END
    Should Be True    "${status}"=="2" or "${status}"=="3"

set Schedule control
    [Arguments]    ${servcontrol}
    ${location}=     Set interval_start in dbconfig    ${servcontrol}
    Configure 2030.5 server    ${location}

*** test cases ***
Ieee2030.5-Automap-Subscriber-701

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_monitor}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${mqtt_2030_701_monitor}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

   
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    sleep    4s
    MQTTLibrary.Publish     topic=701/701    message={"ID":701,"St":1,"ConnSt":2,"W":3,"Var":4,"LLV":5,"LNv":6,"Hz":7}   retain=False

    
    get url of derstatus    090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    get value of status points
    ${V1}=    get from Dictionary    ${point_vals}    operationalModeStatus
    ${V2}=    get from Dictionary    ${point_vals}    storConnectStatus
    
    Should Be Equal As Numbers    ${V1}    ${1}
    Should Be Equal As Numbers    ${V2}    ${2}

    sleep    10s
    ${href}=    get mup href    01AF561F4B4F2D000010C7
    # 
    ${V3}=    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    10x    1s    Get Monitoring point values    ${href}    0100181F4EF178000010C7
    ${V4}=    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    10x    1s    Get Monitoring point values    ${href}    01001A1F4EF17B000010C7
    ${V5}=    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    10x    1s    Get Monitoring point values    ${href}    01001D1F4EF17E000010C7
    ${V6}=    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    10x    1s    Get Monitoring point values    ${href}    01001E1F4EF181000010C7
    ${V7}=    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    10x    1s    Get Monitoring point values    ${href}    01001F1F4EF183000010C7

    Should Be Equal As Numbers    ${V3}[1][0100181f4ef178000010c7]    ${3}
    Should Be Equal As Numbers    ${V4}[1][01001a1f4ef17b000010c7]    ${4}
    Should Be Equal As Numbers    ${V5}[1][01001d1f4ef17e000010c7]    ${5}
    Should Be Equal As Numbers    ${V6}[1][01001e1f4ef181000010c7]    ${6}
    Should Be Equal As Numbers    ${V7}[1][01001f1f4ef183000010c7]    ${7}

Ieee2030.5-Automap-Subscriber-1

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD} 
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${mqtt_2030_701_monitor}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_devinfo} 
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    MQTTLibrary.Publish     topic=1/1    message={"ID":1,"SN":"hai","Vr":"hello","Md":"Regards","Mn":"Myself"}   retain=False
    
    # start 2030.5 server    blank=${1}
    # Configure 2030.5 server    ${db_devinfo}   
    sleep   10s
    ${deviceinfo}=    Wait Until Keyword Succeeds    10x    2s    get device information    /EndDeviceList/edev1/1/di
    Log    ${deviceinfo}
    Element Text Should Be    ${deviceinfo} 	hai        ./mfSerNum
    Element Text Should Be    ${deviceinfo} 	hello      ./mfHwVer
    Element Text Should Be    ${deviceinfo} 	Myself     ./mfInfo
    Element Text Should Be    ${deviceinfo} 	Regards    ./mfModel



Ieee2030.5-Automap-Subscriber-702

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_monitor}  
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${mqtt_2030_701_monitor}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    MQTTLibrary.Publish     topic=702/702    message={"ID": 702, "WMaxRtg": 5000, "WOvrExtRtg": 4500, "WOvrExtRtgPF": 0.9, "WUndExtRtg": 4000, "WUndExtRtgPF": 0.8, "VAMaxRtg": 5500, "VarMaxInjRtg": 2000, "VarMaxAbsRtg": -1500, "WChaRteMaxRtg": 3000, "WDisChaRteMaxRtg": 1000, "VAChaRteMaxRtg": 3500, "VNomRtg": 240, "VMaxRtg": 250, "VMinRtg": 220, "PFOvrExt": 0.9, "PFUndExt": 0.8, "PFOvrExtRtg": 0.8, "PFUndExtRtg": 0.8, "ReactSusceptRtg": 0.05, "NorOpCatRtg": 1, "AbnOpCatRtg": 1, "CtrlModes": 2, "WMax": 2000, "VAMax": 3000, "VarMaxInj": 200, "VarMaxAbs": -150}   retain=False
    MQTTLibrary.Publish     topic=703/703    message={"ID":703,"ESVHi": 1, "ESVLo": 1, "ESHzHi": 1, "ESHzLo": 1, "ESDlyTms": 1, "ESRndTms": 1, "ESRmpTms":1}   retain=False
    

    ${DERCapabilitiesLink_href}=      get DERCapabilities DER Discovery    090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    /EndDeviceList/edev1/1/der/1   
    ${DERSettingsLink_href}=       get DERSettingsLink DER Discovery        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    /EndDeviceList/edev1/1/der/1 
    ${point_vals}=    Wait Until Keyword Succeeds    10x    1s    get Der capabilities dict    ${DERCapabilitiesLink_href}
    Log    ${point_vals}    formatter=repr
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgMaxW   5000   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgOverExcitedW   4500   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgOverExcitedPF   900   displacement
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgUnderExcitedW   4000   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgUnderExcitedPF   800   displacement
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgMaxVA   5500   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgNormalCategory   2        
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgAbnormalCategory   2          
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgMaxVarNeg   -1500   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgMaxChargeRateW   3000   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgMaxChargeRateVA   3500   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgVNom   240   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgMaxV   250   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgMinV   220   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    modesSupported   80  
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgReactiveSusceptance   50   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgOverExcitedW   4500   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgMinPFOverExcited   800   displacement
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgMinPFUnderExcited   800   displacement
    Run Keyword And Continue On Failure    get check capabilities val    ${point_vals}    rtgMaxDischargeRateW   1000   value

    ${point_vals}=    Wait Until Keyword Succeeds    10x    1s   get Der settings dict    ${DERSettingsLink_href}
    Log    ${point_vals}    formatter=repr
    Run Keyword And Continue On Failure    get check Der settings val    ${point_vals}    setMaxW   2000   value
    Run Keyword And Continue On Failure    get check Der settings val    ${point_vals}    setMaxVA   3000   value
    Run Keyword And Continue On Failure    get check Der settings val    ${point_vals}    setMaxVar   200   value
    Run Keyword And Continue On Failure    get check Der settings val    ${point_vals}    setMaxVarNeg   -150   value
    Run Keyword And Continue On Failure    get check Der settings val    ${point_vals}    setMinPFOverExcited   900    displacement
    Run Keyword And Continue On Failure    get check Der settings val    ${point_vals}    setMinPFUnderExcited   800    displacement
    fail

Ieee2030.5-Automap-Subscriber-703

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_monitor}  
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${mqtt_2030_701_monitor}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server
    
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    MQTTLibrary.Publish     topic=702/702    message={"ID": 702, "WMaxRtg": 5000, "WOvrExtRtg": 4500, "WOvrExtRtgPF": 0.9, "WUndExtRtg": 4000, "WUndExtRtgPF": 0.8, "VAMaxRtg": 5500, "VarMaxInjRtg": 2000, "VarMaxAbsRtg": -1500, "WChaRteMaxRtg": 3000, "WDisChaRteMaxRtg": 1000, "VAChaRteMaxRtg": 3500, "VNomRtg": 240, "VMaxRtg": 250, "VMinRtg": 220, "PFOvrExt": 0.9, "PFUndExt": 0.8, "PFOvrExtRtg": 0.8, "PFUndExtRtg": 0.8, "ReactSusceptRtg": 0.05, "NorOpCatRtg": 1, "AbnOpCatRtg": 1, "CtrlModes": 2, "WMax": 2000, "VAMax": 3000, "VarMaxInj": 200, "VarMaxAbs": -150}   retain=False
    MQTTLibrary.Publish     topic=703/703    message={"ID":703,"ESVHi": 250, "ESVLo": 230, "ESHzHi": 50, "ESHzLo": 45, "ESDlyTms": 300, "ESRndTms": 200, "ESRmpTms":100}   retain=False
      
    ${DERSettingsLink_href}=       get DERSettingsLink DER Discovery        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    /EndDeviceList/edev1/1/der/1 

    ${point_vals}=    Wait Until Keyword Succeeds    10x    1s   get Der settings dict    ${DERSettingsLink_href}
    Log    ${point_vals}    formatter=repr
    Run Keyword And Continue On Failure    get check Der settings val    ${point_vals}    setESHighVolt   25000   
    Run Keyword And Continue On Failure    get check Der settings val    ${point_vals}    setESLowVolt   23000   
    Run Keyword And Continue On Failure    get check Der settings val    ${point_vals}    setESHighFreq   5000   
    Run Keyword And Continue On Failure    get check Der settings val    ${point_vals}    setESLowFreq   4500   
    Run Keyword And Continue On Failure    get check Der settings val    ${point_vals}    setESDelay   30000    
    Run Keyword And Continue On Failure    get check Der settings val    ${point_vals}    setESRandomDelay   20000    
    Run Keyword And Continue On Failure    get check Der settings val    ${point_vals}    setESRampTms   10000    
    
   

Ieee2030.5-Automap-pubCommand-703

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_Sonnen_def_control_703}  
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${mqtt_2030_703_control}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=703/703  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${2}    ${1}
    
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}
    ${val}=    Get value from json    ${recvdMsg}    $.ES
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    1    ${val}[0]   
    ${val}=    Get value from json    ${recvdMsg}    $.ESVHi
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    2.50    ${val}[0] 
    ${val}=    Get value from json    ${recvdMsg}    $.ESVLo  
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    2.20    ${val}[0]
    ${val}=    Get value from json    ${recvdMsg}    $.ESHzHi    
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    0.50    ${val}[0]
    ${val}=    Get value from json    ${recvdMsg}    $.ESHzLo    
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    0.40    ${val}[0]
    ${val}=    Get value from json    ${recvdMsg}    $.ESDlyTms    
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    1    ${val}[0]
    ${val}=    Get value from json    ${recvdMsg}    $.ESRndTms    
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    3    ${val}[0]
    ${val}=    Get value from json    ${recvdMsg}    $.ESRmpTms    
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    2    ${val}[0]    

Ieee2030.5-Sonnen-Nameplate

    [Documentation]    = mqtt-points =
    [Tags]    not_ready   
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${DB_Sonnen_Nameplate}
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${sonnen_V2_nameplate}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    #############_________MODEL 1________############

    MQTTLibrary.Publish     topic=v1/models/nameplate/    message={"ID":1,"SN":"543RE","Vr":"5.2","Md":"1684932142","Mn":"KALKIIOEDGE"}   retain=False
    sleep   10s
    ${deviceinfo}=    Wait Until Keyword Succeeds    10x    2s    get device information    /EndDeviceList/edev1/1/di
    Log    ${deviceinfo}
    Run Keyword And Continue On Failure    Element Text Should Be    ${deviceinfo} 	543RE        ./mfSerNum
    Run Keyword And Continue On Failure    Element Text Should Be    ${deviceinfo} 	5.2      ./swVer
    Run Keyword And Continue On Failure    Element Text Should Be    ${deviceinfo} 	KALKIIOEDGE     ./mfInfo
    Run Keyword And Continue On Failure    Element Text Should Be    ${deviceinfo} 	1684932142   ./mfModel
    #############_________MODEL 1________############


    #############________MODEL 702______#############
     # MQTTLibrary.Publish     topic=v1/models/nameplate/    message={"ID":703,"ESVHi": 1, "ESVLo": 1, "ESHzHi": 1, "ESHzLo": 1, "ESDlyTms": 1, "ESRndTms": 1, "ESRmpTms":1}   retain=False
    MQTTLibrary.Publish     topic=v1/models/701/instances/1    message={"ID":701,"St":1,"ConnSt":2}   retain=False
    MQTTLibrary.Publish     topic=v1/models/nameplate/   message={"ID":802,"Soc":0.75,"AHRtg":40,"WHRtg":5000}   retain=False
    MQTTLibrary.Publish     topic=v1/models/nameplate/   message={"ID": 702, "WMaxRtg": 5000, "WOvrExtRtg": 4500, "WOvrExtRtgPF": 0.9, "WUndExtRtg": 4000, "WUndExtRtgPF": 0.8, "VAMaxRtg": 5500, "VarMaxInjRtg": 2000, "VarMaxAbsRtg": -1500, "WChaRteMaxRtg": 3000, "WDisChaRteMaxRtg": 1000, "VAChaRteMaxRtg": 3500, "VNomRtg": 240, "VMaxRtg": 250, "VMinRtg": 220, "PFOvrExt": 0.9, "PFUndExt": 0.8, "PFOvrExtRtg": 0.8, "PFUndExtRtg": 0.8, "ReactSusceptRtg": 0.05, "NorOpCatRtg": 1, "AbnOpCatRtg": 1,"WMax": 2000, "VAMax": 3000, "VarMaxInj": 200, "VarMaxAbs": -150}   retain=False
    
    ${DERCapabilitiesLink_href}=      get DERCapabilities DER Discovery    090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    /EndDeviceList/edev1/1/der/1   
    ${DERSettingsLink_href}=       get DERSettingsLink DER Discovery        090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    /EndDeviceList/edev1/1/der/1 
    ${point_valscapability}=    Wait Until Keyword Succeeds    40x    1s    get Der capabilities dict    ${DERCapabilitiesLink_href}
    Log    ${point_valscapability}    formatter=repr
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgMaxW   5000   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgOverExcitedW   4500   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgOverExcitedPF   900   displacement
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgUnderExcitedW   4000   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgUnderExcitedPF   800   displacement
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgMaxVA   5500   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgNormalCategory   1        
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgAbnormalCategory   1          
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgMaxVarNeg   -1500   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgMaxChargeRateW   3000   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgMaxChargeRateVA   3500   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgVNom   240   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgMaxV   250   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgMinV   220   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgReactiveSusceptance   50   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgOverExcitedW   4500   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgMinPFOverExcited   800   displacement
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgMinPFUnderExcited   800   displacement
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgMaxDischargeRateW   1000   value

    ${point_valsetting}=    Wait Until Keyword Succeeds    10x    1s   get Der settings dict    ${DERSettingsLink_href}
    Log    ${point_valsetting}    formatter=repr
    Run Keyword And Continue On Failure    get check Der settings val    ${point_valsetting}    setMaxW   2000   value
    Run Keyword And Continue On Failure    get check Der settings val    ${point_valsetting}    setMaxVA   3000   value
    Run Keyword And Continue On Failure    get check Der settings val    ${point_valsetting}    setMaxVar   200   value
    Run Keyword And Continue On Failure    get check Der settings val    ${point_valsetting}    setMaxVarNeg   -150   value
    Run Keyword And Continue On Failure    get check Der settings val    ${point_valsetting}    setMinPFOverExcited   900    displacement
    Run Keyword And Continue On Failure    get check Der settings val    ${point_valsetting}    setMinPFUnderExcited   800    displacement
    #############________MODEL 702______#############

    #############________MODEL 802______#############
    
    get url of derstatus    090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_valsStatus}=    get value of status points
    ${V1}=    get from Dictionary    ${point_valsStatus}    stateOfChargeStatus
    Should Be Equal As Numbers    ${V1}    ${75}

    # ${DERCapabilitiesLink_href}=      get DERCapabilities DER Discovery    090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    /EndDeviceList/edev1/1/der/1   
    # ${point_vals}=    Wait Until Keyword Succeeds    10x    1s    get Der capabilities dict    ${DERCapabilitiesLink_href}
    # Log    ${point_vals}    formatter=repr
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgMaxAh   40   value
    Run Keyword And Continue On Failure    get check capabilities val    ${point_valscapability}    rtgMaxWh   5000   value
    #############________MODEL 802______#############
    fail
Ieee2030.5-Sonnen-Subscriber-701

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${DB_Sonnen_Nameplate_701}    
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${sonnen_V2_nameplate}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

   
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}

    sleep    4s
    MQTTLibrary.Publish     topic=v1/models/nameplate/   message={"ID":802,"Soc":0.75,"AHRtg":40,"WHRtg":5000}   retain=False
    MQTTLibrary.Publish     topic=v1/models/701/instances/1    message={"ID":701,"St":1,"ConnSt":2,"W":3000,"Var":2300,"LLV":440,"LNV":220,"Hz":50}   retain=False
    MQTTLibrary.Publish     topic=v1/models/701/instances/1    message={"ID":701, "Der_Alms": {"DC_OVER_VOLT": 1, "OVER_FREQUENCY": 1, "OVER_CURRENT": 1, "UNDER_FREQUENCY": 1, "VOLTAGE_IMBALANCE": 1, "CURRENT_IMBALANCE": 1, "LOW_POWER_INPUT": 1, "PHASE_ROTATION": 1}}   retain=False
    
    get url of derstatus    090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5    1
    ${point_vals}=    Wait Until Keyword Succeeds    10x    1s        get value of status points
    ${V1}=    get from Dictionary    ${point_vals}    operationalModeStatus
    ${V2}=    get from Dictionary    ${point_vals}    storConnectStatus
    
    Should Be Equal As Numbers    ${V1}    ${1}
    Should Be Equal As Numbers    ${V2}    ${2}

    sleep    10s
    ${href}=    get mup href    04AF5646C15994000010C7

    ${V3}=    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    10x    1s    Get Monitoring point values    ${href}    040019470B4F7F000010C7
    ${V4}=    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    10x    1s    Get Monitoring point values    ${href}    04001A470FC7B6000010C7
    ${V5}=    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    10x    1s    Get Monitoring point values    ${href}    04001B47107CD6000010C7
    ${V6}=    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    10x    1s    Get Monitoring point values    ${href}    04001C4715140E000010C7
    ${V7}=    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    10x    1s    Get Monitoring point values    ${href}    04001D4715D21E000010C7

    Run Keyword And Continue On Failure    Should Be Equal As Numbers    ${V3}[1][040019470b4f7f000010c7]    ${3000}
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    ${V4}[1][04001a470fc7b6000010c7]    ${2300}
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    ${V5}[1][04001b47107cd6000010c7]    ${440}
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    ${V6}[1][04001c4715140e000010c7]    ${220}
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    ${V7}[1][04001d4715d21e000010c7]    ${50}


    ${LogEventLink_href}=    get url of LogEvent    090B816C1EB1AE89E37BE913A0DB89E1E17AB3E5
    ${Alarm_point_vals}=    get value of Alarm point    ${LogEventLink_href}
     List Should Contain Value   ${Alarm_point_vals}     ${logEventCode_OVER_CURRENT}     
     List Should Contain Value   ${Alarm_point_vals}     ${logEventCode_OVER_VOLTAGE}     
     List Should Contain Value   ${Alarm_point_vals}     ${logEventCode_OVER_FREQUENCY}   
     List Should Contain Value   ${Alarm_point_vals}     ${logEventCode_UNDER_FREQUENCY}  
     List Should Contain Value   ${Alarm_point_vals}     ${logEventCode_VOLTAGE_IMBALANCE}
     List Should Contain Value   ${Alarm_point_vals}     ${logEventCode_CURRENT_IMBALANCE}
     List Should Contain Value   ${Alarm_point_vals}     ${logEventCode_LOW_POWER_INPUT}  
     List Should Contain Value   ${Alarm_point_vals}     ${logEventCode_PHASE_ROTATION}   

Ieee2030.5-Sonnen-pubdefCommand-703

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_Sonnen_def_control_703}  
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${sonnen_V2_nameplate}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=v1/models/703/instances/1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${2}    ${1}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    20x    1s    Should Not Be Empty     ${recvdMsg}
    Log    ${recvdMsg}
    ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    ${recvdMsg}=    Convert string to json    ${recvdMsg}
    ${val}=    Get value from json    ${recvdMsg}    $.ES
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    1    ${val}[0]   
    ${val}=    Get value from json    ${recvdMsg}    $.ESVHi
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    2.50    ${val}[0] 
    ${val}=    Get value from json    ${recvdMsg}    $.ESVLo  
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    2.20    ${val}[0]
    ${val}=    Get value from json    ${recvdMsg}    $.ESHzHi    
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    0.50    ${val}[0]
    ${val}=    Get value from json    ${recvdMsg}    $.ESHzLo    
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    0.40    ${val}[0]
    ${val}=    Get value from json    ${recvdMsg}    $.ESDlyTms    
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    1    ${val}[0]
    ${val}=    Get value from json    ${recvdMsg}    $.ESRndTms    
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    3    ${val}[0]
    ${val}=    Get value from json    ${recvdMsg}    $.ESRmpTms    
    Run Keyword And Continue On Failure    Should Be Equal As Numbers    2    ${val}[0]    
    MQTTLibrary.Publish     topic=v1/models/703/instances/1/ack   message={"CommandId": "703:1","CommandResult":"Success"}   retain=False

Ieee2030.5-Sonnen-pubdefCommand-704

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_Sonnen_def_setreactive_704}  
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${sonnen_V2_nameplate}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

    ${setReactive}=    MQTTLibrary.Subscribe    topic=v1/models/704/instances/1/setReactive  qos=${0}  timeout=${0}    limit=${1}
    # ${PFInjectW}=    MQTTLibrary.Subscribe    topic=v1/models/704/instances/1/PFInjectW  qos=${0}  timeout=${0}    limit=${1}
    # ${wMaxLimPct}=    MQTTLibrary.Subscribe    topic=v1/models/704/instances/1/wMaxLimPct  qos=${0}  timeout=${0}    limit=${1}
    # ${fixedW}=    MQTTLibrary.Subscribe    topic=v1/models/704/instances/1/fixedW  qos=${0}  timeout=${0}    limit=${1}
    # ${targetW}=    MQTTLibrary.Subscribe    topic=v1/models/704/instances/1/targetW  qos=${0}  timeout=${0}    limit=${1}
    # ${powerRampRate}=    MQTTLibrary.Subscribe    topic=v1/models/704/instances/1/powerRampRate  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    # Configure 2030.5 server    ${db_Sonnen_def_setreactive_704} 
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${setReactive}
    # Run Keyword And Continue On Failure    Should Not Be Empty     ${PFInjectW}
    # Run Keyword And Continue On Failure    Should Not Be Empty     ${wMaxLimPct}
    # Run Keyword And Continue On Failure    Should Not Be Empty     ${fixedW}
    # Run Keyword And Continue On Failure    Should Not Be Empty     ${targetW}
    # Run Keyword And Continue On Failure    Should Not Be Empty     ${powerRampRate}
    
    # # Log    ${recvdMsg}
    # # ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    # # ${recvdMsg}=    Convert string to json    ${recvdMsg}
    # # ${val}=    Get value from json    ${recvdMsg}    $.ES
    # # Run Keyword And Continue On Failure    Should Be Equal As Numbers    1    ${val}[0]   
    
    MQTTLibrary.Publish     topic=v1/models/704/instances/1/setReactive/ack   message={"CommandId": "704:1:setReactive","CommandResult":"Success"}   retain=False
    Configure 2030.5 server    ${db_Sonnen_def_control} 

    # MQTTLibrary.Publish     topic=v1/models/704/instances/1/PFInjectW/ack   message={"CommandId": "703:1:PFInjectW","CommandResult":"Success"}   retain=False
    # MQTTLibrary.Publish     topic=v1/models/704/instances/1/wMaxLimPct/ack   message={"CommandId": "703:1:wMaxLimPct","CommandResult":"Success"}   retain=False
    # MQTTLibrary.Publish     topic=v1/models/704/instances/1/fixedW/ack   message={"CommandId": "703:1:fixedW","CommandResult":"Success"}   retain=False
    # MQTTLibrary.Publish     topic=v1/models/704/instances/1/targetW/ack   message={"CommandId": "703:1:targetW","CommandResult":"Success"}   retain=False
    # MQTTLibrary.Publish     topic=v1/models/704/instances/1/powerRampRate/ack   message={"CommandId": "703:1:powerRampRate","CommandResult":"Success"}   retain=False
    sleep    15s
    fail

Ieee2030.5-Sonnen-pubdefCommand-705

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_Sonnen_def_control_705}  
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${sonnen_V2_nameplate}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=v1/models/705/instances/1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
     ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${705}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}
    MQTTLibrary.Publish     topic=v1/models/705/instances/1/ack   message={"CommandId":"705:1","ID": 705,"CommandResult":"Success"}   retain=False
 
Ieee2030.5-Sonnen-pubdefCommand-706

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_Sonnen_def_control_706}  
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${sonnen_V2_nameplate}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=v1/models/706/instances/1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
     ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${706}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}
    MQTTLibrary.Publish     topic=v1/models/706/instances/1/ack   message={"CommandId":"706:1","ID":706,"CommandResult":"Success"}   retain=False

Ieee2030.5-Sonnen-pubdefCommand-707

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_Sonnen_def_control_707}  
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${sonnen_V2_nameplate}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=v1/models/707/instances/1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
     ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${707}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}
    MQTTLibrary.Publish     topic=v1/models/707/instances/1/ack   message={"CommandId":"707:1","ID":707,"CommandResult":"Success"}   retain=False

Ieee2030.5-Sonnen-pubdefCommand-708

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_Sonnen_def_control_708}  
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${sonnen_V2_nameplate}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=v1/models/708/instances/1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
     ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${708}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}
    MQTTLibrary.Publish     topic=v1/models/708/instances/1/ack   message={"CommandId":"708:1","ID":708,"CommandResult":"Success"}   retain=False
Ieee2030.5-Sonnen-pubdefCommand-709

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_Sonnen_def_control_709}  
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${sonnen_V2_nameplate}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=v1/models/709/instances/1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
     ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${709}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}
    MQTTLibrary.Publish     topic=v1/models/709/instances/1/ack   message={"CommandId":"709:1","ID":709,"CommandResult":"Success"}   retain=False
 
Ieee2030.5-Sonnen-pubdefCommand-710

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_Sonnen_def_control_710}  
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${sonnen_V2_nameplate}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=v1/models/710/instances/1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
     ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${710}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}
    MQTTLibrary.Publish     topic=v1/models/710/instances/1/ack   message={"CommandId":"710:1","ID":710,"CommandResult":"Success"}   retain=False

Ieee2030.5-Sonnen-pubdefCommand-711

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_Sonnen_def_control_711}  
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${sonnen_V2_nameplate}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=v1/models/711/instances/1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
     ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${711}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}
    MQTTLibrary.Publish     topic=v1/models/711/instances/1/ack   message={"CommandId":"711:1","ID":711,"CommandResult":"Success"}   retain=False

Ieee2030.5-Sonnen-pubdefCommand-712

    [Documentation]    = mqtt-points =
    [Tags]    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_Sonnen_def_control_712}  
    ...    AND    Set 2030.5 ip and broker ip in configuration file    ${sonnen_V2_nameplate}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrappermqtt.tar.gz    
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    MQTTLibrary.disconnect
    ...    AND    stop 2030.5 server

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=v1/models/712/instances/1  qos=${0}  timeout=${0}    limit=${1}
    Apply configuration
    Start_Traff_Monitor    ${1}    ${2}
    Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    10x    1s    Should Not Be Empty     ${recvdMsg}
     ${recvdMsg}=    Set variable    ${recvdMsg}[0]
    Log    ${recvdMsg}
    ${recvdMsg}=    Convert string to json    ${recvdMsg}  
    ${recvdMsgmodel}=    Convert string to json    ${712}  
    ${result}    Evaluate    ${recvdMsg} == ${recvdMsgmodel}
    Should Be True    ${result}
    MQTTLibrary.Publish     topic=v1/models/712/instances/1/ack   message={"CommandId":"712:1","ID":712,"CommandResult":"Success"}   retain=False

