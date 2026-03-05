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

*** Variables ***
${DI_DirectClientHref}                        /EndDeviceList/edev1/1/di

###  Configuration files  ###
${config_deviceinfo_directclient_default}               ${2030.5FilesDir}/2030_5_deviceinfo_DirectClient_Default.xml
${config_deviceinfo_directclient_editdefault}           ${2030.5FilesDir}/2030_5_deviceinfo_DirectClient_EditDefault.xml
${config_deviceinfo_directclient_drlc}                  ${2030.5FilesDir}/2030_5_deviceinfo_DirectClient_DRLC.xml
${config_deviceinfo_aggregatorclient_autofill}          ${2030.5FilesDir}/2030_5_deviceinfo_AggregatorClient_Autofill.xml
${config_deviceinfo_aggregatorclient_mapping}           ${2030.5FilesDir}/2030_5_deviceinfo_AggregatorClient_Mapping.xml
${config_deviceinfo_modelnumber_junk32bytes}            ${2030.5FilesDir}/2030_5_deviceinfo_ModelNumber_junk32.xml
${config_deviceinfo_modelnumber_junkAbove32bytes}            ${2030.5FilesDir}/2030_5_deviceinfo_ModelNumber_above32.xml
${config_deviceinfo_modelnumber_SpecialChars}            ${2030.5FilesDir}/2030_5_deviceinfo_ModelNumber_SpecialChars.xml
${config_deviceinfo_aggregatorclient_editautofill}      ${2030.5FilesDir}/2030_5_deviceinfo_AggregatorClient_EditAutofill.xml

###  2030.5 Server config files  ####
${db_deviceinfo_DirectClient}                           ${serverdbDir}/2030_5_srv_DeviceInfo_DirectClient.xml
${db_deviceinfo_AggregatorClient}                       ${serverdbDir}/2030_5_srv_DeviceInfo_AggregatorClient.xml

###  Sunspec Model map  ###
${sunspecConfig_deviceinfo_directclient}                ${2030.5FilesDir}/dev_map_DeviceInfo_DirectClient.xml
${sunspecConfig_deviceinfo_directclient_drlc}           ${2030.5FilesDir}/dev_map_DeviceInfo_DirectClient_DRLC.xml
${sunspecConfig_deviceinfo_aggregatorclient}            ${2030.5FilesDir}/dev_map_DeviceInfo_Aggregator.xml

*** Keywords ***
get device information Elements
    [Arguments]    ${devInfoString}
    ${devInfoXML_root}=    Parse XML    ${devInfoString}
    @{denInfoList}=    Get Elements    ${devInfoXML_root}    ./
    Log    ${denInfoList}
    [Return]    ${denInfoList}

Get Version Information
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Get Data    9
    Log    Version info is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    DCCP Disconnect
    [Return]    ${msg}

*** Test Cases ***
Ieee2030.5-DirectClient-DefaultDeviceInformation
    [Documentation]    = AT-GPC-2030.5_DeviceInformation-1 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_deviceinfo_DirectClient}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_deviceinfo_directclient}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceinfo_directclient_default}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ${deviceinfo}=    Wait Until Keyword Succeeds    10x    2s    get device information    ${DI_DirectClientHref}
    Log    ${deviceinfo}
    Element Text Should Be    ${deviceinfo} 	2 	                                        ./DRLCCapabilities_averageEnergy_multiplier
    Element Text Should Be    ${deviceinfo} 	50 	                                        ./DRLCCapabilities_averageEnergy_value
    Element Text Should Be    ${deviceinfo} 	2                                           ./DRLCCapabilities_maxDemand_multiplier
    Element Text Should Be    ${deviceinfo} 	60 	                                        ./DRLCCapabilities_maxDemand_value
    Element Text Should Be    ${deviceinfo} 	14 	                                        ./DRLCCapabilities_optionsImplemented
    Element Text Should Be    ${deviceinfo} 	None 	                                    ./functionsImplemented
    Element Text Should Be    ${deviceinfo} 	LA:72:04 	                                ./gpsLocation_lat
    Element Text Should Be    ${deviceinfo} 	LO:45:36 	                                ./gpsLocation_lon
    Element Text Should Be    ${deviceinfo} 	7a9a34424f5efabdc646113053d7c6520c676d6e 	./lFDI
    Element Text Should Be    ${deviceinfo} 	12345 	                                    ./mfDate
    Element Text Should Be    ${deviceinfo} 	1.0                                      	./mfHwVer
    Element Text Should Be    ${deviceinfo} 	4295 	                                    ./mfID
    Element Text Should Be    ${deviceinfo} 	KalkitechManufacture                        ./mfInfo
    Element Text Should Be    ${deviceinfo} 	KIOE 	                                    ./mfModel
    Element Text Should Be    ${deviceinfo} 	1234ABCD 	                                ./mfSerNum
    Element Text Should Be    ${deviceinfo} 	2 	                                        ./primaryPower
    Element Text Should Be    ${deviceinfo} 	4 	                                        ./secondaryPower
    Element Text Should Be    ${deviceinfo} 	56789 	                                    ./swActTime
    Element Text Should Be    ${deviceinfo} 	V4.16.4 	                                ./swVer

