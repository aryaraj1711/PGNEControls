*** Settings ***
Resource          ../../GlobalResources/Resource.robot
Suite Setup       Install and License Syncconnect

Test Setup        Run Keywords    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Check whether firmware is running
Test Teardown     Check for Memory Leak
Suite Teardown    Close All Connections

*** Variables ***
${DEV_IP}         192.168.100.134
${PORT}           5683
${USERNAME}       nandana
${PASSWORD}       kalki
# SNMP_Robot.ecc is loaded and external 104 simulator database MeasuredValue(N) address 500 value is 25

*** Test Cases ***
CreateSourceFolder
    [Tags]    protocol_filetransfer_master    
    ${message1}=    Put File    ${CURDIR}/../../Files/FileTransferMasterBundle.tar.gz    destination=/home/${USERNAME}
    ${message1}=    Put File    ${CURDIR}/../../Files/client.key    destination=/home/${USERNAME}
    Sleep    2s
    ${output}=    Execute Command    docker exec syncconnectdocker_syncconnect_1 mkdir /root/test1    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    ${output}=    Execute Command    docker cp /home/${USERNAME}/FileTransferMasterBundle.tar.gz syncconnectdocker_syncconnect_1:/root/test1/FileTransferMasterBundle.tar.gz    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    ${output}=    Execute Command    docker cp /home/${USERNAME}/client.key syncconnectdocker_syncconnect_1:/root/test1/client.key    sudo=${sudo_cmd}    sudo_password=${PASSWORD}

UploadDirectory
    [Tags]    protocol_filetransfer_master  
    #[Setup]    DCCP Connect    ${DEV_IP}    ${PORT}
    #${msg}=    PutCoAPFile    1    ${CURDIR}/../../Files/UploadDirectory_configBundle.tar.gz
    #Log    Message value is ${msg}
    #Sleep    5s
    #Should Be Equal    ${msg}[RC]    ${0}
    #&{msg}=    Post Data    104
    Sleep    80s
    File Should Exist    /home/${USERNAME}/Dir1/FileTransferMasterBundle.tar.gz
    Close All Connections
    [Teardown]    DCCP Disconnect

UploadFile
    [Tags]    protocol_filetransfer_master    
    Download and Apply Configuration    UploadFile_configBundle.tar.gz
    Sleep    80s
    File Should Exist    /home/${USERNAME}/Dir1/FileTransferMasterBundle_copied.tar.gz
    [Teardown]    DCCP Disconnect

UploadExtension
    [Tags]    protocol_filetransfer_master    
    Download and Apply Configuration    /UploadExtension_configBundle.tar.gz
    Sleep    80s
    File Should Exist    /home/${USERNAME}/Dir1/client.key
    [Teardown]    DCCP Disconnect

UploadDataPush
    [Tags]    protocol_filetransfer_master    
    Download and Apply Configuration    UploadDataPush_configBundle.tar.gz

    Sleep    80s
    File Should Exist    /home/${USERNAME}/DCU_2/data.db
    File Should Exist    /home/${USERNAME}/DCU_2/gpc.db
    [Teardown]    DCCP Disconnect

DownloadFile
    [Tags]    protocol_filetransfer_master   
    Download and Apply Configuration    DownloadFile_configBundle_old.tar.gz
    Sleep    80s
    ${output}=    Execute Command    docker cp syncconnectdocker_syncconnect_1:/root/test1/data1.db /home/${USERNAME}/Dir1/data1_copy.db    sudo=${sudo_cmd}    sudo_password=${PASSWORD}
    File Should Exist    /home/${USERNAME}/data1_copy.db
    [Teardown]    DCCP Disconnect
