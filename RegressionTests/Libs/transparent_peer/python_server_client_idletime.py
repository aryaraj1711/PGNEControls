import threading
import socket
import hashlib
import os
import sys
import time


sendsize = 0
segment_size = 1

def server(f1,f2,ip,s_port,timetest,dur):
    sock = socket.socket()
    #print ("[SERVER] : Socket created successfully.")
    #print()
    port = int(s_port)
    host = ''
    
    
    sock.setsockopt(socket.SOL_SOCKET,socket.SO_REUSEADDR,1)
    sock.bind((host, port))
    sock.listen(5)
    #print('[SERVER] Socket is listening...')

    size=os.path.getsize(f1)-sendsize
    recv_data = 0
    if(timetest=="True"):
        timetest=True
    else:
        timetest=False    
    duration=0
    start=0
    while True:
        con, addr = sock.accept()
        #print('[SERVER] Connected with ',con, addr)
        
        file = open(f2, 'wb')
        file_data = con.recv(segment_size)
        #print(type(timetest))
        while(file_data != ''.encode()):
            file.write(file_data)
            recv_data = recv_data + len(file_data)
            if(recv_data==size and timetest==False):
                
                break
            if(recv_data==size and timetest==True):
                start=time.time()
                
            file_data = con.recv(segment_size)
            
        file.close()
        end=time.time()
        
        if(timetest==True):
            duration=int(round(end-start))
            #print("duration",duration)
            
        #print('[SERVER] : File has been received successfully uhuhhu.')
        con.close()
        break
    dur[0]=duration
    print(duration)
    #return duration
    
def client(f1,f2,ip,c_port):
    sock = socket.socket()
    #print ("[CLIENT] : Socket created successfully.")
     
    port = int(c_port)
    host=ip

    sock.connect((host, port))
    #print('[CLIENT] Connection Established.')

    file = open(f1, 'rb')

    size=os.path.getsize(f1)
    
    while(size > sendsize):
       file_data = file.read(segment_size)
       sock.send(file_data)
       size-=segment_size
    
    #print('[CLIENT] File has been sent successfully.')
    file.close()
    sock.close()
    #print('[CLIENT] Connection Closed.')
    

def hashCompare(f1,f2):
    hasher1 = hashlib.md5()
    afile1 = open(f1, 'rb')
    buf1 = afile1.read()
    a = hasher1.update(buf1)
    md5_a=(str(hasher1.hexdigest()))

    hasher2 = hashlib.md5()
    afile2 = open(f2, 'rb')
    buf2 = afile2.read()
    b = hasher2.update(buf2)
    md5_b=(str(hasher2.hexdigest()))

    if(md5_a==md5_b):
        #print(f"The {f1} and {f2} files are same")
        return 0
    else:
        #print(f"The {f1} and {f2} files are different")
        return -1



def clientserver(filename,c_ip,c_port,s_port,timetest): 
    filename2='TCP' + filename
    dur=[None]*1
    thread1=threading.Thread(target=server,args=(filename,filename2,c_ip,s_port,timetest,dur,))
    thread2=threading.Thread(target=client,args=(filename,filename2,c_ip,c_port,))
    
    #starting threads
    thread1.start()
    thread2.start()
    
    thread1.join()
    thread2.join()
       
    res=hashCompare(filename,filename2)
    #print("duration is ",dur[0])
    # return int(dur[0])
    return res

if __name__=="__main__":
    if(len(sys.argv) > 1):
        clientserver(sys.argv[1],sys.argv[2],sys.argv[3],sys.argv[4],sys.argv[5])
        
        '''thread1=threading.Thread(target=server,args=(filename,filename2,sys.argv[3],sys.argv[4],))
        thread2=threading.Thread(target=client,args=(filename,filename2,sys.argv[3],sys.argv[5],))

        #starting threads
        thread1.start()
        thread2.start()
        
        thread1.join()
        thread2.join()

        res=hashCompare(filename,filename2)'''
