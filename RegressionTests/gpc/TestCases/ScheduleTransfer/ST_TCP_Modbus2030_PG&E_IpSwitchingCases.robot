*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../IEEE2030.5/Resource.robot
Resource                Resource.robot
Resource                ../../GlobalResources/ScheduleTransferResource.robot
Resource                ../../GlobalResources/ModbusSimulatorResource.robot
Resource                ../../GlobalResources/PortForwarder.robot
Resource                ../../GlobalResources/DNSServerResource.robot

Library                 ../../../Libs/Utils/iputils.py
Library                 ../../../Libs/Utils/sunspec_utils.py
Library                 MQTTLibrary
Library                 BuiltIn
Library                 Collections
Library                 DateTime
Library                 String
Library                 ../../../Libs/Custom_Requests.py
Library 	            JSONLibrary
Library             XML    use_lxml=True


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND    Setup 2030.5 server
...    AND    Setup And Run Mosquitto    secure=${0}
...    AND    Transfer Modbus-scheduleTransfer simulator file to external device
...    AND    Check whether Firmware is running
...    AND    Pull and tag docker image in the test device     ${dns_server_image_name}

Suite Teardown        Run Keywords    Remove 2030.5server
...    AND    Close all connections

*** Variables ***
${broker_address}                             ${EXT_DEV_IP}
${broker_port}                                ${1883}
${edev_mRID}                                  5A730E38C0010000CC96CFB3000010C7
${2030.5_server_url}                          https://ieeeserver.com:3333
${2030.5_dcapURL}                             /dcap
${offlineTimeout}                             33
${ext_ip}                                     ${EXT_DEV_IP}
${ext_username}                               ${EXT_DEV_USERNAME}
${ext_password}                               ${EXT_DEV_PASSWORD}
${ext_port}                                   ${EXT_DEV_PORT}
${alias_ip}                                   192.168.38.51

# server configuration
${2030.5_db_config_mup}                       ${scheduleTransferDbDir}/2030_5_config_mup.xml
${2030.5_db_TargetW_FixedW}                   ${scheduleTransferDbDir}/2030_5_srv_FixedW_TargetW_Default.xml
# scheduled controls
${db_srv_SchdControl_Absorb_Inject}           ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_LimWAbsorb_LimWInject.xml
${db_srv_ScheduleControl_TargetW_FixedW}      ${scheduleTransferDbDir}/2030_5_srv_ScheduleControl_OpModTargetW_neg_OpModFixedW_pos.xml
# sct configuration
${config_2030_5_SunSpec}                      ${scheduleTransferFilesDir}/config_MupMMR_2030_5_SunSpec.xml
${config_2030_5_Modbus}                       ${scheduleTransferFilesDir}/config_targetW_fixedW_IPSwitch.xml

*** Keywords ***
subscribe to mqtt topics
    ${Schedule_list}=    MQTTLibrary.Subscribe     topic=/1/v1/models/29346/instances/0  qos=${0}  timeout=${0}    limit=${0}
    ${default_list}=     MQTTLibrary.Subscribe     topic=/1/v1/models/29346/instances/1  qos=${0}  timeout=${0}    limit=${0}
    ${active_list}=      MQTTLibrary.Subscribe     topic=/1/v1/models/29346/instances/2  qos=${0}  timeout=${0}    limit=${0}
    set test variable      ${Schedule_list}
    set test variable      ${default_list}
    set test variable      ${active_list}

Unsubscribe from mqtt topics
    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/0
    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/1
    MQTTLibrary.Unsubscribe    topic=/1/v1/models/29346/instances/2

# for changing the values in the registers W, Var, PF, A and V such that these values can be monitored in the 2030.5 server
change register values in the sunspec simulator for monitoring
    [Arguments]    ${value1}    ${value2}    ${value3}    ${value4}
    change value in simulator    ${63001}    int16_1    fixed    ${0}    ${value1}
    change value in simulator    ${63001}    int16_2    fixed    ${0}    ${value2}
    change value in simulator    ${63001}    int16_3    fixed    ${0}    ${value3}
    change value in simulator    ${63001}    int16_4    fixed    ${0}    ${value4}

# fetching values from the registers in the simuator
get value from the simulator for Mirror usage point Test
    ${point1_val}=    get_value_from_config    ${63001}    int16_1    fixed    ${0} 
    ${point2_val}=    get_value_from_config    ${63001}    int16_2    fixed    ${0}
    ${point3_val}=    get_value_from_config    ${63001}    int16_3    fixed    ${0}
    ${point4_val}=    get_value_from_config    ${63001}    int16_4    fixed    ${0}

    ${point1_val}=    Convert To Number    ${point1_val}    precision=${0}
    ${point2_val}=    Convert To Number    ${point2_val}    precision=${0}
    ${point3_val}=    Convert To Number    ${point3_val}    precision=${0}
    ${point4_val}=    Convert To Number    ${point4_val}    precision=${0}

    set Test Variable    ${point1_val}
    set Test Variable    ${point2_val}
    set Test Variable    ${point3_val}
    set Test Variable    ${point4_val}

