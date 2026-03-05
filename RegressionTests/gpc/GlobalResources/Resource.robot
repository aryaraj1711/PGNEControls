*** Settings ***
Library             ../../Libs/DCCP_Connectivity/DccpConnectivity.py
Library             ../../Libs/DCCP_Connectivity/Utils.py
Library             ../../Libs/DCCP_Connectivity/server.py
Library             ../../Libs/Config_Gen/bundleConfig.py
Library             ../../Libs/Config_Gen/xmlConfigGen.py
Library             ../../Libs/Utils/modifyXml.py
Library             SSHLibrary  10 seconds
Library             Process
Library             XML
Resource            ${CURDIR}../../../fs/GlobalResources/Setup.robot

*** Variables ***
${FilesPath}        ${CURDIR}/../Files/
${TestFilesPkgDir}        ${CURDIR}/../TestFiles/${PKG_TYPE}
${TestFilesCommonDir}        ${CURDIR}/../TestFiles/common
${ethname}              enp0s3
${LibsDir}              ${CURDIR}/../../Libs
${noIP_Username}     madhukrishna.menon@kalkitech.net
${noIP_Password}     kalki123
${noIP_BaseURL}      http://${noIP_Username}:${noIP_Password}@dynupdate.no-ip.com
${noIP_URI}          /nic/update

*** Keywords ***
Make Config Bundle
    [Arguments]    ${abspathToConfigFile}    ${bundlename}=ConfigWrapper.tar.gz
    ${location}=    generate_bundle    ${abspathToConfigFile}    ${bundlename}
    [Return]    ${location}

Put config in Bundle
    [Arguments]    ${config_path}    ${bundle_path}    ${bundlename}=ConfigWrapper.tar.gz
    OS.Create Directory    ${TestFilesCommonDir}/bundlingFolder
    OS.Empty Directory    ${TestFilesCommonDir}/bundlingFolder/
    OS.Create Directory    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle
    extract_tarfile    ${bundle_path}/${bundlename}    ${TestFilesCommonDir}/bundlingFolder/
    extract_tarfile    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle.tar.gz    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle
    OS.Remove File    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle.tar.gz
    OS.Copy File    ${config_path}    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/Config.xml
    ${config_hash}=    getfileHash    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/Config.xml
    ${out}=    Convert To String    ${config_hash}
    log    ${out}
    ${Manifest}=    Parse XML    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/Manifest.xml
    ${config_file_elem}=    Get Elements    ${Manifest}    ./Configuration/Entries[@type="CONF_FILE"]
    FOR    ${conf_file_node}    IN    @{config_file_elem}
        ${config_file_name}=    Get Element Text   ${conf_file_node}    File
        ${config_file_hash_elem}=    Get Element    ${conf_file_node}    Hash
        Run Keyword If    '${config_file_name}' == 'Config.xml'    Run keywords    Log Element    ${conf_file_node}
        ...   AND    Log Element    ${config_file_hash_elem}
        ...   AND    Set Element Text    ${config_file_hash_elem}    ${out}
        ...   AND    Exit For Loop
    END
    Save Xml    ${Manifest}    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/Manifest.xml

    make_tarfile    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/ConfigBundle.tar.gz    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle
    OS.Move File    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/ConfigBundle.tar.gz    ${TestFilesCommonDir}/bundlingFolder/
    OS.Remove Directory    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle    recursive=True
    ${ConfigBundle_hash}=    getfileHash    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle.tar.gz
    ${out}=    Convert To String    ${ConfigBundle_hash}
    log    ${out}
    ${Manifest}=    Parse XML    ${TestFilesCommonDir}/bundlingFolder/Manifest.xml
    ${ConfigBundle_hash_elem}=    Get Element    ${Manifest}    ./Properties/Content/Hash
    Log Element    ${ConfigBundle_hash_elem}
    Set Element Text    ${ConfigBundle_hash_elem}    ${out}
    Save Xml    ${Manifest}    ${TestFilesCommonDir}/bundlingFolder/Manifest.xml
    make_tarfile    ${TestFilesCommonDir}/bundlingFolder/ConfigWrapper.tar.gz    ${TestFilesCommonDir}/bundlingFolder/
    # OS.Move File    ${TestFilesCommonDir}/bundlingFolder/${bundlename}    ${bundle_path}
    [Return]    ${TestFilesCommonDir}/bundlingFolder/ConfigWrapper.tar.gz

