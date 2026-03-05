#!/bin/bash
# Quality Logics testing

UBUNTU_IP1=192.168.100.18
UBUNTU_IP1_USER=user
UBUNTU_IP1_PWD=kalki
SSH_PORT=22

#Simulator device (MQTT broker, external simulators)
SIMULATOR_IP=192.168.200.146
SIMULATOR_USER=vagrant
SIMULATOR_PWD=vagrant
SIMULATOR_SSH_PORT=22

#Quality Logic server
QL_IP=192.168.0.108
Notification_URL=192.168.100.18
Notification_port=8086
#Qulaity Logic Basic tests

rm -rf QL_Output
mkdir -p QL_Output

# robot --name "Install and license - Debian" --output QL_Output/01_QL_Package.QL.xml \
#   --exclude not_ready --include package_debian \
#   -v DEV_IP:${UBUNTU_IP1} -v OPENV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
#   -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
#   -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v PKG_TYPE:DEB -v INSTALL_REQUIRED:True \
#   -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} -v SYS_CMD_TYPE:GENERIC \
#   "fs/TestCases/InstallerScript/Package.robot"

robot --name "Qulaity Logic Tests" --output QL_Output/02_QL_gpc.QL.xml \
  --exclude not_ready --include  QL \
  -v DEV_IP:${UBUNTU_IP1} -v OPENV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
  -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
  -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v PKG_TYPE:DEB \
  -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} \
  -v SYS_CMD_TYPE:GENERIC \
  -v QUALITYLOGIC_IP:${QL_IP} \
  -v notification_ip:${Notification_URL} \
  -v notification_port:${Notification_port} \
  -V  QualityLogicVariables.py \
  -s 2030_5_qualityLogic_BASIC \
  "gpc/TestCases/IEEE2030.5"
  # -s 2030_5_qualityLogic_BASIC_DERClient \
  # -s 2030_5_qualityLogic_COMM_DERClient \
  # -s 2030_5_qualityLogic_ERR_DERClient \
  # -s 2030_5_qualityLogic_CORE_DERClient \
  # -s 2030_5_qualityLogic_CORE \
  # -s 2030_5_qualityLogic_BASIC \
  # -s 2030_5_qualityLogic_UTIL \
  # -s 2030_5_qualityLogic_MAINT \
  # -s 2030_5_qualityLogic_ERR \
  # -s 2030_5_qualityLogic_AGG \
  # -s 2030_5_qualityLogic_COMM \

# robot --name "Uninstall - Debian" --output DEB_Output/03_QL_PackageUninstall.QL.xml \
#   --exclude not_ready --include package_debian \
#   -v DEV_IP:${UBUNTU_IP1} -v OPENV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
#   -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
#   -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v PKG_TYPE:DEB \
#   -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} -v SYS_CMD_TYPE:GENERIC \
#  "fs/TestCases/InstallerScript/PackageUninstall.robot"

# Combine output
rebot --name "Qulaity Logic Test TestCases" --output QL_Output.xml  QL_Output/*.QL.xml