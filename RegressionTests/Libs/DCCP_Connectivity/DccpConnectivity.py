import LicenseHandler as lh
import socket, ssl
import time
import struct
import os
import sys
from cbor2 import *
from CoAPthon_TCP.coapthon.client.helperclient import HelperClient
import hashlib
import tarfile, zipfile

ssl_sock = None
IPAddr = None
Port = None
client = None
destinationAddress = "127.0.0.1"

__all__ = ['ConnectToDccp', 'DisconnectFromDCCP', 'GetCoAPData', 'GetCoAPDataWithArgs', 'PutCoAPData','PostCoAPData','PingTest','PingOffTest','GetCoAPFile','PutCoAPFile','GetHashOfFile','ConnectToDccp_RBAC']

def ConnectToDccp(ipaddr,port,cert="UserLicMain.zip",passwd="sa",flag=0):
    global ssl_sock, IPAddr, Port, client,destinationAddress

    if flag:
        if ssl_sock is not None:
            DisconnectFromDCCP()
        try:
            IPAddr = ipaddr
            Port = int(port)
            ssl_sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            ssl_sock.settimeout(10)
            ssl_sock.connect((ipaddr, 1080))
            InitializeSocket(Port)
            client = HelperClient(server=(IPAddr, Port), sock=ssl_sock)
        except Exception as e:
            print (e)
            return False
    else:

        IPAddr = ipaddr
        if port is None:
            Port = 5683
        else:
            Port = int(port)
        try:
            if ssl_sock is not None:
                DisconnectFromDCCP()
            if (cert is not None) and (passwd is not None):
                lh.getusercloudauthpem(cert, passwd)

            s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            ssl_sock = ssl.wrap_socket(s,
                           cert_reqs=ssl.CERT_NONE,
                           certfile=lh.UserLic,
                           ssl_version=ssl.PROTOCOL_TLSv1_2
                           )
            ssl_sock.settimeout(10)
            ssl_sock.connect((ipaddr, 1081))
            SendHelloMsg()
            InitializeSocket(Port)
            client = HelperClient(server=(IPAddr, Port), sock=ssl_sock)
        except Exception as e:
            print (e)
            return False
    return True


def ConnectToDccp_RBAC(ipaddr,port,cert,passwd="sa",flag=0):
    global ssl_sock, IPAddr, Port, client,destinationAddress

    if flag:
        if ssl_sock is not None:
            DisconnectFromDCCP()
        try:
            IPAddr = ipaddr
            Port = int(port)
            ssl_sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            ssl_sock.settimeout(10)
            ssl_sock.connect((ipaddr, 1080))
            InitializeSocket(Port)
            client = HelperClient(server=(IPAddr, Port), sock=ssl_sock)
        except Exception as e:
            print (e)
            return False
    else:

        IPAddr = ipaddr
        if port is None:
            Port = 5683
        else:
            Port = int(port)
        try:
            if ssl_sock is not None:
                DisconnectFromDCCP()
            if (cert is not None) and (passwd is not None):
                ret = lh.getusercloudauthpem(cert, passwd)
                if ret is False:
                    return False
            s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            ssl_sock = ssl.wrap_socket(s,
                           cert_reqs=ssl.CERT_NONE,
                           certfile=lh.UserLic,
                           ssl_version=ssl.PROTOCOL_TLSv1_2
                           )
            ssl_sock.settimeout(10)
            ssl_sock.connect((ipaddr, 1081))
            SendHelloMsg()
            InitializeSocket(Port)
            client = HelperClient(server=(IPAddr, Port), sock=ssl_sock)
        except Exception as e:
            print (e)
            return False
    return True

def dumpclean(obj):
    if type(obj) == dict:
        for k, v in list(obj.items()):
            if hasattr(v, '__iter__'):
                print(k)
                dumpclean(v)
            else:
                print('%s : %s' % (k, v))
    elif type(obj) == list:
        for v in obj:
            if hasattr(v, '__iter__'):
                dumpclean(v)
            else:
                print(v)
    else:
        print(obj)


def SendHelloMsg():
    global ssl_sock
    #Assuming Global Certificate
    helloMsg = bytearray([0x12,0x12,0x01,0x02])
    sendData(helloMsg,4)

    chunks = recvData(5)
    #chunks = convertStringToNumberList(chunks)
    if chunks[0] != 0x12 or chunks[1] != 0x12:
        raise RuntimeError("Invalid Hello Message reply Frame")
    if chunks[3] != 0x00 or chunks[4] != 0x00:
        raise RuntimeError ("Received error in Hello Msg" )


