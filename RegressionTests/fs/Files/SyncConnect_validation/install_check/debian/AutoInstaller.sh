#!/bin/bash

vercomp () {
    echo $1
    echo $2
    if [[ $1 == $2 ]]
    then
        return 0
    fi
    local IFS=.
    local i ver1=($1) ver2=($2)
    # fill empty fields in ver1 with zeros
    for ((i=${#ver1[@]}; i<${#ver2[@]}; i++))
    do
        ver1[i]=0
    done
    for ((i=0; i<${#ver1[@]}; i++))
    do
        if [[ -z ${ver2[i]} ]]
        then
            # fill empty fields in ver2 with zeros
            ver2[i]=0
        fi
        if ((10#${ver1[i]} > 10#${ver2[i]}))
        then
            return 1
        fi
        if ((10#${ver1[i]} < 10#${ver2[i]}))
        then
            return 2
        fi
    done
    return 0
}

dpkg --add-architecture i386 
apt-get -y update
apt-get install -y \
libc6:i386 \
libcap-ng0:i386 \
libssl1.0.0:i386 \
libev4:i386 \
libexpat1:i386 \
libsqlite3-0:i386 \
libssh2-1:i386 \
zlib1g:i386 \
sudo \
libxml2:i386 \
unzip \
libsnmp30:i386 \
logrotate \
crontab \
cron \
libstdc++6:i386 \
libcap-ng0:i386 \
iproute2 \
locales \
rsyslog \
snmpd

if [[ $(which lsb_release) ]]; then 
    result1=$(lsb_release -rs)
    result2=18.04
    result1=$(lsb_release -rs)
    result2=18.04
    vercomp $result1 $result2
    if [[ $? -eq 2 ]];then
        apt-get -y install libcurl4-openssl-dev:i386
    else
        apt-get -y install libcurl3:i386
    fi
else 
    #containers might not come with lsb_release, They do come with /etc/lsb-release however
    version=$(cat /etc/lsb-release | grep DISTRIB_RELEASE | cut -d= -f2)
    echo "Installing curl for $version"
    if [[ $version > 18.03 ]]; then
        apt-get -y install libcurl3:i386
    else
        apt-get -y install libcurl4-openssl-dev:i386
    fi
fi

