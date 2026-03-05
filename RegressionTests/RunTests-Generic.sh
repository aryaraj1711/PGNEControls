#!/bin/bash

#set -x

#Test device
TEST_DEVICE_IP="${TEST_DEVICE_IP:-192.168.100.50}"
TEST_DEVICE_SSH_USER="${TEST_DEVICE_SSH_USER:-vagrant}"
TEST_DEVICE_SSH_PWD="${TEST_DEVICE_SSH_PWD:-vagrant}"
TEST_DEVICE_SSH_PORT="${TEST_DEVICE_SSH_PORT:-22}"
TEST_DEVICE_COMPORT="${TEST_DEVICE_COMPORT:-ttyS1}"

#Simulator device (MQTT broker, external simulators)
SIMULATOR_IP="${SIMULATOR_IP:-192.168.100.65}"
SIMULATOR_SSH_USER="${SIMULATOR_SSH_USER:-vagrant}"
SIMULATOR_SSH_PWD="${SIMULATOR_SSH_PWD:-vagrant}"
SIMULATOR_SSH_PORT="${SIMULATOR_SSH_PORT:-22}"
SIMULATOR_COMPORT="${SIMULATOR_COMPORT:-ttyS1}"
QL_NOTIFICATION_PORT="${QL_NOTIFICATION_PORT:-8086}"

#INCLUDE_TAGS="${INCLUDE_TAGS:-x_modbus_serial}"
INCLUDE_TAGS="${INCLUDE_TAGS:-protocol_*ORsettings_allORtemplate_allORQL}"
SKIP_TAGS="${SKIP_TAGS:-settings_dccp_device_*ORQLORx_modbus_serial}"

TEST_CASE_NAME="${TEST_CASE_NAME:-*}" 

UPDATE_FIRMWARE="${UPDATE_FIRMWARE:-false}"
FIRMWARE_BRANCH="${FIRMWARE_BRANCH:-NULL}"  # used for log only
WORKSPACE="${workspace}"
ASAN="${ASAN:-true}"
ASAN=${ASAN^}
BUILD_NUMBER="${BUILD_NUMBER:-0}"

SeverUrl="https://192.168.100.214:8000/push-execution/"
TestlinkAccessKey="50ca6edd46fbc65ddd6d645ecfef3be8d66cfb7e2f6bc21bc7f2d79a2623e76a"
TestPlanId="testing"
TestBuildName="abcdef"
TestPlatformId="X86"
StoryId=""

# ---------------------------------------------------------------------------
# Available Platforms:
#   - Adlink_MX212_x86
#   - AAEON_BOXER_x86
#   - X86
#   - KIOE-armhf-ECU1251
#   - SEL-3360S
#   - SYNC2000 M5
#   - KIOE-armhf-ECU1051
#   - KIOE-armel-ICR3232
#   - KIOE-x86-RHEL9.1
#   - KIOE-x86-Ubuntu20.04
#   - KIOE-Docker
#   - Virtual Gateway Appliance
#   - KIOE-armhf-RaspberryPi4 64Bit
#   - KIOE-armhf-RaspberryPi4 32Bit
#   - KIOE-x86-Ubuntu20.04-AWS
#   - KIOE-x86-Ubuntu20.04-AzureVM
# ---------------------------------------------------------------------------



rm -rf info.txt
rm -rf DEB_Output
mkdir -p DEB_Output

#######Getting Firmware Info and Firmware upgrade if necessary#############################################################
python3 Libs/DCCP_Connectivity/getfirmwareinfo.py ${TEST_DEVICE_IP} > info.txt
DCCP_VERSION=$(cat info.txt | grep "DCCP Version")
GPC_VERSION=$(cat info.txt | grep "GPC  Version")

