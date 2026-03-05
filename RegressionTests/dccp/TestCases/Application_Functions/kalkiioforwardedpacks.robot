*** Settings ***
Resource          ../../GlobalResources/Resource.robot
Resource          Resource.robot

Suite Setup       Run Keywords    Install and License Syncconnect
...    AND    Check whether Firmware is running
Test Teardown     check for memory leak
Test Setup        DCCP infoserverlisten   ${DEV_IP1}  ${PORT}

Test Timeout        300 seconds


*** Variables ***
${DEV_IP1}               0.0.0.0
${PORT}                  11100
${dccpPORT}              5683
${dccpDEV_IP1}           192.168.100.30
#listen for info channel


*** Test Cases ***

infoservice_startup
  Log 	server spawned for infoservice started Startup Service Testing.
  [Tags]    settings_all    settings_dccp_application_functions      not_ready
  DCCP infoserverStartup
  Log 	Startup Service Testing Over.


infoservice_ConfigHash
   [Tags]    settings_all    settings_dccp_application_functions      not_ready
   DCCP Connect 	${dccpDEV_IP1} 		${dccpPORT}
   &{msg}=  PutCoAPFile	1   ${CURDIR}/../../Files/ConfigWrapperToDownload.tar.gz
   Log 	Message value is ${msg}
   Should Be Equal   ${msg}[RC]    ${0}
   DCCP Disconnect
   DCCP Connect  ${dccpDEV_IP1} 		${dccpPORT}
   &{msg}=     Post Data  104
   Log   Message value is &{msg}
   DCCP Disconnect
   DCCP infoserverVerifyHash	../../Files/ConfigWrapperToDownload.tar.gz

infoservice_Reboot
  [Tags]    settings_all    settings_dccp_application_functions      not_ready
  DCCP Connect 	${dccpDEV_IP1} 		${dccpPORT}
  &{msg}=     Post Data	103
  Log 	Message value is &{msg}
  Should Be Equal 	${msg}[RC] 	  ${0}
  DCCP Disconnect
  DCCP infoserverReboot






