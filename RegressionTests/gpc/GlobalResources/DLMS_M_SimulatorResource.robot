*** Settings ***
Library                 JSONLibrary
Library                 RequestsLibrary
Resource                ../../fs/GlobalResources/Resource.robot
Resource                Resource.robot
Library                 ../../Libs/Custom_Requests.py

*** Variables ***
${DLMS_M_FilesDir}                   ${TestFilesCommonDir}/DLMS
${DLMS_M_Simulator_sudo}            true
${DLMS_M_Simbinary}                 dlmsmastersim.tar.gz
${DLMS_M_Simulator_ip}              ${EXT_DEV_IP}
${DLMS_M_Simulator_username}        ${EXT_DEV_USERNAME}
${DLMS_M_Simulator_PWD}             ${EXT_DEV_PASSWORD}
${DLMS_M_Simulator_Port}            ${EXT_DEV_PORT}
${DLMS_M_SimPath}                   /home/${DLMS_M_simulator_username}/dlmsmaster
${DLMS_M_Simulator_Dir}             ${LibsDir}/DLMS/Master/docker
${resportDLMSm}                     10000
${DLMSDocker}                       dlmsmastersim:V1
${DLMSDocker_Name}                  dlmsmastersim
${DIP}                              ${DEV_IP}
${DUSR}                             ${USERNAME}
${DPWD}                             ${PASSWORD}
*** Keywords ***

Transfer DLMSM simulator file to external device
    Open Connection And Log In    ${DLMS_M_Simulator_ip}    ${DLMS_M_Simulator_username}    ${DLMS_M_Simulator_PWD}   ${alias_external}
    Log to console    Setting up DLMS simulator....and putting tar file to needed directory if needed 
    ${ret1}    ${output1}=    OS.Run And Return Rc And Output    sha1sum ${DLMS_M_Simulator_Dir}/${DLMS_M_Simbinary} | awk '{ print $1 }'
    ${ret2}=    Execute command    sha1sum ${DLMS_M_SimPath}/${DLMS_M_Simbinary} | awk '{ print $1 }'    sudo=${DLMS_M_Simulator_sudo}    sudo_password=${DLMS_M_Simulator_PWD}    return_stdout=True    return_rc=True    return_stderr=True
    Run keyword Unless    ${ret1}==${0} and ${ret2}[2]==${0} and '${output1}'=='${ret2}[0]'    Run keyword        Put File    ${DLMS_M_Simulator_Dir}/${DLMS_M_Simbinary}    ${DLMS_M_SimPath}/${DLMS_M_Simbinary}  
      
Remove DLMSM simulator file from external device
    Open Connection And Log In    ${DLMS_M_Simulator_ip}    ${DLMS_M_Simulator_username}    ${DLMS_M_Simulator_PWD}    ${alias_external}
    Execute command    rm -r ${DLMS_M_SimPath}    sudo=${DLMS_M_Simulator_sudo}    sudo_password=${DLMS_M_Simulator_PWD}

stop DLMSM simulator
    Open Connection And Log In    ${DLMS_M_Simulator_ip}    ${DLMS_M_Simulator_username}    ${DLMS_M_Simulator_PWD}    ${alias_external}
    ${container_id}=    Execute command    docker ps | grep ${DLMSDocker} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    sudo=${DLMS_M_Simulator_sudo}    sudo_password=${DLMS_M_Simulator_PWD}
    Execute command    docker container rm ${container_id}     sudo=${DLMS_M_Simulator_sudo}    sudo_password=${DLMS_M_Simulator_PWD}

