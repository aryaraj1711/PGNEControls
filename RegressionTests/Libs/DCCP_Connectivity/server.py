import socket
import threading
import logging
import time
import binascii
import select

#from DccpConnectivity import  ConnectToDccp,   PostCoAPData,DisconnectFromDCCP, GetHashOfFile, PutCoAPFile, PostCoAPData
from DccpConnectivity import GetHashOfFile


port = 11100
true = 1
client_sock_info = 0
client_sock_gpcData = 0
timerArg = 0
mytimerarg = 0

class myTimeArgclass:
    myTrArg = 0
    def setValue(self):
        print('set value function is called')
        self.myTrArg = 1
    def reSetValue(self):
        self.myTrArg = 0


def timerCallback(arg):
    print('timer callback is hit')
    arg.setValue()



def handle_client_connection():
    global client_sock_info, client_sock_gpcData

    request = client_sock_info.recv(21)
    print('myval is',  request[0].encode('hex'))
    if request[0].encode('hex') == '00':
        print('channel open frame recvd')
    else:
        return -1
    length = len(request)
    if length == 21:
        print('complete frame recvd')
    else:
        return -1
    if request[1].encode('hex') == '00':
        print('Port Forwarding channel type')
    else:
        return -1
    if request[2].encode('hex') == '01':
        print('IPV4 connection')
    else:
        return -1
    if request[7].encode('hex') == '2b':
        if request[8].encode('hex') == '5c':
            print('Expected port number of infoservice')
        else:
            return -1
    else:
        return -1
    new_str = ""
    for i in request:
        new_str += "0x%s " % (i.encode('hex'))

    print(new_str)
    logging.info(request)
    #client_sock_info.send('ACK!')
    #client_sock_info.close()

def handle_RebootService():
    global client_sock_info, client_sock_gpcData,timerArg
    client_sock = client_sock_info
    dataLen =0
    timerArg = 0
    objTimer = myTimeArgclass()
    objTimer.reSetValue()
    needAccept = 1
    if needAccept == 1:
        ret = handle_accept_connection(Gserver)
        if ret == 0:
            needAccept = 0


    t = threading.Timer(30, timerCallback,[objTimer])
    t.start()
    while 1:
        if objTimer.myTrArg == 1:
            client_sock_info.close()
            return -1
        if needAccept == 1:
            ret = handle_accept_connection(Gserver)
            if ret == 0:
                needAccept = 0
                continue
            else:
                print('temparg value is', objTimer.myTrArg)
                continue
        len = parseInfoHeader(client_sock, 60)
        if len == 1:
            request =client_sock_info.recv(1)
            fnCode = int(request.encode('hex'),16)
            if fnCode != 0x01:
                continue
            else:
                break;
        elif len < 0:
            needAccept = 1
            print('i got fn code my place')
            print('temparg value is 1', objTimer.myTrArg)
            continue
        else:
            request =client_sock_info.recv(len-1)
            print('i got fn code my place 2')
            print('temparg value is 2', objTimer.myTrArg)
            continue
        #justflush
    #request =client_sock_info.recv(len)
    client_sock_info.close()
    t.cancel()
    return 1

def handle_verifyHashService(mypath):

    global client_sock_info, client_sock_gpcData,Gserver
    tempArg = 0
    needAccept = 1
    client_sock = client_sock_info
    dataLen =0
    match = 0
    timerArg = 0
    #time.sleep(30)
    objTimer = myTimeArgclass()
    objTimer.reSetValue()
    t = threading.Timer(30, timerCallback,[objTimer])
    t.start()
    while 1:

        if objTimer.myTrArg == 1:
            client_sock_info.close()
            return -1
        if needAccept == 1:
            ret = handle_accept_connection(Gserver)
            if ret == 0:
                needAccept = 0
            else:
                print('temparg value is', objTimer.myTrArg)
                continue

        len = parseInfoHeader(client_sock, 60)
        if len == 66:
            print('receiving fn code')
            request =client_sock_info.recv(1)
            fnCode = int(request.encode('hex'),16)
            print('Func Code:',request.encode('hex'))
            if fnCode != 0x04:
                #client_sock_info.close()
                return -1
            #upload status
            print('receiving upload status')
            request =client_sock_info.recv(1)
            print('Upload Status:',request.encode('hex'))
            len = len-2
            print('GOT len',len)
            request =client_sock_info.recv(len)
            print('read pending butes')
            #mypath = '../../Files/ConfigWrapperToDownload.tar.gz'
            match = verifyHash(request,len,mypath )
            if match == 1:
                break
        elif len < 0:
            needAccept = 1
            print('i got fn code my place')
            print('temparg value is 1', objTimer.myTrArg)
            continue
        else:
            continue
    #client_sock_info.close()
    client_sock_info.close()
    t.cancel()
    if match == 1:
        return 1
    else:
        return -1

