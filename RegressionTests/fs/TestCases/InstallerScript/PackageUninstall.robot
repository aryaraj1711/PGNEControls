*** Settings ***
Resource          ${CURDIR}/../../GlobalResources/Resource.robot
Resource          Resource.robot

*** Variables ***
# ${DEV_IP}                192.168.100.32
# ${PORT}                  5683
# ${USERNAME}              kalki
# ${PASSWORD}              kalki

*** Test Cases ***
SYNCConnect uninstallation
    [Documentation]    = AT-FS-PackageUninstall-1 =
    [Tags]    package_docker    package_debian    package_rpm
    Uninstall Syncconnect