start DLMSM simulator
    Open Connection And Log In    ${DIP}    ${DUSR}    ${DPWD}    ${alias_external}
    stop DLMSM simulator
    Execute command    docker run -d --rm --name ${DLMSDocker_Name} -p 10000:10000 ${DLMSDocker} -h ${DIP} -p ${4059} -c 16 -s 1 -r ln -i WRAPPER -t Verbose    sudo=${DLMS_M_Simulator_sudo}    sudo_password=${DLMS_M_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${resportDLMSm}    LISTEN    ${DLMSDocker_Name}

DLMSM read value from DLMSM simulator
	[arguments]    ${ic}    ${obis}    ${attindex}
    ${response}=    Get From Url    http://${DLMS_M_Simulator_ip}:${resportDLMSm}    /api/getData?ic=${ic}&obis=${obis}&attributeindex=${attindex}        
    ${value}=    Convert To Integer      ${response.content}
	[return]    ${value}
DLMSM write value through DLMSM simulator
	[arguments]    ${ic}    ${obis}    ${attindex}    ${value}
    ${response}=    Post To Url   http://${DLMS_M_Simulator_ip}:${resportDLMSm}    /api/commands?ic=${ic}&obis=${obis}&attributeindex=${attindex}&value=${value}     
	[return]    ${response}
# configure DLMSM 
#     [arguments]    ${Dip}    ${Dport}
# 	create session    session    http://${DLMS_M_Simulator_ip}:${resportDLMSm}
# 	${response}=    POST on session    session    url=/api/setup?Ipadd=${Dip}&Portnum=${Dport}&Destination=4&Class0Poll=1&Class1Poll=1&Class2Poll=2&Class3Poll=3&Class0123Poll=4     data=None


# configure DLMSM event
#     [arguments]    ${Dip}    ${Dport}
# 	create session    session    http://${DLMS_M_Simulator_ip}:${resportDLMSm}
# 	${response}=    POST on session    session    url=/api/setup?Ipadd=${Dip}&Portnum=${Dport}&Destination=4&Class0Poll=0&Class1Poll=0&Class2Poll=0&Class3Poll=0&Class0123Poll=0     data=None


# DLMSM connect
#     create session    session    http://${DLMS_M_Simulator_ip}:${resportDLMSm}
#     ${response}=    GET on session    session   url=/api/masterFunctions?function=Connect
# DLMSM diconnect
#     create session    session    http://${DLMS_M_Simulator_ip}:${resportDLMSm}
#     ${response}=    GET on session    session   url=/api/masterFunctions?function=Disconnect        

# DLMSM ClockSync
#     create session    session    http://${DLMS_M_Simulator_ip}:${resportDLMSm}
#     ${response}=    GET on session    session   url=/api/masterFunctions?function=ClockSync

# DLMSM Class0123 poll
#     create session    session    http://${DLMS_M_Simulator_ip}:${resportDLMSm}
#     ${response}=    GET on session    session   url=/api/masterFunctions?function=Class0123

# DLMSM Class0 poll
#     create session    session    http://${DLMS_M_Simulator_ip}:${resportDLMSm}
#     ${response}=    GET on session    session   url=/api/masterFunctions?function=Class0

# DLMSM Class1 poll
#     create session    session    http://${DLMS_M_Simulator_ip}:${resportDLMSm}
#     ${response}=    GET on session    session   url=/api/masterFunctions?function=Class1

# DLMSM Class2 poll
#     create session    session    http://${DLMS_M_Simulator_ip}:${resportDLMSm}
#     ${response}=    GET on session    session   url=/api/masterFunctions?function=Class2

# DLMSM Class3 poll
#     create session    session    http://${DLMS_M_Simulator_ip}:${resportDLMSm}
#     ${response}=    GET on session    session   url=/api/masterFunctions?function=Class3

# DLMSM EnableUnsol poll
#     create session    session    http://${DLMS_M_Simulator_ip}:${resportDLMSm}
#     ${response}=    GET on session    session   url=/api/masterFunctions?function=EnableUnsol    



# DLMSM write command 
#     [arguments]    ${startaddress}    ${Value}    ${objType}    ${isSelect}    ${varType}
#     create session    session    http://${DLMS_M_Simulator_ip}:${resportDLMSm}
#     ${response}=    GET on session    session    url=/api/commands?startaddress=${startaddress}&Value=${Value}&objType=${objType}&isSelect=${isSelect}&varType=${varType}  
