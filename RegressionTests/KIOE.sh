#!/bin/bash
helpFunction()
{
   echo ""
   echo "Usage: $0 -d DeviceIP -u Username -p Password -i TestPlanID -b TestBuildName -f TestPlatformId -s DeviceSSHPort -c SysCmdType -t ProtocolTags"
   echo -e "\t-d Device IP"
   echo -e "\t-u Device Username"
   echo -e "\t-p Device Password"
   echo -e "\t-i Test Plan ID"
   echo -e "\t-b Test Build Name"
   echo -e "\t-f Test Platform ID"
   echo -e "\t-s Device ssh port"
   echo -e "\t-c Device command type"
   echo -e "\t-t Protocol Tags to include"
   exit 1 # Exit script after printing help
}

while getopts "d:u:p:i:b:f:s:c:t:" opt
do
   case "$opt" in
      d ) UBUNTU_IP1="$OPTARG" ;;
      u ) UBUNTU_IP1_USER="$OPTARG" ;;
      p ) UBUNTU_IP1_PWD="$OPTARG" ;;
      i ) TestPlanId="$OPTARG" ;;
      b ) TestBuildName="$OPTARG" ;;
      f ) TestPlatformId="$OPTARG" ;;
      s ) SSH_PORT="$OPTARG" ;;
      c ) SYSCMDTYPE="$OPTARG" ;;
      t ) INCLUDETAGS="$OPTARG" ;;
      ? ) helpFunction ;; # Print helpFunction in case parameter is non-existent
   esac
done

# Print helpFunction in case parameters are empty
if [ -z "$UBUNTU_IP1" ] || [ -z "$UBUNTU_IP1_USER" ] || [ -z "$TestPlanId" ] || [ -z "$TestBuildName" ] || [ -z "$TestPlatformId" ]
then
   echo "Some or all of the parameters are empty";
   helpFunction
fi


#UBUNTU_IP1=192.168.100.18
#UBUNTU_IP1_USER=user
#UBUNTU_IP1_PWD=kalki
#SSH_PORT=22

SeverUrl=http://192.168.100.245:8888/lib/api/xmlrpc/v1/xmlrpc.php
TestlinkAccessKey=060bc8da9f407e503bf0d3006937e3a7
#TestPlanId=15740
#TestBuildName=MUT1
#TestPlatformId=23

ASAN="${ASAN:-false}"
rm -rf DEB_Output
mkdir -p DEB_Output

python3 Libs/DCCP_Connectivity/getfirmwareinfo.py ${UBUNTU_IP1} > info.txt
DCCP_VERSION=$(cat info.txt | grep "DCCP Version")
GPC_VERSION=$(cat info.txt | grep "GPC  Version")

echo -e "\033[0;32mDEVICE_IP     : " ${UBUNTU_IP1}          "\033[0m"       
echo -e "\033[0;32mSSH_PORT      : " ${SSH_PORT}            "\033[0m"
echo -e "\033[0;32mSIMULATOR_IP  : " ${SIMULATOR_IP}        "\033[0m"
echo -e "\033[0;32mSSH_PORT      : " ${SIMULATOR_SSH_PORT}  "\033[0m"
echo -e "\033[0;32mDCCP_VERSION  : " ${DCCP_VERSION:14:17}  "\033[0m"
echo -e "\033[0;32mGPC_VERSION   : " ${GPC_VERSION:14:17}   "\033[0m"
echo -e "\033[0;32mSYSCMDTYPE    : " ${SYSCMDTYPE}          "\033[0m"

# robot argument for keyword logging
# --listener fs/Libs/LogKeywords.py

#--listener TestLink/updateTestLogger.py
# Debian
#robot --name "Install and license - Debian" --output DEB_Output/01_DEB_Package.deb.xml \
#  --exclude not_ready --include package_debian \
#  -v DEV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
#  -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
#  -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v OPENV_IP:${UBUNTU_IP1} -v PKG_TYPE:DEB -v INSTALL_REQUIRED:True \
#  -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} -v SYS_CMD_TYPE:GENERIC \
#  "fs/TestCases/InstallerScript/Package.robot"

#echo ${SeverUrl}

# #####################CleanUp Simulator system and remove tmp files##########################################################
robot -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
   -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} \
   "cleanup/cleanup.robot"
# ############################################################################################################################

robot --name "GPC" --output DEB_Output/02_DEB_gpc.deb.xml \
  --exclude not_ready --skip QL --include ${INCLUDETAGS} \
  --listener "TestLink/updateTestLogger.py;server_url=${SeverUrl};TestlinkAccessKey=${TestlinkAccessKey};TestPlanId=${TestPlanId};TestBuildName=${TestBuildName};TestPlatformId=${TestPlatformId}" \
  -v DEV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
  -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
  -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v OPENV_IP:${UBUNTU_IP1} -v PKG_TYPE:DEB -v LicFileLocation:${HOMELOCATION} \
  -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} -v SYS_CMD_TYPE:${SYSCMDTYPE} -v nonPersistant_server:False -v ASAN:False\
  --argumentfile argument_gpc.robot

#robot --name "DCCP" --output DEB_Output/03_DEB_dccp.deb.xml \
   #--exclude not_ready --include ${INCLUDETAGS} \
   #--listener "TestLink/updateTestLogger.py;server_url=${SeverUrl};TestlinkAccessKey=${TestlinkAccessKey};TestPlanId=${TestPlanId};TestBuildName=${TestBuildName};TestPlatformId=${TestPlatformId}" \
   #-v DEV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
   #-v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
   #-v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v OPENV_IP:${UBUNTU_IP1} -v PKG_TYPE:DEB -v LicFileLocation:${HOMELOCATION} -v ASAN:False\
   #-v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} -v SYS_CMD_TYPE:${SYSCMDTYPE} \
   #--argumentfile argument_dccp.robot

#robot --name "Uninstall - Debian" --output DEB_Output/04_DEB_PackageUninstall.deb.xml \
#  --exclude not_ready --include package_debian \
#  -v DEV_IP:${UBUNTU_IP1} -v USERNAME:${UBUNTU_IP1_USER} -v PASSWORD:${UBUNTU_IP1_PWD} \
#  -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
#  -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v OPENV_IP:${UBUNTU_IP1} -v PKG_TYPE:DEB \
#  -v DEV_PORT:${SSH_PORT} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} -v SYS_CMD_TYPE:GENERIC -v ASAN:False\
# "fs/TestCases/InstallerScript/PackageUninstall.robot"

#rebot --name "Debian Tests" --output Debian_Output.xml  DEB_Output/*.deb.xml
# #####################CleanUp Simulator system and remove tmp files##########################################################
robot -v EXT_DEV_IP:${SIMULATOR_IP} -v EXT_DEV_USERNAME:${SIMULATOR_USER} \
   -v EXT_DEV_PASSWORD:${SIMULATOR_PWD} -v EXT_DEV_PORT:${SIMULATOR_SSH_PORT} \
   "cleanup/cleanup.robot"
# ############################################################################################################################

rebot --name "Tests on ${UBUNTU_IP1}" --metadata "${DCCP_VERSION}" --metadata "${GPC_VERSION}" --output Final_Output.xml  DEB_Output/*.deb.xml