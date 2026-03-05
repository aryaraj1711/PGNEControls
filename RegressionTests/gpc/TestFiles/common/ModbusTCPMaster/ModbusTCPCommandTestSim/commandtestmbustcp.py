import socket
import os
import sys

#sample read request   -   00 00 00 00 00 06 01 04 00 01 00 01

                        #  00 00 00 00 00 06 01 03 00 01 00 02 

#sample read response  -   00 00 00 00 00 05 01 04 02 00 00

                        #  00 00 00 00 00 07 01 03 04 00 00 00 00 
                         
                        #  00 19 00 00 00 07 01 03 04 00 00 02 00


# sample write request -  00 F8 00 00 00 06 01 06 00 05 00 63 

#sample write response -  00 F8 00 00 00 06 01 06 00 05 00 63 

HOST='0.0.0.0'
PORT=int(os.getenv("simport"))
# PORT=1666
MODE=int(os.getenv("simmode"))                   # Mode 1- Command Transaction ID mismatch and Mode 2- Command Transaction ID match and Functioncode mismatch
# MODE=1
readrespval=int(os.getenv("simreadval"))
# readrespval=25
INCREMENT=25
ReadRspBytes=['00','00','00','07','01','03','04','00','00']
req=[]
resp=[]

commandReqCount = 0 

with socket.socket(socket.AF_INET,socket.SOCK_STREAM) as s:
    s.bind((HOST,PORT))
    s.listen()
    s.settimeout(60)
    conn,addr=s.accept()
    with conn:
        print(f"connected by {addr}")
        while True:
            req=[]
            resp=[]
            while True:
                data=conn.recv(1024).hex()
                print(data)
                # print(MODE)
                if (len(data)==24):
                    break

            print(bytes.fromhex((data)))        
            for i in range(0,24,2):
                req.append(data[i:i+2])    
                # if not data:
                #     break
            print(req[0],req[1])

            if req[7]=='06':
                commandReqCount+=1
                if commandReqCount==1:
                    print("The first command request is : ",end="")
                    print(req)
                    if (MODE==1):
                        Trnsid=(int(str(req[0]+req[1]),16)+INCREMENT).to_bytes(2,'big').hex()
                        print(Trnsid)
                        resp.append(Trnsid[0:2])
                        resp.append(Trnsid[2:])
                        resp.extend(req[2:])
                        print("The first command response for mode 1 is : ",end="")
                        print(resp)
                        resp=''.join([str(elem) for elem in resp])
                        conn.sendall(bytes.fromhex(resp))
                    elif(MODE==2):
                        print()
                        req[7]='03'
                        print("the first command response for mode 2 is : ",end="")
                        print(req)
                        req=''.join([str(elem) for elem in req])
                        conn.sendall(bytes.fromhex(req))

                elif(commandReqCount==2):
                    print("The second command request is : ",end="")
                    print(req)
                    print("The second command response for mode "+ str(MODE)+" is : ",end="")
                    print(req)
                    req=''.join([str(elem) for elem in req])
                    conn.sendall(bytes.fromhex(req))
                    conn.close()

            elif req[7]=='03':
                print("the read request is: ", end="")
                print(req)
                resp.extend(req[0:2])
                resp.extend(ReadRspBytes)
                hex_string = '{:04X}'.format(readrespval)
                hexvaluepairs = [hex_string[i:i+2] for i in range(0, len(hex_string), 2)]
                print("The hex pair is :",end="")
                print(hexvaluepairs)
                resp.extend(hexvaluepairs)
                print("the read response is: ", end="")
                print(resp)
                resp=''.join([str(elem) for elem in resp])
                while True:
                    conn.send(bytes.fromhex(resp))
                    break
            if(commandReqCount ==2):
                sys.exit(25)
                break

    print("Outside the connection")
        

            


