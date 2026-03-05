import paho.mqtt.client as mqtt
import json
import sys

# MQTT broker information
broker_address = sys.argv[1]
broker_port = 1883
topic_to_subscribe = "pub/2030"
topic_to_publish = "ack"

# Callback when connection to the broker is established
def on_connect(client, userdata, flags, rc):
    print(f"Connected with result code {rc}")
    # Subscribe to the desired topic
    client.subscribe(topic_to_subscribe)

# Callback when a message is received from the subscribed topic
def on_message(client, userdata, msg):
    received_value = msg.payload.decode("utf-8")
    print(f"Received value: {received_value}")
    payload_json = json.loads(msg.payload.decode("utf-8"))

    # Extract value of "v" tag
    v_value = payload_json["v"]
    print(f"Received value for 'v': {v_value}")
    # Assuming some condition for success, you can modify this based on your use case
    if v_value == 1111:
        success_message = "{\"p\":0}"
    else:
         success_message = "{\"p\":1}"
    client.publish(topic_to_publish, success_message)
    print(f"Published: {success_message}")

# Create MQTT client instance
client = mqtt.Client()

# Assign callbacks
client.on_connect = on_connect
client.on_message = on_message

# Connect to the broker
client.connect(broker_address, broker_port, 60)

# Loop to keep the script running and handle callbacks
client.loop_forever()
