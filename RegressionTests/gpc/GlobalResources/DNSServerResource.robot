*** Settings ***
Library                 JSONLibrary
Library                 RequestsLibrary
Library                 SSHLibrary
Library                 ../../Libs/Custom_Requests.py
Library                 String
Resource                ../../fs/GlobalResources/Resource.robot
Resource                Resource.robot

*** Variables ***
${dns_server_image_name}                 dns-server-docker:V1
${dns_server_ip}                         ${DEV_IP}
${dns_server_username}                   ${USERNAME}
${dns_server_PWD}                        ${PASSWORD}
${dns_server_name}                       dns-server-docker
${restport_dnsserver}                    9090
${dns_server_sudo}                       true
${resolvConfFile}                        /etc/resolv.conf
${alias_subnet_range}                    ${38}
${NConnections}                          ${1}
${sudo_cmd}                              True

*** Keywords ***

Pull and tag docker image in the test device
    [Arguments]    ${tag_name}
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}       ${PORT}
    Execute command    docker pull 192.168.100.217:5000/${tag_name}    sudo=True    sudo_password=${PASSWORD}
    Execute command    docker tag 192.168.100.217:5000/${tag_name} ${tag_name}    sudo=True    sudo_password=${PASSWORD}

Verify Port State in Proc for Docker in test device
    [Arguments]    ${port_number}    ${state}    ${container_name}    ${sock_type}=TCP
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    IF    '${state}' == 'LISTEN' and '${sock_type}' == 'TCP'
           ${ret}=    Execute command    docker exec ${container_name} cat /proc/net/tcp | awk '$4 == "0A" {print substr($2, 9)}'    return_stdout=true    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    END
    IF    '${state}' == 'LISTEN' and '${sock_type}' == 'TCP6'
           ${ret}=    Execute command    docker exec ${container_name} cat /proc/net/tcp6 | awk '$4 == "0A" {print substr($2, 9)}'    return_stdout=true    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    END
    ${port_hex}=    Evaluate    hex(${port_number})[2:].upper()
    Should Contain    ${ret}    ${port_hex}

Start DNS Server Simulator
    [Arguments]    ${restport_dnsserver}=${9090}     ${dns_server_name}=dns-server-docker
    Stop DNS Server simulator
    Open Connection And Log In    ${dns_server_ip}    ${dns_server_username}    ${dns_server_PWD}
    Execute command    docker run -d --name ${dns_server_name} --network host ${dns_server_image_name} -p ${restport_dnsserver}    sudo=${dns_server_sudo}    sudo_password=${dns_server_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker in test device    ${restport_dnsserver}    LISTEN    ${dns_server_name}   TCP6

Stop DNS Server simulator
    Open Connection And Log In    ${dns_server_ip}    ${dns_server_username}    ${dns_server_PWD}
    ${container_id}=   Execute command    docker ps -a | grep ${dns_server_name} | awk '{print $1}'    return_stdout=true    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Execute command    docker kill ${container_id}    sudo=${dns_server_sudo}    sudo_password=${dns_server_PWD}
    Execute command    docker container rm -f ${container_id}     sudo=${dns_server_sudo}    sudo_password=${dns_server_PWD}

Enable and Start systemd-resolved
    # Keyword to unmask, start and enable systemd-resolved, and verify that it is active
    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${PORT}
    Execute Command    systemctl unmask systemd-resolved    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Execute Command    systemctl enable systemd-resolved    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Execute Command    systemctl start systemd-resolved    sudo=${sudo_cmd}    sudo_password=${PASSWORD}

    # Check status of systemd-resolved
    ${status} =    Execute Command    systemctl is-active systemd-resolved    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    systemd-resolved status: ${status}    
    Should Be Equal As Strings    ${status}    active    msg=systemd-resolved is not active!
    Log    systemd-resolved is successfully running!

Stop and disable systemd-resolved          
    # Keyword to stop, disable and mask systemd-resolved, and verify that it is inactive
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}       ${PORT}
    Execute Command    systemctl stop systemd-resolved    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Execute Command    systemctl disable systemd-resolved    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Execute Command    systemctl mask systemd-resolved    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    
    # Check if systemd-resolved is inactive
    ${status} =    Execute Command    systemctl is-active systemd-resolved    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    systemd-resolved status: ${status}
    Should Be Equal As Strings    ${status}    inactive    msg=systemd-resolved is still active!
    Log    systemd-resolved has been successfully stopped and disabled!

