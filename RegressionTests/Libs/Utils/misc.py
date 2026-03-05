import json
import paho.mqtt.client as mqtt
import os,inspect
import time
from datetime import datetime

#############################################################################################
#GLOBALS
#############################################################################################
receivedMsg=[]
#############################################################################################

#############################################################################################
#**********************************json file utils******************************************#
#############################################################################################

# def patchjson(json_dic,path,value):
#       p = path.split("/")
#       print path,p
#       if len(p)==1:
#               if p[0].isdigit() and type(val)==dict:
#                       json_dic[int(p[0])]=value
#               else:
#                       print (p[0])
#                       json_dic[p[0]]=value
#               return  json_dic
#       if p[0].isdigit():
#               json_dic[int(p[0])]=patchjson(json_dic[int(p[0])],path.strip(p[0]+'/'),value)
#       else:
#               json_dic[p[0]]=patchjson(json_dic[p[0]],path.strip(p[0]+'/'),value)
#       return json_dic


# def changeJsonTagValue(jsonfile,path,value):
#       json_dic = getjsonfromfile(jsonfile)
#       print (type(json_dic),"\n",json_dic)
#       return patchjson(json_dic,path,value)

# def getjsonfromfile(jsonfile):
#       with open(jsonfile,"r") as fp:
#               j = json.load(fp)
#       return j
#############################################################################################

#############################################################################################
#**************************************mqtt utils*******************************************#
#############################################################################################

#mqtt client callbacks#######################################################################

def on_connect(client, userdata, flags, rc):
    print(("rc: " + str(rc)))
    print("######################Connected#######################")
    client.subscribe(userdata[0], 0)
    #path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    with open(userdata[2],'r') as json_file :
        pay = json.load(json_file)
    client.publish(userdata[1],
                            json.dumps(pay)
                            )
    print (userdata)
    print(("published Message---> ",json.dumps(pay)))

def on_message(client, obj, msg):
    global receivedMsg
    print("###########################on_message#############################")
    print((msg.topic + " " + str(msg.qos) + " " + str(msg.payload)))
    receivedMsg.append([json.loads(msg.payload),datetime.now().strftime("%H:%M:%S:%f")])




def on_publish(client, obj, mid):
    print(("mid: " + str(mid)))

def on_subscribe(client, obj, mid, granted_qos):
    print(("Subscribed: " + str(mid) + " " + str(granted_qos)))

def on_log(client, obj, level, string):
    print(string)

#subscribe and publish function##############################################################
#->subscribe to a given topic and publish to another topic and return the msg received on
#subs########################################################################################
def publishandsubscribe(brokerAddr,brokerPort,Subscribe_topic,Publish_topic,jsonPayloadFile,limit=1,timeout=10):
    global receivedMsg
    receivedMsg=[]
    #mqtt client init
    mqttc = mqtt.Client(userdata=[Subscribe_topic,Publish_topic,jsonPayloadFile])
    #registerting callbacks
    mqttc.on_message        = on_message
    mqttc.on_connect        = on_connect
    #mqttc.on_publish       = on_publish
    #mqttc.on_subscribe     = on_subscribe
    #connecting to broker
    mqttc.connect(brokerAddr, brokerPort)
    #start event loop
    mqttc.loop_start()

    #wait for receiving subscribed msg
    ct = 0
    while len(receivedMsg) < limit:
        print(("count= ",len(receivedMsg),"\ntime=",ct))
        time.sleep(1)
        ct = ct + 1
        if (ct == timeout):
            break

    #stop event loop
    mqttc.loop_stop()


    return(receivedMsg)

#############################################################################################


if __name__ == '__main__':
    pass
    #print(changeJsonTagValue("/home/user/regression tests/gpc/TestFiles/common/MQTT/mqttcustom_payload.json","nodes/1/value",False))
    #publishAndSubscribe("192.168.51.71",1883,"SyncConnect/keywords/Analog","SyncConnect/Subscriber1","/home/gpc/TestFiles/common/MQTT/mqttcustom_payload.json")
