import socket
import os
import time

#sample request   -   00 00 00 00 00 06 01 04 00 01 00 01
#sample response  -   00 00 00 00 00 05 01 04 02 00 00

HOST='0.0.0.0'
PORT=int(os.getenv("simport"))
# HOST=os.getenv("simip")
MODE=int(os.getenv("simmode"))                   # Mode 1- Transaction ID mismatch and Mode 2- Transaction ID match
val=int(os.getenv("simval"))
RegVal=str('02')
INCREMENT=25
RspBytes=['00','00','00','05','01','04','02','00']
RspBytes.append(RegVal)
req=[]
resp=[]

with socket.socket(socket.AF_INET,socket.SOCK_STREAM) as s:
    s.bind((HOST,PORT))
    s.listen()
    conn,addr=s.accept()
    with conn:
        print(f"connected by {addr}")
        while True:
            data=conn.recv(1024).hex()
            print(data)
            print(MODE)
            if (len(data)==24):
                break
        print(bytes.fromhex((data)))        
        for i in range(0,24,2):
            req.append(data[i:i+2])    
            # if not data:
            #     break
        print(req[0],req[1])    
        if MODE==1:
            Trnsid=(int(str(req[0]+req[1]),16)+INCREMENT).to_bytes(2,'big').hex()
            print(Trnsid)
            resp.append(Trnsid[0:2])
            resp.append(Trnsid[2:])
            RspBytes[6] = f"{val:02x}"
            resp.extend(RspBytes)
            print(resp)
        elif(MODE==2):
            resp.extend(req[:2])
            RspBytes[6] = f"{val:02x}"
            resp.extend(RspBytes) 
        print(resp)
        resp=''.join([str(elem) for elem in resp])
        print(resp)
        print(bytes.fromhex(resp))
        while True:
            conn.send(bytes.fromhex(resp))
            time.sleep(5)
            conn.close
            break
