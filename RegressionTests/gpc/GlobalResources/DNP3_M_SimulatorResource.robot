*** Settings ***
Library                 JSONLibrary
Library                 RequestsLibrary
Resource                ../../fs/GlobalResources/Resource.robot
Resource                Resource.robot
Library                 ../../Libs/Custom_Requests.py

*** Variables ***
${DNP3_M_FilesDir}                  ${TestFilesCommonDir}/DNP3
${DNP3_M_Simulator_sudo}            true
${DNP3_M_Simulator_ip}              ${EXT_DEV_IP}
${DNP3_M_Simulator_username}        ${EXT_DEV_USERNAME}
${DNP3_M_Simulator_PWD}             ${EXT_DEV_PASSWORD}
${DNP3_M_Simulator_Port}            ${EXT_DEV_PORT}
${DNP3_M_SimPath}                   /home/${DNP3_M_simulator_username}/dnp3master
${DNP3_M_Simulator_Dir}             ${LibsDir}/DNP3/Master/docker-build
${resportdnp3m}                     8989
${DNP3M_SIM_image_name}             dnp3-master-docker:V1
${DNP3M_SIM_name}                   dnp3-master-docker

*** Keywords ***
stop DNP3M simulator
    Open Connection And Log In    ${DNP3_M_Simulator_ip}    ${DNP3_M_Simulator_username}    ${DNP3_M_Simulator_PWD}   ${alias_external}
    ${container_id}=   Execute command    docker ps -a | grep ${DNP3M_SIM_name} | awk '{print $1}'    return_stdout=true 
    Execute command    docker kill ${container_id}    sudo=${DNP3_M_Simulator_sudo}    sudo_password=${DNP3_M_Simulator_PWD}
    Execute command    docker container rm -f ${container_id}     sudo=${DNP3_M_Simulator_sudo}    sudo_password=${DNP3_M_Simulator_PWD}

