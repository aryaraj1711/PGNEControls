*** Settings ***
Resource          Resource.robot
Test Teardown     Check for Memory Leak

*** Variables ***
${DEV_IP}               192.168.100.27
${PORT}                 5683
${USERNAME}             user
${PASSWORD}        kalki
${root_PASSWORD}        kalki123


*** Test Cases ***
INSTALLATION
    ${Installation_Log}    ${Success}=    Syncconnect Installation
    Log Many    Installation log: ${\n}${Installation_Log}
    Run Keyword If    ${Success}    log to console    Installation Successful
    ...     ELSE    Fatal Error    Installation failed

UPGRADATION
	${Upgradation_Log}    ${Success}    ${configBeforeUpdation}    ${configAfterUpdation}=    Syncconnect Upgradation
	Log Many    Upgradation log: ${\n}${Upgradation_Log}
	Run Keyword If    ${Success}     log to console    Upgradation Successful
	...     ELSE    Fatal Error    Upgradation failed
	Should Be Equal As Strings    ${configBeforeUpdation}    ${configAfterUpdation}

DOWNGRADATION
	${Downgradation_Log}    ${Success}    ${configBeforeUpdation}    ${configAfterUpdation}=    Syncconnect Downgradation
	Log Many    Downgradation log: ${\n}${Downgradation_Log}
	Run Keyword If    ${Success}     log to console    Downgradation Successful
	...     ELSE    Fatal Error    Downgradation failed
	Should Be Equal As Strings    ${configBeforeUpdation}    ${configAfterUpdation}

UNINSTALLATION
	${Uninstallation_Log}    ${Success}=    Syncconnect Uninstallation
    Log Many    Uninstallation log: ${\n}${Uninstallation_Log}
    Run Keyword If    ${Success}    log to console    Uninstallation Successful
    ...     ELSE    Fatal Error    Uninstallation failed


