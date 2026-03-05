*** Settings ***
Resource          ${CURDIR}/../../GlobalResources/Resource.robot
# Resource          Resource.robot
Test Setup        Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}    device_port=${DEV_PORT}
Suite Teardown    Close Connection

*** Variables ***
${DEV_IP}         192.168.100.27
# ${PORT}           5683
${USERNAME}       user
${PASSWORD}       kalki
# ${item}           ubuntu-18.04.1-server-amd64

*** Keywords ***
Clean up tmp disk space
    Execute Command    docker system prune -f    True   ${PASSWORD}
    Execute Command    rm -rf /tmp/_MEI*    sudo=True    sudo_password=${PASSWORD}

*** Test Cases ***
Install SyncConnect on device
    [Documentation]    = AT-FS-Package-1 =
    [Tags]    package_docker    package_debian    package_rpm    sync2000   install
    Clean up tmp disk space
    Install SyncConnect

Check Script Files
    [Documentation]    = AT-FS-Package-2 =
    [Tags]    package_docker    package_debian    package_rpm    sync2000
    Check Scripts

License Device
    [Documentation]    = AT-FS-Package-3 =
    [Setup]
    [Tags]    package_docker    package_debian    package_rpm   install
    InstallLicense

DOWNGRADATION
    [Documentation]    = AT-FS-Package-4 =
	[Tags]    package_rpm
	[Setup]   Install Syncconnect
	${Downgradation_Log}    ${Success}    ${Old_Gpc_Version_Info}    ${Old_dccp_Version_Info}    ${New_Gpc_Version_Info}    ${New_dccp_Version_Info}    ${configBeforeUpdation}    ${configAfterUpdation}=    Syncconnect Downgradation
	Log Many    Downgradation log: ${\n}${Downgradation_Log}
	Run Keyword If    ${Success}     log to console    Downgradation Successful
	...     ELSE    Fail    Downgradation failed
	Should Be Equal As Strings    ${configBeforeUpdation}    ${configAfterUpdation}    msg=Config file changed    		values=True
	Should Not Be Equal As Strings    	${Old_Gpc_Version_Info}    ${New_Gpc_Version_Info}    	msg=GPC didn't get upgraded    	values=True
	Should Not Be Equal As Strings    	${Old_dccp_Version_Info}    ${New_dccp_Version_Info}    	msg=dccp didn't get upgraded    values=True
	[Teardown]    Install Syncconnect

UPGRADATION
    [Documentation]    = AT-FS-Package-5 =
	[Tags]    package_rpm
	[Setup]   Install Syncconnect    ${SYNCConnect_Stable_Release}
	${Upgradation_Log}    ${Success}        ${Old_Gpc_Version_Info}    ${Old_dccp_Version_Info}    ${New_Gpc_Version_Info}    ${New_dccp_Version_Info}    ${configBeforeUpdation}    ${configAfterUpdation}=    Syncconnect Upgradation
	Log Many    Upgradation log: ${\n}${Upgradation_Log}
	Run Keyword If    ${Success}     log to console    Upgradation Successful
	...     ELSE    Fail    Upgradation failed
	Should Be Equal As Strings    		${configBeforeUpdation}    ${configAfterUpdation}    	msg=Config file changed    		values=True
	Should Not Be Equal As Strings    	${Old_Gpc_Version_Info}    ${New_Gpc_Version_Info}    	msg=GPC didn't get upgraded    	values=True
	Should Not Be Equal As Strings    	${Old_dccp_Version_Info}    ${New_dccp_Version_Info}    	msg=dccp didn't get upgraded    values=True
	[Teardown]    Install Syncconnect
