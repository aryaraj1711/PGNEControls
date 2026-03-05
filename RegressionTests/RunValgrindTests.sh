#!/bin/bash
# Sanity testing

UBUNTU_IP1=192.168.51.61
UBUNTU_IP1_USER=vagrant
UBUNTU_IP1_PWD=vagrant
SSH_PORT=22

#Simulator device (MQTT broker, external simulators)
SIMULATOR_IP=192.168.100.65
SIMULATOR_USER=vagrant
SIMULATOR_PWD=vagrant
SIMULATOR_SSH_PORT=22


rm -rf Output
mkdir -p Output
rm -f *_Output.xml


# Docker
robot --name "Install and license - Docker" --output Output/05_Docker_Package.docker.xml \
  --exclude not_ready --exclude exclude_from_memcheck --include package_docker \
  -v DEV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
  -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} -v OPENV_IP:${UBUNTU_IP1} \
  -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v PKG_TYPE:DOCKER  -v INSTALL_REQUIRED:True \
  -v VALGRIND:True  -v SYS_CMD_TYPE:GENERIC  \
  -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} \
  "fs/TestCases/InstallerScript/Package.robot"

robot --name "GPC" --output Output/06_Docker_gpc.docker.xml \
  --exclude not_ready --exclude exclude_from_memcheck --include  package_docker \
  -v DEV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
  -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} -v OPENV_IP:${UBUNTU_IP1} \
  -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v PKG_TYPE:DOCKER \
  -v VALGRIND:True  -v SYS_CMD_TYPE:GENERIC \
  -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} \
  "gpc/TestCases"

robot --name "DCCP" --output Output/07_Docker_dccp.docker.xml \
  --exclude not_ready --exclude exclude_from_memcheck --include  package_docker \
  -v DEV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
  -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} -v OPENV_IP:${UBUNTU_IP1} \
  -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v PKG_TYPE:DOCKER \
  -v VALGRIND:True  -v SYS_CMD_TYPE:GENERIC \
  -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} \
  "dccp/TestCases"

# robot --name "Uninstall - Docker" --output Output/08_Docker_PackageUninstall.docker.xml \
#   --exclude not_ready --exclude exclude_from_memcheck --include package_docker \
#   -v DEV_IP:${UBUNTU_IP1} -v OPENV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
#   -v PKG_TYPE:DOCKER  \
#   -v VALGRIND:True \
#   "fs/TestCases/InstallerScript/PackageUninstall.robot"

# Combine output
rebot --name "Docker Tests" --output Docker_Output.xml  Output/*.docker.xml
rebot --name "Memory Test" --output Final_Output.xml  *_Output.xml
