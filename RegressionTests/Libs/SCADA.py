'''SCADA Simulator for sending Commands to DNP Slave to trigger Command Channel Frame from GPC'''


import socket
import time
import logging
from sys import argv

logging.basicConfig(filename='SCADA.log', level=logging.DEBUG)

def send_data():
    time.sleep(5)
    TCP_IP = argv[1]
    print(TCP_IP)
    TCP_PORT = 20000
    BUFFER_SIZE = 1024
    MESSAGE1 = b'\x05\x64\x12\xC4\x04\x00\x01\x00\xFB\x67\xC0\xC1\x05\x29\x02\x28\x01\x00\x01\x00\x0A\x00\x00\x85\x7B'
    #Direct Operate {"pointId":18,"commandType":2,"value":10} HardCoded
    s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    count = 0
    while 1:
        try:
            s.connect((TCP_IP, TCP_PORT))
            logging.debug("Connection  established")
            logging.debug("Sending Command")
            s.send(MESSAGE1)
            logging.debug("Command Send")
            logging.debug(MESSAGE1)
            s.settimeout(15)
            data = s.recv(1024)
            logging.debug("Received Response")
            logging.debug(data)
            break
        except:
            logging.debug("Connection not established or timeout reached")
        count = count + 1
        time.sleep(1)
        if(count == 20):
            logging.debug("Failed to send Command after trying 20 times")
            break
    s.close()

send_data()