Ieee2030.5-DirectClient-EditDefaultDeviceInformation
    [Documentation]    = AT-GPC-2030.5_DeviceInformation-2 =
    [tags]    protocol_ieee20305sx      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_deviceinfo_DirectClient}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_deviceinfo_directclient}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceinfo_directclient_editdefault}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ${deviceinfo}=    Wait Until Keyword Succeeds    10x    2s    get device information    ${DI_DirectClientHref}
    Log    ${deviceinfo}
    Element Text Should Be    ${deviceinfo} 	2 	                                        ./DRLCCapabilities_averageEnergy_multiplier
    Element Text Should Be    ${deviceinfo} 	50 	                                        ./DRLCCapabilities_averageEnergy_value
    Element Text Should Be    ${deviceinfo} 	2                                           ./DRLCCapabilities_maxDemand_multiplier
    Element Text Should Be    ${deviceinfo} 	60 	                                        ./DRLCCapabilities_maxDemand_value
    Element Text Should Be    ${deviceinfo} 	14 	                                        ./DRLCCapabilities_optionsImplemented
    Element Text Should Be    ${deviceinfo} 	None 	                                    ./functionsImplemented
    Element Text Should Be    ${deviceinfo} 	LA:72:04 	                                ./gpsLocation_lat
    Element Text Should Be    ${deviceinfo} 	LO:45:36 	                                ./gpsLocation_lon
    Element Text Should Be    ${deviceinfo} 	7a9a34424f5efabdc646113053d7c6520c676d6e 	./lFDI
    Element Text Should Be    ${deviceinfo} 	1624837 	                                ./mfDate
    Element Text Should Be    ${deviceinfo} 	HW2.0V                                      ./mfHwVer
    Element Text Should Be    ${deviceinfo} 	4295 	                                    ./mfID
    Element Text Should Be    ${deviceinfo} 	KalkitechManufacture                        ./mfInfo
    Element Text Should Be    ${deviceinfo} 	KIOE2000M3 	                                ./mfModel
    Element Text Should Be    ${deviceinfo} 	1234ABCD 	                                ./mfSerNum
    Element Text Should Be    ${deviceinfo} 	1 	                                        ./primaryPower
    Element Text Should Be    ${deviceinfo} 	3 	                                        ./secondaryPower
    Element Text Should Be    ${deviceinfo} 	1682674 	                                ./swActTime
    Element Text Should Be    ${deviceinfo} 	V4.15.3 	                                ./swVer

Ieee2030.5-DirectClient-MappingDeviceInformation-DRLCCapabilitiesParameter-AverageEnergy
    [Documentation]    = AT-GPC-2030.5_DeviceInformation-3 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_deviceinfo_DirectClient}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_deviceinfo_directclient_drlc}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceinfo_directclient_drlc}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ${deviceinfo}=    Wait Until Keyword Succeeds    10x    2s    get device information    ${DI_DirectClientHref}
    Log    ${deviceinfo}
    Element Text Should Be    ${deviceinfo} 	-1 	                                        ./DRLCCapabilities_averageEnergy_multiplier
    Element Text Should Be    ${deviceinfo} 	7000 	                                    ./DRLCCapabilities_averageEnergy_value

Ieee2030.5-DirectClient-MappingDeviceInformation-DRLCCapabilitiesParameter-MaxDemand
    [Documentation]    = AT-GPC-2030.5_DeviceInformation-4 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_deviceinfo_DirectClient}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_deviceinfo_directclient_drlc}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceinfo_directclient_drlc}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ${deviceinfo}=    Wait Until Keyword Succeeds    10x    2s    get device information    ${DI_DirectClientHref}
    Log    ${deviceinfo}
    Element Text Should Be    ${deviceinfo} 	-1                                           ./DRLCCapabilities_maxDemand_multiplier
    Element Text Should Be    ${deviceinfo} 	8000 	                                     ./DRLCCapabilities_maxDemand_value