Modify and Put config in Bundle
    [Arguments]    ${config_path}    ${certpath}    ${certname}    ${bundle_path}    ${bundlename}=ConfigWrapper.tar.gz
    OS.Empty Directory    ${TestFilesCommonDir}/bundlingFolder/
    OS.Create Directory    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle
    extract_tarfile    ${bundle_path}/${bundlename}    ${TestFilesCommonDir}/bundlingFolder/
    extract_tarfile    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle.tar.gz    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle
    OS.Remove File    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle.tar.gz
    OS.Copy File    ${config_path}    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/Config.xml
    ${config_hash}=    getfileHash    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/Config.xml
    ${out}=    Convert To String    ${config_hash}
    log    ${out}
    ${Manifest}=    Parse XML    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/Manifest.xml
    ${config_file_elem}=    Get Elements    ${Manifest}    ./Configuration/Entries[@type="CONF_FILE"]
    FOR    ${conf_file_node}    IN    @{config_file_elem}
        ${config_file_name}=    Get Element Text   ${conf_file_node}     File
        ${config_file_hash_elem}=    Get Element    ${conf_file_node}    Hash
        Run Keyword If    '${config_file_name}' == 'Config.xml'    Run keywords    Log Element    ${conf_file_node}
        ...   AND    Log Element    ${config_file_hash_elem}
        ...   AND    Set Element Text    ${config_file_hash_elem}    ${out}
        ...   AND    Exit For Loop
    END
    Save Xml    ${Manifest}    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/Manifest.xml

    OS.Copy File       ${certpath}/${certname}    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/${certname}
    ${config_hash}=    getfileHash    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/${certname}
    ${out}=    Convert To String    ${config_hash}
    log    ${out}
    ${Manifest}=    Parse XML    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/Manifest.xml
    ${config_file_elem}=    Get Elements    ${Manifest}    ./Configuration/Entries[@type="TRUST_LIST"]
    FOR    ${conf_file_node}    IN    @{config_file_elem}
        ${config_file_name}=         Get Element    ${conf_file_node}    File
        ${config_file_hash_elem}=    Get Element    ${conf_file_node}    Hash
        Set Element Text    ${config_file_name}         ${certname}
        Set Element Text    ${config_file_hash_elem}    ${out}
    END
    Save Xml    ${Manifest}    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/Manifest.xml

    make_tarfile    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/ConfigBundle.tar.gz    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle
    OS.Move File    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle/ConfigBundle.tar.gz    ${TestFilesCommonDir}/bundlingFolder/
    OS.Remove Directory    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle    recursive=True
    ${ConfigBundle_hash}=    getfileHash    ${TestFilesCommonDir}/bundlingFolder/ConfigBundle.tar.gz
    ${out}=    Convert To String    ${ConfigBundle_hash}
    log    ${out}
    ${Manifest}=    Parse XML    ${TestFilesCommonDir}/bundlingFolder/Manifest.xml
    ${ConfigBundle_hash_elem}=    Get Element    ${Manifest}    ./Properties/Content/Hash
    Log Element    ${ConfigBundle_hash_elem}
    Set Element Text    ${ConfigBundle_hash_elem}    ${out}
    Save Xml    ${Manifest}    ${TestFilesCommonDir}/bundlingFolder/Manifest.xml
    make_tarfile    ${TestFilesCommonDir}/bundlingFolder/ConfigWrapper.tar.gz    ${TestFilesCommonDir}/bundlingFolder/
    # OS.Move File    ${TestFilesCommonDir}/bundlingFolder/${bundlename}    ${bundle_path}
    [Return]    ${TestFilesCommonDir}/bundlingFolder/ConfigWrapper.tar.gz

COAP GET FILE
    [Arguments] ${cmdID}    ${arg2}
    ${retData}= GetCoAPFile     ${cmdID}    ${arg2}
    [Return]    ${retData}