Set mrid of each point for Mirror usage point Test
    ${edev_vals}=    create Dictionary
    ${function_mrid}=    create Dictionary

    set to Dictionary    ${function_mrid}    Real Power                         5a730e38c0010016cc96cfe6000010c7
    set to Dictionary    ${function_mrid}    Power Factor                       5a730e38c0010018cc96cffd000010c7
    set to Dictionary    ${function_mrid}    Current		                    5a730e38c0010015cc96cfdb000010c7
    set to Dictionary    ${function_mrid}    Voltage                            5a730e38c0010012cc96cfb5000010c7
    set suite variable    ${function_mrid}

    set to Dictionary    ${edev_vals}    5A730E38C0010016CC96CFE6000010C7       ${point1_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010018CC96CFFD000010C7       ${point2_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010015CC96CFDB000010C7       ${point3_val}
    set to Dictionary    ${edev_vals}    5A730E38C0010012CC96CFB5000010C7       ${point4_val}

    Set Test Variable    ${edev_vals}
    Set Test Variable    ${no_of_mup}      ${4}

get the url to the Mirror usage point of the end device
    [Arguments]    ${enddevice_mRID}
    ${mup_href}=    Wait Until Keyword Succeeds    15x    5s    Wait until mup gets posted by 2030.5client    ${enddevice_mRID}
    Set Test Variable    ${mup_href}

Wait until mup gets posted by 2030.5client
    [Arguments]    ${enddevice_mRID}
    ${mup_href}=    get mup href    ${enddevice_mRID}
    Run Keyword if     '${mup_href}'=='None'    FAIL    msg=Couldn't get the url to the mirror usage point of the end device ${enddevice_mRID}
    [Return]    ${mup_href}

get all Monitoring Point values of the end device
    Wait Until Keyword Succeeds    22x    5s    fetch monitoring points and return fail or pass

fetch monitoring points and return fail or pass
    ${edev_recv_val}=    Get Monitoring point values    ${mup_href}
    Log    ${edev_recv_val}    formatter=repr
    Length should be    ${edev_recv_val}    ${no_of_mup}
    check if any value in received is none    &{edev_recv_val}
    Run keyword and continue on failure    length should be    ${edev_recv_val}    ${no_of_mup}
    Run keyword and continue on failure    length should be    ${edev_vals}    ${no_of_mup}
    ${edev_recv_val_lowerCase}=    Evaluate     {k.lower():v for k,v in ${edev_recv_val}.items()}
    ${edev_vals_lowerCase}=    Evaluate     {k.lower():v for k,v in ${edev_vals}.items()}
    log    ${edev_recv_val_lowerCase}    formatter=repr
    log    ${edev_vals_lowerCase}    formatter=repr
    Set suite variable    ${mmr_recvd}    ${edev_recv_val_lowerCase}
    Set suite variable    ${mmr_vals}    ${edev_vals_lowerCase}

check if any value in received is none
    [Arguments]    &{recvd_val}
    FOR    ${value}    IN    @{recvd_val.values()}
        should not be equal    ${value}    None
    END

Verify value from sunspec simulator equals received value
    [Arguments]    ${mrid_val}
    Run keyword and continue on failure    Dictionary Should Contain Sub Dictionary    ${mmr_recvd}    ${mrid_val}

# verifies the monitored parameters against the schedule transfer simulator
Check All IEEE2030.5 Monitoring Values
    @{parameters}=    Create List    Real Power    Power Factor    Current    Voltage
    FOR    ${param}    IN    @{parameters}
        ${mrid}=    Get From Dictionary    ${function_mrid}    ${param}
        ${val}=    Get From Dictionary    ${mmr_recvd}    ${mrid}
        ${mrid_val}=    Create Dictionary    ${mrid}=${val}
        Verify value from sunspec simulator equals received value    ${mrid_val}
    END

Set 2030.5 domain name and sunspec ip in configuration file
    [Arguments]    ${configfilelocation}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_url}${2030.5_dcapURL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${sunspec_simulator_ip}    Type    IP
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

Set 2030.5 domain name and modbus ip in configuration file
    [Arguments]    ${configfilelocation}    ${Modbus_Displayname}=Node_1
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${configfilelocation}    Uri    ${2030.5_server_url}${2030.5_dcapURL}    Type    Uri
    Should be equal    ${changed}    ${TRUE}
    ${changed}    ${modifiedConfiglocation}=    Change Tag Value In Config    ${modifiedConfiglocation}    IP    ${Modbus_simulator_ip}    Type    IP    Node    DisplayName     ${Modbus_Displayname}
    Should be equal    ${changed}    ${TRUE}
    add non Persistant connection tag    ${modifiedConfiglocation}
    Set test variable    ${test_config_file}    ${modifiedConfiglocation}

start portForwarder in the alias ip added in simulator device
    [Arguments]    ${FromPort}    ${toIP}   ${ToPort}   ${network_mode}=docker
    stop portForwarder    
    ${curr_conn}=    Get Connection
    Open Connection And Log In    ${portForwarder_simulator_ip}    ${portForwarder_simulator_username}    ${portForwarder_Simulator_PWD}   ${alias_external}
    Execute command    docker run -d --rm --name ${portForwarder_simulator} --network host ${portForwarder_image_name} 0.0.0.0 ${FromPort} ${toIP} ${ToPort}    sudo=${portForwarder_Simulator_sudo}    sudo_password=${portForwarder_Simulator_PWD}
    Wait Until Keyword Succeeds    20x    1s    Verify Port State in Proc for Docker    ${portForwarder_simulator_port}    LISTEN    ${portForwarder_simulator}   

Poll Count Changed
    [Arguments]     ${initial_poll_count}        ${resource}
    ${current_poll_count}=    Get Pollcount Of Resource    ${resource}
    Run Keyword If    ${initial_poll_count} == ${current_poll_count}    FAIL
    ...    ELSE    Sleep    1s
    Log    PollCOuntChanged
    Set Test Variable      ${current_poll_count_after_retry}      ${current_poll_count}
    [Return]    ${current_poll_count}

Check poll count after channel comes online
    [Arguments]     ${initial_poll_count}        ${resource}
    Poll Count Changed    ${initial_poll_count}    ${resource}
    Log    PollCountChanged   
    ${current_poll_count}=    Get Pollcount Of Resource    ${resource}
    Should be True     ${current_poll_count} == 8
    [Return]    ${current_poll_count}

Get Poll Counts For All Resources
    &{poll_counts}=    Create Dictionary
    ${resources}=    Create List
    ...    /dcap
    ...    /tm
    ...    /EndDeviceList/edev1
    ...    /EndDeviceList/edev1/1/reg
    ...    /EndDeviceList/edev1/1/der/1/dercap
    ...    /EndDeviceList/edev1/1/der/1/derg
    ...    /mup
    ...    /DERProgramList/program1
    ...    /EndDeviceList/edev1/1/der
    ...    /FunctionSetAssignmentsList/fsa1
    ...    /DefaultDERControl/1
    ...    /DERControlList/Control1
    ...    /DERCurveList/curve1

    FOR    ${res}    IN    @{resources}
        ${count}=    Get Pollcount Of Resource    ${res}
        Set To Dictionary    ${poll_counts}    ${res}=${count}
    END
    [Return]    ${poll_counts}

Schedule a control and calculate cumulative end time
    ${currtime}=    get current time from server
    ${ctrl_duration}=       Set Variable            ${250}
    Schedule controls in server db file for start time in epoc and duration    ${db_srv_ScheduleControl_TargetW_FixedW}    ${currtime}    ${0}     ${ctrl_duration}
    Set local Variable    ${timeinterval1}    ${controlstarttime}
    ${cumulative_endtime}=    Evaluate    ${controlstarttime}+${ctrl_duration}

****Test Cases****
IEEE2030.5-DomainResolution-MultipleIPs-PortForwarderOnReconnect-MMRPostUninterrupted
    [Documentation]    To verify that there are no duplicate MUP MMR GET and POST requests in an ip switching scenario on reconnection
    [Tags]    protocol_ieee20305sx    protocol_sunspecmx    x_schedule_transfer
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    delete communication logs
    ...    AND    Stop and disable systemd-resolved
    ...    AND    Add custom DNS server as a nameserver
    ...    AND    Start DNS Server Simulator
    ...    AND    Update the DNS resolution in the custom DNS server
    ...    AND    setting up N alias-ip for simulator
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030.5_db_config_mup}
    ...    AND    Initial setup sunspec modbus
    ...    AND    change register values in the sunspec simulator for monitoring    00 1e    00 1f    00 20    00 21
    ...    AND    Set 2030.5 domain name and sunspec ip in configuration file    ${config_2030_5_SunSpec}
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    setting up N alias-ip for device
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]   Run Keywords    fetch log and check Leak 
    ...    AND    Stop DNS Server simulator
    ...    AND    Restore default nameserver
    ...    AND    Enable and Start systemd-resolved
    ...    AND    stop portForwarder
    ...    AND    stop 2030.5 server
    ...    AND    stop sunspec simulator
    ...    AND    remove N alias-ip for device
    ...    AND    remove N alias-ip for simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions
   
    # Verifying the poll count for /mup (both GET and POST requests).
    ${pollcount_Mup}=    Get Pollcount Of Resource    /mup
    ${pollcount_Mup}=    Convert To Integer    ${pollcount_Mup}
    Should be True     ${pollcount_Mup} == 2    msg=Poll count should be equal to 2
    
    # MMR Post count should be 4 since there are 4 monitoring points. Poll count does not increment for GET /mup/0.
    ${pollcount_Mmr}=    Get Pollcount Of Resource    /mup/0
    ${pollcount_Mmr}=    Convert To Integer    ${pollcount_Mmr}
    Should be True     ${pollcount_Mmr} == 4    msg=Poll count should be equal to 4

    get value from the simulator for Mirror usage point Test
    Set mrid of each point for Mirror usage point Test
    get the url to the Mirror usage point of the end device    ${edev_mRID}
    get all Monitoring Point values of the end device
    
    # verifying that the monitored values in 2030.5 server are correct wrt the sunspec simulator
    Check All IEEE2030.5 Monitoring Values
    
    # Verifying the poll count for /mup (both GET and POST requests). The expected count is 3, with the third poll triggered by the GET request to /mup that occurs within the keyword "get the URL to the Mirror Usage Point of the end device."
    ${pollcount_Mup}=    Get Pollcount Of Resource    /mup
    ${pollcount_Mup}=    Convert To Integer    ${pollcount_Mup}
    Should be True     ${pollcount_Mup} == 3    msg=Poll count should be equal to 3
    
    # cheking the MMR post count i.e POST /mup/0
    ${pl_poll_count}=    Get Pollcount Of Resource    /mup/0      
    ${pl_poll_count}=    Convert To Integer    ${pl_poll_count}
    # The expected poll count is 4 because "MMR count per Post" is configured as 1 in the sct configuration  
    Should be True     ${pl_poll_count} == 4    msg=Poll count should be equal to 4
    
    # Simulating offline scenario by stopping the port forwarder
    stop portForwarder

    # changing the register values in sunspec simulator to verify that the changes get reflected in the subsequent MMR posts.
    change register values in the sunspec simulator for monitoring    00 22    00 23    00 24    00 25

    Update the DNS resolution in the custom DNS server    ieeeserver.com    ${alias_ip}    ${DEV_IP}
    Sleep    ${offlineTimeout}s   # Channel goes offline

    # starting the port forwarder in the alias ip added in the simulator device
    start portForwarder in the alias ip added in simulator device    3333    ${EXT_DEV_IP}    5000
    Log to Console      Port forwarder started.....
    Check whether process port established    sgl.hex    ${alias_ip}:3333

    # cheking the MMR post count i.e POST /mup/0 after channel comes back online
    ${current_poll_count}=    Wait Until Keyword Succeeds     5x    1s    Check poll count after channel comes online    ${pl_poll_count}    /mup/0

    # Verifying the poll count for /mup (both GET and POST requests).
    ${pollcount_Mup}=    Get Pollcount Of Resource    /mup
    ${pollcount_Mup}=    Convert To Integer    ${pollcount_Mup}
    Should be True     ${pollcount_Mup} == 5    msg=Poll count should be equal to 5

    get value from the simulator for Mirror usage point Test
    Set mrid of each point for Mirror usage point Test
    get the url to the Mirror usage point of the end device    ${edev_mRID}
    get all Monitoring Point values of the end device
   
   # verifying the monitored values after the channel comes back online
    Check All IEEE2030.5 Monitoring Values  

