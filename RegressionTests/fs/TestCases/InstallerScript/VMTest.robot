*** Settings ***
Library    SSHLibrary

*** Variables ***
${PROV_IP}              192.168.100.245
${VM_OS}               ubuntu/xenial32

*** Test Cases ***
Set Up VM
    [Setup]     Open Connection     ${PROV_IP}
    Login               root   kalki123
    Put File    ${CURDIR}/Files/Vagrantfile       /home/Vagrant/
    Put File    ${CURDIR}/Files/sshd_config       /home/Vagrant/
    Execute Command  dos2unix /home/Vagrant/Vagrantfile
    Execute Command  dos2unix /home/Vagrant/sshd_config
    Execute Command  dos2unix /home/Vagrant/Vagrantfile
    ${result}=  Execute Command  cd /home/Vagrant/;vagrant up;echo $?
    Should End With     ${result}   0
    ${result}=  Execute Command  cd /home/Vagrant/;vagrant reload;echo $?
    Should End With     ${result}   0
    [Teardown]  Close All Connections

Remove VM

    [Setup]     Open Connection     ${PROV_IP}
    Login               root   kalki123

    ${result}=  Execute Command  cd /home/Vagrant/;vagrant destroy -f;echo $?
    Should End With     ${result}   0
    Execute Command  cd /home/Vagrant/;rm -rf Vagrantfile sshd_config
    [Teardown]  Close All Connections



*** Comments ***
Set Up VM
    [Setup]     Open Connection     ${PROV_IP}
    Login               kalki   kalki
    Put File    ${CURDIR}/../Files/Vagrantfile       /home/kalki/
    Put File    ${CURDIR}/../Files/ExecuteVagrant.sh       /home/kalki/
    Execute Command  dos2unix /home/kalki/Vagrantfile    sudo=True    sudo_password=kalki
    Execute Command  dos2unix /home/kalki/ExecuteVagrant.sh    sudo=True    sudo_password=kalki
    Execute Command  chmod +x /home/kalki/ExecuteVagrant.sh    sudo=True    sudo_password=kalki
    Execute Command  bash /home/kalki/ExecuteVagrant.sh ${VM_OS}    sudo=True    sudo_password=kalki
    Execute Command  dos2unix /home/kalki/Vagrantfile     sudo=True    sudo_password=kalki
    Execute Command  cd /home/kalki
    Execute Command  vagrant up     sudo=True    sudo_password=kalki
    [Teardown]  Close All Connections

Remove VM

    [Setup]     Open Connection     ${PROV_IP}
    Login               kalki   kalki
    Execute Command  vagrant destroy     sudo=True    sudo_password=kalki
    Execute Command  cd /home/kalki
    Execute Command  rm -rf *.*     sudo=True    sudo_password=kalki
    [Teardown]  Close All Connections