def verifyHash(request,len,filepath ):
    match =0
    hash = GetHashOfFile(filepath)
    print('created hash',len)
    for i in range(len):
        print('comparevalues here', hash[i].encode('hex'))
        print('comparevalues their', request[i].encode('hex'))

        if int(hash[i].encode('hex'),16) == int(request[i].encode('hex'),16):
            match = 1
            continue
        else:
            match =0
            break

    print('match value is',match)
    return match

def parseInfoHeader(sockHandle,time):

    tempArg = 0
    global client_sock_info
    global mytimerarg
    print('Starting timer')
    mytimerarg = 0
    tempArg = 0
    objTimer = myTimeArgclass()
    objTimer.reSetValue()
    t = threading.Timer(30, timerCallback,[objTimer])
    t.start()
    print('in fn parseInfoHeader')
    while 1:
        if objTimer.myTrArg == 1:
            return 0
        try:
            print('trying recv first byte')
            try:
                ready_to_read, ready_to_write, in_error = select.select([client_sock_info,], [client_sock_info,], [], 5)
            except select.error:
                client_sock_info.shutdown(2)
                client_sock_info.close()
                print('select error got place 1')
                t.cancel()
                return -1

            tempByte = client_sock_info.recv(1)
            print('recvd first byte')
            if tempByte == '':

                #close connection
                t.cancel()
                client_sock_info.shutdown(2)
                client_sock_info.close()
                t.cancel()
                return -1

            if int(tempByte.encode('hex'),16)== 0x9b:
                print('my byteis',tempByte.encode('hex'))
                #request += tempByte
                try:
                    print('trying recv 2nd byte')
                    try:
                        ready_to_read, ready_to_write, in_error = select.select([client_sock_info,], [client_sock_info,], [], 5)
                    except select.error:
                        client_sock_info.shutdown(2)
                        client_sock_info.close()
                        print('select error got place 2')
                        t.cancel()
                        return -1
                    tempByte = client_sock_info.recv(1)
                    if int((tempByte.encode('hex')),16)== 0x01:
                        print('byte',tempByte.encode('hex'))
                        #request += tempByte
                        try:
                            print('trying recv third byte')
                            try:
                                ready_to_read, ready_to_write, in_error = select.select([client_sock_info,], [client_sock_info,], [], 5)
                            except select.error:
                                client_sock_info.shutdown(2)
                                client_sock_info.close()
                                print('select error got place 3')
                                t.cancel()
                                return -1
                            tempByte = client_sock_info.recv(1)
                            if int((tempByte.encode('hex')),16)== 0x00:
                                print('byte ',tempByte.encode('hex'))
                                #request += tempByte
                                try:
                                    print('trying recv transaction ID bytes')
                                    try:
                                        ready_to_read, ready_to_write, in_error = select.select([client_sock_info,], [client_sock_info,], [], 5)
                                    except select.error:
                                        client_sock_info.shutdown(2)
                                        client_sock_info.close()
                                        print('select error got place 4')
                                        t.cancel()
                                        return -1
                                    tempByte = client_sock_info.recv(4)
                                    print('byte ',tempByte[0].encode('hex'))
                                    print('byte ',tempByte[1].encode('hex'))
                                    print('byte ',tempByte[2].encode('hex'))
                                    print('byte ',tempByte[3].encode('hex'))
                                    #Just Printing
                                    try:
                                        print('trying recv length bytes')
                                        tempByte = client_sock_info.recv(2)
                                        print('byte ',tempByte[0].encode('hex'))
                                        print('byte ',tempByte[1].encode('hex'))
                                        if tempByte.encode('hex') == '00':
                                            #close connection
                                            t.cancel()
                                            return 0
                                        len = 0
                                        len = int(tempByte.encode('hex'),16)
                                        print('Length is ',len)
                                        #request += tempByte
                                        break
                                    except Exception as e:
                                        print (e)
                                        #close connection
                                        t.cancel()
                                        return 0
                                except Exception as e:
                                    print (e)
                                    #close connection
                                    t.cancel()
                                    return 0
                            elif tempByte.encode('hex') == '00':
                                #close connection
                                t.cancel()
                                return 0
                            else:
                                if objTimer.myTrArg == 1:
                                    #close connection
                                    t.cancel()
                                    return 0
                                else:
                                    continue
                        except Exception as e:
                            print (e)
                            #close connection
                            t.cancel()
                            return 0
                    elif tempByte.encode('hex') == '00':
                        #close connection
                        t.cancel()
                        return 0
                    else:
                        if objTimer.myTrArg == 1:
                            #close connection
                            t.cancel()
                            return 0
                        else:
                            continue
                except Exception as e:
                    print (e)
                    #close connection
                    t.cancel()
                    return 0
            elif tempByte.encode('hex') == '00':
                if objTimer.myTrArg == 1:
                    #close connection
                    t.cancel()
                    return 0
                else:
                    continue
            else:
                if objTimer.myTrArg == 1:
                    #close connection
                    t.cancel()
                    return 0
                else:
                    continue
        except Exception as e:
            print (e)
            print('printed my exception')
            #close connection
            t.cancel()
            return 0
    print('Length is 2nd time ',len)
    t.cancel()
    return len

