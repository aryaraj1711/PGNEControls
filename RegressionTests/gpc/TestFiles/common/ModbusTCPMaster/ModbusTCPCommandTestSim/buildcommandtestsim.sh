#!/bin/bash

img_name="commandtestmodbusserver:V1"
rep_link="192.168.100.217:5000"

echo "building docker image..."
docker build -t $img_name .

echo "saving docker image..."
docker save commandtestmodbusserver:V1 | gzip > commandtestmodbusserver.tar.gz

echo "pushing image to docker repo..."
docker tag $img_name $rep_link/$img_name
docker push $rep_link/$img_name

echo "removing image tagged during build..."
docker rmi -f $img_name
docker rmi -f $rep_link/$img_name

# docker run command
# docker run -d --rm -it --name commandtestmodbusserver commandtestmodbusserver:V1 --network host
sleep 3