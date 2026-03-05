import socket
import sys
from _thread import *
import datetime
import time
import dateutil.relativedelta
import csv
from robot.api import logger
import paho.mqtt.client as mqttClient
import json
import array
import re

ipaddr = '192.168.100.52'
port1 = 20000
frame1 = [0x05,0x64,0x1A,0xC4,0x04,0x00,0x01,0x00,0x27,0xFD,0xD6,0xCC,0x05,0x0C,0x01,0x28,0x01,0x00,0x01,0x00,0x03,0x01,0x64,0x00,0x00,0x00,0x91,0xE9,0x64,0x00,0x00,0x00,0x00,0x00,0x5B]
frame2 = [0x05,0x64,0x12,0xC4,0x04,0x00,0x01,0x00,0xFB,0x67,0xC0,0xC1,0x05,0x29,0x02,0x28,0x01,0x00,0x01,0x00,0x0A,0x00,0x00,0x85,0x7B]
frame3 = [0x05,0x64,0x1a,0xc4,0x04,0x00,0x01,0x00,0x27,0xfd,0xc5,0xc4,0x05,0x0c,0x01,0x28,0x01,0x00,0x01,0x00,0x04,0x01,0x64,0x00,0x00,0x00,0x2d,0xe6,0x64,0x00,0x00,0x00,0x00,0x00,0x5b]
frame4 = [0x05,0x64,0x12,0xC4,0x04,0x00,0x01,0x00,0xFB,0x67,0xC6,0xC4,0x05,0x29,0x02,0x28,0x01,0x00,0x01,0x00,0x64,0x00,0x00,0x22,0x88]
frame5 = [0x05,0x64,0x12,0xc4,0x04,0x00,0x01,0x00,0xfb,0x67,0xd2,0xca,0x02,0x32,0x01,0x07,0x01,0x7a,0x58,0x47,0xd8,0x72,0x01,0xd4,0x09]
broker_address1 = '192.168.100.65'
broker_port = 1883
sub_topic = "SyncConnect/Publisher1"
msg1=""
received = False
received_time = []
json_time = []

__all__ = ['send_DNP_command','DNPConnectandSend','DNPConnectandSendAsync','subscribe_periodic_push_one_point','subscribe_periodic_push_multipoint','check_time_format_iso8601','check_time_format_epoch']

def DNPConnectandSendAsync(ipaddr,port,cmd):
    server_address = (ipaddr,port)
    count=0
    global frame1
    global frame2
    global frame3
    global msg1
    if str(cmd) == "1":
        msg1 = bytearray(frame1)
    elif str(cmd) == "2":
        msg1 = bytearray(frame2)
    elif str(cmd) == "3":
        msg1 = bytearray(frame3)
    print('connecting to %s port %s ' % server_address, file=sys.stderr)
    print(cmd, file=sys.stderr)
    client = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    client.settimeout(5.0)
    logmsg=""
    retry = 0
    while(retry < 30):
        try:
            logmsg = logmsg+ "\nretry count : " + str(retry) 
            client.connect(server_address)
            client.send(msg1)
            logmsg = logmsg+"\n.... Sent"
            data =[]
        except:
            retry = retry + 1
        else:
            print('closing socket', file=sys.stderr)
            print(logmsg)
            client.close()
            return
        finally:
            print('closing socket', file=sys.stderr)
            print(logmsg)
            time.sleep(1)
            client.close()