COAP PUT FILE
    [Arguments] ${cmdID}    ${arg2}
    ${retData}= PutCoAPFile     ${cmdID}    ${arg2}
    [Return]    ${retData}

make bundle and download configuration
    [Arguments]    ${conf}
    ${bundlelocation}=     Make Config Bundle    ${conf}
    Download Configuration Bundle    ${bundlelocation}

Put config in Bundle and download configuration
    [Arguments]    ${config_path}    ${bundle_path}    ${bundlename}=ConfigWrapper.tar.gz
    ${bundle}=    Put config in Bundle    ${config_path}    ${bundle_path}    ${bundlename}
    Wait Until Keyword Succeeds    2x    2s    Download Configuration Bundle    ${bundle}

Modify and Put Config in Bundle and Download Configuration
    [Arguments]    ${config_path}    ${certpath}    ${certname}    ${bundle_path}    ${bundlename}=ConfigWrapper.tar.gz
    ${bundle}=    Modify and Put config in Bundle    ${config_path}    ${certpath}    ${certname}    ${bundle_path}    ${bundlename}
    OS.Copy File    ${bundle}    ${bundle_path}/test.tar.gz
    Wait Until Keyword Succeeds    2x    2s    Download Configuration Bundle    ${bundle}

Change Tag Value In Config
    [Arguments]    ${abspathToConfigFile}    ${tagName}    ${Value}    ${attr}=${None}    ${attrValue}=${None}    ${parent}=${None}    ${parentAttr}=${None}    ${parentAttrValue}=${None}
    OS.Copy File    ${abspathToConfigFile}    ${CURDIR}/../../Libs/Config_Gen/ConfigurationModification/Config.xml
    ${found}    ${location}=    putTagValue    ${tagName}    ${Value}    ${attr}    ${attrValue}    ${parent}    ${parentAttr}    ${parentAttrValue}
    [Return]    ${found}  ${location}

Change Tag Values in Config
    [Arguments]    ${abspathToConfigFile}    ${tagName}    ${Value}    ${attr}=${None}    ${attrValue}=${None}    ${parent}=${None}    ${parentAttr}=${None}    ${parentAttrValue}=${None}
    OS.Copy File    ${abspathToConfigFile}    ${CURDIR}/../../Libs/Config_Gen/ConfigurationModification/Config.xml
    ${found}    ${location}=    putTagValueForAllParents    ${tagName}    ${Value}    ${attr}    ${attrValue}    ${parent}    ${parentAttr}    ${parentAttrValue}
    [Return]    ${found}  ${location}


Change Tag Value In Config Without Attr
    [Arguments]    ${abspathToConfigFile}    ${tagName}    ${Value}    ${attr}=${None}    ${attrValue}=${None}    ${childparent}=${None}    ${parent}=${None}    ${parentAttr}=${None}    ${parentAttrValue}=${None}
    OS.Copy File    ${abspathToConfigFile}    ${CURDIR}/../../Libs/Config_Gen/ConfigurationModification/Config.xml
    ${found}    ${location}=    putTagValueWithoutAttr    ${tagName}    ${Value}    ${attr}    ${attrValue}    ${childparent}    ${parent}    ${parentAttr}    ${parentAttrValue}
    [Return]    ${found}  ${location}    
get Tag Value In Config
    [Arguments]    ${abspathToConfigFile}    ${tagName}   
    OS.Copy File    ${abspathToConfigFile}    ${CURDIR}/../../Libs/Config_Gen/ConfigurationModification/Config.xml
    ${val}=    getTagValue    ${tagName}   
    [Return]    ${val}