IEEE2030.5-DomainResolution-MultipleIPs-PortForwarderOnReconnect-NoDuplicatePolls
    [Documentation]    To verify that there are no duplicate polls of different resources in an ip switching scenario on reconnection
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    MQTTLibrary.Connect    ${broker_address}
    ...    AND    Enable Mosquitto Broker Logging
    ...    AND    subscribe to mqtt topics
    ...    AND    delete communication logs
    ...    AND    Stop and disable systemd-resolved
    ...    AND    Add custom DNS server as a nameserver
    ...    AND    Start DNS Server Simulator
    ...    AND    Update the DNS resolution in the custom DNS server
    ...    AND    setting up N alias-ip for simulator
    ...    AND    setup portForwarder
    ...    AND    start portForwarder without protocol  3333    ${EXT_DEV_IP}    5000
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${2030.5_db_TargetW_FixedW}
    ...    AND    start Modbus-scheduleTransfer simulator 
    ...    AND    Configure Modbus-ScheduleTransfer simulator with mqtt
    ...    AND    Schedule a control and calculate cumulative end time
    ...    AND    Set 2030.5 domain name and modbus ip in configuration file    ${config_2030_5_Modbus}    Node_2
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${2030.5FilesDir}/configWrapper    ConfigWrapper_p12New.tar.gz
    ...    AND    Apply configuration
    ...    AND    setting up N alias-ip for device
    ...    AND    Start_Traff_Monitor    ${1}    ${2}

    [Teardown]    Run Keywords    fetch log and check Leak 
    ...    AND    Unsubscribe from mqtt topics
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    Stop DNS Server simulator
    ...    AND    Restore default nameserver
    ...    AND    Enable and Start systemd-resolved
    ...    AND    stop portForwarder
    ...    AND    stop 2030.5 server
    ...    AND    stop Modbus-scheduleTransfer simulator
    ...    AND    remove N alias-ip for device
    ...    AND    remove N alias-ip for simulator
    ...    AND    Put config in Bundle and download configuration   ${config_blank}    ${2030.5FilesDir}/configWrapper
    ...    AND    Apply configuration
    ...    AND    post teardown actions
    
    ${pl_poll_count}=    Get Pollcount Of Resource    /dcap

    # waiting for the second dcap poll
    Wait Until Keyword Succeeds    100x    1s    Poll Count Changed    ${pl_poll_count}     /dcap    # Because the poll rate for dcap is 100 seconds. Waiting for the second dcap poll.
    ${poll_counts}=    Get Poll Counts For All Resources
    Set Suite Variable     ${Initial_poll_counts}    ${poll_counts}
    Log    ${Initial_poll_counts}

    Length should be      ${default_list}     ${1}
    Length should be      ${Schedule_list}     ${1}
    Length should be      ${active_list}     ${1}

    Check for value in Modbus Registers for schedule Transfer    ${default_list}[0]    96: 4000   97: 8000
    Check for value in Modbus Registers for schedule Transfer    ${Schedule_list}[0]     96: 1111  97: 2222   90: 1    90: 0
    Check for value in Modbus Registers for schedule Transfer    ${activelist}[0]      96: 1111  97: 2222    90: 1

    # Simulating offline scenario by stopping the port forwarder
    stop portForwarder

    Update the DNS resolution in the custom DNS server    ieeeserver.com    ${alias_ip}    ${DEV_IP}
    Sleep    ${offlineTimeout}s   # Channel goes offline

    # Check whether "switch to default" was effective on hitting the offline timer
    Wait Until Keyword Succeeds    3x    1s    Length should be      ${active_list}     ${2}
    Check for value in Modbus Registers for schedule Transfer    ${activelist}[1]      96: 4000  97: 8000    90: 1

    # starting the port forwarder in the alias ip added in the simulator device
    start portForwarder in the alias ip added in simulator device    3333    ${EXT_DEV_IP}    5000
    Log to Console      Port forwarder started.....

    # Verify that the scheduled control becomes active again to confirm reconnection. Waiting 11 secs since the reconnection can take upto 10 secs.
    Wait Until Keyword Succeeds    11x    1s    Length should be      ${active_list}     ${3}
    Check for value in Modbus Registers for schedule Transfer    ${activelist}[2]      96: 1111  97: 2222    90: 1

    # Immediate polls that occur once the client reconnects with the server
    ${poll_counts_afterOnline}=    Get Poll Counts For All Resources
    Set Suite Variable     ${poll_counts_afterOnline}    ${poll_counts_afterOnline}
    Log    ${poll_counts_afterOnline}

    ${pl_poll_count_dcap}=    Get Pollcount Of Resource    /dcap
    
    # changing the Active Power Max Rating (Capability)--to verify that DER Capability gets polled again on value change
    change value in schedule transfer simulator with address    ${541}    ${10000}    ${4}

    # changing the Active Power Max Setting (Setting)--to verify that DER Settings gets polled again on value change
    change value in schedule transfer simulator with address    ${565}    ${10000}    ${4}

    # Waiting for the next dcap poll...
    Wait Until Keyword Succeeds    100x    1s    Poll Count Changed    ${pl_poll_count_dcap}     /dcap
    ${poll_counts}=    Get Poll Counts For All Resources
    Set Suite Variable     ${final_poll_counts}    ${poll_counts}
    Log    ${final_poll_counts}