def DNPConnectandSend(ipaddr,port,cmd,customFrame=None):
    server_address = (ipaddr,port)
    count=0
    global frame1
    global frame2
    global frame4
    global frame5
    global msg1
    if str(cmd) == "1":
        msg1 = bytearray(frame1)
    elif str(cmd) == "2":
        msg1 = bytearray(frame2)
    elif str(cmd) == "3":
        msg1 = bytearray(frame3)
    elif str(cmd) == "4":
        msg1 = bytearray(frame4)
    elif str(cmd) == "custom":
        msg1 = bytearray(customFrame)
    elif  str(cmd) == "timesync":
        msg1 = bytearray(frame5)

    print('connecting to %s port %s ' % server_address, file=sys.stderr)
    print(cmd, file=sys.stderr)
    #input1,rec_array = [],[0,0,0,0,0,0,0]
    client = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    retry = 0
    while(retry < 30):
        retry = retry + 1
        try:
            print('Retry '+ str(retry) +' connecting to %s port %s ' % server_address, file=sys.stderr)
            client.connect(server_address)
            time.sleep(1)
            
        # Connect the socket to the port where the server is listening
        #rec_array =  test_frame(pointset_array,client)

            #Send data
            client.send(msg1)
            data =' '
            data = client.recv(1024)
            rec_byte_array=bytearray()
            for z in data:
                rec_byte_array.append(z)
            for i in rec_byte_array:
                #print 1
                count=count+1
                #print count
                if (count==35 and ((str(cmd) == "1") or str(cmd) == "3")):
                    response=hex(i)
                    print(hex(i))
                    if i==0:
                        return 1
                    else:
                        return 0
                if (count==25 and str(cmd) == "2"):
                    response=hex(i)
                    print(hex(i))
                    if i==0:
                        return 1
                    else:
                        return 0
                if (count==15 and str(cmd)=="timesync"):
                    response=hex(i)
                    print(hex(i))
                    if i==0:
                        return 1
                    else:
                        return 0
            if (str(cmd) == "4"):
                print(("response= ",rec_byte_array))
                if (rec_byte_array[-3] == 0 and rec_byte_array[-4] ==0):
                    return 1
                else:
                    return 0
            if  (str(cmd)=="custom"):
                print(("response= ",rec_byte_array))
                return 1
            #if  (str(cmd)=="timesync"):
               # print("response= ",rec_byte_array)
                #return 1
        finally:
            print('closing socket', file=sys.stderr)
            time.sleep(1)
            client.close()


def test_frame(a1,client):
    rec=[]
    print("test_frame called")
    BUFFER_SIZE = 10000
    if len(a1) > 0:
        print("print send a1")
        for i in a1:
            print(i)
        client.send(a1)
        time.sleep(1)
        rec = recvall(client)
        for i in rec:
            print(hex(ord(i)))

def recvall(client):
    BUFF_SIZE = 10000
    data = b''
    while True:
        part = client.recv(BUFF_SIZE)
        data += part
        if len(part) < BUFF_SIZE:
            # either 0 or end of data
            break

    return data

def on_connect(client, userdata, flags, rc):

    if rc == 0:

        #print("Connected to broker")
        global Connected
        Connected = True

    else:

        print("Connection failed")

def on_message(client, userdata, message):
    print("Message received: "  + str(message.payload), file=sys.stderr)
    global msg_sub
    global received
    received = False
    msg_sub = json.loads(message.payload)
    if msg_sub:
        received = True
    #dumpclean(msg_sub)


def on_publish(client, obj, mid):
    print(("mid: " + str(mid)))
    global pay
    global currSlno
    global baseValue
    global baseSlno
    global nop
    global pub_top
    print(("curr =",currSlno))
    if((currSlno-1) < nop):
        setSerialNum(baseSlno + str(currSlno))
        setValue(baseValue + currSlno)
        currSlno = currSlno + 1
        client.publish(pub_top,
                                json.dumps(pay)
                                )
        timeres.append([datetime.now().strftime("%H:%M:%S:%f"),""])
        print((json.dumps(pay)))




def send_DNP_command(ipaddr,port1,cmd,customFrame=None):
    print((ipaddr,port1,cmd,customFrame))
    value = DNPConnectandSend(ipaddr,port1,cmd,customFrame)
    print(value, file=sys.stderr)
    return value

