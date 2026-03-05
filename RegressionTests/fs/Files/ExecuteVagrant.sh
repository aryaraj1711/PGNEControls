
#!/bin/bash

distro=$1
sed -i "s|\$Distro_Name|$distro|g" Vagrantfile