def InitializeSocket(port):
    global destinationAddress
    if port is None:
        raise RuntimeError("No Port specified")
    initial_data = bytearray([0x05,0x01,0x00])
    sendData(initial_data,3)
    resp = recvData(2)
    #resp = convertStringToNumberList(resp)
    if resp[1] != 0x00:
        raise RuntimeError("Socket Initialization Failure at first command.")

    initialization_data = bytearray([0x05,0x01,0x00,0x01])
    ipBytes = socket.inet_aton(destinationAddress)
    initialization_data.extend(ipBytes)
    #portBytes = str(port)
    initialization_data.extend(struct.pack(">H", port))
    #initialization_data.extend(portBytes[0])
    print (initialization_data)
    sendData(initialization_data,10)
    respData = recvData(10)
    #respData = convertStringToNumberList(respData)
    if respData[1] != 0x00:
        raise RuntimeError("Socket Initialization Failure at second command.")


def sendData(data, length):
    global ssl_sock
    if ssl_sock is None:
        raise RuntimeError("Remote Connection Not Established.")
    totalsent = 0
    while totalsent < length:
        sent = ssl_sock.send(data[totalsent:])
        if sent == 0:
            raise RuntimeError("socket connection broken")
        totalsent = totalsent + sent


def recvData(length):
    global ssl_sock
    if ssl_sock is None:
        raise RuntimeError("Remote Connection Not Established.")
    chunks = []
    bytes_recd = 0
    while bytes_recd < length:
        chunk = ssl_sock.recv(min(length - bytes_recd, 2048))
        if chunk == '':
            raise RuntimeError("socket connection broken")
        chunks.append(chunk)
        bytes_recd = bytes_recd + len(chunk)
    data = b''.join(chunks)
    return data


def GetCoAPData(cmdId,args=None):
    global ssl_sock, IPAddr, Port, client
    try:
        if args is not None:
            response = client.get('cmd?id='+str(cmdId)+'&args='+str(args), timeout=30)
        else :
            response = client.get('cmd?id='+str(cmdId), timeout=30)
        obj = loads(response.payload)
        dumpclean(obj)
        return obj
    except Exception as e:
        print (e)
        return

def GetCoAPDataWithArgs(cmdId,args):
    global ssl_sock, IPAddr, Port, client
    try:
        response = client.get('cmd?id='+str(cmdId)+'&'+str(args), timeout=30)
        obj = loads(response.payload)
        dumpclean(obj)
        return obj
    except Exception as e:
        print (e)
        return


def GetCoAPFile(cmdId,fileName):
    global ssl_sock, IPAddr, Port, client
    try:
        response = client.get('transfer?id='+str(cmdId),timeout=30)
        print(("Length of final Payload = "+str(len(response.payload))))
        f = open(fileName, 'wb')
        f.write(response.payload)
        f.close()
        return True
    except Exception as e:
        print (e)
        return False


def PutCoAPData(cmdId, payload):
    global ssl_sock, IPAddr, Port, client
    try:
        if payload is not None:
            if isinstance(payload,dict):
                message = dumps(payload)
            response = client.put('cmd?id='+str(cmdId), message, True,timeout=30)
        else:
            response = client.put('cmd?id='+str(cmdId), None, False,timeout=30)
        obj = loads(response.payload)
        dumpclean(obj)
        return obj
    except Exception as e:
        print (e)
        return

def PutCoAPFile(cmdId, fileName):
    global ssl_sock, IPAddr, Port, client
    try:
        if os.path.isfile(fileName):
            payload = open(fileName,'rb').read()
            if payload is not None:
                response = client.put('transfer?id=' + str(cmdId), payload, True,timeout=30)
                print(str(response))
                if "FORBIDDEN" in str(response):
                    print(str(response))
                    return 131
                fileHash = hashlib.sha256(payload).hexdigest()
                obj = PostCoAPFileHash(cmdId,fileHash)
                return obj
        else:
            return None
    except Exception as e:
        print (e)
        DisconnectFromDCCP()
        return None

def PostCoAPData(cmdId):
    global ssl_sock, IPAddr, Port, client
    try:
        response = client.post('cmd?id='+str(cmdId),None,timeout=30)
        obj = loads(response.payload)
        dumpclean(obj)
        return obj
    except Exception as e:
        print (e)
        return

def PostCoAPFileHash(cmdId,hash):
    global ssl_sock, IPAddr, Port, client
    try:
        response = client.post('transfer?id='+str(cmdId)+'&fh='+hash,None,timeout=300)
        obj = loads(response.payload)
        dumpclean(obj)
        return obj
    except Exception as e:
        print (e)
        return

