import LicenseHandler as lh
import socket, ssl
import time
import struct
import os
import sys
import threading
import datetime

# from cbor2 import *
# from CoAPthon_TCP.coapthon.client.helperclient import HelperClient
# import hashlib
# import tarfile, zipfile
dir_path = os.path.dirname(os.path.abspath(__file__))
# FileDir = os.path.join(dir_path, "../../Files")
TempDir = os.path.join(dir_path, "../../gpc/Files/logs/")

lock = threading.Lock()

# ssl_sock = None
IPAddr = None
Port = 2400
client = None
destinationAddress = "127.0.0.1"

threadDict = {}

__all__ = ['StartTrafficMonitor', 'StopTrafficMonitor', 'retrievelog']


def StartTrafficMonitor(ipaddr, port, ch1, ch2, cert="UserLicMain.zip", passwd="sa", flag=0):
    global IPAddr, Port, client, destinationAddress
    global threadDict

    print("IP:", ipaddr, "Port:", port, "Channel1:", ch1, "Channel2:", ch2)
    if flag:
        # if ssl_sock is not None:
        #    DisconnectFromDCCP()
        try:
            IPAddr = ipaddr
            Port = int(port)
            ssl_sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            ssl_sock.settimeout(10)
            ssl_sock.connect((ipaddr, 1080))
            InitializeSocket(ipaddr, Port)
        except Exception as e:
            #print(e, file=sys.stderr)
            print (e)
            return False
    else:

        IPAddr = ipaddr
        if port is None:
            Port = 2400
        else:
            Port = int(port)
        try:
            # if ssl_sock is not None:
            #     DisconnectFromDCCP()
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
            thread = threading.Thread(target=traffMonThread, args=[ipaddr, ch1, ch2])
            threadDict[ipaddr] = (ssl_sock, thread)

            SendHelloMsg(ipaddr)
            InitializeSocket(ipaddr, Port)

            # Check whether the path for storing logs is present, else create.
            if(os.path.isdir(TempDir) == False):
                os.mkdir(TempDir)

            sendarray = struct.pack("xhh", int(ch1), int(ch2))
            sendData(ipaddr, sendarray[1:], 5)
            print("Starting Traffic Monitor thread...")
            thread.start()
            return True

        except Exception as e:
            #print(e, file=sys.stderr)
            print("INIT EXCEPTION")
            print(e)
            return False
    return True


def traffMonThread(ipaddr, ch1, ch2):
    global threadDict
    ch1FileName = TempDir + ipaddr + "_" + str(ch1) + ".log"
    ch2FileName = TempDir + ipaddr + "_" + str(ch2) + ".log"
    ch1file = open(ch1FileName, "w")
    ch2file = open(ch2FileName, "w")
    try:
        while True:
            lock.acquire()
            if ipaddr not in threadDict:
                break
            try:
                data = recvData(ipaddr, 4)
                #channelNo = struct.unpack('<H', data[0] + data[1])[0]
                #datalen = struct.unpack('<H', data[2] + data[3])[0]

                channelNo = int.from_bytes(data[0:2],"little")
                datalen   = int.from_bytes(data[2:4],"little")

                if datalen == 0:
                    lock.release()
                    continue
                data = recvData(ipaddr, datalen)
            except Exception as e:
                #print(e, file=sys.stderr)
                print("BREAK ON EXCEPTION")
                print(ipaddr)
                print (e)
                break
            lock.release()
            # print data
            if ch1 == channelNo:
                file = ch1file
            elif ch2 == channelNo:
                file = ch2file
            else:
                print("Continuing...")
                continue
            # print "writing to file",file
            file.write(data.decode('utf-8'))
            file.flush()
            os.fsync(file)

        # Close and delete files
        lock.release()
        print("Exiting Traffic Monitor Thread...")
        ch1file.close()
        ch2file.close()
        os.remove(ch1FileName)
        os.remove(ch2FileName)
        print("Traffic Monitor thread exited.")
    except KeyboardInterrupt as e:
        DisconnectFromDCCP(ipaddr)
        return False
    except Exception as e:
        #print(e, file=sys.stderr)
        print("OUTER EXCEPTION")
        print (e)
        return False


def retrievelog(ipaddr, chno):
    if(ipaddr in threadDict):
        chFileName = TempDir + ipaddr + "_" + str(chno) + ".log"
        print("Getting logs from ",chFileName)
        with open(chFileName, "r") as f:
            return f.read()
    else:
        print("Retrieve Log: IP Address not in dictionary. Possibly Traffic Monitor not started.")


def StopTrafficMonitor(ipaddr):
    global threadDict
    if(ipaddr in threadDict):
        thread = threadDict[ipaddr][1]
        sock = threadDict[ipaddr][0]
        DisconnectFromDCCP(ipaddr)
        # print >>sys.stderr,"Acquiring lock"
        # print >>sys.stderr,datetime.datetime.now()
        lock.acquire()
        # print >>sys.stderr,"Acquired lock"
        # print >>sys.stderr,datetime.datetime.now()
        threadDict.pop(ipaddr, None)
        lock.release()
        # print >>sys.stderr,"Waiting for thread join"
        # print >>sys.stderr,datetime.datetime.now()
        thread.join()
        # print >>sys.stderr,"Thread joined"
        # print >>sys.stderr, datetime.datetime.now()
    else:
        print("Stop Traffic Monitor: IP Address not in dictionary. Possibly Traffic Monitor not started.")