if [ "${UPDATE_FIRMWARE}" == "true" ];then
  echo "UPDATING FIRMWARE......."
  python3 Libs/DCCP_Connectivity/updatefirmware.py ${TEST_DEVICE_IP} "$(pwd)" ${ASAN} > /dev/null
  sleep 30
  rm -rf info.txt
  python3 Libs/DCCP_Connectivity/getfirmwareinfo.py ${TEST_DEVICE_IP} > info.txt
  DCCP_VERSION_AFTER_UPDATE=$(cat info.txt | grep "DCCP Version")
  GPC_VERSION_AFTER_UPDATE=$(cat info.txt | grep "GPC  Version")
  if [[ "${DCCP_VERSION}" == "${DCCP_VERSION_AFTER_UPDATE}" || "${GPC_VERSION}" == "${GPC_VERSION_AFTER_UPDATE}" ]];then
    MESSAGE="Firmware version after update was same ${DCCP_VERSION_AFTER_UPDATE:15:25}"
    echo ${MESSAGE}
  else
    MESSAGE="Firmware was changed from ${DCCP_VERSION:15:25} to ${DCCP_VERSION_AFTER_UPDATE:15:25}"
    echo ${MESSAGE}
    DCCP_VERSION=${DCCP_VERSION_AFTER_UPDATE}
    GPC_VERSION=${GPC_VERSION_AFTER_UPDATE}
  fi
else
  MESSAGE="Firmware Update was disabled"
  echo "SKIPPING FIRMWARE UPDATE"
fi
############################################################################################################################

echo "TEST DEVICE             : ${TEST_DEVICE_IP}"
echo "SSH PORT                : ${TEST_DEVICE_SSH_PORT}"
echo "TEST DEVICE COMPORT     : ${TEST_DEVICE_COMPORT}"
echo "SIMULATOR DEVICE        : ${SIMULATOR_IP}"
echo "SSH PORT                : ${SIMULATOR_SSH_PORT}"
echo "SIMULATOR COMPORT       : ${SIMULATOR_COMPORT}"
echo "DCCP VERSION            : ${DCCP_VERSION:15:25}"
echo "GPC  VERSION            : ${GPC_VERSION:15:25}"
echo "INCLUDED TAGS           : ${INCLUDE_TAGS}"
echo "SKIPPED TAGS            : ${SKIP_TAGS}"
echo "SANITIZER               : ${ASAN}"

#####################CleanUp Simulator system and remove tmp files##########################################################
robot --name "CLEANUP" --log NONE --report NONE --output NONE -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_SSH_USER} \
  -v EXT_DEV_PASSWORD:${SIMULATOR_SSH_PWD} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} \
  "cleanup/cleanup.robot"
############################################################################################################################

##########################Ensure Systemd Rate Limit is disabled#############################################################
robot --name "Firmware Service Restart Limit Reset" --log NONE --report NONE --output NONE  --loglevel DEBUG -v DEV_IP:${TEST_DEVICE_IP} -v USERNAME:${TEST_DEVICE_SSH_USER} \
  -v PASSWORD:${TEST_DEVICE_SSH_PWD} -v DEV_PORT:${TEST_DEVICE_SSH_PORT} -v OPENV_IP:${TEST_DEVICE_IP} -v SYS_CMD_TYPE:GENERIC \
  "prerequisites/setup_systemd.robot"
############################################################################################################################

robot --name "GPC" -t "${TEST_CASE_NAME}" --output DEB_Output/02_DEB_gpc.deb.xml \
  --exclude not_ready --exclude st_modbus_serial --skip ${SKIP_TAGS}  --include ${INCLUDE_TAGS} --loglevel DEBUG \
  -v DEV_IP:${TEST_DEVICE_IP} -v USERNAME:${TEST_DEVICE_SSH_USER} -v PASSWORD:${TEST_DEVICE_SSH_PWD} \
  -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_SSH_USER} \
  -v EXT_DEV_PASSWORD:${SIMULATOR_SSH_PWD} -v OPENV_IP:${TEST_DEVICE_IP} -v PKG_TYPE:DEB \
  -v DEV_PORT:${TEST_DEVICE_SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} -v SYS_CMD_TYPE:GENERIC \
  -v DEV_COMPORT:${TEST_DEVICE_COMPORT} -v EXT_DEV_COMPORT:${SIMULATOR_COMPORT} \
  -v nonPersistant_server:False -v SANITIZER:False -v QUALITYLOGIC_IP:${SIMULATOR_IP} \
  -v NOTIFICATION_PORT:${QL_NOTIFICATION_PORT} -v ASAN:${ASAN} \
  --argumentfile argument_gpc.robot\
  

