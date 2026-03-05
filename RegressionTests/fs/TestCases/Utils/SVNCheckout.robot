*** Settings ***
Library           OperatingSystem
Library           Collections
Resource          Resource.robot

*** Variables ***
${SVN_PATH}       http://192.168.100.212/svn/SYNCConnectBuilder/mut/SYNCConnect_V4.4.0_Sprint3_MUT1
${SVN_REV}        173
${PACKAGE_PATH}    ${CURDIR}/../../Files/Soft
${Dest_DCCP}      ${CURDIR}/../../../dccp/Files
${Dest_GPC}       ${CURDIR}/../../../gpc/Files
${SVN_usr}        arun.pa
${SVN_pwd}        kalki123

*** Test Cases ***
SVN checkout package
    [Tags]    package_docker
    Remove Directory    ${PACKAGE_PATH}    recursive=True
    OperatingSystem.Run    svn export --username ${SVN_usr} --password ${SVN_pwd} ${SVN_PATH} -r ${SVN_REV} "${PACKAGE_PATH}"
    Remove Directory    ${CURDIR}/../../../dccp/Files/Soft    recursive=True
    Remove Directory    ${CURDIR}/../../../gpc/Files/Soft    recursive=True
    Copy Directory    ${PACKAGE_PATH}    ${Dest_DCCP}
    Copy Directory    ${PACKAGE_PATH}    ${Dest_GPC}
