#!/bin/bash
chmod +x AutoInstaller.sh
./AutoInstaller.sh
yes | dpkg -i SyncConnectDependencyLibs.deb
yes | ACCEPTALL=1 dpkg -i SyncConnect.deb