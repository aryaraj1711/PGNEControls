*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                Resource.robot
#Library                 ../../../Libs/xmlhandle.py

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Install and License SyncConnect
...    AND    Check whether Firmware is running
...    AND    Setup 2030.5 server
...    AND    Clear Memory test logs
...    AND    Get interface name
Suite Teardown    Run Keywords    Remove 2030.5server
...    AND    Close all connections


*** Variables ***

${config_subsequentpoll_lfdimismatch}                             ${2030.5FilesDir}/2030_5_SubsequentEndDeviceListPoll_LFDIMismatch.xml
${db_subsequentpoll_lfdimismatch}                                 ${serverdbDir}/2030_5_srv_SubsequentPoll_LfdiMismatch.xml


${sunspecConfig_controls}                                        ${2030.5FilesDir}/dev_map_controls.xml


*** Test Cases ***

Ieee2030.5-DirectClient-SubsequentEndDeviceListPoll-LFDIMismatch
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]     protocol_ieee20305sx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_subsequentpoll_lfdimismatch}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_subsequentpoll_lfdimismatch}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator

    Update resource in 2030.5 server    /EndDeviceList/edev1/1     lFDI    100b816c1eb1ae89e37be913a0db89e1e17ab3e5   #mismatching lFDI for second poll
    Sleep    32s
    ${mmr_post_count}=     Get pollcount of resource       /mup/0
    Log To Console     ${mmr_post_count}
    Should be True     ${mmr_post_count} >= 3
    Update resource in 2030.5 server    /EndDeviceList/edev1/1     lFDI    090b816c1eb1ae89e37be913a0db89e1e17ab3e5   #matching lFDI for third poll
    Sleep    32s
    ${mmr_post_count}=     Get pollcount of resource       /mup/0    
    Log To Console     ${mmr_post_count}
    Should be True     ${mmr_post_count} <= 6
    Sleep    32s
    ${mmr_post_count}=      Get pollcount of resource      /mup/0
    Log To Console     ${mmr_post_count}
    Should be True     ${mmr_post_count} >= 6


Ieee2030.5-DirectClient-SubsequentEndDeviceListPoll-NullLFDI
    [Documentation]    = AT-GPC-2030.5-1 =
    [Tags]       not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${db_subsequentpoll_lfdimismatch}
    ...    AND    Initial setup sunspec modbus    ${sunspecConfig_controls}
    ...    AND    Set 2030.5 ip and sunspec ip in configuration file    ${config_subsequentpoll_lfdimismatch}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    [Teardown]    Run Keywords    fetch log and check Leak
    ...    AND    stop sunspec simulator

    ${EndDeviceList_Resp}=       get EndDeviceList       090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Log       ${EndDeviceList_Resp}
    ${EndDeviceList_Resp}=       Convert To String      ${EndDeviceList_Resp}
    ${EndDeviveList_Resp_Null}=       set_tag_content_null    ${EndDeviceList_Resp}     lFDI    090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Log       ${EndDeviveList_Resp_Null}
    Set Response String For Href    /EndDeviceList/edev1    GET    ${EndDeviveList_Resp_Null}    
    Sleep    32s
    ${mmr_post_count}=     Get pollcount of resource       /mup/0
    Log To Console     ${mmr_post_count}
    Should be True     ${mmr_post_count} >= 3
    ${EndDeviceList_Resp}=       get EndDeviceList       090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    Sleep    62s
    # Set Response String For Href    /EndDeviceList/edev1    GET     ${EndDeviceList_Resp}
    ${EndDeviceList_Resp}=       get EndDeviceList       090b816c1eb1ae89e37be913a0db89e1e17ab3e5
    ${mmr_post_count}=     Get pollcount of resource       /mup/0
    Log To Console     ${mmr_post_count}
    Should be True     ${mmr_post_count} >= 6
    # ${EndDeiveLIst_Resp}=       Set Element Attribute    ${EndDeiveLIst_Resp}       lFDI     value=None
    # Log    ${EndDeiveLIst_Resp}
    # ${attrib}=      Get Element Attribute    ${EndDeiveLIst_Resp}       lFDI
    # Log    ${attrib}
    # # ${xml_string} =    Evaluate    ET.tostring(${EndDeiveLIst_Resp})
    # Log    ${xml_string}
    # ${EndDeiveLIst_Resp}=       Convert To String    ${EndDeiveLIst_Resp}
    # Log     ${EndDeiveLIst_Resp}

    # Update resource in 2030.5 server to NULL    /EndDeviceList/edev1/1     lFDI                                  #Sets lFDI to NULL
    # Sleep    32s
    # ${mmr_post_count}=     Get pollcount of resource       /mup/0
    # Log     ${EndDeiveLIst_Resp}
    # Log To Console     ${mmr_post_count}
    # Should be True     ${mmr_post_count} >= 3
    # Update resource in 2030.5 server    /EndDeviceList/edev1/1     lFDI    090b816c1eb1ae89e37be913a0db89e1e17ab3e5   #matching lFDI for third poll
    # Sleep    32s
    # ${mmr_post_count}=     Get pollcount of resource       /mup/0    
    # Log To Console     ${mmr_post_count}
    # Should be True     ${mmr_post_count} <= 6
    # Sleep    32s
    # ${mmr_post_count}=      Get pollcount of resource      /mup/0
    # Log To Console     ${mmr_post_count}
    # Should be True     ${mmr_post_count} >= 6
    fail
    