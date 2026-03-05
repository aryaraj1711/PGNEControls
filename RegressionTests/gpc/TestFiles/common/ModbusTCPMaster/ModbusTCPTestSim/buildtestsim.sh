# echo "Building testmodbusserver docker image"
# docker build -t testmodbusserver:V1 .
# # docker run --name testserver -d --network host agentsnmp 8989
# sleep 3

#!/bin/bash

img_name="testmodbusserver:V1"
rep_link="192.168.100.217:5000"

echo "building docker image..."
docker build -t $img_name .

# optionally to save the image locally uncomment the lines below
echo "saving docker image..."
docker save $img_name | gzip > testmodbusserver.tar.gz

echo "pushing image to docker repo..."
docker tag $img_name $rep_link/$img_name
docker push $rep_link/$img_name

echo "removing image tagged during build..."
docker rmi -f $img_name
docker rmi -f $rep_link/$img_name

# docker run command
# docker run -d --rm -it --name modbus-server-docker modbus-server-docker:V1 --network host
sleep 3