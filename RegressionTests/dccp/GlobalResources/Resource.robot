*** Settings ***
Library                     ../../Libs/DCCP_Connectivity/DccpConnectivity.py
Library                     ../../Libs/DCCP_Connectivity/Utils.py
Library                     ../../Libs/Database_Utils/database_utils.py
Library                     ../../Libs/DCCP_Connectivity/server.py
Library                     SSHLibrary 	1 minute
Library                     String
Resource                    ${CURDIR}../../../fs/GlobalResources/Setup.robot


*** Variables ***
${FilesPath}		       ${CURDIR}/../Files/
${LibsDir}                 ${CURDIR}/../../Libs
${RamDbLoc}                /run/SYNCConnect/DataLogger/
${RomDbLoc}                /home/kioe/SYNCConnect/lite/out/DataLogger/
${DbFileDir}               ${FilesPath}Dbfiles/
${PeriodicDb}              Group1_Node2_Periodic.db   
${EventDb}                 Group1_Node2_Event.db
${ev_index_table}          Group1_Node2_event_data
${pd_index_table}          Group1_Node2_periodic_index
${kiosim_image_name}       kiosim-docker:V2
${kiosim_name}             kiosim-docker
${kiosim_port}             443


${KIOE200-M1}     1.3.6.1.4.1.4295.1.1.2.1.5.1.1.1
${KIOE200-M2}     1.3.6.1.4.1.4295.1.1.2.1.5.1.1.2
${KIOE2000-M3}    1.3.6.1.4.1.4295.1.1.2.1.5.1.11.3
${KIOE2000-M5}    1.3.6.1.4.1.4295.1.1.2.1.5.1.11.4
${KIOE2300-M1}    1.3.6.1.4.1.4295.1.1.2.1.5.1.14.1
${KIOE2300-M2}    1.3.6.1.4.1.4295.1.1.2.1.5.1.14.2
${KIOE2300-M3}    1.3.6.1.4.1.4295.1.1.2.1.5.1.14.3
${KIOE2400-M1}    1.3.6.1.4.1.4295.1.1.2.1.5.1.15.1
${KIOE2400-M2}    1.3.6.1.4.1.4295.1.1.2.1.5.1.15.2
${KIOE2500-M1}    1.3.6.1.4.1.4295.1.1.2.1.5.1.16.1
${KIOE2500-M2}    1.3.6.1.4.1.4295.1.1.2.1.5.1.16.2
${KIOE3000-M1}    1.3.6.1.4.1.4295.1.1.2.1.5.1.21.1

*** Keywords ***
COAP GET FILE
	[Arguments]	${cmdID}	${arg2}
	${retData}=	GetCoAPFile 	${cmdID}	${arg2}
	[Return]	${retData}

COAP PUT FILE
	[Arguments]	${cmdID}	${arg2}
	${retData}=	PutCoAPFile 	${cmdID}	${arg2}
	[Return]	${retData}

Check KIOE Model Name
    [Arguments]      ${oid}
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Get Data    9
    Log    Log level:INFO: Version info is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    Log    ${msg}[DT][LIC][0][PNM]
    Should Be Equal    ${msg}[DT][LIC][0][PNM]     ${oid}

Dccp-DbDelete     
    DCCP Connect    ${DEV_IP}    ${PORT}
    &{msg}=    Post Data    105
    Log    Message value is &{msg}
    Should Be Equal    ${msg}[RC]    ${0}
    DCCP Disconnect
Transfer db from test device
    [Arguments]      ${filename}    ${db_loc}
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ${ram_db}=    SSHLibrary.Get File    ${db_loc}${filename}    ${DbFileDir}     sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    [Return]     ${DbFileDir}${filename}
fetch capture time
    [Arguments]      ${dbfile}    ${tablename}
    ${timelist}=    fetch_cap_times_list        ${dbfile}    ${tablename}   
    ${cap_time}=    fetch_cap_time      ${timelist} 
    [Return]     ${cap_time} 
Check ram db exist
    [Arguments]      ${filename}
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ${output}=    Execute Command    ls ${RamDbLoc} | grep ${filename}      sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Should Be Equal    ${filename}     ${output}
Check rom db exist
    [Arguments]      ${filename}
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ${output}=    Execute Command    ls ${RomDbLoc} | grep ${filename}      sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Should Be Equal    ${filename}     ${output}

check custom db exist
    [Arguments]      ${filename}    ${fileath}
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ${output}=    Execute Command    ls ${fileath} | grep ${filename}      sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Should Be Equal    ${filename}     ${output}

Wait Until instant Second of a Minute
    [Arguments]      ${strt_sec}
    ${time}    Get Time     
    ${current_time} =    Convert To Integer    ${time.split(":")[2]}
    IF    ${current_time} <= ${strt_sec}
        ${time_to_wait} =    Evaluate    ${strt_sec} - ${current_time}
    ELSE 
        ${time_to_wait}=    Evaluate    ${60} - ${current_time}
        ${time_to_wait}=    Evaluate    ${time_to_wait} + ${strt_sec}
    END
    Sleep    ${time_to_wait}

Detect Sudo Command Privilege 
    ${ret}=     SSHLibrary.Execute Command     command -v sudo &> /dev/null && echo "True" || echo "False"
    [Return]     ${ret}