Add custom DNS server as a nameserver
    # Backs up the current resolv.conf and modifies the existing nameserver. Verifies that the DNS entry has been correctly added.
    [Arguments]    ${DNS_server_ip}=127.0.0.1
    # Backup the original resolv.conf
    Execute Command    cp ${resolvConfFile} ${resolvConfFile}.bak    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    # Changing the existing nameserver to the custom DNS Server
    Execute Command    sed -i 's/^nameserver.*/nameserver ${DNS_server_ip}/' ${resolvConfFile}    sudo=${sudo_cmd}    sudo_password=${PASSWORD}

    # Verify the change
    ${output} =    Execute Command    cat ${resolvConfFile}    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${output}
    Should Contain    ${output}    nameserver ${DNS_server_ip}    msg=the nameserver modification has failed
    Log     Modified the existing nameserver in ${resolvConfFile} to "nameserver ${DNS_server_ip}".

Restore default nameserver
    # Restores the original DNS configuration in /etc/resolv.conf from the backup.
    Execute Command    mv ${resolvConfFile}.bak ${resolvConfFile}    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    # Verify that the restoration is successful
    ${output} =    Execute Command    cat ${resolvConfFile}    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    Log    ${output}
    # Check if it contains the expected default nameserver
    Should Contain    ${output}    nameserver 127.0.0.53

Update the DNS resolution in the custom DNS server
    [Arguments]    ${Domain_Name}=ieeeserver.com    ${Resolved_IP}=${EXT_DEV_IP}     ${DNS_Server_IP}=${DEV_IP}
    &{headers}=        Create Dictionary    Content-Type=application/json
    ${config_json}=    Catenate
    ...                {
    ...                    "domain":"${Domain_Name}",
    ...                    "ip":"${Resolved_IP}"
    ...                }

    ${config_json}=    Convert String to JSON    ${config_json}
    ${response}=       Post To Url    http://${DNS_Server_IP}:${restport_dnsserver}   /update    json=${config_json}    headers=${headers}

    Log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]  ${response}

setting up N alias-ip for device
    ${tmp}=    Set Variable    ${alias_subnet_range}
    ${alias_IPs}=    Create list
    FOR    ${i}    IN RANGE    ${NConnections}
        ${tmp1}=    Evaluate    ${tmp}+${i}
        Append to list    ${alias_IPs}   192.168.${tmp1}.50
        Add alias ip    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${DEV_PORT}    main    ${sudo_cmd}    192.168.${tmp1}.50    ${i}
    END
    Set test variable    ${aliasips_device}    ${alias_IPs}

setting up N alias-ip for simulator
    ${tmp}=    Set Variable    ${alias_subnet_range}
    ${alias_IPs}=    Create list
    FOR    ${i}    IN RANGE    ${NConnections}
         ${tmp1}=    Evaluate    ${tmp}+${i}
        Append to list    ${alias_IPs}   192.168.${tmp1}.51
        Add alias ip    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    ${EXT_DEV_PORT}    external    ${sudo_cmd}    192.168.${tmp1}.51    ${i}
    END
    Set test variable    ${aliasips_simulator}    ${alias_IPs}

remove N alias-ip for device
    FOR    ${i}    IN RANGE    ${NConnections}
        Remove alias ip    ${DEV_IP}    ${USERNAME}    ${PASSWORD}    ${DEV_PORT}    main    ${sudo_cmd}    ${i}
    END

remove N alias-ip for simulator
    FOR    ${i}    IN RANGE    ${NConnections}
        Remove alias ip    ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}    ${EXT_DEV_PORT}    external    ${sudo_cmd}    ${i}
    END
