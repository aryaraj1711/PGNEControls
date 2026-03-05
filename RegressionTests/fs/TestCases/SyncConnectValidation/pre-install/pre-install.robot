*** Variables ***
#RAD SecFlow container
#${DEV_IP}									212.150.254.218
#${DEV_PORT}									2522
#${USERNAME}									kalki
#${PASSWORD}									kalki

#local lxc container
${DEV_IP}									10.198.19.219
${DEV_PORT}									22
${USERNAME}									ubuntu
${PASSWORD}									kalki

#self
#${DEV_IP}									192.168.100.57
#${DEV_PORT}									22
#${USERNAME}									chandola
#${PASSWORD}									kalki123


#Nomus


${LINUX_VERSION_REGEX_MATCHER}				(.*3\\.\\d+\\.\\d+|.*4\\.\\d+\\.\\d+)
${BASE}										../../../
*** Settings ***
Library				OperatingSystem
Library				SSHLibrary
Library				Collections
Library	            Process
Suite Setup    		Open Connection And Log In
Suite Teardown		Close All Connections
#Library				../Libs/pre_install.py


*** Keywords ***
Open Connection And Log In
	Open Connection		${DEV_IP}		port=${DEV_PORT}
	Login				${USERNAME}		${PASSWORD}

Check For Binary Availability
    [Arguments]    ${binary_name}
	#TEST[COVERED] :which doesn't exist in target
	#TEST[COVERED] :binary doesn't exist in target
	${output}=    Execute Command    which ${binary_name}
	Should Not Be Empty    ${output}

Validate ls
	Check For Binary Availability    ls
	#TODO: check for version? but howww? What features are we looking for in ls

Validate tar
	Check For Binary Availability    tar
	${output}=    Execute command    tar --version > /dev/null 2>&1
	${output_status}=    Execute command    echo $?
	#TODO :extract license bundle and check their sanity
	
	Should not be Empty    ${output_status}
	
Validate rm
	Check For Binary Availability    rm

Validate cat
	Check For Binary Availability    cat

Should have interface
	[Arguments]    ${interface_name}
	${interface_information}=    Execute command    ${interface_name}
	Should not be Empty    ${interface_information}
	

Get Full Kernel Information
	${kernel_info}=    Execute Command    uname -a
	[Return]    ${kernel_info}

Check File Read Access Rights
    [Arguments]    ${filename}
	Execute command    cat ${filename} > /dev/null 2>&1
	${exec_result}=    Execute Command    echo $?
	Should be Equal    ${exec_result}    0

Check Directory Read Access Rights
    [Arguments]    ${directory}
	${exec_result}=    Execute command    ls ${directory}    return_stdout=False    return_stderr=False    return_rc=True
	#Execute Command    echo $?
	Should be Equal As Integers   ${exec_result}    0

Check Directory for Write Access Rights
    [Arguments]    ${directory}
	${exec_result}=    Execute command    echo "test" > ${directory}/test_file
	Should be Equal    ${exec_result}    0
	${exec_result}=    Execute command    rm -f ${directory}/test_file
	Should be Equal    ${exec_result}    0

Check For Physical Interface using sys class net directory
	Check Directory Read Access Rights    /sys/class/net
	${all_interface_list}=    Execute command    ls -l /sys/class/net
	Log    all interface ${all_interface_list}
	${response_status}=    Execute command    echo $?
	Should be Equal    ${response_status}    0
	Run Process    bash    -c    echo '${all_interface_list}' | grep -v virtual | grep -v total | wc -l    alias=grepProc
	${physical_interface_count}=    Get Process Result    grepProc    stdout=true
	Should Not be Empty    ${physical_interface_count}
	Should Not Be Equal    ${physical_interface_count}    0
	Log    Physical interface count :${physical_interface_count}

*** Test Cases ***
Check Required System Binaries
	#Following binaries are required by SyncConnect
	Validate ls
	Log    ls binary is available and found to be compatible
	Validate tar
	Log    tar binary is available and found to be compatible
	Validate rm
	Log    rm binary is available and found to be compatible
	Validate cat
	Log    cat binary is available and found to be compatible
	#Add more as you find here
	
Check Loopback Interface availability
	#[Setup]    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
	#WARNING :what if target doesn't have ifconfig or gives output of ifconfig in different manner
	#wait for those surprises(ex Ubuntu 18.04)
	${output}=    Execute command    ifconfig lo
	#If there is loopback interface then it must have address 127.0.0.1
	Should Contain    ${output}    127.0.0.1
	#[Teardown]    Close All Connections

Check Operating System Kernel Version
	${kernel_version}=    Get Full Kernel Information
	Should Not Be Empty    ${kernel_version}
	Should Contain    ${kernel_version}    linux    ignore_case=True
	#TODO: update with correct kernel version regex
	Should Match Regexp    ${kernel_version}    ${LINUX_VERSION_REGEX_MATCHER}
	Log    Linux Kernel Inromation :${kernel_version}
	#[Teardown]    Close All Connections

Check File System Access Rights
	#Check Directory Read Access Rights    /usr/dbin/
	Check Directory Read Access Rights    /usr/sbin/
	Check Directory Read Access Rights    /etc/
	Check Directory Read Access Rights    /home/
	Check Directory Read Access Rights    /usr/lib/
	#There are more add them here

Check Whether at least one Network Interface is Physical
	Check For Physical Interface using sys class net directory
	#[Teardown]    Close All Connections

