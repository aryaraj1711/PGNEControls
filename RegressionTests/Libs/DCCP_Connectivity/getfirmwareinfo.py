from DccpConnectivity import ConnectToDccp 
from DccpConnectivity import GetCoAPData
from DccpConnectivity import DisconnectFromDCCP
import sys

def main():
    try:
        ipaddr = sys.argv[1]
        port = 5683

        ConnectToDccp(ipaddr,port)

        version = GetCoAPData(9)

        print("DCCP Version : " + str(version['DT']['VER'][0]['DCP']))
        print("GPC  Version : " + str(version['DT']['VER'][0]['GPC']))

        if(version['DT']['VER'][0]['GPC'] == "NA"):
            print("Status : 0")
        else:
            print("Status : 1")

        DisconnectFromDCCP()
    except Exception as e:
        print(e)
        DisconnectFromDCCP()


if __name__ == '__main__':
    main()