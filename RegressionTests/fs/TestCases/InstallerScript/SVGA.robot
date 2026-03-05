*** Settings ***
Resource          ${CURDIR}/../../GlobalResources/Resource.robot
Library           Collections
Suite Setup       Test Preconditions
Suite Teardown    Close Connection

*** Variables ***
${ROOT_DIR}       ${CURDIR}/../../../

*** Keywords ***

Test Preconditions
    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    device_port=${DEV_PORT}
    Install And Run Boxer
    Install SyncConnect Image
    Install HMAC binary

Install SyncConnect Image
    Put File    ${ROOT_DIR}/fs/Files/SVGA/SyncConnectDocker.tar.gz    /home/${USERNAME}/
    Execute Command     rm -rf SyncConnectDocker; tar -xvf SyncConnectDocker.tar.gz
    ${stdout}=    Execute Command     cd SyncConnectDocker; ./build.sh;
    Log Many    ${stdout}
    Should Contain    ${stdout}    Successfully tagged sync-connect:latest

Check Boxer Running
    Check whether process port listening    boxer    6789

Install And Run Boxer
    Log    Installing Boxer
    Put File    ${ROOT_DIR}/fs/Files/SVGA/boxer.tar.gz    /home/${USERNAME}/
    Execute Command     rm -rf boxer; tar -xvf boxer.tar.gz
    Start command    killall boxer; cd boxer; ./boxer start &
    Wait until keyword succeeds    3x     1s    Check Boxer Running

Install HMAC binary
    Execute Command     apt-get install -y libgcrypt20-dev    sudo=True    sudo_password=${PASSWORD}

Convert To Json Object
    [Arguments]    ${stdout}
    ${json}=    evaluate    json.loads('''${stdout}''')    json
    [Return]   ${json}

Save Process Pids
    ${stdout}=  Execute Command     docker exec ${CID} pidof dccp
    Log    ${stdout}
    Set Suite Variable   ${DCCP_PID}    ${stdout}
    ${stdout}=  Execute Command     docker exec ${CID} pidof sgl.hex
    Log    ${stdout}
    Set Suite Variable   ${GPC_PID}    ${stdout}
    ${stdout}=  Execute Command     docker exec ${CID} pidof pipeApp
    Log    ${stdout}
    Set Suite Variable   ${PIPEAPP_PID}    ${stdout}

Check Process Pids Has Changed
    ${stdout}=  Execute Command     docker exec ${CID} pidof dccp
    Log   DCCP old: ${DCCP_PID}, new: ${stdout}
    Should Not Be Equal    ${DCCP_PID}    ${stdout}
    ${stdout}=  Execute Command     docker exec ${CID} pidof sgl.hex
    Log   GPC old: ${GPC_PID}, new: ${stdout}
    Should Not Be Equal    ${GPC_PID}    ${stdout}
    ${stdout}=  Execute Command     docker exec ${CID} pidof pipeApp
    Log   pipeApp old: ${PIPEAPP_PID}, new: ${stdout}
    Should Not Be Equal    ${PIPEAPP_PID}    ${stdout}

*** Test Cases ***

Create SVGA Image
    [Documentation]
    [Tags]    package_svga
    Execute Command     boxer/curl/killall.sh;
    ${stdout}=  Execute Command    boxer/curl/create.sh
    Log    ${stdout}
    ${json}=    Convert To Json Object    ${stdout}
    ${container_id}=    Get From Dictionary    ${json}    id
    Log    ${container_id}
    Should Not Be Empty    ${container_id}
    Set Suite Variable   ${CID}    ${container_id}

Start SVGA Instance
    [Documentation]
    [Tags]    package_svga
    ${stdout}=    Execute Command     boxer/curl/start.sh ${CID}
    Log    ${stdout}
    ${json}=    Convert To Json Object    ${stdout}
    ${status}=    Get From Dictionary    ${json}    status
    Should Be Equal     ${status}    Just started

Copy SvgaBundle.zip
    [Documentation]
    [Tags]    package_svga
    ${stdout}=  Execute Command     boxer/curl/copy.sh ${CID} boxer/curl/SvgaBundle.zip
    Log    ${stdout}
    ${json}=    Convert To Json Object    ${stdout}
    ${status}=    Get From Dictionary    ${json}    status
    Should Be Equal     ${status}    success

Run SVGA instance
    [Documentation]
    [Tags]    package_svga
    Save process pids
    ${stdout}=  Execute Command     boxer/curl/run.sh ${CID} install
    Log    ${stdout}
    ${json}=    Convert To Json Object    ${stdout}
    ${status}=    Get From Dictionary    ${json}    status
    Should Be Equal     ${status}    success

Check SVGA Processes
    [Documentation]
    [Tags]    package_svga
    Sleep   10s
    ${stdout}=  Execute Command     docker exec ${CID} ps ax
    Log    ${stdout}
    Should Contain    ${stdout}    dccp
    Should Contain    ${stdout}    sgl.hex
    Should Contain    ${stdout}    pipeApp
    Check Process Pids Has Changed