Ieee2030.5-AggregatorClient-AutofillDeviceInformation
    [Documentation]    = AT-GPC-2030.5_DeviceInformation-5 =
    [tags]       protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_deviceinfo_AggregatorClient}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceinfo_aggregatorclient_autofill}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_deviceinfo_aggregatorclient}
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    Log To Console     timer started
    Sleep    30s
    ${deviceinfo}=    Wait Until Keyword Succeeds    10x    2s    get device information    ${DI_DirectClientHref}
    

    Log    ${deviceinfo}
    Element Text Should Be    ${deviceinfo} 	None                                        ./DRLCCapabilities_averageEnergy_multiplier
    Element Text Should Be    ${deviceinfo} 	None 	                                    ./DRLCCapabilities_averageEnergy_value
    Element Text Should Be    ${deviceinfo} 	None                                        ./DRLCCapabilities_maxDemand_multiplier
    Element Text Should Be    ${deviceinfo} 	None 	                                    ./DRLCCapabilities_maxDemand_value
    Element Text Should Be    ${deviceinfo} 	None 	                                    ./DRLCCapabilities_optionsImplemented
    Element Text Should Be    ${deviceinfo} 	None 	                                    ./functionsImplemented
    Element Text Should Be    ${deviceinfo} 	None 	                                    ./gpsLocation_lat
    Element Text Should Be    ${deviceinfo} 	None	                                    ./gpsLocation_lon
    Element Text Should Be    ${deviceinfo} 	7a9a34424f5efabdc646113053d7c6520c676d6e 	./lFDI
    ${element}=    Get Element Text    ${deviceinfo}    ./mfDate                            #################
    Should Not be Equal    ${element}    None
    Element Text Should Be    ${deviceinfo} 	HW3.0V                                      ./mfHwVer
    Element Text Should Be    ${deviceinfo} 	4295 	                                    ./mfID
    Element Text Should Be    ${deviceinfo} 	None                                        ./mfInfo
    Element Text Should Be    ${deviceinfo} 	KIOE3000M2 	                                ./mfModel
    ${msg}=    Get Version Information
    # ${serNum}=       Evaluate    ${msg}[DT][LIC][0][LSN]
    # ${swVersion}=    Evaluate    ${msg}[DT][VER][0][GPC]
    Element Text Should Be    ${deviceinfo} 	${msg}[DT][LIC][0][LSN] 	                ./mfSerNum
    Element Text Should Be    ${deviceinfo} 	2 	                                        ./primaryPower
    Element Text Should Be    ${deviceinfo} 	4 	                                        ./secondaryPower
    ${element}=    Get Element Text    ${deviceinfo}    ./swActTime                         #################
    Should Not be Equal    ${element}    None
    Element Text Should Be    ${deviceinfo} 	${msg}[DT][VER][0][GPC] 	                ./swVer

Ieee2030.5-AggregatorClient-MappingDeviceInformation
    [Documentation]    = AT-GPC-2030.5_DeviceInformation-6 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_deviceinfo_DirectClient}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_deviceinfo_aggregatorclient}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceinfo_aggregatorclient_mapping}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ${deviceinfo}=    Wait Until Keyword Succeeds    10x    2s    get device information    ${DI_DirectClientHref}
    Log    ${deviceinfo}
    Element Text Should Be    ${deviceinfo} 	2                                           ./DRLCCapabilities_averageEnergy_multiplier
    Element Text Should Be    ${deviceinfo} 	24 	                                        ./DRLCCapabilities_averageEnergy_value
    Element Text Should Be    ${deviceinfo} 	2                                           ./DRLCCapabilities_maxDemand_multiplier
    Element Text Should Be    ${deviceinfo} 	89 	                                        ./DRLCCapabilities_maxDemand_value
    Element Text Should Be    ${deviceinfo} 	0000000f 	                                        ./DRLCCapabilities_optionsImplemented
    Element Text Should Be    ${deviceinfo} 	None 	                                    ./functionsImplemented
    Element Text Should Be    ${deviceinfo} 	LAT:27:91 	                                ./gpsLocation_lat
    Element Text Should Be    ${deviceinfo} 	LON:42:57	                                ./gpsLocation_lon
    Element Text Should Be    ${deviceinfo} 	7a9a34424f5efabdc646113053d7c6520c676d6e 	./lFDI
    Element Text Should Be    ${deviceinfo} 	16823 	                                    ./mfDate
    Element Text Should Be    ${deviceinfo} 	HW3.0V                                      ./mfHwVer
    Element Text Should Be    ${deviceinfo} 	4295 	                                    ./mfID
    Element Text Should Be    ${deviceinfo} 	KalkitechManufacture                        ./mfInfo
    Element Text Should Be    ${deviceinfo} 	KIOE3000M2 	                                ./mfModel
    Element Text Should Be    ${deviceinfo} 	3000019KA2201P00002 	                    ./mfSerNum
    Element Text Should Be    ${deviceinfo} 	2 	                                        ./primaryPower
    Element Text Should Be    ${deviceinfo} 	4 	                                        ./secondaryPower
    Element Text Should Be    ${deviceinfo} 	16249 	                                    ./swActTime

