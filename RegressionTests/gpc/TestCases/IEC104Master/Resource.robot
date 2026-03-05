***Settings***

Resource                ../../../fs/GlobalResources/Resource.robot
Resource                ../../GlobalResources/104SlaveSimulatorResource.robot

***Variables***
${IEC104MFilesDir}                   ${TestFilesCommonDir}/IEC104Master
# ${broker_address}                    ${EXT_DEV_IP}
*** Keywords ***
Set broker ip and 104 slave destination ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    URL    ${EXT_DEV_IP}    Type    URL
    Should be equal    ${changed}    ${TRUE}
    ${client_id}=    Generate Random String    10
    # Set Suite Variable    ${clientid1}    ${id}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    CLIENTID    ${client_id}    Type    CLIENTID
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${IEC104S_Simulator_ip}    Type    IP    Node    DisplayName     Node_1
    Should be equal    ${changed}    ${TRUE}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}