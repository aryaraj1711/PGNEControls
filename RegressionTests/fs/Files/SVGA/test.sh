#!/bin/bash

set -e
 
echo Running sync-connect:vga-test
CID=$(docker run -d -p 1081:1081/tcp sync-connect:vga-test)

echo $CID > cid.txt

echo Copying SvgaBundle.zip
docker exec $CID mkdir /var/run/boxer
docker cp SvgaBundle.zip $CID:/var/run/boxer/SvgaBundle.zip

echo Installing SvgaBundle.zip
docker exec $CID /usr/local/kalki/bin/run.sh install

echo Started successfully. 