IEEE2030.5-DomainResolution-MultipleIPs-PortForwarderOnReconnect-dcap       # poll rate of dcap = 100 secs
    [Documentation]    To verify the dcap resource poll counts before and after channel offline condition.
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer
    # Poll count increments: Initial dcap poll-->100 secs wait-->second dcap poll-->channel offline-->online-->third dcap poll-->100 secs wait-->fourth dcap
    ${dcap_count_1}=     Get From Dictionary    ${Initial_poll_counts}    /dcap
    ${dcap_count_1}=     Convert To Integer     ${dcap_count_1}
    Should Be Equal As Integers    ${dcap_count_1}    2    msg=Poll count for dcap should be 2 before going offline

    ${dcap_count_2}=     Get From Dictionary    ${poll_counts_afterOnline}    /dcap
    ${dcap_count_2}=     Convert To Integer     ${dcap_count_2}
    Should Be Equal As Integers    ${dcap_count_2}    3    msg=Poll count for dcap should be 3 after coming online

    ${dcap_count_3}=     Get From Dictionary    ${final_poll_counts}    /dcap
    ${dcap_count_3}=     Convert To Integer     ${dcap_count_3}
    Should Be Equal As Integers    ${dcap_count_3}    4    msg=Poll count for dcap should be 4 in the second polling after the channel comes online.