def PingOffTest(WaitTime,ipaddr):
    global ssl_sock, IPAddr, Port, client

    IPAddr = ipaddr
    if (os.name == "posix"):
        ping_cmd = 'ping -c 1 '
    else:
        ping_cmd = 'ping -n 1 '
    #response = os.system("ping -c 1 " + IPAddr + " >/dev/null 2>&1")
    response = os.system(ping_cmd + IPAddr)

    if response == 0:
        print((IPAddr + ' : not offline.'))
    else:
        print((IPAddr + ' : is offline.'))
        return True

    sleep_wait = 1
    max_pingoff_wait = WaitTime
    count = 0
    while count < max_pingoff_wait and (os.system(ping_cmd + IPAddr) == 0):
        sys.stderr.write('.')
        time.sleep(sleep_wait)
        count += 1

    if count < max_pingoff_wait:
        print((IPAddr + ' : going offline successful!'))
        return True
    else:
        print((IPAddr + ' : going offline unsuccessful!'))
        return None
    return None



def PingTest(WaitTime,ipaddr):
    global ssl_sock, IPAddr, Port, client

    IPAddr = ipaddr
    if (os.name == "posix"):
        ping_cmd = 'ping -c 1 '
    else:
        ping_cmd = 'ping -n 1 '
    #response = os.system("ping -c 1 " + IPAddr + " >/dev/null 2>&1")
    response = os.system(ping_cmd + IPAddr)

    if response == 0:
        print((IPAddr + ' : Reboot successful!'))
        return True
    else:
        print((IPAddr + ' : Rebooting.'))

    sleep_wait = 1
    max_ping_wait = WaitTime
    count = 0
    while count < max_ping_wait and os.system(ping_cmd + IPAddr):
        sys.stderr.write('.')
        time.sleep(sleep_wait)
        count += 1

    if count < max_ping_wait:
        print((IPAddr + ' : Reboot successful!'))
        return True
    else:
        print((IPAddr + ' : Reboot un-successful!'))
        return None
    return None

def DisconnectFromDCCP():
    global ssl_sock, client
    try:
        if client is not None:
            client.stop()
        elif ssl_sock is not None:
            ssl_sock.shutdown(socket.SHUT_RDWR)
            ssl_sock.close()
            ssl_sock = None
        else:
            print("Socket is already closed.")
    except Exception as e:
        print(e)


def convertStringToNumberList(data):
    retData = []
    for a in data:
        retData.append(int(a.encode("hex"),16))
    return retData

def GetHashOfFile(filePath):
    try:
        if os.path.isfile(filePath):
            payload = open(filePath,'rb').read()
            if payload is not None:
                fileHash = hashlib.sha256(payload).hexdigest()
                return fileHash
        else:
            return None
    except Exception as e:
        print (e)
        return None

def get_params(fname, desired_command):
    with open(fname,"r") as f:
        content = f.read()
    for element in content.split('$'):
        element = element.replace('\n', ' ').strip()
        if not element:
            continue
        if ' ' in element:
            command, result = element.split(' ', 1)
        else:
            command, result = element, True
        if desired_command == command or desired_command == '${}'.format(command):
            return result


##def convertziptotar(source,destn):
##    zip = zipfile.ZipFile(source)
##    zip.extractall(destn)
##    filename = 'CONNM01KA1904000016'
##    tar_file = destn + '/' + filename + '.tar.gz'
##    with tarfile.open(tar_file, "w:gz") as tar:
##         #recr = path.isdir(destn)
##         #tar.add(destn,arcname="CONNM01KA1904000016")
##         tar.add(destn,arcname='/')


def main():
    try:
        #ConnectToDccp('192.168.100.77', 5683, "UserLicMain.zip", "sa")
        #GetCoAPData(9)
        #PutCoAPFile(18,"temp.xml")
        #PutCoAPData(101,None)
        #GetCoAPFile(1, "Config1.tar.gz")
        #PutCoAPFile(1, "Config1.tar.gz")
        #PostCoAPData(103)

        #PingOffTest(90,'192.168.100.52')
        PingTest(60,'192.168.100.50')
        #DNSCONFIG = {u"VN":1,u"RC":0,u"DT":[{u"NS":u"8.8.8.8"},{u"NS":u"12.45.67.8"},{u"NS":u"8.8.8.4"}]}
        #PutCoAPData(6,DNSCONFIG)
        #DisconnectFromDCCP()
    except KeyboardInterrupt as e:
        print((str(e)))
        DisconnectFromDCCP()
        exit(0)


if __name__ == "__main__":
    main()
