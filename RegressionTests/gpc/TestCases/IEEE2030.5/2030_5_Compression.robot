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

${config_deviceinfo_compression_disabled}               ${2030.5FilesDir}/2030_5_deviceinfo_Compression_Disabled.xml
${config_deviceinfo_compression_gzip}                   ${2030.5FilesDir}/2030_5_deviceinfo_Compression_Gzip.xml
${config_deviceinfo_compression_NoCompressionTag}       ${2030.5FilesDir}/2030_5_deviceinfo_Compression_NoCompressionTag.xml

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
Ieee2030.5-DirectClient-Compression-Disabled-NoCompressionSupportServer
    [Documentation]    = AT-GPC-2030.5_ContentCompresison-1 =
    [tags]    protocol_ieee20305sx      
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_deviceinfo_DirectClient}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_deviceinfo_directclient}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceinfo_compression_disabled}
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

Ieee2030.5-DirectClient-Compression-Disabled-CompressionSupportServer
    [Documentation]    = AT-GPC-2030.5_ContentCompresison-2 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    compression=${1}
    ...    AND    Configure 2030.5 server    ${db_deviceinfo_DirectClient}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_deviceinfo_directclient}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceinfo_compression_disabled}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ${deviceinfo}=    Wait Until Keyword Succeeds    10x    2s    get device information    ${DI_DirectClientHref}
    Log    ${deviceinfo}
    Element Text Should Be    ${deviceinfo}     2                                           ./DRLCCapabilities_averageEnergy_multiplier
    Element Text Should Be    ${deviceinfo}     50                                          ./DRLCCapabilities_averageEnergy_value
    Element Text Should Be    ${deviceinfo}     2                                           ./DRLCCapabilities_maxDemand_multiplier
    Element Text Should Be    ${deviceinfo}     60                                          ./DRLCCapabilities_maxDemand_value
    Element Text Should Be    ${deviceinfo}     14                                          ./DRLCCapabilities_optionsImplemented
    Element Text Should Be    ${deviceinfo}     None                                        ./functionsImplemented
    Element Text Should Be    ${deviceinfo}     LA:72:04                                    ./gpsLocation_lat
    Element Text Should Be    ${deviceinfo}     LO:45:36                                    ./gpsLocation_lon
    Element Text Should Be    ${deviceinfo}     7a9a34424f5efabdc646113053d7c6520c676d6e    ./lFDI
    Element Text Should Be    ${deviceinfo}     12345                                       ./mfDate
    Element Text Should Be    ${deviceinfo}     1.0                                         ./mfHwVer
    Element Text Should Be    ${deviceinfo}     4295                                        ./mfID
    Element Text Should Be    ${deviceinfo}     KalkitechManufacture                        ./mfInfo
    Element Text Should Be    ${deviceinfo}     KIOE                                        ./mfModel
    Element Text Should Be    ${deviceinfo}     1234ABCD                                    ./mfSerNum
    Element Text Should Be    ${deviceinfo}     2                                           ./primaryPower
    Element Text Should Be    ${deviceinfo}     4                                           ./secondaryPower
    Element Text Should Be    ${deviceinfo}     56789                                       ./swActTime
    Element Text Should Be    ${deviceinfo}     V4.16.4                                     ./swVer