Ieee2030.5-AggregatorClient-EditAutofillDeviceInformation
    [Documentation]    = AT-GPC-2030.5_DeviceInformation-5 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_deviceinfo_AggregatorClient}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_deviceinfo_aggregatorclient}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceinfo_aggregatorclient_editautofill}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ${deviceinfo}=    Wait Until Keyword Succeeds    10x    2s    get device information    ${DI_DirectClientHref}
    Log    ${deviceinfo}
    Element Text Should Be    ${deviceinfo} 	None                                        ./DRLCCapabilities_averageEnergy_multiplier
    Element Text Should Be    ${deviceinfo} 	None 	                                    ./DRLCCapabilities_averageEnergy_value
    Element Text Should Be    ${deviceinfo} 	None                                        ./DRLCCapabilities_maxDemand_multiplier
    Element Text Should Be    ${deviceinfo} 	None 	                                    ./DRLCCapabilities_maxDemand_value
    Element Text Should Be    ${deviceinfo} 	None 	                                    ./DRLCCapabilities_optionsImplemented
    Element Text Should Be    ${deviceinfo} 	None 	                                    ./functionsImplemented
    Element Text Should Be    ${deviceinfo} 	None 	                                    ./gpsLocation_lat
    Element Text Should Be    ${deviceinfo} 	None	                                    ./gpsLocation_lon
    Element Text Should Be    ${deviceinfo} 	7a9a34424f5efabdc646113053d7c6520c676d6e 	./lFDI
    Element Text Should Be    ${deviceinfo} 	1672839 	                                ./mfDate
    Element Text Should Be    ${deviceinfo} 	HW3.0V                                      ./mfHwVer
    Element Text Should Be    ${deviceinfo} 	4295 	                                    ./mfID
    Element Text Should Be    ${deviceinfo} 	None                                        ./mfInfo
    Element Text Should Be    ${deviceinfo} 	KIOE3000M2 	                                ./mfModel
    Element Text Should Be    ${deviceinfo} 	3000M26178 	                                ./mfSerNum
    Element Text Should Be    ${deviceinfo} 	2 	                                        ./primaryPower
    Element Text Should Be    ${deviceinfo} 	4 	                                        ./secondaryPower
    Element Text Should Be    ${deviceinfo} 	16782435 	                                ./swActTime
    Element Text Should Be    ${deviceinfo} 	V4.12.3 	                                ./swVer
IEEE2030.5-ManufacturerModelNumber-JunkValue-32bytes
    [Documentation]    = AT-GPC-2030.5_DeviceInformation-6 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_deviceinfo_DirectClient}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_deviceinfo_aggregatorclient}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceinfo_modelnumber_junk32bytes}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ${deviceinfo}=    Wait Until Keyword Succeeds    10x    2s    get device information    ${DI_DirectClientHref}
    Log    ${deviceinfo}
    Element Text Should Be    ${deviceinfo} 	12345672345676543212445kioekioe1 	                                ./mfModel

IEEE2030.5-ManufacturerModelNumber-JunkValue-Morethan32bytes
    [Documentation]    = AT-GPC-2030.5_DeviceInformation-6 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_deviceinfo_DirectClient}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_deviceinfo_aggregatorclient}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceinfo_modelnumber_junkAbove32bytes}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ${deviceinfo}=    Wait Until Keyword Succeeds    10x    2s    get device information    ${DI_DirectClientHref}
    Log    ${deviceinfo}
    Element Text Should Be    ${deviceinfo} 	12345672345676543212445kioekioe2 	                                ./mfModel

IEEE2030.5-ManufacturerModelNumber-JunkValue-SpecialCharacters
    [Documentation]    = AT-GPC-2030.5_DeviceInformation-6 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_deviceinfo_AggregatorClient}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_deviceinfo_aggregatorclient}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceinfo_modelnumber_SpecialChars}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ${deviceinfo}=    Wait Until Keyword Succeeds    10x    2s    get device information    ${DI_DirectClientHref}
    Log    ${deviceinfo}
    Element Text Should Be    ${deviceinfo} 	  	kioe1<deviceinfo>test&12#3chars1 	                                ./mfModel   # spcial char as kioe1&lt;deviceinfo&gt;test&amp; 
