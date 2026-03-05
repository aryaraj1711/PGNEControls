#!/bin/bash
# Sanity testing

UBUNTU_IP1=192.168.100.50
UBUNTU_IP1_USER=vagrant
UBUNTU_IP1_PWD=vagrant
SSH_PORT=22

#Simulator device (MQTT broker, external simulators)
SIMULATOR_IP=192.168.100.65
SIMULATOR_USER=vagrant
SIMULATOR_PWD=vagrant
SIMULATOR_SSH_PORT=22


rm -rf 2030_5_Memorytest_Output
mkdir -p 2030_5_Memorytest_Output

# Docker
robot --name "Install and license - Docker" --output 2030_5_Memorytest_Output/01_2030_5_Memorytest_Package.2030_5_Memorytest.xml \
  --exclude not_ready --include package_docker \
  -v DEV_IP:${UBUNTU_IP1} -v OPENV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
  -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
  -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} \
  -v PKG_TYPE:DOCKER  -v INSTALL_REQUIRED:True  -v SANITIZER:True \
  -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} -v SYS_CMD_TYPE:GENERIC \
  "fs/TestCases/InstallerScript/Package.robot"

robot --name "persistent server" --output 2030_5_Memorytest_Output/02_2030_5_Memorytest_persistent_server.2030_5_Memorytest.xml \
  --exclude not_ready --include  test123 \
  -v DEV_IP:${UBUNTU_IP1} -v OPENV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
  -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
  -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v PKG_TYPE:DOCKER -v SANITIZER:True \
  -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} \
  -v SYS_CMD_TYPE:GENERIC \
  -v nonPersistant_server:False \
  -s 2030_5_legacy_commands \
  -s 2030_5_Subscription_Notification \
  -s 2030_5_mup \
  -s 2030_5_controls \
  -s 2030_5 \
  -s 2030_5_event_queue \
  -s 2030_5_shared_resource \
  -s 2030_5_pollRate \
  -s 2030_5_shared_resource \
  -s 2030_5_inband \
  -s 2030_5_quality_flags \
  -s 2030_5_ServiceDiscoveryMulticastIPv4 \
  -s 2030_5_ServiceDiscoveryUnicastIPv4 \
  "gpc/TestCases/IEEE2030.5"

robot --name "Non persistent server" --output 2030_5_Memorytest_Output/03_2030_5_Memorytest_Non_persistent_server.2030_5_Memorytest.xml \
  --exclude not_ready --include  test123 \
  -v DEV_IP:${UBUNTU_IP1} -v OPENV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
  -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
  -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v PKG_TYPE:DOCKER -v SANITIZER:True \
  -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} \
  -v SYS_CMD_TYPE:GENERIC \
  -v nonPersistant_server:True \
  -s 2030_5_mup \
  -s 2030_5_controls \
  -s 2030_5 \
  -s 2030_5_Subscription_Notification \
  -s 2030_5_event_queue \
  -s 2030_5_shared_resource \
  -s 2030_5_pollRate \
  -s 2030_5_shared_resource \
  -s 2030_5_inband \
  -s 2030_5_legacy_commands \
  -s 2030_5_quality_flags \
  -s 2030_5_ServiceDiscoveryMulticastIPv4 \
  -s 2030_5_ServiceDiscoveryUnicastIPv4 \
  "gpc/TestCases/IEEE2030.5"


  robot --name "Uninstall - Docker" --output 2030_5_Memorytest_Output/04_2030_5_Memorytest_PackageUninstall.2030_5_Memorytest.xml \
  --exclude not_ready --include package_docker \
  -v DEV_IP:${UBUNTU_IP1} -v OPENV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
  -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
  -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v PKG_TYPE:DOCKER  \
  -v SANITIZER:True -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} \
  -v SYS_CMD_TYPE:GENERIC \
  "fs/TestCases/InstallerScript/PackageUninstall.robot"


# Combine output
rebot --name "2030.5 Tests" --output 2030_5_Memorytest_Output.xml  2030_5_Memorytest_Output/*.2030_5_Memorytest.xml