def ConnectToDccp_RBAC(ipaddr, port, cert, passwd="sa", flag=0):
    global ssl_sock, IPAddr, Port, client, destinationAddress

    if flag:
        if ssl_sock is not None:
            DisconnectFromDCCP(ipaddr)
        try:
            IPAddr = ipaddr
            Port = int(port)
            ssl_sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            ssl_sock.settimeout(10)
            ssl_sock.connect((ipaddr, 1080))
            InitializeSocket(ipaddr, Port)
            # client = HelperClient(server=(IPAddr, Port), sock=ssl_sock)
        except Exception as e:
            print (e)
            return False
    else:

        IPAddr = ipaddr
        if port is None:
            Port = 2400
        else:
            Port = int(port)
        try:
            if ssl_sock is not None:
                DisconnectFromDCCP(ipaddr)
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
            ssl_sock.connect((ipaddr, 1081))
            SendHelloMsg()
            InitializeSocket(ipaddr, Port)
            client = HelperClient(server=(IPAddr, Port), sock=ssl_sock)

        except Exception as e:
            #print(e, file=sys.stderr)
            print (e)
            return False
    return True


def SendHelloMsg(ipaddr):
    # global ssl_sock
    global threadDict
    ssl_sock = threadDict[ipaddr][0]
    # Assuming Global Certificate
    helloMsg = bytearray([0x12, 0x12, 0x01, 0x02])
    sendData(ipaddr, helloMsg, 4)

    chunks = recvData(ipaddr, 5)
    #chunks = convertStringToNumberList(chunks)
    if chunks[0] != 0x12 or chunks[1] != 0x12:
        raise RuntimeError("Invalid Hello Message reply Frame")
    if chunks[3] != 0x00 or chunks[4] != 0x00:
        raise RuntimeError("Received error in Hello Msg")


def InitializeSocket(ipaddr, port):
    global destinationAddress
    if port is None:
        raise RuntimeError("No Port specified")
    initial_data = bytearray([0x05, 0x01, 0x00])
    sendData(ipaddr, initial_data, 3)
    resp = recvData(ipaddr, 2)
    #resp = convertStringToNumberList(resp)
    if resp[1] != 0x00:
        raise RuntimeError("Socket Initialization Failure at first command.")

    initialization_data = bytearray([0x05, 0x01, 0x00, 0x01])
    ipBytes = socket.inet_aton(destinationAddress)
    initialization_data.extend(ipBytes)
    # portBytes = str(port)
    initialization_data.extend(struct.pack(">H", port))
    # initialization_data.extend(portBytes[0])
    print (initialization_data)
    sendData(ipaddr, initialization_data, 10)
    respData = recvData(ipaddr, 10)
    #respData = convertStringToNumberList(respData)
    if respData[1] != 0x00:
        raise RuntimeError("Socket Initialization Failure at second command.")


def sendData(ipaddr, data, length):
    # global ssl_sock
    global threadDict
    ssl_sock = threadDict[ipaddr][0]
    if ssl_sock is None:
        raise RuntimeError("Remote Connection Not Established.")
    totalsent = 0
    while totalsent < length:
        sent = ssl_sock.send(data[totalsent:])
        if sent == 0:
            raise RuntimeError("senddata: socket connection broken")
        totalsent = totalsent + sent


def recvData(ipaddr, length):
    global threadDict
    ssl_sock = threadDict[ipaddr][0]
    if ssl_sock is None:
        raise RuntimeError("Remote Connection Not Established.")
    chunks = []
    bytes_recd = 0
    while bytes_recd < length:
        time1 = str(datetime.datetime.now())
        chunk = ssl_sock.recv(min(length - bytes_recd, 2048))
        if chunk == '':
            time2 = str(datetime.datetime.now())
            timetaken = "Start time:"+ time1 +". End time:" + time2
            print(timetaken)
            raise RuntimeError("recvData: socket connection broken")
        chunks.append(chunk)
        bytes_recd = bytes_recd + len(chunk)
    data = b''.join(chunks)
    return data


def DisconnectFromDCCP(ipaddr):
    global client, threadDict
    ssl_sock = threadDict[ipaddr][0]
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


'''def convertStringToNumberList(data):
    retData = []
    for a in data:
        retData.append(int(a.encode("hex"), 16))
    return retData'''


def GetHashOfFile(filePath):
    try:
        if os.path.isfile(filePath):
            payload = open(filePath, 'rb').read()
            if payload is not None:
                fileHash = hashlib.sha256(payload).hexdigest()
                return fileHash
        else:
            return None
    except Exception as e:
        print (e)
        return None


def get_params(fname, desired_command):
    with open(fname, "r") as f:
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


def main():
    try:
        StartTrafficMonitor('192.168.100.87', 2400, 2, 1)
        time.sleep(5)
        log = retrievelog('192.168.100.87', 2)
        print(log)
        time.sleep(1)
        StopTrafficMonitor('192.168.100.87')
    except KeyboardInterrupt as e:
        exit(0)


if __name__ == "__main__":
    main()