Ieee2030.5-DirectClient-Compression-Gzip-CompressionSupportServer
    [Documentation]    = AT-GPC-2030.5_ContentCompresison-3 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_deviceinfo_DirectClient}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_deviceinfo_directclient}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceinfo_compression_gzip}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ${deviceinfo}=    Wait Until Keyword Succeeds    10x    2s    get device information    ${DI_DirectClientHref}
    Log    ${deviceinfo}
    Element Text Should Be    ${deviceinfo}     2                                           ./DRLCCapabilities_averageEnergy_multiplier
    Element Text Should Be    ${deviceinfo}     50                                          ./DRLCCapabilities_averageEnergy_value
    Element Text Should Be    ${deviceinfo}     2                                           ./DRLCCapabilities_maxDemand_multiplier
    Element Text Should Be    ${deviceinfo}     60                                          ./DRLCCapabilities_maxDemand_value
    Element Text Should Be    ${deviceinfo}     14                                          ./DRLCCapabilities_optionsImplemented
    Element Text Should Be    ${deviceinfo}     None                                        ./functionsImplemented
    Element Text Should Be    ${deviceinfo}     LA:72:04                                    ./gpsLocation_lat
    Element Text Should Be    ${deviceinfo}     LO:45:36                                    ./gpsLocation_lon
    Element Text Should Be    ${deviceinfo}     7a9a34424f5efabdc646113053d7c6520c676d6e    ./lFDI
    Element Text Should Be    ${deviceinfo}     12345                                       ./mfDate
    Element Text Should Be    ${deviceinfo}     1.0                                         ./mfHwVer
    Element Text Should Be    ${deviceinfo}     4295                                        ./mfID
    Element Text Should Be    ${deviceinfo}     KalkitechManufacture                        ./mfInfo
    Element Text Should Be    ${deviceinfo}     KIOE                                        ./mfModel
    Element Text Should Be    ${deviceinfo}     1234ABCD                                    ./mfSerNum
    Element Text Should Be    ${deviceinfo}     2                                           ./primaryPower
    Element Text Should Be    ${deviceinfo}     4                                           ./secondaryPower
    Element Text Should Be    ${deviceinfo}     56789                                       ./swActTime
    Element Text Should Be    ${deviceinfo}     V4.16.4                                     ./swVer

Ieee2030.5-DirectClient-Compression-NoCompressionTagInXml
    [Documentation]    = AT-GPC-2030.5_ContentCompresison-4 =
    [tags]    protocol_ieee20305sx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}    compression=${1}
    ...    AND    Configure 2030.5 server    ${db_deviceinfo_DirectClient}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_deviceinfo_directclient}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_deviceinfo_compression_NoCompressionTag}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ${deviceinfo}=    Wait Until Keyword Succeeds    10x    2s    get device information    ${DI_DirectClientHref}
    Log    ${deviceinfo}
    Element Text Should Be    ${deviceinfo}     2                                           ./DRLCCapabilities_averageEnergy_multiplier
    Element Text Should Be    ${deviceinfo}     50                                          ./DRLCCapabilities_averageEnergy_value
    Element Text Should Be    ${deviceinfo}     2                                           ./DRLCCapabilities_maxDemand_multiplier
    Element Text Should Be    ${deviceinfo}     60                                          ./DRLCCapabilities_maxDemand_value
    Element Text Should Be    ${deviceinfo}     14                                          ./DRLCCapabilities_optionsImplemented
    Element Text Should Be    ${deviceinfo}     None                                        ./functionsImplemented
    Element Text Should Be    ${deviceinfo}     LA:72:04                                    ./gpsLocation_lat
    Element Text Should Be    ${deviceinfo}     LO:45:36                                    ./gpsLocation_lon
    Element Text Should Be    ${deviceinfo}     7a9a34424f5efabdc646113053d7c6520c676d6e    ./lFDI
    Element Text Should Be    ${deviceinfo}     12345                                       ./mfDate
    Element Text Should Be    ${deviceinfo}     1.0                                         ./mfHwVer
    Element Text Should Be    ${deviceinfo}     4295                                        ./mfID
    Element Text Should Be    ${deviceinfo}     KalkitechManufacture                        ./mfInfo
    Element Text Should Be    ${deviceinfo}     KIOE                                        ./mfModel
    Element Text Should Be    ${deviceinfo}     1234ABCD                                    ./mfSerNum
    Element Text Should Be    ${deviceinfo}     2                                           ./primaryPower
    Element Text Should Be    ${deviceinfo}     4                                           ./secondaryPower
    Element Text Should Be    ${deviceinfo}     56789                                       ./swActTime
    Element Text Should Be    ${deviceinfo}     V4.16.4                                     ./swVer