add Tag to xml
    [Arguments]    ${abspathToConfigFile}    ${newtag}    ${parent}    ${parentAttribs}=${None}    ${subparent}=${None}    ${subparentAttribs}=${None}    ${newvalue}=${None}    ${newTagattrib}=${None}
    ${parentAttribs}=    Run Keyword if    ${parentAttribs} is ${None}    BuiltIn.Create Dictionary
    ...    ELSE    Set Variable    ${parentAttribs}
    ${subparentAttribs}=    Run Keyword if    ${subparentAttribs} is ${None}    BuiltIn.Create Dictionary
    ...    ELSE    Set Variable    ${subparentAttribs}
    ${newTagattrib}=    Run Keyword if    ${newTagattrib} is ${None}    BuiltIn.Create Dictionary
    ...    ELSE    Set Variable    ${newTagattrib}
    OS.Copy File    ${abspathToConfigFile}    ${CURDIR}/../Libs/Config_Gen/ConfigurationModification/Config.xml
    ${found}    ${location}=    addTagToConfig    ${newtag}    ${parent}    ${parentAttribs}    ${subparent}    ${subparentAttribs}    ${newvalue}    ${newTagattrib}
    [Return]    ${found}  ${location}

Modify Configuration Wrapper
    [Documentation]    Modify Config.xml inside Configuration wrapper tar.gz and
    ...                re-create the bundle. Config.xml is modified based on
    ...                XML element tree rules and the new tag value passed.
    [Arguments]    ${src_config_wrapper}    ${dest_config_wrapper}    ${xml_path}    ${new_value}     ${ifacename}
    Log    ${src_config_wrapper} ${dest_config_wrapper} ${xml_path} ${new_value} ${ifacename}
    modify_xml_in_config_wrapper    ${src_config_wrapper}    ${dest_config_wrapper}    ${xml_path}    ${new_value}     ${ifacename}

Modify Multiple Tags in Configuration Wrapper
    [Documentation]    Modify multiple tasg Config.xml inside Configuration wrapper tar.gz and
    ...                re-create the bundle. Config.xml is modified based on
    ...                XML element tree rules and the new tag value passed.
    [Arguments]    ${src_config_wrapper}    ${dest_config_wrapper}    ${xmlpath_value_dict}        ${ifacename} 
    Log    ${src_config_wrapper} ${dest_config_wrapper} ${xmlpath_value_dict} ${ifacename}
    modify_multiple_tags_in_config_wrapper    ${src_config_wrapper}    ${dest_config_wrapper}    ${xmlpath_value_dict}    ${ifacename}

Set public DNS Hostname
    [Arguments]    ${Hostname}    ${hostIp}
    ${ret}=    get    ${noIP_BaseURL}    ${noIP_URI}    params=hostname=${Hostname}&myip=${hostIp}
    log    ${ret}
    ${ret} =     Decode Bytes To String    ${ret}    UTF-8
    Should Contain Any    ${ret}    nochg    good ${hostIp}

Get_Traff_Monitor_log_opcua_and_verify
    [Arguments]    ${channel}    ${IP_Addr}
    Return From Keyword If    ${Traff_Monitor}==False
    Sleep    2s
    ${log}=    RetrieveLog    ${IP_Addr}    ${channel}
    Log Many   Log for Channel ${channel} from Device with IP ${IP_Addr}: ${\n} ${log}
    Should Contain    ${log}    BadCertificateUntrusted

Get_Traff_Monitor_log_opcua_server_and_verify
    [Arguments]    ${channel}    ${IP_Addr}
    Return From Keyword If    ${Traff_Monitor}==False
    Sleep    2s
    ${log}=    RetrieveLog    ${IP_Addr}    ${channel}
    Log Many   Log for Channel ${channel} from Device with IP ${IP_Addr}: ${\n} ${log}
    Should Contain    ${log}    BadUserAccessDenied

Add Certificate Name to xml
    [Arguments]    ${configfilelocation}    ${certname}
    ${changed}    ${modifiedConfiglocation}=     Change Tag Value In Config    ${configfilelocation}    TrustedCertFile    ${certname}       
    Log Many      ${modifiedConfiglocation}
    Set suite variable    ${test_config_file}    ${modifiedConfiglocation}

