from DccpConnectivity import ConnectToDccp 
from DccpConnectivity import PutCoAPFile
from DccpConnectivity import DisconnectFromDCCP
import glob
import sys

def main():
    try:
        ipaddr = sys.argv[1]
        port = 5683
        if sys.argv[3] == "True":
            updatefile = "ASAN-kioe-x86-generic-*.zip"
        else:
            updatefile = "kioe-x86-generic-*.zip"
        for file in glob.glob(str(sys.argv[2]) + '/' + updatefile):
            filename = file
        print(filename, file=sys.stderr)
        ConnectToDccp(ipaddr,port)
        ret = PutCoAPFile(4,filename)
        DisconnectFromDCCP()
    except Exception as e:
        print(e)
        DisconnectFromDCCP()

if __name__ == '__main__':
    main()