def subscribe_periodic_push_one_point(broker_address1,broker_port,sub_topic):
    global Connected
    global msg_sub
    global received
    global push_interval
    global received_time_check
    push_interval = 5
    Connected = False
    broker_address= broker_address1
    port = broker_port
    client = mqttClient.Client("Python")
    client.on_connect = on_connect
    client.on_message=on_message
    client.connect(broker_address, port=port)
    client.loop_start()
    test = client.subscribe(sub_topic)
    a = 0
    start_time = time.time()
    while a < 4:
        cur_time = time.time()
        if (cur_time - start_time > 60):
            print("Timeout 60s")
            client.unsubscribe(sub_topic)
            client.loop_stop()
            return False
        if received == True:
            #print >>sys.stderr, msg_sub['GENPOINT'][0]["Tag Id"]
            #print >>sys.stderr, msg_sub['GENPOINT'][0]["Event"]
            if msg_sub['GENPOINT'][0]["Tag Id"] == "test" and msg_sub['GENPOINT'][0]["Event"] == False: #Check whether the push is corresponding to configured point.
                received_time.append(datetime.datetime.now())
                print(received_time, file=sys.stderr)
                #print msg_sub
                received = False
                a = a + 1
    diff_received_time = [received_time[n]-received_time[n-1] for n in range(1,len(received_time))]
    received_total = 0.0
    print(diff_received_time, file=sys.stderr)
    for n in range(0,len(diff_received_time)):
        received_total+= diff_received_time[n].total_seconds()
    received_avg = received_total/len(diff_received_time)
    print("Average time difference of periodic publish : ",received_avg, file=sys.stderr)
    print(("Average time difference of periodic publish : ",received_avg))
    if push_interval-0.5 <= received_avg <= push_interval+0.5:
        received_time_check = True
    else:
        received_time_check = False
    #print received_time_check
    client.unsubscribe(sub_topic)
    client.loop_stop()
    client.disconnect();
    return received_time_check

##    #return msg_sub
def on_periodic_push(client, userdata, message):
    print("Message received: "  + str(message.payload), file=sys.stderr)
    global push_queue1
    global push_queue2
    global push_queue5
    msg = json.loads(message.payload)
    n = len(msg['GENPOINT'])
    for i in range(0,n):
        if msg['GENPOINT'][i]["Tag Id"] == "1 seconds point" and msg['GENPOINT'][i]["Event"] == False:
            push_queue1.append([msg,datetime.datetime.now()])
        elif msg['GENPOINT'][i]["Tag Id"] == "2 seconds point" and msg['GENPOINT'][i]["Event"] == False:
            push_queue2.append([msg,datetime.datetime.now()])
        elif msg['GENPOINT'][i]["Tag Id"] == "5 seconds point" and msg['GENPOINT'][i]["Event"] == False:
            push_queue5.append([msg,datetime.datetime.now()])


def subscribe_periodic_push_multipoint(broker_address1,broker_port,sub_topic):
    global push_queue1
    global push_queue2
    global push_queue5
    push_queue1=[]
    push_queue2=[]
    push_queue5=[]
    timeout = 30
    Connected = False
    broker_address= broker_address1
    port = broker_port
    client = mqttClient.Client("Python")
    client.on_connect = on_connect
    client.on_message=on_periodic_push
    client.connect(broker_address, port=port)
    client.loop_start()
    test = client.subscribe(sub_topic)
    time.sleep(timeout)
    client.unsubscribe(sub_topic)
    client.loop_stop()
    client.disconnect()

    print(push_queue1)
    print(push_queue2)
    print(push_queue5)

    diff_received_time_1s = [push_queue1[n][1]-push_queue1[n-1][1] for n in range(1,len(push_queue1))]
    diff_received_time_2s = [push_queue2[n][1]-push_queue2[n-1][1] for n in range(1,len(push_queue2))]
    diff_received_time_5s = [push_queue5[n][1]-push_queue5[n-1][1] for n in range(1,len(push_queue5))]

    print(diff_received_time_1s)
    print(diff_received_time_2s)
    print(diff_received_time_5s)

    received_total_1s = 0.0
    for n in range(0,len(diff_received_time_1s)):
        received_total_1s+= diff_received_time_1s[n].total_seconds()
    received_avg_1s = received_total_1s/len(diff_received_time_1s)

    received_total_2s = 0.0
    for n in range(0,len(diff_received_time_2s)):
        received_total_2s+= diff_received_time_2s[n].total_seconds()
    received_avg_2s = received_total_2s/len(diff_received_time_2s)

    received_total_5s = 0.0
    for n in range(0,len(diff_received_time_5s)):
        received_total_5s+= diff_received_time_5s[n].total_seconds()
    received_avg_5s = received_total_5s/len(diff_received_time_5s)

    return(len(push_queue1),received_avg_1s,len(push_queue2),received_avg_2s,len(push_queue5),received_avg_5s)

