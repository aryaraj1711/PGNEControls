#!/bin/bash

if [ $# -ne 2 ]; then
    echo "Usage: $0 <kcb_file> <hostname>"
    echo "Usage: $0 7500019KA2301P00004_Cloud_Connectivity.kcb testall.kalki.io"
    exit 1
fi

zip_file=$1
hostname=$2

if [ ! -f "$zip_file" ]; then
    echo "Error: $zip_file not found"
    exit 1
fi

openssl genpkey -algorithm RSA -out rootCA.key &>> ./output.log
openssl req -x509 -new -key rootCA.key -out rootCA.pem -subj "/CN=test.com" -days 365 &>> ./output.log
openssl genpkey -algorithm RSA -out client.key &>> ./output.log
openssl req -new -key client.key -out client.csr -subj "/CN="$hostname &>> ./output.log
openssl x509 -req -in client.csr -CA rootCA.pem -CAkey rootCA.key -CAcreateserial -out client.pem -days 365 &>> ./output.log
openssl pkcs12 -export -in rootCA.pem -inkey rootCA.key -out Test.p12 >> ./output.log

echo "unzipping cloud bundle..."
unzip -o "$zip_file" &>> ./output.log

rm -rf HttpsTrustStore.p12
mv Test.p12 HttpsTrustStore.p12

echo "generating new cloud bundle..."
zip "Modified_"$zip_file HttpsTrustStore.p12 DCUCloudAuth.p12 Manifest.xml Signer.p12 &>> ./output.log

mkdir output
mv "Modified_"$zip_file output/
mv client.key output/alice.key
mv client.pem output/alice_ca.pem

rm -rf rootCA.key rootCA.pem client.csr Test.p12 rootCA.key DCUCloudAuth.p12 HttpsTrustStore.p12 Manifest.xml rootCA.srl Signer.p12