IEEE2030.5-DomainResolution-MultipleIPs-PortForwarderOnReconnect-time       # poll rate of time = 30 secs, offline detection resource
    [Documentation]    To verify the time resource poll counts before and after channel offline condition.
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer
    # Poll count increments: Initial poll under dcap-->100 secs wait-->3 individual time polls + 1 poll under dcap-->channel offline-->online-->sixth poll-->100 secs wait-->3 individual time polls + 1 poll under dcap
    ${time_count_1}=     Get From Dictionary    ${Initial_poll_counts}    /tm
    ${time_count_1}=     Convert To Integer     ${time_count_1}
    Should Be Equal As Integers    ${time_count_1}    6    msg=Poll count for time should be 6 before going offline

    ${time_count_2}=     Get From Dictionary    ${poll_counts_afterOnline}    /tm
    ${time_count_2}=     Convert To Integer     ${time_count_2}
    Should Be Equal As Integers    ${time_count_2}    8    msg=Poll count for time should be 8 after coming online

    ${time_count_3}=     Get From Dictionary    ${final_poll_counts}    /tm
    ${time_count_3}=     Convert To Integer     ${time_count_3}
    Should Be Equal As Integers    ${time_count_3}    13    msg=Poll count for time should be 13 in the second polling after the channel comes online.

