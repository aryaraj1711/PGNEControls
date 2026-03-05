#!/bin/bash
# Quality Logics testing

UBUNTU_IP1=192.168.100.113
UBUNTU_IP1_USER=user
UBUNTU_IP1_PWD=kalki
SSH_PORT=22

#Simulator device (MQTT broker, external simulators)
SIMULATOR_IP=192.168.100.37
SIMULATOR_USER=user
SIMULATOR_PWD=kalki
SIMULATOR_SSH_PORT=22

#Quality Logic server
QL_IP=192.168.1.37
Notification_URL=117.239.154.114
Notification_port=8081
#Qulaity Logic Basic tests

rm -rf QL_Output
mkdir -p QL_Output

# robot --name "Install and license - Debian" --output QL_Output/01_QL_Package.QL.xml \
#   --exclude not_ready --include package_debian \
#   -v DEV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
#   -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
#   -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v PKG_TYPE:DEB -v INSTALL_REQUIRED:True \
#   -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} -v SYS_CMD_TYPE:GENERIC \
#   "fs/TestCases/InstallerScript/Package.robot"

robot --name "Qulaity Logic Tests" --output QL_Output/02_QL_gpc.QL.xml \
  --exclude not_ready --include  con \
  -v DEV_IP:${UBUNTU_IP1} -v OPENV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
  -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
  -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v PKG_TYPE:DEB \
  -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} \
  -v SYS_CMD_TYPE:GENERIC \
  -v QUALITYLOGIC_IP:${QL_IP} \
  -v notification_ip:${Notification_URL} \
  -v notification_port:${Notification_port} \
  -v derClientTest:False \
  -v initialSetupReq:False \
  -s 2030_5_conformanceTest \
  "gpc/TestCases/IEEE2030.5"

# robot --name "Uninstall - Debian" --output DEB_Output/03_QL_PackageUninstall.QL.xml \
#   --exclude not_ready --include package_debian \
#   -v DEV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
#   -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
#   -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v PKG_TYPE:DEB \
#   -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} -v SYS_CMD_TYPE:GENERIC \
#  "fs/TestCases/InstallerScript/PackageUninstall.robot"

# Combine output
rebot --name "Qulaity Logic Test TestCases" --output QL_Output.xml  QL_Output/*.QL.xml