start DNP3M simulator
    stop DNP3M simulator
    Open Connection And Log In    ${DNP3_M_Simulator_ip}    ${DNP3_M_Simulator_username}    ${DNP3_M_Simulator_PWD}   ${alias_external}
    Execute command    docker run -d --name ${DNP3M_SIM_name} -p ${resportdnp3m}:${resportdnp3m} ${DNP3M_SIM_image_name} ${resportdnp3m}    sudo=${DNP3_M_Simulator_sudo}    sudo_password=${DNP3_M_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${resportdnp3m}    LISTEN    ${DNP3M_SIM_name}

configure DNP3M 
    [arguments]    ${ip_addr}            ${port_num}    
    ...            ${source}=1           ${destination}=4    
    ...            ${class0}=0           ${class1}=0    
    ...            ${class2}=0           ${class3}=0   
    ...            ${class0123}=0        ${enable_unsol}=0    
    ...            ${disable_unsol}=0    ${integrity}=0
    &{headers}=        Create Dictionary    Content-Type=application/json
    ${config_json}=    Catenate
    ...                {
    ...                    "ip_addr":"${ip_addr}",
    ...                    "port_num":${port_num},
    ...                    "source":${source},
    ...                    "destination":${destination},
    ...                    "class_0_poll":${class0},
    ...                    "class_1_poll":${class1},
    ...                    "class_2_poll":${class2},
    ...                    "class_3_poll":${class3},
    ...                    "class_0123_poll":${class0123},
    ...                    "enable_unsol":${enable_unsol},
    ...                    "disable_unsol":${disable_unsol},
    ...                    "integrity":${integrity}
    ...                }
    ${config_json}=    Convert String to JSON    ${config_json}
    ${response}=       Wait Until Keyword Succeeds    20x    1s    Post To Url    http://${DNP3_M_Simulator_ip}:${resportdnp3m}    /config    json=${config_json}    headers=${headers}    

DNP3M connect
    ${response}=       Post To Url    http://${DNP3_M_Simulator_ip}:${resportdnp3m}   /connect

DNP3M disconnect
    ${response}=       Post To Url    http://${DNP3_M_Simulator_ip}:${resportdnp3m}   /disconnect

DNP3M Class0123 poll
    &{headers}=        Create Dictionary    Content-Type=application/json    
    ${config_json}=    Convert String to JSON    {"function":"class_0123_poll"}    
    ${response}=       Post To Url    http://${DNP3_M_Simulator_ip}:${resportdnp3m}   /functions    json=${config_json}    headers=${headers}

DNP3M Class0 poll
    &{headers}=        Create Dictionary    Content-Type=application/json    
    ${config_json}=    Convert String to JSON    {"function":"class_0_poll"}
    ${response}=       Post To Url    http://${DNP3_M_Simulator_ip}:${resportdnp3m}   /functions    json=${config_json}    headers=${headers}

DNP3M Class1 poll
    &{headers}=        Create Dictionary    Content-Type=application/json    
    ${config_json}=    Convert String to JSON    {"function":"class_1_poll"}
    ${response}=       Post To Url    http://${DNP3_M_Simulator_ip}:${resportdnp3m}   /functions    json=${config_json}    headers=${headers}

DNP3M Class2 poll
    &{headers}=        Create Dictionary    Content-Type=application/json    
    ${config_json}=    Convert String to JSON    {"function":"class_2_poll"}
    ${response}=       Post To Url    http://${DNP3_M_Simulator_ip}:${resportdnp3m}   /functions    json=${config_json}    headers=${headers}

DNP3M Class3 poll
    &{headers}=        Create Dictionary    Content-Type=application/json    
    ${config_json}=    Convert String to JSON    {"function":"class_3_poll"}
    ${response}=       Post To Url    http://${DNP3_M_Simulator_ip}:${resportdnp3m}   /functions    json=${config_json}    headers=${headers}

DNP3M EnableUnsol poll
    &{headers}=        Create Dictionary    Content-Type=application/json    
    ${config_json}=    Convert String to JSON    {"function":"enable_unsol"}
    ${response}=       Post To Url    http://${DNP3_M_Simulator_ip}:${resportdnp3m}   /functions    json=${config_json}    headers=${headers}

DNP3M DisableUnsol poll
    &{headers}=        Create Dictionary    Content-Type=application/json    
    ${config_json}=    Convert String to JSON    {"function":"disable_unsol"}
    ${response}=       Post To Url    http://${DNP3_M_Simulator_ip}:${resportdnp3m}   /functions    json=${config_json}    headers=${headers}    

DNP3M read value from DNP3M simulator
	[arguments]        ${pointtype}    ${index}
    &{headers}=        Create Dictionary    Content-Type=application/json
    ${config_json}=    Convert String to JSON    {"type":"${pointtype}","index":${index}}
    ${response}=       Get From Url    http://${DNP3_M_Simulator_ip}:${resportdnp3m}   /getdata     json=${config_json}    headers=${headers}
	[return]           ${response}

DNP3M Execute Command
    [arguments]        ${cmd_type}     ${address}    ${variation}    ${value}
    &{headers}=        Create Dictionary    Content-Type=application/json
    Log     {"type":"${cmd_type}","address":${address},"variation":"${variation}"","value":${value}}
    ${config_json}=    Convert String to JSON    {"type":"${cmd_type}","address":${address},"variation":"${variation}","value":${value}}
    ${response}=       Post To Url    http://${DNP3_M_Simulator_ip}:${resportdnp3m}   /commands     json=${config_json}    headers=${headers}

DNP3M Fetch Command Response
    [arguments]        ${index}
    &{headers}=        Create Dictionary    Content-Type=application/json
    ${config_json}=    Convert String to JSON    {}
    ${response}=       Get From Url    http://${DNP3_M_Simulator_ip}:${resportdnp3m}   /command_status     json=${config_json}    headers=${headers}
	[return]           ${response}