IEEE2030.5-DomainResolution-MultipleIPs-PortForwarderOnReconnect-EndDeviceList       # poll rate of end device list = 70 secs
    [Documentation]    To verify the end device list poll counts before and after channel offline condition.
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer
    # Poll count increments: Initial poll under dcap-->100 secs wait-->1 individual poll + 1 poll under dcap-->channel offline-->online-->fourth poll-->100 secs wait-->1 individual poll + 1 poll under dcap
    ${edvlist_count_1}=     Get From Dictionary    ${Initial_poll_counts}    /EndDeviceList/edev1
    ${edvlist_count_1}=     Convert To Integer     ${edvlist_count_1}
    Should Be Equal As Integers    ${edvlist_count_1}    3    msg=Poll count for end device list should be 3 before going offline

    ${edvlist_count_2}=     Get From Dictionary    ${poll_counts_afterOnline}    /EndDeviceList/edev1
    ${edvlist_count_2}=     Convert To Integer     ${edvlist_count_2}
    Should Be Equal As Integers    ${edvlist_count_2}    4    msg=Poll count for end device list should be 4 after coming online

    ${edvlist_count_3}=     Get From Dictionary    ${final_poll_counts}    /EndDeviceList/edev1
    ${edvlist_count_3}=     Convert To Integer     ${edvlist_count_3}
    Should Be Equal As Integers    ${edvlist_count_3}    6    msg=Poll count for end device list should be 6 in the second polling after the channel comes online.

IEEE2030.5-DomainResolution-MultipleIPs-PortForwarderOnReconnect-EndDeviceRegistration
    [Documentation]    To verify the end device registration poll counts before and after channel offline condition.
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer
    ${registration_count_1}=     Get From Dictionary    ${Initial_poll_counts}    /EndDeviceList/edev1/1/reg
    ${registration_count_1}=     Convert To Integer     ${registration_count_1}
    Should Be Equal As Integers    ${registration_count_1}    3    msg=Poll count for end device registration link should be 3 before going offline

    ${registration_count_2}=     Get From Dictionary    ${poll_counts_afterOnline}    /EndDeviceList/edev1/1/reg
    ${registration_count_2}=     Convert To Integer     ${registration_count_2}
    Should Be Equal As Integers    ${registration_count_2}    4    msg=Poll count for end device registration link should be 4 after coming online

    ${registration_count_3}=     Get From Dictionary    ${final_poll_counts}    /EndDeviceList/edev1/1/reg
    ${registration_count_3}=     Convert To Integer     ${registration_count_3}
    Should Be Equal As Integers    ${registration_count_3}    6    msg=Poll count for end device registration link should be 6 in the second polling after the channel comes online.

IEEE2030.5-DomainResolution-MultipleIPs-PortForwarderOnReconnect-DERCapability
    [Documentation]    To verify the DER Capability poll counts before and after channel offline condition.
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer
    ${dercapability_count_1}=     Get From Dictionary    ${Initial_poll_counts}    /EndDeviceList/edev1/1/der/1/dercap
    ${dercapability_count_1}=     Convert To Integer     ${dercapability_count_1}
    Should Be Equal As Integers    ${dercapability_count_1}    1    msg=Poll count for DER Capability should be 1 before going offline

    # The poll count remain unchanged because there is no value change
    ${dercapability_count_2}=     Get From Dictionary    ${poll_counts_afterOnline}    /EndDeviceList/edev1/1/der/1/dercap
    ${dercapability_count_2}=     Convert To Integer     ${dercapability_count_2}
    Should Be Equal As Integers    ${dercapability_count_2}    1    msg=Poll count for DER Capability should be 1 after coming online

    # The poll count increments due to value change made in the simulator
    ${dercapability_count_3}=     Get From Dictionary    ${final_poll_counts}    /EndDeviceList/edev1/1/der/1/dercap
    ${dercapability_count_3}=     Convert To Integer     ${dercapability_count_3}
    Should Be Equal As Integers    ${dercapability_count_3}    2    msg=Poll count for DER Capability should be 2 in the second polling after the channel comes online.