def handle_startupService():
    #here we r just verifying the fn code, not the data in the frame
    global client_sock_info, client_sock_gpcData, Gserver
    client_sock = client_sock_info
    global timerArg
    tempArg = 0
    Kalive = 0
    Hash = 0
    NMS = 0
    len =0
    needAccept = 1
    print('in fn handle_KeepaliveServicee')
    #for i in range(1,3):
    print('Starting timer')
    timerArg = 0
    tempArg = 0
    objTimer = myTimeArgclass()
    objTimer.reSetValue()
    t = threading.Timer(30, timerCallback, [objTimer])
    t.start()


    while(Kalive==0 or Hash ==0 or NMS == 0):
        if objTimer.myTrArg == 1:
            client_sock_info.close()
            return -1
        if needAccept == 1:
            ret = handle_accept_connection(Gserver)
            if ret == 0:
                needAccept = 0
            else:
                print('temparg value is', objTimer.myTrArg)
                continue
        print('Search for header of info service packet')
        len = parseInfoHeader(client_sock, 60)
        print('Search for header of info service packet',len)


        print('recvd expected header')
        if len > 0:
            print('recvd expected length field')
            request = client_sock_info.recv(len)
            print('recvd expected length field 2')
            if request == '':
                needAccept = 1
                client_sock_info.close()
                continue
            fnCode = int((request[0].encode('hex')),16)
            if fnCode == 0x03:
                print('recvd expected function code keepalive')
                Kalive = 1
                continue

            elif fnCode == 0x04:
                print('recvd expected function code hash')
                Hash = 1
                continue

            elif fnCode == 0x05:
                print('recvd expected function code NMS')
                NMS = 1
                continue

            else:

                print('Nothing Recvd next place',fnCode)
                continue


        elif len == -1:
            client_sock_info.close()
            needAccept = 1
            continue

        elif len == 0:
            continue
    #sleep for the next frame to receive
    #time.sleep(60)
    if Kalive == 1 and Hash == 1 and NMS == 1:
        #client_sock_info.close()
        t.cancel()
        return 1
    else:
        t.cancel()
        return -1

def handle_accept_connection(server,):

    global client_sock_info

    logging.basicConfig(level=logging.DEBUG,format='%(asctime)s:%(levelname)s:%(name)s:%(message)s',filename="pushedData.log",filemode='a')
    readable, writable, exceptional = select.select([server,], [], [],10)
    for s in readable:
        if s is server:
            client_sock_info, address = server.accept()
            client_sock_info.setblocking(1)
            print('accept call returned')

            if client_sock_info == 0:
                return -1
            else:
                return 0
    print('accept call returned -1')
    return -1




def server_listen(bind_ip, bind_port):
    global Gserver
    Port = int(bind_port)
    Gserver = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    Gserver.setblocking(0)
    Gserver.bind((bind_ip, Port))
    Gserver.listen(1)  # max backlog of connections
    print(('listen port ',bind_port))

    print('Listening on {}:{}'.format(bind_ip, Port))
    #client_handler = threading.Thread(target=handle_accept_connection,args=(Gserver,))
    #client_handler.start()
    #while True:
    time.sleep(1)
    print('sleeping 5 sec here')




def main():
    print('my main fn')
    server_listen('0.0.0.0',11100)
    ConnectToDccp('192.168.100.30', 5683)
    PutCoAPFile(1,  '../../Files/ConfigWrapperToDownload.tar.gz')
    DisconnectFromDCCP
    ConnectToDccp('192.168.100.30', 5683)
    PostCoAPData(104)
    DisconnectFromDCCP
    handle_verifyHashService('../../Files/ConfigWrapperToDownload.tar.gz')

if __name__ == "__main__":
    main()
