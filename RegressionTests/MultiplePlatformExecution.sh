#!/bin/bash

TestPlanId=35799
TestBuildName=MUT1.1

GPC_TAGS=test123
# GPC_TAGS=protocol_*
DCCP_TAGS=settings_dccp_application_functionsORsettings_dccp_device_firewall_settingsORsettings_dccp_device_dns_settingsORsettings_dccp_device_time_settingsORsettings_dccp_device_ip_settings
TAGS=${GPC_TAGS}
FOLDER=GPC

DEVSSHPORT=22
# ECU1x51 ,SYNC2000 ,NOMUS ,GENERIC 

#Simulator device (MQTT broker, external simulators)
export SIMULATOR_IP=192.168.200.146
export SIMULATOR_USER=vagrant
export SIMULATOR_PWD=vagrant
export SIMULATOR_SSH_PORT=22
export HOMELOCATION=/home/${UBUNTU_IP1_USER}

# #Kioe-armel-NomusWiZES
#CMDTYPE=?
# ./KIOE.sh -d 192.168.200.144 -u root -p "kalki123" -i ${TestPlanId} -b ${TestBuildName} -f 44 -s ${DEVSSHPORT} -c NOMUS -t ${TAGS}
# mkdir -p Reports/NomusWiZES/${TestBuildName}/${FOLDER}/
# cp report.html Reports/armhf_ecu1251edgelink/${TestBuildName}/${FOLDER}/
# cp log.html    Reports/armhf_ecu1251edgelink/${TestBuildName}/${FOLDER}/

# #Kioe-armel-ICR3232
# CMDTYPE = ECU1x51
# ./KIOE.sh -d 192.168.200.147 -u root -p "kalki@123" -i ${TestPlanId} -b ${TestBuildName} -f 32 -s ${DEVSSHPORT} -c ECU1x51 -t ${TAGS}
# mkdir -p Reports/NomusWiZES/${TestBuildName}/${FOLDER}/
# cp report.html Reports/armhf_ecu1251edgelink/${TestBuildName}/${FOLDER}/
# cp log.html    Reports/armhf_ecu1251edgelink/${TestBuildName}/${FOLDER}/


# #Ubuntu20.04 : 192.168.100.18
CMDTYPE=GENERIC
./KIOE.sh -d 192.168.100.18 -u user -p kalki -i ${TestPlanId} -b ${TestBuildName} -f 37 -s ${DEVSSHPORT} -c ${CMDTYPE} -t ${TAGS}
mkdir -p Reports/x86_Ubuntu20.04/${TestBuildName}/${FOLDER}/
cp report.html Reports/x86_Ubuntu20.04/${TestBuildName}/${FOLDER}/
cp log.html    Reports/x86_Ubuntu20.04/${TestBuildName}/${FOLDER}/

# CMDTYPE=GENERIC
#Docker : 192.168.100.11 
CMDTYPE=GENERIC
./KIOE.sh -d 192.168.100.11 -u user -p kalki -i ${TestPlanId} -b ${TestBuildName} -f 29 -s ${DEVSSHPORT} -c ${CMDTYPE} -t ${TAGS}
mkdir -p Reports/x86_Docker/${TestBuildName}/${FOLDER}/
cp report.html Reports/x86_Docker/${TestBuildName}/${FOLDER}/
cp log.html    Reports/x86_Docker/${TestBuildName}/${FOLDER}/

# #RHEL9.1 : 192.168.100.39
CMDTYPE=GENERIC
./KIOE.sh -d 192.168.100.39 -u user -p kalki -i ${TestPlanId} -b ${TestBuildName} -f 41 -s ${DEVSSHPORT} -c ${CMDTYPE} -t ${TAGS}
mkdir -p Reports/x86_RHEL7.7/${TestBuildName}/${FOLDER}/
cp report.html Reports/x86_RHEL7.7/${TestBuildName}/${FOLDER}/
cp log.html    Reports/x86_RHEL7.7/${TestBuildName}/${FOLDER}/