IEEE2030.5-DomainResolution-MultipleIPs-PortForwarderOnReconnect-DERSettings
    [Documentation]    To verify the DER Settings poll counts before and after channel offline condition.
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer
    ${dersetting_count_1}=     Get From Dictionary    ${Initial_poll_counts}    /EndDeviceList/edev1/1/der/1/derg
    ${dersetting_count_1}=     Convert To Integer     ${dersetting_count_1}
    Should Be Equal As Integers    ${dersetting_count_1}    1    msg=Poll count for DER Settings should be 1 before going offline

    # The poll count remain unchanged because there is no value change
    ${dersetting_count_2}=     Get From Dictionary    ${poll_counts_afterOnline}    /EndDeviceList/edev1/1/der/1/derg
    ${dersetting_count_2}=     Convert To Integer     ${dersetting_count_2}
    Should Be Equal As Integers    ${dersetting_count_2}    1    msg=Poll count for DER Settings should be 1 after coming online

    # The poll count increments due to value change made in the simulator
    ${dersetting_count_3}=     Get From Dictionary    ${final_poll_counts}    /EndDeviceList/edev1/1/der/1/derg
    ${dersetting_count_3}=     Convert To Integer     ${dersetting_count_3}
    Should Be Equal As Integers    ${dersetting_count_3}    2    msg=Poll count for DER Settings should be 2 in the second polling after the channel comes online.

IEEE2030.5-DomainResolution-MultipleIPs-PortForwarderOnReconnect-FunctionSetAssignmentList
    [Documentation]    To verify the function set assignment list resource poll counts before and after channel offline condition.
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer
    # Poll count increments: Initial poll under dcap-->100 secs wait-->1 individual poll + 1 poll under dcap-->channel offline-->online-->fourth poll-->100 secs wait-->1 individual poll + 1 poll under dcap
    ${fsa_count_1}=     Get From Dictionary    ${Initial_poll_counts}    /FunctionSetAssignmentsList/fsa1
    ${fsa_count_1}=     Convert To Integer     ${fsa_count_1}
    Should Be Equal As Integers    ${fsa_count_1}    3    msg=Poll count of function set assignment list should be 3 before going offline

    ${fsa_count_2}=     Get From Dictionary    ${poll_counts_afterOnline}    /FunctionSetAssignmentsList/fsa1
    ${fsa_count_2}=     Convert To Integer     ${fsa_count_2}
    Should Be Equal As Integers    ${fsa_count_2}    4    msg=Poll count of function set assignment list should be 4 after coming online

    ${fsa_count_3}=     Get From Dictionary    ${final_poll_counts}    /FunctionSetAssignmentsList/fsa1
    ${fsa_count_3}=     Convert To Integer     ${fsa_count_3}
    Should Be Equal As Integers    ${fsa_count_3}    6    msg=Poll count of function set assignment list should be 6 in the second polling after the channel comes online.

IEEE2030.5-DomainResolution-MultipleIPs-PortForwarderOnReconnect-DERProgramList
    [Documentation]    To verify the DER Program list resource poll counts before and after channel offline condition.
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer
    ${programlist_count_1}=     Get From Dictionary    ${Initial_poll_counts}    /DERProgramList/program1
    ${programlist_count_1}=     Convert To Integer     ${programlist_count_1}
    # "Poll program list under dcap" is enabled in the SCT Configuration, leading to an extra poll count for program list resource.
    Should Be Equal As Integers    ${programlist_count_1}    4    msg=Poll count of DER Program list should be 4 before going offline.

    ${programlist_count_2}=     Get From Dictionary    ${poll_counts_afterOnline}    /DERProgramList/program1
    ${programlist_count_2}=     Convert To Integer     ${programlist_count_2}
    Should Be Equal As Integers    ${programlist_count_2}    5    msg=Poll count of DER Program list should be 5 after coming online

    ${programlist_count_3}=     Get From Dictionary    ${final_poll_counts}    /DERProgramList/program1
    ${programlist_count_3}=     Convert To Integer     ${programlist_count_3}
    Should Be Equal As Integers    ${programlist_count_3}    7    msg=Poll count of DER Program list should be 7 in the second polling after the channel comes online.