fetch address sanitizer logs
    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}   0
    ${install_path}=    Execute command    cat /etc/SYNCConnect/SYNCConnectInit.csv | grep -oP '(?<=installpath,).*'    sudo=True    sudo_password=${PASSWORD}    return_stdout=True
    ${asan_logs}=       Execute command    find ${install_path}/lite/out -name "asan.log.*"    sudo=True    sudo_password=${PASSWORD}    return_stdout=True
    ${stdout_lines}=    Split to Lines     ${asan_logs}
    ${length}=    Get Length    ${stdout_lines}
    IF    ${length} != ${0}
        FOR    ${line}    IN    @{stdout_lines}
            ${rc}=    Execute command    chmod 666 ${line}    sudo=True    sudo_password=${PASSWORD}    return_rc=True    return_stdout=False
            Should Be Equal    ${rc}    ${0}
            ${filename}=    Replace String    ${line}    ${install_path}/lite/out/    ${EMPTY}
            SSHLibrary.Get File    ${line}    ${CURDIR}/../Files/${filename}    sudo=True    sudo_password=${PASSWORD}
            ${filecontents}=    OS.Get File   ${CURDIR}/../Files/${filename}
            Log Many    ${file_contents}
            ${rc}=    Execute command    rm -rf ${line}    sudo=True    sudo_password=${PASSWORD}    return_rc=True    return_stdout=False
            Should Be Equal    ${rc}    ${0}
            OS.Remove File    ${CURDIR}/../Files/${filename}
        END
        FAIL    Address Sanitizer Logs Found
    END

post teardown actions
    IF  ${ASAN}
        fetch address sanitizer logs    #use this as the last keyword of the post teardown actions
    END

Enable Mosquitto Broker Logging
    Set Test Variable    ${MOSQUITO_BROKER_LOG_ENA}     ${1}
    
Fetch Mosquitto Logs Remotely
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}       ${alias_external}    ${EXT_DEV_PORT}
    ${mosquitto_logs}=    Execute command    tail -n 100 /var/log/mosquitto/mosquitto.log    sudo=True    sudo_password=${PASSWORD}    return_stdout=True
    Log    ${mosquitto_logs}
    
Fetch Mosquitto Logs If Test Failed
    Run Keyword If Test Failed    Fetch Mosquitto Logs Remotely
    
delete communication logs
    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}   0
    ${install_path}=    Execute command    cat /etc/SYNCConnect/SYNCConnectInit.csv | grep -oP '(?<=logpath,).*'    sudo=True    sudo_password=${PASSWORD}    return_stdout=True
    ${asan_logs}=       Execute command    find ${install_path}/ -name "communication.log*"    sudo=True    sudo_password=${PASSWORD}    return_stdout=True
    ${stdout_lines}=    Split to Lines     ${asan_logs}
    ${length}=    Get Length    ${stdout_lines}
    IF    ${length} != ${0}
        ${rc}=    Execute command    rm -rf ${install_path}/communication.log*    sudo=True    sudo_password=${PASSWORD}    return_rc=True    return_stdout=False
        Should Be Equal    ${rc}    ${0}
    END

Pull and tag docker image from repo
    [Arguments]    ${tag_name}
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}       ${alias_external}    ${EXT_DEV_PORT}
    Execute command    docker pull 192.168.100.217:5000/${tag_name}    sudo=True    sudo_password=${EXT_DEV_PASSWORD}
    Execute command    docker tag 192.168.100.217:5000/${tag_name} ${tag_name}    sudo=True    sudo_password=${EXT_DEV_PASSWORD}

Verify Port State in Proc for Docker
    [Arguments]    ${port_number}    ${state}    ${container_name}    ${sock_type}=TCP
    Open Connection And Log In     ${EXT_DEV_IP}    ${EXT_DEV_USERNAME}    ${EXT_DEV_PASSWORD}     ${alias_external}
    IF    '${state}' == 'LISTEN' and '${sock_type}' == 'TCP'
           ${ret}=    Execute command    docker exec ${container_name} cat /proc/net/tcp | awk '$4 == "0A" {print substr($2, 9)}'    return_stdout=true
    END
    IF    '${state}' == 'LISTEN' and '${sock_type}' == 'TCP6'
           ${ret}=    Execute command    docker exec ${container_name} cat /proc/net/tcp6 | awk '$4 == "0A" {print substr($2, 9)}'    return_stdout=true
    END
    ${port_hex}=    Evaluate    hex(${port_number})[2:].upper()
    Should Contain    ${ret}    ${port_hex}