#!/bin/bash

set -e

docker build  -t portforwarder_builder:V1 .
chmod +x createPyinstallBinary.sh
docker run --rm -v  $PWD:/home/user/portforwarder portforwarder_builder:V1

echo "binary created portFwder"