def check_time_format_iso8601(broker_address1,broker_port,sub_topic):
    global received
    received = False
    broker_address= broker_address1
    port = broker_port
    client = mqttClient.Client("Python")
    client.on_connect = on_connect
    client.on_message=on_message
    client.connect(broker_address, port=port)
    client.loop_start()
    test = client.subscribe(sub_topic)
    start_time = time.time()
    while True:
        cur_time = time.time()
        if (cur_time - start_time > 60):
            print("Timeout 60 s")
            client.unsubscribe(sub_topic)
            client.loop_stop()
            client.disconnect()
            return False        
        if received == True:
            client.unsubscribe(sub_topic)
            client.loop_stop()
            client.disconnect()
            break
    print(msg_sub)
    regex = r'^(-?(?:[1-9][0-9]*)?[0-9]{4})-(1[0-2]|0[1-9])-(3[01]|0[1-9]|[12][0-9])T(2[0-3]|[01][0-9]):([0-5][0-9]):([0-5][0-9])(\.[0-9]+)?(Z|[+-](?:2[0-3]|[01][0-9])[0-5][0-9])?$'
    match_iso8601 = re.compile(regex).match
    my_timestamp1 =  msg_sub['GENPOINT'][0]["Time"]
    my_timestamp = my_timestamp1
    #my_timestamp = '2020-01-21T15:00:32.95+0530'
    print(my_timestamp)
    try:
        if match_iso8601( my_timestamp ) is not None:
            return True
        else:
            return False
    except:
        return False



def check_time_format_epoch(broker_address1,broker_port,sub_topic):
    global received
    received = False
    broker_address= broker_address1
    port = broker_port
    client = mqttClient.Client("Python")
    client.on_connect = on_connect
    client.on_message=on_message
    client.connect(broker_address, port=port)
    client.loop_start()
    test = client.subscribe(sub_topic)
    start_time = time.time()
    while True:
        cur_time = time.time()
        if (cur_time - start_time > 60):
            print("Timeout 60 s")
            client.unsubscribe(sub_topic)
            client.loop_stop()
            client.disconnect()
            return False        
        if received == True:
            client.unsubscribe(sub_topic)
            client.loop_stop()
            client.disconnect()
            break
    print(msg_sub)
    regex = r'^[0-9]*$'
    match_iso8601 = re.compile(regex).match
    my_timestamp1 =  msg_sub['GENPOINT'][0]["Time"]
    my_timestamp = str(my_timestamp1)
    #my_timestamp = '2020-01-21T15:00:32.95+0530'
    print(my_timestamp)
    try:
        if match_iso8601( my_timestamp ) is not None:
            return True
        else:
            return False
    except:
        return False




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

def main():
    try:
        #value = send_command_and_subscribe("192.168.100.50",20000,"custom","192.168.100.50",1883,"sunspec/Publisher2/int16",frame4)
        #value = subscribe_periodic_push(broker_address1,broker_port,sub_topic)
        value = DNPConnectandSend("192.168.100.39",20000,"timesync")
        #value = subscribe_periodic_push(broker_address1,broker_port,"SyncConnect/Publisher1")
        #value = check_time_format_iso8601(broker_address1,broker_port,"SyncConnect/Publisher1")
        #value = check_time_format_epoch(broker_address1,broker_port,"SyncConnect/Publisher1")
        #print received_time_check
        print(value)
    except KeyboardInterrupt as e:
        print((str(e)))
        exit(0)


if __name__ == "__main__":
    main()