robot --name "DCCP" -t "${TEST_CASE_NAME}" --output DEB_Output/03_DEB_dccp.deb.xml \
  --exclude not_ready --skip ${SKIP_TAGS} --include ${INCLUDE_TAGS} --loglevel DEBUG \
  -v DEV_IP:${TEST_DEVICE_IP} -v USERNAME:${TEST_DEVICE_SSH_USER} -v PASSWORD:${TEST_DEVICE_SSH_PWD} \
  -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_SSH_USER} \
  -v EXT_DEV_PASSWORD:${SIMULATOR_SSH_PWD} -v OPENV_IP:${TEST_DEVICE_IP} -v PKG_TYPE:DEB \
  -v DEV_PORT:${TEST_DEVICE_SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} -v SYS_CMD_TYPE:GENERIC \
  -v SANITIZER:False -v ASAN:${ASAN} \
  --argumentfile argument_dccp.robot

robot --name "PROXY" -t "${TEST_CASE_NAME}" --output DEB_Output/03_DEB_proxy.deb.xml \
  --exclude not_ready --skip ${SKIP_TAGS} --include ${INCLUDE_TAGS} --loglevel DEBUG \
  -v DEV_IP:${TEST_DEVICE_IP} -v USERNAME:${TEST_DEVICE_SSH_USER} -v PASSWORD:${TEST_DEVICE_SSH_PWD} \
  -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_SSH_USER} \
  -v EXT_DEV_PASSWORD:${SIMULATOR_SSH_PWD} -v OPENV_IP:${TEST_DEVICE_IP} -v PKG_TYPE:DEB \
  -v DEV_PORT:${TEST_DEVICE_SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} -v SYS_CMD_TYPE:GENERIC \
  -v SANITIZER:False -v ASAN:${ASAN} \
  --argumentfile argument_proxy.robot

# robot --name "RECOVERYAPP" -t "${TEST_CASE_NAME}" --output DEB_Output/02_DEB_gpc.deb.xml \
#   --exclude not_ready --exclude st_modbus_serial --skip ${SKIP_TAGS}  --include ${INCLUDE_TAGS} --loglevel DEBUG \
#   -v DEV_IP:${TEST_DEVICE_IP} -v USERNAME:${TEST_DEVICE_SSH_USER} -v PASSWORD:${TEST_DEVICE_SSH_PWD} \
#   -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_SSH_USER} \
#   -v EXT_DEV_PASSWORD:${SIMULATOR_SSH_PWD} -v OPENV_IP:${TEST_DEVICE_IP} -v PKG_TYPE:DEB \
#   -v DEV_PORT:${TEST_DEVICE_SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} -v SYS_CMD_TYPE:GENERIC \
#   -v nonPersistant_server:False -v SANITIZER:False -v QUALITYLOGIC_IP:${SIMULATOR_IP} \
#   -v NOTIFICATION_PORT:${QL_NOTIFICATION_PORT} -v ASAN:${ASAN} \
#   --argumentfile argument_recoveryapp.robot

#####################CleanUp Simulator system and remove tmp files##########################################################
robot --name "CLEANUP" --log NONE --report NONE --output NONE -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_SSH_USER} \
  -v EXT_DEV_PASSWORD:${SIMULATOR_SSH_PWD} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} \
  "cleanup/cleanup.robot"
############################################################################################################################

rebot --name "Tests on ${TEST_DEVICE_IP} #${BUILD_NUMBER}" --metadata "Notice:${MESSAGE}" --metadata "${DCCP_VERSION}" --metadata "${GPC_VERSION}" --output Final_Output.xml  DEB_Output/*.deb.xml