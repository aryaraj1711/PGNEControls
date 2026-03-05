import paho.mqtt.client as mqtt
import os,time
import json
import sys
from datetime import datetime
import inspect
#from urllib.parse import urlparse
serialnum = "100001BD"
Value = 30
# Define event callbacks
msg_sub=''
null =None
false = False
pay={}
path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
with open(path+"/frame.json",'r') as json_file :
    pay = json.load(json_file)
result          = []
timeres         = []
baseSlno        = ''
currSlno    = 2
baseValue       = 0
nop             = 0
pub_top         = ''
sub_top         = ''

def init_globals():

    global result
    global timeres
    global baseSlno
    global currSlno
    global baseValue
    global nop
    global pub_top
    global sub_top
    result          = []
    timeres         = []
    baseSlno        = ''
    currSlno    = 2
    baseValue       = 0
    nop             = 0
    pub_top         = ''
    sub_top         = ''

def on_connect(client, userdata, flags, rc):
    print(("rc: " + str(rc)))
    global sub_top
    global pub_top
    global pay
    print("connected...............")
    client.subscribe(sub_top, 0)
    setSerialNum(baseSlno)
    setValue(baseValue)
    client.publish(pub_top,
                            json.dumps(pay)
                            )
    print((json.dumps(pay)))

    timeres.append([datetime.now().strftime("%H:%M:%S:%f"),""])

def on_message(client, obj, msg):
    #print(msg.topic + " " + str(msg.qos) + " " + str(msg.payload))

    global msg_sub
    global pay
    global result
    global baseSlno
    global baseValue
    msg_sub = json.loads(msg.payload)

    tag = str(msg_sub["GENPOINT"][0]["Tag Id"])
    Val = int(msg_sub["GENPOINT"][0]["Value"])
    offset = Val-baseValue
    print(("on messages ",msg_sub,Val,tag,baseSlno,offset))
    if offset == 0 :
        comparetag = baseSlno
    else:
        comparetag = baseSlno + str(offset)
        offset= offset-1
    if offset<0:
        result.append([comparetag,Val,"fail"])
        print(("fail",comparetag,tag,Val))
        return
    timeres[offset][1] = datetime.now().strftime("%H:%M:%S:%f")
    if comparetag == tag:
        #vals = {}
        #vals.append(comparetag,Val,"pass")
        result.append([comparetag,Val,"pass"])
        print(("pass ",comparetag,tag,Val))
    else :
        #vals = {}
        #vals.append(comparetag,Val,"fail")
        result.append([comparetag,Val,"fail"])
        print(("fail",comparetag,tag,Val))
    #     if Val  == baseValue:
    #         result.append(tag,baseSlno,Val,baseValue,"pass")
    #     else :
    #         result.append(tag,baseSlno,Val,baseValue,"fail")
    # if tag == baseSlno:
    #     if Val  == baseValue:
    #         result.append(tag,baseSlno,Val,baseValue,"pass")
    #     else :
    #         result.append(tag,baseSlno,Val,baseValue,"fail")

    # elif Val == int(tag[len(baseSlno):]) + baseValue:
    #     result.append(tag,tag,Val,int(tag[len(baseSlno):]) + baseValue,"pass")
    # else :
    #     result.append(tag,tag,Val,int(tag[len(baseSlno):]) + baseValue,"fail")
    print("chumma")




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


def on_subscribe(client, obj, mid, granted_qos):
    print(("Subscribed: " + str(mid) + " " + str(granted_qos)))

def on_log(client, obj, level, string):
    print(string)



def mqtt_pub_sub(brokerAddr,brokerPort,p_topic,s_topic,Slno,Value,count,username,password,isTls=False):
    global msg_sub
    global pay
    global result
    global nop
    global baseValue
    global baseSlno
    global pub_top
    global sub_top
    init_globals()
    pub_top   = p_topic
    sub_top   = s_topic
    baseSlno  = Slno
    baseValue = Value
    nop       = count
    # Assign event callbacks
    mqttc = mqtt.Client()
    mqttc.on_message = on_message
    mqttc.on_connect = on_connect
    mqttc.on_publish = on_publish
    mqttc.on_subscribe = on_subscribe

    # Uncomment to enable debug messages
    #mqttc.on_log = on_log
    if isTls:
        mqttc.tls_set("../Files/ca.crt", tls_version=ssl.PROTOCOL_TLSv1_2)
        mqttc.tls_insecure_set(True)
    # Connect
    if username!='':
        mqttc.username_pw_set(username, password)

    setSerialNum(Slno)
    setValue(Value)
    mqttc.connect(brokerAddr, brokerPort)
    mqttc.loop_start()

    ct = 0
    while len(result) < count:
        print(("count= ",len(result),"\ntime=",ct))
        time.sleep(1)
        ct = ct + 1
        if (ct == 20):
            break
    mqttc.unsubscribe(sub_top)
    mqttc.loop_stop()
    mqttc.disconnect()
    #print ("times =", timeres)
    #print("result=",result)
    flag = 1

    for i in range(len(result)):
        if result[i][-1] != 'pass':
            flag = 0
        if i < count:
            result[i].insert(-1,timeres[i][0])
            result[i].insert(-1,timeres[i][1])
        else:
            result[i].insert(-1,0)
            result[i].insert(-1,0)
        print(("i= ",i))
        print((result[i],flag))
    if len(result) != nop:
        flag = 0


    return(flag,result,len(result))


    # Continue the network loop, exit when an error occurs
#       rc = 0
#       while rc == 0:
#           rc = mqttc.loop()
#       print("rc: " + str(rc))

def setSerialNum(val):
    global pay
    pay["senml"]["e"][0]['sv'] = val

def setValue(val):
    global pay
    pay["senml"]["e"][1]['v'] = int(val)

if __name__ == '__main__':
    #path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    #with open(path+"/frame.json",'r') as json_file :
    #       pay = json.load(json_file)


    mqtt_pub_sub('192.168.100.37',1883,"SyncConnect/test","SyncConnect/Publisher2","100001BD",40,300,"","",False)