IEEE2030.5-DomainResolution-MultipleIPs-PortForwarderOnReconnect-DERList
    [Documentation]    To verify the DER list resource poll counts before and after channel offline condition.
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer
    ${derlist_count_1}=     Get From Dictionary    ${Initial_poll_counts}    /EndDeviceList/edev1/1/der
    ${derlist_count_1}=     Convert To Integer     ${derlist_count_1}
    Should Be Equal As Integers    ${derlist_count_1}    3    msg=Poll count of DER list should be 3 before going offline.

    ${derlist_count_2}=     Get From Dictionary    ${poll_counts_afterOnline}    /EndDeviceList/edev1/1/der
    ${derlist_count_2}=     Convert To Integer     ${derlist_count_2}
    Should Be Equal As Integers    ${derlist_count_2}    4    msg=Poll count of DER list should be 4 after coming online

    ${derlist_count_3}=     Get From Dictionary    ${final_poll_counts}    /EndDeviceList/edev1/1/der
    ${derlist_count_3}=     Convert To Integer     ${derlist_count_3}
    Should Be Equal As Integers    ${derlist_count_3}    6    msg=Poll count of DER list should be 6 in the second polling after the channel comes online.

IEEE2030.5-DomainResolution-MultipleIPs-PortForwarderOnReconnect-DERControlList
    [Documentation]    To verify the DER Control list resource poll counts before and after channel offline condition.
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer
    ${ctrllist_count_1}=     Get From Dictionary    ${Initial_poll_counts}    /DERControlList/Control1
    ${ctrllist_count_1}=     Convert To Integer     ${ctrllist_count_1}
    Should Be Equal As Integers    ${ctrllist_count_1}    3    msg=Poll count of DER Control list should be 3 before going offline.

    ${ctrllist_count_2}=     Get From Dictionary    ${poll_counts_afterOnline}    /DERControlList/Control1
    ${ctrllist_count_2}=     Convert To Integer     ${ctrllist_count_2}
    Should Be Equal As Integers    ${ctrllist_count_2}    4    msg=Poll count of DER Control list should be 4 after coming online

    ${ctrllist_count_3}=     Get From Dictionary    ${final_poll_counts}    /DERControlList/Control1
    ${ctrllist_count_3}=     Convert To Integer     ${ctrllist_count_3}
    Should Be Equal As Integers    ${ctrllist_count_3}    6    msg=Poll count of DER Control list should be 6 in the second polling after the channel comes online.

IEEE2030.5-DomainResolution-MultipleIPs-PortForwarderOnReconnect-DefaultDERControl
    [Documentation]    To verify the Default DER Control resource poll counts before and after channel offline condition.
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer
    ${defctrl_count_1}=     Get From Dictionary    ${Initial_poll_counts}    /DefaultDERControl/1
    ${defctrl_count_1}=     Convert To Integer     ${defctrl_count_1}
    Should Be Equal As Integers    ${defctrl_count_1}    3    msg=Poll count of Default DER Control should be 3 before going offline.

    ${defctrl_count_2}=     Get From Dictionary    ${poll_counts_afterOnline}    /DefaultDERControl/1
    ${defctrl_count_2}=     Convert To Integer     ${defctrl_count_2}
    Should Be Equal As Integers    ${defctrl_count_2}    4    msg=Poll count of Default DER Control should be 4 after coming online

    ${defctrl_count_3}=     Get From Dictionary    ${final_poll_counts}    /DefaultDERControl/1
    ${defctrl_count_3}=     Convert To Integer     ${defctrl_count_3}
    Should Be Equal As Integers    ${defctrl_count_3}    6    msg=Poll count of Default DER Control should be 6 in the second polling after the channel comes online.

IEEE2030.5-DomainResolution-MultipleIPs-PortForwarderOnReconnect-DERCurveList
    [Documentation]    To verify the DER Curve list poll counts before and after channel offline condition.
    [Tags]    template_ieee20305sx_modbusmx    x_schedule_transfer 
    ${curvelist_count_1}=     Get From Dictionary    ${Initial_poll_counts}    /DERCurveList/curve1
    ${curvelist_count_1}=     Convert To Integer     ${curvelist_count_1}
    Should Be Equal As Integers    ${curvelist_count_1}    3    msg=Poll count of DER Curve list should be 3 before going offline.

    ${curvelist_count_2}=     Get From Dictionary    ${poll_counts_afterOnline}    /DERCurveList/curve1
    ${curvelist_count_2}=     Convert To Integer     ${curvelist_count_2}
    Should Be Equal As Integers    ${curvelist_count_2}    4    msg=Poll count of DER Curve list should be 4 after coming online

    ${curvelist_count_3}=     Get From Dictionary    ${final_poll_counts}    /DERCurveList/curve1
    ${curvelist_count_3}=     Convert To Integer     ${curvelist_count_3}
    Should Be Equal As Integers    ${curvelist_count_3}    6    msg=Poll count of DER Curve list should be 6 in the second polling after the channel comes online.