#SYNC 2000M5 : 192.168.200.149 
CMDTYPE=SYNC2000
./KIOE.sh -d 192.168.200.149 -u root -p Root@123 -i ${TestPlanId} -b ${TestBuildName} -f 36 -s ${DEVSSHPORT} -c SYNC2000 -t ${TAGS}
mkdir -p Reports/armhf_SYNC2000M5/${TestBuildName}/${FOLDER}/
cp report.html Reports/armhf_SYNC2000M5/${TestBuildName}/${FOLDER}/
cp log.html    Reports/armhf_SYNC2000M5/${TestBuildName}/${FOLDER}/

#ECU-1251	200.142
# CMDTYPE=ECU1x51
#./KIOE.sh -d 192.168.200.142 -u root -p "" -i ${TestPlanId} -b ${TestBuildName} -f 31 -s ${DEVSSHPORT} -c ${CMDTYPE} -t ${TAGS}
#cp report.html Reports/armhf_ECU1251/
#cp log.html    Reports/armhf_ECU1251/

#Kioe-armhf-ecu1251edgelink
CMDTYPE=ECU1x51
./KIOE.sh -d 192.168.200.136 -u root -p "kalki123" -i ${TestPlanId} -b ${TestBuildName} -f 43 -s ${DEVSSHPORT} -c ECU1x51 -t ${TAGS}
mkdir -p Reports/armhf_ecu1251edgelink/${TestBuildName}/${FOLDER}/
cp report.html Reports/armhf_ecu1251edgelink/${TestBuildName}/${FOLDER}/
cp log.html    Reports/armhf_ecu1251edgelink/${TestBuildName}/${FOLDER}/

#############################################################################################
#Raspberry Pi V4 32Bit	200.150
# CMDTYPE=ECU1x51
# ./KIOE.sh -d 192.168.200.150 -u pi -p raspberry -i ${TestPlanId} -b ${TestBuildName} -f 22 -s ${DEVSSHPORT} -c ${CMDTYPE} -t ${TAGS}
# mkdir Reports/armhf_PiV4/${TestBuildName}/
# cp report.html Reports/armhf_PiV4/${TestBuildName}/
# cp log.html    Reports/armhf_PiV4/${TestBuildName}/

#Simulator device For 2310 and 2320 devices(MQTT broker, external simulators)
export SIMULATOR_IP=192.168.200.143
export SIMULATOR_USER=vagrant
export SIMULATOR_PWD=vagrant
export SIMULATOR_SSH_PORT=19528
export HOMELOCATION=/home/${UBUNTU_IP1_USER}
export DEVSSHPORT=19528

# #SYNC2310 : 192.168.200.127
# CMDTYPE=GENERIC
# ./KIOE.sh -d 192.168.200.127 -u ase -p Ase1.1 -i ${TestPlanId} -b ${TestBuildName} -f 21 -s 19528 -c ${CMDTYPE} -t ${TAGS}
# mkdir -p Reports/x86_SYNC2310/${TestBuildName}/${FOLDER}/
# cp report.html Reports/x86_SYNC2310/${TestBuildName}/${FOLDER}/
# cp log.html    Reports/x86_SYNC2310/${TestBuildName}/${FOLDER}/

# #SYNC2320 : 192.168.200.137
CMDTYPE=GENERIC
./KIOE.sh -d 192.168.200.137 -u ase -p Ase1.1 -i ${TestPlanId} -b ${TestBuildName} -f 39 -s 19528 -c ${CMDTYPE} -t ${TAGS}
mkdir -p Reports/x86_SYNC2310/${TestBuildName}/${FOLDER}/
cp report.html Reports/x86_SYNC2310/${TestBuildName}/${FOLDER}/
cp log.html    Reports/x86_SYNC2310/${TestBuildName}/${FOLDER}/