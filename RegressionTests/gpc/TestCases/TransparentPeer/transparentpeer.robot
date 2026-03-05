*** Settings ***
Library                 BuiltIn
Resource                Resource.robot

Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Check whether Firmware is running
...    AND        Pull and tag docker image from repo    multitrnsprtinout:V1
...    AND        Pull and tag docker image from repo    multitrnsprtoutin:V1
Suite Teardown    Run Keywords     Close all connections
...    AND        Remove Transparent Peer Resources

Test Timeout        300 seconds

*** Variables ***                                                      
${TP_conf}                                                 ${TP_SCTConf_DIR}/transparent_peer.xml
${config_multipleTransaparantPeer}                         ${TP_SCTConf_DIR}/multiple_transparent_peer.xml
${transparentpeer_inputoutputsimdocker}                    multitrnsprtinout.tar
${transparentpeer_outputinputsimdocker}                    multitrnsprtoutin.tar
${dockercontainername3}                                    multitrnsprtpeer1
${dockercontainername4}                                    multitrnsprtpeer2

${dockerimagename3}                                        multitrnsprtinout:V1
${dockerimagename4}                                        multitrnsprtoutin:V1

${inport}                                                  3000
${outport}                                                 1234

*** Test Cases ***
TransparentPeer-FileTransmission
    [Tags]     protocol_transparentpx
    [setup]     Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set ip in Transparent Peer    ${TP_conf}    
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${TP_File_DIR}/configWrapper
    ...    AND    Apply configuration
    [Teardown]    Run Keywords     Close all connections
    Transfer and Start TP SIM    picture.png

TransparentPeer-IdleTimeout
    [Tags]     protocol_transparentpx
    [setup]     Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set ip in Transparent Peer    ${TP_conf}
    ...    AND    Setting idle timeout    ${test_config_file}    5    
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${TP_File_DIR}/configWrapper
    ...    AND    Apply configuration
    [Teardown]    Run Keywords     Close all connections
    Checking idle timeout for transparent peer    ${TP_conf}    5    picture.png

MultipleTransparentPeer-InputsToOutputs-BasicCommunication
    [Tags]     protocol_transparentpx
    [setup]     Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set ip in Multiple Transparent Peer    ${config_multipleTransaparantPeer}   
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${TP_File_DIR}/configWrapper
    ...    AND    Apply configuration
    [Teardown]    Run Keywords     Close all connections
    ...    AND    stop Transparent docker    ${dockerimagename3}

    Initiate the Client Server Simulator    ${dockerimagename3}    ${dockercontainername3}    multiTransparentfromInput1toOutput2@    ${inport}    ${outport}
    Wait Until Keyword Succeeds    15x    1s    Verify Successs Logs     ${dockercontainername3}
 
MultipleTransparentPeer-OutputsToInputs-BasicCommunication
    [Tags]     protocol_transparentpx
    [setup]     Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Set ip in Multiple Transparent Peer    ${config_multipleTransaparantPeer}    
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${TP_File_DIR}/configWrapper
    ...    AND    Apply configuration
    [Teardown]    Run Keywords     Close all connections
    ...    AND    stop Transparent docker    ${dockerimagename4}
    
    Initiate the Client Server Simulator    ${dockerimagename4}    ${dockercontainername4}    multiTransparentfromOutput2toInput1@    ${inport}    ${outport}
    Wait Until Keyword Succeeds    15x    1s    Verify Successs Logs     ${dockercontainername4}
